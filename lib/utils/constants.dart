import 'package:flutter/material.dart';

// 深色主题配色
class AppColors {
  static const Color background = Color(0xFF1A1A2E);
  static const Color surface = Color(0xFF16213E);
  static const Color card = Color(0xFF0F3460);
  static const Color primary = Color(0xFFE94560);
  static const Color text = Color(0xFFEEEEEE);
  static const Color textSecondary = Color(0xFFAAAAAA);
  static const Color success = Color(0xFF4CAF50);
  static const Color favorite = Color(0xFFFFD700);

  // 搜索类型标签颜色
  static const Color tagHero = Color(0xFF42A5F5);
  static const Color tagMap = Color(0xFF66BB6A);
  static const Color tagLineup = Color(0xFFEF5350);

  // 画笔颜色预设
  static const List<Color> drawingColors = [
    Color(0xFFEF5350), // 红
    Color(0xFFFFEE58), // 黄
    Color(0xFF66BB6A), // 绿
    Color(0xFF42A5F5), // 蓝
    Color(0xFFFFFFFF), // 白
  ];
}

// Design Token — 圆角、间距、字号
class AppRadius {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
}

class AppSpacing {
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
}

class AppText {
  static const double title = 18;
  static const double body = 14;
  static const double caption = 12;
}

class LineupSide {
  static const int attack = 0;
  static const int defense = 1;

  static String label(int side) => side == attack ? '进攻方' : '防守方';
  static String emoji(int side) => side == attack ? '⚔️' : '🛡️';
}

class LineupSite {
  static const int a = 0;
  static const int b = 1;
  static const int c = 2;

  static String label(int site) {
    switch (site) {
      case a:
        return 'A 点';
      case b:
        return 'B 点';
      case c:
        return 'C 点';
      default:
        return 'A 点';
    }
  }
}

class PresetHeroes {
  static const List<String> defaultSelectedHeroIds = [
    'breach',
    'fade',
    'kayo',
    'sova',
  ];

  static const List<Map<String, String>> heroes = [
    {'id': 'astra', 'name': '星礈', 'icon': 'assets/heroes/astra.png'},
    {'id': 'sova', 'name': '猎枭', 'icon': 'assets/heroes/sova.webp'},
    {'id': 'brimstone', 'name': '炼狱', 'icon': 'assets/heroes/brimstone.png'},
    {'id': 'chamber', 'name': '尚勃勒', 'icon': 'assets/heroes/chamber.png'},
    {'id': 'clove', 'name': '暮蝶', 'icon': 'assets/heroes/clove.png'},
    {'id': 'cypher', 'name': '零', 'icon': 'assets/heroes/cypher.png'},
    {'id': 'deadlock', 'name': '钢锁', 'icon': 'assets/heroes/deadlock.png'},
    {'id': 'gekko', 'name': '盖可', 'icon': 'assets/heroes/gekko.png'},
    {'id': 'harbor', 'name': '海神', 'icon': 'assets/heroes/harbor.png'},
    {'id': 'iso', 'name': '壹决', 'icon': 'assets/heroes/iso.png'},
    {'id': 'jett', 'name': '捷风', 'icon': 'assets/heroes/jett.png'},
    {'id': 'kayo', 'name': 'K/O', 'icon': 'assets/heroes/kayo.webp'},
    {'id': 'killjoy', 'name': '奇乐', 'icon': 'assets/heroes/killjoy.png'},
    {'id': 'miks', 'name': '迷核', 'icon': 'assets/heroes/miks.png'},
    {'id': 'neon', 'name': '霓虹', 'icon': 'assets/heroes/neon.png'},
    {'id': 'omen', 'name': '幽影', 'icon': 'assets/heroes/omen.png'},
    {'id': 'phoenix', 'name': '不死鸟', 'icon': 'assets/heroes/phoenix.png'},
    {'id': 'raze', 'name': '雷兹', 'icon': 'assets/heroes/raze.png'},
    {'id': 'reyna', 'name': '芮娜', 'icon': 'assets/heroes/reyna.png'},
    {'id': 'sage', 'name': '贤者', 'icon': 'assets/heroes/sage.png'},
    {'id': 'skye', 'name': '斯凯', 'icon': 'assets/heroes/skye.png'},
    {'id': 'tejo', 'name': '钛狐', 'icon': 'assets/heroes/tejo.png'},
    {'id': 'veto', 'name': '禁灭', 'icon': 'assets/heroes/veto.png'},
    {'id': 'viper', 'name': '蝰蛇', 'icon': 'assets/heroes/viper.png'},
    {'id': 'vyse', 'name': '维斯', 'icon': 'assets/heroes/vyse.png'},
    {'id': 'waylay', 'name': '幻棱', 'icon': 'assets/heroes/waylay.png'},
    {'id': 'yoru', 'name': '夜露', 'icon': 'assets/heroes/yoru.png'},
    {'id': 'breach', 'name': '铁臂', 'icon': 'assets/heroes/breach.webp'},
    {'id': 'fade', 'name': '黑梦', 'icon': 'assets/heroes/fade.webp'},
  ];
}

class PresetMaps {
  // sites: 'abc' 表示有 A/B/C 三个点，'ab' 表示只有 A/B
  static const List<Map<String, String>> maps = [
    {'id': 'lianhuagucheng', 'name': '莲华古城', 'image': 'assets/maps/lianhuagucheng.png', 'sites': 'abc'},
    {'id': 'liebianxiagu', 'name': '裂变峡谷', 'image': 'assets/maps/liebianxiagu.png', 'sites': 'ab'},
    {'id': 'nihongding', 'name': '霓虹町', 'image': 'assets/maps/nihongding.png', 'sites': 'ab'},
    {'id': 'riluozhicheng', 'name': '日落之城', 'image': 'assets/maps/riluozhicheng.png', 'sites': 'ab'},
    {'id': 'senhandonggang', 'name': '森寒冬港', 'image': 'assets/maps/senhandonggang.png', 'sites': 'ab'},
    {'id': 'shenhaimingzhu', 'name': '深海明珠', 'image': 'assets/maps/shenhaimingzhu.png', 'sites': 'ab'},
    {'id': 'weifengdaoyu', 'name': '微风岛屿', 'image': 'assets/maps/weifengdaoyu.png', 'sites': 'ab'},
    {'id': 'yahaixuancheng', 'name': '亚海悬城', 'image': 'assets/maps/yahaixuancheng.png', 'sites': 'ab'},
    {'id': 'yanhaikuangzhen', 'name': '盐海矿镇', 'image': 'assets/maps/yanhaikuangzhen.png', 'sites': 'ab'},
    {'id': 'yinshixiusuo', 'name': '隐世修所', 'image': 'assets/maps/yinshixiusuo.png', 'sites': 'abc'},
    {'id': 'yousuidiku', 'name': '幽邃地窟', 'image': 'assets/maps/yousuidiku.png', 'sites': 'ab'},
    {'id': 'yuangongzhongzhen', 'name': '源工重镇', 'image': 'assets/maps/yuangongzhongzhen.png', 'sites': 'ab'},
  ];
}
