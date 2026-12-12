import 'package:german_app/models/number.dart';
import 'package:german_app/models/phrases.dart';

/// Identifies which learning category a favorite item belongs to.
enum FavoriteItemType {
  number('Numbers'),
  familyMember('Family Members'),
  color('Colors'),
  phrase('Phrases');

  final String label;
  const FavoriteItemType(this.label);

  static FavoriteItemType fromName(String? value) {
    return FavoriteItemType.values.firstWhere(
      (type) => type.name == value,
      orElse: () => FavoriteItemType.number,
    );
  }
}

/// Unified model representing any favorited German vocabulary item or phrase.
class FavoriteItem {
  final String id;
  final String germanName;
  final String englishName;
  final String sound;
  final String? image;
  final FavoriteItemType type;

  const FavoriteItem({
    required this.id,
    required this.germanName,
    required this.englishName,
    required this.sound,
    required this.type,
    this.image,
  });

  factory FavoriteItem.fromNumber(
    Number number, {
    FavoriteItemType type = FavoriteItemType.number,
  }) {
    final german = number.Gm_name ?? '';
    final english = number.En_name ?? '';
    return FavoriteItem(
      id: buildId(type: type, sound: number.Sound, germanName: german),
      germanName: german,
      englishName: english,
      sound: number.Sound,
      image: number.Image,
      type: type,
    );
  }

  factory FavoriteItem.fromPhrase(Phrase phrase) {
    return FavoriteItem(
      id: buildId(
        type: FavoriteItemType.phrase,
        sound: phrase.Sound,
        germanName: phrase.Gm_name,
      ),
      germanName: phrase.Gm_name,
      englishName: phrase.En_name,
      sound: phrase.Sound,
      type: FavoriteItemType.phrase,
    );
  }

  factory FavoriteItem.fromJson(Map<String, dynamic> json) {
    final type = FavoriteItemType.fromName(json['type'] as String?);
    final germanName = json['germanName'] as String? ?? '';
    final sound = json['sound'] as String? ?? '';
    return FavoriteItem(
      id: json['id'] as String? ??
          buildId(type: type, sound: sound, germanName: germanName),
      germanName: germanName,
      englishName: json['englishName'] as String? ?? '',
      sound: sound,
      image: json['image'] as String?,
      type: type,
    );
  }

  static String buildId({
    required FavoriteItemType type,
    required String sound,
    required String germanName,
  }) {
    return '${type.name}::$sound::$germanName';
  }

  Number toNumber() {
    return Number(
      Sound: sound,
      Image: image,
      Gm_name: germanName,
      En_name: englishName,
    );
  }

  Phrase toPhrase() {
    return Phrase(
      Gm_name: germanName,
      En_name: englishName,
      Sound: sound,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'germanName': germanName,
      'englishName': englishName,
      'sound': sound,
      'image': image,
      'type': type.name,
    };
  }
}
