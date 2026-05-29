import 'package:hive_flutter/hive_flutter.dart';
import '../models/hero_model.dart';
import '../models/map_model.dart';
import '../models/lineup_model.dart';
import '../models/search_result.dart';
import '../utils/constants.dart';

class DatabaseService {
  static const String heroesBox = 'heroes';
  static const String mapsBox = 'maps';
  static const String lineupsBox = 'lineups';
  static const String metaBox = 'meta';
  static const int _presetVersion = 7; // 预置数据版本号，更新预置数据时递增
  static const String _selectedHeroIdsKey = 'selectedHeroIds';

  // 初始化 Hive
  static Future<void> init() async {
    await Hive.initFlutter();

    // 注册 TypeAdapter
    Hive.registerAdapter(HeroModelAdapter());
    Hive.registerAdapter(MapModelAdapter());
    Hive.registerAdapter(LineupModelAdapter());

    // 检查版本，旧版本先删除数据格式不兼容的 Box
    final metaBoxTemp = await Hive.openBox(metaBox);
    final storedVersion = metaBoxTemp.get('presetVersion', defaultValue: 0) as int;
    if (storedVersion < _presetVersion) {
      await Hive.deleteBoxFromDisk(mapsBox);
    }

    // 打开 Box
    await Hive.openBox<HeroModel>(heroesBox);
    await Hive.openBox<MapModel>(mapsBox);
    await Hive.openBox<LineupModel>(lineupsBox);

    await _initPresetData();
  }

  // 加载预置数据，版本号变化时刷新
  static Future<void> _initPresetData() async {
    final meta = Hive.box(metaBox);
    final storedVersion = meta.get('presetVersion', defaultValue: 0) as int;

    if (storedVersion < _presetVersion) {
      // 清空旧预置数据，重新加载
      await heroes.clear();
      await maps.clear();
      // 用户添加的点位保留，不清空 lineups

      for (final h in PresetHeroes.heroes) {
        await addHero(HeroModel(
          id: h['id']!,
          name: h['name']!,
          icon: h['icon']!,
        ));
      }
      for (final m in PresetMaps.maps) {
        await addMap(MapModel(
          id: m['id']!,
          name: m['name']!,
          image: m['image']!,
          sites: m['sites'] ?? 'ab',
        ));
      }
      await meta.put('presetVersion', _presetVersion);
    }
  }

  // 获取 Box
  static Box<HeroModel> get heroes => Hive.box<HeroModel>(heroesBox);
  static Box<MapModel> get maps => Hive.box<MapModel>(mapsBox);
  static Box<LineupModel> get lineups => Hive.box<LineupModel>(lineupsBox);

  // 英雄 CRUD
  static List<HeroModel> getAllHeroes() => heroes.values.toList();

  static List<String> getSelectedHeroIds() {
    final meta = Hive.box(metaBox);
    final stored = meta.get(_selectedHeroIdsKey);
    if (stored is List) {
      return stored.cast<String>();
    }
    final defaultIds = PresetHeroes.defaultSelectedHeroIds;
    meta.put(_selectedHeroIdsKey, defaultIds);
    return defaultIds;
  }

  static List<HeroModel> getSelectedHeroes() {
    final selectedIds = getSelectedHeroIds();
    return selectedIds
        .map((id) => getHero(id))
        .whereType<HeroModel>()
        .toList();
  }

  static List<HeroModel> getUnselectedHeroes() {
    final selectedIds = getSelectedHeroIds().toSet();
    return getAllHeroes()
        .where((hero) => !selectedIds.contains(hero.id))
        .toList()
      ..sort((a, b) => a.name.compareTo(b.name));
  }

  static HeroModel? getHero(String id) => heroes.get(id);

  static Future<void> addHero(HeroModel hero) => heroes.put(hero.id, hero);

  static Future<void> selectHero(String id) async {
    if (getHero(id) == null) return;
    final selectedIds = getSelectedHeroIds();
    if (selectedIds.contains(id)) return;
    await Hive.box(metaBox).put(_selectedHeroIdsKey, [...selectedIds, id]);
  }

