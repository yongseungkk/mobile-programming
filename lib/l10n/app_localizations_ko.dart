// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Korean (`ko`).
class AppLocalizationsKo extends AppLocalizations {
  AppLocalizationsKo([String locale = 'ko']) : super(locale);

  @override
  String get appTitle => 'FreshPlate';

  @override
  String get settingsLanguage => '언어';

  @override
  String get validateEmailRequired => '이메일을 입력해 주세요.';

  @override
  String get validateEmailInvalid => '올바른 이메일 주소를 입력해 주세요.';

  @override
  String get validatePasswordRequired => '비밀번호를 입력해 주세요.';

  @override
  String get validatePasswordShort => '비밀번호는 8자 이상 입력해 주세요.';

  @override
  String validateRequired(String label) {
    return '$label을 입력해 주세요.';
  }

  @override
  String validateTooLong(String label, int max) {
    return '$label은 $max자 이내로 입력해 주세요.';
  }

  @override
  String get fieldTitle => '제목';

  @override
  String get fieldBody => '내용';

  @override
  String get surveyGoals => '식이 목표';

  @override
  String get bootOpening => '부엌을 열고 있어요…';

  @override
  String get bootOfflineTitle => '지금은 연결할 수 없어요';

  @override
  String get commonTryLater => '잠시 후 다시 시도해 주세요.';

  @override
  String get commonRetry => '다시 시도';

  @override
  String get navIngredients => '식재료';

  @override
  String get navRecommend => '메뉴 추천';

  @override
  String get navCommunity => '커뮤니티';

  @override
  String get navMyPage => '마이페이지';

  @override
  String get authResent => '인증 메일을 다시 보냈어요. 스팸함도 확인해 주세요.';

  @override
  String get authTagline => '재료에서 한 끼로, 한 끼에서 이야기로.';

  @override
  String get authSignupTitle => '나만의 부엌을 열어요';

  @override
  String get authLoginTitle => '오늘의 한 끼를 시작해요';

  @override
  String get authSignupSubtitle => '함께 요리할 이름과 계정을 알려 주세요.';

  @override
  String get authLoginSubtitle => '로그인하고 이웃들의 요리 이야기를 만나 보세요.';

  @override
  String get fieldNickname => '닉네임';

  @override
  String get fieldEmail => '이메일';

  @override
  String get fieldPassword => '비밀번호';

  @override
  String get authPasswordHelper => '8자 이상 입력해 주세요.';

  @override
  String get authShowPassword => '비밀번호 보기';

  @override
  String get authHidePassword => '비밀번호 숨기기';

  @override
  String get authPasswordMismatch => '비밀번호가 일치하지 않아요.';

  @override
  String get fieldPasswordConfirm => '비밀번호 확인';

  @override
  String get authSignup => '회원가입';

  @override
  String get authLogin => '로그인';

  @override
  String get authSwitchToLogin => '이미 계정이 있나요? 로그인';

  @override
  String get authSwitchToSignup => '처음 오셨나요? 회원가입';

  @override
  String get authNoAccount => '아직 계정이 없나요?';

  @override
  String get authCreateAccount => '계정 만들기';

  @override
  String get authCheckEmailTitle => '인증 메일을 확인해 주세요';

  @override
  String authCheckEmailBody(String email) {
    return '$email\n\n받은 메일의 인증 링크를 눌러 주세요.\n이메일 확인을 마친 뒤 로그인할 수 있어요.';
  }

  @override
  String get authBackToLogin => '로그인으로 돌아가기';

  @override
  String get authSending => '메일을 보내고 있어요…';

  @override
  String get authResend => '인증 메일 다시 받기';

  @override
  String get authHeroBadge => '작은 재료, 즐거운 한 끼';

  @override
  String get authHeroTitle => '오늘의 부엌에\n이야기를 더해요.';

  @override
  String get authHeroBody => '냉장고 속 재료로 만든 소소한 요리도,\n처음 성공한 한 접시도 함께 나눠 보세요.';

  @override
  String get errInvalidCredentials => '아이디(또는 이메일)와 비밀번호를 확인해 주세요.';

  @override
  String get errEmailNotConfirmed => '받은 메일에서 이메일 인증을 완료해 주세요.';

  @override
  String get errUserExists => '이미 가입된 이메일이에요. 로그인해 주세요.';

  @override
  String get errWeakPassword => '비밀번호가 너무 약해요. 더 긴 비밀번호를 사용해 주세요.';

  @override
  String get errRateLimited => '요청이 많아요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errOtpExpired => '인증 코드가 만료되었어요. 메일을 다시 받아 주세요.';

  @override
  String get errSignupDisabled => '현재 회원가입을 이용할 수 없어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errAuthFailed => '인증을 완료하지 못했어요. 연결을 확인하고 다시 시도해 주세요.';

  @override
  String get errNoPermission => '접근 권한이 없어요. 다시 로그인해 주세요.';

  @override
  String get errPostNotFound => '게시글이 없거나 변경할 권한이 없어요.';

