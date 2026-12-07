import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_en.dart';
import 'app_localizations_ko.dart';

// ignore_for_file: type=lint

/// Callers can lookup localized strings with an instance of AppLocalizations
/// returned by `AppLocalizations.of(context)`.
///
/// Applications need to include `AppLocalizations.delegate()` in their app's
/// `localizationDelegates` list, and the locales they support in the app's
/// `supportedLocales` list. For example:
///
/// ```dart
/// import 'l10n/app_localizations.dart';
///
/// return MaterialApp(
///   localizationsDelegates: AppLocalizations.localizationsDelegates,
///   supportedLocales: AppLocalizations.supportedLocales,
///   home: MyApplicationHome(),
/// );
/// ```
///
/// ## Update pubspec.yaml
///
/// Please make sure to update your pubspec.yaml to include the following
/// packages:
///
/// ```yaml
/// dependencies:
///   # Internationalization support.
///   flutter_localizations:
///     sdk: flutter
///   intl: any # Use the pinned version from flutter_localizations
///
///   # Rest of dependencies
/// ```
///
/// ## iOS Applications
///
/// iOS applications define key application metadata, including supported
/// locales, in an Info.plist file that is built into the application bundle.
/// To configure the locales supported by your app, you’ll need to edit this
/// file.
///
/// First, open your project’s ios/Runner.xcworkspace Xcode workspace file.
/// Then, in the Project Navigator, open the Info.plist file under the Runner
/// project’s Runner folder.
///
/// Next, select the Information Property List item, select Add Item from the
/// Editor menu, then select Localizations from the pop-up menu.
///
/// Select and expand the newly-created Localizations item then, for each
/// locale your application supports, add a new item and select the locale
/// you wish to add from the pop-up menu in the Value field. This list should
/// be consistent with the languages listed in the AppLocalizations.supportedLocales
/// property.
abstract class AppLocalizations {
  AppLocalizations(String locale)
    : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate =
      _AppLocalizationsDelegate();

  /// A list of this localizations delegate along with the default localizations
  /// delegates.
  ///
  /// Returns a list of localizations delegates containing this delegate along with
  /// GlobalMaterialLocalizations.delegate, GlobalCupertinoLocalizations.delegate,
  /// and GlobalWidgetsLocalizations.delegate.
  ///
  /// Additional delegates can be added by appending to this list in
  /// MaterialApp. This list does not have to be used at all if a custom list
  /// of delegates is preferred or required.
  static const List<LocalizationsDelegate<dynamic>> localizationsDelegates =
      <LocalizationsDelegate<dynamic>>[
        delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
      ];

  /// A list of this localizations delegate's supported locales.
  static const List<Locale> supportedLocales = <Locale>[
    Locale('en'),
    Locale('ko'),
  ];

  /// No description provided for @appTitle.
  ///
  /// In ko, this message translates to:
  /// **'FreshPlate'**
  String get appTitle;

  /// No description provided for @settingsLanguage.
  ///
  /// In ko, this message translates to:
  /// **'언어'**
  String get settingsLanguage;

  /// No description provided for @validateEmailRequired.
  ///
  /// In ko, this message translates to:
  /// **'이메일을 입력해 주세요.'**
  String get validateEmailRequired;

  /// No description provided for @validateEmailInvalid.
  ///
  /// In ko, this message translates to:
  /// **'올바른 이메일 주소를 입력해 주세요.'**
  String get validateEmailInvalid;

  /// No description provided for @validatePasswordRequired.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호를 입력해 주세요.'**
  String get validatePasswordRequired;

  /// No description provided for @validatePasswordShort.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 8자 이상 입력해 주세요.'**
  String get validatePasswordShort;

  /// No description provided for @validateRequired.
  ///
  /// In ko, this message translates to:
  /// **'{label}을 입력해 주세요.'**
  String validateRequired(String label);

  /// No description provided for @validateTooLong.
  ///
  /// In ko, this message translates to:
  /// **'{label}은 {max}자 이내로 입력해 주세요.'**
  String validateTooLong(String label, int max);

  /// No description provided for @fieldTitle.
  ///
  /// In ko, this message translates to:
  /// **'제목'**
  String get fieldTitle;

  /// No description provided for @fieldBody.
  ///
  /// In ko, this message translates to:
  /// **'내용'**
  String get fieldBody;

  /// No description provided for @surveyGoals.
  ///
  /// In ko, this message translates to:
  /// **'식이 목표'**
  String get surveyGoals;

  /// No description provided for @bootOpening.
  ///
  /// In ko, this message translates to:
  /// **'부엌을 열고 있어요…'**
  String get bootOpening;

  /// No description provided for @bootOfflineTitle.
  ///
  /// In ko, this message translates to:
  /// **'지금은 연결할 수 없어요'**
  String get bootOfflineTitle;

  /// No description provided for @commonTryLater.
  ///
  /// In ko, this message translates to:
  /// **'잠시 후 다시 시도해 주세요.'**
  String get commonTryLater;

  /// No description provided for @commonRetry.
  ///
  /// In ko, this message translates to:
  /// **'다시 시도'**
  String get commonRetry;

  /// No description provided for @navIngredients.
  ///
  /// In ko, this message translates to:
  /// **'식재료'**
  String get navIngredients;

  /// No description provided for @navRecommend.
  ///
  /// In ko, this message translates to:
  /// **'메뉴 추천'**
  String get navRecommend;

  /// No description provided for @navCommunity.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티'**
  String get navCommunity;

  /// No description provided for @navMyPage.
  ///
  /// In ko, this message translates to:
  /// **'마이페이지'**
  String get navMyPage;

  /// No description provided for @authResent.
  ///
  /// In ko, this message translates to:
  /// **'인증 메일을 다시 보냈어요. 스팸함도 확인해 주세요.'**
  String get authResent;

  /// No description provided for @authTagline.
  ///
  /// In ko, this message translates to:
  /// **'재료에서 한 끼로, 한 끼에서 이야기로.'**
  String get authTagline;

  /// No description provided for @authSignupTitle.
  ///
  /// In ko, this message translates to:
  /// **'나만의 부엌을 열어요'**
  String get authSignupTitle;

  /// No description provided for @authLoginTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 한 끼를 시작해요'**
  String get authLoginTitle;

  /// No description provided for @authSignupSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'함께 요리할 이름과 계정을 알려 주세요.'**
  String get authSignupSubtitle;

  /// No description provided for @authLoginSubtitle.
  ///
  /// In ko, this message translates to:
  /// **'로그인하고 이웃들의 요리 이야기를 만나 보세요.'**
  String get authLoginSubtitle;

  /// No description provided for @fieldNickname.
  ///
  /// In ko, this message translates to:
  /// **'닉네임'**
  String get fieldNickname;

  /// No description provided for @fieldEmail.
  ///
  /// In ko, this message translates to:
  /// **'이메일'**
  String get fieldEmail;

  /// No description provided for @fieldPassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호'**
  String get fieldPassword;

  /// No description provided for @authPasswordHelper.
  ///
  /// In ko, this message translates to:
  /// **'8자 이상 입력해 주세요.'**
  String get authPasswordHelper;

  /// No description provided for @authShowPassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 보기'**
  String get authShowPassword;

  /// No description provided for @authHidePassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 숨기기'**
  String get authHidePassword;

  /// No description provided for @authPasswordMismatch.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 일치하지 않아요.'**
  String get authPasswordMismatch;

  /// No description provided for @fieldPasswordConfirm.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호 확인'**
  String get fieldPasswordConfirm;

  /// No description provided for @authSignup.
  ///
  /// In ko, this message translates to:
  /// **'회원가입'**
  String get authSignup;

  /// No description provided for @authLogin.
  ///
  /// In ko, this message translates to:
  /// **'로그인'**
  String get authLogin;

  /// No description provided for @authSwitchToLogin.
  ///
  /// In ko, this message translates to:
  /// **'이미 계정이 있나요? 로그인'**
  String get authSwitchToLogin;

  /// No description provided for @authSwitchToSignup.
  ///
  /// In ko, this message translates to:
  /// **'처음 오셨나요? 회원가입'**
  String get authSwitchToSignup;

  /// No description provided for @authNoAccount.
  ///
  /// In ko, this message translates to:
  /// **'아직 계정이 없나요?'**
  String get authNoAccount;

  /// No description provided for @authCreateAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정 만들기'**
  String get authCreateAccount;

  /// No description provided for @authCheckEmailTitle.
  ///
  /// In ko, this message translates to:
  /// **'인증 메일을 확인해 주세요'**
  String get authCheckEmailTitle;

  /// No description provided for @authCheckEmailBody.
  ///
  /// In ko, this message translates to:
  /// **'{email}\n\n받은 메일의 인증 링크를 눌러 주세요.\n이메일 확인을 마친 뒤 로그인할 수 있어요.'**
  String authCheckEmailBody(String email);

  /// No description provided for @authBackToLogin.
  ///
  /// In ko, this message translates to:
  /// **'로그인으로 돌아가기'**
  String get authBackToLogin;

  /// No description provided for @authSending.
  ///
  /// In ko, this message translates to:
  /// **'메일을 보내고 있어요…'**
  String get authSending;

  /// No description provided for @authResend.
  ///
  /// In ko, this message translates to:
  /// **'인증 메일 다시 받기'**
  String get authResend;

  /// No description provided for @authHeroBadge.
  ///
  /// In ko, this message translates to:
  /// **'작은 재료, 즐거운 한 끼'**
  String get authHeroBadge;

  /// No description provided for @authHeroTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 부엌에\n이야기를 더해요.'**
  String get authHeroTitle;

  /// No description provided for @authHeroBody.
  ///
  /// In ko, this message translates to:
  /// **'냉장고 속 재료로 만든 소소한 요리도,\n처음 성공한 한 접시도 함께 나눠 보세요.'**
  String get authHeroBody;

  /// No description provided for @errInvalidCredentials.
  ///
  /// In ko, this message translates to:
  /// **'아이디(또는 이메일)와 비밀번호를 확인해 주세요.'**
  String get errInvalidCredentials;

