// ignore: unused_import
import 'package:intl/intl.dart' as intl;

import 'app_localizations.dart';

// ignore_for_file: type=lint

/// The translations for Turkish (`tr`).
class AppLocalizationsTr extends AppLocalizations {
  AppLocalizationsTr([String locale = 'tr']) : super(locale);

  @override
  String get appTitle => 'Lernzeit';

  @override
  String get welcomeTitle => 'Hoş geldin!';

  @override
  String get welcomeSubtitle => 'Öğrenmeye ve oynamaya hazır mısın?';

  @override
  String get whatIsYourName => 'Adın ne?';

  @override
  String get nameHint => 'Adını yaz';

  @override
  String get chooseAvatar => 'Bir arkadaş seç';

  @override
  String get language => 'Dil';

  @override
  String get startButton => 'Haydi başlayalım!';

  @override
  String helloName(String name) {
    return 'Merhaba, $name!';
  }

  @override
  String starCount(int count) {
    return '$count yıldız';
  }

  @override
  String get whatToLearn => 'Bugün ne öğrenmek istersin?';

  @override
  String get subjectMath => 'Matematik';

  @override
  String get subjectGerman => 'Almanca';

  @override
  String get subjectEnglish => 'İngilizce';

  @override
  String get subjectValues => 'Din Dersi';

  @override
  String levelNumber(int number) {
    return 'Seviye $number';
  }

  @override
  String get lockedHint => 'Bu seviyeyi açmak için önceki seviyeden en az 1 yıldız kazan.';

  @override
  String get levelMath1 => '10\'a kadar sayma ve toplama';

  @override
  String get levelMath2 => '10\'a kadar çıkarma';

  @override
  String get levelMath3 => '20\'ye kadar toplama ve çıkarma';

  @override
  String get levelMath4 => '100\'e kadar toplama ve çıkarma';

  @override
  String get levelMath5 => 'Çarpım tablosu';

  @override
  String get levelMath6 => 'Bölme';

  @override
  String get levelVocab1 => 'Hayvanlar';

  @override
  String get levelVocab2 => 'Meyve ve yiyecekler';

  @override
  String get levelVocab3 => 'Renkler';

  @override
  String get levelVocab4 => 'Sayılar';

  @override
  String get levelVocab5 => 'Okul ve aile';

  @override
  String get levelValues1 => 'Dürüstlük';

  @override
  String get levelValues2 => 'Yardımlaşma ve paylaşma';

  @override
  String get levelValues3 => 'Saygı ve nezaket';

  @override
  String get levelValues4 => 'Şükür ve sabır';

  @override
  String get levelValues5 => 'Dinler ve bayramlar';

  @override
  String questionProgress(int current, int total) {
    return 'Soru $current / $total';
  }

  @override
  String get promptCalculate => 'Sonuç kaç?';

  @override
  String get promptWhatIsThis => 'Bunun adı ne?';

  @override
  String get promptWhichPicture => 'Hangi resim doğru?';

  @override
  String get promptWhatWouldYouDo => 'Doğru olan hangisi?';

  @override
  String get feedbackCorrect => 'Aferin sana!';

  @override
  String feedbackWrong(String answer) {
    return 'Az kaldı! Doğru cevap: $answer';
  }

  @override
  String get next => 'Devam';

  @override
  String get finish => 'Bitir';

  @override
  String get listen => 'Dinle';

  @override
  String get resultGreat => 'Muhteşem!';

  @override
  String get resultGood => 'Çok güzel!';

  @override
  String get resultTryAgain => 'Pratik yapmaya devam!';

  @override
  String resultScore(int correct, int total) {
    return '$total sorudan $correct doğru';
  }

  @override
  String get playAgain => 'Tekrar oyna';

  @override
  String get backToLevels => 'Seviyelere dön';

  @override
  String get quitQuizTitle => 'Çıkmak istiyor musun?';

  @override
  String get quitQuizText => 'Bu turdaki cevapların kaydedilmeyecek.';

  @override
  String get stay => 'Oynamaya devam';

  @override
  String get quit => 'Çık';

  @override
  String get parentArea => 'Ebeveyn alanı';

  @override
  String get parentGateTitle => 'Sadece yetişkinler için';

  @override
  String parentGateQuestion(int a, int b) {
    return 'Lütfen çözün: $a × $b = ?';
  }

  @override
  String get parentGateWrong => 'Bu doğru değil. Lütfen tekrar deneyin.';

