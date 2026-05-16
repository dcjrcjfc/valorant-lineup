# CLAUDE.md

## 项目信息

- **名称**：瓦的技能手册
- **类型**：Flutter 桌面端应用（Windows / macOS / Linux）
- **创建日期**：2026-05-12
- **状态**：开发中（阶段 4 优化与测试）

## 项目说明

Valorant 信息位英雄技能释放点位速查工具，桌面端应用，默认窗口 800×600，本地离线使用。

## 技术栈

- **框架**：Flutter 3.x（Desktop 编译）
- **语言**：Dart
- **本地存储**：Hive（TypeAdapter 由 build_runner 自动生成）
- **状态管理**：Provider（使用 `context.select` 优化重建）
- **路由**：go_router（ShellRoute 包裹底部导航）
- **图片选择**：image_picker
- **主题**：仅深色模式
- **语言**：仅中文

## 运行方式

```bash
# 安装依赖
flutter pub get

# 运行（Windows 桌面端）
flutter run -d windows

# 构建发布版本（Windows）
flutter build windows

# 重新生成 Hive TypeAdapter（修改 models/*.dart 后）
dart run build_runner build --delete-conflicting-outputs
```

## 数据迁移

Hive 数据模型变更时，需在 `database_service.dart` 中递增 `_presetVersion`。版本不匹配时会自动删除旧的 lineups Box 并重新加载预置数据。当前版本：**4**。

## 开发约定

- 代码注释使用中文
- Commit Message 使用中文
- 变量名、函数名使用英文
- 深色模式，中文界面
- `context.select` 代替 `context.watch` 减少不必要的重建
- 图片使用 `MemoryImage` 缓存，避免重复解码
- 使用 `ValueKey` 确保列表项正确识别

## 参考资料

- [设计文档](DESIGN.md)
