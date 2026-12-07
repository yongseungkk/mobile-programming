import 'dart:async';

import 'package:flutter/material.dart';

import '../../core/app_theme.dart';
import '../../core/failures.dart';
import '../../integration/team_context_mapper.dart';
import '../../integration/fridge_adder.dart';
import '../../integration/team_recommendation_tab.dart';
import '../../l10n/l10n.dart';
import '../cooked/cooked.dart';
import '../auth/auth_repository.dart';
import '../auth/login_id.dart';
import '../community/community_page.dart';
import '../community/post_repository.dart';
import '../community/saved_posts_page.dart';
import '../ingredients/ingredient_controller.dart';
import '../ingredients/ingredient_page.dart';
import '../ingredients/ingredient_repository.dart';
import '../meal_plan/meal_plan.dart';
import '../my_page/food_survey_screen.dart';
import '../my_page/my_page.dart';
import '../recommendation/data/recommendation_endpoint.dart';
import '../recommendation/recommendation.dart';
import '../settings/settings_page.dart';
import '../sync/synced_repositories.dart';
import '../sync/user_data_remote.dart';

/// 로그인 뒤 공통 홈. 팀원별 화면을 하단 탭으로 묶는다.
/// - 식재료: 용승 (lib/features/ingredients)
/// - 메뉴 추천: 찬범 (lib/features/recommendation) — 용승 식재료·경환 설문을 받아 추천한다
/// - 커뮤니티: 도원 (lib/features/community)
/// - 마이페이지: 경환 (lib/features/my_page)
enum HomeTab { ingredients, recommendation, community, myPage }

/// 기본은 배포한 Supabase 함수(`SUPABASE_URL/functions/v1/recommendations`)로 실제 추천을 받는다
/// (2026-12-02, 받자마자 실행되도록 기본값을 api로 바꿈).
/// `--dart-define=APP_MODE=demo`면 데모 추천(실제 AI 호출 없음),
/// `--dart-define=API_BASE_URL=...`을 주면 그 서버(예: 로컬 Python 서버)를 쓴다.
final Uri? defaultRecommendationEndpoint = recommendationEndpointFor(
  mode: const String.fromEnvironment('APP_MODE', defaultValue: 'api'),
  apiBaseUrl: const String.fromEnvironment('API_BASE_URL'),
  supabaseUrl: const String.fromEnvironment(
    'SUPABASE_URL',
    defaultValue: 'https://xtjjkzgocegdecoxxoan.supabase.co',
  ),
);

/// 계정별 마이페이지 저장 키. (예전 공용 키 'jachwi_hanki.my_page'는 더 읽지 않는다)
String myPageStorageKey(String userId) => 'jachwi_hanki.my_page.$userId';

class HomeShell extends StatefulWidget {
  HomeShell({
    super.key,
    required this.user,
    required this.authRepository,
    required this.postRepository,
    this.initialTab = HomeTab.ingredients,
    Uri? recommendationEndpoint,
    this.myPageRepository,
    this.userDataRemote,
    this.askSurveyOnFirstLogin = false,
    this.cookedDishRepository,
  }) : recommendationEndpoint =
           recommendationEndpoint ?? defaultRecommendationEndpoint;

  final AppUser user;
  final AuthRepository authRepository;
  final PostRepository postRepository;
  final HomeTab initialTab;

  /// 추천 서버 주소. null이면 데모 추천을 쓴다.
  final Uri? recommendationEndpoint;

  /// 마이페이지 저장소. 기본은 기기 저장(경환 LocalMyPageRepository). 테스트에서 바꿔 끼운다.
  final MyPageRepository? myPageRepository;

  /// 내가 만든 요리 기록 저장소(4단계). 기본은 기기 저장 + 서버 연동. 테스트에서 바꿔 끼운다.
  final CookedDishRepository? cookedDishRepository;

  /// 기기 간 연동 서버(Supabase). 있으면 식재료·마이페이지·최근 추천 메뉴를
  /// 기기 저장을 사본으로 두고 서버와 맞춘다. null이면 지금처럼 기기에만 저장한다.
  final UserDataRemote? userDataRemote;

