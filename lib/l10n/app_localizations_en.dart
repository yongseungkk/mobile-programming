// ignore: unused_import
import 'package:intl/intl.dart' as intl;
import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'FreshPlate';

  @override
  String get settingsLanguage => 'Language';

  @override
  String get validateEmailRequired => 'Please enter your email.';

  @override
  String get validateEmailInvalid => 'Please enter a valid email address.';

  @override
  String get validatePasswordRequired => 'Please enter your password.';

  @override
  String get validatePasswordShort =>
      'Passwords must be at least 8 characters.';

  @override
  String validateRequired(String label) {
    return '$label is required.';
  }

  @override
  String validateTooLong(String label, int max) {
    return '$label must be $max characters or fewer.';
  }

  @override
  String get fieldTitle => 'Title';

  @override
  String get fieldBody => 'Content';

  @override
  String get surveyGoals => 'Diet goals';

  @override
  String get bootOpening => 'Opening the kitchen…';

  @override
  String get bootOfflineTitle => 'Can\'t connect right now';

  @override
  String get commonTryLater => 'Please try again in a moment.';

  @override
  String get commonRetry => 'Try again';

  @override
  String get navIngredients => 'Ingredients';

  @override
  String get navRecommend => 'Meal ideas';

  @override
  String get navCommunity => 'Community';

  @override
  String get navMyPage => 'My page';

  @override
  String get authResent =>
      'We sent the verification email again. Please check your spam folder too.';

  @override
  String get authTagline =>
      'From ingredients to a meal, from a meal to a story.';

  @override
  String get authSignupTitle => 'Open your own kitchen';

  @override
  String get authLoginTitle => 'Start today\'s meal';

  @override
  String get authSignupSubtitle =>
      'Tell us your name and email to start cooking together.';

  @override
  String get authLoginSubtitle =>
      'Log in and discover your neighbors\' cooking stories.';

  @override
  String get fieldNickname => 'Nickname';

  @override
  String get fieldEmail => 'Email';

  @override
  String get fieldPassword => 'Password';

  @override
  String get authPasswordHelper => 'Use at least 8 characters.';

  @override
  String get authShowPassword => 'Show password';

  @override
  String get authHidePassword => 'Hide password';

  @override
  String get authPasswordMismatch => 'Passwords don\'t match.';

  @override
  String get fieldPasswordConfirm => 'Confirm password';

  @override
  String get authSignup => 'Sign up';

  @override
  String get authLogin => 'Log in';

  @override
  String get authSwitchToLogin => 'Already have an account? Log in';

  @override
  String get authSwitchToSignup => 'New here? Sign up';

  @override
  String get authNoAccount => 'No account yet?';

  @override
  String get authCreateAccount => 'Create account';

  @override
  String get authCheckEmailTitle => 'Check your email';

  @override
  String authCheckEmailBody(String email) {
    return '$email\n\nTap the verification link in the email we sent.\nYou can log in after confirming your email.';
  }

  @override
  String get authBackToLogin => 'Back to login';

  @override
  String get authSending => 'Sending the email…';

  @override
  String get authResend => 'Resend verification email';

  @override
  String get authHeroBadge => 'Simple ingredients, happy meals';

  @override
  String get authHeroTitle => 'Add your story\nto today\'s kitchen.';

  @override
  String get authHeroBody =>
      'Share simple dishes made from what\'s in your fridge,\nand the first plate you got just right.';

  @override
  String get errInvalidCredentials =>
      'Please check your ID (or email) and password.';

  @override
  String get errEmailNotConfirmed =>
      'Please finish verifying your email from the message we sent.';

  @override
  String get errUserExists =>
      'This email is already registered. Please log in.';

  @override
  String get errWeakPassword =>
      'This password is too weak. Please use a longer one.';

  @override
  String get errRateLimited =>
      'Too many requests. Please try again in a moment.';

  @override
  String get errOtpExpired =>
      'The verification code expired. Please request a new email.';

  @override
  String get errSignupDisabled =>
      'Sign-up is unavailable right now. Please try again later.';

  @override
  String get errAuthFailed =>
      'Couldn\'t finish signing in. Check your connection and try again.';

  @override
  String get errNoPermission => 'You don\'t have access. Please log in again.';

  @override
  String get errPostNotFound =>
      'This post doesn\'t exist or you can\'t change it.';

  @override
  String get errLength => 'Please check the length of what you entered.';

  @override
  String get errCommunityNotReady =>
      'The community is being set up. Please try again later.';

  @override
  String get errRequestFailed =>
      'Couldn\'t complete the request. Please try again in a moment.';

  @override
  String get errTimeout =>
      'This is taking a while. Check your connection and try again.';

  @override
  String get errConnection => 'Check your connection and try again.';

  @override
  String get errLoginRequired => 'Please log in first.';

  @override
  String get errInvalidRange => 'The list range is invalid.';

  @override
  String get errPostDeleteDenied =>
      'This post doesn\'t exist or you can\'t delete it.';

  @override
  String get anonymousNeighbor => 'A cooking neighbor';

  @override
  String get commonLogout => 'Log out';

  @override
  String get communityMine => 'My story';

  @override
  String communityGreeting(String name) {
    return 'Nice to see you, $name';
  }

  @override
  String get communityTitle => 'Our kitchen';

  @override
  String get communityAllPosts => 'All posts';

  @override
  String get communityMyPosts => 'My posts';

  @override
  String get communityColAuthor => 'Author';

  @override
  String get communityColDate => 'Date';

  @override
  String get communityNoMine => 'You have not written any posts yet.';

  @override
  String get communitySubtitle =>
      'Share a meal you loved and small cooking tips.';

  @override
  String get communityPromptTitle => 'What did you cook today?';

  @override
  String get communityPromptBody =>
      'It doesn\'t have to be fancy. We\'d love to hear your story.';

  @override
  String get communityWrite => 'Write a story';

  @override
  String get communityFeedTitle => 'Neighbors\' cooking stories';

  @override
  String get commonReload => 'Reload';

  @override
  String get communityEmptyTitle => 'Share the first story';

  @override
  String get communityEmptyBody =>
      'Fill this kitchen with what you cooked today.';

  @override
  String get communityLoadMore => 'See more stories';

  @override
  String get postDeleteTitle => 'Delete this story?';

  @override
  String get postDeleteBody => 'A deleted story can\'t be restored.';

  @override
  String get commonCancel => 'Cancel';

  @override
  String get postDeleteConfirm => 'Delete';

  @override
  String get postDetailTitle => 'Story';

  @override
  String get postMissing => 'This post doesn\'t exist or was deleted.';

  @override
  String get postDetailBadge => 'A neighbor\'s meal';

  @override
  String get postEdited => 'Edited';

  @override
  String get commonEdit => 'Edit';

  @override
  String get commonDeleting => 'Deleting…';

  @override
  String get commonDelete => 'Delete';

  @override
  String get editorDiscardTitle => 'Stop writing?';

  @override
  String get editorDiscardBody => 'Anything you haven\'t saved will be lost.';

  @override
  String get editorKeepWriting => 'Keep writing';

  @override
  String get editorLeave => 'Leave';

  @override
  String get commonBack => 'Back';

  @override
  String get editorEditTitle => 'Edit story';

  @override
  String get editorHeading => 'Tell us about your kitchen.';

  @override
  String get editorSubheading =>
      'A meal you enjoyed or a tip to share — anything works.';

  @override
  String get editorTitleHint => 'What would you like to share?';

  @override
  String get editorBodyHint =>
      'Write freely about the ingredients, how you made it, or how it tasted.';

  @override
  String get editorSaving => 'Saving…';

  @override
  String get editorPublish => 'Post story';

  @override
  String get editorSaveEdit => 'Save changes';

  @override
  String get ingLoadError =>
      'Couldn\'t load your ingredients. Your saved data was kept. Please try again.';

  @override
  String get ingNameRequired => 'Enter an ingredient name.';

  @override
  String get ingNameTooLong =>
      'Ingredient names must be 50 characters or fewer.';

  @override
  String get ingDuplicate =>
      'This ingredient is already on the list. Names that differ only in spacing count as the same.';

  @override
  String get ingNotReady =>
      'Storage is getting ready. Please try again in a moment.';

  @override
  String get ingSaveError =>
      'Couldn\'t save. Your previous list was kept, so please try again.';

  @override
  String get ingNotFound => 'Couldn\'t find that ingredient.';

  @override
  String get ingAdded => 'Ingredient added and saved.';

  @override
  String get ingDeleteTitle => 'Delete this ingredient?';

  @override
  String ingDeleteBody(String name) {
    return '“$name” and its check mark will be removed from the list. You can add it again if needed.';
  }

  @override
  String get ingDeleted => 'Ingredient deleted and saved.';

  @override
  String get ingTitle => 'My ingredients';

  @override
  String get ingPreparing => 'Preparing your saved data.';

  @override
  String get ingHeading => 'Check the ingredients you have.';

  @override
  String get ingIntro =>
      'Checked ingredients can be used for recipe suggestions.\nAdding, editing, deleting and checking are saved automatically.';

  @override
  String get ingInputLabel => 'Add an ingredient';

  @override
  String get ingInputHint => 'e.g. onion or potato — one at a time.';

  @override
  String get ingAdd => 'Add ingredient';

  @override
  String ingTotal(int count) {
    return 'All ($count)';
  }

  @override
  String ingOwned(int count) {
    return 'In stock ($count)';
  }

  @override
  String get ingSaving => 'Saving…';

  @override
  String get ingSaved => 'Saved on this device.';

  @override
  String get ingNoneChecked =>
      'No ingredients checked. Check some in the full list.';

  @override
  String get ingEmpty => 'No ingredients yet. Add one above.';

  @override
  String get ingSelectedTitle => 'Selected ingredients';

  @override
  String get ingNoneSelected => 'No ingredients selected.';

  @override
  String ingSelectedCount(int count) {
    return '$count selected';
  }

  @override
  String get ingGetRecipes => 'Get recipes';

  @override
  String get ingCheckedNote => 'Checked items are used for recipes.';

  @override
  String get ingAutoSaveNote => 'Changes are saved automatically.';

  @override
  String ingManage(String name) {
    return 'Manage $name';
  }

  @override
  String get ingRename => 'Rename';

  @override
  String get ingRemove => 'Remove item';

  @override
  String get ingRenamed => 'Ingredient renamed and saved.';

  @override
  String get ingRenameTitle => 'Rename ingredient';

  @override
  String get ingNameLabel => 'Ingredient name';

  @override
  String get commonSaving => 'Saving…';

  @override
  String get commonSave => 'Save';

  @override
  String surveyAgeInvalid(int max) {
    return 'Enter a whole number from 0 to $max.';
  }

  @override
  String get surveyBudgetInvalid =>
      'Enter the budget as a whole number, 0 or more.';

  @override
  String get surveyNeedAnswer => 'Please answer at least one question.';

  @override
  String get surveyCleared => 'Your saved survey was cleared.';

  @override
  String get surveySaved => 'Survey saved.';

  @override
  String get surveyClearTitle => 'Clear your saved survey?';

  @override
  String get surveyClearBody => 'You can fill it in again later from My page.';

  @override
  String get commonClear => 'Clear';

  @override
  String get surveySaveError => 'Couldn\'t save the survey. Please try again.';

  @override
  String get surveyTitle => 'Meal survey';

  @override
  String get surveySave => 'Save survey';

  @override
  String get surveyIntro =>
      'Answer only what you want. Saved answers are used when you ask for meal ideas.';

  @override
  String get surveyRequiredIntro =>
      'Meal ideas use this survey, so please save it once to start. Answer at least one question, then save.';

  @override
  String get surveyBasics => 'Basic info';

  @override
  String get surveyAge => 'Age';

  @override
  String get surveyAgeHint => 'e.g. 22';

  @override
  String get surveyAgeSuffix => 'years';

  @override
  String get surveyGender => 'Gender';

  @override
  String get surveyCuisines => 'Preferred cuisines';

  @override
  String get surveyMultiSelect => 'You can choose more than one.';

  @override
  String get surveyFavorites => 'Favorite dishes';

  @override
  String get surveyFavoritesHint =>
      'e.g. spicy stir-fried pork, pork cutlet, malatang';

  @override
  String get surveyFavoritesHelper => 'Separate dishes with commas.';

  @override
  String get surveyAdventure => 'Food adventurousness';

  @override
  String get surveyAdventureDesc =>
      '1 means familiar dishes; 10 means you enjoy unusual ingredients and surprising combinations.';

  @override
  String get surveyBudgetSection => 'Budget and cooking';

  @override
  String get surveyBudget => 'Weekly grocery budget';

  @override
  String get surveyHomeMeals => 'Meals you usually cook at home (choose any)';

  @override
  String get surveyBudgetHint => 'e.g. 30000';

  @override
  String get surveyBudgetSuffix => 'KRW';

  @override
  String get surveyBudgetHelper =>
      'About how much you plan to spend on groceries this week. Used as a guide for the weekly meal plan.';

  @override
  String get surveySkill => 'Cooking skill';

  @override
  String get surveySkillDesc =>
      '1 means even simple cooking is hard; 10 means you can make complex dishes on your own.';

  @override
  String get surveyHealthSection => 'Health and diet';

  @override
  String get surveyGoalsHelp => 'Choose what you care about in your meals.';

  @override
  String get surveyAllergens => 'Allergens';

  @override
  String get surveyAllergensHint => 'e.g. peanuts, shrimp';

  @override
  String get surveyListHelper => 'Separate ingredients with commas.';

  @override
  String get surveyAvoid => 'Ingredients to avoid';

  @override
  String get surveyAvoidHint => 'e.g. cilantro, eggplant';

  @override
  String get surveyHealthNote => 'Health note';

  @override
  String get surveyHealthNoteHint => 'e.g. Spicy food upsets my stomach.';

  @override
  String get surveyHealthNoteHelper =>
      'Only write meal conditions you want used for suggestions.';

  @override
  String get surveyClear => 'Clear survey';

  @override
  String get surveyNoAnswer => 'No answer';

  @override
  String surveyScore(int score) {
    return '$score pts';
  }

  @override
  String get settingsTitle => 'Settings';

  @override
  String get myLoadError => 'Couldn\'t load My page.';

  @override
  String get myStatSaved => 'Bookmarked';

  @override
  String get myStatWritten => 'My posts';

  @override
  String get myAccount => 'Account';

  @override
  String get myPreferences => 'Preferences';

  @override
  String get myAllergies => 'Allergies';

  @override
  String get myCookingLevel => 'Cooking level';

  @override
  String get myStatCooked => 'Meals cooked';

  @override
  String get myRecommendSection => 'Personalized meal ideas';

  @override
  String get profileEdit => 'Edit profile';

  @override
  String get myStatNotLinked => 'Not linked yet';

  @override
  String get mySurveyEditDesc =>
      'You can edit your saved food preferences and diet.';

  @override
  String get mySurveyStartDesc =>
      'Your age, favorite foods and diet are used for meal ideas.';

  @override
  String get mySurveyEdit => 'Edit survey';

  @override
  String get mySurveyStart => 'Start survey';

  @override
  String get myRecommendInfo => 'Info used for meal ideas';

  @override
  String get myAnswersDesc => 'See your saved answers.';

  @override
  String get myAnswersEmptyDesc => 'Save the survey to see your answers here.';

  @override
  String myAgeValue(String value) {
    return '$value years old';
  }

  @override
  String myBudgetValue(String value) {
    return '$value KRW';
  }

  @override
  String myScoreValue(String value) {
    return '$value / 10';
  }

  @override
  String get myAnswersNone =>
      'No saved answers yet. Tell us your preferences and diet in the survey.';

  @override
  String get profilePhotoError =>
      'Can\'t open this photo. Please choose another one.';

  @override
  String get profileSaved => 'Profile saved.';

  @override
  String get profileSaveError =>
      'Couldn\'t save your profile. Please try again.';

  @override
  String get profileSave => 'Save profile';

  @override
  String get profilePhoto => 'Profile photo';

  @override
  String get commonLoading => 'Loading…';

  @override
  String get profilePickPhoto => 'Choose photo';

  @override
  String get profileRemovePhoto => 'Remove photo';

  @override
  String get profileBio => 'One-line bio (optional)';

  @override
  String get recLoadFirst => 'Please load your saved info first.';

  @override
  String get recNeedSurvey => 'Please save the preference survey first.';

  @override
  String get recNeedIngredient => 'Add at least one usable ingredient.';

  @override
  String get recContextError =>
      'Couldn\'t load your saved ingredients and survey. Check the storage format and connection.';

  @override
  String get recNoteTooLong =>
      'Extra requests must be 500 characters or fewer.';

  @override
  String get recFailed =>
      'Couldn\'t finish the suggestions. Please try again in a moment.';

  @override
  String get recErrSlow =>
      'Suggestions are taking longer than expected. Please try again in a moment.';

  @override
  String get recErrNetwork =>
      'Can\'t reach the server. Check your network and whether the server is running.';

  @override
  String get recErrUnreadable =>
      'Couldn\'t read the suggestions. Please ask again.';

  @override
  String get recErrFormat =>
      'The suggestion response was malformed. Please ask again.';

  @override
  String get recErrAi =>
      'The AI didn\'t send valid suggestions. Please try again.';

  @override
  String get recErrConfig => 'The server needs an API key and a model setting.';

  @override
  String get recErrAuth =>
      'Please check access. You need to log in or set up server authentication.';

  @override
  String get recErrQuota =>
      'The AI usage limit has been reached. Check the server\'s API balance.';

  @override
  String get recErrRate =>
      'Lots of people are using this right now. Please try again in a moment.';

  @override
  String get recErrRequest => 'Please check the request or the API settings.';

  @override
  String get recErrAiTimeout =>
      'The AI server timed out. Please try again in a moment.';

  @override
  String get recErrServer =>
      'The suggestion server had a problem. Please try again in a moment.';

  @override
  String get demoErrNetwork =>
      'Demo: The network connection dropped. Please try again.';

  @override
  String get demoErrTimeout => 'Demo: The response timed out.';

  @override
  String get demoErrFormat => 'Demo: The AI response was malformed.';

  @override
  String get demoEggRiceTitle => 'Cozy egg fried rice';

  @override
  String get demoEggRiceSummary => 'A hearty bowl made with egg and rice';

  @override
  String get demoEggRiceReason =>
      'Rice and eggs come together easily in one pan.';

  @override
  String qtyCount(String n) {
    return '$n';
  }

  @override
  String qtyBowls(String n) {
    return '$n bowl(s)';
  }

  @override
  String qtyTbsp(String n) {
    return '$n tbsp';
  }

  @override
  String qtyBlock(String n) {
    return '$n block(s)';
  }

  @override
  String get qtyToTaste => 'A little, to taste';

  @override
  String get qtyPinch => 'A little';

  @override
  String get demoEggRiceStep1 =>
      'Finely chop the onion and beat the eggs in a bowl.';

  @override
  String get demoEggRiceStep2 =>
      'Heat oil in a pan and stir-fry the onion over medium heat until translucent.';

  @override
  String get demoEggRiceStep3 =>
      'Add the eggs and stir until cooked, then add the rice and stir-fry evenly.';

  @override
  String get demoEggRiceStep4 =>
      'Cook the eggs and rice through and season with salt.';

  @override
  String get demoEggRiceTip1 => 'Check how leftover rice was stored first.';

  @override
  String get demoEggRiceTip2 =>
      'If the rice is clumped, gently press it apart with a spatula.';

  @override
  String get demoTofuTitle => 'Golden pan-fried tofu';

  @override
  String get demoTofuSummary => 'A simple dish, crispy outside and soft inside';

  @override
  String get demoTofuReason =>
      'Uses the tofu you have, and the steps are simple — great for beginners.';

  @override
  String get demoTofuStep1 =>
      'Cut the tofu into thick slices and pat them dry with a paper towel.';

  @override
  String get demoTofuStep2 => 'Heat oil in a pan over medium heat.';

  @override
  String get demoTofuStep3 =>
      'Cook both sides until golden. Be careful of splattering oil.';

  @override
  String get demoTofuStep4 => 'Sprinkle a little salt and eat while warm.';

  @override
  String get demoTofuTip1 => 'Drying the tofu means less splattering.';

  @override
  String get demoTofuTip2 =>
      'Flip the tofu once it comes away from the pan easily.';

  @override
  String get demoBowlTitle => 'Soft onion and egg rice bowl';

  @override
  String get demoBowlSummary => 'Sweet onion with tender egg';

  @override
  String get demoBowlReason =>
      'Uses rice, onion and eggs — no special skills needed.';

  @override
  String get demoBowlStep1 => 'Thinly slice the onion and beat the eggs.';

  @override
  String get demoBowlStep2 =>
      'Simmer the water and onion in a small pan until the onion softens.';

  @override
  String get demoBowlStep3 =>
      'Pour in the eggs evenly, cover, and cook through.';

  @override
  String get demoBowlStep4 => 'Season with salt and serve over warm rice.';

  @override
  String get demoBowlTip1 => 'Cook the eggs until no runny parts remain.';

  @override
  String get recipeDetailTitle => 'Today\'s recipe';

  @override
  String recipeMeta(int minutes, int servings, String difficulty) {
    return '$minutes min · serves $servings · $difficulty';
  }

  @override
  String get recipeIngredients => 'Ingredients';

  @override
  String get recipeNeedToBuy => 'Need to get';

  @override
  String get recipeOwnedCheckQty => 'In your kitchen · check the amount';

  @override
  String get recipeSteps => 'Step by step';

  @override
  String recipeProgress(int done, int total) {
    return '$done / $total steps done';
  }

  @override
  String get recipeDone => 'Done! Enjoy your meal.';

  @override
  String get recipeTips => 'Good to know';

  @override
  String get recipeAllergyWarning =>
      'AI suggestions don\'t guarantee allergy safety. Check the ingredients, sauce contents and how the food was stored before cooking.';

  @override
  String get recTitle => 'Today\'s meal';

  @override
  String get recManageContext => 'Ingredients & survey';

  @override
  String get recHeroTitle =>
      'With what\'s in your fridge,\nwhat should we eat today?';

  @override
  String get recHeroBody => 'Find a meal that fits your ingredients and taste.';

  @override
  String get recCheckSaved => 'Please check your saved info';

  @override
  String get recNoteLabel => 'Extra request for today';

  @override
  String get recNoteHint => 'e.g. Something light with few dishes to wash';

  @override
  String get recPrivacy =>
      'When you ask for suggestions, your ingredients and survey answers are sent to the team server and the AI provider.';

  @override
  String get recPreparing => 'Preparing suggestions';

  @override
  String get recAsk => 'Get ideas from my ingredients';

  @override
  String get recDemoBadge => 'Demo mode · no real AI calls';

  @override
  String get recDemoMenu => 'Test demo states';

  @override
  String get recDemoChanged =>
      'Demo state changed. Tap the suggestion button to check.';

  @override
  String get recDemoSuccess => 'Normal suggestions';

  @override
  String get recDemoEmpty => 'No results';

  @override
  String get recDemoNetwork => 'Network failure';

  @override
  String get recDemoTimeout => 'Timeout';

  @override
  String get recDemoMalformed => 'Malformed response';

  @override
  String recFridge(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count items',
      one: '1 item',
    );
    return 'My fridge · $_temp0';
  }

  @override
  String get recManage => 'Manage';

  @override
  String get recNoIngredients =>
      'No saved ingredients. Add some in ingredient management.';

  @override
  String get recNoSurvey => 'No saved survey yet.';

  @override
  String recAllergies(String list) {
    return 'Allergies: $list';
  }

  @override
  String get recNone => 'None';

  @override
  String recDislikes(String list) {
    return 'Avoid: $list';
  }

  @override
  String get recTimeQuestion => 'How much time do you have?';

  @override
  String recMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get recServingsQuestion => 'How many people are eating?';

  @override
  String get recFewer => 'Fewer people';

  @override
  String get recMore => 'More people';

  @override
  String recServings(int count) {
    return 'Serves $count';
  }

  @override
  String get recLoadingTitle => 'Looking at your ingredients and taste';

  @override
  String get recLoadingBody =>
      'Preparing dishes and steps that fit.\nPlease wait a moment.';

  @override
  String get recErrorTitle => 'Suggestions are taking a break';

  @override
  String get recEmptyTitle => 'No dishes match';

  @override
  String get recEmptyBody =>
      'Try allowing more cooking time or adding other ingredients.\nKeep your allergy and diet limits as they are.';

  @override
  String recResultsTitle(int count) {
    return 'Today\'s picks ($count)';
  }

  @override
  String get recMissingNote => 'Missing ingredients are marked separately.';

  @override
  String get recAnother => 'Show other dishes';

  @override
  String recMissing(String list) {
    return 'Need to get: $list';
  }

  @override
  String get recAllOwned => 'You have every ingredient · check the amounts';

  @override
  String get recViewRecipe => 'View recipe →';

  @override
  String get demoStorageError => 'Couldn\'t open app storage.';

  @override
  String get demoConfigError =>
      'Check APP_MODE and API_BASE_URL. A released app needs an HTTPS server address.';

  @override
  String get ctxSaveError => 'Couldn\'t save. Please try again.';

  @override
  String get ctxBadge => 'Input screen for team integration';

  @override
  String get ctxHeading => 'Suggestions use the info you save';

  @override
  String get ctxIngredientName => 'Ingredient name';

  @override
  String get ctxRemoveIngredient => 'Remove ingredient';

  @override
  String get ctxQuantity => 'Amount (e.g. 2, 200g)';

  @override
  String get ctxAddIngredient => 'Add ingredient';

  @override
  String get ctxPreferences => 'My preferences';

  @override
  String get ctxAllergies => 'Allergies';

  @override
  String get ctxAllergiesHint => 'e.g. egg, peanut (comma-separated)';

  @override
  String get ctxAvoidHint => 'e.g. cilantro, mushroom';

  @override
  String get ctxCuisines => 'Preferred cuisines';

  @override
  String get ctxCuisinesHint => 'e.g. Korean, Western';

  @override
  String get ctxDiet => 'Diet';

  @override
  String get ctxSpice => 'Spice level';

  @override
  String get ctxSkill => 'Cooking experience';

  @override
  String get ctxDefaultMinutes => 'Default cooking time';

  @override
  String get ctxDefaultServings => 'Default servings';

  @override
  String get ctxSaveAndBack => 'Save and go back to suggestions';

  @override
  String get ctxRequired => 'Required.';

  @override
  String get settingsAccount => 'Account';

  @override
  String settingsSignedInAs(String name) {
    return 'Signed in as $name';
  }

  @override
  String get settingsLogoutConfirmTitle => 'Log out?';

  @override
  String get settingsLogoutConfirmBody =>
      'You can pick up where you left off when you log in again. Ingredients and survey answers saved on this device are kept.';

  @override
  String get settingsLoggingOut => 'Logging out…';

  @override
  String get fieldComment => 'Comment';

  @override
  String get postImageTooLarge => 'Photos can be up to 5 MB.';

  @override
  String get postImageUnsupported =>
      'Only JPG, PNG and WEBP photos are supported.';

  @override
  String get errCommentDeleteDenied => 'You can only delete your own comments.';

  @override
  String get editorAddPhoto => 'Add photo';

  @override
  String get editorChangePhoto => 'Change photo';

  @override
  String get editorRemovePhoto => 'Remove photo';

  @override
  String get editorPhotoOptional => 'Photo (optional)';

  @override
  String get editorPhotoError =>
      'Couldn\'t load that photo. Please pick another one.';

  @override
  String get postPhoto => 'Post photo';

  @override
  String get postLike => 'Like';

  @override
  String postLikeCount(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count likes',
      one: '1 like',
    );
    return '$_temp0';
  }

  @override
  String get postBookmarkAdd => 'Bookmark';

  @override
  String get postBookmarkRemove => 'Remove bookmark';

  @override
  String get postBookmarked => 'Added to bookmarks.';

  @override
  String get postUnbookmarked => 'Removed from bookmarks.';

  @override
  String commentsTitle(int count) {
    return 'Comments ($count)';
  }

  @override
  String get commentHint => 'Leave a comment';

  @override
  String get commentSend => 'Post';

  @override
  String get commentEmpty => 'No comments yet. Be the first to leave one.';

  @override
  String get commentDeleteTitle => 'Delete this comment?';

  @override
  String get commentDeleteBody => 'Deleted comments can\'t be restored.';

  @override
  String get commentLoadError => 'Couldn\'t load comments.';

  @override
  String get savedPostsTitle => 'Bookmarked posts';

  @override
  String get savedPostsEmpty =>
      'No bookmarked posts yet.\nTap the bookmark on a community post to save it.';

  @override
  String get errImageUpload =>
      'Couldn\'t upload the photo. Please try again in a moment.';

  @override
  String get errSessionExpired =>
      'Your login has expired. Please log in again.';

  @override
  String get errPostGone =>
      'This post was deleted, so the change could not be applied. Please reload the list.';

  @override
  String get ingCategorySeasoning => 'Seasonings';

  @override
  String get ingCategoryVegetable => 'Vegetables';

  @override
  String get ingCategoryFruit => 'Fruit';

  @override
  String get ingCategoryMeat => 'Meat';

  @override
  String get ingCategorySeafood => 'Seafood';

  @override
  String get ingCategoryEggDairy => 'Eggs & dairy';

  @override
  String get ingCategoryGrainNoodle => 'Rice, noodles & bread';

  @override
  String get ingCategoryProcessed => 'Processed foods';

  @override
  String get ingCategoryOther => 'Other';

  @override
  String get ingChangeCategory => 'Change category';

  @override
  String ingCategoryTitle(String name) {
    return 'Category for $name';
  }

  @override
  String ingCategoryAuto(String category) {
    return 'Automatic ($category)';
  }

  @override
  String get ingCategoryChanged => 'Category changed and saved.';

  @override
  String get fieldLoginId => 'ID';

  @override
  String get authLoginIdHint =>
      '4–20 lowercase letters, digits or _ (email also works)';

  @override
  String get validateIdRequired => 'Please enter your ID.';

  @override
  String get validateIdInvalid =>
      'IDs use 4–20 lowercase letters, digits or _.';

  @override
  String get authIdTaken =>
      'This ID is already taken. Please choose another one.';

  @override
  String get authIdNeedsNoConfirm =>
      'ID sign-up needs email confirmation turned off on the server. Please tell the team.';

  @override
  String get authRememberId => 'Remember my ID';

  @override
  String get authPasswordNoRecovery =>
      'A forgotten password can\'t be recovered. If you forget it, sign up with a new ID.';

  @override
  String get planModeOneMeal => 'Today';

  @override
  String get planModeWeek => 'This week';

  @override
  String get planDaysTitle => 'How many days will you cook this week?';

  @override
  String planDaysValue(int days) {
    return '$days d';
  }

  @override
  String planMealsThisWeek(int meals) {
    return '$meals home meals this week';
  }

  @override
  String planBudget(String amount) {
    return 'Grocery budget this week: ₩$amount (guide only)';
  }

  @override
  String get planMainsTitle => 'Pick the main ingredients to buy this week';

  @override
  String get planMainsHelp =>
      'We suggest dishes for what you pick. Extras like onion are added to the shopping list later.';

  @override
  String get planInFridge => 'In your fridge';

  @override
  String get planCustomHint => 'Another main ingredient';

  @override
  String get planAdd => 'Add';

  @override
  String get planRequest => 'Suggest dishes';

  @override
  String get planRequesting => 'Planning your week';

  @override
  String get planChooseTitle => 'Choose the dishes to cook';

  @override
  String planSummary(int dishes, int meals) {
    return '$dishes dishes chosen · $meals home meals this week';
  }

  @override
  String planToBuy(String items) {
    return 'To buy: $items';
  }

  @override
  String get planNothingToBuy => 'Nothing to buy';

  @override
  String get planDemoNote => 'Sample plan (demo mode)';

  @override
  String get planReselect => 'Pick again';

  @override
  String get planGroupMeat => 'Meat';

  @override
  String get planGroupSeafood => 'Seafood';

  @override
  String get planGroupEggBean => 'Eggs & tofu';

  @override
  String get planGroupConvenience => 'Quick';

  @override
  String get planGroupNoodle => 'Noodles & rice cakes';

  @override
  String get planGroupVegetable => 'Vegetables';

  @override
  String get planEmpty => 'No dishes found. Try other main ingredients.';

  @override
  String recRetryIn(int seconds) {
    return 'Try again in ${seconds}s';
  }

  @override
  String get planShoppingOpen => 'View shopping list';

  @override
  String get planShoppingTitle => 'Shopping list';

  @override
  String get planShoppingHelp =>
      'After shopping, check what you actually bought and tap [Put in fridge].';

  @override
  String get planAtHome => 'Have it';

  @override
  String get planAtHomeSection => 'Marked as at home';

  @override
  String get planUndo => 'Undo';

  @override
  String planStaplesNote(String items) {
    return 'Basic seasonings ($items) are assumed to be at home.';
  }

  @override
  String get planCustomBoughtHint => 'Something else you bought';

  @override
  String planPutInFridge(int count) {
    return 'Put in fridge ($count)';
  }

  @override
  String planPutDone(int added, int checked) {
    return 'Added $added and checked $checked in your fridge.';
  }

  @override
  String get planBackToDishes => 'Back to dishes';

  @override
  String get planShoppingEmpty =>
      'Nothing to buy. You can cook with what you have.';

  @override
  String get planRecipe => 'View recipe';

  @override
  String get planRecipeNone =>
      'Couldn\'t make a recipe for this dish. Please pick another.';

  @override
  String get cookedButton => 'I cooked this today';

  @override
  String get cookedDone => 'Saved to My dishes';

  @override
  String get cookedSaveError => 'Couldn\'t save. Please tap again.';

  @override
  String get cookedListTitle => 'My dishes';

  @override
  String get cookedSearchHint => 'Search by dish name';

  @override
  String get cookedEmpty =>
      'No dishes yet. Tap [I cooked this today] under a recipe.';

  @override
  String get cookedNoMatch => 'No matching dishes.';

  @override
  String cookedOn(String date) {
    return 'Cooked on $date';
  }

  @override
  String shareTitle(String title) {
    return 'Cooked today: $title';
  }

  @override
  String get shareAsk => 'Share it with the community?';

  @override
  String get shareAskBody =>
      'We\'ll fill in the title, ingredients and steps. You can pick a photo on the post screen.';

  @override
  String get shareYes => 'Share';

  @override
  String get shareLater => 'Later';

  @override
  String get shareIngredients => '[Ingredients]';

  @override
  String get shareSteps => '[How to cook]';

  @override
  String get cookedShared => 'Shared to the community';
}
