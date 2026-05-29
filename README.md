# 无畏契约技能释放点位大全

Valorant 信息位英雄技能释放点位速查工具，桌面端离线应用。

## 功能

- **英雄 × 地图浏览**：默认 4 个常用英雄，可从首页添加其他英雄，逐级浏览 12 张地图
- **点位白板**：按阵营（进攻方/防守方）和包点（A/B/C）分组展示，支持多图轮播
- **图片编辑器**：画笔、箭头、矩形、圆形、文字、橡皮，直接在截图上标注技能释放位置
- **搜索**：统一搜索英雄、地图、点位关键词
- **收藏 & 掌握**：收藏常用点位，标记已掌握查看进度
- **编辑模式**：添加、编辑、删除点位，拖拽调整顺序，上传多张图片

## 截图

### 首页

![首页](docs/screenshots/home.png)

### 地图列表

![地图列表](docs/screenshots/maps.png)

### 点位白板

![点位白板](docs/screenshots/lineup-board.png)

## 运行

### 环境要求

- [Flutter 3.x](https://flutter.dev/docs/get-started/install)（Desktop 支持）
- Windows 10+ / macOS / Linux

### 安装 & 运行

```bash
# 克隆仓库
git clone https://github.com/dcjrcjfc/valorant-lineup.git
cd valorant-lineup

# 安装依赖
flutter pub get

# 运行（Windows）
flutter run -d windows

# 运行（macOS）
flutter run -d macos

# 运行（Linux）
flutter run -d linux
```

### 构建发布版本

```bash
flutter build windows
```

构建产物在 `build/windows/x64/runner/Release/`，绿色免安装，拷贝即用。

## 技术栈

| 类别 | 技术 |
|------|------|
| 框架 | Flutter 3.x Desktop |
| 语言 | Dart |
| 本地存储 | Hive |
| 状态管理 | Provider |
| 路由 | go_router |
| 图片选择 | image_picker |

## 项目结构

```
lib/
├── main.dart                    # 入口、路由、窗口初始化
├── models/                      # 数据模型（Hive TypeAdapter）
├── providers/                   # Provider 状态管理
├── screens/                     # 页面（英雄列表、地图列表、白板、搜索、收藏、设置）
├── widgets/                     # 组件（图片编辑器、缩放图片、绘图 Painter）
├── services/                    # 数据服务（Hive CRUD、预置数据）
└── utils/                       # 常量（配色、间距、预置数据）
```

## 数据说明

- 已内置英雄头像和地图缩略图素材
- 点位图片由用户自行截图，在编辑模式下上传
- 所有数据存储在本地 Hive 数据库，无需联网

## 更新记录

详见 [CHANGELOG.md](CHANGELOG.md)。

## 许可

仅供个人学习使用。
