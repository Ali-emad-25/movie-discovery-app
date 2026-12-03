import 'package:movie_discovery_app/features/auth/domain/entities/user.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';

sealed class ProfileState {
  const ProfileState();
}

final class ProfileInitial extends ProfileState {
  const ProfileInitial();
}

final class ProfileLoading extends ProfileState {
  const ProfileLoading();
}

final class ProfileSuccess extends ProfileState {
  final User user;
  final bool isLoggingOut;
  final Map<LibraryCategory, int> libraryCounts;

  const ProfileSuccess(
    this.user, {
    this.isLoggingOut = false,
    this.libraryCounts = const {},
  });
}

final class ProfileFailure extends ProfileState {
  final String message;
  final User? user;

  const ProfileFailure(this.message, {this.user});
}

final class ProfileLoggedOut extends ProfileState {
  const ProfileLoggedOut();
}