  /// No description provided for @errEmailNotConfirmed.
  ///
  /// In ko, this message translates to:
  /// **'받은 메일에서 이메일 인증을 완료해 주세요.'**
  String get errEmailNotConfirmed;

  /// No description provided for @errUserExists.
  ///
  /// In ko, this message translates to:
  /// **'이미 가입된 이메일이에요. 로그인해 주세요.'**
  String get errUserExists;

  /// No description provided for @errWeakPassword.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호가 너무 약해요. 더 긴 비밀번호를 사용해 주세요.'**
  String get errWeakPassword;

  /// No description provided for @errRateLimited.
  ///
  /// In ko, this message translates to:
  /// **'요청이 많아요. 잠시 후 다시 시도해 주세요.'**
  String get errRateLimited;

  /// No description provided for @errOtpExpired.
  ///
  /// In ko, this message translates to:
  /// **'인증 코드가 만료되었어요. 메일을 다시 받아 주세요.'**
  String get errOtpExpired;

  /// No description provided for @errSignupDisabled.
  ///
  /// In ko, this message translates to:
  /// **'현재 회원가입을 이용할 수 없어요. 잠시 후 다시 시도해 주세요.'**
  String get errSignupDisabled;

  /// No description provided for @errAuthFailed.
  ///
  /// In ko, this message translates to:
  /// **'인증을 완료하지 못했어요. 연결을 확인하고 다시 시도해 주세요.'**
  String get errAuthFailed;

  /// No description provided for @errNoPermission.
  ///
  /// In ko, this message translates to:
  /// **'접근 권한이 없어요. 다시 로그인해 주세요.'**
  String get errNoPermission;

  /// No description provided for @errPostNotFound.
  ///
  /// In ko, this message translates to:
  /// **'게시글이 없거나 변경할 권한이 없어요.'**
  String get errPostNotFound;

  /// No description provided for @errLength.
  ///
  /// In ko, this message translates to:
  /// **'입력한 내용의 길이를 확인해 주세요.'**
  String get errLength;

  /// No description provided for @errCommunityNotReady.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티를 준비 중이에요. 잠시 후 다시 시도해 주세요.'**
  String get errCommunityNotReady;

  /// No description provided for @errRequestFailed.
  ///
  /// In ko, this message translates to:
  /// **'요청을 완료하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get errRequestFailed;

  /// No description provided for @errTimeout.
  ///
  /// In ko, this message translates to:
  /// **'응답이 늦어지고 있어요. 연결을 확인한 뒤 다시 시도해 주세요.'**
  String get errTimeout;

  /// No description provided for @errConnection.
  ///
  /// In ko, this message translates to:
  /// **'연결을 확인하고 다시 시도해 주세요.'**
  String get errConnection;

  /// No description provided for @errLoginRequired.
  ///
  /// In ko, this message translates to:
  /// **'로그인 후 이용해 주세요.'**
  String get errLoginRequired;

  /// No description provided for @errInvalidRange.
  ///
  /// In ko, this message translates to:
  /// **'목록 범위가 올바르지 않아요.'**
  String get errInvalidRange;

  /// No description provided for @errPostDeleteDenied.
  ///
  /// In ko, this message translates to:
  /// **'게시글이 없거나 삭제할 권한이 없어요.'**
  String get errPostDeleteDenied;

  /// No description provided for @anonymousNeighbor.
  ///
  /// In ko, this message translates to:
  /// **'요리하는 이웃'**
  String get anonymousNeighbor;

  /// No description provided for @commonLogout.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃'**
  String get commonLogout;

  /// No description provided for @communityMine.
  ///
  /// In ko, this message translates to:
  /// **'내 이야기'**
  String get communityMine;

  /// No description provided for @communityGreeting.
  ///
  /// In ko, this message translates to:
  /// **'{name}님, 반가워요'**
  String communityGreeting(String name);

  /// No description provided for @communityTitle.
  ///
  /// In ko, this message translates to:
  /// **'우리의 부엌'**
  String get communityTitle;

  /// No description provided for @communityAllPosts.
  ///
  /// In ko, this message translates to:
  /// **'전체 글'**
  String get communityAllPosts;

  /// No description provided for @communityMyPosts.
  ///
  /// In ko, this message translates to:
  /// **'내 글'**
  String get communityMyPosts;

  /// No description provided for @communityColAuthor.
  ///
  /// In ko, this message translates to:
  /// **'작성자'**
  String get communityColAuthor;

  /// No description provided for @communityColDate.
  ///
  /// In ko, this message translates to:
  /// **'날짜'**
  String get communityColDate;

  /// No description provided for @communityNoMine.
  ///
  /// In ko, this message translates to:
  /// **'아직 내가 쓴 글이 없어요.'**
  String get communityNoMine;

  /// No description provided for @communitySubtitle.
  ///
  /// In ko, this message translates to:
  /// **'맛있었던 한 끼와 작은 요리 팁을 나눠 보세요.'**
  String get communitySubtitle;

  /// No description provided for @communityPromptTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘은 어떤 요리를 했나요?'**
  String get communityPromptTitle;

  /// No description provided for @communityPromptBody.
  ///
  /// In ko, this message translates to:
  /// **'대단하지 않아도 좋아요. 당신의 이야기를 기다려요.'**
  String get communityPromptBody;

  /// No description provided for @communityWrite.
  ///
  /// In ko, this message translates to:
  /// **'이야기 쓰기'**
  String get communityWrite;

  /// No description provided for @communityFeedTitle.
  ///
  /// In ko, this message translates to:
  /// **'이웃들의 요리 이야기'**
  String get communityFeedTitle;

  /// No description provided for @commonReload.
  ///
  /// In ko, this message translates to:
  /// **'다시 불러오기'**
  String get commonReload;

  /// No description provided for @communityEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'첫 이야기를 들려주세요'**
  String get communityEmptyTitle;

  /// No description provided for @communityEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'오늘 만든 요리로 이 부엌을 채워 주세요.'**
  String get communityEmptyBody;

  /// No description provided for @communityLoadMore.
  ///
  /// In ko, this message translates to:
  /// **'이야기 더 보기'**
  String get communityLoadMore;

  /// No description provided for @postDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'이야기를 삭제할까요?'**
  String get postDeleteTitle;

  /// No description provided for @postDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'삭제한 이야기는 되돌릴 수 없어요.'**
  String get postDeleteBody;

  /// No description provided for @commonCancel.
  ///
  /// In ko, this message translates to:
  /// **'취소'**
  String get commonCancel;

  /// No description provided for @postDeleteConfirm.
  ///
  /// In ko, this message translates to:
  /// **'삭제하기'**
  String get postDeleteConfirm;

  /// No description provided for @postDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'요리 이야기'**
  String get postDetailTitle;

  /// No description provided for @postMissing.
  ///
  /// In ko, this message translates to:
  /// **'게시글이 없거나 삭제되었어요.'**
  String get postMissing;

  /// No description provided for @postDetailBadge.
  ///
  /// In ko, this message translates to:
  /// **'이웃의 한 끼'**
  String get postDetailBadge;

  /// No description provided for @postEdited.
  ///
  /// In ko, this message translates to:
  /// **'수정됨'**
  String get postEdited;

  /// No description provided for @commonEdit.
  ///
  /// In ko, this message translates to:
  /// **'수정'**
  String get commonEdit;

  /// No description provided for @commonDeleting.
  ///
  /// In ko, this message translates to:
  /// **'삭제 중…'**
  String get commonDeleting;

  /// No description provided for @commonDelete.
  ///
  /// In ko, this message translates to:
  /// **'삭제'**
  String get commonDelete;

  /// No description provided for @editorDiscardTitle.
  ///
  /// In ko, this message translates to:
  /// **'작성을 그만둘까요?'**
  String get editorDiscardTitle;

  /// No description provided for @editorDiscardBody.
  ///
  /// In ko, this message translates to:
  /// **'아직 저장하지 않은 내용이 사라져요.'**
  String get editorDiscardBody;

  /// No description provided for @editorKeepWriting.
  ///
  /// In ko, this message translates to:
  /// **'계속 작성'**
  String get editorKeepWriting;

  /// No description provided for @editorLeave.
  ///
  /// In ko, this message translates to:
  /// **'나가기'**
  String get editorLeave;

  /// No description provided for @commonBack.
  ///
  /// In ko, this message translates to:
  /// **'뒤로'**
  String get commonBack;

  /// No description provided for @editorEditTitle.
  ///
  /// In ko, this message translates to:
  /// **'이야기 수정'**
  String get editorEditTitle;

  /// No description provided for @editorHeading.
  ///
  /// In ko, this message translates to:
  /// **'당신의 부엌 이야기를 들려주세요.'**
  String get editorHeading;

  /// No description provided for @editorSubheading.
  ///
  /// In ko, this message translates to:
  /// **'맛있게 먹은 한 끼, 나누고 싶은 팁 모두 좋아요.'**
  String get editorSubheading;

  /// No description provided for @editorTitleHint.
  ///
  /// In ko, this message translates to:
  /// **'어떤 이야기를 나눌까요?'**
  String get editorTitleHint;

  /// No description provided for @editorBodyHint.
  ///
  /// In ko, this message translates to:
  /// **'재료나 만드는 방법, 먹어 본 느낌을 자유롭게 적어 주세요.'**
  String get editorBodyHint;

  /// No description provided for @editorSaving.
  ///
  /// In ko, this message translates to:
  /// **'저장하고 있어요…'**
  String get editorSaving;

  /// No description provided for @editorPublish.
  ///
  /// In ko, this message translates to:
  /// **'이야기 올리기'**
  String get editorPublish;

  /// No description provided for @editorSaveEdit.
  ///
  /// In ko, this message translates to:
  /// **'수정 저장'**
  String get editorSaveEdit;

  /// No description provided for @ingLoadError.
  ///
  /// In ko, this message translates to:
  /// **'재료를 불러오지 못했어요. 저장된 데이터는 지우지 않았어요. 다시 시도해 주세요.'**
  String get ingLoadError;

  /// No description provided for @ingNameRequired.
  ///
  /// In ko, this message translates to:
  /// **'식재료 이름을 입력해 주세요.'**
  String get ingNameRequired;

