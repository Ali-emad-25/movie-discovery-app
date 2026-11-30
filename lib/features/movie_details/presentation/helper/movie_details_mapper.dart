import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/movie_details/domain/entities/movie_details.dart';

extension MovieDetailsMapper on MovieDetails {
  Movie toMovie({String mediaType = 'movie'}) {
    return Movie(
      id: id,
      title: title,
      overview: overview,
      posterPath: posterPath,
      backdropPath: backdropPath,
      voteAverage: voteAverage,
      releaseDate: releaseDate,
      genreIds: const [],
      mediaType: mediaType,
    );
  }
}