  @override
  String get errLength => '입력한 내용의 길이를 확인해 주세요.';

  @override
  String get errCommunityNotReady => '커뮤니티를 준비 중이에요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errRequestFailed => '요청을 완료하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errTimeout => '응답이 늦어지고 있어요. 연결을 확인한 뒤 다시 시도해 주세요.';

  @override
  String get errConnection => '연결을 확인하고 다시 시도해 주세요.';

  @override
  String get errLoginRequired => '로그인 후 이용해 주세요.';

  @override
  String get errInvalidRange => '목록 범위가 올바르지 않아요.';

  @override
  String get errPostDeleteDenied => '게시글이 없거나 삭제할 권한이 없어요.';

  @override
  String get anonymousNeighbor => '요리하는 이웃';

  @override
  String get commonLogout => '로그아웃';

  @override
  String get communityMine => '내 이야기';

  @override
  String communityGreeting(String name) {
    return '$name님, 반가워요';
  }

  @override
  String get communityTitle => '우리의 부엌';

  @override
  String get communityAllPosts => '전체 글';

  @override
  String get communityMyPosts => '내 글';

  @override
  String get communityColAuthor => '작성자';

  @override
  String get communityColDate => '날짜';

  @override
  String get communityNoMine => '아직 내가 쓴 글이 없어요.';

  @override
  String get communitySubtitle => '맛있었던 한 끼와 작은 요리 팁을 나눠 보세요.';

  @override
  String get communityPromptTitle => '오늘은 어떤 요리를 했나요?';

  @override
  String get communityPromptBody => '대단하지 않아도 좋아요. 당신의 이야기를 기다려요.';

  @override
  String get communityWrite => '이야기 쓰기';

  @override
  String get communityFeedTitle => '이웃들의 요리 이야기';

  @override
  String get commonReload => '다시 불러오기';

  @override
  String get communityEmptyTitle => '첫 이야기를 들려주세요';

  @override
  String get communityEmptyBody => '오늘 만든 요리로 이 부엌을 채워 주세요.';

  @override
  String get communityLoadMore => '이야기 더 보기';

  @override
  String get postDeleteTitle => '이야기를 삭제할까요?';

  @override
  String get postDeleteBody => '삭제한 이야기는 되돌릴 수 없어요.';

  @override
  String get commonCancel => '취소';

  @override
  String get postDeleteConfirm => '삭제하기';

  @override
  String get postDetailTitle => '요리 이야기';

  @override
  String get postMissing => '게시글이 없거나 삭제되었어요.';

  @override
  String get postDetailBadge => '이웃의 한 끼';

  @override
  String get postEdited => '수정됨';

  @override
  String get commonEdit => '수정';

  @override
  String get commonDeleting => '삭제 중…';

  @override
  String get commonDelete => '삭제';

  @override
  String get editorDiscardTitle => '작성을 그만둘까요?';

  @override
  String get editorDiscardBody => '아직 저장하지 않은 내용이 사라져요.';

  @override
  String get editorKeepWriting => '계속 작성';

  @override
  String get editorLeave => '나가기';

  @override
  String get commonBack => '뒤로';

  @override
  String get editorEditTitle => '이야기 수정';

  @override
  String get editorHeading => '당신의 부엌 이야기를 들려주세요.';

  @override
  String get editorSubheading => '맛있게 먹은 한 끼, 나누고 싶은 팁 모두 좋아요.';

  @override
  String get editorTitleHint => '어떤 이야기를 나눌까요?';

  @override
  String get editorBodyHint => '재료나 만드는 방법, 먹어 본 느낌을 자유롭게 적어 주세요.';

  @override
  String get editorSaving => '저장하고 있어요…';

  @override
  String get editorPublish => '이야기 올리기';

  @override
  String get editorSaveEdit => '수정 저장';

  @override
  String get ingLoadError => '재료를 불러오지 못했어요. 저장된 데이터는 지우지 않았어요. 다시 시도해 주세요.';

  @override
  String get ingNameRequired => '식재료 이름을 입력해 주세요.';

  @override
  String get ingNameTooLong => '식재료 이름은 50자 이내로 입력해 주세요.';

  @override
  String get ingDuplicate => '이미 있는 식재료예요. 띄어쓰기만 다른 이름은 같은 재료로 봐요.';

  @override
  String get ingNotReady => '저장 준비 중이에요. 잠시 후 다시 시도해 주세요.';

  @override
  String get ingSaveError => '저장하지 못했어요. 바꾸기 전 상태를 유지했으니 다시 시도해 주세요.';

  @override
  String get ingNotFound => '해당 식재료를 찾을 수 없어요.';

  @override
  String get ingAdded => '식재료를 추가하고 저장했어요.';

  @override
  String get ingDeleteTitle => '식재료를 삭제할까요?';

  @override
  String ingDeleteBody(String name) {
    return '“$name” 항목과 체크 상태를 목록에서 삭제해요. 필요하면 다시 추가할 수 있어요.';
  }