  /// No description provided for @ingNameTooLong.
  ///
  /// In ko, this message translates to:
  /// **'식재료 이름은 50자 이내로 입력해 주세요.'**
  String get ingNameTooLong;

  /// No description provided for @ingDuplicate.
  ///
  /// In ko, this message translates to:
  /// **'이미 있는 식재료예요. 띄어쓰기만 다른 이름은 같은 재료로 봐요.'**
  String get ingDuplicate;

  /// No description provided for @ingNotReady.
  ///
  /// In ko, this message translates to:
  /// **'저장 준비 중이에요. 잠시 후 다시 시도해 주세요.'**
  String get ingNotReady;

  /// No description provided for @ingSaveError.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 바꾸기 전 상태를 유지했으니 다시 시도해 주세요.'**
  String get ingSaveError;

  /// No description provided for @ingNotFound.
  ///
  /// In ko, this message translates to:
  /// **'해당 식재료를 찾을 수 없어요.'**
  String get ingNotFound;

  /// No description provided for @ingAdded.
  ///
  /// In ko, this message translates to:
  /// **'식재료를 추가하고 저장했어요.'**
  String get ingAdded;

  /// No description provided for @ingDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'식재료를 삭제할까요?'**
  String get ingDeleteTitle;

  /// No description provided for @ingDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'“{name}” 항목과 체크 상태를 목록에서 삭제해요. 필요하면 다시 추가할 수 있어요.'**
  String ingDeleteBody(String name);

  /// No description provided for @ingDeleted.
  ///
  /// In ko, this message translates to:
  /// **'식재료를 삭제하고 저장했어요.'**
  String get ingDeleted;

  /// No description provided for @ingTitle.
  ///
  /// In ko, this message translates to:
  /// **'나의 식재료'**
  String get ingTitle;

  /// No description provided for @ingPreparing.
  ///
  /// In ko, this message translates to:
  /// **'저장 데이터를 준비하고 있어요.'**
  String get ingPreparing;

  /// No description provided for @ingHeading.
  ///
  /// In ko, this message translates to:
  /// **'가지고 있는 재료를 체크해 주세요.'**
  String get ingHeading;

  /// No description provided for @ingIntro.
  ///
  /// In ko, this message translates to:
  /// **'체크한 재료를 레시피 추천에 사용할 수 있어요.\n추가·수정·삭제와 체크 상태는 자동으로 저장돼요.'**
  String get ingIntro;

  /// No description provided for @ingInputLabel.
  ///
  /// In ko, this message translates to:
  /// **'식재료 직접 입력'**
  String get ingInputLabel;

  /// No description provided for @ingInputHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 양파, 감자 등을 한 번에 하나씩 입력해 주세요.'**
  String get ingInputHint;

  /// No description provided for @ingAdd.
  ///
  /// In ko, this message translates to:
  /// **'식재료 추가'**
  String get ingAdd;

  /// No description provided for @ingTotal.
  ///
  /// In ko, this message translates to:
  /// **'전체 {count}개'**
  String ingTotal(int count);

  /// No description provided for @ingOwned.
  ///
  /// In ko, this message translates to:
  /// **'보유 재료 {count}개'**
  String ingOwned(int count);

  /// No description provided for @ingSaving.
  ///
  /// In ko, this message translates to:
  /// **'저장 중이에요…'**
  String get ingSaving;

  /// No description provided for @ingSaved.
  ///
  /// In ko, this message translates to:
  /// **'기기에 저장됐어요.'**
  String get ingSaved;

  /// No description provided for @ingNoneChecked.
  ///
  /// In ko, this message translates to:
  /// **'체크한 재료가 없어요. 전체 목록에서 재료를 체크해 주세요.'**
  String get ingNoneChecked;

  /// No description provided for @ingEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 재료가 없어요. 위에서 식재료를 추가해 주세요.'**
  String get ingEmpty;

  /// No description provided for @ingSelectedTitle.
  ///
  /// In ko, this message translates to:
  /// **'고른 재료'**
  String get ingSelectedTitle;

  /// No description provided for @ingNoneSelected.
  ///
  /// In ko, this message translates to:
  /// **'고른 재료가 없어요.'**
  String get ingNoneSelected;

  /// No description provided for @ingSelectedCount.
  ///
  /// In ko, this message translates to:
  /// **'{count}개 선택'**
  String ingSelectedCount(int count);

  /// No description provided for @ingGetRecipes.
  ///
  /// In ko, this message translates to:
  /// **'메뉴 추천받기'**
  String get ingGetRecipes;

  /// No description provided for @ingCheckedNote.
  ///
  /// In ko, this message translates to:
  /// **'체크한 재료로 메뉴를 추천해요.'**
  String get ingCheckedNote;

  /// No description provided for @ingAutoSaveNote.
  ///
  /// In ko, this message translates to:
  /// **'바뀐 내용은 자동으로 저장돼요.'**
  String get ingAutoSaveNote;

  /// No description provided for @ingManage.
  ///
  /// In ko, this message translates to:
  /// **'{name} 관리'**
  String ingManage(String name);

  /// No description provided for @ingRename.
  ///
  /// In ko, this message translates to:
  /// **'이름 수정'**
  String get ingRename;

  /// No description provided for @ingRemove.
  ///
  /// In ko, this message translates to:
  /// **'항목 삭제'**
  String get ingRemove;

  /// No description provided for @ingRenamed.
  ///
  /// In ko, this message translates to:
  /// **'식재료 이름을 수정하고 저장했어요.'**
  String get ingRenamed;

  /// No description provided for @ingRenameTitle.
  ///
  /// In ko, this message translates to:
  /// **'식재료 이름 수정'**
  String get ingRenameTitle;

  /// No description provided for @ingNameLabel.
  ///
  /// In ko, this message translates to:
  /// **'식재료 이름'**
  String get ingNameLabel;

  /// No description provided for @commonSaving.
  ///
  /// In ko, this message translates to:
  /// **'저장 중…'**
  String get commonSaving;

  /// No description provided for @commonSave.
  ///
  /// In ko, this message translates to:
  /// **'저장'**
  String get commonSave;

  /// No description provided for @surveyAgeInvalid.
  ///
  /// In ko, this message translates to:
  /// **'0~{max} 사이의 정수를 입력해 주세요.'**
  String surveyAgeInvalid(int max);

  /// No description provided for @surveyBudgetInvalid.
  ///
  /// In ko, this message translates to:
  /// **'예산을 0 이상의 정수로 입력해 주세요.'**
  String get surveyBudgetInvalid;

  /// No description provided for @surveyNeedAnswer.
  ///
  /// In ko, this message translates to:
  /// **'한 가지 이상 응답해 주세요.'**
  String get surveyNeedAnswer;

  /// No description provided for @surveyCleared.
  ///
  /// In ko, this message translates to:
  /// **'저장한 설문을 지웠어요.'**
  String get surveyCleared;

  /// No description provided for @surveySaved.
  ///
  /// In ko, this message translates to:
  /// **'추천 설문을 저장했어요.'**
  String get surveySaved;

  /// No description provided for @surveyClearTitle.
  ///
  /// In ko, this message translates to:
  /// **'저장한 설문을 지울까요?'**
  String get surveyClearTitle;

  /// No description provided for @surveyClearBody.
  ///
  /// In ko, this message translates to:
  /// **'나중에 마이페이지에서 다시 작성할 수 있어요.'**
  String get surveyClearBody;

  /// No description provided for @commonClear.
  ///
  /// In ko, this message translates to:
  /// **'지우기'**
  String get commonClear;

  /// No description provided for @surveySaveError.
  ///
  /// In ko, this message translates to:
  /// **'설문을 저장하지 못했어요. 다시 시도해 주세요.'**
  String get surveySaveError;

  /// No description provided for @surveyTitle.
  ///
  /// In ko, this message translates to:
  /// **'추천 설문'**
  String get surveyTitle;

  /// No description provided for @surveySave.
  ///
  /// In ko, this message translates to:
  /// **'설문 저장'**
  String get surveySave;

  /// No description provided for @surveyIntro.
  ///
  /// In ko, this message translates to:
  /// **'원하는 항목에만 답해 주세요. 저장한 답변은 메뉴 추천을 요청할 때 사용돼요.'**
  String get surveyIntro;

  /// No description provided for @surveyRequiredIntro.
  ///
  /// In ko, this message translates to:
  /// **'메뉴 추천에 쓰여서 처음 한 번은 꼭 저장해야 해요. 한 가지 이상 답한 뒤 저장해 주세요.'**
  String get surveyRequiredIntro;

  /// No description provided for @surveyBasics.
  ///
  /// In ko, this message translates to:
  /// **'기본 정보'**
  String get surveyBasics;

  /// No description provided for @surveyAge.
  ///
  /// In ko, this message translates to:
  /// **'만 나이'**
  String get surveyAge;

  /// No description provided for @surveyAgeHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 22'**
  String get surveyAgeHint;

  /// No description provided for @surveyAgeSuffix.
  ///
  /// In ko, this message translates to:
  /// **'세'**
  String get surveyAgeSuffix;

  /// No description provided for @surveyGender.
  ///
  /// In ko, this message translates to:
  /// **'성별'**
  String get surveyGender;

  /// No description provided for @surveyCuisines.
  ///
  /// In ko, this message translates to:
  /// **'선호하는 음식 종류'**
  String get surveyCuisines;

  /// No description provided for @surveyMultiSelect.
  ///
  /// In ko, this message translates to:
  /// **'여러 개 선택할 수 있어요.'**
  String get surveyMultiSelect;

  /// No description provided for @surveyFavorites.
  ///
  /// In ko, this message translates to:
  /// **'평소에 좋아하는 음식'**
  String get surveyFavorites;

  /// No description provided for @surveyFavoritesHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 제육볶음, 돈가스, 마라탕'**
  String get surveyFavoritesHint;

  /// No description provided for @surveyFavoritesHelper.
  ///
  /// In ko, this message translates to:
  /// **'메뉴 이름을 쉼표로 구분해 주세요.'**
  String get surveyFavoritesHelper;

