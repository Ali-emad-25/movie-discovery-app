import 'package:movie_discovery_app/features/account_settings/domain/entities/account_profile.dart';

class AccountProfileModel extends AccountProfile {
  const AccountProfileModel({required super.userId, super.localPhotoPath});

  factory AccountProfileModel.fromMap(Map<String, Object?> map) {
    return AccountProfileModel(
      userId: map['id'] as String,
      localPhotoPath: map['local_photo_path'] as String?,
    );
  }

  Map<String, Object?> toMap() {
    return {'id': userId, 'local_photo_path': localPhotoPath};
  }
}