  @override
  String get ingDeleted => '식재료를 삭제하고 저장했어요.';

  @override
  String get ingTitle => '나의 식재료';

  @override
  String get ingPreparing => '저장 데이터를 준비하고 있어요.';

  @override
  String get ingHeading => '가지고 있는 재료를 체크해 주세요.';

  @override
  String get ingIntro =>
      '체크한 재료를 레시피 추천에 사용할 수 있어요.\n추가·수정·삭제와 체크 상태는 자동으로 저장돼요.';

  @override
  String get ingInputLabel => '식재료 직접 입력';

  @override
  String get ingInputHint => '예: 양파, 감자 등을 한 번에 하나씩 입력해 주세요.';

  @override
  String get ingAdd => '식재료 추가';

  @override
  String ingTotal(int count) {
    return '전체 $count개';
  }

  @override
  String ingOwned(int count) {
    return '보유 재료 $count개';
  }

  @override
  String get ingSaving => '저장 중이에요…';

  @override
  String get ingSaved => '기기에 저장됐어요.';

  @override
  String get ingNoneChecked => '체크한 재료가 없어요. 전체 목록에서 재료를 체크해 주세요.';

  @override
  String get ingEmpty => '아직 재료가 없어요. 위에서 식재료를 추가해 주세요.';

  @override
  String get ingSelectedTitle => '고른 재료';

  @override
  String get ingNoneSelected => '고른 재료가 없어요.';

  @override
  String ingSelectedCount(int count) {
    return '$count개 선택';
  }

  @override
  String get ingGetRecipes => '메뉴 추천받기';

  @override
  String get ingCheckedNote => '체크한 재료로 메뉴를 추천해요.';

  @override
  String get ingAutoSaveNote => '바뀐 내용은 자동으로 저장돼요.';

  @override
  String ingManage(String name) {
    return '$name 관리';
  }

  @override
  String get ingRename => '이름 수정';

  @override
  String get ingRemove => '항목 삭제';

  @override
  String get ingRenamed => '식재료 이름을 수정하고 저장했어요.';

  @override
  String get ingRenameTitle => '식재료 이름 수정';

  @override
  String get ingNameLabel => '식재료 이름';

  @override
  String get commonSaving => '저장 중…';

  @override
  String get commonSave => '저장';

  @override
  String surveyAgeInvalid(int max) {
    return '0~$max 사이의 정수를 입력해 주세요.';
  }

  @override
  String get surveyBudgetInvalid => '예산을 0 이상의 정수로 입력해 주세요.';

  @override
  String get surveyNeedAnswer => '한 가지 이상 응답해 주세요.';

  @override
  String get surveyCleared => '저장한 설문을 지웠어요.';

  @override
  String get surveySaved => '추천 설문을 저장했어요.';

  @override
  String get surveyClearTitle => '저장한 설문을 지울까요?';

  @override
  String get surveyClearBody => '나중에 마이페이지에서 다시 작성할 수 있어요.';

  @override
  String get commonClear => '지우기';

  @override
  String get surveySaveError => '설문을 저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get surveyTitle => '추천 설문';

  @override
  String get surveySave => '설문 저장';

  @override
  String get surveyIntro => '원하는 항목에만 답해 주세요. 저장한 답변은 메뉴 추천을 요청할 때 사용돼요.';

  @override
  String get surveyRequiredIntro =>
      '메뉴 추천에 쓰여서 처음 한 번은 꼭 저장해야 해요. 한 가지 이상 답한 뒤 저장해 주세요.';

  @override
  String get surveyBasics => '기본 정보';

  @override
  String get surveyAge => '만 나이';

  @override
  String get surveyAgeHint => '예: 22';

  @override
  String get surveyAgeSuffix => '세';

  @override
  String get surveyGender => '성별';

  @override
  String get surveyCuisines => '선호하는 음식 종류';

  @override
  String get surveyMultiSelect => '여러 개 선택할 수 있어요.';

  @override
  String get surveyFavorites => '평소에 좋아하는 음식';

  @override
  String get surveyFavoritesHint => '예: 제육볶음, 돈가스, 마라탕';

  @override
  String get surveyFavoritesHelper => '메뉴 이름을 쉼표로 구분해 주세요.';

  @override
  String get surveyAdventure => '음식 모험 성향';

  @override
  String get surveyAdventureDesc => '1점은 대중적인 메뉴, 10점은 특이한 재료나 의외의 조합도 좋아해요.';

  @override
  String get surveyBudgetSection => '예산과 조리';

  @override
  String get surveyBudget => '일주일 장보기 예산';

  @override
  String get surveyHomeMeals => '평소 집에서 해 먹는 끼니 (여러 개 선택)';

  @override
  String get surveyBudgetHint => '예: 30000';

  @override
  String get surveyBudgetSuffix => '원';

  @override
  String get surveyBudgetHelper =>
      '이번 주 장 보는 데 쓸 대략적인 금액이에요. 일주일 식단을 짤 때 참고해요.';

  @override
  String get surveySkill => '요리 능력';

