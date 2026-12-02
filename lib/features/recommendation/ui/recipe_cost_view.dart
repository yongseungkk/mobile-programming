import 'package:cooking/l10n/l10n.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../models/recipe_cost.dart';

final _won = NumberFormat('#,###');

/// 레시피 카드의 부족한 재료 예상 금액 (도원 추가, 2026-11-30).
/// 가격표에 있는 재료가 하나도 없으면 "가격 정보 없음"만 보여 준다.
class RecipeCostView extends StatelessWidget {
  const RecipeCostView({super.key, required this.cost, this.budget});

  final RecipeCost cost;

  /// 설문의 한 끼 예산(원). 없으면 비교하지 않는다.
  final int? budget;

  @override
  Widget build(BuildContext context) {
    const small = TextStyle(fontSize: 12, color: Color(0xff65756b));
    final fit = cost.fitsBudget(budget);
    return Padding(
      padding: const EdgeInsets.only(top: 8),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          if (cost.hasPrice)
            Text(
              tr.costBuy(_won.format(cost.buyLow), _won.format(cost.buyHigh)),
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          if (cost.hasMealPrice)
            Text(
              tr.costMeal(_won.format(cost.mealLow), _won.format(cost.mealHigh)),
              style: const TextStyle(fontSize: 13),
            ),
          if (fit != null)
            Text(
              switch (fit) {
                BudgetFit.within => tr.costWithinBudget(_won.format(budget)),
                BudgetFit.maybeOver => tr.costMaybeOverBudget(
                  _won.format(budget),
                ),
                BudgetFit.over => tr.costOverBudget(_won.format(budget)),
              },
              style: TextStyle(
                fontSize: 12,
                color: fit == BudgetFit.within
                    ? const Color(0xff21634e)
                    : const Color(0xff8d4d24),
              ),
            ),
          if (cost.leftovers.isNotEmpty)
            Text(
              tr.costLeftovers(
                cost.leftovers
                    .map(
                      (e) => tr.costLeftoverItem(
                        trValue(e.name),
                        e.packLabel,
                        e.percent,
                      ),
                    )
                    .join(', '),
              ),
              style: small,
            ),
          if (cost.hasPrice && cost.unknownShare > 0)
            Text(tr.costUnknownShare(cost.unknownShare), style: small),
          if (cost.staples.isNotEmpty)
            Text(
              tr.costStaples(cost.staples.map(trValue).join(', ')),
              style: small,
            ),
          if (cost.unpriced.isNotEmpty)
            Text(
              tr.costUnpriced(cost.unpriced.map(trValue).join(', ')),
              style: small,
            ),
          if (cost.hasPrice)
            Text(tr.costSource, style: small.copyWith(fontSize: 11)),
        ],
      ),
    );
  }
}