  /// No description provided for @surveyAdventure.
  ///
  /// In ko, this message translates to:
  /// **'음식 모험 성향'**
  String get surveyAdventure;

  /// No description provided for @surveyAdventureDesc.
  ///
  /// In ko, this message translates to:
  /// **'1점은 대중적인 메뉴, 10점은 특이한 재료나 의외의 조합도 좋아해요.'**
  String get surveyAdventureDesc;

  /// No description provided for @surveyBudgetSection.
  ///
  /// In ko, this message translates to:
  /// **'예산과 조리'**
  String get surveyBudgetSection;

  /// No description provided for @surveyBudget.
  ///
  /// In ko, this message translates to:
  /// **'일주일 장보기 예산'**
  String get surveyBudget;

  /// No description provided for @surveyHomeMeals.
  ///
  /// In ko, this message translates to:
  /// **'평소 집에서 해 먹는 끼니 (여러 개 선택)'**
  String get surveyHomeMeals;

  /// No description provided for @surveyBudgetHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 30000'**
  String get surveyBudgetHint;

  /// No description provided for @surveyBudgetSuffix.
  ///
  /// In ko, this message translates to:
  /// **'원'**
  String get surveyBudgetSuffix;

  /// No description provided for @surveyBudgetHelper.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 장 보는 데 쓸 대략적인 금액이에요. 일주일 식단을 짤 때 참고해요.'**
  String get surveyBudgetHelper;

  /// No description provided for @surveySkill.
  ///
  /// In ko, this message translates to:
  /// **'요리 능력'**
  String get surveySkill;

  /// No description provided for @surveySkillDesc.
  ///
  /// In ko, this message translates to:
  /// **'1점은 간단한 조리도 어려워요. 10점은 복잡한 요리도 혼자 할 수 있어요.'**
  String get surveySkillDesc;

  /// No description provided for @surveyHealthSection.
  ///
  /// In ko, this message translates to:
  /// **'건강과 식이 조건'**
  String get surveyHealthSection;

  /// No description provided for @surveyGoalsHelp.
  ///
  /// In ko, this message translates to:
  /// **'식사에서 신경 쓰는 부분을 골라 주세요.'**
  String get surveyGoalsHelp;

  /// No description provided for @surveyAllergens.
  ///
  /// In ko, this message translates to:
  /// **'알레르기 재료'**
  String get surveyAllergens;

  /// No description provided for @surveyAllergensHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 땅콩, 새우'**
  String get surveyAllergensHint;

  /// No description provided for @surveyListHelper.
  ///
  /// In ko, this message translates to:
  /// **'여러 재료는 쉼표로 구분해 주세요.'**
  String get surveyListHelper;

  /// No description provided for @surveyAvoid.
  ///
  /// In ko, this message translates to:
  /// **'피하고 싶은 재료'**
  String get surveyAvoid;

  /// No description provided for @surveyAvoidHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 고수, 가지'**
  String get surveyAvoidHint;

  /// No description provided for @surveyHealthNote.
  ///
  /// In ko, this message translates to:
  /// **'건강 관련 메모'**
  String get surveyHealthNote;

  /// No description provided for @surveyHealthNoteHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 매운 음식은 속이 불편해요.'**
  String get surveyHealthNoteHint;

  /// No description provided for @surveyHealthNoteHelper.
  ///
  /// In ko, this message translates to:
  /// **'추천에 반영할 식사 조건만 적어 주세요.'**
  String get surveyHealthNoteHelper;

  /// No description provided for @surveyClear.
  ///
  /// In ko, this message translates to:
  /// **'설문 지우기'**
  String get surveyClear;

  /// No description provided for @surveyNoAnswer.
  ///
  /// In ko, this message translates to:
  /// **'응답 안 함'**
  String get surveyNoAnswer;

  /// No description provided for @surveyScore.
  ///
  /// In ko, this message translates to:
  /// **'{score}점'**
  String surveyScore(int score);

  /// No description provided for @settingsTitle.
  ///
  /// In ko, this message translates to:
  /// **'설정'**
  String get settingsTitle;

  /// No description provided for @myLoadError.
  ///
  /// In ko, this message translates to:
  /// **'마이페이지를 불러오지 못했어요.'**
  String get myLoadError;

  /// No description provided for @myStatSaved.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기한 글'**
  String get myStatSaved;

  /// No description provided for @myStatWritten.
  ///
  /// In ko, this message translates to:
  /// **'내가 쓴 글'**
  String get myStatWritten;

  /// No description provided for @myAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정'**
  String get myAccount;

  /// No description provided for @myPreferences.
  ///
  /// In ko, this message translates to:
  /// **'취향'**
  String get myPreferences;

  /// No description provided for @myAllergies.
  ///
  /// In ko, this message translates to:
  /// **'알레르기'**
  String get myAllergies;

  /// No description provided for @myCookingLevel.
  ///
  /// In ko, this message translates to:
  /// **'요리 실력'**
  String get myCookingLevel;

  /// No description provided for @myStatCooked.
  ///
  /// In ko, this message translates to:
  /// **'요리한 메뉴'**
  String get myStatCooked;

  /// No description provided for @myRecommendSection.
  ///
  /// In ko, this message translates to:
  /// **'맞춤 메뉴 추천'**
  String get myRecommendSection;

  /// No description provided for @profileEdit.
  ///
  /// In ko, this message translates to:
  /// **'프로필 수정'**
  String get profileEdit;

  /// No description provided for @myStatNotLinked.
  ///
  /// In ko, this message translates to:
  /// **'기록 연동 전'**
  String get myStatNotLinked;

  /// No description provided for @mySurveyEditDesc.
  ///
  /// In ko, this message translates to:
  /// **'저장한 음식 취향과 식이 조건을 수정할 수 있어요.'**
  String get mySurveyEditDesc;

  /// No description provided for @mySurveyStartDesc.
  ///
  /// In ko, this message translates to:
  /// **'나이, 선호 음식과 식이 조건을 메뉴 추천에 반영해요.'**
  String get mySurveyStartDesc;

  /// No description provided for @mySurveyEdit.
  ///
  /// In ko, this message translates to:
  /// **'설문 수정'**
  String get mySurveyEdit;

  /// No description provided for @mySurveyStart.
  ///
  /// In ko, this message translates to:
  /// **'설문 시작'**
  String get mySurveyStart;

  /// No description provided for @myRecommendInfo.
  ///
  /// In ko, this message translates to:
  /// **'추천에 쓰이는 정보'**
  String get myRecommendInfo;

  /// No description provided for @myAnswersDesc.
  ///
  /// In ko, this message translates to:
  /// **'저장한 답변을 확인할 수 있어요.'**
  String get myAnswersDesc;

  /// No description provided for @myAnswersEmptyDesc.
  ///
  /// In ko, this message translates to:
  /// **'설문을 저장하면 여기에 답변이 표시돼요.'**
  String get myAnswersEmptyDesc;

  /// No description provided for @myAgeValue.
  ///
  /// In ko, this message translates to:
  /// **'{value}세'**
  String myAgeValue(String value);

  /// No description provided for @myBudgetValue.
  ///
  /// In ko, this message translates to:
  /// **'{value}원'**
  String myBudgetValue(String value);

  /// No description provided for @myScoreValue.
  ///
  /// In ko, this message translates to:
  /// **'{value}점 / 10점'**
  String myScoreValue(String value);

  /// No description provided for @myAnswersNone.
  ///
  /// In ko, this message translates to:
  /// **'아직 저장한 답변이 없어요. 추천 설문에서 취향과 식이 조건을 알려 주세요.'**
  String get myAnswersNone;

  /// No description provided for @profilePhotoError.
  ///
  /// In ko, this message translates to:
  /// **'이 사진을 열 수 없어요. 다른 사진을 선택해 주세요.'**
  String get profilePhotoError;

  /// No description provided for @profileSaved.
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장했어요.'**
  String get profileSaved;

  /// No description provided for @profileSaveError.
  ///
  /// In ko, this message translates to:
  /// **'프로필을 저장하지 못했어요. 다시 시도해 주세요.'**
  String get profileSaveError;

  /// No description provided for @profileSave.
  ///
  /// In ko, this message translates to:
  /// **'프로필 저장'**
  String get profileSave;

  /// No description provided for @profilePhoto.
  ///
  /// In ko, this message translates to:
  /// **'프로필 사진'**
  String get profilePhoto;

  /// No description provided for @commonLoading.
  ///
  /// In ko, this message translates to:
  /// **'불러오는 중…'**
  String get commonLoading;

  /// No description provided for @profilePickPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 선택'**
  String get profilePickPhoto;

  /// No description provided for @profileRemovePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 제거'**
  String get profileRemovePhoto;

  /// No description provided for @profileBio.
  ///
  /// In ko, this message translates to:
  /// **'한 줄 소개 (선택)'**
  String get profileBio;

  /// No description provided for @recLoadFirst.
  ///
  /// In ko, this message translates to:
  /// **'저장된 정보를 불러와 주세요.'**
  String get recLoadFirst;

  /// No description provided for @recNeedSurvey.
  ///
  /// In ko, this message translates to:
  /// **'먼저 취향 설문을 저장해 주세요.'**
  String get recNeedSurvey;

  /// No description provided for @recNeedIngredient.
  ///
  /// In ko, this message translates to:
  /// **'사용할 수 있는 재료를 하나 이상 등록해 주세요.'**
  String get recNeedIngredient;

  /// No description provided for @recContextError.
  ///
  /// In ko, this message translates to:
  /// **'저장된 재료와 설문을 불러오지 못했어요. 저장 형식과 연결 상태를 확인해 주세요.'**
  String get recContextError;

  /// No description provided for @recNoteTooLong.
  ///
  /// In ko, this message translates to:
  /// **'추가 요청은 500자 이내로 입력해 주세요.'**
  String get recNoteTooLong;

  /// No description provided for @recFailed.
  ///
  /// In ko, this message translates to:
  /// **'추천을 완료하지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get recFailed;

  /// No description provided for @recErrSlow.
  ///
  /// In ko, this message translates to:
  /// **'추천이 예상보다 오래 걸리고 있어요. 잠시 후 다시 시도해 주세요.'**
  String get recErrSlow;

