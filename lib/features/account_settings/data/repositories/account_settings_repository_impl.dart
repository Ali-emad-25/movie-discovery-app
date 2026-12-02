import 'package:movie_discovery_app/core/errors/failures.dart';
import 'package:movie_discovery_app/core/network/api_result.dart';
import 'package:movie_discovery_app/features/account_settings/data/data_sources/account_settings_local_data_source.dart';
import 'package:movie_discovery_app/features/account_settings/data/models/account_profile_model.dart';
import 'package:movie_discovery_app/features/account_settings/domain/entities/account_profile.dart';
import 'package:movie_discovery_app/features/account_settings/domain/repositories/account_settings_repository.dart';

class AccountSettingsRepositoryImpl implements AccountSettingsRepository {
  final AccountSettingsLocalDataSource localDataSource;

  const AccountSettingsRepositoryImpl(this.localDataSource);

  @override
  Future<ApiResult<AccountProfile?>> getProfile(String userId) async {
    try {
      final profile = await localDataSource.getProfile(userId);
      return ApiSuccess(profile);
    } catch (_) {
      return const ApiError(DatabaseFailure());
    }
  }

  @override
  Future<ApiResult<AccountProfile>> saveProfile(AccountProfile profile) async {
    try {
      final model = AccountProfileModel(
        userId: profile.userId,
        localPhotoPath: profile.localPhotoPath,
      );

      await localDataSource.saveProfile(model);

      final savedProfile = await localDataSource.getProfile(profile.userId);

      if (savedProfile == null) {
        return const ApiError(DatabaseFailure());
      }

      return ApiSuccess(savedProfile);
    } catch (_) {
      return const ApiError(DatabaseFailure());
    }
  }
}
