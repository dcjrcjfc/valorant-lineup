import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:go_router/go_router.dart';
import 'package:window_manager/window_manager.dart';
import 'utils/constants.dart';
import 'services/database_service.dart';
import 'providers/lineup_provider.dart';
import 'widgets/app_shell.dart';
import 'screens/hero_list_screen.dart';
import 'screens/map_list_screen.dart';
import 'screens/lineup_board_screen.dart';
import 'screens/search_screen.dart';
import 'screens/favorites_screen.dart';
import 'screens/settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化窗口管理器
  await windowManager.ensureInitialized();

  const windowOptions = WindowOptions(
    size: Size(800, 600),
    center: true,
    title: '无畏契约技能释放点位大全',
    titleBarStyle: TitleBarStyle.normal,
  );
  await windowManager.waitUntilReadyToShow(windowOptions, () async {
    await windowManager.show();
    await windowManager.focus();
  });

  // 初始化数据库
  await DatabaseService.init();

  runApp(const MyApp());
}

// 路由配置
final _router = GoRouter(
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/',
          builder: (context, state) => const HeroListScreen(),
        ),
        GoRoute(
          path: '/favorites',
          builder: (context, state) => const FavoritesScreen(),
        ),
        GoRoute(
          path: '/settings',
          builder: (context, state) => const SettingsScreen(),
        ),
      ],
    ),
    GoRoute(
      path: '/hero/:heroId',
      builder: (context, state) => MapListScreen(
        heroId: state.pathParameters['heroId']!,
      ),
    ),
    GoRoute(
      path: '/hero/:heroId/map/:mapId',
      builder: (context, state) => LineupBoardScreen(
        heroId: state.pathParameters['heroId']!,
        mapId: state.pathParameters['mapId']!,
      ),
    ),
    GoRoute(
      path: '/search',
      builder: (context, state) => const SearchScreen(),
    ),
  ],
);

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LineupProvider()),
      ],
      child: MaterialApp.router(
        debugShowCheckedModeBanner: false,
        title: '无畏契约技能释放点位大全',
        theme: ThemeData(
          brightness: Brightness.dark,
          scaffoldBackgroundColor: AppColors.background,
          textTheme: const TextTheme(
            titleLarge: TextStyle(
              fontSize: AppText.title,
              fontWeight: FontWeight.bold,
              color: AppColors.text,
            ),
            bodyMedium: TextStyle(
              fontSize: AppText.body,
              color: AppColors.text,
            ),
            bodySmall: TextStyle(
              fontSize: AppText.caption,
              color: AppColors.textSecondary,
            ),
          ),
          appBarTheme: const AppBarTheme(
            backgroundColor: AppColors.surface,
            foregroundColor: AppColors.text,
            elevation: 0,
            centerTitle: true,
          ),
          cardTheme: CardThemeData(
            color: AppColors.surface,
            elevation: 2,
            shadowColor: Colors.black26,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(AppRadius.md),
            ),
          ),
          navigationBarTheme: const NavigationBarThemeData(
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.primary,
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: AppColors.primary,
              foregroundColor: AppColors.text,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
            ),
          ),
          inputDecorationTheme: InputDecorationTheme(
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
          ),
          colorScheme: const ColorScheme.dark(
            primary: AppColors.primary,
            surface: AppColors.surface,
          ),
        ),
        routerConfig: _router,
      ),
    );
  }
}
