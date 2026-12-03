/// 내가 만든 요리 기록 (일주일 식단 4단계, 도원 추가, 2026-12-03).
/// 레시피를 그대로 저장해서, 나중에 열어도 AI에 다시 묻지 않고 같은 레시피를 보여 준다.
library;

import 'dart:convert';

import '../recommendation/models/recipe.dart';

class CookedDish {
  const CookedDish({
    required this.id,
    required this.title,
    required this.cookedAt,
    required this.minutes,
    required this.servings,
    required this.difficulty,
    required this.summary,
    required this.ingredients,
    required this.steps,
    required this.tips,
    this.postId,
  });

  factory CookedDish.fromRecipe(
    Recipe recipe, {
    required String id,
    required DateTime cookedAt,
  }) => CookedDish(
    id: id,
    title: recipe.title,
    cookedAt: cookedAt,
    minutes: recipe.minutes,
    servings: recipe.servings,
    difficulty: recipe.difficulty,
    summary: recipe.summary,
    ingredients: [
      for (final i in recipe.ingredients) (name: i.name, quantity: i.quantity),
    ],
    steps: List.unmodifiable(recipe.steps),
    tips: List.unmodifiable(recipe.tips),
  );

  factory CookedDish.fromJson(Map<String, dynamic> json) {
    String text(Object? v) =>
        v is String ? v : throw const FormatException('text');
    List<String> texts(Object? v) => v is List
        ? v.map(text).toList(growable: false)
        : throw const FormatException('list');
    final items = json['ingredients'];
    if (items is! List) throw const FormatException('ingredients');
    final postId = json['postId'];
    return CookedDish(
      id: text(json['id']),
      title: text(json['title']),
      cookedAt: DateTime.parse(text(json['cookedAt'])),
      minutes: (json['minutes'] as num?)?.toInt() ?? 0,
      servings: (json['servings'] as num?)?.toInt() ?? 1,
      difficulty: json['difficulty'] is String
          ? json['difficulty'] as String
          : '',
      summary: json['summary'] is String ? json['summary'] as String : '',
      ingredients: [
        for (final e in items)
          if (e is Map) (name: text(e['name']), quantity: text(e['quantity'])),
      ],
      steps: texts(json['steps']),
      tips: json['tips'] == null ? const [] : texts(json['tips']),
      postId: postId is String ? postId : null,
    );
  }

  final String id, title, difficulty, summary;
  final DateTime cookedAt;
  final int minutes, servings;
  final List<({String name, String quantity})> ingredients;
  final List<String> steps, tips;

  /// 커뮤니티에 공유한 글 번호(5단계). 없으면 null.
  final String? postId;

  Map<String, dynamic> toJson() => {
    'id': id,
    'title': title,
    'cookedAt': cookedAt.toIso8601String(),
    'minutes': minutes,
    'servings': servings,
    'difficulty': difficulty,
    'summary': summary,
    'ingredients': [
      for (final i in ingredients) {'name': i.name, 'quantity': i.quantity},
    ],
    'steps': steps,
    'tips': tips,
    if (postId != null) 'postId': postId,
  };

  CookedDish withPost(String id) => CookedDish(
    id: this.id,
    title: title,
    cookedAt: cookedAt,
    minutes: minutes,
    servings: servings,
    difficulty: difficulty,
    summary: summary,
    ingredients: ingredients,
    steps: steps,
    tips: tips,
    postId: id,
  );

  /// 저장된 그대로 레시피 화면에 보여 줄 레시피. 냉장고 정보는 없다(pantryId null).
  Recipe toRecipe() => Recipe(
    id: id,
    title: title,
    summary: summary,
    reason: '',
    minutes: minutes,
    servings: servings,
    difficulty: difficulty,
    ingredients: [
      for (final i in ingredients)
        RecipeIngredient(name: i.name, quantity: i.quantity),
    ],
    steps: steps,
    tips: tips,
  );
}

/// 계정의 만든 요리 기록 전체. 최신이 앞이고 [maxItems]개까지만 남긴다(서버 한 줄 200KB 안).
class CookedDishBook {
  const CookedDishBook({required this.items});

  factory CookedDishBook.fromJson(Map<String, dynamic> json) {
    final raw = json['items'];
    if (raw is! List) throw const FormatException('items');
    final items = <CookedDish>[];
    for (final e in raw) {
      try {
        if (e is Map)
          items.add(CookedDish.fromJson(Map<String, dynamic>.from(e)));
      } on FormatException {
        // 깨진 기록 하나 때문에 전체를 잃지 않게 그 기록만 건너뛴다.
      } on TypeError {
        // 깨진 기록 하나만 건너뛴다.
      }
    }
    // 두 기기 기록이 합쳐지면 순서가 섞일 수 있어 만든 날짜 최신순으로 맞춘다 (2026-12-03 검토).
    items.sort((a, b) => b.cookedAt.compareTo(a.cookedAt));
    return CookedDishBook(items: _fit(items));
  }

  /// 기록 최대 개수 (설계 v2: 100개, 레시피 하나 약 1KB).
  static const maxItems = 100;

  /// 서버 한 줄 한도(200KB, `user_app_data.data`)보다 넉넉히 작은 크기. 넘으면 오래된 기록부터 뺀다.
  static const maxBytes = 150000;

  final List<CookedDish> items;

  CookedDishBook adding(CookedDish dish) =>
      CookedDishBook(items: _fit([dish, ...items]));

  /// 최신 [maxItems]개, 그리고 JSON이 [maxBytes]를 넘지 않을 만큼만 남긴다(최신은 항상 남긴다).
  static List<CookedDish> _fit(List<CookedDish> items) {
    final kept = items.take(maxItems).toList();
    while (kept.length > 1 && _bytes(kept) > maxBytes) {
      kept.removeLast();
    }
    return List.unmodifiable(kept);
  }

  static int _bytes(List<CookedDish> items) => utf8
      .encode(
        jsonEncode({
          'version': 1,
          'items': [for (final d in items) d.toJson()],
        }),
      )
      .length;

  Map<String, dynamic> toJson() => {
    'version': 1,
    'items': [for (final d in items) d.toJson()],
  };
}
