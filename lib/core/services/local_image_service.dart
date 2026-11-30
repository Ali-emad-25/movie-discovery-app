import 'dart:io';

import 'package:http/http.dart' as http;
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class LocalImageService {
  static Future<Directory> get _appDirectory async {
    return getApplicationDocumentsDirectory();
  }

  // ==================== Save Poster ====================

  static Future<String?> savePoster({
    required String imageUrl,
    required int movieId,
    required String mediaType,
    bool forceRefresh = false,
  }) async {
    return _saveImage(
      imageUrl: imageUrl,
      folderName: 'movie_images',
      fileName: 'poster_${movieId}_$mediaType',
      forceRefresh: forceRefresh,
    );
  }

  // ==================== Save Profile Image ====================

  static Future<String?> saveProfileImage({
    required String imageUrl,
    required String userId,
    bool forceRefresh = false,
  }) async {
    return _saveImage(
      imageUrl: imageUrl,
      folderName: 'profile_images',
      fileName: 'user_$userId',
      forceRefresh: forceRefresh,
    );
  }

  // ==================== Save Image ====================

  static Future<String?> _saveImage({
    required String imageUrl,
    required String folderName,
    required String fileName,
    bool forceRefresh = false,
  }) async {
    if (imageUrl.trim().isEmpty) return null;

    try {
      final directory = await _appDirectory;

      final imageDirectory = Directory(p.join(directory.path, folderName));

      if (!await imageDirectory.exists()) {
        await imageDirectory.create(recursive: true);
      }

      final extension = _getImageExtension(imageUrl);

      final filePath = p.join(imageDirectory.path, '$fileName.$extension');

      final imageFile = File(filePath);

      // لو الصورة موجودة بالفعل، مش هننزلها تاني.
      if (!forceRefresh && await imageFile.exists()) {
        if (await imageFile.length() > 0) {
          return imageFile.path;
        }
      }

      final response = await http
          .get(Uri.parse(imageUrl))
          .timeout(const Duration(seconds: 20));

      if (response.statusCode != 200 || response.bodyBytes.isEmpty) {
        return null;
      }

      // نحفظ الصورة في ملف مؤقت أولًا لتجنب الملفات غير المكتملة.
      final tempFile = File('$filePath.tmp');

      await tempFile.writeAsBytes(response.bodyBytes, flush: true);

      if (await imageFile.exists()) {
        await imageFile.delete();
      }

      final savedFile = await tempFile.rename(filePath);

      return savedFile.path;
    } catch (e) {
      return null;
    }
  }

  // ==================== Image Extension ====================

  static String _getImageExtension(String imageUrl) {
    final uri = Uri.tryParse(imageUrl);

    final extension = uri == null ? '' : p.extension(uri.path).toLowerCase();

    const supportedExtensions = ['.jpg', '.jpeg', '.png', '.webp'];

    if (supportedExtensions.contains(extension)) {
      return extension;
    }

    return '.jpg';
  }

  // ==================== Delete Image ====================

  static Future<void> deleteImage(String? imagePath) async {
    if (imagePath == null || imagePath.isEmpty) return;

    try {
      final file = File(imagePath);

      if (await file.exists()) {
        await file.delete();
      }
    } catch (e) {
      // تجاهل الخطأ لو الملف غير موجود أو تعذر حذفه.
    }
  }
}
