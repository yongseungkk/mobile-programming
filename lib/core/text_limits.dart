import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

/// 글자 수를 서버(DB char_length)·검사(Validators)와 같은 방식(코드포인트)으로 센다.
///
/// Flutter의 기본 maxLength는 화면 글자(🇰🇷 = 1자)로 세지만
/// 서버와 검사는 코드포인트(🇰🇷 = 2자)로 센다. 둘이 다르면
/// "41/80"으로 보이는데 "80자 이내로…"로 거절되는 일이 생겨서 셈을 맞춘다.
int runeLength(String text) => text.runes.length;

/// 코드포인트 기준으로 [max]자를 넘는 입력을 막는다.
class RuneLimitFormatter extends TextInputFormatter {
  RuneLimitFormatter(this.max);
  final int max;

  @override
  TextEditingValue formatEditUpdate(
    TextEditingValue oldValue,
    TextEditingValue newValue,
  ) {
    if (runeLength(newValue.text) <= max) return newValue;
    // 넘친 경우, 이미 있던 글은 그대로 두고 **새로 넣은 부분만** 줄인다.
    // (가운데에 입력해도 뒤쪽 글이 잘려 나가지 않게)
    final before = oldValue.text.runes.toList();
    final after = newValue.text.runes.toList();
    var start = 0;
    while (start < before.length &&
        start < after.length &&
        before[start] == after[start]) {
      start++;
    }
    var endBefore = before.length;
    var endAfter = after.length;
    while (endBefore > start &&
        endAfter > start &&
        before[endBefore - 1] == after[endAfter - 1]) {
      endBefore--;
      endAfter--;
    }
    final prefix = String.fromCharCodes(after.sublist(0, start));
    final suffix = String.fromCharCodes(after.sublist(endAfter));
    final inserted = String.fromCharCodes(after.sublist(start, endAfter));
    var budget = max - (start + after.length - endAfter);
    if (budget <= 0) return oldValue;
    // 이모지를 반쯤 자르지 않게 화면 글자 단위로 줄인다.
    final kept = StringBuffer();
    for (final char in inserted.characters) {
      final size = runeLength(char);
      if (size > budget) break;
      kept.write(char);
      budget -= size;
    }
    final text = '$prefix$kept$suffix';
    return TextEditingValue(
      text: text,
      selection: TextSelection.collapsed(offset: prefix.length + kept.length),
    );
  }
}

/// 코드포인트 기준 글자 수 표시 ("41/80"). maxLength 대신 쓴다.
InputCounterWidgetBuilder runeCounter(
  TextEditingController controller,
  int max,
) =>
    (context, {required currentLength, required isFocused, maxLength}) =>
        Text('${runeLength(controller.text)}/$max');
