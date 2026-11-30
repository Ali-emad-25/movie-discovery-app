import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/repositories/library_repository.dart';

class GetLibraryCountsUseCase {
  final LibraryRepository repository;

  const GetLibraryCountsUseCase(this.repository);

  Future<Map<LibraryCategory, int>> call() {
    return repository.getLibraryCounts();
  }
}
