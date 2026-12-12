
import 'package:audioplayers/audioplayers.dart';
import 'package:flutter/material.dart';
import 'package:german_app/Widget/app_theme.dart';
import 'package:german_app/Widget/favorite_button.dart';
import 'package:german_app/models/favorite_item.dart';

class ItemDetailsPage extends StatefulWidget {
  final FavoriteItem item;
  final String heroTag;

  const ItemDetailsPage({
    super.key,
    required this.item,
    required this.heroTag,
  });

  @override
  State<ItemDetailsPage> createState() => _ItemDetailsPageState();
}

class _ItemDetailsPageState extends State<ItemDetailsPage> {
  final AudioPlayer audioPlayer = AudioPlayer();

  // Play word pronunciation
  void playAudio() {
    audioPlayer.play(AssetSource(widget.item.sound));
  }

  @override
  void dispose() {
    audioPlayer.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final item = widget.item;
    final hasImage = item.image != null && item.image!.isNotEmpty;

    return Scaffold(
      backgroundColor: AppColors.background,

      // App Bar
      appBar: AppBar(
        title: Text(item.type.label),
        centerTitle: true,
        backgroundColor: AppColors.appBar,
        toolbarHeight: 70,
      ),

      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              children: [
                const SizedBox(height: 20),

                // Image or German word
                if (hasImage)
                  Hero(
                    tag: widget.heroTag,
                    child: Image.asset(
                      item.image!,
                      width: 180,
                      height: 180,
                      fit: BoxFit.contain,
                    ),
                  )
                else
                  Hero(
                    tag: widget.heroTag,
                    child: Material(
                      color: Colors.transparent,
                      child: Text(
                        item.germanName,
                        style: const TextStyle(
                          fontSize: 32,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                      ),
                    ),
                  ),

                const SizedBox(height: 28),

                // German and English names
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(24),
                  decoration: BoxDecoration(
                    color: AppColors.card,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Column(
                    children: [
                      Text(
                        item.germanName,
                        style: const TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.bold,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        item.englishName,
                        style: const TextStyle(
                          fontSize: 24,
                          color: Colors.white,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 28),

                // Audio and Favorite buttons
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: playAudio,
                      icon: const Icon(Icons.volume_up),
                      label: const Text('Pronounce'),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.appBar,
                        foregroundColor: Colors.white,
                      ),
                    ),

                    const SizedBox(width: 16),

                    FavoriteButton(
                      item: item,
                      inactiveColor: AppColors.appBar,
                      iconSize: 30,
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
