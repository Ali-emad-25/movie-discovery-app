import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:movie_discovery_app/features/home/home_tab/domain/entities/movie.dart';
import 'package:movie_discovery_app/features/library/domain/entities/library_item.dart';
import 'package:movie_discovery_app/features/library/domain/use_cases/add_to_library_usecase.dart';
import 'package:movie_discovery_app/features/library/domain/use_cases/get_library_items_usecase.dart';
import 'package:movie_discovery_app/features/library/domain/use_cases/remove_from_library_usecase.dart';
import 'package:movie_discovery_app/features/library/presentation/helper/movie_library_mapper.dart';

import 'library_state.dart';

class LibraryCubit extends Cubit<LibraryState> {
  final GetLibraryItemsUseCase getLibraryItemsUseCase;
  final AddToLibraryUseCase addToLibraryUseCase;
  final RemoveFromLibraryUseCase removeFromLibraryUseCase;

  String? _activeUserId;
  int _requestId = 0;

  LibraryCubit({
    required this.getLibraryItemsUseCase,
    required this.addToLibraryUseCase,
    required this.removeFromLibraryUseCase,
  }) : super(const LibraryState());

  bool get _hasUser => _activeUserId != null;

  // Called whenever the authenticated user changes.
  Future<void> onUserChanged({required String? userId}) async {
    if (_activeUserId == userId) return;

    _activeUserId = userId;
    final requestId = ++_requestId;

    emit(const LibraryState());

    // Guest or logged-out user.
    if (userId == null) return;

    await Future.wait([
      loadFavorites(),
      loadWatchlist(),
      loadHistory(),
      loadItems(),
    ]);

    if (isClosed || requestId != _requestId) return;
  }

  Future<void> loadItems() async {
    if (!_hasUser) return;

    final requestId = _requestId;
    emit(
      state.copyWith(status: LibraryStatus.loading, clearErrorMessage: true),
    );

    try {
      final items = await getLibraryItemsUseCase(
        category: state.selectedCategory,
        mediaType: state.selectedFilter.mediaType,
      );

      if (isClosed || requestId != _requestId) return;

      emit(state.copyWith(status: LibraryStatus.success, items: items));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;

      emit(
        state.copyWith(
          status: LibraryStatus.failure,
          errorMessage: e.toString(),
        ),
      );
    }
  }

  Future<void> loadFavorites() async {
    if (!_hasUser) return;

    final requestId = _requestId;

    try {
      final favorites = await getLibraryItemsUseCase(
        category: LibraryCategory.favorites,
      );

      if (isClosed || requestId != _requestId) return;

      final favoriteIds = favorites
          .map((item) => '${item.mediaType}-${item.id}')
          .toSet();

      emit(state.copyWith(favoriteIds: favoriteIds, favoritesLoaded: true));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;

      emit(state.copyWith(favoritesLoaded: false, errorMessage: e.toString()));
    }
  }

