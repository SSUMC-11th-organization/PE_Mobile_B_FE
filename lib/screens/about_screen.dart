import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../theme/app_colors.dart';
import '../theme/app_text_styles.dart';
import '../view_models/about_view_model.dart';
import '../view_models/load_phase.dart';
import '../widgets/common_app_bar.dart';

// 앱 정보 — 앱 버전과 TMDB 출처 표기
// 마이페이지(/my) 위에 root Navigator로 띄움 → 하단 NavigationBar 없음, 뒤로가기는 /my로
class AboutScreen extends StatelessWidget {
  const AboutScreen({super.key});

  // TMDB 이용 약관의 출처 표기 문구 (번역·수정하지 않음)
  static const tmdbNotice =
      'This product uses the TMDB API but is not endorsed or certified by TMDB.';

  @override
  Widget build(BuildContext context) {
    final vm = context.watch<AboutViewModel>();

    return Scaffold(
      appBar: CommonAppBar(
        title: '앱 정보',
        onBack: () => context.canPop() ? context.pop() : context.go('/my'),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 32),
          children: [
            Center(
              child: Image.asset(
                'assets/logos/movielog_logo.png',
                width: 96,
                height: 96,
              ),
            ),
            const SizedBox(height: 16),
            _VersionSection(vm: vm),
            const SizedBox(height: 32),
            const Divider(),
            const SizedBox(height: 24),
            const Text('데이터 출처', style: AppTextStyles.titleMedium),
            const SizedBox(height: 12),
            // TMDB 공식 로고 — 폭만 지정해 원본 비율 유지
            Align(
              alignment: Alignment.centerLeft,
              child: Image.asset(
                'assets/logos/tmdb_logo.png',
                width: 84,
                semanticLabel: 'TMDB 로고',
              ),
            ),
            const SizedBox(height: 12),
            const Text(tmdbNotice, style: AppTextStyles.bodyMedium),
          ],
        ),
      ),
    );
  }
}

// 앱 이름 + 버전 — 로딩/오류(다시 시도)/값 표시
class _VersionSection extends StatelessWidget {
  const _VersionSection({required this.vm});

  final AboutViewModel vm;

  @override
  Widget build(BuildContext context) {
    switch (vm.phase) {
      case LoadPhase.ready:
        final info = vm.info!;
        return Column(
          children: [
            const Text(
              'MovieLog',
              textAlign: TextAlign.center,
              style: AppTextStyles.titleLarge,
            ),
            const SizedBox(height: 4),
            Text(
              '버전 ${info.displayVersion}',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
          ],
        );
      case LoadPhase.error:
        return Column(
          children: [
            const Text(
              '버전 정보를 불러오지 못했습니다.',
              textAlign: TextAlign.center,
              style: AppTextStyles.bodySmall,
            ),
            TextButton(
              onPressed: vm.load,
              style: TextButton.styleFrom(foregroundColor: AppColors.violet),
              child: const Text('다시 시도'),
            ),
          ],
        );
      case LoadPhase.idle:
      case LoadPhase.loading:
      case LoadPhase.empty:
        return const Center(
          child: SizedBox(
            width: 24,
            height: 24,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        );
    }
  }
}
