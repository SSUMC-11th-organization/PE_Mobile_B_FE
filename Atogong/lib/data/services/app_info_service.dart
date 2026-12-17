import 'package:package_info_plus/package_info_plus.dart';

/// 10주차: 설치된 앱의 버전 정보를 읽어 화면에 보여 줄 문구로 만듦.
/// pubspec.yaml의 version: 1.0.0+1 → version은 1.0.0, buildNumber는 1
class AppInfoService {
  Future<String> getVersionLabel() async {
    final info = await PackageInfo.fromPlatform();
    return '${info.version} (${info.buildNumber})';
  }
}