  Future<bool> toggleFavorite(Movie movie) async {
    if (!_hasUser) return false;

    final requestId = _requestId;
    final key = '${movie.mediaType}-${movie.id}';
    final isAlreadyFavorite = state.favoriteIds.contains(key);

    try {
      if (isAlreadyFavorite) {
        await removeFromLibraryUseCase(
          movieId: movie.id,
          mediaType: movie.mediaType,
          category: LibraryCategory.favorites,
        );
      } else {
        await addToLibraryUseCase(
          movie.toLibraryItem(category: LibraryCategory.favorites),
        );
      }

      if (isClosed || requestId != _requestId) return false;

      final updatedFavorites = Set<String>.from(state.favoriteIds);

      if (isAlreadyFavorite) {
        updatedFavorites.remove(key);
      } else {
        updatedFavorites.add(key);
      }

      emit(
        state.copyWith(favoriteIds: updatedFavorites, favoritesLoaded: true),
      );

      if (state.selectedCategory == LibraryCategory.favorites) {
        await loadItems();
      }

      return true;
    } catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
      return false;
    }
  }

  Future<void> loadWatchlist() async {
    if (!_hasUser) return;

    final requestId = _requestId;

    try {
      final items = await getLibraryItemsUseCase(
        category: LibraryCategory.watchlist,
      );

      if (isClosed || requestId != _requestId) return;

      final watchlistIds = items
          .map((item) => '${item.mediaType}-${item.id}')
          .toSet();

      emit(state.copyWith(watchlistIds: watchlistIds, watchlistLoaded: true));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;

      emit(state.copyWith(watchlistLoaded: false, errorMessage: e.toString()));
    }
  }

  Future<bool> toggleWatchlist(Movie movie) async {
    if (!_hasUser) return false;

    final requestId = _requestId;
    final key = '${movie.mediaType}-${movie.id}';
    final isAlreadyInWatchlist = state.watchlistIds.contains(key);

    try {
      if (isAlreadyInWatchlist) {
        await removeFromLibraryUseCase(
          movieId: movie.id,
          mediaType: movie.mediaType,
          category: LibraryCategory.watchlist,
        );
      } else {
        await addToLibraryUseCase(
          movie.toLibraryItem(category: LibraryCategory.watchlist),
        );
      }

      if (isClosed || requestId != _requestId) return false;

      final updatedWatchlist = Set<String>.from(state.watchlistIds);

      if (isAlreadyInWatchlist) {
        updatedWatchlist.remove(key);
      } else {
        updatedWatchlist.add(key);
      }

      emit(
        state.copyWith(watchlistIds: updatedWatchlist, watchlistLoaded: true),
      );

      if (state.selectedCategory == LibraryCategory.watchlist) {
        await loadItems();
      }

      return true;
    } catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
      return false;
    }
  }

  Future<void> loadHistory() async {
    if (!_hasUser) return;

    final requestId = _requestId;

    try {
      final items = await getLibraryItemsUseCase(
        category: LibraryCategory.history,
      );

      if (isClosed || requestId != _requestId) return;

      final historyIds = items
          .map((item) => '${item.mediaType}-${item.id}')
          .toSet();

      emit(state.copyWith(historyIds: historyIds, historyLoaded: true));
    } catch (e) {
      if (isClosed || requestId != _requestId) return;

      emit(state.copyWith(historyLoaded: false, errorMessage: e.toString()));
    }
  }

  Future<bool> toggleHistory(Movie movie) async {
    if (!_hasUser) return false;

    final requestId = _requestId;
    final key = '${movie.mediaType}-${movie.id}';
    final isAlreadyInHistory = state.historyIds.contains(key);

    try {
      if (isAlreadyInHistory) {
        await removeFromLibraryUseCase(
          movieId: movie.id,
          mediaType: movie.mediaType,
          category: LibraryCategory.history,
        );
      } else {
        await addToLibraryUseCase(
          movie.toLibraryItem(category: LibraryCategory.history),
        );
      }

      if (isClosed || requestId != _requestId) return false;

      final updatedHistory = Set<String>.from(state.historyIds);

      if (isAlreadyInHistory) {
        updatedHistory.remove(key);
      } else {
        updatedHistory.add(key);
      }

      emit(state.copyWith(historyIds: updatedHistory, historyLoaded: true));

      if (state.selectedCategory == LibraryCategory.history) {
        await loadItems();
      }

      return true;
    } catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(state.copyWith(errorMessage: e.toString()));
      }
      return false;
    }
  }

  Future<void> changeCategory(LibraryCategory category) async {
    if (!_hasUser) return;

    emit(
      state.copyWith(
        selectedCategory: category,
        selectedFilter: LibraryMediaFilter.all,
        status: LibraryStatus.loading,
      ),
    );

    await loadItems();
  }

  Future<void> changeFilter(LibraryMediaFilter filter) async {
    if (!_hasUser) return;

    emit(state.copyWith(selectedFilter: filter, status: LibraryStatus.loading));

    await loadItems();
  }

  Future<void> removeItem(LibraryItem item) async {
    if (!_hasUser) return;

    final requestId = _requestId;

    try {
      await removeFromLibraryUseCase(
        movieId: item.id,
        mediaType: item.mediaType,
        category: item.category,
      );

      if (isClosed || requestId != _requestId) return;

      final key = '${item.mediaType}-${item.id}';

      if (item.category == LibraryCategory.favorites) {
        final updated = Set<String>.from(state.favoriteIds)..remove(key);
        emit(state.copyWith(favoriteIds: updated));
      } else if (item.category == LibraryCategory.watchlist) {
        final updated = Set<String>.from(state.watchlistIds)..remove(key);
        emit(state.copyWith(watchlistIds: updated));
      } else if (item.category == LibraryCategory.history) {
        final updated = Set<String>.from(state.historyIds)..remove(key);
        emit(state.copyWith(historyIds: updated));
      }

      await loadItems();
    } catch (e) {
      if (!isClosed && requestId == _requestId) {
        emit(
          state.copyWith(
            status: LibraryStatus.failure,
            errorMessage: e.toString(),
          ),
        );
      }
    }
  }
}
