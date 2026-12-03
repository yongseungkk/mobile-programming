/// 만든 요리를 커뮤니티에 공유 (일주일 식단 5단계, 도원 추가, 2026-12-03).
/// 기록 직후 권유 → 제목·재료·만드는 법이 채워진 글쓰기 → 사용자가 사진을 고르고 [올리기].
/// 사진은 글에만 저장하고, 기록에는 글 번호만 남긴다.
library;

import 'package:flutter/material.dart';

import '../../l10n/l10n.dart';
import '../community/post.dart';
import '../community/post_editor_page.dart';
import '../community/post_repository.dart';
import 'cooked_dish.dart';
import 'cooked_dish_controller.dart';

typedef ShareText = ({String title, String body});

/// 커뮤니티 글 제목 최대 길이와 본문 최대 길이(서버 규칙과 같음).
const _maxTitle = 80;
const _maxBody = 5000;

String _cut(String text, int max) {
  final runes = text.runes;
  if (runes.length <= max) return text;
  return String.fromCharCodes(runes.take(max - 1)) + '…';
}

/// 공유 글의 제목·본문. 본문은 요약, 재료(이름 양), 만드는 법(번호)이다.
ShareText shareTextFor(CookedDish dish) {
  final lines = <String>[
    if (dish.summary.trim().isNotEmpty) ...[dish.summary.trim(), ''],
    tr.shareIngredients,
    for (final i in dish.ingredients) '- ${i.name} ${i.quantity}'.trim(),
    '',
    tr.shareSteps,
    for (final (n, step) in dish.steps.indexed) '${n + 1}. $step',
  ];
  return (
    title: _cut(tr.shareTitle(dish.title), _maxTitle),
    body: _cut(lines.join('\n'), _maxBody),
  );
}

/// "커뮤니티에 공유해 볼까요?"를 묻고, [공유하기]면 채워진 글쓰기를 연다.
/// 글을 올리면 그 글 번호를 기록에 남긴다. 올린 글을 돌려준다(안 올렸으면 null).
Future<CommunityPost?> offerShare(
  BuildContext context, {
  required CookedDish dish,
  required PostRepository posts,
  required CookedDishController cooked,
  bool ask = true,
}) async {
  final navigator = Navigator.of(context);
  if (ask) {
    final yes = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.shareAsk),
        content: Text(tr.shareAskBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.shareLater),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.shareYes),
          ),
        ],
      ),
    );
    if (yes != true) return null;
  }
  final text = shareTextFor(dish);
  final post = await navigator.push<CommunityPost>(
    MaterialPageRoute(
      builder: (_) => PostEditorPage(
        repository: posts,
        initialTitle: text.title,
        initialBody: text.body,
      ),
    ),
  );
  if (post != null) await cooked.attachPost(dish.id, post.id);
  return post;
}
