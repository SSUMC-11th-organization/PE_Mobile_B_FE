import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:go_router/go_router.dart';
import 'package:jay/data/models/common_response.dart';
import 'package:jay/data/models/create_member_request.dart';
import 'package:jay/data/models/sign_up_models.dart';
import 'package:jay/data/services/sign_up_service.dart';
import 'package:jay/screens/signup_screen.dart';
import 'package:jay/view_models/learning_member_session.dart';
import 'package:jay/view_models/signup_view_model.dart';
import 'package:provider/provider.dart';

/// 네트워크 없이 회원가입 화면을 검증하기 위한 가짜 서비스입니다.
/// 중복 확인과 가입 요청이 즉시 정해진 결과를 돌려줍니다.
class _FakeSignUpService extends SignUpService {
  _FakeSignUpService({this.nicknameAvailable = true}) : super(Dio());

  final bool nicknameAvailable;
  CreateMemberRequest? lastRequest;

  @override
  Future<bool> checkNickName(String nickname) async => nicknameAvailable;

  @override
  Future<bool> checkEmail(String email) async => true;

  @override
  Future<CommonResponse<SignUpResult>> signUp(
    CreateMemberRequest request,
  ) async {
    lastRequest = request;
    return CommonResponse(
      isSuccess: true,
      code: 'COMMON200',
      message: '성공',
      result: SignUpResult(
        memberId: 1,
        email: request.email,
        nickname: request.nickname,
      ),
    );
  }
}

/// 실제 앱의 /register Route와 같은 방식으로 SignupViewModel을 제공합니다.
/// MovieLogApp 전체(Splash·세션 복원·secure storage)를 띄우지 않고 회원가입 화면만 검증합니다.
Widget _buildApp(SignUpService service) {
  final router = GoRouter(
    initialLocation: '/register',
    routes: [
      GoRoute(
        path: '/register',
        builder: (context, state) => ChangeNotifierProvider<SignupViewModel>(
          create: (_) => SignupViewModel(service),
          child: const SignUpScreen(),
        ),
      ),
      GoRoute(
        path: '/login',
        builder: (context, state) => const Scaffold(body: Text('로그인 화면')),
      ),
    ],
  );

  return ChangeNotifierProvider<LearningMemberSession>(
    create: (_) => LearningMemberSession(),
    child: MaterialApp.router(routerConfig: router),
  );
}

Finder get _nicknameField => find.byType(TextFormField).at(0);
Finder get _emailField => find.byType(TextFormField).at(1);
Finder get _passwordField => find.byType(TextFormField).at(2);
Finder get _submitButton => find.widgetWithText(ElevatedButton, '가입하기');
Finder _checkButton(int index) =>
    find.widgetWithText(ElevatedButton, '중복 확인').at(index);

bool _isSubmitEnabled(WidgetTester tester) {
  return tester.widget<ElevatedButton>(_submitButton).onPressed != null;
}

Future<void> _tapVisible(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

/// 유효한 값 입력 → 닉네임·이메일 중복 확인 → 약관 동의까지 진행합니다.
Future<void> _fillValidForm(WidgetTester tester) async {
  await tester.enterText(_nicknameField, '무비러버');
  await tester.enterText(_emailField, 'movie@example.com');
  await tester.enterText(_passwordField, 'password1234');
  await tester.pump();
  await _tapVisible(tester, _checkButton(0));
  await _tapVisible(tester, _checkButton(1));
  await _tapVisible(tester, find.byType(Checkbox));
}

void main() {
  testWidgets('회원가입 화면이 표시된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeSignUpService()));

    expect(find.text('회원가입'), findsOneWidget);
    expect(find.byType(TextFormField), findsNWidgets(3));
  });

  testWidgets('입력 전에는 가입하기 버튼이 비활성화된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeSignUpService()));

    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('잘못된 입력에는 한국어 오류 메시지가 표시된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeSignUpService()));

    await tester.enterText(_nicknameField, 'a');
    await tester.enterText(_emailField, 'test@');
    await tester.enterText(_passwordField, '123');
    await tester.pump();

    expect(find.text('닉네임은 2자 이상이어야 합니다.'), findsOneWidget);
    expect(find.text('올바른 이메일 형식이 아닙니다.'), findsOneWidget);
    expect(find.text('비밀번호는 8자 이상이어야 합니다.'), findsOneWidget);
    expect(find.byIcon(Icons.error_outline), findsNWidgets(3));
  });

  testWidgets('입력이 유효해도 중복 확인과 약관 동의 전에는 비활성화된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeSignUpService()));

    await tester.enterText(_nicknameField, '무비러버');
    await tester.enterText(_emailField, 'movie@example.com');
    await tester.enterText(_passwordField, 'password1234');
    await tester.pump();

    expect(find.byIcon(Icons.check_circle), findsNWidgets(3));
    expect(_isSubmitEnabled(tester), isFalse);

    await _tapVisible(tester, _checkButton(0));
    await _tapVisible(tester, _checkButton(1));
    expect(find.text('사용할 수 있는 닉네임입니다.'), findsOneWidget);
    expect(find.text('사용할 수 있는 이메일입니다.'), findsOneWidget);
    // 약관 동의 전
    expect(_isSubmitEnabled(tester), isFalse);

    await _tapVisible(tester, find.byType(Checkbox));
    expect(_isSubmitEnabled(tester), isTrue);

    await _tapVisible(tester, find.byType(Checkbox));
    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('입력 하나가 무효해지면 버튼이 다시 비활성화된다', (tester) async {
    await tester.pumpWidget(_buildApp(_FakeSignUpService()));
    await _fillValidForm(tester);
    expect(_isSubmitEnabled(tester), isTrue);

    await tester.enterText(_passwordField, '1234567');
    await tester.pump();

    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('중복된 닉네임이면 안내가 표시되고 가입할 수 없다', (tester) async {
    await tester.pumpWidget(
      _buildApp(_FakeSignUpService(nicknameAvailable: false)),
    );

    await tester.enterText(_nicknameField, '무비러버');
    await tester.pump();
    await _tapVisible(tester, _checkButton(0));

    expect(find.text('이미 사용중인 닉네임입니다.'), findsOneWidget);
    expect(_isSubmitEnabled(tester), isFalse);
  });

  testWidgets('가입에 성공하면 안내 후 로그인 화면으로 이동한다', (tester) async {
    final service = _FakeSignUpService();
    await tester.pumpWidget(_buildApp(service));
    await _fillValidForm(tester);

    await _tapVisible(tester, _submitButton);

    expect(service.lastRequest?.email, 'movie@example.com');
    expect(service.lastRequest?.nickname, '무비러버');
    expect(find.text('회원가입이 완료됐어요. 로그인해 주세요.'), findsOneWidget);
    expect(find.text('로그인 화면'), findsOneWidget);

    // SnackBar 표시 시간이 끝날 때까지 진행해 남은 Timer가 없게 합니다.
    await tester.pumpAndSettle(const Duration(seconds: 5));
  });

  testWidgets('키보드가 열린 작은 화면에서도 Overflow가 없다', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1.0;
    tester.view.viewInsets = const FakeViewPadding(bottom: 300);
    addTearDown(tester.view.reset);

    await tester.pumpWidget(_buildApp(_FakeSignUpService()));
    await tester.enterText(_nicknameField, 'a');
    await tester.pump();

    expect(tester.takeException(), isNull);

    // 키보드가 열려 있어도 스크롤로 하단 버튼까지 접근할 수 있다.
    await tester.ensureVisible(_submitButton);
    await tester.pump();
    expect(tester.takeException(), isNull);
  });
}
