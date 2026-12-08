import 'package:flutter/material.dart';
import '../../core/app_theme.dart';

import 'my_page_data.dart';
import 'my_page_widgets.dart';
import 'package:cooking/l10n/l10n.dart';

class FoodSurveyScreen extends StatefulWidget {
  const FoodSurveyScreen({
    super.key,
    required this.initial,
    required this.onSave,
    this.mandatory = false,
  });

  final FoodSurvey? initial;
  final Future<void> Function(FoodSurvey?) onSave;

  /// true면 건너뛸 수 없다: 뒤로 버튼·뒤로가기 없이 저장해야 닫힌다
  /// (첫 로그인 설문, 2026-12-02 도원 결정).
  final bool mandatory;

  @override
  State<FoodSurveyScreen> createState() => _FoodSurveyScreenState();
}

class _FoodSurveyScreenState extends State<FoodSurveyScreen> {
  static final _listSeparator = RegExp(r'[,，\n]');
  static final _budgetFormat = RegExp(r'^(?:[0-9]+|[0-9]{1,3}(?:,[0-9]{3})+)$');

  final _formKey = GlobalKey<FormState>();
  final _ageFieldKey = GlobalKey<FormFieldState<String>>();
  final _budgetFieldKey = GlobalKey<FormFieldState<String>>();
  late final TextEditingController _age;
  late final TextEditingController _favoriteDishes;
  late final TextEditingController _budget;
  late final TextEditingController _allergens;
  late final TextEditingController _foodsToAvoid;
  late final TextEditingController _healthNote;
  late final Set<Cuisine> _cuisines;
  late final Set<HomeMeal> _homeMeals;
  late final Set<DietaryGoal> _goals;
  SurveyGender? _gender;
  int? _cookingSkill;
  int? _foodAdventurousness;
  bool _saving = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    final initial = widget.initial;
    _age = TextEditingController(text: initial?.ageYears?.toString());
    _gender = initial?.gender;
    _favoriteDishes = TextEditingController(
      text: initial?.favoriteDishes.join(', '),
    );
    _budget = TextEditingController(
      text: initial?.budgetPerWeekKrw?.toString(),
    );
    _cookingSkill = initial?.cookingSkill;
    _foodAdventurousness = initial?.foodAdventurousness;
    _allergens = TextEditingController(text: initial?.allergens.join(', '));
    _foodsToAvoid = TextEditingController(
      text: initial?.foodsToAvoid.join(', '),
    );
    _healthNote = TextEditingController(text: initial?.healthNote);
    _cuisines = initial?.cuisines.toSet() ?? {};
    _homeMeals = initial?.homeMeals.toSet() ?? {};
    _goals = initial?.dietaryGoals.toSet() ?? {};
  }

  @override
  void dispose() {
    _age.dispose();
    _favoriteDishes.dispose();
    _budget.dispose();
    _allergens.dispose();
    _foodsToAvoid.dispose();
    _healthNote.dispose();
    super.dispose();
  }

  String? _validateAge(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    final age = int.tryParse(text, radix: 10);
    if (age == null || age < 0 || age > FoodSurvey.maxAgeYears) {
      return tr.surveyAgeInvalid(FoodSurvey.maxAgeYears);
    }
    return null;
  }

  int? _parseBudget(String value) =>
      int.tryParse(value.trim().replaceAll(',', ''), radix: 10);

  String? _validateBudget(String? value) {
    final text = value?.trim() ?? '';
    if (text.isEmpty) return null;
    if (!_budgetFormat.hasMatch(text) || _parseBudget(text) == null) {
      return tr.surveyBudgetInvalid;
    }
    return null;
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) {
      final invalidField = _ageFieldKey.currentState?.hasError == true
          ? _ageFieldKey
          : _budgetFieldKey;
      final fieldContext = invalidField.currentContext;
      if (fieldContext != null) {
        await Scrollable.ensureVisible(fieldContext, alignment: .15);
      }
      return;
    }
    final survey = FoodSurvey(
      ageYears: int.tryParse(_age.text.trim(), radix: 10),
      gender: _gender,
      cuisines: Cuisine.values.where(_cuisines.contains),
      favoriteDishes: _favoriteDishes.text.split(_listSeparator),
      cookingSkill: _cookingSkill,
      budgetPerWeekKrw: _parseBudget(_budget.text),
      foodAdventurousness: _foodAdventurousness,
      dietaryGoals: DietaryGoal.values.where(_goals.contains),
      allergens: _allergens.text.split(_listSeparator),
      foodsToAvoid: _foodsToAvoid.text.split(_listSeparator),
      healthNote: _healthNote.text,
      homeMeals: HomeMeal.values.where(_homeMeals.contains),
    );
    if (survey.isEmpty && widget.initial == null) {
      setState(() => _error = tr.surveyNeedAnswer);
      return;
    }
    await _persist(
      survey.isEmpty ? null : survey,
      survey.isEmpty ? tr.surveyCleared : tr.surveySaved,
    );
  }

  Future<void> _clear() async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(tr.surveyClearTitle),
        content: Text(tr.surveyClearBody),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: Text(tr.commonCancel),
          ),
          FilledButton(
            onPressed: () => Navigator.pop(context, true),
            child: Text(tr.commonClear),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted) {
      await _persist(null, tr.surveyCleared);
    }
  }

  Future<void> _persist(FoodSurvey? survey, String message) async {
    if (_saving) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _saving = true;
      _error = null;
    });
    try {
      await widget.onSave(survey);
      if (mounted) Navigator.of(context).pop(message);
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _saving = false;
        _error = tr.surveySaveError;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    const supportingStyle = TextStyle(
      fontSize: 14,
      height: 1.45,
      color: MyPageColors.muted,
    );

    return LayoutBuilder(
      builder: (context, box) {
        final twoCols = AppTheme.twoColumns(box);
        return MyPageEditor(
          title: tr.surveyTitle,
          saveLabel: tr.surveySave,
          saving: _saving,
          error: _error,
          onSave: _save,
          canLeave: !widget.mandatory,
          body: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: MyPageColors.peach,
                    borderRadius: BorderRadius.circular(19),
                  ),
                  child: Padding(
                    padding: EdgeInsets.all(17),
                    child: Row(
                      children: [
                        Icon(
                          Icons.soup_kitchen_outlined,
                          color: MyPageColors.accent,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Text(
                            widget.mandatory
                                ? tr.surveyRequiredIntro
                                : tr.surveyIntro,
                            style: supportingStyle,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                // 2026-12-07 디자인: 넓으면 왼쪽(건강·알레르기, 기본 정보)·오른쪽(예산·요리 실력, 선호 음식) 두 칸.
                if (twoCols)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            MyPagePanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyPageSectionTitle(tr.surveyHealthSection),
                                  const SizedBox(height: 4),
                                  Text(
                                    tr.surveyGoalsHelp,
                                    style: supportingStyle,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 3,
                                    children: [
                                      for (final goal in DietaryGoal.values)
                                        FilterChip(
                                          label: Text(trValue(goal.label)),
                                          selected: _goals.contains(goal),
                                          onSelected: _saving
                                              ? null
                                              : (selected) => setState(() {
                                                  if (selected) {
                                                    _goals.add(goal);
                                                  } else {
                                                    _goals.remove(goal);
                                                  }
                                                }),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _allergens,
                                    enabled: !_saving,
                                    maxLength: 100,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyAllergens,
                                      hintText: tr.surveyAllergensHint,
                                      helperText: tr.surveyListHelper,
                                      helperMaxLines: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 11),
                                  TextFormField(
                                    controller: _foodsToAvoid,
                                    enabled: !_saving,
                                    maxLength: 100,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyAvoid,
                                      hintText: tr.surveyAvoidHint,
                                    ),
                                  ),
                                  const SizedBox(height: 11),
                                  TextFormField(
                                    controller: _healthNote,
                                    enabled: !_saving,
                                    minLines: 2,
                                    maxLines: 3,
                                    maxLength: 140,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyHealthNote,
                                      hintText: tr.surveyHealthNoteHint,
                                      helperText: tr.surveyHealthNoteHelper,
                                      helperMaxLines: 2,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            MyPagePanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyPageSectionTitle(tr.surveyBasics),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: _ageFieldKey,
                                    controller: _age,
                                    enabled: !_saving,
                                    keyboardType: TextInputType.number,
                                    textInputAction: TextInputAction.done,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyAge,
                                      hintText: tr.surveyAgeHint,
                                      suffixText: tr.surveyAgeSuffix,
                                    ),
                                    validator: _validateAge,
                                  ),
                                  const SizedBox(height: 14),
                                  Text(tr.surveyGender, style: supportingStyle),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 7,
                                    children: [
                                      for (final gender in SurveyGender.values)
                                        ChoiceChip(
                                          label: Text(trValue(gender.label)),
                                          selected: _gender == gender,
                                          onSelected: _saving
                                              ? null
                                              : (selected) => setState(
                                                  () => _gender = selected
                                                      ? gender
                                                      : null,
                                                ),
                                        ),
                                    ],
                                  ),
                                  // 집에서 해 먹는 끼니 (2026-12-02, 일주일 식단에서 끼니 수 계산)
                                  const SizedBox(height: 14),
                                  Text(
                                    tr.surveyHomeMeals,
                                    style: supportingStyle,
                                  ),
                                  const SizedBox(height: 4),
                                  Wrap(
                                    spacing: 7,
                                    children: [
                                      for (final meal in HomeMeal.values)
                                        FilterChip(
                                          label: Text(trValue(meal.label)),
                                          selected: _homeMeals.contains(meal),
                                          onSelected: _saving
                                              ? null
                                              : (selected) => setState(() {
                                                  if (selected) {
                                                    _homeMeals.add(meal);
                                                  } else {
                                                    _homeMeals.remove(meal);
                                                  }
                                                }),
                                        ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 24),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [
                            MyPagePanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyPageSectionTitle(tr.surveyBudgetSection),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    key: _budgetFieldKey,
                                    controller: _budget,
                                    enabled: !_saving,
                                    keyboardType: TextInputType.number,
                                    autovalidateMode:
                                        AutovalidateMode.onUserInteraction,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyBudget,
                                      hintText: tr.surveyBudgetHint,
                                      suffixText: tr.surveyBudgetSuffix,
                                      helperText: tr.surveyBudgetHelper,
                                      helperMaxLines: 2,
                                    ),
                                    validator: _validateBudget,
                                  ),
                                  const SizedBox(height: 14),
                                  _ScoreField(
                                    key: const ValueKey('cooking-skill'),
                                    label: tr.surveySkill,
                                    description: tr.surveySkillDesc,
                                    value: _cookingSkill,
                                    onChanged: _saving
                                        ? null
                                        : (value) => setState(
                                            () => _cookingSkill = value,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(height: 14),
                            MyPagePanel(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  MyPageSectionTitle(tr.surveyCuisines),
                                  const SizedBox(height: 4),
                                  Text(
                                    tr.surveyMultiSelect,
                                    style: supportingStyle,
                                  ),
                                  const SizedBox(height: 8),
                                  Wrap(
                                    spacing: 7,
                                    runSpacing: 3,
                                    children: [
                                      for (final cuisine in Cuisine.values)
                                        FilterChip(
                                          label: Text(trValue(cuisine.label)),
                                          selected: _cuisines.contains(cuisine),
                                          onSelected: _saving
                                              ? null
                                              : (selected) => setState(() {
                                                  if (selected) {
                                                    _cuisines.add(cuisine);
                                                  } else {
                                                    _cuisines.remove(cuisine);
                                                  }
                                                }),
                                        ),
                                    ],
                                  ),
                                  const SizedBox(height: 14),
                                  TextFormField(
                                    controller: _favoriteDishes,
                                    enabled: !_saving,
                                    maxLength: 140,
                                    decoration: InputDecoration(
                                      labelText: tr.surveyFavorites,
                                      hintText: tr.surveyFavoritesHint,
                                      helperText: tr.surveyFavoritesHelper,
                                      helperMaxLines: 2,
                                    ),
                                  ),
                                  const SizedBox(height: 11),
                                  _ScoreField(
                                    key: const ValueKey('food-adventurousness'),
                                    label: tr.surveyAdventure,
                                    description: tr.surveyAdventureDesc,
                                    value: _foodAdventurousness,
                                    onChanged: _saving
                                        ? null
                                        : (value) => setState(
                                            () => _foodAdventurousness = value,
                                          ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  )
                else ...[
                  MyPagePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyPageSectionTitle(tr.surveyBasics),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: _ageFieldKey,
                          controller: _age,
                          enabled: !_saving,
                          keyboardType: TextInputType.number,
                          textInputAction: TextInputAction.done,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: tr.surveyAge,
                            hintText: tr.surveyAgeHint,
                            suffixText: tr.surveyAgeSuffix,
                          ),
                          validator: _validateAge,
                        ),
                        const SizedBox(height: 14),
                        Text(tr.surveyGender, style: supportingStyle),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 7,
                          children: [
                            for (final gender in SurveyGender.values)
                              ChoiceChip(
                                label: Text(trValue(gender.label)),
                                selected: _gender == gender,
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(
                                        () =>
                                            _gender = selected ? gender : null,
                                      ),
                              ),
                          ],
                        ),
                        // 집에서 해 먹는 끼니 (2026-12-02, 일주일 식단에서 끼니 수 계산)
                        const SizedBox(height: 14),
                        Text(tr.surveyHomeMeals, style: supportingStyle),
                        const SizedBox(height: 4),
                        Wrap(
                          spacing: 7,
                          children: [
                            for (final meal in HomeMeal.values)
                              FilterChip(
                                label: Text(trValue(meal.label)),
                                selected: _homeMeals.contains(meal),
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _homeMeals.add(meal);
                                        } else {
                                          _homeMeals.remove(meal);
                                        }
                                      }),
                              ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  MyPagePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyPageSectionTitle(tr.surveyCuisines),
                        const SizedBox(height: 4),
                        Text(tr.surveyMultiSelect, style: supportingStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 7,
                          runSpacing: 3,
                          children: [
                            for (final cuisine in Cuisine.values)
                              FilterChip(
                                label: Text(trValue(cuisine.label)),
                                selected: _cuisines.contains(cuisine),
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _cuisines.add(cuisine);
                                        } else {
                                          _cuisines.remove(cuisine);
                                        }
                                      }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _favoriteDishes,
                          enabled: !_saving,
                          maxLength: 140,
                          decoration: InputDecoration(
                            labelText: tr.surveyFavorites,
                            hintText: tr.surveyFavoritesHint,
                            helperText: tr.surveyFavoritesHelper,
                            helperMaxLines: 2,
                          ),
                        ),
                        const SizedBox(height: 11),
                        _ScoreField(
                          key: const ValueKey('food-adventurousness'),
                          label: tr.surveyAdventure,
                          description: tr.surveyAdventureDesc,
                          value: _foodAdventurousness,
                          onChanged: _saving
                              ? null
                              : (value) => setState(
                                  () => _foodAdventurousness = value,
                                ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  MyPagePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyPageSectionTitle(tr.surveyBudgetSection),
                        const SizedBox(height: 14),
                        TextFormField(
                          key: _budgetFieldKey,
                          controller: _budget,
                          enabled: !_saving,
                          keyboardType: TextInputType.number,
                          autovalidateMode: AutovalidateMode.onUserInteraction,
                          decoration: InputDecoration(
                            labelText: tr.surveyBudget,
                            hintText: tr.surveyBudgetHint,
                            suffixText: tr.surveyBudgetSuffix,
                            helperText: tr.surveyBudgetHelper,
                            helperMaxLines: 2,
                          ),
                          validator: _validateBudget,
                        ),
                        const SizedBox(height: 14),
                        _ScoreField(
                          key: const ValueKey('cooking-skill'),
                          label: tr.surveySkill,
                          description: tr.surveySkillDesc,
                          value: _cookingSkill,
                          onChanged: _saving
                              ? null
                              : (value) =>
                                    setState(() => _cookingSkill = value),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  MyPagePanel(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        MyPageSectionTitle(tr.surveyHealthSection),
                        const SizedBox(height: 4),
                        Text(tr.surveyGoalsHelp, style: supportingStyle),
                        const SizedBox(height: 8),
                        Wrap(
                          spacing: 7,
                          runSpacing: 3,
                          children: [
                            for (final goal in DietaryGoal.values)
                              FilterChip(
                                label: Text(trValue(goal.label)),
                                selected: _goals.contains(goal),
                                onSelected: _saving
                                    ? null
                                    : (selected) => setState(() {
                                        if (selected) {
                                          _goals.add(goal);
                                        } else {
                                          _goals.remove(goal);
                                        }
                                      }),
                              ),
                          ],
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _allergens,
                          enabled: !_saving,
                          maxLength: 100,
                          decoration: InputDecoration(
                            labelText: tr.surveyAllergens,
                            hintText: tr.surveyAllergensHint,
                            helperText: tr.surveyListHelper,
                            helperMaxLines: 2,
                          ),
                        ),
                        const SizedBox(height: 11),
                        TextFormField(
                          controller: _foodsToAvoid,
                          enabled: !_saving,
                          maxLength: 100,
                          decoration: InputDecoration(
                            labelText: tr.surveyAvoid,
                            hintText: tr.surveyAvoidHint,
                          ),
                        ),
                        const SizedBox(height: 11),
                        TextFormField(
                          controller: _healthNote,
                          enabled: !_saving,
                          minLines: 2,
                          maxLines: 3,
                          maxLength: 140,
                          decoration: InputDecoration(
                            labelText: tr.surveyHealthNote,
                            hintText: tr.surveyHealthNoteHint,
                            helperText: tr.surveyHealthNoteHelper,
                            helperMaxLines: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                if (widget.initial != null) ...[
                  const SizedBox(height: 12),
                  Align(
                    alignment: Alignment.centerLeft,
                    child: TextButton.icon(
                      onPressed: _saving ? null : _clear,
                      icon: const Icon(Icons.delete_outline_rounded),
                      label: Text(tr.surveyClear),
                    ),
                  ),
                ],
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ScoreField extends StatelessWidget {
  const _ScoreField({
    super.key,
    required this.label,
    required this.description,
    required this.value,
    required this.onChanged,
  });

  final String label;
  final String description;
  final int? value;
  final ValueChanged<int?>? onChanged;

  @override
  Widget build(BuildContext context) {
    return DropdownButtonFormField<int>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(
        labelText: label,
        helperText: description,
        helperMaxLines: 3,
      ),
      items: [
        DropdownMenuItem(child: Text(tr.surveyNoAnswer)),
        for (
          var score = FoodSurvey.minScore;
          score <= FoodSurvey.maxScore;
          score++
        )
          DropdownMenuItem(value: score, child: Text(tr.surveyScore(score))),
      ],
      onChanged: onChanged,
    );
  }
}