  @override
  String get check => 'Kontrol et';

  @override
  String get createPin => '4 haneli bir ebeveyn PIN\'i belirleyin';

  @override
  String get confirmPin => 'PIN\'i tekrar girin';

  @override
  String get enterPin => 'Ebeveyn PIN\'ini girin';

  @override
  String get pinMismatch => 'PIN\'ler eşleşmiyor. Lütfen baştan başlayın.';

  @override
  String get wrongPin => 'Yanlış PIN.';

  @override
  String pinLocked(int seconds) {
    return 'Çok fazla deneme. Lütfen $seconds saniye bekleyin.';
  }

  @override
  String get dashboardTitle => 'Ebeveyn paneli';

  @override
  String get progressTitle => 'Öğrenme ilerlemesi';

  @override
  String starsOfMax(int stars, int max) {
    return '$stars / $max yıldız';
  }

  @override
  String get screenTime => 'Ekran süresi';

  @override
  String get dailyLimit => 'Günlük sınır';

  @override
  String minutesShort(int count) {
    return '$count dk';
  }

  @override
  String get unlimited => 'Sınırsız';

  @override
  String usedToday(int minutes) {
    return 'Bugün kullanılan: $minutes dk';
  }

  @override
  String get settings => 'Ayarlar';

  @override
  String get readAloud => 'Soruları sesli oku';

  @override
  String get changePin => 'PIN\'i değiştir';

  @override
  String get resetProgress => 'İlerlemeyi sıfırla';

  @override
  String get resetProgressConfirm => 'Tüm yıldızlar silinecek. Devam edilsin mi?';

  @override
  String get deleteAllData => 'Tüm verileri sil';

  @override
  String get deleteAllDataConfirm =>
      'Profil, ilerleme ve ayarlar bu cihazdan silinecek. Devam edilsin mi?';

  @override
  String get cancel => 'Vazgeç';

  @override
  String get confirm => 'Evet, devam et';

  @override
  String get done => 'Tamam';

  @override
  String get privacyTitle => 'Gizlilik';

  @override
  String get privacyNote =>
      'Lernzeit tamamen çevrimdışı çalışır. Reklam, uygulama içi satın alma, takip ve hesap yoktur. Tüm veriler yalnızca bu cihazda kalır.';

  @override
  String get breakTitle => 'Mola zamanı!';

  @override
  String get breakText => 'Bugün çok şey öğrendin. Yarın görüşürüz!';

  @override
  String get exitParentArea => 'Ebeveyn alanından çık';

  @override
  String get myProfile => 'Profilim';

  @override
  String get editProfile => 'Profilimi düzenle';

  @override
  String get styleTheme => 'Renk teması';

  @override
  String get appearance => 'Görünüm';

  @override
  String get appearanceSystem => 'Otomatik';

  @override
  String get appearanceLight => 'Açık';

  @override
  String get appearanceDark => 'Koyu';

  @override
  String get paletteClassic => 'Gökkuşağı';

  @override
  String get paletteForest => 'Orman';

  @override
  String get paletteSpace => 'Uzay';

  @override
  String get paletteOcean => 'Okyanus';

  @override
  String get palettePastel => 'Pastel';

  @override
  String get fontTitle => 'Yazı tipi';

  @override
  String get fontStandard => 'Standart';

  @override
  String get fontSchool => 'Okul yazısı';

  @override
  String get fontDyslexic => 'Disleksi dostu';

  @override
  String get fontSample => 'Kedi kırmızı topla oynuyor.';

  @override
  String get textSize => 'Yazı boyutu';

  @override
  String get textSizeSmall => 'Küçük';

  @override
  String get textSizeNormal => 'Normal';

  @override
  String get textSizeLarge => 'Büyük';

  @override
  String get textSizeExtraLarge => 'Çok büyük';

  @override
  String get ageLevel => 'Okul seviyesi';

  @override
  String get ageLevelPrimary => 'İlkokul (6–10)';

  @override
  String get ageLevelSecondary => 'Ortaokul (11–14)';

  @override
  String get storiesTitle => 'Hikâyeler';

  @override
  String get storiesSubtitle => 'Dinle ve birlikte oku';

  @override
  String storyAges(int min, int max) {
    return '$min–$max yaş';
  }

  @override
  String storyMinutes(int minutes) {
    return '$minutes dk';
  }

  @override
  String get storyOnDevice => 'Cihazda';

  @override
  String get storyDownload => 'İndir';

