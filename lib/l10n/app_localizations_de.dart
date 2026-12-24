// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for German (`de`).
class AppLocalizationsDe extends AppLocalizations {
  AppLocalizationsDe([String locale = 'de']) : super(locale);

  @override
  String get appTitle => 'Lernzeit';

  @override
  String get welcomeTitle => 'Willkommen!';

  @override
  String get welcomeSubtitle => 'Bereit zum Lernen und Spielen?';

  @override
  String get whatIsYourName => 'Wie heißt du?';

  @override
  String get nameHint => 'Schreib deinen Namen';

  @override
  String get chooseAvatar => 'Such dir einen Freund aus';

  @override
  String get language => 'Sprache';

  @override
  String get startButton => 'Los geht\'s!';

  @override
  String helloName(String name) {
    return 'Hallo, $name!';
  }

  @override
  String starCount(int count) {
    return '$count Sterne';
  }

  @override
  String get whatToLearn => 'Was möchtest du heute lernen?';

  @override
  String get subjectMath => 'Mathe';

  @override
  String get subjectGerman => 'Deutsch';

  @override
  String get subjectEnglish => 'Englisch';

  @override
  String get subjectValues => 'Religionsunterricht';

  @override
  String levelNumber(int number) {
    return 'Stufe $number';
  }

  @override
  String get lockedHint =>
      'Hol dir mindestens 1 Stern in der Stufe davor, um diese freizuschalten.';

  @override
  String get levelMath1 => 'Zählen & Plus bis 10';

  @override
  String get levelMath2 => 'Minus bis 10';

  @override
  String get levelMath3 => 'Plus & Minus bis 20';

  @override
  String get levelMath4 => 'Plus & Minus bis 100';

  @override
  String get levelMath5 => 'Einmaleins';

  @override
  String get levelMath6 => 'Teilen';

  @override
  String get levelVocab1 => 'Tiere';

  @override
  String get levelVocab2 => 'Obst & Essen';

  @override
  String get levelVocab3 => 'Farben';

  @override
  String get levelVocab4 => 'Zahlen';

  @override
  String get levelVocab5 => 'Schule & Familie';

  @override
  String get levelValues1 => 'Ehrlichkeit';

  @override
  String get levelValues2 => 'Helfen & Teilen';

  @override
  String get levelValues3 => 'Respekt & Freundlichkeit';

  @override
  String get levelValues4 => 'Dankbarkeit & Geduld';

  @override
  String get levelValues5 => 'Religionen & Feste';