  @override
  String get surveySkillDesc => '1점은 간단한 조리도 어려워요. 10점은 복잡한 요리도 혼자 할 수 있어요.';

  @override
  String get surveyHealthSection => '건강과 식이 조건';

  @override
  String get surveyGoalsHelp => '식사에서 신경 쓰는 부분을 골라 주세요.';

  @override
  String get surveyAllergens => '알레르기 재료';

  @override
  String get surveyAllergensHint => '예: 땅콩, 새우';

  @override
  String get surveyListHelper => '여러 재료는 쉼표로 구분해 주세요.';

  @override
  String get surveyAvoid => '피하고 싶은 재료';

  @override
  String get surveyAvoidHint => '예: 고수, 가지';

  @override
  String get surveyHealthNote => '건강 관련 메모';

  @override
  String get surveyHealthNoteHint => '예: 매운 음식은 속이 불편해요.';

  @override
  String get surveyHealthNoteHelper => '추천에 반영할 식사 조건만 적어 주세요.';

  @override
  String get surveyClear => '설문 지우기';

  @override
  String get surveyNoAnswer => '응답 안 함';

  @override
  String surveyScore(int score) {
    return '$score점';
  }

  @override
  String get settingsTitle => '설정';

  @override
  String get myLoadError => '마이페이지를 불러오지 못했어요.';

  @override
  String get myStatSaved => '즐겨찾기한 글';

  @override
  String get myStatWritten => '내가 쓴 글';

  @override
  String get myAccount => '계정';

  @override
  String get myPreferences => '취향';

  @override
  String get myAllergies => '알레르기';

  @override
  String get myCookingLevel => '요리 실력';

  @override
  String get myStatCooked => '요리한 메뉴';

  @override
  String get myRecommendSection => '맞춤 메뉴 추천';

  @override
  String get profileEdit => '프로필 수정';

  @override
  String get myStatNotLinked => '기록 연동 전';

  @override
  String get mySurveyEditDesc => '저장한 음식 취향과 식이 조건을 수정할 수 있어요.';

  @override
  String get mySurveyStartDesc => '나이, 선호 음식과 식이 조건을 메뉴 추천에 반영해요.';

  @override
  String get mySurveyEdit => '설문 수정';

  @override
  String get mySurveyStart => '설문 시작';

  @override
  String get myRecommendInfo => '추천에 쓰이는 정보';

  @override
  String get myAnswersDesc => '저장한 답변을 확인할 수 있어요.';

  @override
  String get myAnswersEmptyDesc => '설문을 저장하면 여기에 답변이 표시돼요.';

  @override
  String myAgeValue(String value) {
    return '$value세';
  }

  @override
  String myBudgetValue(String value) {
    return '$value원';
  }

  @override
  String myScoreValue(String value) {
    return '$value점 / 10점';
  }

  @override
  String get myAnswersNone => '아직 저장한 답변이 없어요. 추천 설문에서 취향과 식이 조건을 알려 주세요.';

  @override
  String get profilePhotoError => '이 사진을 열 수 없어요. 다른 사진을 선택해 주세요.';

  @override
  String get profileSaved => '프로필을 저장했어요.';

  @override
  String get profileSaveError => '프로필을 저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get profileSave => '프로필 저장';

  @override
  String get profilePhoto => '프로필 사진';

  @override
  String get commonLoading => '불러오는 중…';

  @override
  String get profilePickPhoto => '사진 선택';

  @override
  String get profileRemovePhoto => '사진 제거';

  @override
  String get profileBio => '한 줄 소개 (선택)';

  @override
  String get recLoadFirst => '저장된 정보를 불러와 주세요.';

  @override
  String get recNeedSurvey => '먼저 취향 설문을 저장해 주세요.';

  @override
  String get recNeedIngredient => '사용할 수 있는 재료를 하나 이상 등록해 주세요.';

  @override
  String get recContextError => '저장된 재료와 설문을 불러오지 못했어요. 저장 형식과 연결 상태를 확인해 주세요.';

  @override
  String get recNoteTooLong => '추가 요청은 500자 이내로 입력해 주세요.';

  @override
  String get recFailed => '추천을 완료하지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get recErrSlow => '추천이 예상보다 오래 걸리고 있어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get recErrNetwork => '서버에 연결할 수 없어요. 네트워크와 서버 실행 상태를 확인해 주세요.';

  @override
  String get recErrUnreadable => '추천 내용을 확인하지 못했어요. 다시 추천받아 주세요.';

  @override
  String get recErrFormat => '추천 응답 형식이 올바르지 않아요. 다시 추천받아 주세요.';

  @override
  String get recErrAi => 'AI가 올바른 추천 내용을 보내지 못했어요. 다시 시도해 주세요.';

  @override
  String get recErrConfig => '서버의 API 키와 모델 설정이 필요해요.';

  @override
  String get recErrAuth => '접근 권한을 확인해 주세요. 로그인 또는 서버 인증 설정이 필요해요.';

