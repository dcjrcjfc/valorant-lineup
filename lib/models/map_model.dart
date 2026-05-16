import 'package:hive/hive.dart';

part 'map_model.g.dart';

@HiveType(typeId: 1)
class MapModel extends HiveObject {
  @HiveField(0)
  final String id;

  @HiveField(1)
  final String name;

  @HiveField(2)
  final String image;

  @HiveField(3)
  final String sites; // 'ab' 或 'abc'，表示该地图有哪些包点

  MapModel({
    required this.id,
    required this.name,
    required this.image,
    this.sites = 'ab',
  });
}