  @override
  String get storyDownloaded => 'İndirildi';

  @override
  String get storyDownloading => 'İndiriliyor…';

  @override
  String get storyDownloadFailed => 'İndirme başarısız. Lütfen internet bağlantısını kontrol edin.';

  @override
  String get storyRemoveDownload => 'İndirmeyi sil';

  @override
  String get storyCompleted => 'Dinlendi';

  @override
  String get storyNoneForLanguage => 'Bu dilde henüz hikâye yok.';

  @override
  String get playerPlay => 'Oynat';

  @override
  String get playerPause => 'Duraklat';

  @override
  String get playerBack10 => '10 saniye geri';

  @override
  String get playerForward10 => '10 saniye ileri';

  @override
  String get playerSpeed => 'Hız';

  @override
  String get playerShowText => 'Metni göster';

  @override
  String get playerHideText => 'Metni gizle';

  @override
  String get storyFinishedTitle => 'Hikâye bitti!';

  @override
  String get storyFinishedText => 'Bu hikâye için bir yıldız kazandın.';

  @override
  String get storyListenAgain => 'Tekrar dinle';

  @override
  String get storyVoiceFallback => 'Ses kaydı yüklenemedi, hikâyeyi cihazın sesi okuyor.';

  @override
  String get soundTitle => 'Sesler';

  @override
  String get musicSetting => 'Arka plan müziği';

  @override
  String get effectsSetting => 'Ödül ve efekt sesleri';

  @override
  String get memoryTitle => 'Hafıza Oyunu';

  @override
  String get memorySubtitle => 'Resimleri ve kelimeleri eşleştir';

  @override
  String get memoryLearnLanguage => 'Hangi dili öğrenmek istiyorsun?';

  @override
  String get memoryChooseBoard => 'Kaç kartla oynamak istersin?';

  @override
  String get memoryBoardEasy => 'Kolay';

  @override
  String get memoryBoardMedium => 'Orta';

  @override
  String get memoryBoardHard => 'Zor';

  @override
  String memoryCards(int count) {
    return '$count kart';
  }

  @override
  String memoryMoves(int count) {
    return 'Hamle: $count';
  }

  @override
  String memoryPairs(int found, int total) {
    return 'Çift: $found/$total';
  }

  @override
  String get memoryHowTo => 'Her resmin kelimesini bul!';

  @override
  String get memoryWellDone => 'Harika! Bütün çiftleri buldun!';

  @override
  String memoryResult(int moves, int seconds) {
    return '$moves hamle · $seconds saniye';
  }

  @override
  String get memoryBackToPacks => 'Kelime paketlerine dön';

  @override
  String get badgesTitle => 'Rozetlerim';

  @override
  String get badgeNew => 'Yeni rozet!';

  @override
  String get badgeLocked => 'Henüz kazanılmadı';

  @override
  String badgeProgress(int value, int threshold) {
    return '$value / $threshold';
  }

  @override
  String get storiesAndGames => 'Hikâyeler ve oyunlar';

  @override
  String memoryGamesDone(int count) {
    return 'Hafıza oyunları: $count';
  }

  @override
  String storiesDone(int count) {
    return 'Dinlenen hikâyeler: $count';
  }

  @override
  String get contentUpdateTitle => 'Yeni içerik';

  @override
  String get contentUpdateButton => 'Yeni içerik var mı kontrol et';

  @override
  String get contentChecking => 'Yeni içerik kontrol ediliyor…';

  @override
  String get contentUpToDate => 'Her şey güncel.';

  @override
  String contentUpdated(int stories, int packs, int weeks) {
    return 'Yeni: $stories hikâye, $packs kelime paketi, $weeks haftalık konu.';
  }

  @override
  String get contentOffline => 'İnternet bağlantısı yok. Mevcut içerik çalışmaya devam ediyor.';

  @override
  String get contentFailed => 'Güncelleme şu an yapılamadı. Mevcut içerik çalışmaya devam ediyor.';

  @override
  String get contentNeedsAppUpdate =>
      'Yeni içerik için uygulamanın daha yeni bir sürümü gerekiyor.';

  @override
  String contentLastChecked(String date) {
    return 'Son kontrol: $date';
  }

  @override
  String get contentNeverChecked => 'Henüz kontrol edilmedi.';

  @override
  String get contentAutoNote =>
      'İnternet varsa uygulama yeni hikâye ve kelime paketlerini günde bir kez kendiliğinden kontrol eder.';

