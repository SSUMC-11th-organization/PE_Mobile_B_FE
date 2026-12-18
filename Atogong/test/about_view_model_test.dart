import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:movielog/data/services/app_info_service.dart';
import 'package:movielog/view_models/about_view_model.dart';

// 10주차: 플러그인 없이 돌릴 수 있도록 AppInfoService를 가짜로 바꿔 ViewModel의 문구만 확인

class _FakeAppInfoService implements AppInfoService {
  _FakeAppInfoService(this._result);

  final Future<String> Function() _result;

  @override
  Future<String> getVersionLabel() => _result();
}

void main() {
  group('AboutViewModel', () {
    test('읽기 전에는 "확인 중..."이고, 읽고 나면 버전 문구로 바뀐다', () async {
      final vm = AboutViewModel(_FakeAppInfoService(() async => '1.0.0 (1)'));
      var notified = 0;
      vm.addListener(() => notified++);

      expect(vm.versionLabel, '확인 중...');
      await vm.load();

      expect(vm.versionLabel, '1.0.0 (1)');
      expect(notified, 1);
    });

    test('읽기에 실패하면 오류를 던지지 않고 "확인할 수 없음"을 보여 준다', () async {
      final vm = AboutViewModel(
        _FakeAppInfoService(() async => throw StateError('plugin missing')),
      );

      await vm.load();

      expect(vm.versionLabel, '확인할 수 없음');
    });

    test('읽는 동안 화면을 벗어나면(dispose) 알림을 보내지 않는다', () async {
      final pending = Completer<String>();
      final vm = AboutViewModel(_FakeAppInfoService(() => pending.future));

      final loading = vm.load();
      vm.dispose();
      pending.complete('1.0.0 (1)');

      // dispose된 ChangeNotifier에 notifyListeners()를 부르면 예외가 나므로, 정상 종료가 곧 검증
      await expectLater(loading, completes);
    });
  });
}
