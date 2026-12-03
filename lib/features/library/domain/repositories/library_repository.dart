import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';

abstract class LibraryRepository {
  Future<List<LibraryItem>> getLibraryItems({
    required LibraryCategory category,
    String? mediaType,
  });

  Future<void> addToLibrary(LibraryItem item);

  Future<void> removeFromLibrary({
    required int movieId,
    required String mediaType,
    required LibraryCategory category,
  });

  Future<Map<LibraryCategory, int>> getLibraryCounts();
}
