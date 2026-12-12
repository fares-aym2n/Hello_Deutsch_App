import 'dart:convert';

import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/services/local_storage_service.dart';

/// Repository handling local persistence and deduplication of [FavoriteItem]s.
class FavoritesRepository {
  static const String _storageKey = 'favorite_items_v1';

  final LocalStorageService _storage;

  const FavoritesRepository(this._storage);

  Future<List<FavoriteItem>> loadFavorites() async {
    final raw = await _storage.getString(_storageKey);
    if (raw == null || raw.isEmpty) {
      return [];
    }

    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      final seenIds = <String>{};
      final items = <FavoriteItem>[];

      for (final entry in decoded.whereType<Map<String, dynamic>>()) {
        final item = FavoriteItem.fromJson(entry);
        if (item.id.isNotEmpty && seenIds.add(item.id)) {
          items.add(item);
        }
      }
      return items;
    } catch (_) {
      return [];
    }
  }

  Future<void> saveFavorites(List<FavoriteItem> items) async {
    final seenIds = <String>{};
    final uniqueItems = <Map<String, dynamic>>[];

    for (final item in items) {
      if (item.id.isNotEmpty && seenIds.add(item.id)) {
        uniqueItems.add(item.toJson());
      }
    }

    await _storage.setString(_storageKey, jsonEncode(uniqueItems));
  }
}
