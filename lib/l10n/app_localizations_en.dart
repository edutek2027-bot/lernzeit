// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for English (`en`).
class AppLocalizationsEn extends AppLocalizations {
  AppLocalizationsEn([String locale = 'en']) : super(locale);

  @override
  String get appTitle => 'Lernzeit';

  @override
  String get welcomeTitle => 'Welcome!';

  @override
  String get welcomeSubtitle => 'Ready to learn and play?';

  @override
  String get whatIsYourName => 'What is your name?';

  @override
  String get nameHint => 'Type your name';

  @override
  String get chooseAvatar => 'Pick your buddy';

  @override
  String get language => 'Language';

  @override
  String get startButton => 'Let\'s go!';

  @override
  String helloName(String name) {
    return 'Hello, $name!';
  }

  @override
  String starCount(int count) {
    return '$count stars';
  }

  @override
  String get whatToLearn => 'What do you want to learn today?';

  @override
  String get subjectMath => 'Math';

  @override
  String get subjectGerman => 'German';

  @override
  String get subjectEnglish => 'English';

  @override
  String get subjectValues => 'Religious Education';

  @override
  String levelNumber(int number) {
    return 'Level $number';
  }

  @override
  String get lockedHint => 'Earn at least 1 star in the level before to unlock this one.';

  @override
  String get levelMath1 => 'Counting & adding up to 10';

  @override
  String get levelMath2 => 'Taking away up to 10';

  @override
  String get levelMath3 => 'Plus & minus up to 20';

  @override
  String get levelMath4 => 'Plus & minus up to 100';

  @override
  String get levelMath5 => 'Times tables';

  @override
  String get levelMath6 => 'Dividing';

  @override
  String get levelVocab1 => 'Animals';

  @override
  String get levelVocab2 => 'Fruit & food';

  @override
  String get levelVocab3 => 'Colours';

  @override
  String get levelVocab4 => 'Numbers';

  @override
  String get levelVocab5 => 'School & family';

  @override
  String get levelValues1 => 'Honesty';

  @override
  String get levelValues2 => 'Helping & sharing';

  @override
  String get levelValues3 => 'Respect & kindness';

  @override
  String get levelValues4 => 'Thankfulness & patience';

  @override
  String get levelValues5 => 'Religions & festivals';

