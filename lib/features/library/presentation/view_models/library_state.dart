import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';

enum LibraryStatus { initial, loading, success, failure }

enum LibraryMediaFilter { all, movies, tvShows }

extension LibraryMediaFilterExtension on LibraryMediaFilter {
  String? get mediaType {
    switch (this) {
      case LibraryMediaFilter.all:
        return null;
      case LibraryMediaFilter.movies:
        return 'movie';
      case LibraryMediaFilter.tvShows:
        return 'tv';
    }
  }
}

class LibraryState {
  final LibraryStatus status;
  final LibraryCategory selectedCategory;
  final LibraryMediaFilter selectedFilter;
  final List<LibraryItem> items;
  final String? errorMessage;

  final Set<String> favoriteIds;
  final bool favoritesLoaded;

  final Set<String> watchlistIds;
  final bool watchlistLoaded;

  final Set<String> historyIds;
  final bool historyLoaded;

  const LibraryState({
    this.status = LibraryStatus.initial,
    this.selectedCategory = LibraryCategory.watchlist,
    this.selectedFilter = LibraryMediaFilter.all,
    this.items = const [],
    this.errorMessage,
    this.favoriteIds = const {},
    this.favoritesLoaded = false,
    this.watchlistIds = const {},
    this.watchlistLoaded = false,
    this.historyIds = const {},
    this.historyLoaded = false,
  });

  bool isFavorite(int id, String mediaType) =>
      favoriteIds.contains('$mediaType-$id');

  bool isInWatchlist(int id, String mediaType) =>
      watchlistIds.contains('$mediaType-$id');

  bool isInHistory(int id, String mediaType) =>
      historyIds.contains('$mediaType-$id');

  LibraryState copyWith({
    LibraryStatus? status,
    LibraryCategory? selectedCategory,
    LibraryMediaFilter? selectedFilter,
    List<LibraryItem>? items,
    String? errorMessage,
    bool clearErrorMessage = false,
    Set<String>? favoriteIds,
    bool? favoritesLoaded,
    Set<String>? watchlistIds,
    bool? watchlistLoaded,
    Set<String>? historyIds,
    bool? historyLoaded,
  }) {
    return LibraryState(
      status: status ?? this.status,
      selectedCategory: selectedCategory ?? this.selectedCategory,
      selectedFilter: selectedFilter ?? this.selectedFilter,
      items: items ?? this.items,
      errorMessage: clearErrorMessage
          ? null
          : errorMessage ?? this.errorMessage,
      favoriteIds: favoriteIds ?? this.favoriteIds,
      favoritesLoaded: favoritesLoaded ?? this.favoritesLoaded,
      watchlistIds: watchlistIds ?? this.watchlistIds,
      watchlistLoaded: watchlistLoaded ?? this.watchlistLoaded,
      historyIds: historyIds ?? this.historyIds,
      historyLoaded: historyLoaded ?? this.historyLoaded,
    );
  }
}
