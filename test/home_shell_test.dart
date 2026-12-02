import 'package:cooking/app.dart';
import 'package:cooking/features/my_page/my_page.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shared_preferences_platform_interface/in_memory_shared_preferences_async.dart';
import 'package:shared_preferences_platform_interface/shared_preferences_async_platform_interface.dart';

import 'support/fakes.dart';
import 'support/settle.dart';

/// 통합 확인: 로그인 뒤 공통 홈에서 팀원 4명의 화면이 모두 열린다.
void main() {
  testWidgets('로그인 뒤 식재료 탭이 먼저 보이고 4개 탭이 모두 열린다', (tester) async {
    // 식재료(용승)는 SharedPreferencesAsync, 추천(찬범)·마이페이지(경환)는 SharedPreferences를 쓴다.
    final original = SharedPreferencesAsyncPlatform.instance;
    SharedPreferencesAsyncPlatform.instance =
        InMemorySharedPreferencesAsync.empty();
    addTearDown(() => SharedPreferencesAsyncPlatform.instance = original);
    SharedPreferences.setMockInitialValues({});

    final auth = FakeAuthRepository(user: testUser);
    addTearDown(auth.changes.close);
    await tester.pumpWidget(
      MyApp(authRepository: auth, postRepository: FakePostRepository()),
    );
    await tester.pumpAndSettle();

    expect(find.text('나의 식재료'), findsOneWidget);

    await tester.tap(find.text('메뉴 추천'));
    // 추천 탭은 마이페이지 저장소도 읽는다. 그 저장소는 기기 기능(path_provider)을 실제로 불러
    // 가짜 시간만 흘리는 pumpAndSettle로는 끝나지 않으므로, 실제 비동기 작업을 잠깐 돌려 준다.
    await settleWithRealAsync(tester);
    expect(find.text('오늘의 한 끼'), findsOneWidget);

    await tester.tap(find.text('커뮤니티'));
    await tester.pumpAndSettle();
    expect(find.text('우리의 부엌'), findsOneWidget);

    // 마이페이지(경환)는 image_picker·path_provider 기기 기능을 불러 테스트 환경에서는
    // 로딩이 끝나지 않을 수 있다. 여기서는 화면이 열리는 것까지만 확인한다.
    await tester.tap(find.text('마이페이지'));
    await tester.pump(const Duration(milliseconds: 500));
    expect(find.byType(MyPageScreen), findsOneWidget);

    expect(tester.takeException(), isNull);
  });
}