  @override
  String get prophetStoriesTitle => 'Peygamber Kıssaları';

  @override
  String get prophetStoriesSubtitle => 'Dinle ve birlikte oku';

  @override
  String get musicOn => 'Müziği aç';

  @override
  String get musicOff => 'Müziği kapat';

  @override
  String introWelcomeBack(String name) {
    return 'Tekrar hoş geldin, $name!';
  }

  @override
  String get introTagline => 'Öğrenmek çok eğlenceli!';

  @override
  String get introSkip => 'Başlamak için dokun';

  @override
  String get schoolTitle => 'Okul dersleri';

  @override
  String get schoolSubtitle => 'Lehrplan\'a göre haftalık konular';

  @override
  String get chooseGradeTitle => 'Hangi sınıftasın?';

  @override
  String get gradeVolksschule => 'Volksschule (İlkokul)';

  @override
  String get gradeMittelschule => 'Mittelschule (Ortaokul)';

  @override
  String get gradeTitle => 'Sınıf';

  @override
  String get gradeChange => 'Sınıfı değiştir';

  @override
  String get noCoursesForGrade => 'Bu sınıf için henüz ders içeriği yok.';

  @override
  String schoolWeek(int week) {
    return '$week. hafta';
  }

  @override
  String get thisWeek => 'Bu hafta';

  @override
  String schoolYearNotStarted(String date) {
    return 'Okul yılı $date tarihinde başlıyor.';
  }

  @override
  String get schoolYearOver => 'Okul yılı bitti. İyi tatiller!';

  @override
  String holidayNow(String name) {
    return 'Şu an tatil: $name';
  }

  @override
  String get noTopicThisWeek => 'Bu hafta için henüz konu yok.';

  @override
  String get byWeek => 'Haftaya göre';

  @override
  String get byTopic => 'Konuya göre';

  @override
  String get searchTopic => 'Konu ara';

  @override
  String get noTopicFound => 'Bu aramaya uyan konu yok.';

  @override
  String get goalsTitle => 'Bu hafta öğreneceklerim';

  @override
  String get materialsTitle => 'Öğrenme materyali';

  @override
  String get kindReadingText => 'Okuma metni';

  @override
  String get kindConcept => 'Kavram';

  @override
  String get kindStory => 'Sesli hikâye';

  @override
  String get kindMemory => 'Hafıza oyunu';

  @override
  String get conceptTapToReveal => 'Açıklama için dokun';

  @override
  String get contentNotAvailable => 'Bu içerik henüz yüklenmedi.';

  @override
  String get textLanguage => 'Metin dili';

  @override
  String get otherTopics => 'Diğer konular';

  @override
  String curriculumSource(String name) {
    return 'Müfredat: $name';
  }

  @override
  String materialsDone(int done, int total) {
    return '$done/$total tamamlandı';
  }

  @override
  String weekRange(String from, String to) {
    return '$from – $to';
  }

  @override
  String get readingFinishedTitle => 'Harika okudun!';

  @override
  String get readingFinishedText => 'Bu metni tamamladın.';

  @override
  String get exercisesTitle => 'Alıştırmalar';

  @override
  String exercisesCount(int count) {
    return '$count alıştırma';
  }

  @override
  String exerciseProgress(int current, int total) {
    return 'Alıştırma $current/$total';
  }

  @override
  String get trueLabel => 'Doğru';

  @override
  String get falseLabel => 'Yanlış';

  @override
  String get matchingHint => 'Önce soldan birini, sonra sağdan eşini seç.';

  @override
  String get matchingWrongPair => 'Bu ikisi eşleşmiyor. Bir daha dene!';

  @override
  String get exercisesStart => 'Alıştırmalara başla';

  @override
  String get retryMistakes => 'Yanlışları tekrar et';

  @override
  String get backToWeek => 'Haftaya dön';

  @override
  String get shortsTitle => 'Kısa videolar';

  @override
  String get shortUnavailable =>
      'Video şu an açılamıyor. İzlemek için internet gerekir; diğer içerikler çalışmaya devam ediyor.';

  @override
  String shortSeconds(int seconds) {
    return '$seconds sn';
  }

  @override
  String get shortReplay => 'Tekrar izle';

  @override
  String get chooseSubjectTitle => 'Ne öğrenmek istiyorsun?';

  @override
  String get recommended => 'Önerilen';

  @override
  String get chooseLaterHint => 'Bunu daha sonra istediğin zaman değiştirebilirsin.';

