import 'dart:typed_data';

import 'package:flutter/material.dart';

import 'food_survey_screen.dart';
import 'my_page_controller.dart';
import 'my_page_data.dart';
import 'my_page_widgets.dart';
import 'profile_edit_screen.dart';
import 'profile_photo.dart';
import 'package:cooking/l10n/l10n.dart';

/// 팀의 레시피와 요리 기록에서 받은 수를 표시합니다.
class MyPageStats {
  const MyPageStats({this.savedRecipes, this.writtenRecipes, this.cookedMeals});

  final int? savedRecipes;
  final int? writtenRecipes;
  final int? cookedMeals;
}

class MyPageScreen extends StatefulWidget {
  const MyPageScreen({
    super.key,
    required this.controller,
    this.stats = const MyPageStats(),
    this.onOpenSettings,
    this.accountName,
    this.onRenameAccount,
    this.onOpenSaved,
    this.onOpenCooked,
  });

  final MyPageController controller;
  final MyPageStats stats;
  final VoidCallback? onOpenSettings;

  /// 로그인 계정 이름. 주면 프로필 닉네임 대신 이 이름을 보여 준다. (도원 연결)
  final String? accountName;

  /// 프로필 수정에서 닉네임을 바꾸면 부른다. 계정 이름을 바꾼다. (도원 연결)
  final Future<void> Function(String name)? onRenameAccount;

  /// '저장한 레시피' 숫자를 누르면 부른다. 즐겨찾기한 커뮤니티 글 목록을 연다. (도원 연결)
  final VoidCallback? onOpenSaved;

  /// '요리한 메뉴' 숫자를 누르면 부른다. 내가 만든 요리 목록을 연다. (도원 연결, 2026-12-03)
  final VoidCallback? onOpenCooked;

  @override
  State<MyPageScreen> createState() => _MyPageScreenState();
}

class _MyPageScreenState extends State<MyPageScreen> {
  Future<Uint8List?>? _recoveredPhoto;

  @override
  void initState() {
    super.initState();
    _recoveredPhoto = recoverProfilePhoto();
  }

  /// 계정 이름이 있으면 닉네임 자리에 계정 이름을 쓴다.
  UserProfile _shownProfile(UserProfile profile) {
    final name = widget.accountName;
    if (name == null || name == profile.nickname) return profile;
    return UserProfile(
      nickname: name,
      bio: profile.bio,
      photoBytes: profile.photoBytes,
    );
  }

  Future<void> _saveProfile(UserProfile profile) async {
    final rename = widget.onRenameAccount;
    // 계정 이름을 먼저 바꾸고, 실패하면 프로필도 저장하지 않는다.
    if (rename != null && profile.nickname != widget.accountName) {
      await rename(profile.nickname);
    }
    await widget.controller.saveProfile(profile);
  }

  Future<void> _openProfile(BuildContext context, UserProfile profile) {
    final recoveredPhoto = _recoveredPhoto;
    _recoveredPhoto = null;
    return _openEditor(
      context,
      ProfileEditScreen(
        initial: _shownProfile(profile),
        onSave: _saveProfile,
        recoveredPhoto: recoveredPhoto,
      ),
    );
  }

