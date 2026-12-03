class User {
  final String id;
  final String email;
  final String? displayName;
  final String? photoUrl;
  final String? localPhotoPath;
  final bool isGuest;

  const User({
    required this.id,
    required this.email,
    this.displayName,
    this.photoUrl,
    this.localPhotoPath,
    this.isGuest = false,
  });

  const User.guest()
    : id = 'guest',
      email = '',
      displayName = null,
      photoUrl = null,
      localPhotoPath = null,
      isGuest = true;

  User copyWith({
    String? displayName,
    String? photoUrl,
    String? localPhotoPath,
    bool clearPhotoUrl = false,
    bool clearLocalPhotoPath = false,
  }) {
    return User(
      id: id,
      email: email,
      displayName: displayName ?? this.displayName,
      photoUrl: clearPhotoUrl ? null : photoUrl ?? this.photoUrl,
      localPhotoPath: clearLocalPhotoPath
          ? null
          : localPhotoPath ?? this.localPhotoPath,
      isGuest: isGuest,
    );
  }
}