  @override
  String get changeSubject => 'Dersi değiştir';

  @override
  String get allSubjects => 'Hepsini göster';

  @override
  String get allWeeks => 'Bütün haftalar';

  @override
  String get weekPlanGoals => 'Bu hafta öğreneceklerin';

  @override
  String get phaseLearn => 'Öğren';

  @override
  String get phaseLearnHint => 'Oku ve dinle';

  @override
  String get phasePractice => 'Alıştırma';

  @override
  String get phasePracticeHint => 'Kendini dene';

  @override
  String get phaseQuiz => 'Bilgi yarışması';

  @override
  String get phaseQuizHint => 'Hızlı ve eğlenceli';

  @override
  String get phaseCheck => 'Hedef';

  @override
  String get phaseCheckHint => 'Bunu artık yapabiliyor musun?';

  @override
  String get continuePlan => 'Devam et';

  @override
  String get learnFinished => 'Harika okudun! 📖';

  @override
  String get moreAboutTopic => 'Konuyla ilgili her şey';

  @override
  String get quizGetReady => 'Hazır mısın?';

  @override
  String quizQuestionOf(int current, int total) {
    return 'Soru $current / $total';
  }

  @override
  String quizPoints(int points) {
    return '$points puan';
  }

  @override
  String quizStreak(int count) {
    return '$count doğru üst üste!';
  }

  @override
  String get quizTimeUp => 'Süre doldu!';

  @override
  String get quizCorrect => 'Doğru!';

  @override
  String get quizWrong => 'Maalesef yanlış';

  @override
  String quizScore(int correct, int total) {
    return '$total sorudan $correct doğru';
  }

  @override
  String get quizAgain => 'Tekrar oyna';

  @override
  String get goalReached => 'Hedefe ulaştın!';

  @override
  String get goalAlmost => 'Neredeyse oldu – konuya bir daha bak.';

  @override
  String get selfCheckTitle => 'Bunu yapabiliyor musun?';

  @override
  String get selfCheckYes => 'Evet, eminim';

  @override
  String get selfCheckSome => 'Biraz';

  @override
  String get selfCheckNo => 'Henüz değil';

  @override
  String get selfCheckSave => 'Tamam';

  @override
  String get noTopicYet => 'Sınıfın için henüz haftalık konu yok.';

  @override
  String get shareWeek => 'Paylaş';

  @override
  String get shareCopied => 'Metin kopyalandı – şimdi yapıştırabilirsin.';

  @override
  String get kindInfo => 'Öğretmenden bilgi';

  @override
  String get kindLink => 'Araştırma';

  @override
  String get kindWorksheet => 'Çalışma kâğıdı';

  @override
  String worksheetTasks(int count) {
    return '$count görev';
  }

  @override
  String get conceptsTitle => 'Önemli kavramlar';

  @override
  String get questionsTitle => 'Konuyla ilgili sorular';

  @override
  String get questionsHint => 'Düşünmek ve sınıfta konuşmak için.';

  @override
  String get researchTitle => 'Kendin araştır';

  @override
  String get openLinkTitle => 'Web sayfası açılsın mı?';

  @override
  String openLinkBody(String host) {
    return 'Lernzeit\'tan çıkıp $host sayfasını açacaksın. En iyisi bir büyüğüne sor.';
  }

  @override
  String get openLinkOk => 'Aç';

  @override
  String get linkFailed => 'Bağlantı açılamadı.';

  @override
  String get worksheetAnswer => 'Cevabın';

  @override
  String get worksheetPdf => 'Yazdırmak için PDF';

  @override
  String get worksheetShare => 'Cevapları paylaş';

  @override
  String get letterJourney => 'Harf yolculuğu';

  @override
  String get letterJourneySubtitle => 'Harfleri tanı, duy ve oku';

  @override
  String get letterStationMeet => 'Tanış';

  @override
  String get letterStationListen => 'Kulak dedektifi';

  @override
  String get letterStationFind => 'Harf yakala';

  @override
  String get letterStationSyllables => 'Hece salıncağı';

  @override
  String get letterStationRead => 'Oku ve dinle';

  @override
  String letterSoundAs(String letter, String word) {
    return '$word kelimesindeki $letter';
  }

  @override
  String letterWordsWith(String letter) {
    return '$letter ile başlayan kelimeler';
  }

  @override
  String letterListenTask(String letter) {
    return '$letter sesini nerede duyuyorsun?';
  }