  /// true면 첫 로그인 때 설문 답이 하나도 없을 경우 설문 화면을 바로 띄운다(2026-12-02).
  /// 실제 앱(main.dart)만 켠다. 테스트·데모는 기본값 false.
  final bool askSurveyOnFirstLogin;

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  late int _index = widget.initialTab.index;

  // 지금 계정. 마이페이지에서 닉네임을 바꾸면 새 이름으로 바뀐다.
  late AppUser _user = widget.user;
  late final RecommendationHistory _recentRecipes = _synced(
    LocalRecommendationHistory(widget.user.id),
    (local, remote) => SyncedRecommendationHistory(
      userId: widget.user.id,
      local: local,
      remote: remote,
    ),
  );

  /// 연동 서버가 있으면 기기 저장소를 감싸서 서버와 맞춘다.
  T _synced<T>(T local, T Function(T local, UserDataRemote remote) wrap) {
    final remote = widget.userDataRemote;
    return remote == null ? local : wrap(local, remote);
  }

  // 마이페이지 숫자 (즐겨찾기한 글 수, 내가 쓴 글 수). 못 불러오면 null로 '—' 표시.
  ({int saved, int written})? _counts;

  Future<void> _loadCounts() async {
    try {
      final counts = await widget.postRepository.myCounts();
      if (mounted) setState(() => _counts = counts);
    } catch (_) {
      // 숫자는 보조 정보라 실패해도 마이페이지는 그대로 쓴다.
    }
  }

  bool _signingOut = false;