  // 地图 CRUD
  static List<MapModel> getAllMaps() => maps.values.toList();

  static MapModel? getMap(String id) => maps.get(id);

  static Future<void> addMap(MapModel map) => maps.put(map.id, map);

  // 点位 CRUD
  static LineupModel? getLineupById(String id) => lineups.get(id);
  static List<LineupModel> getLineupsByHeroAndMap(
      String heroId, String mapId) {
    return lineups.values
        .where((l) => l.heroId == heroId && l.mapId == mapId)
        .toList()
      ..sort((a, b) => a.order.compareTo(b.order));
  }

  static List<LineupModel> getFavorites() {
    return lineups.values.where((l) => l.isFavorite).toList();
  }

  static List<LineupModel> searchLineups(String keyword) {
    final lower = keyword.toLowerCase();
    return lineups.values
        .where((l) =>
            l.title.toLowerCase().contains(lower) ||
            l.description.toLowerCase().contains(lower))
        .toList();
  }

  static Future<void> addLineup(LineupModel lineup) =>
      lineups.put(lineup.id, lineup);

  static Future<void> updateLineup(LineupModel lineup) {
    lineup.updatedAt = DateTime.now();
    return lineups.put(lineup.id, lineup);
  }

  static Future<void> deleteLineup(String id) => lineups.delete(id);

  static Future<void> updateLineupOrder(String id, int order) async {
    final lineup = lineups.get(id);
    if (lineup != null) {
      lineup.updatedAt = DateTime.now();
      // order 字段是 final 的，HiveObject 直接修改 Hive 内部存储
      // 需要重新 put 一个新实例
      await lineups.put(id, LineupModel(
        id: lineup.id,
        heroId: lineup.heroId,
        mapId: lineup.mapId,
        title: lineup.title,
        description: lineup.description,
        images: lineup.images,
        order: order,
        isFavorite: lineup.isFavorite,
        isMastered: lineup.isMastered,
        isPreset: lineup.isPreset,
        side: lineup.side,
        site: lineup.site,
        createdAt: lineup.createdAt,
      ));
    }
  }

  // 统一搜索（英雄+地图+点位）
  static List<SearchResult> searchAll(String keyword) {
    if (keyword.isEmpty) return [];
    final lower = keyword.toLowerCase();
    final results = <SearchResult>[];

    // 搜索英雄
    for (final hero in heroes.values) {
      if (hero.name.toLowerCase().contains(lower)) {
        results.add(SearchResult(
          type: SearchResultType.hero,
          id: hero.id,
          title: hero.name,
          subtitle: '英雄',
          heroId: hero.id,
        ));
      }
    }

    // 搜索地图
    for (final map in maps.values) {
      if (map.name.toLowerCase().contains(lower)) {
        results.add(SearchResult(
          type: SearchResultType.map,
          id: map.id,
          title: map.name,
          subtitle: '地图',
          mapId: map.id,
        ));
      }
    }

    // 搜索点位
    for (final lineup in lineups.values) {
      if (lineup.title.toLowerCase().contains(lower) ||
          lineup.description.toLowerCase().contains(lower)) {
        final hero = getHero(lineup.heroId);
        final map = getMap(lineup.mapId);
        results.add(SearchResult(
          type: SearchResultType.lineup,
          id: lineup.id,
          title: lineup.title,
          subtitle: '${hero?.name ?? '未知'} · ${map?.name ?? '未知'}',
          heroId: lineup.heroId,
          mapId: lineup.mapId,
        ));
      }
    }

    return results;
  }

  // 计算掌握进度
  static double getMasteryProgress(String heroId, String mapId) {
    final all = getLineupsByHeroAndMap(heroId, mapId);
    if (all.isEmpty) return 0;
    final mastered = all.where((l) => l.isMastered).length;
    return mastered / all.length;
  }
}