  /// No description provided for @recErrNetwork.
  ///
  /// In ko, this message translates to:
  /// **'서버에 연결할 수 없어요. 네트워크와 서버 실행 상태를 확인해 주세요.'**
  String get recErrNetwork;

  /// No description provided for @recErrUnreadable.
  ///
  /// In ko, this message translates to:
  /// **'추천 내용을 확인하지 못했어요. 다시 추천받아 주세요.'**
  String get recErrUnreadable;

  /// No description provided for @recErrFormat.
  ///
  /// In ko, this message translates to:
  /// **'추천 응답 형식이 올바르지 않아요. 다시 추천받아 주세요.'**
  String get recErrFormat;

  /// No description provided for @recErrAi.
  ///
  /// In ko, this message translates to:
  /// **'AI가 올바른 추천 내용을 보내지 못했어요. 다시 시도해 주세요.'**
  String get recErrAi;

  /// No description provided for @recErrConfig.
  ///
  /// In ko, this message translates to:
  /// **'서버의 API 키와 모델 설정이 필요해요.'**
  String get recErrConfig;

  /// No description provided for @recErrAuth.
  ///
  /// In ko, this message translates to:
  /// **'접근 권한을 확인해 주세요. 로그인 또는 서버 인증 설정이 필요해요.'**
  String get recErrAuth;

  /// No description provided for @recErrQuota.
  ///
  /// In ko, this message translates to:
  /// **'AI 이용 한도가 부족해요. 서버의 API 잔액을 확인해 주세요.'**
  String get recErrQuota;

  /// No description provided for @recErrRate.
  ///
  /// In ko, this message translates to:
  /// **'지금 사용하는 사람이 많아요. 잠시 후 다시 시도해 주세요.'**
  String get recErrRate;

  /// No description provided for @recErrRequest.
  ///
  /// In ko, this message translates to:
  /// **'요청 조건 또는 API 설정을 확인해 주세요.'**
  String get recErrRequest;

  /// No description provided for @recErrAiTimeout.
  ///
  /// In ko, this message translates to:
  /// **'AI 서버의 응답 시간이 초과됐어요. 잠시 후 다시 시도해 주세요.'**
  String get recErrAiTimeout;

  /// No description provided for @recErrServer.
  ///
  /// In ko, this message translates to:
  /// **'추천 서버에 문제가 생겼어요. 잠시 후 다시 시도해 주세요.'**
  String get recErrServer;

  /// No description provided for @demoErrNetwork.
  ///
  /// In ko, this message translates to:
  /// **'데모: 네트워크 연결이 끊겼어요. 다시 시도해 주세요.'**
  String get demoErrNetwork;

  /// No description provided for @demoErrTimeout.
  ///
  /// In ko, this message translates to:
  /// **'데모: 응답 대기 시간이 초과됐어요.'**
  String get demoErrTimeout;

  /// No description provided for @demoErrFormat.
  ///
  /// In ko, this message translates to:
  /// **'데모: AI 응답 형식이 올바르지 않아요.'**
  String get demoErrFormat;

  /// No description provided for @demoEggRiceTitle.
  ///
  /// In ko, this message translates to:
  /// **'포근한 달걀 볶음밥'**
  String get demoEggRiceTitle;

  /// No description provided for @demoEggRiceSummary.
  ///
  /// In ko, this message translates to:
  /// **'달걀과 밥으로 만드는 든든한 한 그릇'**
  String get demoEggRiceSummary;

  /// No description provided for @demoEggRiceReason.
  ///
  /// In ko, this message translates to:
  /// **'밥과 달걀로 팬 하나에 쉽게 만들 수 있어요.'**
  String get demoEggRiceReason;

  /// No description provided for @qtyCount.
  ///
  /// In ko, this message translates to:
  /// **'{n}개'**
  String qtyCount(String n);

  /// No description provided for @qtyBowls.
  ///
  /// In ko, this message translates to:
  /// **'{n}공기'**
  String qtyBowls(String n);

  /// No description provided for @qtyTbsp.
  ///
  /// In ko, this message translates to:
  /// **'{n}큰술'**
  String qtyTbsp(String n);

  /// No description provided for @qtyBlock.
  ///
  /// In ko, this message translates to:
  /// **'{n}모'**
  String qtyBlock(String n);

  /// No description provided for @qtyToTaste.
  ///
  /// In ko, this message translates to:
  /// **'취향에 맞게 조금'**
  String get qtyToTaste;

  /// No description provided for @qtyPinch.
  ///
  /// In ko, this message translates to:
  /// **'조금'**
  String get qtyPinch;

  /// No description provided for @demoEggRiceStep1.
  ///
  /// In ko, this message translates to:
  /// **'양파를 잘게 썰고 달걀을 그릇에 풀어 주세요.'**
  String get demoEggRiceStep1;

  /// No description provided for @demoEggRiceStep2.
  ///
  /// In ko, this message translates to:
  /// **'팬에 식용유를 두르고 중불에서 양파가 투명해질 때까지 볶아요.'**
  String get demoEggRiceStep2;

  /// No description provided for @demoEggRiceStep3.
  ///
  /// In ko, this message translates to:
  /// **'달걀을 넣고 저어 익힌 다음 밥을 넣어 고루 볶아요.'**
  String get demoEggRiceStep3;

  /// No description provided for @demoEggRiceStep4.
  ///
  /// In ko, this message translates to:
  /// **'달걀과 밥을 충분히 익히고 소금으로 간을 맞춰 주세요.'**
  String get demoEggRiceStep4;

  /// No description provided for @demoEggRiceTip1.
  ///
  /// In ko, this message translates to:
  /// **'남은 밥은 보관 상태를 먼저 확인해 주세요.'**
  String get demoEggRiceTip1;

  /// No description provided for @demoEggRiceTip2.
  ///
  /// In ko, this message translates to:
  /// **'밥이 뭉쳤다면 주걱으로 가볍게 눌러 풀어 주세요.'**
  String get demoEggRiceTip2;

  /// No description provided for @demoTofuTitle.
  ///
  /// In ko, this message translates to:
  /// **'노릇노릇 두부구이'**
  String get demoTofuTitle;

  /// No description provided for @demoTofuSummary.
  ///
  /// In ko, this message translates to:
  /// **'겉은 바삭하고 속은 부드러운 간단 요리'**
  String get demoTofuSummary;

  /// No description provided for @demoTofuReason.
  ///
  /// In ko, this message translates to:
  /// **'보유한 두부를 사용하고 조리 과정이 단순해 초보자에게 좋아요.'**
  String get demoTofuReason;

  /// No description provided for @demoTofuStep1.
  ///
  /// In ko, this message translates to:
  /// **'두부를 도톰하게 썰고 키친타월로 물기를 닦아요.'**
  String get demoTofuStep1;

  /// No description provided for @demoTofuStep2.
  ///
  /// In ko, this message translates to:
  /// **'팬에 기름을 두르고 중불로 달궈 주세요.'**
  String get demoTofuStep2;

  /// No description provided for @demoTofuStep3.
  ///
  /// In ko, this message translates to:
  /// **'두부 양면을 노릇하게 익혀요. 기름이 튀지 않도록 조심해 주세요.'**
  String get demoTofuStep3;

  /// No description provided for @demoTofuStep4.
  ///
  /// In ko, this message translates to:
  /// **'소금을 조금 뿌리고 따뜻할 때 드세요.'**
  String get demoTofuStep4;

  /// No description provided for @demoTofuTip1.
  ///
  /// In ko, this message translates to:
  /// **'물기를 닦으면 기름이 덜 튀어요.'**
  String get demoTofuTip1;

  /// No description provided for @demoTofuTip2.
  ///
  /// In ko, this message translates to:
  /// **'두부가 팬에서 잘 떨어질 때 뒤집어 주세요.'**
  String get demoTofuTip2;

  /// No description provided for @demoBowlTitle.
  ///
  /// In ko, this message translates to:
  /// **'부드러운 양파 달걀덮밥'**
  String get demoBowlTitle;

  /// No description provided for @demoBowlSummary.
  ///
  /// In ko, this message translates to:
  /// **'달큰한 양파와 촉촉한 달걀의 조합'**
  String get demoBowlSummary;

  /// No description provided for @demoBowlReason.
  ///
  /// In ko, this message translates to:
  /// **'밥, 양파, 달걀을 활용해 별다른 조리 기술 없이 만들 수 있어요.'**
  String get demoBowlReason;

  /// No description provided for @demoBowlStep1.
  ///
  /// In ko, this message translates to:
  /// **'양파를 얇게 썰고 달걀을 풀어요.'**
  String get demoBowlStep1;

  /// No description provided for @demoBowlStep2.
  ///
  /// In ko, this message translates to:
  /// **'작은 팬에 물과 양파를 넣고 양파가 부드러워질 때까지 끓여요.'**
  String get demoBowlStep2;

  /// No description provided for @demoBowlStep3.
  ///
  /// In ko, this message translates to:
  /// **'달걀을 고루 붓고 뚜껑을 덮어 완전히 익혀요.'**
  String get demoBowlStep3;

  /// No description provided for @demoBowlStep4.
  ///
  /// In ko, this message translates to:
  /// **'소금으로 간을 맞춘 후 따뜻한 밥 위에 올려 주세요.'**
  String get demoBowlStep4;

  /// No description provided for @demoBowlTip1.
  ///
  /// In ko, this message translates to:
  /// **'달걀은 흐르는 부분이 없도록 익혀 주세요.'**
  String get demoBowlTip1;

  /// No description provided for @recipeDetailTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 레시피'**
  String get recipeDetailTitle;

  /// No description provided for @recipeMeta.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분 · {servings}인분 · {difficulty}'**
  String recipeMeta(int minutes, int servings, String difficulty);

  /// No description provided for @recipeIngredients.
  ///
  /// In ko, this message translates to:
  /// **'준비할 재료'**
  String get recipeIngredients;

  /// No description provided for @recipeNeedToBuy.
  ///
  /// In ko, this message translates to:
  /// **'추가 준비'**
  String get recipeNeedToBuy;

