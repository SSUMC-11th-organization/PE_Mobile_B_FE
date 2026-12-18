import 'package:flutter/foundation.dart';

import '../core/utils/safe_notify.dart';
import '../data/services/app_info_service.dart';

class AboutViewModel extends ChangeNotifier with SafeNotify {
  AboutViewModel(this._service);

  final AppInfoService _service;

  String _versionLabel = '확인 중...';

  String get versionLabel => _versionLabel;

  Future<void> load() async {
    try {
      _versionLabel = await _service.getVersionLabel();
    } catch (_) {
      _versionLabel = '확인할 수 없음';
    }
    notifyIfAlive();
  }
}
