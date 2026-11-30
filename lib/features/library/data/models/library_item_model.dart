import 'dart:convert';

import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';

class LibraryItemModel extends LibraryItem {
  const LibraryItemModel({
    required super.id,
    required super.title,
    required super.overview,
    super.posterPath,
    super.localPosterPath,
    super.backdropPath,
    required super.voteAverage,
    required super.releaseDate,
    required super.genreIds,
    required super.mediaType,
    required super.category,
    required super.createdAt,
  });

  factory LibraryItemModel.fromMap(Map<String, dynamic> map) {
    return LibraryItemModel(
      id: map['movie_id'] as int,
      title: map['title'] as String,
      overview: map['overview'] as String? ?? '',
      posterPath: map['poster_path'] as String?,
      localPosterPath: map['local_poster_path'] as String?,
      backdropPath: map['backdrop_path'] as String?,
      voteAverage: (map['vote_average'] as num?)?.toDouble() ?? 0.0,
      releaseDate: map['release_date'] as String? ?? '',
      genreIds: (jsonDecode(map['genre_ids'] as String) as List)
          .map((id) => id as int)
          .toList(),
      mediaType: map['media_type'] as String,
      category: LibraryCategory.values.firstWhere(
        (category) => category.name == map['category'],
      ),
      createdAt: map['created_at'] as String,
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'movie_id': id,
      'title': title,
      'overview': overview,
      'poster_path': posterPath,
      'local_poster_path': localPosterPath,
      'backdrop_path': backdropPath,
      'vote_average': voteAverage,
      'release_date': releaseDate,
      'genre_ids': jsonEncode(genreIds),
      'media_type': mediaType,
      'category': category.name,
      'created_at': createdAt,
    };
  }

  factory LibraryItemModel.fromEntity(LibraryItem item) {
    return LibraryItemModel(
      id: item.id,
      title: item.title,
      overview: item.overview,
      posterPath: item.posterPath,
      localPosterPath: item.localPosterPath,
      backdropPath: item.backdropPath,
      voteAverage: item.voteAverage,
      releaseDate: item.releaseDate,
      genreIds: item.genreIds,
      mediaType: item.mediaType,
      category: item.category,
      createdAt: item.createdAt,
    );
  }
}
