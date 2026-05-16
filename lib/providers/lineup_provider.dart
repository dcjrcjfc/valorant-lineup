import 'package:flutter/foundation.dart';
import '../models/lineup_model.dart';
import '../models/search_result.dart';
import '../services/database_service.dart';

class LineupProvider extends ChangeNotifier {
  List<LineupModel> _lineups = [];
  List<LineupModel> _favorites = [];
  String _searchKeyword = '';

  List<LineupModel> get lineups => _lineups;
  List<LineupModel> get favorites => _favorites;
  String get searchKeyword => _searchKeyword;

  // 加载某个英雄在某张地图的点位
  void loadLineups(String heroId, String mapId) {
    _lineups = DatabaseService.getLineupsByHeroAndMap(heroId, mapId);
    notifyListeners();
  }

  // 加载收藏列表
  void loadFavorites() {
    _favorites = DatabaseService.getFavorites();
    notifyListeners();
  }

  // 切换收藏状态
  Future<void> toggleFavorite(String lineupId) async {
    final lineup = DatabaseService.getLineupById(lineupId);
    if (lineup != null) {
      lineup.isFavorite = !lineup.isFavorite;
      await DatabaseService.updateLineup(lineup);
      loadFavorites();
    }
  }

  // 切换已掌握状态
  Future<void> toggleMastered(String lineupId) async {
    final lineup = DatabaseService.getLineupById(lineupId);
    if (lineup != null) {
      lineup.isMastered = !lineup.isMastered;
      await DatabaseService.updateLineup(lineup);
      notifyListeners();
    }
  }

  // 添加点位
  Future<void> addLineup(LineupModel lineup) async {
    await DatabaseService.addLineup(lineup);
    _lineups = DatabaseService.getLineupsByHeroAndMap(
        lineup.heroId, lineup.mapId);
    notifyListeners();
  }

  // 更新点位
  Future<void> updateLineup(LineupModel lineup) async {
    await DatabaseService.updateLineup(lineup);
    _lineups = DatabaseService.getLineupsByHeroAndMap(
        lineup.heroId, lineup.mapId);
    notifyListeners();
  }

  // 重排序点位
  Future<void> reorderLineups(
      String heroId, String mapId, int side, int site, int oldIndex, int newIndex) async {
    // 只处理同组内的排序
    final groupLineups = _lineups
        .where((l) => l.side == side && l.site == site)
        .toList();
    if (oldIndex < 0 || oldIndex >= groupLineups.length) return;
    if (newIndex < 0 || newIndex >= groupLineups.length) return;
    if (oldIndex == newIndex) return;

    // ReorderableListView 的 newIndex 规则：拖到后面时 index 会 +1
    if (newIndex > oldIndex) newIndex -= 1;

    final item = groupLineups.removeAt(oldIndex);
    groupLineups.insert(newIndex, item);

    // 更新 order 字段
    for (int i = 0; i < groupLineups.length; i++) {
      groupLineups[i].updatedAt = DateTime.now();
      await DatabaseService.updateLineupOrder(groupLineups[i].id, i);
    }
    _lineups = DatabaseService.getLineupsByHeroAndMap(heroId, mapId);
    notifyListeners();
  }

  // 删除点位
  Future<void> deleteLineup(String id, String heroId, String mapId) async {
    await DatabaseService.deleteLineup(id);
    _lineups = DatabaseService.getLineupsByHeroAndMap(heroId, mapId);
    notifyListeners();
  }

  // 搜索
  void search(String keyword) {
    if (keyword == _searchKeyword) return;
    _searchKeyword = keyword;
    notifyListeners();
  }

  // 统一搜索（英雄+地图+点位）
  List<SearchResult> searchAll() {
    return DatabaseService.searchAll(_searchKeyword);
  }

  // 获取掌握进度
  double getMasteryProgress(String heroId, String mapId) {
    return DatabaseService.getMasteryProgress(heroId, mapId);
  }
}