  @override
  String get recErrQuota => 'AI 이용 한도가 부족해요. 서버의 API 잔액을 확인해 주세요.';

  @override
  String get recErrRate => '지금 사용하는 사람이 많아요. 잠시 후 다시 시도해 주세요.';

  @override
  String get recErrRequest => '요청 조건 또는 API 설정을 확인해 주세요.';

  @override
  String get recErrAiTimeout => 'AI 서버의 응답 시간이 초과됐어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get recErrServer => '추천 서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get demoErrNetwork => '데모: 네트워크 연결이 끊겼어요. 다시 시도해 주세요.';

  @override
  String get demoErrTimeout => '데모: 응답 대기 시간이 초과됐어요.';

  @override
  String get demoErrFormat => '데모: AI 응답 형식이 올바르지 않아요.';

  @override
  String get demoEggRiceTitle => '포근한 달걀 볶음밥';

  @override
  String get demoEggRiceSummary => '달걀과 밥으로 만드는 든든한 한 그릇';

  @override
  String get demoEggRiceReason => '밥과 달걀로 팬 하나에 쉽게 만들 수 있어요.';

  @override
  String qtyCount(String n) {
    return '$n개';
  }

  @override
  String qtyBowls(String n) {
    return '$n공기';
  }

  @override
  String qtyTbsp(String n) {
    return '$n큰술';
  }

  @override
  String qtyBlock(String n) {
    return '$n모';
  }

  @override
  String get qtyToTaste => '취향에 맞게 조금';

  @override
  String get qtyPinch => '조금';

  @override
  String get demoEggRiceStep1 => '양파를 잘게 썰고 달걀을 그릇에 풀어 주세요.';

  @override
  String get demoEggRiceStep2 => '팬에 식용유를 두르고 중불에서 양파가 투명해질 때까지 볶아요.';

  @override
  String get demoEggRiceStep3 => '달걀을 넣고 저어 익힌 다음 밥을 넣어 고루 볶아요.';

  @override
  String get demoEggRiceStep4 => '달걀과 밥을 충분히 익히고 소금으로 간을 맞춰 주세요.';

  @override
  String get demoEggRiceTip1 => '남은 밥은 보관 상태를 먼저 확인해 주세요.';

  @override
  String get demoEggRiceTip2 => '밥이 뭉쳤다면 주걱으로 가볍게 눌러 풀어 주세요.';

  @override
  String get demoTofuTitle => '노릇노릇 두부구이';

  @override
  String get demoTofuSummary => '겉은 바삭하고 속은 부드러운 간단 요리';

  @override
  String get demoTofuReason => '보유한 두부를 사용하고 조리 과정이 단순해 초보자에게 좋아요.';

  @override
  String get demoTofuStep1 => '두부를 도톰하게 썰고 키친타월로 물기를 닦아요.';

  @override
  String get demoTofuStep2 => '팬에 기름을 두르고 중불로 달궈 주세요.';

  @override
  String get demoTofuStep3 => '두부 양면을 노릇하게 익혀요. 기름이 튀지 않도록 조심해 주세요.';

  @override
  String get demoTofuStep4 => '소금을 조금 뿌리고 따뜻할 때 드세요.';

  @override
  String get demoTofuTip1 => '물기를 닦으면 기름이 덜 튀어요.';

  @override
  String get demoTofuTip2 => '두부가 팬에서 잘 떨어질 때 뒤집어 주세요.';

  @override
  String get demoBowlTitle => '부드러운 양파 달걀덮밥';

  @override
  String get demoBowlSummary => '달큰한 양파와 촉촉한 달걀의 조합';

  @override
  String get demoBowlReason => '밥, 양파, 달걀을 활용해 별다른 조리 기술 없이 만들 수 있어요.';

  @override
  String get demoBowlStep1 => '양파를 얇게 썰고 달걀을 풀어요.';

  @override
  String get demoBowlStep2 => '작은 팬에 물과 양파를 넣고 양파가 부드러워질 때까지 끓여요.';

  @override
  String get demoBowlStep3 => '달걀을 고루 붓고 뚜껑을 덮어 완전히 익혀요.';

  @override
  String get demoBowlStep4 => '소금으로 간을 맞춘 후 따뜻한 밥 위에 올려 주세요.';

  @override
  String get demoBowlTip1 => '달걀은 흐르는 부분이 없도록 익혀 주세요.';

  @override
  String get recipeDetailTitle => '오늘의 레시피';

  @override
  String recipeMeta(int minutes, int servings, String difficulty) {
    return '$minutes분 · $servings인분 · $difficulty';
  }

  @override
  String get recipeIngredients => '준비할 재료';

  @override
  String get recipeNeedToBuy => '추가 준비';

  @override
  String get recipeOwnedCheckQty => '보유 재료 · 수량 확인';

  @override
  String get recipeSteps => '차근차근 조리하기';

  @override
  String recipeProgress(int done, int total) {
    return '$done / $total 단계 완료';
  }

  @override
  String get recipeDone => '완성! 맛있게 드세요.';

  @override
  String get recipeTips => '알아두면 좋아요';

