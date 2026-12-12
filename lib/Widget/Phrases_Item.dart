import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:german_app/Widget/favorite_button.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/models/phrases.dart';
import 'package:german_app/routes/app_routes.dart';

class PhraseItem extends StatefulWidget {
  final Phrase phrase;
  final String heroTagPrefix;

  const PhraseItem({
    super.key,
    required this.phrase,
    this.heroTagPrefix = 'list',
  });

  @override
  State<PhraseItem> createState() => _PhraseItemState();
}

class _PhraseItemState extends State<PhraseItem> {
  late final AudioPlayer _player;

  @override
  void initState() {
    super.initState();
    _player = AudioPlayer();
  }

  @override
  void dispose() {
    _player.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final favoriteItem = FavoriteItem.fromPhrase(widget.phrase);
    final heroTag = '${widget.heroTagPrefix}_${favoriteItem.id}';

    return GestureDetector(
      onTap: () {
        Navigator.pushNamed(
          context,
          AppRoutes.itemDetails,
          arguments: ItemDetailsArgs(
            item: favoriteItem,
            heroTag: heroTag,
          ),
        );
      },
      child: Container(
        padding: const EdgeInsets.all(10),
        margin: const EdgeInsets.symmetric(horizontal: 20),
        decoration: BoxDecoration(
          color: Colors.blueGrey[50],
          borderRadius: BorderRadius.circular(15),
          border: Border.all(color: Colors.blueGrey, width: 2),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Hero(
                    tag: heroTag,
                    child: Material(
                      type: MaterialType.transparency,
                      child: Text(
                        widget.phrase.Gm_name,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(height: 5),
                  Text(
                    widget.phrase.En_name,
                    style: const TextStyle(fontSize: 20, color: Colors.grey),
                  ),
                ],
              ),
            ),
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                FavoriteButton(
                  item: favoriteItem,
                  inactiveColor: Colors.blueGrey,
                  iconSize: 28,
                ),
                IconButton(
                  icon: const Icon(Icons.volume_up, color: Colors.blueGrey),
                  iconSize: 30,
                  onPressed: () {
                    _player.play(AssetSource(widget.phrase.Sound));
                  },
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
