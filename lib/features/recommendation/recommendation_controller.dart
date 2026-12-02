import 'package:flutter/foundation.dart';
import 'data/context_repository.dart';
import 'data/price_table.dart';
import 'data/recommendation_history.dart';
import 'data/recommendation_service.dart';
import 'models/cooking_context.dart';
import 'models/recipe.dart';
import 'package:cooking/l10n/l10n.dart';

enum RecommendationPhase {
  loadingContext,
  ready,
  requesting,
  success,
  empty,
  failure,
}

class RecommendationController extends ChangeNotifier {
  RecommendationController({
    required this.repository,
    required this.service,
    DateTime Function()? clock,
    RecommendationHistory? history,
  }) : clock = clock ?? DateTime.now,
       history = history ?? MemoryRecommendationHistory();
  final CookingContextRepository repository;
  final RecommendationService service;

  /// 최근 추천 메뉴 기록. 같은 메뉴가 반복되지 않게 다음 요청에 함께 보낸다.
  final RecommendationHistory history;

  /// 최근에 추천받은 메뉴 이름 (최신 순).
  List<String> recentTitles = const [];
  final DateTime Function() clock;
  RecommendationPhase phase = RecommendationPhase.loadingContext;
  CookingContext? contextData;
  List<Recipe> recipes = [];
  RecommendationFailure? failure;
  String? contextError;
  int maxMinutes = 20, servings = 1;
  String _lastNote = '';
  int _generation = 0;
  bool _disposed = false;
  bool get isBusy =>
      phase == RecommendationPhase.requesting ||
      phase == RecommendationPhase.loadingContext;
  List<PantryIngredient> get usableIngredients =>
      contextData?.ingredients.where((e) => !e.isExpired(clock())).toList() ??
      [];
  int get expiredCount =>
      (contextData?.ingredients.length ?? 0) - usableIngredients.length;
  String? get inputIssue {
    if (contextData == null) return tr.recLoadFirst;
    if (contextData!.survey == null) return tr.recNeedSurvey;
    if (usableIngredients.isEmpty) return tr.recNeedIngredient;
    return null;
  }

  Future<void> loadContext() async {
    final generation = ++_generation;
    phase = RecommendationPhase.loadingContext;
    contextError = null;
    failure = null;
    recipes = [];
    _emit();
    try {
      final data = await repository.load();
      if (!_isCurrent(generation)) return;
      try {
        recentTitles = await history.load();
      } catch (_) {
        /* 기록을 못 읽어도 추천은 할 수 있다. */
      }
      if (!_isCurrent(generation)) return;
      contextData = data;
      maxMinutes = data.survey?.maxMinutes ?? 20;
      servings = data.survey?.servings ?? 1;
      phase = RecommendationPhase.ready;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      contextData = null;
      contextError = tr.recContextError;
      phase = RecommendationPhase.failure;
    }
    _emit();
  }

  void setOptions({int? minutes, int? people}) {
    if (isBusy) return;
    if (minutes != null) maxMinutes = boundedInt(minutes, 5, 120);
    if (people != null) servings = boundedInt(people, 1, 6);
    recipes = [];
    failure = null;
    phase = RecommendationPhase.ready;
    _emit();
  }

  Future<void> recommend({String note = ''}) async {
    if (_disposed || isBusy || inputIssue != null) return;
    _lastNote = note.trim();
    if (_lastNote.length > 500) {
      failure = RecommendationFailure(
        RecommendationFailureKind.configuration,
        tr.recNoteTooLong,
        retryable: false,
      );
      phase = RecommendationPhase.failure;
      _emit();
      return;
    }
    final generation = ++_generation;
    final request = RecommendationRequest(
      ingredients: List.unmodifiable(usableIngredients),
      survey: contextData!.survey!,
      maxMinutes: maxMinutes,
      servings: servings,
      today: clock(),
      note: _lastNote,
      language: appLocale.value.languageCode,
      avoidTitles: List.unmodifiable(recentTitles),
      packSizes: packSizes,
    );
    phase = RecommendationPhase.requesting;
    recipes = [];
    failure = null;
    _emit();
    try {
      final result = withoutRecentRecipes(
        await service.recommend(request),
        request.avoidTitles,
      );
      if (!_isCurrent(generation)) return;
      recipes = List.unmodifiable(result);
      if (result.isNotEmpty) await _remember(result);
      if (!_isCurrent(generation)) return;
      phase = result.isEmpty
          ? RecommendationPhase.empty
          : RecommendationPhase.success;
    } on RecommendationFailure catch (error) {
      if (!_isCurrent(generation)) return;
      failure = error;
      phase = RecommendationPhase.failure;
    } catch (_) {
      if (!_isCurrent(generation)) return;
      failure = RecommendationFailure(
        RecommendationFailureKind.server,
        tr.recFailed,
      );
      phase = RecommendationPhase.failure;
    }
    _emit();
  }

  Future<void> retry() => recommend(note: _lastNote);

  /// 결과 아래 '다른 메뉴 보기'. 지금 보이는 메뉴는 이미 기록에 들어가 있어서
  /// 같은 조건으로 다시 요청하면 다른 메뉴가 나온다.
  Future<void> recommendAnother() => recommend(note: _lastNote);

  Future<void> _remember(List<Recipe> shown) async {
    recentTitles = mergeRecentTitles(recentTitles, shown.map((e) => e.title));
    try {
      await history.save(recentTitles);
    } catch (_) {
      /* 저장에 실패해도 이번 결과는 보여 준다. */
    }
  }

  bool _isCurrent(int generation) => !_disposed && generation == _generation;
  void _emit() {
    if (!_disposed) notifyListeners();
  }

  @override
  void dispose() {
    _disposed = true;
    _generation++;
    super.dispose();
  }
}
