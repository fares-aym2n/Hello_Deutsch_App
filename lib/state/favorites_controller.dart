import 'dart:collection';

import 'package:flutter/foundation.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/repositories/favorites_repository.dart';

/// Manages the user's persisted list of favorite words and phrases.
class FavoritesController extends ChangeNotifier {
  final FavoritesRepository _repository;

  final List<FavoriteItem> _favorites = [];
  bool _isLoaded = false;
  bool _disposed = false;

  FavoritesController(this._repository);

  UnmodifiableListView<FavoriteItem> get favorites =>
      UnmodifiableListView(_favorites);

  bool get isLoaded => _isLoaded;

  bool isFavorite(String id) => _favorites.any((item) => item.id == id);

  Future<void> loadFavorites() async {
    if (_isLoaded) return;
    final loaded = await _repository.loadFavorites();
    _favorites
      ..clear()
      ..addAll(loaded);
    _isLoaded = true;
    _safeNotify();
  }

  /// Toggles [item] in favorites and returns `true` if added, `false` if removed.
  Future<bool> toggleFavorite(FavoriteItem item) async {
    final existingIndex =
        _favorites.indexWhere((element) => element.id == item.id);
    final bool added;
    if (existingIndex >= 0) {
      _favorites.removeAt(existingIndex);
      added = false;
    } else {
      _favorites.add(item);
      added = true;
    }

    _safeNotify();
    await _repository.saveFavorites(_favorites);
    return added;
  }

  Future<void> removeFavorite(String id) async {
    final removedCount = _favorites.length;
    _favorites.removeWhere((element) => element.id == id);
    if (_favorites.length != removedCount) {
      _safeNotify();
      await _repository.saveFavorites(_favorites);
    }
  }

  void _safeNotify() {
    if (!_disposed) {
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