  /// 마이페이지 [로그아웃]. 실패하면 안내만 띄운다(로그인 화면으로는 인증 상태가 바뀌면 자동으로 간다).
  Future<void> _signOut() async {
    if (_signingOut) return;
    _signingOut = true;
    try {
      await widget.authRepository.signOut();
    } catch (error) {
      if (mounted) {
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(failureMessage(error))));
      }
    } finally {
      _signingOut = false;
    }
  }

  Future<void> _renameAccount(String name) async {
    final user = await widget.authRepository.updateDisplayName(name);
    if (mounted) setState(() => _user = user);
  }

  Future<void> _openSaved() async {
    await _tabNavigator.push<void>(
      MaterialPageRoute(
        builder: (_) =>
            SavedPostsPage(user: _user, repository: widget.postRepository),
      ),
    );
    if (mounted) await _loadCounts();
  }

  @override
  void initState() {
    super.initState();
    if (_index == HomeTab.myPage.index) {
      _loadCounts();
      _cooked.load();
    }
    if (widget.askSurveyOnFirstLogin) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _askSurveyOnce());
    }
  }

  /// 설문 답이 없으면 설문 화면을 띄운다. 필수라서 건너뛸 수 없고 저장해야 닫힌다
  /// (2026-12-02 도원 결정). 저장 전에 앱을 끄면 다음에 다시 뜬다.
  /// 마이페이지를 못 불러오면 띄우지 않는다(추천 탭이 "설문 먼저 저장"으로 안내).
  Future<void> _askSurveyOnce() async {
    final myPage = _myPage;
    await _waitUntil(
      myPage,
      () => myPage.data != null || myPage.loadError != null,
    );
    final data = myPage.data;
    if (!mounted || data == null) return;
    final survey = data.survey;
    if (survey != null && !survey.isEmpty) return;
    final message = await Navigator.of(context).push<String>(
      MaterialPageRoute(
        builder: (_) => FoodSurveyScreen(
          initial: null,
          onSave: myPage.saveSurvey,
          mandatory: true,
        ),
      ),
    );
    if (message != null && mounted) {
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }
  }

  // 한 번이라도 연 탭만 만든다. 열지 않은 탭의 화면은 만들지 않는다.
  late final Set<int> _opened = {_index};

  // 식재료·마이페이지 저장소는 그 탭이나 추천 탭이 처음 필요로 할 때 연다.
  IngredientController? _ingredientsOrNull;
  MyPageController? _myPageOrNull;

  // 재료·설문이 바뀌면 추천 탭을 열 때 새로 만들어 바뀐 입력으로 다시 불러온다.
  int _recommendationVersion = 0;
  bool _recommendationStale = false;

  IngredientController get _ingredients =>
      _ingredientsOrNull ??= IngredientController(
        _synced<IngredientRepository>(
          LocalIngredientRepository(userId: widget.user.id),
          (local, remote) => SyncedIngredientRepository(
            userId: widget.user.id,
            local: local,
            remote: remote,
          ),
        ),
      )..addListener(_markRecommendationStale);

  MyPageController get _myPage => _myPageOrNull ??=
      MyPageController(
          widget.myPageRepository ??
              // 계정마다 따로 저장한다. 같은 기기에서 다른 계정의 설문·프로필이 섞이지 않게.
              _synced<MyPageRepository>(
                LocalMyPageRepository(
                  storageKey: myPageStorageKey(widget.user.id),
                ),
                (local, remote) => SyncedMyPageRepository(
                  userId: widget.user.id,
                  local: local,
                  remote: remote,
                ),
              ),
        )
        ..addListener(_markRecommendationStale)
        ..load();

  void _markRecommendationStale() => _recommendationStale = true;

  // 일주일 식단 상태 (2026-12-02). 추천 탭이 다시 만들어져도 고른 재료·요리·장보기가 남도록 홈이 갖는다.
  HttpRecommendationService? _mealPlanHttp;
  MealPlanService? _mealPlanServiceOrNull;
  MealPlanController? _mealPlanOrNull;

  MealPlanController get _mealPlan => _mealPlanOrNull ??= () {
    final endpoint = widget.recommendationEndpoint;
    final http = _mealPlanHttp = endpoint == null
        ? null
        : HttpRecommendationService(
            endpoint: endpoint,
            getAccessToken: widget.authRepository.accessToken,
          );
    final service = _mealPlanServiceOrNull = http == null
        ? DemoMealPlanService()
        : HttpMealPlanService(http);
    return MealPlanController(
      loadContext: _loadRecommendationContext,
      service: service,
      // 장 본 재료는 식재료 탭(용승 컨트롤러)의 기존 추가·체크 기능으로 넣는다.
      addToFridge: (names) => addNamesToFridge(_ingredients, names),
      // 고른 식단·장보기 상태를 기기·서버에 저장해 다시 열어도 남긴다(2026-12-03).
      repository: _synced<MealPlanRepository>(
        LocalMealPlanRepository(widget.user.id),
        (local, remote) => SyncedMealPlanRepository(
          userId: widget.user.id,
          local: local,
          remote: remote,
        ),
      ),
    );
  }();

  @override
  void dispose() {
    _mealPlanOrNull?.dispose();
    _mealPlanServiceOrNull?.dispose();
    _mealPlanHttp?.dispose();
    _ingredientsOrNull?.dispose();
    _myPageOrNull?.dispose();
    _cookedOrNull?.dispose();
    super.dispose();
  }

  void _select(int index) => setState(() {
    if (index == HomeTab.recommendation.index && _recommendationStale) {
      _recommendationVersion++;
      _recommendationStale = false;
    }
    _index = index;
    _opened.add(index);
    if (index == HomeTab.myPage.index) {
      _loadCounts();
      _cooked.load();
    }
  });

  // 내가 만든 요리 기록(4단계, 2026-12-03). 레시피의 [오늘 이걸로 만들었어요]와 마이페이지가 같이 쓴다.
  CookedDishController? _cookedOrNull;
  CookedDishController get _cooked => _cookedOrNull ??= CookedDishController(
    widget.cookedDishRepository ??
        _synced<CookedDishRepository>(
          LocalCookedDishRepository(widget.user.id),
          (local, remote) => SyncedCookedDishRepository(
            userId: widget.user.id,
            local: local,
            remote: remote,
          ),
        ),
  )..addListener(_onCookedChanged);

  void _onCookedChanged() {
    if (mounted) setState(() {});
  }

  Future<void> _openCooked() => _tabNavigator.push<void>(
    MaterialPageRoute(
      builder: (_) =>
          CookedDishesPage(controller: _cooked, posts: widget.postRepository),
    ),
  );

  /// 레시피의 [오늘 이걸로 만들었어요]: 기록하고, 저장되면 커뮤니티 공유를 권한다(5단계).
  Future<String?> _recordCooked(Recipe recipe) async {
    final error = await _cooked.add(recipe);
    if (error == null) {
      final dish = _cooked.items.first;
      // 레시피 화면이 "저장했어요"로 바뀐 뒤에 묻는다.
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted) return;
        offerShare(
          context,
          dish: dish,
          posts: widget.postRepository,
          cooked: _cooked,
        );
      });
    }
    return error;
  }

  /// 추천 탭이 부르는 입력. 두 저장소가 준비될 때까지 기다린 뒤 합친다.
  Future<CookingContext> _loadRecommendationContext() async {
    final ingredients = _ingredients;
    final myPage = _myPage;
    var started = false;
    await Future.wait([
      _waitUntil(ingredients, () {
        if (ingredients.ready) return true;
        if (ingredients.busy) return false;
        // 한 번 불러 보고, 그래도 실패하면 추천 화면에 오류를 보여 준다.
        if (started) throw StateError('ingredients not loaded');
        started = true;
        ingredients.initialize();
        return ingredients.ready;
      }),
      _waitUntil(myPage, () {
        if (myPage.loadError != null) throw StateError('my page not loaded');
        return myPage.data != null;
      }),
    ]);
    // 기다리는 동안 생긴 변경은 이번 입력에 이미 들어 있다.
    _recommendationStale = false;
    return buildCookingContext(
      ingredients: ingredients.items,
      survey: myPage.data?.survey,
    );
  }

  /// 탭 아이콘·이름. 아래 탭과 왼쪽 세로 메뉴가 같이 쓴다.
  List<({IconData icon, IconData selected, String label})> get _navItems => [
    (
      icon: Icons.kitchen_outlined,
      selected: Icons.kitchen,
      label: tr.navIngredients,
    ),
    (
      icon: Icons.receipt_long_outlined,
      selected: Icons.receipt_long,
      label: tr.navRecommend,
    ),
    (
      icon: Icons.chat_bubble_outline,
      selected: Icons.chat_bubble,
      label: tr.navCommunity,
    ),
    (icon: Icons.person_outline, selected: Icons.person, label: tr.navMyPage),
  ];

  /// 탭마다 자기 화면 이동을 갖는다(2026-12-07 디자인): 레시피·글 같은 다음 화면을 열어도
  /// 왼쪽 메뉴(넓은 화면)·아래 탭이 그대로 보인다. 안드로이드 뒤로가기는 지금 탭의 화면부터 닫는다.
  late final List<GlobalKey<NavigatorState>> _navKeys = [
    for (final _ in HomeTab.values) GlobalKey<NavigatorState>(),
  ];

  /// 지금 탭의 화면 이동. 홈에서 여는 화면(즐겨찾기·만든 요리)도 메뉴가 보이게 여기로 연다.
  NavigatorState get _tabNavigator =>
      _navKeys[_index].currentState ?? Navigator.of(context);

  Widget _tabStack(HomeTab tab) => NavigatorPopHandler(
    enabled: tab.index == _index,
    onPop: () => _navKeys[tab.index].currentState?.maybePop(),
    child: Navigator(
      key: _navKeys[tab.index],
      pages: [MaterialPage<void>(key: ValueKey(tab), child: _tab(tab))],
      onDidRemovePage: (_) {},
    ),
  );

  @override
  Widget build(BuildContext context) {
    final body = IndexedStack(
      index: _index,
      children: [for (final tab in HomeTab.values) _tabStack(tab)],
    );
    // 태블릿 가로처럼 넓으면 디자인대로 왼쪽 세로 메뉴(2026-12-07).
    if (AppTheme.isWide(context)) {
      return Scaffold(
        body: Row(
          children: [
            _SideNav(
              key: const Key('side-nav'),
              items: _navItems,
              selected: _index,
              onSelect: _select,
            ),
            const VerticalDivider(width: 1),
            Expanded(child: body),
          ],
        ),
      );
    }
    return Scaffold(
      body: body,
      bottomNavigationBar: NavigationBar(
        selectedIndex: _index,
        onDestinationSelected: _select,
        destinations: [
          for (final item in _navItems)
            NavigationDestination(
              icon: Icon(item.icon),
              selectedIcon: Icon(item.selected, color: AppTheme.green),
              label: item.label,
            ),
        ],
      ),
    );
  }

  Widget _tab(HomeTab tab) {
    if (!_opened.contains(tab.index)) return const SizedBox.shrink();
    return switch (tab) {
      HomeTab.ingredients => IngredientPage(
        controller: _ingredients,
        onGetRecipes: () => _select(HomeTab.recommendation.index),
      ),
      HomeTab.recommendation => TeamRecommendationTab(
        key: ValueKey(_recommendationVersion),
        loadSavedContext: _loadRecommendationContext,
        // 추천 화면의 '관리'는 재료를 고르는 식재료 탭으로 보낸다. 설문은 마이페이지에서 고친다.
        openPantryAndSurvey: () async => _select(HomeTab.ingredients.index),
        apiEndpoint: widget.recommendationEndpoint,
        // 추천 서버(Supabase 함수)는 로그인한 사용자만 받는다.
        getAccessToken: widget.authRepository.accessToken,
        // 최근 추천 메뉴는 계정별로 기억해서 반복 추천을 줄인다.
        history: _recentRecipes,
        mealPlan: _mealPlan,
        // 레시피 아래 [오늘 이걸로 만들었어요] → 내가 만든 요리에 저장 (4단계).
        onCooked: _recordCooked,
      ),
      HomeTab.community => CommunityPage(
        user: _user,
        authRepository: widget.authRepository,
        postRepository: widget.postRepository,
      ),
      HomeTab.myPage => MyPageScreen(
        controller: _myPage,
        // 마이페이지 이름 = 계정 이름. 프로필 수정에서 바꾸면 계정 이름도 바뀐다.
        accountName: _user.displayName,
        onRenameAccount: _renameAccount,
        stats: MyPageStats(
          savedRecipes: _counts?.saved,
          writtenRecipes: _counts?.written,
          cookedMeals: _cookedOrNull?.loaded == true ? _cooked.count : null,
        ),
        onOpenSaved: _openSaved,
        onOpenCooked: _openCooked,
        // 2026-12-07 디자인: 계정 카드에 아이디, 아래 [로그아웃].
        loginId: displayLoginId(_user.email),
        onLogout: _signOut,
        onOpenSettings: () => _tabNavigator.push(
          MaterialPageRoute<void>(
            builder: (_) => SettingsPage(
              user: _user,
              authRepository: widget.authRepository,
            ),
          ),
        ),
      ),
    };
  }
}

