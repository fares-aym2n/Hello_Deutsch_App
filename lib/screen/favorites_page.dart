import 'package:flutter/material.dart';
import 'package:german_app/Widget/List_Item.dart';
import 'package:german_app/Widget/Phrases_Item.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/state/app_scope.dart';

/// Displays all words and phrases saved by the user to Favorites.
class FavoritesPage extends StatelessWidget {
  const FavoritesPage({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.of(context).favoritesController;

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        toolbarHeight: 70,
        backgroundColor: AppColors.appBar,
        centerTitle: true,
        title: const Text(
          'Favorites',
          style: AppTextStyles.appBarTitle,
        ),
      ),
      body: ListenableBuilder(
        listenable: controller,
        builder: (context, _) {
          final favorites = controller.favorites;
          if (favorites.isEmpty) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 32),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      Icons.favorite_border,
                      size: 68,
                      color: AppColors.card,
                    ),
                    SizedBox(height: 16),
                    Text(
                      'No favorites yet',
                      style: TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.bold,
                        color: AppColors.appBar,
                      ),
                    ),
                    SizedBox(height: 8),
                    Text(
                      'Tap the heart icon on any word or phrase to save it here.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 16,
                        color: Colors.black54,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          return ListView.separated(
            padding: const EdgeInsets.symmetric(vertical: 20),
            itemCount: favorites.length,
            separatorBuilder: (_, __) => const SizedBox(height: 20),
            itemBuilder: (context, index) {
              final item = favorites[index];
              if (item.type == FavoriteItemType.phrase) {
                return PhraseItem(
                  phrase: item.toPhrase(),
                  heroTagPrefix: 'favorites',
                );
              }
              return List_Item(
                number: item.toNumber(),
                itemType: item.type,
                heroTagPrefix: 'favorites',
              );
            },
          );
        },
      ),
    );
  }
}
