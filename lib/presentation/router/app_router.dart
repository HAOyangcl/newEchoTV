import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../pages/home.dart';
import '../../pages/explore.dart';
import '../../pages/live.dart';
import '../../pages/play.dart';
import '../../pages/settings.dart';
import '../../pages/search.dart';
import '../../widgets/main_layout.dart';
import 'app_routes.dart';

/// 应用路由配置
final GoRouter appRouter = GoRouter(
  initialLocation: AppRoutes.home,
  routes: [
    // 独立播放页（不在 MainLayout 内）
    GoRoute(
      path: AppRoutes.play,
      pageBuilder: (context, state) {
        final params = state.uri.queryParameters;
        return MaterialPage(
          child: PlayPage(
            videoUrl: params['url'] ?? '',
            title: params['title'] ?? '正在播放',
          ),
        );
      },
    ),

    // ShellRoute 包裹主布局
    ShellRoute(
      builder: (context, state, child) {
        return MainLayout(
          currentPath: state.matchedLocation,
          child: child,
        );
      },
      routes: [
        GoRoute(
          path: AppRoutes.home,
          pageBuilder: (context, state) => MaterialPage(
            child: const HomePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.movies,
          pageBuilder: (context, state) => MaterialPage(
            key: const ValueKey('explore_movie'),
            child: const ExplorePage(title: '电影', type: 'movie'),
          ),
        ),
        GoRoute(
          path: AppRoutes.series,
          pageBuilder: (context, state) => MaterialPage(
            key: const ValueKey('explore_tv'),
            child: const ExplorePage(title: '剧集', type: 'tv'),
          ),
        ),
        GoRoute(
          path: AppRoutes.anime,
          pageBuilder: (context, state) => MaterialPage(
            key: const ValueKey('explore_anime'),
            child: const ExplorePage(title: '动漫', type: 'anime'),
          ),
        ),
        GoRoute(
          path: AppRoutes.variety,
          pageBuilder: (context, state) => MaterialPage(
            key: const ValueKey('explore_show'),
            child: const ExplorePage(title: '综艺', type: 'show'),
          ),
        ),
        GoRoute(
          path: AppRoutes.live,
          pageBuilder: (context, state) => MaterialPage(
            child: const LivePage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.search,
          pageBuilder: (context, state) => MaterialPage(
            child: const SearchPage(),
          ),
        ),
        GoRoute(
          path: AppRoutes.settings,
          pageBuilder: (context, state) => MaterialPage(
            child: const SettingsPage(),
          ),
        ),
      ],
    ),
  ],
);
