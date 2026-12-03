import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';

extension MovieLibraryMapper on Movie {
  LibraryItem toLibraryItem({required LibraryCategory category}) {
    return LibraryItem(
      id: id,
      title: title,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      voteAverage: voteAverage,
      releaseDate: releaseDate,
      genreIds: genreIds,
      mediaType: mediaType,
      category: category,
      createdAt: DateTime.now().toIso8601String(),
    );
  }
}

extension LibraryItemMapper on LibraryItem {
  Movie toMovie() {
    return Movie(
      id: id,
      title: title,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      voteAverage: voteAverage,
      releaseDate: releaseDate,
      genreIds: genreIds,
      mediaType: mediaType,
    );
  }
}
