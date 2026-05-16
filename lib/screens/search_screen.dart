import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../providers/lineup_provider.dart';
import '../models/search_result.dart';
import '../services/database_service.dart';

class SearchScreen extends StatefulWidget {
  const SearchScreen({super.key});

  @override
  State<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends State<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;

  @override
  void dispose() {
    _controller.dispose();
    _debounce?.cancel();
    super.dispose();
  }

  void _onSearchChanged(String value) {
    _debounce?.cancel();
    _debounce = Timer(const Duration(milliseconds: 300), () {
      context.read<LineupProvider>().search(value);
    });
  }

  void _onTapResult(BuildContext context, SearchResult result) {
    switch (result.type) {
      case SearchResultType.hero:
        context.push('/hero/${result.heroId}');
        break;
      case SearchResultType.map:
        _selectHeroForMap(context, result.mapId);
        break;
      case SearchResultType.lineup:
        context.push('/hero/${result.heroId}/map/${result.mapId}');
        break;
    }
  }

  Future<void> _selectHeroForMap(BuildContext context, String mapId) async {
    final heroes = DatabaseService.getAllHeroes();
    if (heroes.length == 1) {
      context.push('/hero/${heroes.first.id}/map/$mapId');
      return;
    }
    final selected = await showDialog(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AppColors.surface,
        title: const Text('选择英雄', style: TextStyle(color: AppColors.text)),
        children: heroes.map((h) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, h),
          child: Text(h.name, style: const TextStyle(color: AppColors.text)),
        )).toList(),
      ),
    );
    if (selected != null && context.mounted) {
      context.push('/hero/${selected.id}/map/$mapId');
    }
  }

  @override
  Widget build(BuildContext context) {
    final results = context.select<LineupProvider, List<SearchResult>>(
      (p) => p.searchAll(),
    );

    return Scaffold(
      appBar: AppBar(
        title: TextField(
          controller: _controller,
          autofocus: true,
          style: const TextStyle(color: AppColors.text),
          decoration: const InputDecoration(
            hintText: '搜索英雄、地图或点位...',
            hintStyle: TextStyle(color: AppColors.textSecondary),
            border: InputBorder.none,
          ),
          onChanged: _onSearchChanged,
        ),
        leading: IconButton(
          icon: const Icon(Icons.arrow_back),
          onPressed: () => context.pop(),
        ),
        actions: [
          if (_controller.text.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.clear),
              onPressed: () {
                _controller.clear();
                context.read<LineupProvider>().search('');
              },
            ),
        ],
      ),
      body: _controller.text.isEmpty
          ? const Center(
              child: Text(
                '输入关键词搜索',
                style: TextStyle(color: AppColors.textSecondary),
              ),
            )
          : results.isEmpty
              ? const Center(
                  child: Text(
                    '未找到相关内容',
                    style: TextStyle(color: AppColors.textSecondary),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.all(AppSpacing.lg),
                  itemCount: results.length,
                  itemBuilder: (context, index) {
                    final result = results[index];
                    return Card(
                      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
                      child: ListTile(
                        leading: _TypeTag(type: result.type),
                        title: Text(
                          result.title,
                          style: const TextStyle(color: AppColors.text),
                        ),
                        subtitle: Text(
                          result.subtitle,
                          style: const TextStyle(
                            color: AppColors.textSecondary,
                            fontSize: AppText.caption,
                          ),
                        ),
                        trailing: const Icon(Icons.chevron_right,
                            color: AppColors.textSecondary),
                        onTap: () => _onTapResult(context, result),
                      ),
                    );
                  },
                ),
    );
  }
}

// 类型标签组件
class _TypeTag extends StatelessWidget {
  final SearchResultType type;

  const _TypeTag({required this.type});

  @override
  Widget build(BuildContext context) {
    final (label, color, icon) = switch (type) {
      SearchResultType.hero => ('英雄', AppColors.tagHero, Icons.person),
      SearchResultType.map => ('地图', AppColors.tagMap, Icons.map),
      SearchResultType.lineup => ('点位', AppColors.tagLineup, Icons.location_on),
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(AppRadius.sm),
        border: Border.all(color: color.withValues(alpha: 0.4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              color: color,
              fontSize: AppText.caption,
              fontWeight: FontWeight.w600,
            ),
          ),
        ],
      ),
    );
  }
}
