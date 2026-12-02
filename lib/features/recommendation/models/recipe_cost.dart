import '../data/price_table.dart';
import 'recipe.dart';

/// 남는 재료 (예: 대파 1kg 중 약 75%).
class Leftover {
  const Leftover(this.name, this.packLabel, this.percent);
  final String name, packLabel;

  /// 마지막으로 뜯은 포장에서 남는 비율 (1~99).
  final int percent;
}

/// 레시피의 부족한 재료를 사는 데 드는 금액 범위 (도원 추가, 2026-11-30).
///
/// - 장보기: 부족한 재료를 장보기 단위로 통째로 샀을 때. 쓰는 비율을 모르면 1개 산다고 본다.
/// - 한 끼 몫: 실제로 쓰는 만큼(packShare × 가격). 쓰는 비율을 아는 재료만 더한다.
/// - 이미 가진 재료(pantryId 있음)는 넣지 않는다.
class RecipeCost {
  const RecipeCost({
    required this.buyLow,
    required this.buyHigh,
    required this.mealLow,
    required this.mealHigh,
    required this.unpriced,
    this.staples = const [],
    required this.unknownShare,
    required this.leftovers,
  });

  final int buyLow, buyHigh, mealLow, mealHigh;

  /// 가격표에 없는 재료 이름.
  final List<String> unpriced;

  /// 금액에서 뺀 기본 양념 이름 (물은 넣지 않는다).
  final List<String> staples;

  /// 가격은 있지만 쓰는 비율을 몰라 한 끼 몫에서 뺀 재료 수.
  final int unknownShare;
  final List<Leftover> leftovers;

  /// 가격을 아는 부족한 재료가 하나라도 있는지.
  bool get hasPrice => buyHigh > 0;
  bool get hasMealPrice => mealHigh > 0;

  /// 한 끼 예산과 비교. null = 비교할 수 없음(예산 없음·한 끼 몫 없음).
  BudgetFit? fitsBudget(int? budget) {
    if (budget == null || !hasMealPrice) return null;
    if (mealHigh <= budget) return BudgetFit.within;
    if (mealLow > budget) return BudgetFit.over;
    return BudgetFit.maybeOver;
  }
}

enum BudgetFit { within, maybeOver, over }

int _round10(num value) => (value / 10).round() * 10;

/// 물과 기본 양념. 대부분 집에 있고 조금씩만 써서, 통째로 산다고 계산하면 금액이 크게 부풀려진다
/// (실제 테스트: 소금 '약간' → 천일염 5kg 5,060~13,910원). 금액에서 빼고 따로 알린다. (2026-11-30)
const _staples = {
  '물', '소금', '꽃소금', '천일염', '설탕', '후추', '후춧가루', '식용유', '올리브유',
  '간장', '진간장', '국간장', '참기름', '들기름', '식초', '맛술', '미림',
};

bool isStaple(String name) =>
    _staples.contains(name.toLowerCase().replaceAll(RegExp(r'\s+'), ''));

RecipeCost estimateCost(Recipe recipe) {
  var buyLow = 0, buyHigh = 0;
  double mealLow = 0, mealHigh = 0;
  var unknownShare = 0;
  final unpriced = <String>[];
  final staples = <String>[];
  final leftovers = <Leftover>[];
  for (final item in recipe.missingIngredients) {
    if (isStaple(item.name)) {
      if (item.name.trim() != '물') staples.add(item.name);
      continue;
    }
    final pack = priceFor(item.name);
    if (pack == null) {
      unpriced.add(item.name);
      continue;
    }
    final share = item.packShare;
    final packs = share == null ? 1 : share.ceil().clamp(1, 10);
    buyLow += pack.low * packs;
    buyHigh += pack.high * packs;
    if (share == null) {
      unknownShare++;
      continue;
    }
    mealLow += pack.low * share;
    mealHigh += pack.high * share;
    final left = ((packs - share) * 100).round();
    if (left >= 1 && left <= 99) {
      leftovers.add(Leftover(item.name, pack.label, left));
    }
  }
  return RecipeCost(
    buyLow: buyLow,
    buyHigh: buyHigh,
    mealLow: _round10(mealLow),
    mealHigh: _round10(mealHigh),
    unpriced: List.unmodifiable(unpriced),
    staples: List.unmodifiable(staples),
    unknownShare: unknownShare,
    leftovers: List.unmodifiable(leftovers),
  );
}