  // 화면 열기와 저장 결과 받기: prep-14.zip, lib/caia/action_result.dart (Week 8) 참고.
  Future<void> _openEditor(BuildContext context, Widget editor) async {
    final messenger = ScaffoldMessenger.of(context);
    messenger.removeCurrentSnackBar();
    final message = await Navigator.of(
      context,
    ).push<String>(MaterialPageRoute(builder: (_) => editor));
    if (message == null || !context.mounted) return;
    messenger.showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final stats = widget.stats;
    final onOpenSettings = widget.onOpenSettings;
    return Scaffold(
      backgroundColor: MyPageColors.background,
      appBar: AppBar(
        automaticallyImplyLeading: false,
        backgroundColor: MyPageColors.background,
        foregroundColor: MyPageColors.ink,
        centerTitle: false,
        toolbarHeight: 66,
        titleSpacing: 20,
        scrolledUnderElevation: 0,
        title: Text(
          tr.navMyPage,
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.w700,
            letterSpacing: -.7,
          ),
        ),
        actions: [
          if (onOpenSettings != null)
            Padding(
              padding: const EdgeInsets.only(right: 10),
              child: IconButton(
                onPressed: onOpenSettings,
                tooltip: tr.settingsTitle,
                icon: const Icon(Icons.settings_outlined),
              ),
            ),
        ],
      ),
      body: SafeArea(
        top: false,
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final data = controller.data;
            if (data == null) {
              return Center(
                child: controller.loadError == null
                    ? const CircularProgressIndicator()
                    : Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(tr.myLoadError),
                          TextButton(
                            onPressed: controller.load,
                            child: Text(tr.commonRetry),
                          ),
                        ],
                      ),
              );
            }
            final survey = data.survey;
            final hasAnswers = survey != null && !survey.isEmpty;
            return Align(
              alignment: Alignment.topCenter,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 540),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(20, 13, 20, 28),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _ProfileHeader(
                        profile: _shownProfile(data.profile),
                        onEdit: () => _openProfile(context, data.profile),
                      ),
                      const SizedBox(height: 24),
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: _StatTile(
                              tr.myStatSaved,
                              stats.savedRecipes,
                              onTap: widget.onOpenSaved,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatTile(
                              tr.myStatWritten,
                              stats.writtenRecipes,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: _StatTile(
                              tr.myStatCooked,
                              stats.cookedMeals,
                              onTap: widget.onOpenCooked,
                              tileKey: const Key('stat-cooked'),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 28),
                      MyPageSectionTitle(tr.myRecommendSection),
                      const SizedBox(height: 11),
                      _SurveyCard(
                        hasAnswers: hasAnswers,
                        onOpen: () => _openEditor(
                          context,
                          FoodSurveyScreen(
                            initial: survey,
                            onSave: controller.saveSurvey,
                          ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      _RecommendationTile(
                        hasAnswers: hasAnswers,
                        onOpen: () => showModalBottomSheet<void>(
                          context: context,
                          useSafeArea: true,
                          isScrollControlled: true,
                          showDragHandle: true,
                          backgroundColor: MyPageColors.card,
                          constraints: const BoxConstraints(maxWidth: 540),
                          builder: (_) => _RecommendationSheet(
                            answers:
                                survey?.toRecommendationContext() ?? const {},
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            );
          },
        ),
      ),
    );
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({required this.profile, required this.onEdit});

  final UserProfile profile;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        DecoratedBox(
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: MyPageColors.card,
            border: Border.all(color: MyPageColors.line),
          ),
          child: Padding(
            padding: const EdgeInsets.all(4),
            child: MyPageAvatar(photoBytes: profile.photoBytes, size: 86),
          ),
        ),
        const SizedBox(height: 12),
        Text(
          profile.nickname,
          textAlign: TextAlign.center,
          style: const TextStyle(
            color: MyPageColors.ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -.65,
          ),
        ),
        if (profile.bio.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              // 기본 소개 문구는 영어 화면에서 번역해 보여 준다(도원 2026-12-03). 직접 쓴 소개는 그대로.
              trValue(profile.bio),
              textAlign: TextAlign.center,
              style: const TextStyle(color: MyPageColors.muted, height: 1.45),
            ),
          ),
        const SizedBox(height: 9),
        OutlinedButton.icon(
          onPressed: onEdit,
          style: OutlinedButton.styleFrom(
            backgroundColor: MyPageColors.card,
            foregroundColor: MyPageColors.ink,
            side: const BorderSide(color: MyPageColors.line),
            padding: const EdgeInsets.symmetric(horizontal: 15),
            minimumSize: const Size(0, 38),
          ),
          icon: const Icon(Icons.edit_outlined, size: 16),
          label: Text(tr.profileEdit),
        ),
      ],
    );
  }
}

class _StatTile extends StatelessWidget {
  const _StatTile(this.label, this.value, {this.onTap, this.tileKey});

  final String label;
  final int? value;
  final VoidCallback? onTap;
  final Key? tileKey;

  @override
  Widget build(BuildContext context) {
    final tap = onTap;
    if (tap == null) return _panel();
    return InkWell(
      key: tileKey ?? Key('stat-$label'),
      borderRadius: BorderRadius.circular(18),
      onTap: tap,
      child: _panel(),
    );
  }

