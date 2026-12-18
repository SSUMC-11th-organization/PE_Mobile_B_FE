import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/screens/about/about_screen.dart';
import 'package:movielog/view_models/about_view_model.dart';
import 'package:provider/provider.dart';

// 10주차: 앱 정보 화면에 버전과 TMDB 출처가 실제로 그려지는지 확인.
// 버전은 플러그인 대신 가짜 Service가 돌려준 값을 사용

class _FakeAppInfoService implements AppInfoService {
  @override
  Future<String> getVersionLabel() async => '1.0.0 (1)';
}

void main() {
  testWidgets('앱 정보 화면에 버전·TMDB 로고·출처 문구가 보인다', (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: ChangeNotifierProvider(
          create: (_) => AboutViewModel(_FakeAppInfoService())..load(),
          child: const AboutScreen(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('앱 정보'), findsOneWidget);
    expect(find.text('MovieLog'), findsOneWidget);
    // 화면에 직접 적은 값이 아니라 Service가 읽어 온 값이 표시됨
    expect(find.text('버전 1.0.0 (1)'), findsOneWidget);
    expect(
      find.text(
        'This product uses the TMDB API but is not endorsed or certified by TMDB.',
      ),
      findsOneWidget,
    );

    // 화면이 쓰는 로고 경로가 앱에 실제로 포함된 asset인지 확인 (파일이 없거나 등록이 빠지면 실패)
    final assetNames = tester
        .widgetList<Image>(find.byType(Image))
        .map((image) => (image.image as AssetImage).assetName)
        .toList();
    expect(assetNames, [
      'assets/logos/movielog_logo.png',
      'assets/logos/tmdb_logo.png',
    ]);
    final manifest = await tester.runAsync(
      () => AssetManifest.loadFromAssetBundle(rootBundle),
    );
    expect(manifest!.listAssets(), containsAll(assetNames));
    expect(tester.takeException(), isNull);
  });
}
