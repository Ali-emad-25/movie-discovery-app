import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/repositories/library_repository.dart';

class RemoveFromLibraryUseCase {
  final LibraryRepository repository;

  const RemoveFromLibraryUseCase(this.repository);

  Future<void> call({
    required int movieId,
    required String mediaType,
    required LibraryCategory category,
  }) {
    return repository.removeFromLibrary(
      movieId: movieId,
      mediaType: mediaType,
      category: category,
    );
  }
}
