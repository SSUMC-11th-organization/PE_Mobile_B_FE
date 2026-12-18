import 'package:flutter/foundation.dart';

import '../data/services/app_info_service.dart';

/// 10주차: 앱 정보 화면에 보여 줄 버전 문구 상태.
/// 읽는 데 실패해도 화면 전체를 오류로 만들지 않고 문구만 바꿈
class AboutViewModel extends ChangeNotifier {
  AboutViewModel(this._service);

  final AppInfoService _service;

  String _versionLabel = '확인 중...';
  bool _disposed = false;

  String get versionLabel => _versionLabel;

  Future<void> load() async {
    try {
      _versionLabel = await _service.getVersionLabel();
    } catch (_) {
      _versionLabel = '확인할 수 없음';
    }
    // 버전을 읽는 동안 화면을 벗어났다면 알리지 않음
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