  @override
  String questionProgress(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String get promptCalculate => 'Was ist das Ergebnis?';

  @override
  String get promptWhatIsThis => 'Wie heißt das?';

  @override
  String get promptWhichPicture => 'Welches Bild passt?';

  @override
  String get promptWhatWouldYouDo => 'Was ist richtig?';

  @override
  String get feedbackCorrect => 'Super gemacht!';

  @override
  String feedbackWrong(String answer) {
    return 'Fast! Die Antwort ist: $answer';
  }

  @override
  String get next => 'Weiter';

  @override
  String get finish => 'Fertig';

  @override
  String get listen => 'Anhören';

  @override
  String get resultGreat => 'Fantastisch!';

  @override
  String get resultGood => 'Gut gemacht!';

  @override
  String get resultTryAgain => 'Weiter üben!';

  @override
  String resultScore(int correct, int total) {
    return '$correct von $total richtig';
  }

  @override
  String get playAgain => 'Nochmal spielen';

  @override
  String get backToLevels => 'Zurück zu den Stufen';

  @override
  String get quitQuizTitle => 'Aufhören?';

  @override
  String get quitQuizText => 'Die Antworten dieser Runde werden nicht gespeichert.';

  @override
  String get stay => 'Weiterspielen';

  @override
  String get quit => 'Aufhören';

  @override
  String get parentArea => 'Elternbereich';

  @override
  String get parentGateTitle => 'Nur für Erwachsene';

  @override
  String parentGateQuestion(int a, int b) {
    return 'Bitte lösen: $a × $b = ?';
  }

  @override
  String get parentGateWrong => 'Das stimmt nicht. Bitte nochmal versuchen.';

  @override
  String get check => 'Prüfen';

  @override
  String get createPin => 'Lege eine 4-stellige Eltern-PIN fest';

  @override
  String get confirmPin => 'PIN noch einmal eingeben';

  @override
  String get enterPin => 'Eltern-PIN eingeben';

  @override
  String get pinMismatch => 'Die PINs stimmen nicht überein. Bitte neu beginnen.';

  @override
  String get wrongPin => 'Falsche PIN.';

  @override
  String pinLocked(int seconds) {
    return 'Zu viele Versuche. Bitte $seconds Sekunden warten.';
  }

  @override
  String get dashboardTitle => 'Eltern-Übersicht';

  @override
  String get progressTitle => 'Lernfortschritt';

  @override
  String starsOfMax(int stars, int max) {
    return '$stars / $max Sterne';
  }

  @override
  String get screenTime => 'Bildschirmzeit';

  @override
  String get dailyLimit => 'Tageslimit';

  @override
  String minutesShort(int count) {
    return '$count Min.';
  }

  @override
  String get unlimited => 'Kein Limit';

  @override
  String usedToday(int minutes) {
    return 'Heute genutzt: $minutes Min.';
  }

  @override
  String get settings => 'Einstellungen';

  @override
  String get readAloud => 'Fragen vorlesen';

  @override
  String get changePin => 'PIN ändern';

  @override
  String get resetProgress => 'Lernfortschritt zurücksetzen';

  @override
  String get resetProgressConfirm => 'Alle Sterne werden gelöscht. Fortfahren?';

  @override
  String get deleteAllData => 'Alle Daten löschen';

  @override
  String get deleteAllDataConfirm =>
      'Profil, Fortschritt und Einstellungen werden von diesem Gerät gelöscht. Fortfahren?';

  @override
  String get cancel => 'Abbrechen';

  @override
  String get confirm => 'Ja, fortfahren';

  @override
  String get done => 'Fertig';

  @override
  String get privacyTitle => 'Datenschutz';

  @override
  String get privacyNote =>
      'Lernzeit funktioniert komplett offline. Keine Werbung, keine In-App-Käufe, kein Tracking und keine Konten. Alle Daten bleiben nur auf diesem Gerät.';

  @override
  String get breakTitle => 'Zeit für eine Pause!';

  @override
  String get breakText => 'Du hast heute viel gelernt. Bis morgen!';

  @override
  String get exitParentArea => 'Elternbereich verlassen';

  @override
  String get myProfile => 'Mein Profil';

  @override
  String get editProfile => 'Mein Profil bearbeiten';

  @override
  String get styleTheme => 'Farbthema';

  @override
  String get appearance => 'Helligkeit';

  @override
  String get appearanceSystem => 'Automatisch';

  @override
  String get appearanceLight => 'Hell';

  @override
  String get appearanceDark => 'Dunkel';

  @override
  String get paletteClassic => 'Regenbogen';

  @override
  String get paletteForest => 'Wald';

  @override
  String get paletteSpace => 'Weltall';

  @override
  String get paletteOcean => 'Ozean';

  @override
  String get palettePastel => 'Pastell';

  @override
  String get fontTitle => 'Schrift';

  @override
  String get fontStandard => 'Standard';

  @override
  String get fontSchool => 'Grundschrift';

  @override
  String get fontDyslexic => 'Legasthenie-freundlich';

  @override
  String get fontSample => 'Die Katze spielt mit einem roten Ball.';

  @override
  String get textSize => 'Schriftgröße';

  @override
  String get textSizeSmall => 'Klein';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Groß';

  @override
  String get textSizeExtraLarge => 'Sehr groß';

  @override
  String get ageLevel => 'Schulstufe';

  @override
  String get ageLevelPrimary => 'Grundschule (6–10)';

  @override
  String get ageLevelSecondary => 'Mittelstufe (11–14)';

  @override
  String get storiesTitle => 'Geschichten';

  @override
  String get storiesSubtitle => 'Hören und mitlesen';

  @override
  String storyAges(int min, int max) {
    return '$min–$max Jahre';
  }

  @override
  String storyMinutes(int minutes) {
    return '$minutes Min.';
  }

  @override
  String get storyOnDevice => 'Auf dem Gerät';

  @override
  String get storyDownload => 'Herunterladen';

  @override
  String get storyDownloaded => 'Heruntergeladen';

  @override
  String get storyDownloading => 'Wird geladen…';

  @override
  String get storyDownloadFailed => 'Download fehlgeschlagen. Bitte die Internetverbindung prüfen.';

  @override
  String get storyRemoveDownload => 'Download löschen';

  @override
  String get storyCompleted => 'Fertig gehört';

  @override
  String get storyNoneForLanguage => 'In dieser Sprache gibt es noch keine Geschichten.';

  @override
  String get playerPlay => 'Abspielen';

  @override
  String get playerPause => 'Pause';

  @override
  String get playerBack10 => '10 Sekunden zurück';

  @override
  String get playerForward10 => '10 Sekunden vor';

  @override
  String get playerSpeed => 'Tempo';

  @override
  String get playerShowText => 'Text zeigen';

  @override
  String get playerHideText => 'Text ausblenden';

  @override
  String get storyFinishedTitle => 'Ende!';

  @override
  String get storyFinishedText => 'Für diese Geschichte bekommst du einen Stern.';

  @override
  String get storyListenAgain => 'Nochmal hören';

  @override
  String get storyVoiceFallback =>
      'Die Aufnahme konnte nicht geladen werden, darum liest die Gerätestimme vor.';

  @override
  String get soundTitle => 'Töne';

  @override
  String get musicSetting => 'Hintergrundmusik';

  @override
  String get effectsSetting => 'Belohnungs- und Effekttöne';

  @override
  String get memoryTitle => 'Memory';

  @override
  String get memorySubtitle => 'Finde Bild und Wort';

  @override
  String get memoryLearnLanguage => 'Welche Sprache möchtest du lernen?';

  @override
  String get memoryChooseBoard => 'Wie viele Karten?';

  @override
  String get memoryBoardEasy => 'Leicht';

  @override
  String get memoryBoardMedium => 'Mittel';

  @override
  String get memoryBoardHard => 'Schwer';

  @override
  String memoryCards(int count) {
    return '$count Karten';
  }

  @override
  String memoryMoves(int count) {
    return 'Züge: $count';
  }

  @override
  String memoryPairs(int found, int total) {
    return 'Paare: $found/$total';
  }

  @override
  String get memoryHowTo => 'Finde zu jedem Bild das passende Wort!';

  @override
  String get memoryWellDone => 'Super! Du hast alle Paare gefunden!';

  @override
  String memoryResult(int moves, int seconds) {
    return '$moves Züge · $seconds Sekunden';
  }

  @override
  String get memoryBackToPacks => 'Zurück zu den Wortpaketen';

  @override
  String get badgesTitle => 'Meine Abzeichen';

  @override
  String get badgeNew => 'Neues Abzeichen!';

  @override
  String get badgeLocked => 'Noch nicht verdient';

  @override
  String badgeProgress(int value, int threshold) {
    return '$value / $threshold';
  }

  @override
  String get storiesAndGames => 'Geschichten & Spiele';

  @override
  String memoryGamesDone(int count) {
    return 'Memory-Spiele: $count';
  }

  @override
  String storiesDone(int count) {
    return 'Gehörte Geschichten: $count';
  }

  @override
  String get contentUpdateTitle => 'Neue Inhalte';

  @override
  String get contentUpdateButton => 'Nach neuen Inhalten suchen';

  @override
  String get contentChecking => 'Suche nach neuen Inhalten…';

  @override
  String get contentUpToDate => 'Alles ist aktuell.';

  @override
  String contentUpdated(int stories, int packs, int weeks) {
    return 'Neu: $stories Geschichten, $packs Wortpakete, $weeks Wochenthemen.';
  }

  @override
  String get contentOffline =>
      'Keine Internetverbindung. Die vorhandenen Inhalte funktionieren weiter.';

  @override
  String get contentFailed =>
      'Die Aktualisierung hat gerade nicht geklappt. Die vorhandenen Inhalte funktionieren weiter.';

  @override
  String get contentNeedsAppUpdate =>
      'Für die neuen Inhalte wird eine neuere App-Version benötigt.';

  @override
  String contentLastChecked(String date) {
    return 'Zuletzt geprüft: $date';
  }

  @override
  String get contentNeverChecked => 'Noch nicht geprüft.';

  @override
  String get contentAutoNote =>
      'Mit Internet sucht die App einmal am Tag nach neuen Geschichten und Wortpaketen.';

  @override
  String get prophetStoriesTitle => 'Prophetengeschichten';

  @override
  String get prophetStoriesSubtitle => 'Hören und mitlesen';

  @override
  String get musicOn => 'Musik einschalten';

  @override
  String get musicOff => 'Musik ausschalten';

  @override
  String introWelcomeBack(String name) {
    return 'Schön, dass du wieder da bist, $name!';
  }

  @override
  String get introTagline => 'Lernen macht Spaß!';

  @override
  String get introSkip => 'Tippen zum Starten';

  @override
  String get schoolTitle => 'Schule';

  @override
  String get schoolSubtitle => 'Wochenthemen nach Lehrplan';

  @override
  String get chooseGradeTitle => 'In welche Klasse gehst du?';

  @override
  String get gradeVolksschule => 'Volksschule';

  @override
  String get gradeMittelschule => 'Mittelschule';

  @override
  String get gradeTitle => 'Klasse';

  @override
  String get gradeChange => 'Klasse ändern';

  @override
  String get noCoursesForGrade => 'Für diese Klasse gibt es noch keine Inhalte.';

  @override
  String schoolWeek(int week) {
    return '$week. Schulwoche';
  }

  @override
  String get thisWeek => 'Diese Woche';

  @override
  String schoolYearNotStarted(String date) {
    return 'Das Schuljahr beginnt am $date.';
  }

  @override
  String get schoolYearOver => 'Das Schuljahr ist vorbei. Schöne Ferien!';

  @override
  String holidayNow(String name) {
    return 'Jetzt sind Ferien: $name';
  }

  @override
  String get noTopicThisWeek => 'Für diese Woche gibt es noch kein Thema.';

  @override
  String get byWeek => 'Nach Woche';

  @override
  String get byTopic => 'Nach Thema';

  @override
  String get searchTopic => 'Thema suchen';

  @override
  String get noTopicFound => 'Kein passendes Thema gefunden.';

  @override
  String get goalsTitle => 'Das lerne ich diese Woche';

  @override
  String get materialsTitle => 'Lernmaterial';

  @override
  String get kindReadingText => 'Lesetext';

  @override
  String get kindConcept => 'Begriff';

  @override
  String get kindStory => 'Hörgeschichte';

  @override
  String get kindMemory => 'Memory';

  @override
  String get conceptTapToReveal => 'Tippen für die Erklärung';

  @override
  String get contentNotAvailable => 'Dieser Inhalt ist noch nicht geladen.';

  @override
  String get textLanguage => 'Textsprache';

  @override
  String get otherTopics => 'Weitere Themen';

  @override
  String curriculumSource(String name) {
    return 'Lehrplan: $name';
  }

  @override
  String materialsDone(int done, int total) {
    return '$done/$total erledigt';
  }

  @override
  String weekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get readingFinishedTitle => 'Gut gelesen!';

  @override
  String get readingFinishedText => 'Du hast diesen Text geschafft.';

  @override
  String get exercisesTitle => 'Übungen';

  @override
  String exercisesCount(int count) {
    return '$count Übungen';
  }

  @override
  String exerciseProgress(int current, int total) {
    return 'Übung $current von $total';
  }

  @override
  String get trueLabel => 'Richtig';

  @override
  String get falseLabel => 'Falsch';

  @override
  String get matchingHint => 'Tippe links ein Feld an und dann rechts das passende.';

  @override
  String get matchingWrongPair => 'Das passt nicht zusammen. Versuch es noch einmal!';

  @override
  String get exercisesStart => 'Übungen starten';

  @override
  String get retryMistakes => 'Fehler wiederholen';

  @override
  String get backToWeek => 'Zurück zur Woche';

  @override
  String get shortsTitle => 'Shorts';

  @override
  String get shortUnavailable =>
      'Das Video kann gerade nicht geladen werden. Dafür braucht es Internet – alles andere funktioniert weiter.';

  @override
  String shortSeconds(int seconds) {
    return '$seconds Sek.';
  }

  @override
  String get shortReplay => 'Nochmal ansehen';

  @override
  String get chooseSubjectTitle => 'Was möchtest du lernen?';

  @override
  String get recommended => 'Empfohlen';

  @override
  String get chooseLaterHint => 'Du kannst das später jederzeit ändern.';

  @override
  String get changeSubject => 'Fach wechseln';

  @override
  String get allSubjects => 'Alles anzeigen';

  @override
  String get allWeeks => 'Alle Wochen';

  @override
  String get weekPlanGoals => 'Das lernst du diese Woche';

  @override
  String get phaseLearn => 'Lernen';

  @override
  String get phaseLearnHint => 'Lies und hör zu';

  @override
  String get phasePractice => 'Üben';

  @override
  String get phasePracticeHint => 'Prüfe dich selbst';

  @override
  String get phaseQuiz => 'Quiz-Spiel';

  @override
  String get phaseQuizHint => 'Schnell und lustig';

  @override
  String get phaseCheck => 'Lernziel';

  @override
  String get phaseCheckHint => 'Kannst du das schon?';

  @override
  String get continuePlan => 'Weitermachen';

  @override
  String get learnFinished => 'Super gelesen! 📖';

  @override
  String get moreAboutTopic => 'Alles zum Thema';

  @override
  String get quizGetReady => 'Bereit?';

  @override
  String quizQuestionOf(int current, int total) {
    return 'Frage $current von $total';
  }

  @override
  String quizPoints(int points) {
    return '$points Punkte';
  }

  @override
  String quizStreak(int count) {
    return '${count}er-Serie!';
  }

  @override
  String get quizTimeUp => 'Zeit um!';

  @override
  String get quizCorrect => 'Richtig!';

  @override
  String get quizWrong => 'Leider falsch';

  @override
  String quizScore(int correct, int total) {
    return '$correct von $total richtig';
  }

  @override
  String get quizAgain => 'Nochmal spielen';

  @override
  String get goalReached => 'Lernziel erreicht!';

  @override
  String get goalAlmost => 'Fast geschafft – schau dir das Thema nochmal an.';

  @override
  String get selfCheckTitle => 'Kannst du das?';

  @override
  String get selfCheckYes => 'Ja, sicher';

  @override
  String get selfCheckSome => 'Ein bisschen';

  @override
  String get selfCheckNo => 'Noch nicht';

  @override
  String get selfCheckSave => 'Fertig';

  @override
  String get noTopicYet => 'Für deine Klasse gibt es noch keine Wochenthemen.';

  @override
  String get shareWeek => 'Teilen';

  @override
  String get shareCopied => 'Text kopiert – du kannst ihn jetzt einfügen.';

  @override
  String get kindInfo => 'Info von der Lehrkraft';

  @override
  String get kindLink => 'Recherche';

  @override
  String get kindWorksheet => 'Arbeitsblatt';

  @override
  String worksheetTasks(int count) {
    String _temp0 = intl.Intl.pluralLogic(
      count,
      locale: localeName,
      other: '$count Aufgaben',
      one: '1 Aufgabe',
    );
    return '$_temp0';
  }

  @override
  String get conceptsTitle => 'Wichtige Begriffe';

  @override
  String get questionsTitle => 'Fragen zum Thema';

  @override
  String get questionsHint => 'Zum Nachdenken und Besprechen in der Klasse.';

  @override
  String get researchTitle => 'Selbst recherchieren';

  @override
  String get openLinkTitle => 'Webseite öffnen?';

  @override
  String openLinkBody(String host) {
    return 'Du verlässt Lernzeit und öffnest $host. Frag am besten einen Erwachsenen, ob das okay ist.';
  }

  @override
  String get openLinkOk => 'Öffnen';

  @override
  String get linkFailed => 'Der Link konnte nicht geöffnet werden.';

  @override
  String get worksheetAnswer => 'Deine Antwort';

  @override
  String get worksheetPdf => 'PDF zum Ausdrucken';

  @override
  String get worksheetShare => 'Antworten teilen';

  @override
  String get letterJourney => 'Buchstabenreise';

  @override
  String get letterJourneySubtitle => 'Buchstaben kennenlernen, hören und lesen';

  @override
  String get letterStationMeet => 'Kennenlernen';

  @override
  String get letterStationListen => 'Hör-Detektiv';

  @override
  String get letterStationFind => 'Buchstaben fangen';

  @override
  String get letterStationSyllables => 'Silben-Schaukel';

  @override
  String get letterStationRead => 'Lesen & Hören';

  @override
  String letterSoundAs(String letter, String word) {
    return '$letter wie $word';
  }

  @override
  String letterWordsWith(String letter) {
    return 'Wörter mit $letter';
  }

  @override
  String letterListenTask(String letter) {
    return 'Wo hörst du das $letter?';
  }

  @override
  String get letterPosStart => 'Anfang';

  @override
  String get letterPosMiddle => 'Mitte';

  @override
  String get letterPosEnd => 'Ende';

  @override
  String letterFindTask(String upper, String lower) {
    return 'Finde alle $upper und $lower!';
  }

  @override
  String get syllableJoin => 'Zusammen!';

  @override
  String get syllableWhich => 'Welche Silbe hörst du?';

  @override
  String get readPickPicture => 'Lies das Wort. Welches Bild passt?';

  @override
  String get readAloudTask => 'Lies das Wort laut vor. Dann hör zu, ob es stimmt.';

  @override
  String get readRight => 'Richtig gelesen';

  @override
  String get readAgain => 'Nochmal';

  @override
  String get letterDone => 'Buchstabe geschafft!';

  @override
  String letterNext(String letter) {
    return 'Weiter so – nächster Buchstabe: $letter';
  }

  @override
  String get letterStationPractice => 'Lesen üben';

  @override
  String get practiceCarpet => 'Silbenteppich';

  @override
  String practiceNew(String letter) {
    return 'Neu mit $letter';
  }

  @override
  String get practiceRepeat => 'Wiederholen';

  @override
  String get practiceHint =>
      'Lies jedes Wort laut. Tippe darauf, um zu hören, ob es stimmt. Lies jeden Tag ein paar Wörter – auch zu Hause!';

  @override
  String get practiceShare => 'Leseliste für zu Hause teilen';

  @override
  String get practiceDone => 'Fertig gelesen';

  @override
  String letterFindOne(String letter) {
    return 'Finde alle $letter!';
  }

  @override
  String get letterStationTrace => 'Nachspuren';

  @override
  String traceTask(String letter) {
    return 'Spure $letter mit dem Finger nach. Beginne beim grünen Punkt und folge dem Pfeil.';
  }

  @override
  String mascotHello(String name) {
    return 'Hallo $name! Ich bin dein Lern-Panda.';
  }

  @override
  String get mascotHi => 'Hallo! Ich bin dein Lern-Panda.';

  @override
  String get subjectHintReligion => 'Glaube, Geschichten & Werte';

  @override
  String get subjectHintMath => 'Zahlen & Rechnen';

  @override
  String get subjectHintGerman => 'Buchstaben, Lesen & Schreiben';

  @override
  String get subjectHintEnglish => 'Erste Wörter & Lieder';

  @override
  String get tapWordToListen => 'Tippe auf das Wort, dann hörst du es.';

  @override
  String canMeet(String letter) {
    return 'Ich kenne den Buchstaben $letter.';
  }

  @override
  String canListen(String letter) {
    return 'Ich höre, wo das $letter im Wort ist.';
  }

  @override
  String canFind(String letter) {
    return 'Ich finde das $letter unter anderen Buchstaben.';
  }

  @override
  String canTrace(String letter) {
    return 'Ich kann das $letter richtig schreiben.';
  }

  @override
  String canSyllables(String letter) {
    return 'Ich kann Silben mit $letter lesen.';
  }

  @override
  String canRead(String letter) {
    return 'Ich kann Wörter mit $letter lesen.';
  }

  @override
  String get canPractice => 'Ich lese zu Hause Wörter vor.';

  @override
  String get lernstandTitle => 'Das kann ich schon';

  @override
  String get lernstandDone => 'geschafft';

  @override
  String get lernstandPractising => 'in Arbeit';

  @override
  String get lernstandNotStarted => 'noch nicht begonnen';

  @override
  String get lernstandSelf => 'So schätze ich mich ein';

  @override
  String get lernstandShare => 'Lernstand teilen';

  @override
  String lernstandCount(int done, int total) {
    return '$done von $total Buchstaben geschafft!';
  }

  @override
  String get lernstandHowWell => 'Wie gut kannst du das? Tippe auf einen Smiley.';

  @override
  String get lernstandApp => 'In der App';

  @override
  String get lernstandNotPractised => 'Noch nicht geübt';

  @override
  String get lernstandOpen => 'Das kann ich schon – mein Lernstand';

  @override
  String get rateNotYet => 'Kann ich noch nicht.';

  @override
  String get rateAlmost => 'Fast!';

  @override
  String get rateCanDo => 'Kann ich!';
}
