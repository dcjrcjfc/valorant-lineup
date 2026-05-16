import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../utils/constants.dart';
import 'image_editor.dart';

class AddLineupDialog extends StatefulWidget {
  final String? title;
  final String? description;
  final bool isEdit;
  final int initialSide;
  final int initialSite;
  final Uint8List? initialImage;
  final String availableSites; // 'ab' 或 'abc'

  const AddLineupDialog({
    super.key,
    this.title,
    this.description,
    this.isEdit = false,
    this.initialSide = LineupSide.attack,
    this.initialSite = LineupSite.a,
    this.initialImage,
    this.availableSites = 'ab',
  });

  @override
  State<AddLineupDialog> createState() => _AddLineupDialogState();
}

class _AddLineupDialogState extends State<AddLineupDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _descController;
  Uint8List? _imageBytes;
  late int _side;
  late int _site;

  List<int> get _availableSiteList {
    final sites = <int>[LineupSite.a, LineupSite.b];
    if (widget.availableSites.contains('c')) sites.add(LineupSite.c);
    return sites;
  }

  @override
  void initState() {
    super.initState();
    _titleController = TextEditingController(text: widget.title ?? '');
    _descController = TextEditingController(text: widget.description ?? '');
    _side = widget.initialSide;
    _site = widget.initialSite;
    _imageBytes = widget.initialImage;
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descController.dispose();
    super.dispose();
  }

  InputDecoration _inputDecoration(String label) => InputDecoration(
        labelText: label,
        labelStyle: const TextStyle(color: AppColors.textSecondary),
        enabledBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.textSecondary),
        ),
        focusedBorder: const OutlineInputBorder(
          borderSide: BorderSide(color: AppColors.primary),
        ),
      );

  Future<void> _openEditor() async {
    if (_imageBytes == null) return;
    final result = await Navigator.push<Uint8List>(
      context,
      MaterialPageRoute(
        builder: (_) => ImageEditorScreen(imageBytes: _imageBytes!),
      ),
    );
    if (result != null) {
      setState(() => _imageBytes = result);
    }
  }

  Future<void> _pickImage() async {
    try {
      final picker = ImagePicker();
      final file = await picker.pickImage(
        source: ImageSource.gallery,
        maxWidth: 1920,
        maxHeight: 1080,
      );
      if (file != null) {
        final bytes = await file.readAsBytes();
        setState(() {
          _imageBytes = bytes;
        });
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('图片选择失败：$e')),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      backgroundColor: AppColors.surface,
      title: Text(
        widget.isEdit ? '编辑点位' : '添加点位',
        style: const TextStyle(color: AppColors.text),
      ),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // 图片选择
            GestureDetector(
              onTap: _pickImage,
              child: Container(
                width: double.infinity,
                height: 160,
                decoration: BoxDecoration(
                  color: AppColors.background,
                  borderRadius: BorderRadius.circular(8),
                  border: Border.all(color: AppColors.textSecondary, width: 1),
                ),
                child: _imageBytes != null
                    ? ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(_imageBytes!, fit: BoxFit.cover),
                            // 编辑图片按钮
                            Positioned(
                              right: 8,
                              bottom: 8,
                              child: GestureDetector(
                                onTap: _openEditor,
                                child: Container(
                                  padding: const EdgeInsets.all(6),
                                  decoration: BoxDecoration(
                                    color: AppColors.primary.withValues(alpha: 0.85),
                                    borderRadius: BorderRadius.circular(8),
                                  ),
                                  child: const Icon(Icons.brush,
                                      size: 20, color: AppColors.text),
                                ),
                              ),
                            ),
                          ],
                        ),
                      )
                    : Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          const Icon(Icons.add_photo_alternate,
                              size: 48, color: AppColors.textSecondary),
                          const SizedBox(height: 8),
                          Text(
                            '点击选择图片',
                            style: const TextStyle(
                                color: AppColors.textSecondary, fontSize: 14),
                          ),
                        ],
                      ),
              ),
            ),
            const SizedBox(height: 16),
            // 阵营选择
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text('阵营：',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                ChoiceChip(
                  label: Text('${LineupSide.emoji(LineupSide.attack)} ${LineupSide.label(LineupSide.attack)}'),
                  selected: _side == LineupSide.attack,
                  selectedColor: AppColors.primary,
                  onSelected: (v) => setState(() => _side = LineupSide.attack),
                  labelStyle: TextStyle(
                    color: _side == LineupSide.attack ? AppColors.text : AppColors.textSecondary,
                  ),
                ),
                ChoiceChip(
                  label: Text('${LineupSide.emoji(LineupSide.defense)} ${LineupSide.label(LineupSide.defense)}'),
                  selected: _side == LineupSide.defense,
                  selectedColor: AppColors.tagHero,
                  onSelected: (v) => setState(() => _side = LineupSide.defense),
                  labelStyle: TextStyle(
                    color: _side == LineupSide.defense ? AppColors.text : AppColors.textSecondary,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            // 进攻点选择
            Wrap(
              crossAxisAlignment: WrapCrossAlignment.center,
              spacing: 8,
              children: [
                const Text('进攻点：',
                    style: TextStyle(color: AppColors.textSecondary, fontSize: 14)),
                ...(_availableSiteList.map((s) {
                  return ChoiceChip(
                    label: Text(LineupSite.label(s)),
                    selected: _site == s,
                    selectedColor: AppColors.primary,
                    onSelected: (v) => setState(() => _site = s),
                    labelStyle: TextStyle(
                      color: _site == s ? AppColors.text : AppColors.textSecondary,
                    ),
                  );
                })),
              ],
            ),
            const SizedBox(height: 16),
            // 标题输入
            TextField(
              controller: _titleController,
              style: const TextStyle(color: AppColors.text),
              decoration: _inputDecoration('点位标题'),
            ),
            const SizedBox(height: 12),
            // 说明输入
            TextField(
              controller: _descController,
              style: const TextStyle(color: AppColors.text),
              maxLines: 3,
              decoration: _inputDecoration('文字说明'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('取消',
              style: TextStyle(color: AppColors.textSecondary)),
        ),
        ElevatedButton(
          onPressed: () {
            if (_titleController.text.isNotEmpty) {
              Navigator.pop(context, {
                'title': _titleController.text,
                'description': _descController.text,
                'imageBytes': _imageBytes,
                'side': _side,
                'site': _site,
              });
            }
          },
          style: ElevatedButton.styleFrom(
            backgroundColor: AppColors.primary,
          ),
          child: const Text('确定', style: TextStyle(color: AppColors.text)),
        ),
      ],
    );
  }
}
