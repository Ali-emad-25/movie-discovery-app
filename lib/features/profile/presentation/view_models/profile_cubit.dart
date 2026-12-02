import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/core/errors/failures.dart';
import 'package:movie_discovery_app/core/network/api_result.dart';
import 'package:movie_discovery_app/core/services/local_image_service.dart';
import 'package:movie_discovery_app/features/account_settings/domain/entities/account_profile.dart';
import 'package:movie_discovery_app/features/account_settings/domain/use_cases/account_settings_use_cases.dart';
import 'package:movie_discovery_app/features/auth/domain/entities/user.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/use_cases/get_library_counts_use_case.dart';
import 'package:movie_discovery_app/features/profile/domain/use_cases/profile_use_cases.dart';

import 'profile_state.dart';

class ProfileCubit extends Cubit<ProfileState> {
  final GetProfileUseCase getProfileUseCase;
  final GetLocalAccountProfileUseCase getLocalAccountProfileUseCase;
  final SaveLocalAccountProfileUseCase saveLocalAccountProfileUseCase;
  final UpdateAuthDisplayNameUseCase updateAuthDisplayNameUseCase;
  final LogoutUseCase logoutUseCase;
  final GetLibraryCountsUseCase getLibraryCountsUseCase;

  int _countsRequestId = 0;

  ProfileCubit({
    required this.getProfileUseCase,
    required this.getLocalAccountProfileUseCase,
    required this.saveLocalAccountProfileUseCase,
    required this.updateAuthDisplayNameUseCase,
    required this.logoutUseCase,
    required this.getLibraryCountsUseCase,
  }) : super(const ProfileInitial());

  // ==================== Load Profile ====================

  Future<void> loadProfile() async {
    if (state is ProfileLoading) return;

    _countsRequestId++;

    emit(const ProfileLoading());

    final result = await getProfileUseCase();

    if (isClosed) return;

    switch (result) {
      case ApiSuccess(data: final user):
        final updatedUser = await _loadUserProfilePhoto(user);

        if (isClosed) return;

        var libraryCounts = <LibraryCategory, int>{
          for (final category in LibraryCategory.values) category: 0,
        };

        try {
          libraryCounts = await getLibraryCountsUseCase();
        } catch (_) {}

        if (isClosed) return;

        emit(ProfileSuccess(updatedUser, libraryCounts: libraryCounts));

      case ApiError(failure: final failure):
        emit(
          ProfileFailure(
            failure is NetworkFailure ? 'common.network_error' : 'common.error',
          ),
        );
    }
  }

  // ==================== Load Profile Photo ====================

  Future<User> _loadUserProfilePhoto(User user) async {
    // Guest users always use the default avatar.
    if (user.isGuest) {
      return user.copyWith(clearLocalPhotoPath: true);
    }

    // Step 1: Read the saved local profile.
    final localResult = await getLocalAccountProfileUseCase(userId: user.id);

    if (isClosed) return user;

    AccountProfile? localProfile;

    switch (localResult) {
      case ApiSuccess(data: final profile):
        localProfile = profile;

      case ApiError():
        localProfile = null;
    }

    // Step 2: Validate the existing local image.
    final savedPath = localProfile?.localPhotoPath?.trim();

    if (savedPath != null && await LocalImageService.isValidImage(savedPath)) {
      // A valid local image always has priority.
      // This includes images selected from the gallery.
      return user.copyWith(localPhotoPath: savedPath);
    }

    if (isClosed) return user;

    // Step 3: No valid local image. Try Firebase.
    final photoUrl = user.photoUrl?.trim();

    if (photoUrl == null || photoUrl.isEmpty) {
      // Create the local user row if it does not exist.
      if (localProfile == null) {
        await saveLocalAccountProfileUseCase(
          profile: AccountProfile(userId: user.id, localPhotoPath: null),
        );
      }

      return user.copyWith(clearLocalPhotoPath: true);
    }

    try {
      final downloadedPath = await LocalImageService.saveProfileImage(
        imageUrl: photoUrl,
        userId: user.id,
      );

      if (isClosed) return user;

      if (downloadedPath == null || downloadedPath.trim().isEmpty) {
        return user.copyWith(clearLocalPhotoPath: true);
      }

      final newPath = downloadedPath.trim();

      // Verify the downloaded image before saving its path.
      final isValid = await LocalImageService.isValidImage(newPath);

      if (!isValid || isClosed) {
        return user.copyWith(clearLocalPhotoPath: true);
      }

      // Step 4: Save the Firebase image path in SQLite.
      final saveResult = await saveLocalAccountProfileUseCase(
        profile: AccountProfile(userId: user.id, localPhotoPath: newPath),
      );

      if (isClosed) return user;

      switch (saveResult) {
        case ApiSuccess():
          return user.copyWith(localPhotoPath: newPath);

        case ApiError():
          // SQLite save failed. Do not keep an unreferenced downloaded file.
          await LocalImageService.deleteImage(newPath);
          return user.copyWith(clearLocalPhotoPath: true);
      }
    } catch (_) {
      // Photo download failure must not prevent the profile from loading.
      return user.copyWith(clearLocalPhotoPath: true);
    }
  }

