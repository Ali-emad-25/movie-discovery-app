import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/repositories/library_repository.dart';

class GetLibraryItemsUseCase {
  final LibraryRepository repository;

  const GetLibraryItemsUseCase(this.repository);

  Future<List<LibraryItem>> call({
    required LibraryCategory category,
    String? mediaType,
  }) {
    return repository.getLibraryItems(category: category, mediaType: mediaType);
  }
}