  /// No description provided for @recipeOwnedCheckQty.
  ///
  /// In ko, this message translates to:
  /// **'보유 재료 · 수량 확인'**
  String get recipeOwnedCheckQty;

  /// No description provided for @recipeSteps.
  ///
  /// In ko, this message translates to:
  /// **'차근차근 조리하기'**
  String get recipeSteps;

  /// No description provided for @recipeProgress.
  ///
  /// In ko, this message translates to:
  /// **'{done} / {total} 단계 완료'**
  String recipeProgress(int done, int total);

  /// No description provided for @recipeDone.
  ///
  /// In ko, this message translates to:
  /// **'완성! 맛있게 드세요.'**
  String get recipeDone;

  /// No description provided for @recipeTips.
  ///
  /// In ko, this message translates to:
  /// **'알아두면 좋아요'**
  String get recipeTips;

  /// No description provided for @recipeAllergyWarning.
  ///
  /// In ko, this message translates to:
  /// **'AI 추천은 알레르기 안전성을 보장하지 않아요. 원재료·소스 성분과 실제 보관 상태를 확인한 뒤 조리해 주세요.'**
  String get recipeAllergyWarning;

  /// No description provided for @recTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 한 끼'**
  String get recTitle;

  /// No description provided for @recManageContext.
  ///
  /// In ko, this message translates to:
  /// **'재료·설문 관리'**
  String get recManageContext;

  /// No description provided for @recHeroTitle.
  ///
  /// In ko, this message translates to:
  /// **'냉장고 속 재료로,\n오늘은 뭘 먹을까요?'**
  String get recHeroTitle;

  /// No description provided for @recHeroBody.
  ///
  /// In ko, this message translates to:
  /// **'내 재료와 취향에 맞는 한 끼를 찾아보세요.'**
  String get recHeroBody;

  /// No description provided for @recCheckSaved.
  ///
  /// In ko, this message translates to:
  /// **'저장 정보를 확인해 주세요'**
  String get recCheckSaved;

  /// No description provided for @recNoteLabel.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 추가 요청'**
  String get recNoteLabel;

  /// No description provided for @recNoteHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 설거지가 적고 담백한 음식이 좋아요'**
  String get recNoteHint;

  /// No description provided for @recPrivacy.
  ///
  /// In ko, this message translates to:
  /// **'추천을 누르면 재료와 설문 응답이 팀 서버와 AI 제공자에게 전송돼요.'**
  String get recPrivacy;

  /// No description provided for @recPreparing.
  ///
  /// In ko, this message translates to:
  /// **'추천을 준비하고 있어요'**
  String get recPreparing;

  /// No description provided for @recAsk.
  ///
  /// In ko, this message translates to:
  /// **'내 재료로 추천받기'**
  String get recAsk;

  /// No description provided for @recDemoBadge.
  ///
  /// In ko, this message translates to:
  /// **'데모 모드 · 실제 AI 호출 없음'**
  String get recDemoBadge;

  /// No description provided for @recDemoMenu.
  ///
  /// In ko, this message translates to:
  /// **'데모 상태 테스트'**
  String get recDemoMenu;

  /// No description provided for @recDemoChanged.
  ///
  /// In ko, this message translates to:
  /// **'데모 상태를 바꿨어요. 추천받기를 눌러 확인하세요.'**
  String get recDemoChanged;

  /// No description provided for @recDemoSuccess.
  ///
  /// In ko, this message translates to:
  /// **'정상 추천'**
  String get recDemoSuccess;

  /// No description provided for @recDemoEmpty.
  ///
  /// In ko, this message translates to:
  /// **'추천 결과 없음'**
  String get recDemoEmpty;

  /// No description provided for @recDemoNetwork.
  ///
  /// In ko, this message translates to:
  /// **'네트워크 실패'**
  String get recDemoNetwork;

  /// No description provided for @recDemoTimeout.
  ///
  /// In ko, this message translates to:
  /// **'시간 초과'**
  String get recDemoTimeout;

  /// No description provided for @recDemoMalformed.
  ///
  /// In ko, this message translates to:
  /// **'응답 형식 오류'**
  String get recDemoMalformed;

  /// No description provided for @recFridge.
  ///
  /// In ko, this message translates to:
  /// **'내 냉장고 · {count}가지'**
  String recFridge(int count);

  /// No description provided for @recManage.
  ///
  /// In ko, this message translates to:
  /// **'관리'**
  String get recManage;

  /// No description provided for @recNoIngredients.
  ///
  /// In ko, this message translates to:
  /// **'저장된 재료가 없어요. 재료 관리에서 추가해 주세요.'**
  String get recNoIngredients;

  /// No description provided for @recNoSurvey.
  ///
  /// In ko, this message translates to:
  /// **'아직 저장된 설문이 없어요.'**
  String get recNoSurvey;

  /// No description provided for @recAllergies.
  ///
  /// In ko, this message translates to:
  /// **'알레르기: {list}'**
  String recAllergies(String list);

  /// No description provided for @recNone.
  ///
  /// In ko, this message translates to:
  /// **'등록 없음'**
  String get recNone;

  /// No description provided for @recDislikes.
  ///
  /// In ko, this message translates to:
  /// **'피할 재료: {list}'**
  String recDislikes(String list);

  /// No description provided for @recTimeQuestion.
  ///
  /// In ko, this message translates to:
  /// **'얼마나 여유가 있나요?'**
  String get recTimeQuestion;

  /// No description provided for @recMinutes.
  ///
  /// In ko, this message translates to:
  /// **'{minutes}분'**
  String recMinutes(int minutes);

  /// No description provided for @recServingsQuestion.
  ///
  /// In ko, this message translates to:
  /// **'몇 명이 먹나요?'**
  String get recServingsQuestion;

  /// No description provided for @recFewer.
  ///
  /// In ko, this message translates to:
  /// **'인원 줄이기'**
  String get recFewer;

  /// No description provided for @recMore.
  ///
  /// In ko, this message translates to:
  /// **'인원 늘리기'**
  String get recMore;

  /// No description provided for @recServings.
  ///
  /// In ko, this message translates to:
  /// **'{count}인분'**
  String recServings(int count);

  /// No description provided for @recLoadingTitle.
  ///
  /// In ko, this message translates to:
  /// **'재료와 취향을 살펴보고 있어요'**
  String get recLoadingTitle;

  /// No description provided for @recLoadingBody.
  ///
  /// In ko, this message translates to:
  /// **'조건에 맞는 메뉴와 조리 순서를 준비해요.\n잠시만 기다려 주세요.'**
  String get recLoadingBody;

  /// No description provided for @recErrorTitle.
  ///
  /// In ko, this message translates to:
  /// **'추천을 잠시 쉬고 있어요'**
  String get recErrorTitle;

  /// No description provided for @recEmptyTitle.
  ///
  /// In ko, this message translates to:
  /// **'조건에 맞는 메뉴가 없어요'**
  String get recEmptyTitle;

  /// No description provided for @recEmptyBody.
  ///
  /// In ko, this message translates to:
  /// **'조리 시간을 늘리거나 다른 재료를 추가해 보세요.\n알레르기와 식단 제한은 그대로 유지해 주세요.'**
  String get recEmptyBody;

  /// No description provided for @recResultsTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘의 추천 {count}'**
  String recResultsTitle(int count);

  /// No description provided for @recMissingNote.
  ///
  /// In ko, this message translates to:
  /// **'부족한 재료는 따로 표시했어요.'**
  String get recMissingNote;

  /// No description provided for @recAnother.
  ///
  /// In ko, this message translates to:
  /// **'다른 메뉴 보기'**
  String get recAnother;

  /// No description provided for @recMissing.
  ///
  /// In ko, this message translates to:
  /// **'추가 준비: {list}'**
  String recMissing(String list);

  /// No description provided for @recAllOwned.
  ///
  /// In ko, this message translates to:
  /// **'모든 재료를 보유하고 있어요 · 수량 확인 필요'**
  String get recAllOwned;

  /// No description provided for @recViewRecipe.
  ///
  /// In ko, this message translates to:
  /// **'레시피 보기 →'**
  String get recViewRecipe;

  /// No description provided for @demoStorageError.
  ///
  /// In ko, this message translates to:
  /// **'앱 저장소를 열지 못했어요.'**
  String get demoStorageError;

  /// No description provided for @demoConfigError.
  ///
  /// In ko, this message translates to:
  /// **'APP_MODE와 API_BASE_URL을 확인해 주세요. 배포 앱에는 HTTPS 서버 주소가 필요해요.'**
  String get demoConfigError;

  /// No description provided for @ctxSaveError.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 시도해 주세요.'**
  String get ctxSaveError;

  /// No description provided for @ctxBadge.
  ///
  /// In ko, this message translates to:
  /// **'팀 연동용 입력 화면'**
  String get ctxBadge;

  /// No description provided for @ctxHeading.
  ///
  /// In ko, this message translates to:
  /// **'저장한 정보로 추천해요'**
  String get ctxHeading;

  /// No description provided for @ctxIngredientName.
  ///
  /// In ko, this message translates to:
  /// **'재료명'**
  String get ctxIngredientName;

  /// No description provided for @ctxRemoveIngredient.
  ///
  /// In ko, this message translates to:
  /// **'재료 삭제'**
  String get ctxRemoveIngredient;

  /// No description provided for @ctxQuantity.
  ///
  /// In ko, this message translates to:
  /// **'보유량 (예: 2개, 200g)'**
  String get ctxQuantity;

  /// No description provided for @ctxAddIngredient.
  ///
  /// In ko, this message translates to:
  /// **'재료 추가'**
  String get ctxAddIngredient;

  /// No description provided for @ctxPreferences.
  ///
  /// In ko, this message translates to:
  /// **'나의 취향'**
  String get ctxPreferences;

  /// No description provided for @ctxAllergies.
  ///
  /// In ko, this message translates to:
  /// **'알레르기'**
  String get ctxAllergies;

  /// No description provided for @ctxAllergiesHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 달걀, 땅콩 (쉼표로 구분)'**
  String get ctxAllergiesHint;

