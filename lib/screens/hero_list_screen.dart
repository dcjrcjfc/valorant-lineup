import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../utils/constants.dart';
import '../models/hero_model.dart';
import '../services/database_service.dart';
import '../widgets/pressable_card.dart';

class HeroListScreen extends StatefulWidget {
  const HeroListScreen({super.key});

  @override
  State<HeroListScreen> createState() => _HeroListScreenState();
}

class _HeroListScreenState extends State<HeroListScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _animController;
  List<HeroModel> _heroes = [];
  Map<String, double> _masteryMap = {};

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
    final heroes = DatabaseService.getSelectedHeroes();
    final maps = DatabaseService.getAllMaps();
    final masteryMap = <String, double>{};

    for (final hero in heroes) {
      if (maps.isEmpty) {
        masteryMap[hero.id] = 0;
      } else {
        double total = 0;
        for (final map in maps) {
          total += DatabaseService.getMasteryProgress(hero.id, map.id);
        }
        masteryMap[hero.id] = total / maps.length;
      }
    }

    setState(() {
      _heroes = heroes;
      _masteryMap = masteryMap;
    });
  }

  Future<void> _showAddHeroDialog() async {
    final availableHeroes = DatabaseService.getUnselectedHeroes();

    final selectedHero = await showDialog<HeroModel>(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          '添加英雄',
          style: TextStyle(color: AppColors.text),
        ),
        content: SizedBox(
          width: 420,
          height: availableHeroes.isEmpty ? null : 420,
          child: availableHeroes.isEmpty
              ? const Padding(
                  padding: EdgeInsets.symmetric(vertical: AppSpacing.lg),
                  child: Text(
                    '所有英雄都已添加',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.separated(
                  shrinkWrap: true,
                  itemCount: availableHeroes.length,
                  separatorBuilder: (_, _) => const Divider(
                    height: 1,
                    color: AppColors.background,
                  ),
                  itemBuilder: (context, index) {
                    final hero = availableHeroes[index];
                    return ListTile(
                      leading: CircleAvatar(
                        backgroundColor:
                            AppColors.primary.withValues(alpha: 0.2),
                        backgroundImage: AssetImage(hero.icon),
                        onBackgroundImageError: (_, _) {},
                      ),
                      title: Text(
                        hero.name,
                        style: const TextStyle(
                          color: AppColors.text,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      trailing: const Icon(
                        Icons.add,
                        color: AppColors.primary,
                      ),
                      onTap: () => Navigator.pop(context, hero),
                    );
                  },
                ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text(
              '取消',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
        ],
      ),
    );

    if (selectedHero != null) {
      await DatabaseService.selectHero(selectedHero.id);
      if (mounted) _loadData();
    }
  }

  @override
  void dispose() {
    _animController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('无畏契约技能释放点位大全'),
        actions: [
          IconButton(
            icon: const Icon(Icons.person_add_alt_1),
            tooltip: '添加英雄',
            onPressed: _showAddHeroDialog,
          ),
          IconButton(
            icon: const Icon(Icons.search),
            onPressed: () => context.push('/search'),
          ),
        ],
      ),
      body: _heroes.isEmpty
          ? const Center(
              child: Text(
                '暂无英雄数据',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(AppSpacing.lg),
              itemCount: _heroes.length,
              itemBuilder: (context, index) {
                final hero = _heroes[index];
                final mastery = _masteryMap[hero.id] ?? 0;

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
                  child: _HeroCard(
                    name: hero.name,
                    initial: hero.name.substring(0, 1),
                    iconPath: hero.icon,
                    mastery: mastery,
                    onTap: () => context.push('/hero/${hero.id}'),
                  ),
                );
              },
            ),
    );
  }
}

// 英雄卡片组件
class _HeroCard extends StatelessWidget {
  final String name;
  final String initial;
  final String? iconPath;
  final double mastery;
  final VoidCallback onTap;

  const _HeroCard({
    required this.name,
    required this.initial,
    this.iconPath,
    required this.mastery,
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
              CircleAvatar(
                radius: 28,
                backgroundColor: AppColors.primary.withValues(alpha: 0.2),
                backgroundImage: iconPath != null
                    ? AssetImage(iconPath!)
                    : null,
                onBackgroundImageError: iconPath != null
                    ? (_, _) {}
                    : null,
                child: iconPath == null
                    ? Text(
                        initial,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: AppColors.primary,
                        ),
                      )
                    : null,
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
                    if (mastery > 0) ...[
                      const SizedBox(height: AppSpacing.sm),
                      Row(
                        children: [
                          Expanded(
                            child: ClipRRect(
                              borderRadius: BorderRadius.circular(4),
                              child: LinearProgressIndicator(
                                value: mastery,
                                backgroundColor: AppColors.background,
                                color: AppColors.success,
                                minHeight: 4,
                              ),
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            '${(mastery * 100).toInt()}%',
                            style: const TextStyle(
                              color: AppColors.success,
                              fontSize: AppText.caption,
                            ),
                          ),
                        ],
                      ),
                    ],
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
