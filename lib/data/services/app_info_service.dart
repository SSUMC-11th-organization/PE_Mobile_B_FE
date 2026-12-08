import 'package:package_info_plus/package_info_plus.dart';

// 앱 정보 화면에 표시할 값 — pubspec.yaml의 version(이름+빌드 번호)에서 옴
class AppInfo {
  const AppInfo({
    required this.appName,
    required this.version,
    required this.buildNumber,
  });

  final String appName;
  final String version; // 예: 1.0.0
  final String buildNumber; // 예: 1

  // 화면 표시용 — 빌드 번호가 없으면 버전만
  String get displayVersion =>
      buildNumber.isEmpty ? version : '$version ($buildNumber)';
}

// 설치된 앱의 이름·버전을 읽음 (package_info_plus)
// 테스트에서는 이 클래스를 implements한 가짜로 바꿔 끼움
class AppInfoService {
  const AppInfoService();

  Future<AppInfo> load() async {
    final info = await PackageInfo.fromPlatform();
    return AppInfo(
      appName: info.appName,
      version: info.version,
      buildNumber: info.buildNumber,
    );
  }
}