  /// No description provided for @ctxAvoidHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 고수, 버섯'**
  String get ctxAvoidHint;

  /// No description provided for @ctxCuisines.
  ///
  /// In ko, this message translates to:
  /// **'선호하는 요리'**
  String get ctxCuisines;

  /// No description provided for @ctxCuisinesHint.
  ///
  /// In ko, this message translates to:
  /// **'예: 한식, 양식'**
  String get ctxCuisinesHint;

  /// No description provided for @ctxDiet.
  ///
  /// In ko, this message translates to:
  /// **'식단'**
  String get ctxDiet;

  /// No description provided for @ctxSpice.
  ///
  /// In ko, this message translates to:
  /// **'매운맛'**
  String get ctxSpice;

  /// No description provided for @ctxSkill.
  ///
  /// In ko, this message translates to:
  /// **'요리 경험'**
  String get ctxSkill;

  /// No description provided for @ctxDefaultMinutes.
  ///
  /// In ko, this message translates to:
  /// **'기본 조리 시간'**
  String get ctxDefaultMinutes;

  /// No description provided for @ctxDefaultServings.
  ///
  /// In ko, this message translates to:
  /// **'기본 인분'**
  String get ctxDefaultServings;

  /// No description provided for @ctxSaveAndBack.
  ///
  /// In ko, this message translates to:
  /// **'저장하고 추천으로 돌아가기'**
  String get ctxSaveAndBack;

  /// No description provided for @ctxRequired.
  ///
  /// In ko, this message translates to:
  /// **'입력해 주세요.'**
  String get ctxRequired;

  /// No description provided for @settingsAccount.
  ///
  /// In ko, this message translates to:
  /// **'계정'**
  String get settingsAccount;

  /// No description provided for @settingsSignedInAs.
  ///
  /// In ko, this message translates to:
  /// **'{name}님으로 로그인 중'**
  String settingsSignedInAs(String name);

  /// No description provided for @settingsLogoutConfirmTitle.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃할까요?'**
  String get settingsLogoutConfirmTitle;

  /// No description provided for @settingsLogoutConfirmBody.
  ///
  /// In ko, this message translates to:
  /// **'다시 로그인하면 이어서 쓸 수 있어요. 이 기기에 저장한 식재료와 설문은 지워지지 않아요.'**
  String get settingsLogoutConfirmBody;

  /// No description provided for @settingsLoggingOut.
  ///
  /// In ko, this message translates to:
  /// **'로그아웃하고 있어요…'**
  String get settingsLoggingOut;

  /// No description provided for @fieldComment.
  ///
  /// In ko, this message translates to:
  /// **'댓글'**
  String get fieldComment;

  /// No description provided for @postImageTooLarge.
  ///
  /// In ko, this message translates to:
  /// **'사진은 5MB까지 올릴 수 있어요.'**
  String get postImageTooLarge;

  /// No description provided for @postImageUnsupported.
  ///
  /// In ko, this message translates to:
  /// **'JPG, PNG, WEBP 사진만 올릴 수 있어요.'**
  String get postImageUnsupported;

  /// No description provided for @errCommentDeleteDenied.
  ///
  /// In ko, this message translates to:
  /// **'내 댓글만 지울 수 있어요.'**
  String get errCommentDeleteDenied;

  /// No description provided for @editorAddPhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 추가'**
  String get editorAddPhoto;

  /// No description provided for @editorChangePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 바꾸기'**
  String get editorChangePhoto;

  /// No description provided for @editorRemovePhoto.
  ///
  /// In ko, this message translates to:
  /// **'사진 빼기'**
  String get editorRemovePhoto;

  /// No description provided for @editorPhotoOptional.
  ///
  /// In ko, this message translates to:
  /// **'사진 (선택)'**
  String get editorPhotoOptional;

  /// No description provided for @editorPhotoError.
  ///
  /// In ko, this message translates to:
  /// **'사진을 불러오지 못했어요. 다른 사진을 골라 주세요.'**
  String get editorPhotoError;

  /// No description provided for @postPhoto.
  ///
  /// In ko, this message translates to:
  /// **'글 사진'**
  String get postPhoto;

  /// No description provided for @postLike.
  ///
  /// In ko, this message translates to:
  /// **'좋아요'**
  String get postLike;

  /// No description provided for @postLikeCount.
  ///
  /// In ko, this message translates to:
  /// **'좋아요 {count}'**
  String postLikeCount(int count);

  /// No description provided for @postBookmarkAdd.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기'**
  String get postBookmarkAdd;

  /// No description provided for @postBookmarkRemove.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기 해제'**
  String get postBookmarkRemove;

  /// No description provided for @postBookmarked.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기에 담았어요.'**
  String get postBookmarked;

  /// No description provided for @postUnbookmarked.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기에서 뺐어요.'**
  String get postUnbookmarked;

  /// No description provided for @commentsTitle.
  ///
  /// In ko, this message translates to:
  /// **'댓글 {count}'**
  String commentsTitle(int count);

  /// No description provided for @commentHint.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 남겨 보세요'**
  String get commentHint;

  /// No description provided for @commentSend.
  ///
  /// In ko, this message translates to:
  /// **'등록'**
  String get commentSend;

  /// No description provided for @commentEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 댓글이 없어요. 첫 댓글을 남겨 보세요.'**
  String get commentEmpty;

  /// No description provided for @commentDeleteTitle.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 지울까요?'**
  String get commentDeleteTitle;

  /// No description provided for @commentDeleteBody.
  ///
  /// In ko, this message translates to:
  /// **'지운 댓글은 되돌릴 수 없어요.'**
  String get commentDeleteBody;

  /// No description provided for @commentLoadError.
  ///
  /// In ko, this message translates to:
  /// **'댓글을 불러오지 못했어요.'**
  String get commentLoadError;

  /// No description provided for @savedPostsTitle.
  ///
  /// In ko, this message translates to:
  /// **'즐겨찾기한 글'**
  String get savedPostsTitle;

  /// No description provided for @savedPostsEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 즐겨찾기한 글이 없어요.\n커뮤니티 글에서 책갈피를 눌러 담아 보세요.'**
  String get savedPostsEmpty;

  /// No description provided for @errImageUpload.
  ///
  /// In ko, this message translates to:
  /// **'사진을 올리지 못했어요. 잠시 후 다시 시도해 주세요.'**
  String get errImageUpload;

  /// No description provided for @errSessionExpired.
  ///
  /// In ko, this message translates to:
  /// **'로그인이 만료됐어요. 다시 로그인해 주세요.'**
  String get errSessionExpired;

  /// No description provided for @errPostGone.
  ///
  /// In ko, this message translates to:
  /// **'글이 삭제되어 반영할 수 없어요. 목록을 새로 불러와 주세요.'**
  String get errPostGone;

  /// No description provided for @ingCategorySeasoning.
  ///
  /// In ko, this message translates to:
  /// **'조미료·양념'**
  String get ingCategorySeasoning;

  /// No description provided for @ingCategoryVegetable.
  ///
  /// In ko, this message translates to:
  /// **'채소'**
  String get ingCategoryVegetable;

  /// No description provided for @ingCategoryFruit.
  ///
  /// In ko, this message translates to:
  /// **'과일'**
  String get ingCategoryFruit;

  /// No description provided for @ingCategoryMeat.
  ///
  /// In ko, this message translates to:
  /// **'고기'**
  String get ingCategoryMeat;

  /// No description provided for @ingCategorySeafood.
  ///
  /// In ko, this message translates to:
  /// **'해산물'**
  String get ingCategorySeafood;

  /// No description provided for @ingCategoryEggDairy.
  ///
  /// In ko, this message translates to:
  /// **'달걀·유제품'**
  String get ingCategoryEggDairy;

  /// No description provided for @ingCategoryGrainNoodle.
  ///
  /// In ko, this message translates to:
  /// **'밥·면·빵'**
  String get ingCategoryGrainNoodle;

  /// No description provided for @ingCategoryProcessed.
  ///
  /// In ko, this message translates to:
  /// **'가공식품'**
  String get ingCategoryProcessed;

  /// No description provided for @ingCategoryOther.
  ///
  /// In ko, this message translates to:
  /// **'기타'**
  String get ingCategoryOther;

  /// No description provided for @ingChangeCategory.
  ///
  /// In ko, this message translates to:
  /// **'분류 바꾸기'**
  String get ingChangeCategory;

  /// No description provided for @ingCategoryTitle.
  ///
  /// In ko, this message translates to:
  /// **'{name} 분류'**
  String ingCategoryTitle(String name);

  /// No description provided for @ingCategoryAuto.
  ///
  /// In ko, this message translates to:
  /// **'자동 ({category})'**
  String ingCategoryAuto(String category);

  /// No description provided for @ingCategoryChanged.
  ///
  /// In ko, this message translates to:
  /// **'분류를 바꾸고 저장했어요.'**
  String get ingCategoryChanged;

  /// No description provided for @fieldLoginId.
  ///
  /// In ko, this message translates to:
  /// **'아이디'**
  String get fieldLoginId;

  /// No description provided for @authLoginIdHint.
  ///
  /// In ko, this message translates to:
  /// **'영어 소문자·숫자·_ 4~20자 (이메일도 돼요)'**
  String get authLoginIdHint;

  /// No description provided for @validateIdRequired.
  ///
  /// In ko, this message translates to:
  /// **'아이디를 입력해 주세요.'**
  String get validateIdRequired;

  /// No description provided for @validateIdInvalid.
  ///
  /// In ko, this message translates to:
  /// **'아이디는 영어 소문자, 숫자, _로 4~20자여야 해요.'**
  String get validateIdInvalid;

  /// No description provided for @authIdTaken.
  ///
  /// In ko, this message translates to:
  /// **'이미 사용 중인 아이디예요. 다른 아이디를 입력해 주세요.'**
  String get authIdTaken;

  /// No description provided for @authIdNeedsNoConfirm.
  ///
  /// In ko, this message translates to:
  /// **'아이디로 가입하려면 서버에서 이메일 확인을 꺼야 해요. 팀(관리자)에게 알려 주세요.'**
  String get authIdNeedsNoConfirm;