  // ==================== Update Display Name ====================

  Future<Failure?> updateDisplayName({required String displayName}) async {
    final user = _currentUser;

    if (user == null || user.isGuest) {
      return const UnknownFailure();
    }

    final name = displayName.trim();

    if (name.isEmpty) {
      return const AuthErrorFailure('account_settings.name_required');
    }

    // No Firebase request if the name is unchanged.
    if (name == (user.displayName ?? '').trim()) {
      return null;
    }

    final result = await updateAuthDisplayNameUseCase(displayName: name);

    if (isClosed) return const UnknownFailure();

    switch (result) {
      case ApiSuccess():
        final updated = _emitUpdatedUser(user.copyWith(displayName: name));

        return updated ? null : const UnknownFailure();

      case ApiError(:final failure):
        return failure;
    }
  }

  // ==================== Update Profile Photo ====================

  Future<bool> updateProfilePhoto({required String localPhotoPath}) async {
    final user = _currentUser;

    if (user == null || user.isGuest || localPhotoPath.trim().isEmpty) {
      return false;
    }

    final isValid = await LocalImageService.isValidImage(localPhotoPath);

    if (!isValid || isClosed) return false;

    final newPath = localPhotoPath.trim();

    final result = await saveLocalAccountProfileUseCase(
      profile: AccountProfile(userId: user.id, localPhotoPath: newPath),
    );

    if (isClosed) return false;

    switch (result) {
      case ApiSuccess():
        return _emitUpdatedUser(user.copyWith(localPhotoPath: newPath));

      case ApiError():
        return false;
    }
  }

  // ==================== Refresh Library Counts ====================

  Future<void> refreshLibraryCounts() async {
    final currentState = state;

    if (currentState is! ProfileSuccess || currentState.isLoggingOut) {
      return;
    }

    final requestId = ++_countsRequestId;
    final userId = currentState.user.id;

    try {
      final libraryCounts = await getLibraryCountsUseCase();

      if (isClosed || requestId != _countsRequestId) return;

      final latestState = state;

      if (latestState is! ProfileSuccess ||
          latestState.user.id != userId ||
          latestState.isLoggingOut) {
        return;
      }

      emit(
        ProfileSuccess(
          latestState.user,
          isLoggingOut: latestState.isLoggingOut,
          libraryCounts: libraryCounts,
        ),
      );
    } catch (_) {
      // فشل تحديث الأعداد لا يؤثر على البروفايل.
    }
  }

  // ==================== Logout ====================

  Future<bool> logout() async {
    final current = state;
    final user = _currentUser;

    if (user == null || current is ProfileSuccess && current.isLoggingOut) {
      return false;
    }

    _countsRequestId++;

    final libraryCounts = current is ProfileSuccess
        ? current.libraryCounts
        : <LibraryCategory, int>{};

    emit(
      ProfileSuccess(user, isLoggingOut: true, libraryCounts: libraryCounts),
    );

    final result = await logoutUseCase();

    if (isClosed) return false;

    switch (result) {
      case ApiSuccess():
        emit(const ProfileLoggedOut());
        return true;

      case ApiError(failure: final failure):
        emit(
          ProfileFailure(
            failure is NetworkFailure
                ? 'common.no_internet_message'
                : 'common.error',
            user: user,
          ),
        );
        return false;
    }
  }

  // ==================== Helpers ====================

  User? get _currentUser {
    return switch (state) {
      ProfileSuccess(user: final user) => user,
      ProfileFailure(user: final user) => user,
      _ => null,
    };
  }

  bool _emitUpdatedUser(User updatedUser) {
    final currentState = state;

    switch (currentState) {
      case ProfileSuccess():
        emit(
          ProfileSuccess(
            updatedUser,
            isLoggingOut: currentState.isLoggingOut,
            libraryCounts: currentState.libraryCounts,
          ),
        );
        return true;

      case ProfileFailure():
        emit(ProfileSuccess(updatedUser));
        return true;

      default:
        return false;
    }
  }
}
