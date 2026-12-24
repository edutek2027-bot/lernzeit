import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/widgets.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:intl/intl.dart' as intl;

import 'app_localizations_de.dart';
import 'app_localizations_en.dart';
import 'app_localizations_tr.dart';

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
  AppLocalizations(String locale) : localeName = intl.Intl.canonicalizedLocale(locale.toString());

  final String localeName;

  static AppLocalizations of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations)!;
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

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
  static const List<Locale> supportedLocales = <Locale>[Locale('de'), Locale('en'), Locale('tr')];

  /// No description provided for @appTitle.
  ///
  /// In en, this message translates to:
  /// **'Lernzeit'**
  String get appTitle;

  /// No description provided for @welcomeTitle.
  ///
  /// In en, this message translates to:
  /// **'Welcome!'**
  String get welcomeTitle;

  /// No description provided for @welcomeSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Ready to learn and play?'**
  String get welcomeSubtitle;

  /// No description provided for @whatIsYourName.
  ///
  /// In en, this message translates to:
  /// **'What is your name?'**
  String get whatIsYourName;

  /// No description provided for @nameHint.
  ///
  /// In en, this message translates to:
  /// **'Type your name'**
  String get nameHint;

  /// No description provided for @chooseAvatar.
  ///
  /// In en, this message translates to:
  /// **'Pick your buddy'**
  String get chooseAvatar;

  /// No description provided for @language.
  ///
  /// In en, this message translates to:
  /// **'Language'**
  String get language;

  /// No description provided for @startButton.
  ///
  /// In en, this message translates to:
  /// **'Let\'s go!'**
  String get startButton;

  /// No description provided for @helloName.
  ///
  /// In en, this message translates to:
  /// **'Hello, {name}!'**
  String helloName(String name);

  /// No description provided for @starCount.
  ///
  /// In en, this message translates to:
  /// **'{count} stars'**
  String starCount(int count);

  /// No description provided for @whatToLearn.
  ///
  /// In en, this message translates to:
  /// **'What do you want to learn today?'**
  String get whatToLearn;

  /// No description provided for @subjectMath.
  ///
  /// In en, this message translates to:
  /// **'Math'**
  String get subjectMath;

  /// No description provided for @subjectGerman.
  ///
  /// In en, this message translates to:
  /// **'German'**
  String get subjectGerman;

  /// No description provided for @subjectEnglish.
  ///
  /// In en, this message translates to:
  /// **'English'**
  String get subjectEnglish;

  /// No description provided for @subjectValues.
  ///
  /// In en, this message translates to:
  /// **'Religious Education'**
  String get subjectValues;

  /// No description provided for @levelNumber.
  ///
  /// In en, this message translates to:
  /// **'Level {number}'**
  String levelNumber(int number);

  /// No description provided for @lockedHint.
  ///
  /// In en, this message translates to:
  /// **'Earn at least 1 star in the level before to unlock this one.'**
  String get lockedHint;

  /// No description provided for @levelMath1.
  ///
  /// In en, this message translates to:
  /// **'Counting & adding up to 10'**
  String get levelMath1;

  /// No description provided for @levelMath2.
  ///
  /// In en, this message translates to:
  /// **'Taking away up to 10'**
  String get levelMath2;

  /// No description provided for @levelMath3.
  ///
  /// In en, this message translates to:
  /// **'Plus & minus up to 20'**
  String get levelMath3;

  /// No description provided for @levelMath4.
  ///
  /// In en, this message translates to:
  /// **'Plus & minus up to 100'**
  String get levelMath4;

  /// No description provided for @levelMath5.
  ///
  /// In en, this message translates to:
  /// **'Times tables'**
  String get levelMath5;

  /// No description provided for @levelMath6.
  ///
  /// In en, this message translates to:
  /// **'Dividing'**
  String get levelMath6;

  /// No description provided for @levelVocab1.
  ///
  /// In en, this message translates to:
  /// **'Animals'**
  String get levelVocab1;

  /// No description provided for @levelVocab2.
  ///
  /// In en, this message translates to:
  /// **'Fruit & food'**
  String get levelVocab2;

  /// No description provided for @levelVocab3.
  ///
  /// In en, this message translates to:
  /// **'Colours'**
  String get levelVocab3;

  /// No description provided for @levelVocab4.
  ///
  /// In en, this message translates to:
  /// **'Numbers'**
  String get levelVocab4;

  /// No description provided for @levelVocab5.
  ///
  /// In en, this message translates to:
  /// **'School & family'**
  String get levelVocab5;

  /// No description provided for @levelValues1.
  ///
  /// In en, this message translates to:
  /// **'Honesty'**
  String get levelValues1;

  /// No description provided for @levelValues2.
  ///
  /// In en, this message translates to:
  /// **'Helping & sharing'**
  String get levelValues2;

  /// No description provided for @levelValues3.
  ///
  /// In en, this message translates to:
  /// **'Respect & kindness'**
  String get levelValues3;

  /// No description provided for @levelValues4.
  ///
  /// In en, this message translates to:
  /// **'Thankfulness & patience'**
  String get levelValues4;

  /// No description provided for @levelValues5.
  ///
  /// In en, this message translates to:
  /// **'Religions & festivals'**
  String get levelValues5;

  /// No description provided for @questionProgress.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String questionProgress(int current, int total);

  /// No description provided for @promptCalculate.
  ///
  /// In en, this message translates to:
  /// **'What is the answer?'**
  String get promptCalculate;

  /// No description provided for @promptWhatIsThis.
  ///
  /// In en, this message translates to:
  /// **'What is this called?'**
  String get promptWhatIsThis;

  /// No description provided for @promptWhichPicture.
  ///
  /// In en, this message translates to:
  /// **'Which picture matches?'**
  String get promptWhichPicture;

  /// No description provided for @promptWhatWouldYouDo.
  ///
  /// In en, this message translates to:
  /// **'What is the right thing to do?'**
  String get promptWhatWouldYouDo;

  /// No description provided for @feedbackCorrect.
  ///
  /// In en, this message translates to:
  /// **'Great job!'**
  String get feedbackCorrect;

  /// No description provided for @feedbackWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite. The answer is: {answer}'**
  String feedbackWrong(String answer);

  /// No description provided for @next.
  ///
  /// In en, this message translates to:
  /// **'Next'**
  String get next;

  /// No description provided for @finish.
  ///
  /// In en, this message translates to:
  /// **'Finish'**
  String get finish;

  /// No description provided for @listen.
  ///
  /// In en, this message translates to:
  /// **'Listen'**
  String get listen;

  /// No description provided for @resultGreat.
  ///
  /// In en, this message translates to:
  /// **'Amazing!'**
  String get resultGreat;

  /// No description provided for @resultGood.
  ///
  /// In en, this message translates to:
  /// **'Well done!'**
  String get resultGood;

  /// No description provided for @resultTryAgain.
  ///
  /// In en, this message translates to:
  /// **'Keep practising!'**
  String get resultTryAgain;

  /// No description provided for @resultScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String resultScore(int correct, int total);

  /// No description provided for @playAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get playAgain;

  /// No description provided for @backToLevels.
  ///
  /// In en, this message translates to:
  /// **'Back to levels'**
  String get backToLevels;

  /// No description provided for @quitQuizTitle.
  ///
  /// In en, this message translates to:
  /// **'Stop playing?'**
  String get quitQuizTitle;

  /// No description provided for @quitQuizText.
  ///
  /// In en, this message translates to:
  /// **'Your answers in this round will not be saved.'**
  String get quitQuizText;

  /// No description provided for @stay.
  ///
  /// In en, this message translates to:
  /// **'Keep playing'**
  String get stay;

  /// No description provided for @quit.
  ///
  /// In en, this message translates to:
  /// **'Stop'**
  String get quit;

  /// No description provided for @parentArea.
  ///
  /// In en, this message translates to:
  /// **'Parent area'**
  String get parentArea;

  /// No description provided for @parentGateTitle.
  ///
  /// In en, this message translates to:
  /// **'For grown-ups only'**
  String get parentGateTitle;

  /// No description provided for @parentGateQuestion.
  ///
  /// In en, this message translates to:
  /// **'Please solve: {a} × {b} = ?'**
  String parentGateQuestion(int a, int b);

  /// No description provided for @parentGateWrong.
  ///
  /// In en, this message translates to:
  /// **'That is not right. Please try again.'**
  String get parentGateWrong;

  /// No description provided for @check.
  ///
  /// In en, this message translates to:
  /// **'Check'**
  String get check;

  /// No description provided for @createPin.
  ///
  /// In en, this message translates to:
  /// **'Create a 4-digit parent PIN'**
  String get createPin;

  /// No description provided for @confirmPin.
  ///
  /// In en, this message translates to:
  /// **'Enter the PIN again'**
  String get confirmPin;

  /// No description provided for @enterPin.
  ///
  /// In en, this message translates to:
  /// **'Enter parent PIN'**
  String get enterPin;

  /// No description provided for @pinMismatch.
  ///
  /// In en, this message translates to:
  /// **'The PINs do not match. Please start again.'**
  String get pinMismatch;

  /// No description provided for @wrongPin.
  ///
  /// In en, this message translates to:
  /// **'Wrong PIN.'**
  String get wrongPin;

  /// No description provided for @pinLocked.
  ///
  /// In en, this message translates to:
  /// **'Too many attempts. Please wait {seconds} seconds.'**
  String pinLocked(int seconds);

  /// No description provided for @dashboardTitle.
  ///
  /// In en, this message translates to:
  /// **'Parent dashboard'**
  String get dashboardTitle;

  /// No description provided for @progressTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning progress'**
  String get progressTitle;

  /// No description provided for @starsOfMax.
  ///
  /// In en, this message translates to:
  /// **'{stars} / {max} stars'**
  String starsOfMax(int stars, int max);

  /// No description provided for @screenTime.
  ///
  /// In en, this message translates to:
  /// **'Screen time'**
  String get screenTime;

  /// No description provided for @dailyLimit.
  ///
  /// In en, this message translates to:
  /// **'Daily limit'**
  String get dailyLimit;

  /// No description provided for @minutesShort.
  ///
  /// In en, this message translates to:
  /// **'{count} min'**
  String minutesShort(int count);

  /// No description provided for @unlimited.
  ///
  /// In en, this message translates to:
  /// **'No limit'**
  String get unlimited;

  /// No description provided for @usedToday.
  ///
  /// In en, this message translates to:
  /// **'Used today: {minutes} min'**
  String usedToday(int minutes);

  /// No description provided for @settings.
  ///
  /// In en, this message translates to:
  /// **'Settings'**
  String get settings;

  /// No description provided for @readAloud.
  ///
  /// In en, this message translates to:
  /// **'Read questions aloud'**
  String get readAloud;

  /// No description provided for @changePin.
  ///
  /// In en, this message translates to:
  /// **'Change PIN'**
  String get changePin;

  /// No description provided for @resetProgress.
  ///
  /// In en, this message translates to:
  /// **'Reset learning progress'**
  String get resetProgress;

  /// No description provided for @resetProgressConfirm.
  ///
  /// In en, this message translates to:
  /// **'All stars will be deleted. Continue?'**
  String get resetProgressConfirm;

  /// No description provided for @deleteAllData.
  ///
  /// In en, this message translates to:
  /// **'Delete all data'**
  String get deleteAllData;

  /// No description provided for @deleteAllDataConfirm.
  ///
  /// In en, this message translates to:
  /// **'The profile, progress and settings will be deleted from this device. Continue?'**
  String get deleteAllDataConfirm;

  /// No description provided for @cancel.
  ///
  /// In en, this message translates to:
  /// **'Cancel'**
  String get cancel;

  /// No description provided for @confirm.
  ///
  /// In en, this message translates to:
  /// **'Yes, continue'**
  String get confirm;

  /// No description provided for @done.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get done;

  /// No description provided for @privacyTitle.
  ///
  /// In en, this message translates to:
  /// **'Privacy'**
  String get privacyTitle;

  /// No description provided for @privacyNote.
  ///
  /// In en, this message translates to:
  /// **'Lernzeit works completely offline. It has no ads, no in-app purchases, no tracking and no accounts. All data stays only on this device.'**
  String get privacyNote;

  /// No description provided for @breakTitle.
  ///
  /// In en, this message translates to:
  /// **'Time for a break!'**
  String get breakTitle;

  /// No description provided for @breakText.
  ///
  /// In en, this message translates to:
  /// **'You learned a lot today. See you tomorrow!'**
  String get breakText;

  /// No description provided for @exitParentArea.
  ///
  /// In en, this message translates to:
  /// **'Leave parent area'**
  String get exitParentArea;

  /// No description provided for @myProfile.
  ///
  /// In en, this message translates to:
  /// **'My profile'**
  String get myProfile;

  /// No description provided for @editProfile.
  ///
  /// In en, this message translates to:
  /// **'Edit my profile'**
  String get editProfile;

  /// No description provided for @styleTheme.
  ///
  /// In en, this message translates to:
  /// **'Colour theme'**
  String get styleTheme;

  /// No description provided for @appearance.
  ///
  /// In en, this message translates to:
  /// **'Brightness'**
  String get appearance;

  /// No description provided for @appearanceSystem.
  ///
  /// In en, this message translates to:
  /// **'Automatic'**
  String get appearanceSystem;

  /// No description provided for @appearanceLight.
  ///
  /// In en, this message translates to:
  /// **'Light'**
  String get appearanceLight;

  /// No description provided for @appearanceDark.
  ///
  /// In en, this message translates to:
  /// **'Dark'**
  String get appearanceDark;

  /// No description provided for @paletteClassic.
  ///
  /// In en, this message translates to:
  /// **'Rainbow'**
  String get paletteClassic;

  /// No description provided for @paletteForest.
  ///
  /// In en, this message translates to:
  /// **'Forest'**
  String get paletteForest;

  /// No description provided for @paletteSpace.
  ///
  /// In en, this message translates to:
  /// **'Space'**
  String get paletteSpace;

  /// No description provided for @paletteOcean.
  ///
  /// In en, this message translates to:
  /// **'Ocean'**
  String get paletteOcean;

  /// No description provided for @palettePastel.
  ///
  /// In en, this message translates to:
  /// **'Pastel'**
  String get palettePastel;

  /// No description provided for @fontTitle.
  ///
  /// In en, this message translates to:
  /// **'Font'**
  String get fontTitle;

  /// No description provided for @fontStandard.
  ///
  /// In en, this message translates to:
  /// **'Standard'**
  String get fontStandard;

  /// No description provided for @fontSchool.
  ///
  /// In en, this message translates to:
  /// **'School print'**
  String get fontSchool;

  /// No description provided for @fontDyslexic.
  ///
  /// In en, this message translates to:
  /// **'Dyslexia-friendly'**
  String get fontDyslexic;

  /// No description provided for @fontSample.
  ///
  /// In en, this message translates to:
  /// **'The cat plays with a red ball.'**
  String get fontSample;

  /// No description provided for @textSize.
  ///
  /// In en, this message translates to:
  /// **'Text size'**
  String get textSize;

  /// No description provided for @textSizeSmall.
  ///
  /// In en, this message translates to:
  /// **'Small'**
  String get textSizeSmall;

  /// No description provided for @textSizeNormal.
  ///
  /// In en, this message translates to:
  /// **'Normal'**
  String get textSizeNormal;

  /// No description provided for @textSizeLarge.
  ///
  /// In en, this message translates to:
  /// **'Large'**
  String get textSizeLarge;

  /// No description provided for @textSizeExtraLarge.
  ///
  /// In en, this message translates to:
  /// **'Extra large'**
  String get textSizeExtraLarge;

  /// No description provided for @ageLevel.
  ///
  /// In en, this message translates to:
  /// **'School stage'**
  String get ageLevel;

  /// No description provided for @ageLevelPrimary.
  ///
  /// In en, this message translates to:
  /// **'Primary school (6–10)'**
  String get ageLevelPrimary;

  /// No description provided for @ageLevelSecondary.
  ///
  /// In en, this message translates to:
  /// **'Middle school (11–14)'**
  String get ageLevelSecondary;

  /// No description provided for @storiesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories'**
  String get storiesTitle;

  /// No description provided for @storiesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen and read along'**
  String get storiesSubtitle;

  /// No description provided for @storyAges.
  ///
  /// In en, this message translates to:
  /// **'Ages {min}–{max}'**
  String storyAges(int min, int max);

  /// No description provided for @storyMinutes.
  ///
  /// In en, this message translates to:
  /// **'{minutes} min'**
  String storyMinutes(int minutes);

  /// No description provided for @storyOnDevice.
  ///
  /// In en, this message translates to:
  /// **'On this device'**
  String get storyOnDevice;

  /// No description provided for @storyDownload.
  ///
  /// In en, this message translates to:
  /// **'Download'**
  String get storyDownload;

  /// No description provided for @storyDownloaded.
  ///
  /// In en, this message translates to:
  /// **'Downloaded'**
  String get storyDownloaded;

  /// No description provided for @storyDownloading.
  ///
  /// In en, this message translates to:
  /// **'Downloading…'**
  String get storyDownloading;

  /// No description provided for @storyDownloadFailed.
  ///
  /// In en, this message translates to:
  /// **'Download failed. Please check the internet connection.'**
  String get storyDownloadFailed;

  /// No description provided for @storyRemoveDownload.
  ///
  /// In en, this message translates to:
  /// **'Remove download'**
  String get storyRemoveDownload;

  /// No description provided for @storyCompleted.
  ///
  /// In en, this message translates to:
  /// **'Finished'**
  String get storyCompleted;

  /// No description provided for @storyNoneForLanguage.
  ///
  /// In en, this message translates to:
  /// **'There are no stories in this language yet.'**
  String get storyNoneForLanguage;

  /// No description provided for @playerPlay.
  ///
  /// In en, this message translates to:
  /// **'Play'**
  String get playerPlay;

  /// No description provided for @playerPause.
  ///
  /// In en, this message translates to:
  /// **'Pause'**
  String get playerPause;

  /// No description provided for @playerBack10.
  ///
  /// In en, this message translates to:
  /// **'Back 10 seconds'**
  String get playerBack10;

  /// No description provided for @playerForward10.
  ///
  /// In en, this message translates to:
  /// **'Forward 10 seconds'**
  String get playerForward10;

  /// No description provided for @playerSpeed.
  ///
  /// In en, this message translates to:
  /// **'Speed'**
  String get playerSpeed;

  /// No description provided for @playerShowText.
  ///
  /// In en, this message translates to:
  /// **'Show text'**
  String get playerShowText;

  /// No description provided for @playerHideText.
  ///
  /// In en, this message translates to:
  /// **'Hide text'**
  String get playerHideText;

  /// No description provided for @storyFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'The end!'**
  String get storyFinishedTitle;

  /// No description provided for @storyFinishedText.
  ///
  /// In en, this message translates to:
  /// **'You earned a star for this story.'**
  String get storyFinishedText;

  /// No description provided for @storyListenAgain.
  ///
  /// In en, this message translates to:
  /// **'Listen again'**
  String get storyListenAgain;

  /// No description provided for @storyVoiceFallback.
  ///
  /// In en, this message translates to:
  /// **'The recording could not be loaded, so the device voice is reading the story.'**
  String get storyVoiceFallback;

  /// No description provided for @soundTitle.
  ///
  /// In en, this message translates to:
  /// **'Sounds'**
  String get soundTitle;

  /// No description provided for @musicSetting.
  ///
  /// In en, this message translates to:
  /// **'Background music'**
  String get musicSetting;

  /// No description provided for @effectsSetting.
  ///
  /// In en, this message translates to:
  /// **'Reward and effect sounds'**
  String get effectsSetting;

  /// No description provided for @memoryTitle.
  ///
  /// In en, this message translates to:
  /// **'Memory game'**
  String get memoryTitle;

  /// No description provided for @memorySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Match pictures and words'**
  String get memorySubtitle;

  /// No description provided for @memoryLearnLanguage.
  ///
  /// In en, this message translates to:
  /// **'Which language do you want to learn?'**
  String get memoryLearnLanguage;

  /// No description provided for @memoryChooseBoard.
  ///
  /// In en, this message translates to:
  /// **'How many cards?'**
  String get memoryChooseBoard;

  /// No description provided for @memoryBoardEasy.
  ///
  /// In en, this message translates to:
  /// **'Easy'**
  String get memoryBoardEasy;

  /// No description provided for @memoryBoardMedium.
  ///
  /// In en, this message translates to:
  /// **'Medium'**
  String get memoryBoardMedium;

  /// No description provided for @memoryBoardHard.
  ///
  /// In en, this message translates to:
  /// **'Hard'**
  String get memoryBoardHard;

  /// No description provided for @memoryCards.
  ///
  /// In en, this message translates to:
  /// **'{count} cards'**
  String memoryCards(int count);

  /// No description provided for @memoryMoves.
  ///
  /// In en, this message translates to:
  /// **'Moves: {count}'**
  String memoryMoves(int count);

  /// No description provided for @memoryPairs.
  ///
  /// In en, this message translates to:
  /// **'Pairs: {found}/{total}'**
  String memoryPairs(int found, int total);

  /// No description provided for @memoryHowTo.
  ///
  /// In en, this message translates to:
  /// **'Find each picture and its word!'**
  String get memoryHowTo;

  /// No description provided for @memoryWellDone.
  ///
  /// In en, this message translates to:
  /// **'Great! You found all the pairs!'**
  String get memoryWellDone;

  /// No description provided for @memoryResult.
  ///
  /// In en, this message translates to:
  /// **'{moves} moves · {seconds} seconds'**
  String memoryResult(int moves, int seconds);

  /// No description provided for @memoryBackToPacks.
  ///
  /// In en, this message translates to:
  /// **'Back to word packs'**
  String get memoryBackToPacks;

  /// No description provided for @badgesTitle.
  ///
  /// In en, this message translates to:
  /// **'My badges'**
  String get badgesTitle;

  /// No description provided for @badgeNew.
  ///
  /// In en, this message translates to:
  /// **'New badge!'**
  String get badgeNew;

  /// No description provided for @badgeLocked.
  ///
  /// In en, this message translates to:
  /// **'Not earned yet'**
  String get badgeLocked;

  /// No description provided for @badgeProgress.
  ///
  /// In en, this message translates to:
  /// **'{value} / {threshold}'**
  String badgeProgress(int value, int threshold);

  /// No description provided for @storiesAndGames.
  ///
  /// In en, this message translates to:
  /// **'Stories & games'**
  String get storiesAndGames;

  /// No description provided for @memoryGamesDone.
  ///
  /// In en, this message translates to:
  /// **'Memory games: {count}'**
  String memoryGamesDone(int count);

  /// No description provided for @storiesDone.
  ///
  /// In en, this message translates to:
  /// **'Stories finished: {count}'**
  String storiesDone(int count);

  /// No description provided for @contentUpdateTitle.
  ///
  /// In en, this message translates to:
  /// **'New content'**
  String get contentUpdateTitle;

  /// No description provided for @contentUpdateButton.
  ///
  /// In en, this message translates to:
  /// **'Check for new content'**
  String get contentUpdateButton;

  /// No description provided for @contentChecking.
  ///
  /// In en, this message translates to:
  /// **'Checking for new content…'**
  String get contentChecking;

  /// No description provided for @contentUpToDate.
  ///
  /// In en, this message translates to:
  /// **'Everything is up to date.'**
  String get contentUpToDate;

  /// No description provided for @contentUpdated.
  ///
  /// In en, this message translates to:
  /// **'New: {stories} stories, {packs} word packs, {weeks} weekly topics.'**
  String contentUpdated(int stories, int packs, int weeks);

  /// No description provided for @contentOffline.
  ///
  /// In en, this message translates to:
  /// **'No internet connection. The existing content keeps working.'**
  String get contentOffline;

  /// No description provided for @contentFailed.
  ///
  /// In en, this message translates to:
  /// **'The update did not work right now. The existing content keeps working.'**
  String get contentFailed;

  /// No description provided for @contentNeedsAppUpdate.
  ///
  /// In en, this message translates to:
  /// **'New content needs a newer version of the app.'**
  String get contentNeedsAppUpdate;

  /// No description provided for @contentLastChecked.
  ///
  /// In en, this message translates to:
  /// **'Last checked: {date}'**
  String contentLastChecked(String date);

  /// No description provided for @contentNeverChecked.
  ///
  /// In en, this message translates to:
  /// **'Not checked yet.'**
  String get contentNeverChecked;

  /// No description provided for @contentAutoNote.
  ///
  /// In en, this message translates to:
  /// **'With internet, the app checks for new stories and word packs once a day.'**
  String get contentAutoNote;

  /// No description provided for @prophetStoriesTitle.
  ///
  /// In en, this message translates to:
  /// **'Stories of the Prophets'**
  String get prophetStoriesTitle;

  /// No description provided for @prophetStoriesSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Listen and read along'**
  String get prophetStoriesSubtitle;

  /// No description provided for @musicOn.
  ///
  /// In en, this message translates to:
  /// **'Turn music on'**
  String get musicOn;

  /// No description provided for @musicOff.
  ///
  /// In en, this message translates to:
  /// **'Turn music off'**
  String get musicOff;

  /// No description provided for @introWelcomeBack.
  ///
  /// In en, this message translates to:
  /// **'Welcome back, {name}!'**
  String introWelcomeBack(String name);

  /// No description provided for @introTagline.
  ///
  /// In en, this message translates to:
  /// **'Learning is fun!'**
  String get introTagline;

  /// No description provided for @introSkip.
  ///
  /// In en, this message translates to:
  /// **'Tap to start'**
  String get introSkip;

  /// No description provided for @schoolTitle.
  ///
  /// In en, this message translates to:
  /// **'School'**
  String get schoolTitle;

  /// No description provided for @schoolSubtitle.
  ///
  /// In en, this message translates to:
  /// **'Weekly topics by curriculum'**
  String get schoolSubtitle;

  /// No description provided for @chooseGradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Which grade are you in?'**
  String get chooseGradeTitle;

  /// No description provided for @gradeVolksschule.
  ///
  /// In en, this message translates to:
  /// **'Volksschule (primary)'**
  String get gradeVolksschule;

  /// No description provided for @gradeMittelschule.
  ///
  /// In en, this message translates to:
  /// **'Mittelschule (middle school)'**
  String get gradeMittelschule;

  /// No description provided for @gradeTitle.
  ///
  /// In en, this message translates to:
  /// **'Grade'**
  String get gradeTitle;

  /// No description provided for @gradeChange.
  ///
  /// In en, this message translates to:
  /// **'Change grade'**
  String get gradeChange;

  /// No description provided for @noCoursesForGrade.
  ///
  /// In en, this message translates to:
  /// **'There is no content for this grade yet.'**
  String get noCoursesForGrade;

  /// No description provided for @schoolWeek.
  ///
  /// In en, this message translates to:
  /// **'School week {week}'**
  String schoolWeek(int week);

  /// No description provided for @thisWeek.
  ///
  /// In en, this message translates to:
  /// **'This week'**
  String get thisWeek;

  /// No description provided for @schoolYearNotStarted.
  ///
  /// In en, this message translates to:
  /// **'The school year starts on {date}.'**
  String schoolYearNotStarted(String date);

  /// No description provided for @schoolYearOver.
  ///
  /// In en, this message translates to:
  /// **'The school year is over. Happy holidays!'**
  String get schoolYearOver;

  /// No description provided for @holidayNow.
  ///
  /// In en, this message translates to:
  /// **'Holidays now: {name}'**
  String holidayNow(String name);

  /// No description provided for @noTopicThisWeek.
  ///
  /// In en, this message translates to:
  /// **'There is no topic for this week yet.'**
  String get noTopicThisWeek;

  /// No description provided for @byWeek.
  ///
  /// In en, this message translates to:
  /// **'By week'**
  String get byWeek;

  /// No description provided for @byTopic.
  ///
  /// In en, this message translates to:
  /// **'By topic'**
  String get byTopic;

  /// No description provided for @searchTopic.
  ///
  /// In en, this message translates to:
  /// **'Search topics'**
  String get searchTopic;

  /// No description provided for @noTopicFound.
  ///
  /// In en, this message translates to:
  /// **'No matching topic.'**
  String get noTopicFound;

  /// No description provided for @goalsTitle.
  ///
  /// In en, this message translates to:
  /// **'This week I will learn'**
  String get goalsTitle;

  /// No description provided for @materialsTitle.
  ///
  /// In en, this message translates to:
  /// **'Learning material'**
  String get materialsTitle;

  /// No description provided for @kindReadingText.
  ///
  /// In en, this message translates to:
  /// **'Reading text'**
  String get kindReadingText;

  /// No description provided for @kindConcept.
  ///
  /// In en, this message translates to:
  /// **'Concept'**
  String get kindConcept;

  /// No description provided for @kindStory.
  ///
  /// In en, this message translates to:
  /// **'Audio story'**
  String get kindStory;

  /// No description provided for @kindMemory.
  ///
  /// In en, this message translates to:
  /// **'Memory game'**
  String get kindMemory;

  /// No description provided for @conceptTapToReveal.
  ///
  /// In en, this message translates to:
  /// **'Tap for the explanation'**
  String get conceptTapToReveal;

  /// No description provided for @contentNotAvailable.
  ///
  /// In en, this message translates to:
  /// **'This content is not loaded yet.'**
  String get contentNotAvailable;

  /// No description provided for @textLanguage.
  ///
  /// In en, this message translates to:
  /// **'Text language'**
  String get textLanguage;

  /// No description provided for @otherTopics.
  ///
  /// In en, this message translates to:
  /// **'Other topics'**
  String get otherTopics;

  /// No description provided for @curriculumSource.
  ///
  /// In en, this message translates to:
  /// **'Curriculum: {name}'**
  String curriculumSource(String name);

  /// No description provided for @materialsDone.
  ///
  /// In en, this message translates to:
  /// **'{done}/{total} done'**
  String materialsDone(int done, int total);

  /// No description provided for @weekRange.
  ///
  /// In en, this message translates to:
  /// **'{from} – {to}'**
  String weekRange(String from, String to);

  /// No description provided for @readingFinishedTitle.
  ///
  /// In en, this message translates to:
  /// **'Well read!'**
  String get readingFinishedTitle;

  /// No description provided for @readingFinishedText.
  ///
  /// In en, this message translates to:
  /// **'You finished this text.'**
  String get readingFinishedText;

  /// No description provided for @exercisesTitle.
  ///
  /// In en, this message translates to:
  /// **'Exercises'**
  String get exercisesTitle;

  /// No description provided for @exercisesCount.
  ///
  /// In en, this message translates to:
  /// **'{count} exercises'**
  String exercisesCount(int count);

  /// No description provided for @exerciseProgress.
  ///
  /// In en, this message translates to:
  /// **'Exercise {current} of {total}'**
  String exerciseProgress(int current, int total);

  /// No description provided for @trueLabel.
  ///
  /// In en, this message translates to:
  /// **'True'**
  String get trueLabel;

  /// No description provided for @falseLabel.
  ///
  /// In en, this message translates to:
  /// **'False'**
  String get falseLabel;

  /// No description provided for @matchingHint.
  ///
  /// In en, this message translates to:
  /// **'Tap an item on the left, then its partner on the right.'**
  String get matchingHint;

  /// No description provided for @matchingWrongPair.
  ///
  /// In en, this message translates to:
  /// **'These do not match. Try again!'**
  String get matchingWrongPair;

  /// No description provided for @exercisesStart.
  ///
  /// In en, this message translates to:
  /// **'Start exercises'**
  String get exercisesStart;

  /// No description provided for @retryMistakes.
  ///
  /// In en, this message translates to:
  /// **'Practise mistakes'**
  String get retryMistakes;

  /// No description provided for @backToWeek.
  ///
  /// In en, this message translates to:
  /// **'Back to the week'**
  String get backToWeek;

  /// No description provided for @shortsTitle.
  ///
  /// In en, this message translates to:
  /// **'Shorts'**
  String get shortsTitle;

  /// No description provided for @shortUnavailable.
  ///
  /// In en, this message translates to:
  /// **'The video cannot be loaded right now. It needs internet – everything else keeps working.'**
  String get shortUnavailable;

  /// No description provided for @shortSeconds.
  ///
  /// In en, this message translates to:
  /// **'{seconds} s'**
  String shortSeconds(int seconds);

  /// No description provided for @shortReplay.
  ///
  /// In en, this message translates to:
  /// **'Watch again'**
  String get shortReplay;

  /// No description provided for @chooseSubjectTitle.
  ///
  /// In en, this message translates to:
  /// **'What would you like to learn?'**
  String get chooseSubjectTitle;

  /// No description provided for @recommended.
  ///
  /// In en, this message translates to:
  /// **'Recommended'**
  String get recommended;

  /// No description provided for @chooseLaterHint.
  ///
  /// In en, this message translates to:
  /// **'You can change this any time later.'**
  String get chooseLaterHint;

  /// No description provided for @changeSubject.
  ///
  /// In en, this message translates to:
  /// **'Change subject'**
  String get changeSubject;

  /// No description provided for @allSubjects.
  ///
  /// In en, this message translates to:
  /// **'Show everything'**
  String get allSubjects;

  /// No description provided for @allWeeks.
  ///
  /// In en, this message translates to:
  /// **'All weeks'**
  String get allWeeks;

  /// No description provided for @weekPlanGoals.
  ///
  /// In en, this message translates to:
  /// **'This week you will learn'**
  String get weekPlanGoals;

  /// No description provided for @phaseLearn.
  ///
  /// In en, this message translates to:
  /// **'Learn'**
  String get phaseLearn;

  /// No description provided for @phaseLearnHint.
  ///
  /// In en, this message translates to:
  /// **'Read and listen'**
  String get phaseLearnHint;

  /// No description provided for @phasePractice.
  ///
  /// In en, this message translates to:
  /// **'Practise'**
  String get phasePractice;

  /// No description provided for @phasePracticeHint.
  ///
  /// In en, this message translates to:
  /// **'Check yourself'**
  String get phasePracticeHint;

  /// No description provided for @phaseQuiz.
  ///
  /// In en, this message translates to:
  /// **'Quiz game'**
  String get phaseQuiz;

  /// No description provided for @phaseQuizHint.
  ///
  /// In en, this message translates to:
  /// **'Fast and fun'**
  String get phaseQuizHint;

  /// No description provided for @phaseCheck.
  ///
  /// In en, this message translates to:
  /// **'Goal check'**
  String get phaseCheck;

  /// No description provided for @phaseCheckHint.
  ///
  /// In en, this message translates to:
  /// **'Can you do it now?'**
  String get phaseCheckHint;

  /// No description provided for @continuePlan.
  ///
  /// In en, this message translates to:
  /// **'Continue'**
  String get continuePlan;

  /// No description provided for @learnFinished.
  ///
  /// In en, this message translates to:
  /// **'Great reading! 📖'**
  String get learnFinished;

  /// No description provided for @moreAboutTopic.
  ///
  /// In en, this message translates to:
  /// **'Everything about this topic'**
  String get moreAboutTopic;

  /// No description provided for @quizGetReady.
  ///
  /// In en, this message translates to:
  /// **'Ready?'**
  String get quizGetReady;

  /// No description provided for @quizQuestionOf.
  ///
  /// In en, this message translates to:
  /// **'Question {current} of {total}'**
  String quizQuestionOf(int current, int total);

  /// No description provided for @quizPoints.
  ///
  /// In en, this message translates to:
  /// **'{points} points'**
  String quizPoints(int points);

  /// No description provided for @quizStreak.
  ///
  /// In en, this message translates to:
  /// **'{count} in a row!'**
  String quizStreak(int count);

  /// No description provided for @quizTimeUp.
  ///
  /// In en, this message translates to:
  /// **'Time\'s up!'**
  String get quizTimeUp;

  /// No description provided for @quizCorrect.
  ///
  /// In en, this message translates to:
  /// **'Correct!'**
  String get quizCorrect;

  /// No description provided for @quizWrong.
  ///
  /// In en, this message translates to:
  /// **'Not quite'**
  String get quizWrong;

  /// No description provided for @quizScore.
  ///
  /// In en, this message translates to:
  /// **'{correct} of {total} correct'**
  String quizScore(int correct, int total);

  /// No description provided for @quizAgain.
  ///
  /// In en, this message translates to:
  /// **'Play again'**
  String get quizAgain;

  /// No description provided for @goalReached.
  ///
  /// In en, this message translates to:
  /// **'Goal reached!'**
  String get goalReached;

  /// No description provided for @goalAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost there – have another look at the topic.'**
  String get goalAlmost;

  /// No description provided for @selfCheckTitle.
  ///
  /// In en, this message translates to:
  /// **'Can you do this?'**
  String get selfCheckTitle;

  /// No description provided for @selfCheckYes.
  ///
  /// In en, this message translates to:
  /// **'Yes, sure'**
  String get selfCheckYes;

  /// No description provided for @selfCheckSome.
  ///
  /// In en, this message translates to:
  /// **'A little'**
  String get selfCheckSome;

  /// No description provided for @selfCheckNo.
  ///
  /// In en, this message translates to:
  /// **'Not yet'**
  String get selfCheckNo;

  /// No description provided for @selfCheckSave.
  ///
  /// In en, this message translates to:
  /// **'Done'**
  String get selfCheckSave;

  /// No description provided for @noTopicYet.
  ///
  /// In en, this message translates to:
  /// **'There are no weekly topics for your class yet.'**
  String get noTopicYet;

  /// No description provided for @shareWeek.
  ///
  /// In en, this message translates to:
  /// **'Share'**
  String get shareWeek;

  /// No description provided for @shareCopied.
  ///
  /// In en, this message translates to:
  /// **'Text copied – you can paste it now.'**
  String get shareCopied;

  /// No description provided for @kindInfo.
  ///
  /// In en, this message translates to:
  /// **'From the teacher'**
  String get kindInfo;

  /// No description provided for @kindLink.
  ///
  /// In en, this message translates to:
  /// **'Research'**
  String get kindLink;

  /// No description provided for @kindWorksheet.
  ///
  /// In en, this message translates to:
  /// **'Worksheet'**
  String get kindWorksheet;

  /// No description provided for @worksheetTasks.
  ///
  /// In en, this message translates to:
  /// **'{count, plural, =1{1 task} other{{count} tasks}}'**
  String worksheetTasks(int count);

  /// No description provided for @conceptsTitle.
  ///
  /// In en, this message translates to:
  /// **'Key terms'**
  String get conceptsTitle;

  /// No description provided for @questionsTitle.
  ///
  /// In en, this message translates to:
  /// **'Questions on the topic'**
  String get questionsTitle;

  /// No description provided for @questionsHint.
  ///
  /// In en, this message translates to:
  /// **'To think about and talk over in class.'**
  String get questionsHint;

  /// No description provided for @researchTitle.
  ///
  /// In en, this message translates to:
  /// **'Research it yourself'**
  String get researchTitle;

  /// No description provided for @openLinkTitle.
  ///
  /// In en, this message translates to:
  /// **'Open the web page?'**
  String get openLinkTitle;

  /// No description provided for @openLinkBody.
  ///
  /// In en, this message translates to:
  /// **'You are leaving Lernzeit to open {host}. Best ask an adult if that is okay.'**
  String openLinkBody(String host);

  /// No description provided for @openLinkOk.
  ///
  /// In en, this message translates to:
  /// **'Open'**
  String get openLinkOk;

  /// No description provided for @linkFailed.
  ///
  /// In en, this message translates to:
  /// **'The link could not be opened.'**
  String get linkFailed;

  /// No description provided for @worksheetAnswer.
  ///
  /// In en, this message translates to:
  /// **'Your answer'**
  String get worksheetAnswer;

  /// No description provided for @worksheetPdf.
  ///
  /// In en, this message translates to:
  /// **'PDF to print'**
  String get worksheetPdf;

  /// No description provided for @worksheetShare.
  ///
  /// In en, this message translates to:
  /// **'Share answers'**
  String get worksheetShare;

  /// No description provided for @letterJourney.
  ///
  /// In en, this message translates to:
  /// **'Letter journey'**
  String get letterJourney;

  /// No description provided for @letterJourneySubtitle.
  ///
  /// In en, this message translates to:
  /// **'Get to know letters, hear them and read'**
  String get letterJourneySubtitle;

  /// No description provided for @letterStationMeet.
  ///
  /// In en, this message translates to:
  /// **'Get to know'**
  String get letterStationMeet;

  /// No description provided for @letterStationListen.
  ///
  /// In en, this message translates to:
  /// **'Sound detective'**
  String get letterStationListen;

  /// No description provided for @letterStationFind.
  ///
  /// In en, this message translates to:
  /// **'Catch the letter'**
  String get letterStationFind;

  /// No description provided for @letterStationSyllables.
  ///
  /// In en, this message translates to:
  /// **'Syllable swing'**
  String get letterStationSyllables;

  /// No description provided for @letterStationRead.
  ///
  /// In en, this message translates to:
  /// **'Read & listen'**
  String get letterStationRead;

  /// No description provided for @letterSoundAs.
  ///
  /// In en, this message translates to:
  /// **'{letter} as in {word}'**
  String letterSoundAs(String letter, String word);

  /// No description provided for @letterWordsWith.
  ///
  /// In en, this message translates to:
  /// **'Words with {letter}'**
  String letterWordsWith(String letter);

  /// No description provided for @letterListenTask.
  ///
  /// In en, this message translates to:
  /// **'Where do you hear the {letter}?'**
  String letterListenTask(String letter);

  /// No description provided for @letterPosStart.
  ///
  /// In en, this message translates to:
  /// **'Start'**
  String get letterPosStart;

  /// No description provided for @letterPosMiddle.
  ///
  /// In en, this message translates to:
  /// **'Middle'**
  String get letterPosMiddle;

  /// No description provided for @letterPosEnd.
  ///
  /// In en, this message translates to:
  /// **'End'**
  String get letterPosEnd;

  /// No description provided for @letterFindTask.
  ///
  /// In en, this message translates to:
  /// **'Find every {upper} and {lower}!'**
  String letterFindTask(String upper, String lower);

  /// No description provided for @syllableJoin.
  ///
  /// In en, this message translates to:
  /// **'Join!'**
  String get syllableJoin;

  /// No description provided for @syllableWhich.
  ///
  /// In en, this message translates to:
  /// **'Which syllable do you hear?'**
  String get syllableWhich;

  /// No description provided for @readPickPicture.
  ///
  /// In en, this message translates to:
  /// **'Read the word. Which picture fits?'**
  String get readPickPicture;

  /// No description provided for @readAloudTask.
  ///
  /// In en, this message translates to:
  /// **'Read the word aloud. Then listen to check.'**
  String get readAloudTask;

  /// No description provided for @readRight.
  ///
  /// In en, this message translates to:
  /// **'I read it right'**
  String get readRight;

  /// No description provided for @readAgain.
  ///
  /// In en, this message translates to:
  /// **'Again'**
  String get readAgain;

  /// No description provided for @letterDone.
  ///
  /// In en, this message translates to:
  /// **'Letter done!'**
  String get letterDone;

  /// No description provided for @letterNext.
  ///
  /// In en, this message translates to:
  /// **'Keep going – next letter: {letter}'**
  String letterNext(String letter);

  /// No description provided for @letterStationPractice.
  ///
  /// In en, this message translates to:
  /// **'Reading practice'**
  String get letterStationPractice;

  /// No description provided for @practiceCarpet.
  ///
  /// In en, this message translates to:
  /// **'Syllable carpet'**
  String get practiceCarpet;

  /// No description provided for @practiceNew.
  ///
  /// In en, this message translates to:
  /// **'New with {letter}'**
  String practiceNew(String letter);

  /// No description provided for @practiceRepeat.
  ///
  /// In en, this message translates to:
  /// **'Repeat'**
  String get practiceRepeat;

  /// No description provided for @practiceHint.
  ///
  /// In en, this message translates to:
  /// **'Read each word aloud. Tap it to hear if you were right. Read a few words every day – at home too!'**
  String get practiceHint;

  /// No description provided for @practiceShare.
  ///
  /// In en, this message translates to:
  /// **'Share the reading list for home'**
  String get practiceShare;

  /// No description provided for @practiceDone.
  ///
  /// In en, this message translates to:
  /// **'Done reading'**
  String get practiceDone;

  /// No description provided for @letterFindOne.
  ///
  /// In en, this message translates to:
  /// **'Find every {letter}!'**
  String letterFindOne(String letter);

  /// No description provided for @letterStationTrace.
  ///
  /// In en, this message translates to:
  /// **'Trace'**
  String get letterStationTrace;

  /// No description provided for @traceTask.
  ///
  /// In en, this message translates to:
  /// **'Trace {letter} with your finger. Start at the green dot and follow the arrow.'**
  String traceTask(String letter);

  /// No description provided for @mascotHello.
  ///
  /// In en, this message translates to:
  /// **'Hi {name}! I\'m your learning panda.'**
  String mascotHello(String name);

  /// No description provided for @mascotHi.
  ///
  /// In en, this message translates to:
  /// **'Hi! I\'m your learning panda.'**
  String get mascotHi;

  /// No description provided for @subjectHintReligion.
  ///
  /// In en, this message translates to:
  /// **'Faith, stories & values'**
  String get subjectHintReligion;

  /// No description provided for @subjectHintMath.
  ///
  /// In en, this message translates to:
  /// **'Numbers & sums'**
  String get subjectHintMath;

  /// No description provided for @subjectHintGerman.
  ///
  /// In en, this message translates to:
  /// **'Letters, reading & writing'**
  String get subjectHintGerman;

  /// No description provided for @subjectHintEnglish.
  ///
  /// In en, this message translates to:
  /// **'First words & songs'**
  String get subjectHintEnglish;

  /// No description provided for @tapWordToListen.
  ///
  /// In en, this message translates to:
  /// **'Tap the word to hear it.'**
  String get tapWordToListen;

  /// No description provided for @canMeet.
  ///
  /// In en, this message translates to:
  /// **'I know the letter {letter}.'**
  String canMeet(String letter);

  /// No description provided for @canListen.
  ///
  /// In en, this message translates to:
  /// **'I can hear where {letter} is in a word.'**
  String canListen(String letter);

  /// No description provided for @canFind.
  ///
  /// In en, this message translates to:
  /// **'I can find {letter} among other letters.'**
  String canFind(String letter);

  /// No description provided for @canTrace.
  ///
  /// In en, this message translates to:
  /// **'I can write {letter} the right way.'**
  String canTrace(String letter);

  /// No description provided for @canSyllables.
  ///
  /// In en, this message translates to:
  /// **'I can read syllables with {letter}.'**
  String canSyllables(String letter);

  /// No description provided for @canRead.
  ///
  /// In en, this message translates to:
  /// **'I can read words with {letter}.'**
  String canRead(String letter);

  /// No description provided for @canPractice.
  ///
  /// In en, this message translates to:
  /// **'I read words aloud at home.'**
  String get canPractice;

  /// No description provided for @lernstandTitle.
  ///
  /// In en, this message translates to:
  /// **'I can do this already'**
  String get lernstandTitle;

  /// No description provided for @lernstandDone.
  ///
  /// In en, this message translates to:
  /// **'done'**
  String get lernstandDone;

  /// No description provided for @lernstandPractising.
  ///
  /// In en, this message translates to:
  /// **'practising'**
  String get lernstandPractising;

  /// No description provided for @lernstandNotStarted.
  ///
  /// In en, this message translates to:
  /// **'not started yet'**
  String get lernstandNotStarted;

  /// No description provided for @lernstandSelf.
  ///
  /// In en, this message translates to:
  /// **'How I rate myself'**
  String get lernstandSelf;

  /// No description provided for @lernstandShare.
  ///
  /// In en, this message translates to:
  /// **'Share progress'**
  String get lernstandShare;

  /// No description provided for @lernstandCount.
  ///
  /// In en, this message translates to:
  /// **'{done} of {total} letters done!'**
  String lernstandCount(int done, int total);

  /// No description provided for @lernstandHowWell.
  ///
  /// In en, this message translates to:
  /// **'How well can you do this? Tap a face.'**
  String get lernstandHowWell;

  /// No description provided for @lernstandApp.
  ///
  /// In en, this message translates to:
  /// **'In the app'**
  String get lernstandApp;

  /// No description provided for @lernstandNotPractised.
  ///
  /// In en, this message translates to:
  /// **'Not practised yet'**
  String get lernstandNotPractised;

  /// No description provided for @lernstandOpen.
  ///
  /// In en, this message translates to:
  /// **'I can do this already – my progress'**
  String get lernstandOpen;

  /// No description provided for @rateNotYet.
  ///
  /// In en, this message translates to:
  /// **'Not yet.'**
  String get rateNotYet;

  /// No description provided for @rateAlmost.
  ///
  /// In en, this message translates to:
  /// **'Almost!'**
  String get rateAlmost;

  /// No description provided for @rateCanDo.
  ///
  /// In en, this message translates to:
  /// **'I can do it!'**
  String get rateCanDo;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  Future<AppLocalizations> load(Locale locale) {
    return SynchronousFuture<AppLocalizations>(lookupAppLocalizations(locale));
  }

  @override
  bool isSupported(Locale locale) => <String>['de', 'en', 'tr'].contains(locale.languageCode);

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}

AppLocalizations lookupAppLocalizations(Locale locale) {
  // Lookup logic when only language code is specified.
  switch (locale.languageCode) {
    case 'de':
      return AppLocalizationsDe();
    case 'en':
      return AppLocalizationsEn();
    case 'tr':
      return AppLocalizationsTr();
  }

  throw FlutterError(
    'AppLocalizations.delegate failed to load unsupported locale "$locale". This is likely '
    'an issue with the localizations generation tool. Please file an issue '
    'on GitHub with a reproducible sample app and the gen-l10n configuration '
    'that was used.',
  );
}
