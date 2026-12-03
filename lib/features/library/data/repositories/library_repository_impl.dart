import 'package:movie_discovery_app/features/library/data/data_sources/library_local_data_source.dart';
import 'package:movie_discovery_app/features/library/data/models/library_item_model.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/repositories/library_repository.dart';

class LibraryRepositoryImpl implements LibraryRepository {
  final LibraryLocalDataSource localDataSource;

  const LibraryRepositoryImpl(this.localDataSource);

  @override
  Future<List<LibraryItem>> getLibraryItems({
    required LibraryCategory category,
    String? mediaType,
  }) {
    return localDataSource.getLibraryItems(
      category: category,
      mediaType: mediaType,
    );
  }

  @override
  Future<void> addToLibrary(LibraryItem item) {
    final model = LibraryItemModel.fromEntity(item);

    return localDataSource.addToLibrary(model);
  }

  @override
  Future<void> removeFromLibrary({
    required int movieId,
    required String mediaType,
    required LibraryCategory category,
  }) {
    return localDataSource.removeFromLibrary(
      movieId: movieId,
      mediaType: mediaType,
      category: category,
    );
  }

  @override
  Future<Map<LibraryCategory, int>> getLibraryCounts() {
    return localDataSource.getLibraryCounts();
  }
}
