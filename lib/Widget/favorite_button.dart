import 'package:flutter/material.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/state/app_scope.dart';

/// Heart icon button that toggles [item] in Favorites and shows a SnackBar.
class FavoriteButton extends StatelessWidget {
  final FavoriteItem item;
  final Color inactiveColor;
  final double iconSize;

  const FavoriteButton({
    super.key,
    required this.item,
    this.inactiveColor = Colors.black,
    this.iconSize = 28,
  });

  @override
  Widget build(BuildContext context) {
    final controller = AppScope.maybeOf(context)?.favoritesController;
    if (controller == null) {
      return IconButton(
        onPressed: null,
        icon: Icon(
          Icons.favorite_border,
          color: inactiveColor,
          size: iconSize,
        ),
      );
    }

    return ListenableBuilder(
      listenable: controller,
      builder: (context, _) {
        final isFav = controller.isFavorite(item.id);
        return IconButton(
          tooltip: isFav ? 'Remove from Favorites' : 'Add to Favorites',
          onPressed: () async {
            final added = await controller.toggleFavorite(item);
            if (!context.mounted) return;
            final messenger = ScaffoldMessenger.of(context);
            messenger.hideCurrentSnackBar();
            messenger.showSnackBar(
              SnackBar(
                content: Text(
                  added
                      ? 'Added "${item.germanName}" to Favorites'
                      : 'Removed "${item.germanName}" from Favorites',
                ),
                duration: const Duration(seconds: 2),
                behavior: SnackBarBehavior.floating,
              ),
            );
          },
          icon: Icon(
            isFav ? Icons.favorite : Icons.favorite_border,
            color: isFav ? Colors.redAccent : inactiveColor,
            size: iconSize,
          ),
        );
      },
    );
  }
}
