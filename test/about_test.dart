import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/screens/about_screen.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:movielog/view_models/load_phase.dart';
import 'package:provider/provider.dart';

class _FakeAppInfoService implements AppInfoService {
  _FakeAppInfoService({this.fail = false});

  bool fail;

  @override
  Future<AppInfo> load() async {
    if (fail) throw Exception('package info unavailable');
    return const AppInfo(
      appName: 'movielog',
      version: '1.0.0',
      buildNumber: '1',
    );
  }
}

// /my → /my/about 으로 push한 상태를 만들어 뒤로가기까지 확인
GoRouter _router(AppInfoService service) => GoRouter(
  initialLocation: '/my',
  routes: [
    GoRoute(
      path: '/my',
      builder: (context, state) => const Scaffold(body: Text('MY')),
      routes: [
        GoRoute(
          path: 'about',
          builder: (context, state) => ChangeNotifierProvider(
            create: (_) => AboutViewModel(service)..load(),
            child: const AboutScreen(),
          ),
        ),
      ],
    ),
  ],
);

void main() {
  test('AboutViewModel: 성공하면 ready와 버전, 실패하면 error', () async {
    final ok = AboutViewModel(_FakeAppInfoService());
    await ok.load();
    expect(ok.phase, LoadPhase.ready);
    expect(ok.info!.displayVersion, '1.0.0 (1)');

    final failing = AboutViewModel(_FakeAppInfoService(fail: true));
    await failing.load();
    expect(failing.phase, LoadPhase.error);
    expect(failing.info, isNull);
  });

  testWidgets('AboutScreen: 버전과 TMDB 문구를 표시하고 뒤로가기로 /my에 돌아간다', (tester) async {
    final router = _router(_FakeAppInfoService());
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/my/about');
    await tester.pumpAndSettle();

    expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
    expect(find.text(AboutScreen.tmdbNotice), findsOneWidget);
    expect(
      find.image(const AssetImage('assets/logos/tmdb_logo.png')),
      findsOneWidget,
    );
    expect(
      AboutScreen.tmdbNotice,
      'This product uses the TMDB API but is not endorsed or certified by TMDB.',
    );

    await tester.tap(find.byIcon(Icons.arrow_back));
    await tester.pumpAndSettle();
    expect(find.text('MY'), findsOneWidget);
  });

  testWidgets('AboutScreen: 버전 조회 실패 시 다시 시도 버튼', (tester) async {
    final service = _FakeAppInfoService(fail: true);
    final router = _router(service);
    await tester.pumpWidget(MaterialApp.router(routerConfig: router));
    router.push('/my/about');
    await tester.pumpAndSettle();

    expect(find.text('버전 정보를 불러오지 못했습니다.'), findsOneWidget);
    service.fail = false;
    await tester.tap(find.text('다시 시도'));
    await tester.pumpAndSettle();
    expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
  });
}