  @override
  String get recipeAllergyWarning =>
      'AI 추천은 알레르기 안전성을 보장하지 않아요. 원재료·소스 성분과 실제 보관 상태를 확인한 뒤 조리해 주세요.';

  @override
  String get recTitle => '오늘의 한 끼';

  @override
  String get recManageContext => '재료·설문 관리';

  @override
  String get recHeroTitle => '냉장고 속 재료로,\n오늘은 뭘 먹을까요?';

  @override
  String get recHeroBody => '내 재료와 취향에 맞는 한 끼를 찾아보세요.';

  @override
  String get recCheckSaved => '저장 정보를 확인해 주세요';

  @override
  String get recNoteLabel => '오늘의 추가 요청';

  @override
  String get recNoteHint => '예: 설거지가 적고 담백한 음식이 좋아요';

  @override
  String get recPrivacy => '추천을 누르면 재료와 설문 응답이 팀 서버와 AI 제공자에게 전송돼요.';

  @override
  String get recPreparing => '추천을 준비하고 있어요';

  @override
  String get recAsk => '내 재료로 추천받기';

  @override
  String get recDemoBadge => '데모 모드 · 실제 AI 호출 없음';

  @override
  String get recDemoMenu => '데모 상태 테스트';

  @override
  String get recDemoChanged => '데모 상태를 바꿨어요. 추천받기를 눌러 확인하세요.';

  @override
  String get recDemoSuccess => '정상 추천';

  @override
  String get recDemoEmpty => '추천 결과 없음';

  @override
  String get recDemoNetwork => '네트워크 실패';

  @override
  String get recDemoTimeout => '시간 초과';

  @override
  String get recDemoMalformed => '응답 형식 오류';

  @override
  String recFridge(int count) {
    return '내 냉장고 · $count가지';
  }

  @override
  String get recManage => '관리';

  @override
  String get recNoIngredients => '저장된 재료가 없어요. 재료 관리에서 추가해 주세요.';

  @override
  String get recNoSurvey => '아직 저장된 설문이 없어요.';

  @override
  String recAllergies(String list) {
    return '알레르기: $list';
  }

  @override
  String get recNone => '등록 없음';

  @override
  String recDislikes(String list) {
    return '피할 재료: $list';
  }

  @override
  String get recTimeQuestion => '얼마나 여유가 있나요?';

  @override
  String recMinutes(int minutes) {
    return '$minutes분';
  }

  @override
  String get recServingsQuestion => '몇 명이 먹나요?';

  @override
  String get recFewer => '인원 줄이기';

  @override
  String get recMore => '인원 늘리기';

  @override
  String recServings(int count) {
    return '$count인분';
  }

  @override
  String get recLoadingTitle => '재료와 취향을 살펴보고 있어요';

  @override
  String get recLoadingBody => '조건에 맞는 메뉴와 조리 순서를 준비해요.\n잠시만 기다려 주세요.';

  @override
  String get recErrorTitle => '추천을 잠시 쉬고 있어요';

  @override
  String get recEmptyTitle => '조건에 맞는 메뉴가 없어요';

  @override
  String get recEmptyBody =>
      '조리 시간을 늘리거나 다른 재료를 추가해 보세요.\n알레르기와 식단 제한은 그대로 유지해 주세요.';

  @override
  String recResultsTitle(int count) {
    return '오늘의 추천 $count';
  }

  @override
  String get recMissingNote => '부족한 재료는 따로 표시했어요.';

  @override
  String get recAnother => '다른 메뉴 보기';

  @override
  String recMissing(String list) {
    return '추가 준비: $list';
  }

  @override
  String get recAllOwned => '모든 재료를 보유하고 있어요 · 수량 확인 필요';

  @override
  String get recViewRecipe => '레시피 보기 →';

  @override
  String get demoStorageError => '앱 저장소를 열지 못했어요.';

  @override
  String get demoConfigError =>
      'APP_MODE와 API_BASE_URL을 확인해 주세요. 배포 앱에는 HTTPS 서버 주소가 필요해요.';

  @override
  String get ctxSaveError => '저장하지 못했어요. 다시 시도해 주세요.';

  @override
  String get ctxBadge => '팀 연동용 입력 화면';

  @override
  String get ctxHeading => '저장한 정보로 추천해요';

  @override
  String get ctxIngredientName => '재료명';

  @override
  String get ctxRemoveIngredient => '재료 삭제';

  @override
  String get ctxQuantity => '보유량 (예: 2개, 200g)';

  @override
  String get ctxAddIngredient => '재료 추가';

  @override
  String get ctxPreferences => '나의 취향';

  @override
  String get ctxAllergies => '알레르기';

  @override
  String get ctxAllergiesHint => '예: 달걀, 땅콩 (쉼표로 구분)';

  @override
  String get ctxAvoidHint => '예: 고수, 버섯';

  @override
  String get ctxCuisines => '선호하는 요리';

  @override
  String get ctxCuisinesHint => '예: 한식, 양식';

