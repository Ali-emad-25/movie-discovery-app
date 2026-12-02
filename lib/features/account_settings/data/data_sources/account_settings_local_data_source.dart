import 'package:movie_discovery_app/core/database/database_helper.dart';
import 'package:movie_discovery_app/features/account_settings/data/models/account_profile_model.dart';
import 'package:sqflite/sqflite.dart';

abstract class AccountSettingsLocalDataSource {
  Future<AccountProfileModel?> getProfile(String userId);

  Future<void> saveProfile(AccountProfileModel profile);
}

class AccountSettingsLocalDataSourceImpl
    implements AccountSettingsLocalDataSource {
  final DatabaseHelper databaseHelper;

  const AccountSettingsLocalDataSourceImpl(this.databaseHelper);

  @override
  Future<AccountProfileModel?> getProfile(String userId) async {
    final db = await databaseHelper.database;

    final rows = await db.query(
      DatabaseHelper.usersTable,
      where: 'id = ?',
      whereArgs: [userId],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return AccountProfileModel.fromMap(rows.first);
  }

  @override
  Future<void> saveProfile(AccountProfileModel profile) async {
    final db = await databaseHelper.database;

    await db.transaction((txn) async {
      if (profile.localPhotoPath != null) {
        final updatedRows = await txn.update(
          DatabaseHelper.usersTable,
          {'local_photo_path': profile.localPhotoPath},
          where: 'id = ?',
          whereArgs: [profile.userId],
        );

        if (updatedRows == 0) {
          await txn.insert(DatabaseHelper.usersTable, profile.toMap());
        }
      } else {
        // Create the user row without overwriting an existing photo path.
        await txn.insert(DatabaseHelper.usersTable, {
          'id': profile.userId,
        }, conflictAlgorithm: ConflictAlgorithm.ignore);
      }
    });
  }
}