  @override
  String get letterPosStart => 'Başta';

  @override
  String get letterPosMiddle => 'Ortada';

  @override
  String get letterPosEnd => 'Sonda';

  @override
  String letterFindTask(String upper, String lower) {
    return 'Bütün $upper ve $lower harflerini bul!';
  }

  @override
  String get syllableJoin => 'Birleştir!';

  @override
  String get syllableWhich => 'Hangi heceyi duyuyorsun?';

  @override
  String get readPickPicture => 'Kelimeyi oku. Hangi resim uyuyor?';

  @override
  String get readAloudTask => 'Kelimeyi sesli oku. Sonra dinleyip kontrol et.';

  @override
  String get readRight => 'Doğru okudum';

  @override
  String get readAgain => 'Tekrar';

  @override
  String get letterDone => 'Harf tamam!';

  @override
  String letterNext(String letter) {
    return 'Böyle devam – sıradaki harf: $letter';
  }

  @override
  String get letterStationPractice => 'Okuma alıştırması';

  @override
  String get practiceCarpet => 'Hece halısı';

  @override
  String practiceNew(String letter) {
    return '$letter ile yeni';
  }

  @override
  String get practiceRepeat => 'Tekrar';

  @override
  String get practiceHint =>
      'Her kelimeyi sesli oku. Doğru mu diye dinlemek için üstüne dokun. Her gün birkaç kelime oku – evde de!';

  @override
  String get practiceShare => 'Ev için okuma listesini paylaş';

  @override
  String get practiceDone => 'Okumayı bitirdim';

  @override
  String letterFindOne(String letter) {
    return 'Bütün $letter harflerini bul!';
  }

  @override
  String get letterStationTrace => 'Üzerinden git';

  @override
  String traceTask(String letter) {
    return '$letter harfinin üzerinden parmağınla git. Yeşil noktadan başla ve oku takip et.';
  }

  @override
  String mascotHello(String name) {
    return 'Merhaba $name! Ben senin öğrenme pandanım.';
  }

  @override
  String get mascotHi => 'Merhaba! Ben senin öğrenme pandanım.';

  @override
  String get subjectHintReligion => 'İnanç, hikâyeler ve değerler';

  @override
  String get subjectHintMath => 'Sayılar ve hesap';

  @override
  String get subjectHintGerman => 'Harfler, okuma ve yazma';

  @override
  String get subjectHintEnglish => 'İlk kelimeler ve şarkılar';

  @override
  String get tapWordToListen => 'Kelimeye dokun, dinle.';

  @override
  String canMeet(String letter) {
    return '$letter harfini tanıyorum.';
  }

  @override
  String canListen(String letter) {
    return '$letter sesinin kelimenin neresinde olduğunu duyuyorum.';
  }

  @override
  String canFind(String letter) {
    return '$letter harfini diğer harflerin arasında bulabiliyorum.';
  }

  @override
  String canTrace(String letter) {
    return '$letter harfini doğru yazabiliyorum.';
  }

  @override
  String canSyllables(String letter) {
    return '$letter ile heceleri okuyabiliyorum.';
  }

  @override
  String canRead(String letter) {
    return '$letter ile kelimeleri okuyabiliyorum.';
  }

  @override
  String get canPractice => 'Evde kelimeleri sesli okuyorum.';

  @override
  String get lernstandTitle => 'Bunu artık yapabiliyorum';

  @override
  String get lernstandDone => 'tamamlandı';

  @override
  String get lernstandPractising => 'çalışılıyor';

  @override
  String get lernstandNotStarted => 'henüz başlanmadı';

  @override
  String get lernstandSelf => 'Kendimi böyle değerlendiriyorum';

  @override
  String get lernstandShare => 'Öğrenme durumunu paylaş';

  @override
  String lernstandCount(int done, int total) {
    return '$total harften $done tanesi tamam!';
  }

  @override
  String get lernstandHowWell => 'Bunu ne kadar iyi yapabiliyorsun? Bir yüze dokun.';

  @override
  String get lernstandApp => 'Uygulamada';

  @override
  String get lernstandNotPractised => 'Henüz çalışılmadı';

  @override
  String get lernstandOpen => 'Bunu artık yapabiliyorum – öğrenme durumum';

  @override
  String get rateNotYet => 'Henüz yapamıyorum.';

  @override
  String get rateAlmost => 'Neredeyse!';

  @override
  String get rateCanDo => 'Yapabiliyorum!';
}