  @override
  String get ctxDiet => '식단';

  @override
  String get ctxSpice => '매운맛';

  @override
  String get ctxSkill => '요리 경험';

  @override
  String get ctxDefaultMinutes => '기본 조리 시간';

  @override
  String get ctxDefaultServings => '기본 인분';

  @override
  String get ctxSaveAndBack => '저장하고 추천으로 돌아가기';

  @override
  String get ctxRequired => '입력해 주세요.';

  @override
  String get settingsAccount => '계정';

  @override
  String settingsSignedInAs(String name) {
    return '$name님으로 로그인 중';
  }

  @override
  String get settingsLogoutConfirmTitle => '로그아웃할까요?';

  @override
  String get settingsLogoutConfirmBody =>
      '다시 로그인하면 이어서 쓸 수 있어요. 이 기기에 저장한 식재료와 설문은 지워지지 않아요.';

  @override
  String get settingsLoggingOut => '로그아웃하고 있어요…';

  @override
  String get fieldComment => '댓글';

  @override
  String get postImageTooLarge => '사진은 5MB까지 올릴 수 있어요.';

  @override
  String get postImageUnsupported => 'JPG, PNG, WEBP 사진만 올릴 수 있어요.';

  @override
  String get errCommentDeleteDenied => '내 댓글만 지울 수 있어요.';

  @override
  String get editorAddPhoto => '사진 추가';

  @override
  String get editorChangePhoto => '사진 바꾸기';

  @override
  String get editorRemovePhoto => '사진 빼기';

  @override
  String get editorPhotoOptional => '사진 (선택)';

  @override
  String get editorPhotoError => '사진을 불러오지 못했어요. 다른 사진을 골라 주세요.';

  @override
  String get postPhoto => '글 사진';

  @override
  String get postLike => '좋아요';

  @override
  String postLikeCount(int count) {
    return '좋아요 $count';
  }

  @override
  String get postBookmarkAdd => '즐겨찾기';

  @override
  String get postBookmarkRemove => '즐겨찾기 해제';

  @override
  String get postBookmarked => '즐겨찾기에 담았어요.';

  @override
  String get postUnbookmarked => '즐겨찾기에서 뺐어요.';

  @override
  String commentsTitle(int count) {
    return '댓글 $count';
  }

  @override
  String get commentHint => '댓글을 남겨 보세요';

  @override
  String get commentSend => '등록';

  @override
  String get commentEmpty => '아직 댓글이 없어요. 첫 댓글을 남겨 보세요.';

  @override
  String get commentDeleteTitle => '댓글을 지울까요?';

  @override
  String get commentDeleteBody => '지운 댓글은 되돌릴 수 없어요.';

  @override
  String get commentLoadError => '댓글을 불러오지 못했어요.';

  @override
  String get savedPostsTitle => '즐겨찾기한 글';

  @override
  String get savedPostsEmpty => '아직 즐겨찾기한 글이 없어요.\n커뮤니티 글에서 책갈피를 눌러 담아 보세요.';

  @override
  String get errImageUpload => '사진을 올리지 못했어요. 잠시 후 다시 시도해 주세요.';

  @override
  String get errSessionExpired => '로그인이 만료됐어요. 다시 로그인해 주세요.';

  @override
  String get errPostGone => '글이 삭제되어 반영할 수 없어요. 목록을 새로 불러와 주세요.';

  @override
  String get ingCategorySeasoning => '조미료·양념';

  @override
  String get ingCategoryVegetable => '채소';

  @override
  String get ingCategoryFruit => '과일';

  @override
  String get ingCategoryMeat => '고기';

  @override
  String get ingCategorySeafood => '해산물';

  @override
  String get ingCategoryEggDairy => '달걀·유제품';

  @override
  String get ingCategoryGrainNoodle => '밥·면·빵';

  @override
  String get ingCategoryProcessed => '가공식품';

  @override
  String get ingCategoryOther => '기타';

  @override
  String get ingChangeCategory => '분류 바꾸기';

  @override
  String ingCategoryTitle(String name) {
    return '$name 분류';
  }

  @override
  String ingCategoryAuto(String category) {
    return '자동 ($category)';
  }

  @override
  String get ingCategoryChanged => '분류를 바꾸고 저장했어요.';

  @override
  String get fieldLoginId => '아이디';

  @override
  String get authLoginIdHint => '영어 소문자·숫자·_ 4~20자 (이메일도 돼요)';

  @override
  String get validateIdRequired => '아이디를 입력해 주세요.';

  @override
  String get validateIdInvalid => '아이디는 영어 소문자, 숫자, _로 4~20자여야 해요.';

  @override
  String get authIdTaken => '이미 사용 중인 아이디예요. 다른 아이디를 입력해 주세요.';

  @override
  String get authIdNeedsNoConfirm =>
      '아이디로 가입하려면 서버에서 이메일 확인을 꺼야 해요. 팀(관리자)에게 알려 주세요.';

  @override
  String get authRememberId => '아이디 기억하기';

