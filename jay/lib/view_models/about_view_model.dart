import 'package:flutter/foundation.dart';

import '../data/services/app_info_service.dart';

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
      // 버전을 읽지 못해도 앱 정보 화면 전체가 오류가 되지 않게 문구만 바꿉니다.
      _versionLabel = '확인할 수 없음';
    }
    // 버전을 읽는 동안 화면을 벗어나 dispose됐다면 알리지 않습니다.
    if (_disposed) return;
    notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}