/// [listenable]이 바뀔 때마다 [done]을 확인해 true가 되면 끝난다. [done]이 던지면 실패로 끝난다.
Future<void> _waitUntil(Listenable listenable, bool Function() done) {
  final completer = Completer<void>();
  void check() {
    if (completer.isCompleted) return;
    try {
      if (done()) completer.complete();
    } catch (error) {
      completer.completeError(error);
    }
  }

  listenable.addListener(check);
  check();
  return completer.future.whenComplete(() => listenable.removeListener(check));
}

/// 디자인의 왼쪽 세로 메뉴: 위에 FreshPlate, 아래로 아이콘+이름. 고른 칸은 연초록 바탕·초록 글씨.
class _SideNav extends StatelessWidget {
  const _SideNav({
    super.key,
    required this.items,
    required this.selected,
    required this.onSelect,
  });
  final List<({IconData icon, IconData selected, String label})> items;
  final int selected;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) => SizedBox(
    width: 190,
    child: SafeArea(
      right: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(12, 28, 12, 16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const Padding(
              padding: EdgeInsets.only(left: 12, bottom: 44),
              child: CookingBrand(),
            ),
            for (final (i, item) in items.indexed) ...[
              Material(
                color: i == selected ? AppTheme.greenSoft : Colors.transparent,
                borderRadius: BorderRadius.circular(AppTheme.radius),
                child: InkWell(
                  borderRadius: BorderRadius.circular(AppTheme.radius),
                  onTap: () => onSelect(i),
                  child: Semantics(
                    selected: i == selected,
                    button: true,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 14,
                        vertical: 16,
                      ),
                      child: Row(
                        children: [
                          Icon(
                            i == selected ? item.selected : item.icon,
                            size: 20,
                            color: i == selected
                                ? AppTheme.green
                                : AppTheme.ink,
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Text(
                              item.label,
                              style: TextStyle(
                                fontSize: 14,
                                fontWeight: i == selected
                                    ? FontWeight.w700
                                    : FontWeight.w400,
                                color: i == selected
                                    ? AppTheme.green
                                    : AppTheme.ink,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 14),
            ],
          ],
        ),
      ),
    ),
  );
}
