import 'dart:typed_data';

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';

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
    this.loginId,
    this.onLogout,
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

  /// 계정 카드에 보여 줄 로그인 아이디(2026-12-07 디자인). 없으면 안 보여 준다.
  final String? loginId;

  /// 아래 [로그아웃](2026-12-07 디자인). 없으면 버튼이 없다.
  final VoidCallback? onLogout;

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

  // FreshPlate 디자인(2026-12-07, PDF 12쪽): "마이페이지" 머리, [계정]·[취향] 카드 나란히,
  // 아래 기록 숫자(즐겨찾기·내 글·만든 요리), 추천 정보, [로그아웃].
  @override
  Widget build(BuildContext context) {
    final controller = widget.controller;
    final onOpenSettings = widget.onOpenSettings;
    final wide = AppTheme.isWide(context);
    return Scaffold(
      body: SafeArea(
        child: ListenableBuilder(
          listenable: controller,
          builder: (context, _) {
            final data = controller.data;
            final header = PageHeader(
              title: tr.navMyPage,
              trailing: onOpenSettings == null
                  ? null
                  : IconButton(
                      onPressed: onOpenSettings,
                      tooltip: tr.settingsTitle,
                      icon: const Icon(Icons.settings_outlined),
                    ),
            );
            final padding = EdgeInsets.fromLTRB(
              wide ? 36 : 16,
              wide ? 28 : 12,
              wide ? 36 : 16,
              32,
            );
            if (data == null) {
              return ListView(
                padding: padding,
                children: [
                  header,
                  Center(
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
                  ),
                ],
              );
            }
            final survey = data.survey;
            final hasAnswers = survey != null && !survey.isEmpty;
            void openSurvey() => _openEditor(
              context,
              FoodSurveyScreen(initial: survey, onSave: controller.saveSurvey),
            );
            final stats = widget.stats;
            return SingleChildScrollView(
              padding: padding,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  header,
                  WideSplit(
                    left: _AccountCard(
                      profile: _shownProfile(data.profile),
                      loginId: widget.loginId,
                      onEdit: () => _openProfile(context, data.profile),
                    ),
                    right: _PreferencesCard(
                      survey: survey,
                      hasAnswers: hasAnswers,
                      onEdit: openSurvey,
                    ),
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
                      const SizedBox(width: 12),
                      Expanded(
                        child: _StatTile(
                          tr.myStatWritten,
                          stats.writtenRecipes,
                        ),
                      ),
                      const SizedBox(width: 12),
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
                  const SizedBox(height: 24),
                  _RecommendationTile(
                    hasAnswers: hasAnswers,
                    onOpen: () => showModalBottomSheet<void>(
                      context: context,
                      useSafeArea: true,
                      isScrollControlled: true,
                      showDragHandle: true,
                      backgroundColor: Colors.white,
                      constraints: const BoxConstraints(maxWidth: 540),
                      builder: (_) => _RecommendationSheet(
                        answers: survey?.toRecommendationContext() ?? const {},
                      ),
                    ),
                  ),
                  if (widget.onLogout != null) ...[
                    const SizedBox(height: 40),
                    Align(
                      alignment: Alignment.centerLeft,
                      child: SizedBox(
                        width: 260,
                        child: OutlinedButton(
                          key: const Key('my-logout'),
                          onPressed: widget.onLogout,
                          child: Text(tr.commonLogout),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}

/// 디자인의 카드 안 작은 회색 이름 + 큰 값.
Widget _labeled(String label, String value) => Padding(
  padding: const EdgeInsets.only(bottom: 18),
  child: Column(
    crossAxisAlignment: CrossAxisAlignment.start,
    children: [
      Text(label, style: const TextStyle(color: AppTheme.muted, fontSize: 13)),
      const SizedBox(height: 6),
      Text(value, style: const TextStyle(fontSize: 17)),
    ],
  ),
);

/// [계정] 카드: 사진·닉네임·아이디·소개, [프로필 수정].
class _AccountCard extends StatelessWidget {
  const _AccountCard({
    required this.profile,
    required this.onEdit,
    this.loginId,
  });

  final UserProfile profile;
  final String? loginId;
  final VoidCallback onEdit;

  @override
  Widget build(BuildContext context) => SectionCard(
    key: const Key('my-account-card'),
    title: tr.myAccount,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _labeled(tr.fieldNickname, profile.nickname),
                  if (loginId != null) _labeled(tr.fieldLoginId, loginId!),
                  if (profile.bio.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 18),
                      child: Text(
                        // 기본 소개 문구는 영어 화면에서 번역해 보여 준다(도원 2026-12-03).
                        trValue(profile.bio),
                        style: const TextStyle(
                          color: AppTheme.muted,
                          height: 1.45,
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(width: 12),
            MyPageAvatar(photoBytes: profile.photoBytes, size: 64),
          ],
        ),
        const SizedBox(height: 12),
        OutlinedButton(onPressed: onEdit, child: Text(tr.profileEdit)),
      ],
    ),
  );
}

/// [취향] 카드: 알레르기·요리 실력, [설문 수정](답이 없으면 [설문 시작]).
class _PreferencesCard extends StatelessWidget {
  const _PreferencesCard({
    required this.survey,
    required this.hasAnswers,
    required this.onEdit,
  });

  final FoodSurvey? survey;
  final bool hasAnswers;
  final VoidCallback onEdit;

  String _skill(int? score) {
    if (score == null) return tr.recNone;
    if (score <= 3) return trValue('초보');
    if (score <= 7) return trValue('보통');
    return trValue('익숙함');
  }

  Widget _row(String label, String value) => Padding(
    padding: const EdgeInsets.only(bottom: 20),
    child: Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          width: 170,
          child: Text(
            label,
            style: const TextStyle(color: AppTheme.muted, fontSize: 14),
          ),
        ),
        Expanded(child: Text(value, style: const TextStyle(fontSize: 16))),
      ],
    ),
  );

  @override
  Widget build(BuildContext context) {
    final s = survey;
    return SectionCard(
      key: const Key('my-preferences-card'),
      title: tr.myPreferences,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (!hasAnswers)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Text(
                tr.mySurveyStartDesc,
                style: const TextStyle(color: AppTheme.muted, height: 1.45),
              ),
            ),
          _row(
            tr.myAllergies,
            s == null || s.allergens.isEmpty
                ? tr.recNone
                : s.allergens.map(trValue).join(', '),
          ),
          _row(tr.myCookingLevel, _skill(s?.cookingSkill)),
          const SizedBox(height: 12),
          OutlinedButton(
            onPressed: onEdit,
            child: Text(hasAnswers ? tr.mySurveyEdit : tr.mySurveyStart),
          ),
        ],
      ),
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
      borderRadius: BorderRadius.circular(AppTheme.radius),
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

class _RecommendationTile extends StatelessWidget {
  const _RecommendationTile({required this.hasAnswers, required this.onOpen});

  final bool hasAnswers;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final border = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(AppTheme.radius),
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
            color: AppTheme.greenSoft,
            borderRadius: BorderRadius.circular(AppTheme.radius),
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
