import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../models/lineup_model.dart';
import '../providers/lineup_provider.dart';
import '../services/database_service.dart';

class FavoritesScreen extends StatefulWidget {
  const FavoritesScreen({super.key});

  @override
  State<FavoritesScreen> createState() => _FavoritesScreenState();
}

class _FavoritesScreenState extends State<FavoritesScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LineupProvider>().loadFavorites();
    });
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // 每次页面可见时刷新收藏列表
    context.read<LineupProvider>().loadFavorites();
  }

  @override
  Widget build(BuildContext context) {
    final favorites = context.select<LineupProvider, List<LineupModel>>(
      (p) => p.favorites,
    );

    // 按英雄分组（预计算 map 名称缓存）
    final grouped = <String, List<LineupModel>>{};
    final mapNameCache = <String, String>{};
    for (final lineup in favorites) {
      final hero = DatabaseService.getHero(lineup.heroId);
      final heroName = hero?.name ?? '未知英雄';
      grouped.putIfAbsent(heroName, () => []).add(lineup);

      // 缓存地图名称
      if (!mapNameCache.containsKey(lineup.mapId)) {
        final map = DatabaseService.getMap(lineup.mapId);
        mapNameCache[lineup.mapId] = map?.name ?? '未知地图';
      }
    }

    final heroNames = grouped.keys.toList(); // O(1) elementAt

    return Scaffold(
      appBar: AppBar(title: const Text('收藏')),
      body: favorites.isEmpty
          ? const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.star_border,
                      size: 64, color: AppColors.textSecondary),
                  SizedBox(height: AppSpacing.lg),
                  Text('暂无收藏',
                      style: TextStyle(color: AppColors.textSecondary)),
                  SizedBox(height: AppSpacing.sm),
                  Text('在点位白板页点击星标收藏',
                      style: TextStyle(
                          color: AppColors.textSecondary,
                          fontSize: AppText.caption)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: heroNames.length,
              itemBuilder: (context, index) {
                final heroName = heroNames[index];
                final lineups = grouped[heroName]!;

                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: const EdgeInsets.only(
                          top: AppSpacing.lg, bottom: AppSpacing.sm),
                      child: Text(
                        heroName,
                        style: const TextStyle(
                          color: AppColors.primary,
                          fontSize: AppText.title,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    ...lineups.map((lineup) {
                      final mapName = mapNameCache[lineup.mapId] ?? '未知地图';
                      return Card(
                        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ListTile(
                          title: Text(lineup.title,
                              style:
                                  const TextStyle(color: AppColors.text)),
                          subtitle: Text(mapName,
                              style: const TextStyle(
                                  color: AppColors.textSecondary,
                                  fontSize: AppText.caption)),
                          trailing: IconButton(
                            icon: const Icon(Icons.star,
                                color: AppColors.favorite),
                            onPressed: () =>
                                context.read<LineupProvider>().toggleFavorite(lineup.id),
                          ),
                          onTap: () => context.push(
                              '/hero/${lineup.heroId}/map/${lineup.mapId}'),
                        ),
                      );
                    }),
                  ],
                );
              },
            ),
    );
  }
}