  @override
  String questionProgress(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String get promptCalculate => 'What is the answer?';

  @override
  String get promptWhatIsThis => 'What is this called?';

  @override
  String get promptWhichPicture => 'Which picture matches?';

  @override
  String get promptWhatWouldYouDo => 'What is the right thing to do?';

  @override
  String get feedbackCorrect => 'Great job!';

  @override
  String feedbackWrong(String answer) {
    return 'Not quite. The answer is: $answer';
  }

  @override
  String get next => 'Next';

  @override
  String get finish => 'Finish';

  @override
  String get listen => 'Listen';

  @override
  String get resultGreat => 'Amazing!';

  @override
  String get resultGood => 'Well done!';

  @override
  String get resultTryAgain => 'Keep practising!';

  @override
  String resultScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get playAgain => 'Play again';

  @override
  String get backToLevels => 'Back to levels';

  @override
  String get quitQuizTitle => 'Stop playing?';

  @override
  String get quitQuizText => 'Your answers in this round will not be saved.';

  @override
  String get stay => 'Keep playing';

  @override
  String get quit => 'Stop';

  @override
  String get parentArea => 'Parent area';

  @override
  String get parentGateTitle => 'For grown-ups only';

  @override
  String parentGateQuestion(int a, int b) {
    return 'Please solve: $a × $b = ?';
  }

  @override
  String get parentGateWrong => 'That is not right. Please try again.';

  @override
  String get check => 'Check';

  @override
  String get createPin => 'Create a 4-digit parent PIN';

  @override
  String get confirmPin => 'Enter the PIN again';

  @override
  String get enterPin => 'Enter parent PIN';

  @override
  String get pinMismatch => 'The PINs do not match. Please start again.';

  @override
  String get wrongPin => 'Wrong PIN.';

  @override
  String pinLocked(int seconds) {
    return 'Too many attempts. Please wait $seconds seconds.';
  }

  @override
  String get dashboardTitle => 'Parent dashboard';

  @override
  String get progressTitle => 'Learning progress';

  @override
  String starsOfMax(int stars, int max) {
    return '$stars / $max stars';
  }

  @override
  String get screenTime => 'Screen time';

  @override
  String get dailyLimit => 'Daily limit';

  @override
  String minutesShort(int count) {
    return '$count min';
  }

  @override
  String get unlimited => 'No limit';

  @override
  String usedToday(int minutes) {
    return 'Used today: $minutes min';
  }

  @override
  String get settings => 'Settings';

  @override
  String get readAloud => 'Read questions aloud';

  @override
  String get changePin => 'Change PIN';

  @override
  String get resetProgress => 'Reset learning progress';

  @override
  String get resetProgressConfirm => 'All stars will be deleted. Continue?';

  @override
  String get deleteAllData => 'Delete all data';

  @override
  String get deleteAllDataConfirm =>
      'The profile, progress and settings will be deleted from this device. Continue?';

  @override
  String get cancel => 'Cancel';

  @override
  String get confirm => 'Yes, continue';

  @override
  String get done => 'Done';

  @override
  String get privacyTitle => 'Privacy';

  @override
  String get privacyNote =>
      'Lernzeit works completely offline. It has no ads, no in-app purchases, no tracking and no accounts. All data stays only on this device.';

  @override
  String get breakTitle => 'Time for a break!';

  @override
  String get breakText => 'You learned a lot today. See you tomorrow!';

  @override
  String get exitParentArea => 'Leave parent area';

  @override
  String get myProfile => 'My profile';

  @override
  String get editProfile => 'Edit my profile';

  @override
  String get styleTheme => 'Colour theme';

  @override
  String get appearance => 'Brightness';

  @override
  String get appearanceSystem => 'Automatic';

  @override
  String get appearanceLight => 'Light';

  @override
  String get appearanceDark => 'Dark';

  @override
  String get paletteClassic => 'Rainbow';

  @override
  String get paletteForest => 'Forest';

  @override
  String get paletteSpace => 'Space';

  @override
  String get paletteOcean => 'Ocean';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get fontTitle => 'Font';

  @override
  String get fontStandard => 'Standard';

  @override
  String get fontSchool => 'School print';

  @override
  String get fontDyslexic => 'Dyslexia-friendly';

  @override
  String get fontSample => 'The cat plays with a red ball.';

  @override
  String get textSize => 'Text size';

  @override
  String get textSizeSmall => 'Small';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Large';

  @override
  String get textSizeExtraLarge => 'Extra large';

  @override
  String get ageLevel => 'School stage';

  @override
  String get ageLevelPrimary => 'Primary school (6–10)';

  @override
  String get ageLevelSecondary => 'Middle school (11–14)';

  @override
  String get storiesTitle => 'Stories';

  @override
  String get storiesSubtitle => 'Listen and read along';

  @override
  String storyAges(int min, int max) {
    return 'Ages $min–$max';
  }

  @override
  String storyMinutes(int minutes) {
    return '$minutes min';
  }

  @override
  String get storyOnDevice => 'On this device';

  @override
  String get storyDownload => 'Download';

  @override
  String get storyDownloaded => 'Downloaded';

  @override
  String get storyDownloading => 'Downloading…';

  @override
  String get storyDownloadFailed => 'Download failed. Please check the internet connection.';

  @override
  String get storyRemoveDownload => 'Remove download';

  @override
  String get storyCompleted => 'Finished';

  @override
  String get storyNoneForLanguage => 'There are no stories in this language yet.';

  @override
  String get playerPlay => 'Play';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerBack10 => 'Back 10 seconds';

  @override
  String get playerForward10 => 'Forward 10 seconds';

  @override
  String get playerSpeed => 'Speed';

  @override
  String get playerShowText => 'Show text';

  @override
  String get playerHideText => 'Hide text';

  @override
  String get storyFinishedTitle => 'The end!';

  @override
  String get storyFinishedText => 'You earned a star for this story.';

  @override
  String get storyListenAgain => 'Listen again';

  @override
  String get storyVoiceFallback =>
      'The recording could not be loaded, so the device voice is reading the story.';

  @override
  String get soundTitle => 'Sounds';

  @override
  String get musicSetting => 'Background music';

  @override
  String get effectsSetting => 'Reward and effect sounds';

  @override
  String get memoryTitle => 'Memory game';

  @override
  String get memorySubtitle => 'Match pictures and words';

  @override
  String get memoryLearnLanguage => 'Which language do you want to learn?';

  @override
  String get memoryChooseBoard => 'How many cards?';

  @override
  String get memoryBoardEasy => 'Easy';

  @override
  String get memoryBoardMedium => 'Medium';

  @override
  String get memoryBoardHard => 'Hard';

  @override
  String memoryCards(int count) {
    return '$count cards';
  }

  @override
  String memoryMoves(int count) {
    return 'Moves: $count';
  }

  @override
  String memoryPairs(int found, int total) {
    return 'Pairs: $found/$total';
  }

  @override
  String get memoryHowTo => 'Find each picture and its word!';

  @override
  String get memoryWellDone => 'Great! You found all the pairs!';

  @override
  String memoryResult(int moves, int seconds) {
    return '$moves moves · $seconds seconds';
  }

  @override
  String get memoryBackToPacks => 'Back to word packs';

  @override
  String get badgesTitle => 'My badges';

  @override
  String get badgeNew => 'New badge!';

  @override
  String get badgeLocked => 'Not earned yet';

  @override
  String badgeProgress(int value, int threshold) {
    return '$value / $threshold';
  }

  @override
  String get storiesAndGames => 'Stories & games';

  @override
  String memoryGamesDone(int count) {
    return 'Memory games: $count';
  }

  @override
  String storiesDone(int count) {
    return 'Stories finished: $count';
  }

  @override
  String get contentUpdateTitle => 'New content';

  @override
  String get contentUpdateButton => 'Check for new content';

  @override
  String get contentChecking => 'Checking for new content…';

  @override
  String get contentUpToDate => 'Everything is up to date.';

  @override
  String contentUpdated(int stories, int packs, int weeks) {
    return 'New: $stories stories, $packs word packs, $weeks weekly topics.';
  }

  @override
  String get contentOffline => 'No internet connection. The existing content keeps working.';

  @override
  String get contentFailed =>
      'The update did not work right now. The existing content keeps working.';

  @override
  String get contentNeedsAppUpdate => 'New content needs a newer version of the app.';

  @override
  String contentLastChecked(String date) {
    return 'Last checked: $date';
  }

  @override
  String get contentNeverChecked => 'Not checked yet.';

  @override
  String get contentAutoNote =>
      'With internet, the app checks for new stories and word packs once a day.';

  @override
  String get prophetStoriesTitle => 'Stories of the Prophets';

  @override
  String get prophetStoriesSubtitle => 'Listen and read along';

  @override
  String get musicOn => 'Turn music on';

  @override
  String get musicOff => 'Turn music off';

  @override
  String introWelcomeBack(String name) {
    return 'Welcome back, $name!';
  }

  @override
  String get introTagline => 'Learning is fun!';

  @override
  String get introSkip => 'Tap to start';

  @override
  String get schoolTitle => 'School';

  @override
  String get schoolSubtitle => 'Weekly topics by curriculum';

  @override
  String get chooseGradeTitle => 'Which grade are you in?';

  @override
  String get gradeVolksschule => 'Volksschule (primary)';

  @override
  String get gradeMittelschule => 'Mittelschule (middle school)';

  @override
  String get gradeTitle => 'Grade';

  @override
  String get gradeChange => 'Change grade';

  @override
  String get noCoursesForGrade => 'There is no content for this grade yet.';

  @override
  String schoolWeek(int week) {
    return 'School week $week';
  }

  @override
  String get thisWeek => 'This week';

  @override
  String schoolYearNotStarted(String date) {
    return 'The school year starts on $date.';
  }

  @override
  String get schoolYearOver => 'The school year is over. Happy holidays!';

  @override
  String holidayNow(String name) {
    return 'Holidays now: $name';
  }

  @override
  String get noTopicThisWeek => 'There is no topic for this week yet.';

  @override
  String get byWeek => 'By week';

  @override
  String get byTopic => 'By topic';

  @override
  String get searchTopic => 'Search topics';

  @override
  String get noTopicFound => 'No matching topic.';

  @override
  String get goalsTitle => 'This week I will learn';

  @override
  String get materialsTitle => 'Learning material';

  @override
  String get kindReadingText => 'Reading text';

  @override
  String get kindConcept => 'Concept';

  @override
  String get kindStory => 'Audio story';

  @override
  String get kindMemory => 'Memory game';

  @override
  String get conceptTapToReveal => 'Tap for the explanation';

  @override
  String get contentNotAvailable => 'This content is not loaded yet.';

  @override
  String get textLanguage => 'Text language';

  @override
  String get otherTopics => 'Other topics';

  @override
  String curriculumSource(String name) {
    return 'Curriculum: $name';
  }

  @override
  String materialsDone(int done, int total) {
    return '$done/$total done';
  }

  @override
  String weekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get readingFinishedTitle => 'Well read!';

  @override
  String get readingFinishedText => 'You finished this text.';

  @override
  String get exercisesTitle => 'Exercises';

  @override
  String exercisesCount(int count) {
    return '$count exercises';
  }

  @override
  String exerciseProgress(int current, int total) {
    return 'Exercise $current of $total';
  }

  @override
  String get trueLabel => 'True';

  @override
  String get falseLabel => 'False';

  @override
  String get matchingHint => 'Tap an item on the left, then its partner on the right.';

  @override
  String get matchingWrongPair => 'These do not match. Try again!';

  @override
  String get exercisesStart => 'Start exercises';

  @override
  String get retryMistakes => 'Practise mistakes';

  @override
  String get backToWeek => 'Back to the week';

  @override
  String get shortsTitle => 'Shorts';

  @override
  String get shortUnavailable =>
      'The video cannot be loaded right now. It needs internet – everything else keeps working.';

  @override
  String shortSeconds(int seconds) {
    return '$seconds s';
  }

  @override
  String get shortReplay => 'Watch again';

  @override
  String get chooseSubjectTitle => 'What would you like to learn?';

  @override
  String get recommended => 'Recommended';

  @override
  String get chooseLaterHint => 'You can change this any time later.';

  @override
  String get changeSubject => 'Change subject';

  @override
  String get allSubjects => 'Show everything';

  @override
  String get allWeeks => 'All weeks';

  @override
  String get weekPlanGoals => 'This week you will learn';

  @override
  String get phaseLearn => 'Learn';

  @override
  String get phaseLearnHint => 'Read and listen';

  @override
  String get phasePractice => 'Practise';

  @override
  String get phasePracticeHint => 'Check yourself';

  @override
  String get phaseQuiz => 'Quiz game';

  @override
  String get phaseQuizHint => 'Fast and fun';

  @override
  String get phaseCheck => 'Goal check';

  @override
  String get phaseCheckHint => 'Can you do it now?';

  @override
  String get continuePlan => 'Continue';

  @override
  String get learnFinished => 'Great reading! 📖';

  @override
  String get moreAboutTopic => 'Everything about this topic';

  @override
  String get quizGetReady => 'Ready?';

  @override
  String quizQuestionOf(int current, int total) {
    return 'Question $current of $total';
  }

  @override
  String quizPoints(int points) {
    return '$points points';
  }

  @override
  String quizStreak(int count) {
    return '$count in a row!';
  }

  @override
  String get quizTimeUp => 'Time\'s up!';

  @override
  String get quizCorrect => 'Correct!';

  @override
  String get quizWrong => 'Not quite';

  @override
  String quizScore(int correct, int total) {
    return '$correct of $total correct';
  }

  @override
  String get quizAgain => 'Play again';

  @override
  String get goalReached => 'Goal reached!';

  @override
  String get goalAlmost => 'Almost there – have another look at the topic.';

  @override
  String get selfCheckTitle => 'Can you do this?';

  @override
  String get selfCheckYes => 'Yes, sure';

  @override
  String get selfCheckSome => 'A little';

  @override
  String get selfCheckNo => 'Not yet';

  @override
  String get selfCheckSave => 'Done';

  @override
  String get noTopicYet => 'There are no weekly topics for your class yet.';

  @override
  String get shareWeek => 'Share';

  @override
  String get shareCopied => 'Text copied – you can paste it now.';

  @override
  String get kindInfo => 'From the teacher';

  @override
  String get kindLink => 'Research';

  @override
  String get kindWorksheet => 'Worksheet';

  @override
  String worksheetTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count tasks',
      one: '1 task',
    );
    return '$_temp0';
  }

  @override
  String get conceptsTitle => 'Key terms';

  @override
  String get questionsTitle => 'Questions on the topic';

  @override
  String get questionsHint => 'To think about and talk over in class.';

  @override
  String get researchTitle => 'Research it yourself';

  @override
  String get openLinkTitle => 'Open the web page?';

  @override
  String openLinkBody(String host) {
    return 'You are leaving Lernzeit to open $host. Best ask an adult if that is okay.';
  }

  @override
  String get openLinkOk => 'Open';

  @override
  String get linkFailed => 'The link could not be opened.';

  @override
  String get worksheetAnswer => 'Your answer';

  @override
  String get worksheetPdf => 'PDF to print';

  @override
  String get worksheetShare => 'Share answers';

  @override
  String get letterJourney => 'Letter journey';

  @override
  String get letterJourneySubtitle => 'Get to know letters, hear them and read';

  @override
  String get letterStationMeet => 'Get to know';

  @override
  String get letterStationListen => 'Sound detective';

  @override
  String get letterStationFind => 'Catch the letter';

  @override
  String get letterStationSyllables => 'Syllable swing';

  @override
  String get letterStationRead => 'Read & listen';

  @override
  String letterSoundAs(String letter, String word) {
    return '$letter as in $word';
  }

  @override
  String letterWordsWith(String letter) {
    return 'Words with $letter';
  }

  @override
  String letterListenTask(String letter) {
    return 'Where do you hear the $letter?';
  }

  @override
  String get letterPosStart => 'Start';

  @override
  String get letterPosMiddle => 'Middle';

  @override
  String get letterPosEnd => 'End';

  @override
  String letterFindTask(String upper, String lower) {
    return 'Find every $upper and $lower!';
  }

  @override
  String get syllableJoin => 'Join!';

  @override
  String get syllableWhich => 'Which syllable do you hear?';

  @override
  String get readPickPicture => 'Read the word. Which picture fits?';

  @override
  String get readAloudTask => 'Read the word aloud. Then listen to check.';

  @override
  String get readRight => 'I read it right';

  @override
  String get readAgain => 'Again';

  @override
  String get letterDone => 'Letter done!';

  @override
  String letterNext(String letter) {
    return 'Keep going – next letter: $letter';
  }

  @override
  String get letterStationPractice => 'Reading practice';

  @override
  String get practiceCarpet => 'Syllable carpet';

  @override
  String practiceNew(String letter) {
    return 'New with $letter';
  }

  @override
  String get practiceRepeat => 'Repeat';

  @override
  String get practiceHint =>
      'Read each word aloud. Tap it to hear if you were right. Read a few words every day – at home too!';

  @override
  String get practiceShare => 'Share the reading list for home';

  @override
  String get practiceDone => 'Done reading';

  @override
  String letterFindOne(String letter) {
    return 'Find every $letter!';
  }

  @override
  String get letterStationTrace => 'Trace';

  @override
  String traceTask(String letter) {
    return 'Trace $letter with your finger. Start at the green dot and follow the arrow.';
  }

  @override
  String mascotHello(String name) {
    return 'Hi $name! I\'m your learning panda.';
  }

  @override
  String get mascotHi => 'Hi! I\'m your learning panda.';

  @override
  String get subjectHintReligion => 'Faith, stories & values';

  @override
  String get subjectHintMath => 'Numbers & sums';

  @override
  String get subjectHintGerman => 'Letters, reading & writing';

  @override
  String get subjectHintEnglish => 'First words & songs';

  @override
  String get tapWordToListen => 'Tap the word to hear it.';

  @override
  String canMeet(String letter) {
    return 'I know the letter $letter.';
  }

  @override
  String canListen(String letter) {
    return 'I can hear where $letter is in a word.';
  }

  @override
  String canFind(String letter) {
    return 'I can find $letter among other letters.';
  }

  @override
  String canTrace(String letter) {
    return 'I can write $letter the right way.';
  }

  @override
  String canSyllables(String letter) {
    return 'I can read syllables with $letter.';
  }

  @override
  String canRead(String letter) {
    return 'I can read words with $letter.';
  }

  @override
  String get canPractice => 'I read words aloud at home.';

  @override
  String get lernstandTitle => 'I can do this already';

  @override
  String get lernstandDone => 'done';

  @override
  String get lernstandPractising => 'practising';

  @override
  String get lernstandNotStarted => 'not started yet';

  @override
  String get lernstandSelf => 'How I rate myself';

  @override
  String get lernstandShare => 'Share progress';

  @override
  String lernstandCount(int done, int total) {
    return '$done of $total letters done!';
  }

  @override
  String get lernstandHowWell => 'How well can you do this? Tap a face.';

  @override
  String get lernstandApp => 'In the app';

  @override
  String get lernstandNotPractised => 'Not practised yet';

  @override
  String get lernstandOpen => 'I can do this already – my progress';

  @override
  String get rateNotYet => 'Not yet.';

  @override
  String get rateAlmost => 'Almost!';

  @override
  String get rateCanDo => 'I can do it!';
}
