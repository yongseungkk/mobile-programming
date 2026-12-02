import 'dart:async';
import '../models/cooking_context.dart';
import '../models/recipe.dart';
import 'recommendation_service.dart';
import 'package:cooking/l10n/l10n.dart';

enum DemoScenario { success, empty, networkError, timeout, malformed }

/// Deliberately labelled fixtures for presentations. Never used as API fallback.
class DemoRecommendationService extends RecommendationService {
  DemoRecommendationService({
    this.delay = const Duration(milliseconds: 1200),
    this.scenario = DemoScenario.success,
  });
  final Duration delay;
  DemoScenario scenario;
  @override
  bool get isDemo => true;
  @override
  Future<List<Recipe>> recommend(RecommendationRequest request) async {
    final selected = scenario;
    await Future<void>.delayed(delay);
    switch (selected) {
      case DemoScenario.empty:
        return [];
      case DemoScenario.networkError:
        throw RecommendationFailure(
          RecommendationFailureKind.network,
          tr.demoErrNetwork,
        );
      case DemoScenario.timeout:
        throw RecommendationFailure(
          RecommendationFailureKind.timeout,
          tr.demoErrTimeout,
        );
      case DemoScenario.malformed:
        throw RecommendationFailure(
          RecommendationFailureKind.invalidResponse,
          tr.demoErrFormat,
        );
      case DemoScenario.success:
        break;
    }
    final n = request.servings;
    String? id(String name) {
      for (final item in request.ingredients) {
        if (item.name == name) return item.id;
      }
      return null;
    }

    Map<String, dynamic> ingredient(String name, String quantity) => {
      'name': name,
      'quantity': quantity,
      'pantryId': id(name),
    };
    final candidates = <Map<String, dynamic>>[
      {
        'id': 'egg-rice',
        'title': tr.demoEggRiceTitle,
        'summary': tr.demoEggRiceSummary,
        'reason': tr.demoEggRiceReason,
        'minutes': 15,
        'servings': n,
        'difficulty': '쉬움',
        'ingredients': [
          ingredient('달걀', tr.qtyCount('${2 * n}')),
          ingredient('밥', tr.qtyBowls('$n')),
          ingredient('양파', tr.qtyCount('${0.25 * n}')),
          ingredient('식용유', tr.qtyTbsp('$n')),
          ingredient('소금', tr.qtyToTaste),
        ],
        'steps': [
          tr.demoEggRiceStep1,
          tr.demoEggRiceStep2,
          tr.demoEggRiceStep3,
          tr.demoEggRiceStep4,
        ],
        'tips': [tr.demoEggRiceTip1, tr.demoEggRiceTip2],
      },
      {
        'id': 'tofu-pan',
        'title': tr.demoTofuTitle,
        'summary': tr.demoTofuSummary,
        'reason': tr.demoTofuReason,
        'minutes': 10,
        'servings': n,
        'difficulty': '쉬움',
        'ingredients': [
          ingredient('두부', tr.qtyBlock('${0.5 * n}')),
          ingredient('식용유', tr.qtyTbsp('$n')),
          ingredient('소금', tr.qtyPinch),
        ],
        'steps': [
          tr.demoTofuStep1,
          tr.demoTofuStep2,
          tr.demoTofuStep3,
          tr.demoTofuStep4,
        ],
        'tips': [tr.demoTofuTip1, tr.demoTofuTip2],
      },
      {
        'id': 'egg-onion',
        'title': tr.demoBowlTitle,
        'summary': tr.demoBowlSummary,
        'reason': tr.demoBowlReason,
        'minutes': 20,
        'servings': n,
        'difficulty': '쉬움',
        'ingredients': [
          ingredient('달걀', tr.qtyCount('${2 * n}')),
          ingredient('밥', tr.qtyBowls('$n')),
          ingredient('양파', tr.qtyCount('${0.5 * n}')),
          ingredient('소금', tr.qtyPinch),
          ingredient('물', '${80 * n}ml'),
        ],
        'steps': [
          tr.demoBowlStep1,
          tr.demoBowlStep2,
          tr.demoBowlStep3,
          tr.demoBowlStep4,
        ],
        'tips': [tr.demoBowlTip1],
      },
    ];
    final results = <Recipe>[];
    for (final candidate in candidates) {
      if ((candidate['minutes'] as int) > request.maxMinutes) continue;
      if (request.survey.diet == '비건' &&
          (candidate['ingredients'] as List).any((e) => e['name'] == '달걀')) {
        continue;
      }
      try {
        results.addAll(
          parseRecipes({
            'recipes': [candidate],
          }, request),
        );
      } on FormatException {
        /* An excluded ingredient or no pantry match: skip fixture. */
      }
    }
    return results;
  }
}
