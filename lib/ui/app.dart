import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';

import '../data/github_stats_repository.dart';
import 'debug/sprite_gallery_screen.dart';
import 'export/card_capture.dart';
import 'home/home_screen.dart';
import 'result/result_screen.dart';
import 'routes.dart';

/// 앱 루트. `/`는 입력 화면, `/?user=이름`은 결과 화면.
class DebuggardenApp extends StatelessWidget {
  const DebuggardenApp({
    super.key,
    required this.repository,
    this.initialRoute,
    this.now,
    this.animateGallery = true,
    this.savePng,
  });

  final GithubStatsRepository repository;

  /// 테스트용. null이면 브라우저 주소에서 가져온다.
  final String? initialRoute;

  /// 테스트용 시계.
  final DateTime Function()? now;

  /// 테스트용. 갤러리 애니메이션을 끌 수 있다.
  final bool animateGallery;

  /// 테스트용 PNG 저장 함수.
  final PngSaver? savePng;

  Route<void> _route(RouteSettings settings) {
    final name = settings.name;
    final user = userFromRoute(name);
    final Widget page;
    if (kDebugMode && isGalleryRoute(name)) {
      page = SpriteGalleryScreen(animate: animateGallery);
    } else if (user != null) {
      page = ResultScreen(
        username: user,
        repository: repository,
        now: now,
        savePng: savePng,
      );
    } else {
      page = const HomeScreen();
    }
    return MaterialPageRoute<void>(settings: settings, builder: (_) => page);
  }

  /// 첫 진입: 홈을 깔고, 결과·갤러리 주소면 그 위에 하나 더 쌓는다.
  /// 그래서 공유 링크로 들어와도 뒤로 가기로 입력 화면에 갈 수 있다.
  List<Route<dynamic>> _initialRoutes(String initial) {
    final home = _route(const RouteSettings(name: homeRoute));
    final isGallery = kDebugMode && isGalleryRoute(initial);
    if (userFromRoute(initial) == null && !isGallery) return [home];
    return [home, _route(RouteSettings(name: initial))];
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Debuggarden',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF2E7D32)),
        scaffoldBackgroundColor: const Color(0xFFF6FAF6),
      ),
      initialRoute: initialRoute,
      onGenerateRoute: _route,
      onGenerateInitialRoutes: _initialRoutes,
    );
  }
}
