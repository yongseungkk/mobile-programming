import 'package:cooking/core/failures.dart';
import 'package:cooking/core/text_limits.dart';
import 'package:cooking/core/validators.dart';
import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

/// docs/test-report-2026-11-29.md 에서 찾은 오류(E1~E14) 수정 확인
void main() {
  tearDown(() => appLocale.value = const Locale('ko'));

  group('E1·E5·E6 오류 종류별 안내', () {
    test('사진 저장소 오류를 연결 문제로 안내하지 않는다', () {
      expect(
        failureMessage(
          StorageException('Payload too large', statusCode: '413'),
        ),
        tr.postImageTooLarge,
      );
      expect(
        failureMessage(
          StorageException(
            'new row violates row-level security policy',
            statusCode: '400',
          ),
        ),
        tr.errNoPermission,
      );
      expect(
        failureMessage(
          StorageException('mime type image/gif is not supported'),
        ),
        tr.postImageUnsupported,
      );
      expect(
        failureMessage(StorageException('boom', statusCode: '500')),
        tr.errImageUpload,
      );
      expect(
        failureMessage(StorageException('boom', statusCode: '500')),
        isNot(tr.errConnection),
      );
    });

    test('지워진 글·만료된 로그인은 따로 안내한다', () {
      expect(
        failureMessage(const PostgrestException(message: 'fk', code: '23503')),
        tr.errPostGone,
      );
      expect(
        failureMessage(
          const PostgrestException(message: 'JWT expired', code: 'PGRST303'),
        ),
        tr.errSessionExpired,
      );
    });
  });

  group('E3 이모지 글자 수', () {
    const flag = '🇰🇷'; // 화면 1자, 서버 2자

    test('입력을 서버와 같은 방식으로 자르고, 이모지를 반쯤 자르지 않는다', () {
      final formatter = RuneLimitFormatter(80);
      final result = formatter.formatEditUpdate(
        TextEditingValue.empty,
        TextEditingValue(text: flag * 41),
      );
      expect(result.text, flag * 40);
      expect(runeLength(result.text), 80);
      // 이렇게 잘린 제목은 검사도 통과한다 (화면과 검사가 같은 수를 센다).
      expect(Validators.title(result.text), isNull);
    });

    test('가득 찬 칸 가운데에 입력하면 기존 글을 자르지 않고 새 입력을 막는다', () {
      final formatter = RuneLimitFormatter(80);
      final full = TextEditingValue(
        text: flag * 40,
        selection: const TextSelection.collapsed(offset: 20),
      );
      final typed = TextEditingValue(
        text: '${flag * 5}가나다${flag * 35}',
        selection: const TextSelection.collapsed(offset: 23),
      );
      expect(formatter.formatEditUpdate(full, typed).text, flag * 40);
    });

    test('남은 자리만큼만 새 입력을 넣고 뒤쪽 글은 지킨다', () {
      final formatter = RuneLimitFormatter(10);
      const old = TextEditingValue(text: '가나다라마바사아');
      const typed = TextEditingValue(text: '가나ABCDE다라마바사아');
      final result = formatter.formatEditUpdate(old, typed);
      expect(result.text, '가나AB다라마바사아');
      expect(result.selection.baseOffset, 4);
    });

    testWidgets('글자 수 표시도 서버 기준으로 센다', (tester) async {
      final controller = TextEditingController(text: flag * 3);
      addTearDown(controller.dispose);
      await tester.pumpWidget(
        MaterialApp(
          home: Material(
            child: TextField(
              controller: controller,
              inputFormatters: [RuneLimitFormatter(80)],
              buildCounter: runeCounter(controller, 80),
            ),
          ),
        ),
      );
      expect(find.text('6/80'), findsOneWidget);
    });
  });

  group('영어 문구', () {
    test('1개일 때 단수형으로 쓴다', () {
      appLocale.value = const Locale('en');
      expect(tr.recFridge(1), 'My fridge · 1 item');
      expect(tr.recFridge(3), 'My fridge · 3 items');
      expect(tr.postLikeCount(1), '1 like');
      expect(tr.postLikeCount(2), '2 likes');
      expect(tr.recExpiredExcluded(1), startsWith('1 expired ingredient will'));
    });

    test('마이페이지 숫자 이름이 실제 내용과 맞다 (E8)', () {
      expect(tr.myStatSaved, '즐겨찾기한 글');
      expect(tr.myStatWritten, '내가 쓴 글');
      appLocale.value = const Locale('en');
      expect(tr.myStatSaved, 'Bookmarked');
    });
  });
}
