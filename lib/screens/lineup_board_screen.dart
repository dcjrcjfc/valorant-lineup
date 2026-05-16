import 'dart:convert';
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';
import '../utils/constants.dart';
import '../providers/lineup_provider.dart';
import '../models/lineup_model.dart';
import '../services/database_service.dart';
import '../widgets/zoomable_image.dart';
import '../widgets/add_lineup_dialog.dart';
import '../widgets/image_editor.dart';

class LineupBoardScreen extends StatefulWidget {
  final String heroId;
  final String mapId;

  const LineupBoardScreen({
    super.key,
    required this.heroId,
    required this.mapId,
  });

  @override
  State<LineupBoardScreen> createState() => _LineupBoardScreenState();
}

class _LineupBoardScreenState extends State<LineupBoardScreen> {
  bool _isEditMode = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<LineupProvider>().loadLineups(widget.heroId, widget.mapId);
    });
  }

  // 删除确认
  Future<bool> _confirmDelete(String title) async {
    final result = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text('确认删除', style: TextStyle(color: AppColors.text)),
        content: Text('确定删除「$title」？', style: const TextStyle(color: AppColors.textSecondary)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('取消', style: TextStyle(color: AppColors.textSecondary)),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(backgroundColor: AppColors.primary),
            child: const Text('删除', style: TextStyle(color: AppColors.text)),
          ),
        ],
      ),
    );
    return result ?? false;
  }

  // 添加新点位
  Future<void> _addLineup() async {
    final map = DatabaseService.getMap(widget.mapId);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddLineupDialog(
        availableSites: map?.sites ?? 'ab',
      ),
    );
    if (result != null && mounted) {
      final imageBytes = result['imageBytes'] as Uint8List?;
      final images = <String>[];
      if (imageBytes != null) {
        images.add(base64Encode(imageBytes));
      }

      final provider = context.read<LineupProvider>();
      final count = provider.lineups.length;
      final lineup = LineupModel(
        id: '${widget.heroId}_${widget.mapId}_${DateTime.now().millisecondsSinceEpoch}',
        heroId: widget.heroId,
        mapId: widget.mapId,
        title: result['title'] as String,
        description: result['description'] as String,
        images: images,
        order: count,
        side: result['side'] as int? ?? 0,
        site: result['site'] as int? ?? 0,
      );
      await provider.addLineup(lineup);
    }
  }

  // 上传图片到现有点位
  Future<void> _uploadImageToLineup(LineupModel lineup) async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (file != null && mounted) {
        final bytes = await file.readAsBytes();
        if (!mounted) return;

        final newImages = [...lineup.images, base64Encode(bytes)];
        final updated = LineupModel(
          id: lineup.id,
          heroId: lineup.heroId,
          mapId: lineup.mapId,
          title: lineup.title,
          description: lineup.description,
          images: newImages,
          order: lineup.order,
          isFavorite: lineup.isFavorite,
          isMastered: lineup.isMastered,
          isPreset: lineup.isPreset,
          side: lineup.side,
          site: lineup.site,
          createdAt: lineup.createdAt,
        );
        await context.read<LineupProvider>().updateLineup(updated);
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('图片上传失败：$e')),
        );
      }
    }
  }

  // 用画笔编辑某张图片
  Future<void> _openBrushEditor(LineupModel lineup, int imageIndex) async {
    if (imageIndex < 0 || imageIndex >= lineup.images.length) return;
    final imageBytes = base64Decode(lineup.images[imageIndex]);
    final result = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(builder: (_) => ImageEditorScreen(imageBytes: imageBytes)),
    );
    if (result != null && mounted) {
      final newImages = [...lineup.images];
      newImages[imageIndex] = base64Encode(result);
      final updated = LineupModel(
        id: lineup.id,
        heroId: lineup.heroId,
        mapId: lineup.mapId,
        title: lineup.title,
        description: lineup.description,
        images: newImages,
        order: lineup.order,
        isFavorite: lineup.isFavorite,
        isMastered: lineup.isMastered,
        isPreset: lineup.isPreset,
        side: lineup.side,
        site: lineup.site,
        createdAt: lineup.createdAt,
      );
      await context.read<LineupProvider>().updateLineup(updated);
    }
  }

  // 编辑点位信息
  Future<void> _editLineup(LineupModel lineup) async {
    final firstImage = lineup.images.isNotEmpty
        ? base64Decode(lineup.images.first)
        : null;
    final map = DatabaseService.getMap(widget.mapId);
    final result = await showDialog<Map<String, dynamic>>(
      context: context,
      builder: (context) => AddLineupDialog(
        isEdit: true,
        title: lineup.title,
        description: lineup.description,
        initialSide: lineup.side,
        initialSite: lineup.site,
        initialImage: firstImage,
        availableSites: map?.sites ?? 'ab',
      ),
    );
    if (result != null && mounted) {
      final newImageBytes = result['imageBytes'] as Uint8List?;
      List<String> images = lineup.images;
      if (newImageBytes != null) {
        // 编辑时替换了第一张图
        images = [base64Encode(newImageBytes), ...lineup.images.skip(1)];
      }

      final updated = LineupModel(
        id: lineup.id,
        heroId: lineup.heroId,
        mapId: lineup.mapId,
        title: result['title'] as String,
        description: result['description'] as String,
        images: images,
        order: lineup.order,
        isFavorite: lineup.isFavorite,
        isMastered: lineup.isMastered,
        isPreset: lineup.isPreset,
        side: result['side'] as int,
        site: result['site'] as int,
        createdAt: lineup.createdAt,
      );
      await context.read<LineupProvider>().updateLineup(updated);
    }
  }

  // 选择图片上传到哪个点位
  Future<void> _pickLineupForUpload() async {
    final lineups = context.read<LineupProvider>().lineups;
    if (lineups.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('请先添加点位')),
      );
      return;
    }

    final selected = await showDialog<LineupModel>(
      context: context,
      builder: (ctx) => SimpleDialog(
        backgroundColor: AppColors.surface,
        title: const Text('选择点位', style: TextStyle(color: AppColors.text)),
        children: lineups.map((l) => SimpleDialogOption(
          onPressed: () => Navigator.pop(ctx, l),
          child: Text(
            '${LineupSide.label(l.side)} · ${LineupSite.label(l.site)} - ${l.title}',
            style: const TextStyle(color: AppColors.text),
          ),
        )).toList(),
      ),
    );

    if (selected != null) {
      await _uploadImageToLineup(selected);
    }
  }

  @override
  Widget build(BuildContext context) {
    final lineups = context.select<LineupProvider, List<LineupModel>>((p) => p.lineups);
    final hero = DatabaseService.getHero(widget.heroId);
    final map = DatabaseService.getMap(widget.mapId);

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEditMode ? '编辑点位' : '${hero?.name ?? ''} · ${map?.name ?? ''}'),
        leading: IconButton(
          icon: Icon(_isEditMode ? Icons.close : Icons.arrow_back),
          onPressed: () {
            if (_isEditMode) {
              setState(() => _isEditMode = false);
            } else {
              Navigator.pop(context);
            }
          },
        ),
        actions: _isEditMode
            ? [
                IconButton(
                  icon: const Icon(Icons.add_photo_alternate),
                  onPressed: _pickLineupForUpload,
                  tooltip: '上传图片',
                ),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _addLineup,
                  tooltip: '添加点位',
                ),
              ]
            : null,
      ),
      body: lineups.isEmpty
          ? TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: 1),
              duration: const Duration(milliseconds: 600),
              builder: (context, value, child) {
                return Opacity(
                  opacity: value,
                  child: Transform.translate(
                    offset: Offset(0, 20 * (1 - value)),
                    child: child,
                  ),
                );
              },
              child: Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(Icons.image_not_supported,
                        size: 64, color: AppColors.textSecondary),
                    const SizedBox(height: AppSpacing.lg),
                    const Text(
                      '暂无点位数据',
                      style: TextStyle(color: AppColors.textSecondary),
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      '点击右下角按钮进入编辑模式添加',
                      style: TextStyle(
                        color: AppColors.textSecondary.withValues(alpha: 0.6),
                        fontSize: AppText.caption,
                      ),
                    ),
                  ],
                ),
              ),
            )
          : _buildGroupedList(lineups),
      floatingActionButton: FloatingActionButton(
        onPressed: () => setState(() => _isEditMode = !_isEditMode),
        backgroundColor: _isEditMode ? AppColors.success : AppColors.primary,
        child: AnimatedSwitcher(
          duration: const Duration(milliseconds: 200),
          child: Icon(
            _isEditMode ? Icons.check : Icons.edit,
            key: ValueKey(_isEditMode),
          ),
        ),
      ),
    );
  }

  // 按阵营+进攻点分组构建列表
  Widget _buildGroupedList(List<LineupModel> lineups) {
    final provider = context.read<LineupProvider>();
    // 分组：side -> site -> lineups
    final grouped = <int, Map<int, List<LineupModel>>>{};
    for (final lineup in lineups) {
      grouped.putIfAbsent(lineup.side, () => {});
      grouped[lineup.side]!.putIfAbsent(lineup.site, () => []);
      grouped[lineup.side]![lineup.site]!.add(lineup);
    }

    // 排序：进攻方在前，防守方在后；每个阵营内 A > B > C
    final sortedSides = grouped.keys.toList()..sort();
    final tiles = <Widget>[];

    for (final side in sortedSides) {
      final sites = grouped[side]!;
      final sortedSites = sites.keys.toList()..sort();

      for (final site in sortedSites) {
        final siteLineups = sites[site]!;
        final header = '${LineupSide.label(side)} · ${LineupSite.label(site)}';

        tiles.add(
          Card(
            margin: const EdgeInsets.only(bottom: AppSpacing.sm),
            clipBehavior: Clip.antiAlias,
            child: Theme(
              data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
              child: ExpansionTile(
                initiallyExpanded: true,
                backgroundColor: AppColors.card,
                collapsedBackgroundColor: AppColors.card,
                title: Text(
                  '$header (${siteLineups.length})',
                  style: const TextStyle(
                    color: AppColors.text,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                children: [
                  if (_isEditMode)
                    ReorderableListView.builder(
                      shrinkWrap: true,
                      physics: const NeverScrollableScrollPhysics(),
                      itemCount: siteLineups.length,
                      onReorder: (oldIndex, newIndex) => provider.reorderLineups(
                          widget.heroId, widget.mapId, side, site, oldIndex, newIndex),
                      itemBuilder: (context, index) {
                        final lineup = siteLineups[index];
                        return Dismissible(
                          key: ValueKey(lineup.id),
                          direction: DismissDirection.endToStart,
                          background: Container(
                            alignment: Alignment.centerRight,
                            padding: const EdgeInsets.only(right: AppSpacing.xl),
                            color: AppColors.primary,
                            child: const Icon(Icons.delete, color: AppColors.text),
                          ),
                          confirmDismiss: (_) => _confirmDelete(lineup.title),
                          onDismissed: (_) => provider.deleteLineup(
                              lineup.id, widget.heroId, widget.mapId),
                          child: _LineupCard(
                            lineup: lineup,
                            isEditMode: true,
                            onFavorite: () => provider.toggleFavorite(lineup.id),
                            onMastered: () => provider.toggleMastered(lineup.id),
                            onDelete: () async {
                              if (await _confirmDelete(lineup.title)) {
                                provider.deleteLineup(lineup.id, widget.heroId, widget.mapId);
                              }
                            },
                            onEdit: () => _editLineup(lineup),
                            onBrush: (imageIndex) => _openBrushEditor(lineup, imageIndex),
                            onUpload: () => _uploadImageToLineup(lineup),
                          ),
                        );
                      },
                    )
                  else
                    ...siteLineups.map((lineup) {
                      return _LineupCard(
                        key: ValueKey(lineup.id),
                        lineup: lineup,
                        isEditMode: false,
                        onFavorite: () => provider.toggleFavorite(lineup.id),
                        onMastered: () => provider.toggleMastered(lineup.id),
                        onDelete: () {},
                        onEdit: () {},
                      );
                    }),
                ],
              ),
            ),
          ),
        );
      }
    }

    return ListView(
      padding: const EdgeInsets.all(AppSpacing.lg),
      children: tiles,
    );
  }
}

// 点位卡片（支持多图轮播）
class _LineupCard extends StatefulWidget {
  final LineupModel lineup;
  final bool isEditMode;
  final VoidCallback onFavorite;
  final VoidCallback onMastered;
  final VoidCallback onDelete;
  final VoidCallback onEdit;
  final void Function(int imageIndex)? onBrush;
  final VoidCallback? onUpload;

  const _LineupCard({
    super.key,
    required this.lineup,
    required this.isEditMode,
    required this.onFavorite,
    required this.onMastered,
    required this.onDelete,
    required this.onEdit,
    this.onBrush,
    this.onUpload,
  });

  @override
  State<_LineupCard> createState() => _LineupCardState();
}

class _LineupCardState extends State<_LineupCard> {
  List<MemoryImage> _cachedImages = [];
  bool _expanded = false;

  @override
  void initState() {
    super.initState();
    _decodeImages();
  }

  @override
  void didUpdateWidget(covariant _LineupCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lineup.images != widget.lineup.images) {
      _decodeImages();
    }
  }

  void _decodeImages() {
    _cachedImages = widget.lineup.images
        .map((img) => MemoryImage(base64Decode(img)))
        .toList();
  }

  @override
  Widget build(BuildContext context) {
    final hasImages = _cachedImages.isNotEmpty;

    return Card(
      margin: const EdgeInsets.only(bottom: AppSpacing.sm),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (widget.isEditMode)
            Container(
              width: double.infinity,
              padding: const EdgeInsets.symmetric(vertical: 4),
              color: AppColors.background.withValues(alpha: 0.3),
              child: const Icon(Icons.drag_handle,
                  size: 20, color: AppColors.textSecondary),
            ),
          if (hasImages && _expanded)
            ..._cachedImages.asMap().entries.map((entry) {
              final index = entry.key;
              final image = entry.value;
              return AspectRatio(
                aspectRatio: 16 / 10,
                child: Stack(
                  children: [
                    ZoomableImage(imageProvider: image),
                    // 画笔按钮
                    if (widget.isEditMode && widget.onBrush != null)
                      Positioned(
                        left: 8,
                        top: 8,
                        child: GestureDetector(
                          onTap: () => widget.onBrush!(index),
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: BoxDecoration(
                              color: AppColors.background.withValues(alpha: 0.7),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Icon(Icons.brush,
                                size: 20, color: AppColors.primary),
                          ),
                        ),
                      ),
                  ],
                ),
              );
            }),
          // 上传图片按钮（编辑模式下显示）
          if (widget.isEditMode && widget.onUpload != null)
            GestureDetector(
              onTap: widget.onUpload,
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(vertical: 8),
                color: AppColors.background.withValues(alpha: 0.3),
                child: const Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(Icons.add_photo_alternate,
                        size: 18, color: AppColors.primary),
                    SizedBox(width: 6),
                    Text('追加图片',
                        style: TextStyle(
                            color: AppColors.primary, fontSize: AppText.caption)),
                  ],
                ),
              ),
            ),
          GestureDetector(
            onTap: () => setState(() => _expanded = !_expanded),
            behavior: HitTestBehavior.opaque,
            child: Padding(
              padding: const EdgeInsets.all(AppSpacing.md),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            if (hasImages)
                              Padding(
                                padding: const EdgeInsets.only(right: 6),
                                child: Icon(
                                  _expanded
                                      ? Icons.keyboard_arrow_up
                                      : Icons.keyboard_arrow_down,
                                  size: 20,
                                  color: AppColors.textSecondary,
                                ),
                              ),
                            Expanded(
                              child: Text(
                                widget.lineup.title,
                                style: const TextStyle(
                                  color: AppColors.text,
                                  fontSize: AppText.body,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                          ],
                        ),
                        if (widget.lineup.description.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            widget.lineup.description,
                            style: const TextStyle(
                              color: AppColors.textSecondary,
                              fontSize: AppText.caption,
                            ),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 4),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                _AnimatedIconButton(
                  icon: widget.lineup.isFavorite ? Icons.star : Icons.star_border,
                  color: widget.lineup.isFavorite
                      ? AppColors.favorite
                      : AppColors.textSecondary,
                  onPressed: widget.onFavorite,
                ),
                _AnimatedIconButton(
                  icon: widget.lineup.isMastered
                      ? Icons.check_circle
                      : Icons.check_circle_outline,
                  color: widget.lineup.isMastered
                      ? AppColors.success
                      : AppColors.textSecondary,
                  onPressed: widget.onMastered,
                ),
                if (widget.isEditMode) ...[
                  _AnimatedIconButton(
                    icon: Icons.edit_outlined,
                    color: AppColors.textSecondary,
                    onPressed: widget.onEdit,
                  ),
                  _AnimatedIconButton(
                    icon: Icons.delete_outline,
                    color: AppColors.primary,
                    onPressed: widget.onDelete,
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AnimatedIconButton extends StatefulWidget {
  final IconData icon;
  final Color color;
  final VoidCallback? onPressed;

  const _AnimatedIconButton({
    required this.icon,
    required this.color,
    required this.onPressed,
  });

  @override
  State<_AnimatedIconButton> createState() => _AnimatedIconButtonState();
}

class _AnimatedIconButtonState extends State<_AnimatedIconButton>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _scale;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 150),
    );
    _scale = Tween(begin: 1.0, end: 1.3).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return ScaleTransition(
      scale: _scale,
      child: IconButton(
        icon: Icon(widget.icon, color: widget.color),
        onPressed: () {
          widget.onPressed?.call();
          _controller.forward().then((_) => _controller.reverse());
        },
      ),
    );
  }
}
