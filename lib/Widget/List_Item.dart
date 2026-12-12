import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/Widget/favorite_button.dart';
import 'package:german_app/models/favorite_item.dart';
import 'package:german_app/models/number.dart';
import 'package:german_app/routes/app_routes.dart';

class ListItem extends StatefulWidget {
  const ListItem({
    super.key,
    required this.number,
    this.itemType = FavoriteItemType.number,
    this.heroTagPrefix = 'list',
  });

  final Number number;
  final FavoriteItemType itemType;
  final String heroTagPrefix;

  @override
  State<ListItem> createState() => _ListItemState();
}

class _ListItemState extends State<ListItem> {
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
    final favoriteItem = FavoriteItem.fromNumber(
      widget.number,
      type: widget.itemType,
    );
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
      child: ClipRRect(
        borderRadius: BorderRadius.circular(20),
        child: Container(
          color: AppColors.card,
          height: 100,
          child: Row(
            children: [
              Hero(
                tag: heroTag,
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(999),
                child: Container(
                    color: AppColors.imageBackground,
                    child: Image.asset(widget.number.Image!),
                  ),
                ),
              ),
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.only(left: 15),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.number.Gm_name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontSize: 25, color: Colors.white),
                      ),
                      Text(
                        widget.number.En_name!,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style:
                            const TextStyle(fontSize: 25, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              FavoriteButton(
                item: favoriteItem,
                inactiveColor: Colors.black,
                iconSize: 30,
              ),
              IconButton(
                onPressed: () async {
                  await _player.play(AssetSource(widget.number.Sound));
                },
                icon: const Icon(
                  Icons.volume_up,
                  color: Colors.black,
                  size: 35,
                ),
              ),
              const SizedBox(width: 10),
            ],
          ),
        ),
      ),
    );
  }
}