  Widget _panel() {
    return MyPagePanel(
      padding: const EdgeInsets.symmetric(vertical: 13, horizontal: 5),
      child: Column(
        children: [
          Text(
            label,
            textAlign: TextAlign.center,
            style: const TextStyle(color: MyPageColors.muted, fontSize: 12),
          ),
          const SizedBox(height: 4),
          Text(
            value?.toString() ?? '—',
            semanticsLabel: value == null ? tr.myStatNotLinked : null,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: MyPageColors.ink,
              fontSize: 19,
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}

class _SurveyCard extends StatelessWidget {
  const _SurveyCard({required this.hasAnswers, required this.onOpen});

  final bool hasAnswers;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: MyPageColors.peach,
        borderRadius: BorderRadius.circular(21),
        border: Border.all(color: const Color(0xFFF1D7C2)),
      ),
      child: Padding(
        padding: const EdgeInsets.all(17),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      MyPageSectionTitle(tr.surveyTitle),
                      const SizedBox(height: 5),
                      Text(
                        hasAnswers ? tr.mySurveyEditDesc : tr.mySurveyStartDesc,
                        style: const TextStyle(
                          color: MyPageColors.muted,
                          fontSize: 14,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 13),
                DecoratedBox(
                  decoration: BoxDecoration(
                    color: const Color(0xFFF4D4BA),
                    borderRadius: BorderRadius.circular(17),
                  ),
                  child: const SizedBox.square(
                    dimension: 60,
                    child: Icon(
                      Icons.soup_kitchen_outlined,
                      size: 32,
                      color: MyPageColors.accent,
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 12),
            FilledButton(
              onPressed: onOpen,
              style: FilledButton.styleFrom(
                backgroundColor: MyPageColors.accent,
                foregroundColor: Colors.white,
                minimumSize: const Size(0, 43),
                padding: const EdgeInsets.fromLTRB(15, 0, 12, 0),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(hasAnswers ? tr.mySurveyEdit : tr.mySurveyStart),
                  const SizedBox(width: 7),
                  const Icon(Icons.arrow_forward_rounded, size: 17),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _RecommendationTile extends StatelessWidget {
  const _RecommendationTile({required this.hasAnswers, required this.onOpen});

  final bool hasAnswers;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(18),
      side: const BorderSide(color: MyPageColors.line),
    );
    return Material(
      shape: border,
      color: MyPageColors.card,
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        onTap: onOpen,
        contentPadding: const EdgeInsets.symmetric(horizontal: 14, vertical: 3),
        leading: DecoratedBox(
          decoration: BoxDecoration(
            color: const Color(0xFFF5EDE1),
            borderRadius: BorderRadius.circular(11),
          ),
          child: const SizedBox.square(
            dimension: 40,
            child: Icon(
              Icons.assignment_outlined,
              color: MyPageColors.accent,
              size: 21,
            ),
          ),
        ),
        title: Text(
          tr.myRecommendInfo,
          style: TextStyle(
            color: MyPageColors.ink,
            fontWeight: FontWeight.w700,
          ),
        ),
        subtitle: Text(
          hasAnswers ? tr.myAnswersDesc : tr.myAnswersEmptyDesc,
          style: const TextStyle(color: MyPageColors.muted, fontSize: 13),
        ),
        trailing: const Icon(
          Icons.chevron_right_rounded,
          color: MyPageColors.muted,
        ),
      ),
    );
  }
}

class _RecommendationSheet extends StatelessWidget {
  const _RecommendationSheet({required this.answers});

  final Map<String, Object> answers;

  static Map<String, String> get _labels => {
    'age_years': tr.surveyAge,
    'gender': tr.surveyGender,
    'preferred_cuisines': tr.surveyCuisines,
    'favorite_dishes': tr.surveyFavorites,
    'cooking_skill': tr.surveySkill,
    'budget_per_week_krw': tr.surveyBudget,
    'food_adventurousness': tr.surveyAdventure,
    'dietary_goals': tr.surveyGoals,
    'allergens': tr.surveyAllergens,
    'foods_to_avoid': tr.surveyAvoid,
    'health_note': tr.surveyHealthNote,
    'home_meals': tr.surveyHomeMeals,
  };

  String _displayValue(MapEntry<String, Object> answer) {
    final value = answer.value;
    if (value is List<String>) return value.map(trValue).join(' · ');
    return switch (answer.key) {
      'age_years' => tr.myAgeValue('$value'),
      'budget_per_week_krw' => tr.myBudgetValue('$value'),
      'cooking_skill' || 'food_adventurousness' => tr.myScoreValue('$value'),
      _ => trValue(value.toString()),
    };
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxHeight: MediaQuery.sizeOf(context).height * .72,
        ),
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(22, 0, 22, 24),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              MyPageSectionTitle(tr.myRecommendInfo),
              const SizedBox(height: 12),
              if (answers.isEmpty) Text(tr.myAnswersNone),
              for (final answer in answers.entries)
                Padding(
                  padding: const EdgeInsets.only(top: 7, bottom: 8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        _labels[answer.key] ?? answer.key,
                        style: const TextStyle(
                          color: MyPageColors.muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 3),
                      Text(
                        _displayValue(answer),
                        style: const TextStyle(fontSize: 16),
                      ),
                    ],
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
