
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/core/errors/failures.dart';
import 'package:movie_discovery_app/core/network/api_result.dart';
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
  final LogoutUseCase logoutUseCase;
  final GetLibraryCountsUseCase getLibraryCountsUseCase;

  int _countsRequestId = 0;

  ProfileCubit({
    required this.getProfileUseCase,
    required this.getLocalAccountProfileUseCase,
    required this.logoutUseCase,
    required this.getLibraryCountsUseCase,
  }) : super(const ProfileInitial());

  Future<void> loadProfile() async {
    if (state is ProfileLoading) return;

    _countsRequestId++;

    emit(const ProfileLoading());

    final result = await getProfileUseCase();

    if (isClosed) return;

    switch (result) {
      case ApiSuccess(data: final user):
        final localResult = await getLocalAccountProfileUseCase(
          userId: user.id,
        );

        if (isClosed) return;

        final localProfile = switch (localResult) {
          ApiSuccess(data: final profile) => profile,
          ApiError() => null,
        };

        final updatedUser = localProfile == null
            ? user
            : _userWithProfile(user, localProfile);

        var libraryCounts = <LibraryCategory, int>{
          for (final category in LibraryCategory.values) category: 0,
        };

        try {
          libraryCounts = await getLibraryCountsUseCase();
        } catch (_) {
          // عدم تحميل الأعداد لا يمنع ظهور البروفايل.
        }

        if (isClosed) return;

        emit(
          ProfileSuccess(
            updatedUser,
            libraryCounts: libraryCounts,
          ),
        );

      case ApiError(failure: final failure):
        emit(
          ProfileFailure(
            failure is NetworkFailure
                ? 'common.network_error'
                : 'common.error',
          ),
        );
    }
  }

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

  Future<bool> logout() async {
    final current = state;

    final user = switch (current) {
      ProfileSuccess(user: final user) => user,
      ProfileFailure(user: final user) => user,
      _ => null,
    };

    if (user == null || current is ProfileSuccess && current.isLoggingOut) {
      return false;
    }

    _countsRequestId++;

    final libraryCounts = current is ProfileSuccess
        ? current.libraryCounts
        : <LibraryCategory, int>{};

    emit(
      ProfileSuccess(
        user,
        isLoggingOut: true,
        libraryCounts: libraryCounts,
      ),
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
                ? 'common.network_error'
                : 'common.error',
            user: user,
          ),
        );
        return false;
    }
  }

  User _userWithProfile(User user, AccountProfile profile) => User(
        id: user.id,
        email: profile.email.isNotEmpty ? profile.email : user.email,
        displayName: profile.displayName,
        photoUrl: profile.photoUrl ?? user.photoUrl,
        isGuest: user.isGuest,
      );
}
