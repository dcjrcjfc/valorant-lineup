import 'package:hive/hive.dart';

part 'hero_model.g.dart';

@HiveType(typeId: 0)
class HeroModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String icon;

  @HiveField(3)
  final DateTime createdAt;

  HeroModel({
    required this.id,
    required this.name,
    required this.icon,
    DateTime? createdAt,
  }) : createdAt = createdAt ?? DateTime.now();
}
