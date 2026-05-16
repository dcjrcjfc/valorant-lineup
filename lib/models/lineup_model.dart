import 'package:hive/hive.dart';
import '../utils/constants.dart';

part 'lineup_model.g.dart';

@HiveType(typeId: 2)
class LineupModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String heroId;

  @HiveField(2)
  final String mapId;

  @HiveField(3)
  final String title;

  @HiveField(4)
  final String description;

  @HiveField(5)
  final List<String> images;

  @HiveField(6)
  final int order;

  @HiveField(7)
  bool isFavorite;

  @HiveField(8)
  bool isMastered;

  @HiveField(9)
  final bool isPreset;

  @HiveField(10)
  final DateTime createdAt;

  @HiveField(11)
  DateTime updatedAt;

  @HiveField(12)
  final int side;

  @HiveField(13)
  final int site;

  LineupModel({
    required this.id,
    required this.heroId,
    required this.mapId,
    required this.title,
    required this.description,
    required this.images,
    required this.order,
    this.isFavorite = false,
    this.isMastered = false,
    this.isPreset = false,
    this.side = LineupSide.attack,
    this.site = LineupSite.a,
    DateTime? createdAt,
    DateTime? updatedAt,
  })  : createdAt = createdAt ?? DateTime.now(),
        updatedAt = updatedAt ?? DateTime.now();
}