  /// No description provided for @authRememberId.
  ///
  /// In ko, this message translates to:
  /// **'아이디 기억하기'**
  String get authRememberId;

  /// No description provided for @authPasswordNoRecovery.
  ///
  /// In ko, this message translates to:
  /// **'비밀번호는 잊으면 찾을 수 없어요. 잊었다면 새 아이디로 가입해 주세요.'**
  String get authPasswordNoRecovery;

  /// No description provided for @planModeOneMeal.
  ///
  /// In ko, this message translates to:
  /// **'오늘 한 끼'**
  String get planModeOneMeal;

  /// No description provided for @planModeWeek.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 식단'**
  String get planModeWeek;

  /// No description provided for @planDaysTitle.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 며칠 해 먹나요?'**
  String get planDaysTitle;

  /// No description provided for @planDaysValue.
  ///
  /// In ko, this message translates to:
  /// **'{days}일'**
  String planDaysValue(int days);

  /// No description provided for @planMealsThisWeek.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 집밥 {meals}끼'**
  String planMealsThisWeek(int meals);

  /// No description provided for @planBudget.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 장보기 예산: {amount}원 (참고용)'**
  String planBudget(String amount);

  /// No description provided for @planMainsTitle.
  ///
  /// In ko, this message translates to:
  /// **'이번 주에 살 메인 재료를 골라 주세요'**
  String get planMainsTitle;

  /// No description provided for @planMainsHelp.
  ///
  /// In ko, this message translates to:
  /// **'고른 재료로 요리를 추천해요. 양파·대파 같은 부재료는 요리를 고른 뒤 장보기에 더해져요.'**
  String get planMainsHelp;

  /// No description provided for @planInFridge.
  ///
  /// In ko, this message translates to:
  /// **'냉장고에 있어요'**
  String get planInFridge;

  /// No description provided for @planCustomHint.
  ///
  /// In ko, this message translates to:
  /// **'목록에 없는 메인 재료'**
  String get planCustomHint;

  /// No description provided for @planAdd.
  ///
  /// In ko, this message translates to:
  /// **'추가'**
  String get planAdd;

  /// No description provided for @planRequest.
  ///
  /// In ko, this message translates to:
  /// **'요리 추천받기'**
  String get planRequest;

  /// No description provided for @planRequesting.
  ///
  /// In ko, this message translates to:
  /// **'이번 주 식단을 짜고 있어요'**
  String get planRequesting;

  /// No description provided for @planChooseTitle.
  ///
  /// In ko, this message translates to:
  /// **'만들 요리를 골라 주세요'**
  String get planChooseTitle;

  /// No description provided for @planSummary.
  ///
  /// In ko, this message translates to:
  /// **'고른 요리 {dishes}개 · 이번 주 집밥 {meals}끼'**
  String planSummary(int dishes, int meals);

  /// No description provided for @planToBuy.
  ///
  /// In ko, this message translates to:
  /// **'살 재료: {items}'**
  String planToBuy(String items);

  /// No description provided for @planNothingToBuy.
  ///
  /// In ko, this message translates to:
  /// **'살 재료 없음'**
  String get planNothingToBuy;

  /// No description provided for @planDemoNote.
  ///
  /// In ko, this message translates to:
  /// **'예시 식단이에요 (데모 모드)'**
  String get planDemoNote;

  /// No description provided for @planReselect.
  ///
  /// In ko, this message translates to:
  /// **'재료 다시 고르기'**
  String get planReselect;

  /// No description provided for @planGroupMeat.
  ///
  /// In ko, this message translates to:
  /// **'고기'**
  String get planGroupMeat;

  /// No description provided for @planGroupSeafood.
  ///
  /// In ko, this message translates to:
  /// **'해산물'**
  String get planGroupSeafood;

  /// No description provided for @planGroupEggBean.
  ///
  /// In ko, this message translates to:
  /// **'달걀·콩'**
  String get planGroupEggBean;

  /// No description provided for @planGroupConvenience.
  ///
  /// In ko, this message translates to:
  /// **'간편'**
  String get planGroupConvenience;

  /// No description provided for @planGroupNoodle.
  ///
  /// In ko, this message translates to:
  /// **'면·떡'**
  String get planGroupNoodle;

  /// No description provided for @planGroupVegetable.
  ///
  /// In ko, this message translates to:
  /// **'채소'**
  String get planGroupVegetable;

  /// No description provided for @planEmpty.
  ///
  /// In ko, this message translates to:
  /// **'추천할 요리가 없어요. 메인 재료를 바꿔 다시 시도해 주세요.'**
  String get planEmpty;

  /// No description provided for @recRetryIn.
  ///
  /// In ko, this message translates to:
  /// **'{seconds}초 후 다시 시도'**
  String recRetryIn(int seconds);

  /// No description provided for @planShoppingOpen.
  ///
  /// In ko, this message translates to:
  /// **'장보기 목록 보기'**
  String get planShoppingOpen;

  /// No description provided for @planShoppingTitle.
  ///
  /// In ko, this message translates to:
  /// **'장보기 목록'**
  String get planShoppingTitle;

  /// No description provided for @planShoppingHelp.
  ///
  /// In ko, this message translates to:
  /// **'장 보고 와서 실제로 산 것을 체크한 뒤 [냉장고에 넣기]를 눌러 주세요.'**
  String get planShoppingHelp;

  /// No description provided for @planAtHome.
  ///
  /// In ko, this message translates to:
  /// **'집에 있어요'**
  String get planAtHome;

  /// No description provided for @planAtHomeSection.
  ///
  /// In ko, this message translates to:
  /// **'집에 있다고 뺀 재료'**
  String get planAtHomeSection;

  /// No description provided for @planUndo.
  ///
  /// In ko, this message translates to:
  /// **'되돌리기'**
  String get planUndo;

  /// No description provided for @planStaplesNote.
  ///
  /// In ko, this message translates to:
  /// **'기본 양념({items})은 집에 있다고 보고 뺐어요.'**
  String planStaplesNote(String items);

  /// No description provided for @planCustomBoughtHint.
  ///
  /// In ko, this message translates to:
  /// **'목록에 없지만 산 재료'**
  String get planCustomBoughtHint;

  /// No description provided for @planPutInFridge.
  ///
  /// In ko, this message translates to:
  /// **'냉장고에 넣기 ({count})'**
  String planPutInFridge(int count);

  /// No description provided for @planPutDone.
  ///
  /// In ko, this message translates to:
  /// **'냉장고에 {added}개를 넣고 {checked}개를 체크했어요.'**
  String planPutDone(int added, int checked);

  /// No description provided for @planBackToDishes.
  ///
  /// In ko, this message translates to:
  /// **'요리 다시 고르기'**
  String get planBackToDishes;

  /// No description provided for @planShoppingEmpty.
  ///
  /// In ko, this message translates to:
  /// **'살 재료가 없어요. 냉장고에 있는 재료로 만들 수 있어요.'**
  String get planShoppingEmpty;

  /// No description provided for @planRecipe.
  ///
  /// In ko, this message translates to:
  /// **'조리법 보기'**
  String get planRecipe;

  /// No description provided for @planRecipeNone.
  ///
  /// In ko, this message translates to:
  /// **'이 요리의 조리법을 만들지 못했어요. 다른 요리를 골라 주세요.'**
  String get planRecipeNone;

  /// No description provided for @cookedButton.
  ///
  /// In ko, this message translates to:
  /// **'오늘 이걸로 만들었어요'**
  String get cookedButton;

  /// No description provided for @cookedDone.
  ///
  /// In ko, this message translates to:
  /// **'내가 만든 요리에 저장했어요'**
  String get cookedDone;

  /// No description provided for @cookedSaveError.
  ///
  /// In ko, this message translates to:
  /// **'저장하지 못했어요. 다시 눌러 주세요.'**
  String get cookedSaveError;

  /// No description provided for @cookedListTitle.
  ///
  /// In ko, this message translates to:
  /// **'내가 만든 요리'**
  String get cookedListTitle;

  /// No description provided for @cookedSearchHint.
  ///
  /// In ko, this message translates to:
  /// **'요리 이름으로 찾기'**
  String get cookedSearchHint;

  /// No description provided for @cookedEmpty.
  ///
  /// In ko, this message translates to:
  /// **'아직 기록한 요리가 없어요. 레시피 아래 [오늘 이걸로 만들었어요]를 눌러 보세요.'**
  String get cookedEmpty;

  /// No description provided for @cookedNoMatch.
  ///
  /// In ko, this message translates to:
  /// **'찾는 요리가 없어요.'**
  String get cookedNoMatch;

  /// No description provided for @cookedOn.
  ///
  /// In ko, this message translates to:
  /// **'{date}에 만들었어요'**
  String cookedOn(String date);

  /// No description provided for @shareTitle.
  ///
  /// In ko, this message translates to:
  /// **'오늘 만든 요리: {title}'**
  String shareTitle(String title);

  /// No description provided for @shareAsk.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티에 공유해 볼까요?'**
  String get shareAsk;

  /// No description provided for @shareAskBody.
  ///
  /// In ko, this message translates to:
  /// **'제목·재료·만드는 법을 채워 둘게요. 사진은 글쓰기 화면에서 고를 수 있어요.'**
  String get shareAskBody;

  /// No description provided for @shareYes.
  ///
  /// In ko, this message translates to:
  /// **'공유하기'**
  String get shareYes;

  /// No description provided for @shareLater.
  ///
  /// In ko, this message translates to:
  /// **'나중에'**
  String get shareLater;

  /// No description provided for @shareIngredients.
  ///
  /// In ko, this message translates to:
  /// **'[재료]'**
  String get shareIngredients;

  /// No description provided for @shareSteps.
  ///
  /// In ko, this message translates to:
  /// **'[만드는 법]'**
  String get shareSteps;

  /// No description provided for @cookedShared.
  ///
  /// In ko, this message translates to:
  /// **'커뮤니티에 올렸어요'**
  String get cookedShared;
}

class _AppLocalizationsDelegate
    extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) =>
      <String>['en', 'ko'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'en':
      return AppLocalizationsEn();
    case 'ko':
      return AppLocalizationsKo();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
