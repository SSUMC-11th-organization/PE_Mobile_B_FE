import 'package:flutter/foundation.dart';

import '../core/utils/safe_notify.dart';
import '../data/services/app_info_service.dart';
import 'load_phase.dart';

// 앱 정보 화면 — 앱 이름·버전을 한 번 읽어 보관
// 상태: idle → loading → ready / error (empty는 쓰지 않음)
class AboutViewModel extends ChangeNotifier with SafeNotify {
  AboutViewModel(this._appInfoService);

  final AppInfoService _appInfoService;

  LoadPhase _phase = LoadPhase.idle;
  AppInfo? _info;

  LoadPhase get phase => _phase;
  AppInfo? get info => _info;

  Future<void> load() async {
    if (_phase == LoadPhase.loading) return; // 중복 요청 방지
    _phase = LoadPhase.loading;
    notifyIfAlive();

    try {
      final info = await _appInfoService.load();
      if (isDisposed) return;
      _info = info;
      _phase = LoadPhase.ready;
    } catch (_) {
      if (isDisposed) return;
      _phase = LoadPhase.error;
    }
    notifyIfAlive();
  }
}
