import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/repositories/library_repository.dart';

class AddToLibraryUseCase {
  final LibraryRepository repository;

  const AddToLibraryUseCase(this.repository);

  Future<void> call(LibraryItem item) {
    return repository.addToLibrary(item);
  }
}
