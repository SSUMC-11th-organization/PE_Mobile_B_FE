import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jay/data/services/app_info_service.dart';
import 'package:jay/screens/about_screen.dart';
import 'package:jay/view_models/about_view_model.dart';
import 'package:provider/provider.dart';

/// 플랫폼 플러그인 없이 버전 문구를 돌려주는 가짜 서비스입니다.
class _FakeAppInfoService extends AppInfoService {
  _FakeAppInfoService({this.fail = false});

  final bool fail;

  @override
  Future<String> getVersionLabel() async {
    if (fail) throw Exception('package_info 실패');
    return '1.0.0 (1)';
  }
}

/// 마이페이지 → 앱 정보 이동을 확인하기 위한 최소 Router입니다.
Widget _buildApp(AppInfoService service) {
  final router = GoRouter(
    initialLocation: '/my',
    routes: [
      GoRoute(
        path: '/my',
        builder: (context, state) => Scaffold(
          appBar: AppBar(
            title: const Text('내 프로필'),
            actions: [
              IconButton(
                tooltip: '앱 정보',
                icon: const Icon(Icons.info_outline),
                onPressed: () => context.push(AboutScreen.routePath),
              ),
            ],
          ),
        ),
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
  return MaterialApp.router(routerConfig: router);
}

Future<void> _openAbout(WidgetTester tester) async {
  await tester.tap(find.byTooltip('앱 정보'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('앱 정보 화면에 이름·버전·TMDB 출처가 표시된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeAppInfoService()));
    await _openAbout(tester);

    expect(find.text('앱 정보'), findsOneWidget);
    expect(find.text('MovieLog'), findsOneWidget);
    expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
    expect(
      find.text(
        'This product uses the TMDB API but is not endorsed or certified by TMDB.',
      ),
      findsOneWidget,
    );
    expect(find.text('https://www.themoviedb.org'), findsOneWidget);
  });

  testWidgets('버전을 읽지 못하면 확인할 수 없음을 표시한다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeAppInfoService(fail: true)));
    await _openAbout(tester);

    expect(find.text('버전 확인할 수 없음'), findsOneWidget);
  });

  testWidgets('뒤로가기로 마이페이지에 돌아온다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeAppInfoService()));
    await _openAbout(tester);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();

    expect(find.text('내 프로필'), findsOneWidget);
    expect(find.byType(AboutScreen), findsNothing);
  });
}
