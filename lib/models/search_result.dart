// 搜索结果类型
enum SearchResultType { hero, map, lineup }

// 统一搜索结果
class SearchResult {
  final SearchResultType type;
  final String id;
  final String title;
  final String subtitle;
  final String heroId;
  final String mapId;

  const SearchResult({
    required this.type,
    required this.id,
    required this.title,
    required this.subtitle,
    this.heroId = '',
    this.mapId = '',
  });
}