  @override
  String get authPasswordNoRecovery =>
      '비밀번호는 잊으면 찾을 수 없어요. 잊었다면 새 아이디로 가입해 주세요.';

  @override
  String get planModeOneMeal => '오늘 한 끼';

  @override
  String get planModeWeek => '이번 주 식단';

  @override
  String get planDaysTitle => '이번 주 며칠 해 먹나요?';

  @override
  String planDaysValue(int days) {
    return '$days일';
  }

  @override
  String planMealsThisWeek(int meals) {
    return '이번 주 집밥 $meals끼';
  }

  @override
  String planBudget(String amount) {
    return '이번 주 장보기 예산: $amount원 (참고용)';
  }

  @override
  String get planMainsTitle => '이번 주에 살 메인 재료를 골라 주세요';

  @override
  String get planMainsHelp =>
      '고른 재료로 요리를 추천해요. 양파·대파 같은 부재료는 요리를 고른 뒤 장보기에 더해져요.';

  @override
  String get planInFridge => '냉장고에 있어요';

  @override
  String get planCustomHint => '목록에 없는 메인 재료';

  @override
  String get planAdd => '추가';

  @override
  String get planRequest => '요리 추천받기';

  @override
  String get planRequesting => '이번 주 식단을 짜고 있어요';

  @override
  String get planChooseTitle => '만들 요리를 골라 주세요';

  @override
  String planSummary(int dishes, int meals) {
    return '고른 요리 $dishes개 · 이번 주 집밥 $meals끼';
  }

  @override
  String planToBuy(String items) {
    return '살 재료: $items';
  }

  @override
  String get planNothingToBuy => '살 재료 없음';

  @override
  String get planDemoNote => '예시 식단이에요 (데모 모드)';

  @override
  String get planReselect => '재료 다시 고르기';

  @override
  String get planGroupMeat => '고기';

  @override
  String get planGroupSeafood => '해산물';

  @override
  String get planGroupEggBean => '달걀·콩';

  @override
  String get planGroupConvenience => '간편';

  @override
  String get planGroupNoodle => '면·떡';

  @override
  String get planGroupVegetable => '채소';

  @override
  String get planEmpty => '추천할 요리가 없어요. 메인 재료를 바꿔 다시 시도해 주세요.';

  @override
  String recRetryIn(int seconds) {
    return '$seconds초 후 다시 시도';
  }

  @override
  String get planShoppingOpen => '장보기 목록 보기';

  @override
  String get planShoppingTitle => '장보기 목록';

  @override
  String get planShoppingHelp => '장 보고 와서 실제로 산 것을 체크한 뒤 [냉장고에 넣기]를 눌러 주세요.';

  @override
  String get planAtHome => '집에 있어요';

  @override
  String get planAtHomeSection => '집에 있다고 뺀 재료';

  @override
  String get planUndo => '되돌리기';

  @override
  String planStaplesNote(String items) {
    return '기본 양념($items)은 집에 있다고 보고 뺐어요.';
  }

  @override
  String get planCustomBoughtHint => '목록에 없지만 산 재료';

  @override
  String planPutInFridge(int count) {
    return '냉장고에 넣기 ($count)';
  }

  @override
  String planPutDone(int added, int checked) {
    return '냉장고에 $added개를 넣고 $checked개를 체크했어요.';
  }

  @override
  String get planBackToDishes => '요리 다시 고르기';

  @override
  String get planShoppingEmpty => '살 재료가 없어요. 냉장고에 있는 재료로 만들 수 있어요.';

  @override
  String get planRecipe => '조리법 보기';

  @override
  String get planRecipeNone => '이 요리의 조리법을 만들지 못했어요. 다른 요리를 골라 주세요.';

  @override
  String get cookedButton => '오늘 이걸로 만들었어요';

  @override
  String get cookedDone => '내가 만든 요리에 저장했어요';

  @override
  String get cookedSaveError => '저장하지 못했어요. 다시 눌러 주세요.';

  @override
  String get cookedListTitle => '내가 만든 요리';

  @override
  String get cookedSearchHint => '요리 이름으로 찾기';

  @override
  String get cookedEmpty => '아직 기록한 요리가 없어요. 레시피 아래 [오늘 이걸로 만들었어요]를 눌러 보세요.';

  @override
  String get cookedNoMatch => '찾는 요리가 없어요.';

  @override
  String cookedOn(String date) {
    return '$date에 만들었어요';
  }

  @override
  String shareTitle(String title) {
    return '오늘 만든 요리: $title';
  }

  @override
  String get shareAsk => '커뮤니티에 공유해 볼까요?';

  @override
  String get shareAskBody => '제목·재료·만드는 법을 채워 둘게요. 사진은 글쓰기 화면에서 고를 수 있어요.';

  @override
  String get shareYes => '공유하기';

  @override
  String get shareLater => '나중에';

  @override
  String get shareIngredients => '[재료]';

  @override
  String get shareSteps => '[만드는 법]';

  @override
  String get cookedShared => '커뮤니티에 올렸어요';
}
