import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/constants.dart';
import '../models/map_model.dart';
import '../services/database_service.dart';
import '../widgets/pressable_card.dart';

class MapListScreen extends StatefulWidget {
  final String heroId;

  const MapListScreen({super.key, required this.heroId});

  @override
  State<MapListScreen> createState() => _MapListScreenState();
}

class _MapListScreenState extends State<MapListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  List<MapModel> _maps = [];
  Map<String, (double, int)> _statsMap = {}; // mapId -> (progress, lineupCount)

  @override
  void initState() {
    super.initState();
    _animController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 800),
    )..forward();
    _loadData();
  }

  void _loadData() {
    final maps = DatabaseService.getAllMaps();
    final statsMap = <String, (double, int)>{};

    for (final map in maps) {
      final progress = DatabaseService.getMasteryProgress(widget.heroId, map.id);
      final lineupCount = DatabaseService.getLineupsByHeroAndMap(widget.heroId, map.id).length;
      statsMap[map.id] = (progress, lineupCount);
    }

    setState(() {
      _maps = maps;
      _statsMap = statsMap;
    });
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final hero = DatabaseService.getHero(widget.heroId);

    return Scaffold(
      appBar: AppBar(
        title: Text(hero?.name ?? '未知英雄'),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
      ),
      body: _maps.isEmpty
          ? const Center(
              child: Text(
                '暂无地图数据',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _maps.length,
              itemBuilder: (context, index) {
                final map = _maps[index];
                final (progress, lineupCount) = _statsMap[map.id] ?? (0.0, 0);

                final animation = CurvedAnimation(
                  parent: _animController,
                  curve: Interval(
                    (index * 0.1).clamp(0.0, 0.8),
                    1.0,
                    curve: Curves.easeOutCubic,
                  ),
                );

                return AnimatedBuilder(
                  animation: animation,
                  builder: (context, child) {
                    return Transform.translate(
                      offset: Offset(0, 30 * (1 - animation.value)),
                      child: Opacity(
                        opacity: animation.value,
                        child: child,
                      ),
                    );
                  },
                  child: _MapCard(
                    name: map.name,
                    imagePath: map.image,
                    lineupCount: lineupCount,
                    progress: progress,
                    onTap: () => context
                        .push('/hero/${widget.heroId}/map/${map.id}'),
                  ),
                );
              },
            ),
    );
  }
}

class _MapCard extends StatelessWidget {
  final String name;
  final String? imagePath;
  final int lineupCount;
  final double progress;
  final VoidCallback onTap;

  const _MapCard({
    required this.name,
    this.imagePath,
    required this.lineupCount,
    required this.progress,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return PressableCard(
      onTap: onTap,
      child: Card(
        clipBehavior: Clip.antiAlias,
        margin: const EdgeInsets.only(bottom: AppSpacing.sm),
        child: Container(
          decoration: const BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.centerLeft,
              end: Alignment.centerRight,
              colors: [AppColors.card, AppColors.surface],
            ),
          ),
          padding: const EdgeInsets.all(AppSpacing.lg),
          child: Row(
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                child: imagePath != null
                    ? Image.asset(
                        imagePath!,
                        width: 48,
                        height: 48,
                        fit: BoxFit.cover,
                        errorBuilder: (_, _, _) => const Icon(
                          Icons.map,
                          size: 32,
                          color: AppColors.primary,
                        ),
                      )
                    : const Icon(Icons.map, size: 32, color: AppColors.primary),
              ),
              const SizedBox(width: AppSpacing.lg),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: AppText.title,
                        fontWeight: FontWeight.bold,
                        color: AppColors.text,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      '$lineupCount 个点位',
                      style: const TextStyle(
                        color: AppColors.textSecondary,
                        fontSize: AppText.caption,
                      ),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    ClipRRect(
                      borderRadius: BorderRadius.circular(4),
                      child: LinearProgressIndicator(
                        value: progress,
                        backgroundColor: AppColors.background,
                        color: AppColors.success,
                        minHeight: 4,
                      ),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.chevron_right, color: AppColors.textSecondary),
            ],
          ),
        ),
      ),
    );
  }
}
