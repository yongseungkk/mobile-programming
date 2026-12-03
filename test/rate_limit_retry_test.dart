// 40명이 동시에 눌러 AI 1분 한도(429)에 걸릴 때: "사용하는 사람이 많아요" + 사람마다 다른 대기 시간 (2026-12-02).
import 'dart:math';

import 'package:cooking/features/recommendation/ui/cooldown_retry_button.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('대기 시간은 20~50초 사이에서 사람마다 다르다', () {
    final values = {for (var seed = 0; seed < 200; seed++) rateLimitWaitSeconds(Random(seed))};
    expect(values.every((s) => s >= 20 && s <= 50), isTrue);
    expect(values.length, greaterThan(10));
  });

  test('429 안내 문구는 사용자 탓이 아니라고 알린다', () {
    expect(tr.recErrRate, contains('사용하는 사람이 많아요'));
  });

  testWidgets('숫자가 줄어든 뒤에만 다시 시도를 누를 수 있다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CooldownRetryButton(
            key: const Key('retry-button'),
            seconds: 3,
            label: tr.commonRetry,
            onPressed: () => taps++,
          ),
        ),
      ),
    );
    expect(find.textContaining('3'), findsOneWidget);
    await tester.tap(find.byKey(const Key('retry-button')));
    expect(taps, 0);
    await tester.pump(const Duration(seconds: 1));
    expect(find.textContaining('2'), findsOneWidget);
    await tester.pump(const Duration(seconds: 2));
    expect(find.text(tr.commonRetry), findsOneWidget);
    await tester.tap(find.byKey(const Key('retry-button')));
    expect(taps, 1);
  });

  testWidgets('대기 시간이 0이면 바로 누를 수 있다', (tester) async {
    var taps = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: CooldownRetryButton(seconds: 0, label: tr.commonRetry, onPressed: () => taps++),
        ),
      ),
    );
    await tester.tap(find.text(tr.commonRetry));
    expect(taps, 1);
  });
}
