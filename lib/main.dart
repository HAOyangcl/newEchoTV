// Clean Architecture 重构后的入口
import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:window_manager/window_manager.dart';
import 'package:tray_manager/tray_manager.dart';
import 'package:fvp/fvp.dart' as fvp;
import 'app.dart';
import 'services/ad_block_service.dart';
import 'presentation/providers/douban_providers.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 初始化 fvp 以支持 Windows/macOS/Linux 视频播放
  fvp.registerWith();

  if (!kIsWeb && (Platform.isMacOS || Platform.isWindows || Platform.isLinux)) {
    await windowManager.ensureInitialized();
    WindowOptions windowOptions = const WindowOptions(
      size: Size(1280, 720),
      center: true,
      backgroundColor: Colors.transparent,
      skipTaskbar: false,
      titleBarStyle: TitleBarStyle.normal,
    );
    windowManager.waitUntilReadyToShow(windowOptions, () async {
      await windowManager.show();
      await windowManager.focus();
    });
    // 防止点击关闭按钮时退出应用
    await windowManager.setPreventClose(true);

    // 初始化系统托盘（仅 Windows 和 Linux）
    if (Platform.isWindows || Platform.isLinux) {
      await trayManager.setIcon('assets/icon/app_icon.png');
      final Menu menu = Menu(
        items: [
          MenuItem(
            key: 'show_window',
            label: '显示窗口',
          ),
          MenuItem.separator(),
          MenuItem(
            key: 'exit_app',
            label: '退出应用',
          ),
        ],
      );
      await trayManager.setContextMenu(menu);
      await trayManager.setToolTip('EchoTV');
    }
  }

  final container = ProviderContainer();
  // 初始化广告拦截服务器
  await container.read(adBlockServiceProvider).init();

  // 预加载首页豆瓣数据（避免首次访问时等待网络请求）
  // 使用 ref.listenSelf 触发 FutureProvider 执行
  container.read(hotMoviesProvider);
  container.read(hotTvShowsProvider);
  container.read(hotVarietyShowsProvider);

  runApp(
    UncontrolledProviderScope(
      container: container,
      child: const EchoTVApp(),
    ),
  );
}
