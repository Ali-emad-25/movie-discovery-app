import 'package:firebase_auth/firebase_auth.dart';
import 'package:movie_discovery_app/core/database/database_helper.dart';
import 'package:movie_discovery_app/core/services/local_image_service.dart';
import 'package:movie_discovery_app/features/library/data/models/library_item_model.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:sqflite/sqflite.dart';

abstract class LibraryLocalDataSource {
  Future<List<LibraryItemModel>> getLibraryItems({
    required LibraryCategory category,
    String? mediaType,
  });

  Future<void> addToLibrary(LibraryItemModel item);

  Future<void> removeFromLibrary({
    required int movieId,
    required String mediaType,
    required LibraryCategory category,
  });

  Future<Map<LibraryCategory, int>> getLibraryCounts();
}

class LibraryLocalDataSourceImpl implements LibraryLocalDataSource {
  final DatabaseHelper databaseHelper;

  const LibraryLocalDataSourceImpl(this.databaseHelper);

  String? get _currentUserId {
    return FirebaseAuth.instance.currentUser?.uid;
  }

  @override
  Future<List<LibraryItemModel>> getLibraryItems({
    required LibraryCategory category,
    String? mediaType,
  }) async {
    final userId = _currentUserId;

    if (userId == null) return [];

    final db = await databaseHelper.database;

    final maps = await db.query(
      DatabaseHelper.libraryTable,
      where: mediaType == null
          ? 'user_id = ? AND category = ?'
          : 'user_id = ? AND category = ? AND media_type = ?',
      whereArgs: mediaType == null
          ? [userId, category.name]
          : [userId, category.name, mediaType],
      orderBy: 'created_at DESC',
    );

    return maps.map(LibraryItemModel.fromMap).toList();
  }

  @override
  Future<void> addToLibrary(LibraryItemModel item) async {
    final userId = _currentUserId;

    if (userId == null) {
      throw StateError('User must be logged in to modify Library.');
    }

    String? localPosterPath;

    // Download and save the poster locally.
    if (item.posterPath != null && item.posterPath!.isNotEmpty) {
      localPosterPath = await LocalImageService.savePoster(
        imageUrl: item.posterUrl,
        movieId: item.id,
        mediaType: item.mediaType,
      );
    }

    final db = await databaseHelper.database;

    final itemMap = item.toMap();

    itemMap['user_id'] = userId;
    itemMap['local_poster_path'] = localPosterPath;

    await db.insert(
      DatabaseHelper.libraryTable,
      itemMap,
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  @override
  Future<void> removeFromLibrary({
    required int movieId,
    required String mediaType,
    required LibraryCategory category,
  }) async {
    final userId = _currentUserId;

    if (userId == null) return;

    final db = await databaseHelper.database;

    final imagePathToDelete = await db.transaction<String?>((txn) async {
      // الحصول على مسار الصورة قبل حذف العنصر.
      final existingItems = await txn.query(
        DatabaseHelper.libraryTable,
        columns: ['local_poster_path'],
        where: '''
        user_id = ?
        AND movie_id = ?
        AND media_type = ?
        AND category = ?
      ''',
        whereArgs: [userId, movieId, mediaType, category.name],
        limit: 1,
      );

      final localPosterPath = existingItems.isNotEmpty
          ? existingItems.first['local_poster_path'] as String?
          : null;

      // حذف العنصر من التصنيف المحدد فقط.
      await txn.delete(
        DatabaseHelper.libraryTable,
        where: '''
        user_id = ?
        AND movie_id = ?
        AND media_type = ?
        AND category = ?
      ''',
        whereArgs: [userId, movieId, mediaType, category.name],
      );

      if (localPosterPath == null || localPosterPath.isEmpty) {
        return null;
      }

      // التأكد أن الصورة لم تعد مستخدمة في أي تصنيف أو حساب آخر.
      final remainingItems = await txn.query(
        DatabaseHelper.libraryTable,
        columns: ['id'],
        where: 'local_poster_path = ?',
        whereArgs: [localPosterPath],
        limit: 1,
      );

      // لو لسه فيه عنصر بيستخدم الصورة، نحتفظ بيها.
      if (remainingItems.isNotEmpty) {
        return null;
      }

      return localPosterPath;
    });

    // حذف ملف الصورة بعد نجاح معاملة قاعدة البيانات.
    if (imagePathToDelete != null) {
      await LocalImageService.deleteImage(imagePathToDelete);
    }
  }

  @override
  Future<Map<LibraryCategory, int>> getLibraryCounts() async {
    // نبدأ كل التصنيفات بصفر.
    final counts = {for (final category in LibraryCategory.values) category: 0};

    final userId = _currentUserId;

    if (userId == null) return counts;

    final db = await databaseHelper.database;

    final result = await db.rawQuery(
      '''
    SELECT category, COUNT(*) AS total
    FROM ${DatabaseHelper.libraryTable}
    WHERE user_id = ?
    GROUP BY category
    ''',
      [userId],
    );

    for (final row in result) {
      final categoryName = row['category'] as String;

      final category = LibraryCategory.values.firstWhere(
        (item) => item.name == categoryName,
      );

      counts[category] = row['total'] as int;
    }

    return counts;
  }
}
