import 'package:flutter_test/flutter_test.dart';

/// 실제 비동기 작업(기기 기능 호출, 파일 읽기)이 끝날 수 있게 진짜 시간을 조금씩 흘리며 화면을 그린다.
/// pumpAndSettle은 가짜 시간만 흘려서 이런 작업을 기다리지 못한다.
Future<void> settleWithRealAsync(WidgetTester tester, {int rounds = 10}) async {
  for (var i = 0; i < rounds; i++) {
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 20)),
    );
    await tester.pump(const Duration(milliseconds: 100));
  }
}
