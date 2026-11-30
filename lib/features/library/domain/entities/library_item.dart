enum LibraryCategory { watchlist, history, favorites }

class LibraryItem {
  final int id;
  final String title;
  final String overview;
  final String? posterPath;
  final String? localPosterPath;
  final String? backdropPath;
  final double voteAverage;
  final String releaseDate;
  final List<int> genreIds;
  final String mediaType;
  final LibraryCategory category;
  final String createdAt;

  const LibraryItem({
    required this.id,
    required this.title,
    required this.overview,
    this.posterPath,
    this.localPosterPath,
    this.backdropPath,
    required this.voteAverage,
    required this.releaseDate,
    required this.genreIds,
    required this.mediaType,
    required this.category,
    required this.createdAt,
  });

  bool get isTvShow => mediaType == 'tv';

  String get posterUrl =>
      posterPath != null ? 'https://image.tmdb.org/t/p/w500$posterPath' : '';

  String get backdropUrl => backdropPath != null
      ? 'https://image.tmdb.org/t/p/original$backdropPath'
      : '';

  String get releaseYear {
    if (releaseDate.isEmpty) return '';
    return releaseDate.split('-').first;
  }

  String get ratingFormatted => voteAverage.toStringAsFixed(1);
}
