# Lernzeit – Mimari

Bu belge Lernzeit'in teknik mimarisini, veri modellerini, yerel veritabanı şemasını ve içerik güncelleme (senkronizasyon) tasarımını anlatır. Şartnamedeki dört adımın hepsi kodda mevcuttur (✅).

## 1. Mimari karar

**Framework: Flutter (Dart).** Tek kod tabanından iOS, Android ve web çıktısı alınır.

Expo da uygun bir seçenekti. Flutter ile devam edilmesinin nedenleri:

- Uygulamanın ilk sürümü (matematik, kelime, din ve ahlak, ebeveyn alanı, ekran süresi) Flutter ile yazıldı ve test edildi. Ayrıca web demosu olarak yayında.
- Tüm metinler, yazı tipleri ve animasyonlar Flutter'ın kendi motoruyla çizilir. Bu yüzden iOS ve Android'de birebir aynı görünür; çocuk arayüzünde bu önemlidir.
- Gerekli bütün parçaların olgun ve çevrimdışı çalışan Flutter karşılıkları var:

| İhtiyaç | Expo'daki karşılığı | Lernzeit'te |
|---|---|---|
| Ayarlar (anahtar–değer) | AsyncStorage | `shared_preferences` ✅ |
| Yerel veritabanı | expo-sqlite / WatermelonDB | `sqflite` ✅ |
| Cihaz içi metin okuma (TTS) | expo-speech | `flutter_tts` ✅ |
| Ses oynatma (hız, ileri/geri sarma) | expo-av | `just_audio` ✅ |
| Dosya / medya önbelleği | expo-file-system | `path_provider` + `dart:io` ✅ |
| İçerik indirme | fetch | `http` ✅ |
| PIN özeti | expo-crypto | `crypto` ✅ |

**Çevrimdışı öncelikli (offline-first) ilkesi:** Uygulamanın temel içeriği uygulama paketinin içinde gelir. İnternet yalnızca *yeni* içerik indirmek için kullanılır; bağlantı olmasa da her özellik çalışır. Yapay zekâ servisi kullanılmaz.

## 2. Klasör yapısı

```
lernzeit/
├── pubspec.yaml                  # Bağımlılıklar, yazı tipleri, varlıklar
├── l10n.yaml                     # Çeviri üretimi (TR / DE / EN)
├── assets/
│   ├── fonts/                    # ✅ Andika (okul yazısı), OpenDyslexic + lisansları
│   ├── audio/                    # ✅ Efektler ve müzik (Lernzeit için sentezlendi)
│   └── content/                  # ✅ Paketle gelen başlangıç içeriği
│       ├── manifest.json
│       ├── stories/              # ✅ 12 hikâye
│       └── word_packs/           # ✅ 4 paket: hayvanlar, okul, fiiller, günlük hayat
├── content/                      # ✅ Kurucunun yayınladığı içerik (uygulama buradan indirir)
│   ├── README.md                 # Kurucu rehberi
│   ├── manifest.json
│   ├── stories/
│   └── word_packs/
├── docs/ARCHITECTURE.md          # Bu belge
├── lib/
│   ├── main.dart                 # ✅ Başlangıç, dikey ekran kilidi
│   ├── app.dart                  # ✅ MaterialApp, tema, dil, yazı boyutu, mola katmanı
│   ├── core/
│   │   ├── app_state.dart        # ✅ Profil, stil, ses, ilerleme, ekran süresi, PIN
│   │   ├── app_scope.dart        # ✅ Durum + servisleri ağaca dağıtır
│   │   ├── app_services.dart     # ✅ Veritabanı, ses, indirme, hikâye servisleri
│   │   ├── platform_storage*.dart # ✅ Mobil: yerel SQLite / Web: WebAssembly SQLite
│   │   ├── config.dart           # ✅ İçerik adresi, desteklenen şema
│   │   └── theme.dart            # ✅ Stil + seviyeden ThemeData üreten tema fabrikası
│   ├── models/
│   │   ├── profile.dart          # ✅ Profile + AgeLevel (primary / secondary)
│   │   ├── user_style.dart       # ✅ ThemePalette, AppearanceMode, AppFont, TextSizeOption
│   │   ├── sound_settings.dart   # ✅ Sesli okuma, müzik, efekt
│   │   ├── subject.dart          # ✅ Mevcut dersler
│   │   ├── question.dart         # ✅ Çoktan seçmeli soru
│   │   ├── story.dart            # ✅ Hikâye + cümleler
│   │   ├── word_pack.dart        # ✅ Kelime paketi + kart
│   │   ├── school_grade.dart     # ✅ VS 1–4 / NMS 1–4
│   │   ├── curriculum.dart       # ✅ Kurs, takvim, Wochenthema, Lernmaterial, Übungen, Shorts
│   │   ├── lang_text.dart        # ✅ Almanca zorunlu çok dilli metin
│   │   ├── memory_game.dart      # ✅ Hafıza oyunu kuralları
│   │   ├── localized_text.dart   # ✅ Üç dilli metin
│   │   └── badge.dart            # ✅ Rozet tanımları
│   ├── data/
│   │   ├── database.dart         # ✅ sqflite bağlantısı + sürümlü göçler (migrations)
│   │   ├── story_repository.dart # ✅ Paketle gelen + uzaktan gelen hikâyeler
│   │   ├── content_repository.dart # ✅ Paketle gelen + yayınlanan içerik (ortak)
│   │   ├── content_bundle.dart   # ✅ assets/content manifest okuyucu
│   │   ├── word_pack_repository.dart # ✅
│   │   ├── curriculum_repository.dart # ✅ Kurslar ve haftalık konular
│   │   └── progress_repository.dart # ✅ Yıldız, tamamlama, en iyi süre
│   ├── services/
│   │   ├── pin_service.dart      # ✅
│   │   ├── speech_service.dart   # ✅ Cihaz içi TTS
│   │   ├── audio_service.dart    # ✅ Müzik ve efekt sesleri
│   │   ├── story_player.dart     # ✅ Cihaz sesi + ses dosyası motorları
│   │   ├── media_file_store*.dart # ✅ Dosya saklama (mobil)
│   │   ├── media_cache.dart      # ✅ İndirilen ses/görsel dosyaları
│   │   ├── badge_service.dart    # ✅ Rozet kazanma
│   │   ├── pronunciation_service.dart # ✅ Kelime telaffuzu (kayıt veya TTS)
│   │   └── content_sync.dart     # ✅ Uzak içerik senkronizasyonu
│   ├── content/                  # ✅ Mevcut ders içerikleri (matematik, kelime, din ve ahlak)
│   ├── screens/                  # ✅ Karşılama, ana sayfa, profil/stil, quiz, ebeveyn …
│   │   ├── stories/              # ✅ Kütüphane + oynatıcı
│   │   ├── memory/               # ✅ Paket/dil seçimi + oyun tahtası
│   │   └── badges/               # ✅ Rozetlerim
│   ├── widgets/                  # ✅ Ortak bileşenler
│   └── l10n/                     # ✅ app_tr.arb, app_de.arb, app_en.arb
├── test/                         # ✅ Birim ve arayüz testleri
├── android/  ios/  web/          # Platform projeleri
```

## 3. Veri modelleri

### 3.1 Profil ve seviye ✅ (`lib/models/profile.dart`)

```dart
enum AgeLevel { primary, secondary }   // İlkokul 6–10, Ortaokul 11–14

class Profile {
  final String name;      // Ad veya takma ad
  final String avatar;    // Emoji avatar
  final AgeLevel level;   // Varsayılan: primary
}
```

`level` alanı şu an iki yerde kullanılıyor: temanın yoğunluğu (köşe yuvarlaklığı, buton boyutu, renk canlılığı) ve ebeveyn panelindeki seviye seçimi. İleride içerik filtreleme de bu alana göre yapılacak: her hikâye ve kelime paketi bir `levels` listesi taşır. Bu alan eklenmeden önce kaydedilmiş profiller otomatik olarak `primary` sayılır.

### 3.2 Kişisel stil ✅ (`lib/models/user_style.dart`)

```dart
enum ThemePalette   { classic, forest, space, ocean, pastel }   // Gökkuşağı, Orman, Uzay, Okyanus, Pastel
enum AppearanceMode { system, light, dark }
enum AppFont        { standard, school /* Andika */, dyslexic /* OpenDyslexic */ }
enum TextSizeOption { small /*0.9*/, normal /*1.0*/, large /*1.15*/, extraLarge /*1.3*/ }

class UserStyle { ThemePalette palette; AppearanceMode appearance; AppFont font; TextSizeOption textSize; }
class SoundSettings { bool readAloud; bool music; bool effects; }
```

Saklanan biçim (`shared_preferences`):

```json
{ "style": { "palette": "ocean", "appearance": "dark", "font": "school", "textSize": "large" },
  "sound_settings": { "readAloud": true, "music": false, "effects": true } }
```

Bilinmeyen bir değer okunursa varsayılan değer kullanılır. Böylece yeni bir sürüm yeni bir tema eklediğinde eski sürümler bozulmaz.

### 3.3 Hikâye ✅ (`lib/models/story.dart`)

```dart
class Story {
  final String id;                 // "de-flo-und-der-dunkle-wald"
  final int version;               // İçerik güncellendikçe artar
  final String language;           // Hikâyenin dili: "de" | "tr" | "en"
  final String title;              // Hikâyenin kendi dilinde
  final List<AgeLevel> levels;     // [primary]
  final int minAge, maxAge;        // 6, 8
  final String coverEmoji;         // Kapak (görsel yoksa)
  final Color coverColor;
  final String? coverUrl;          // Opsiyonel uzak kapak görseli (https)
  final String? audioUrl;          // Opsiyonel ses kaydı (https, mp3/m4a)
  final int? durationMs;
  final List<StorySegment> segments; // Cümleler
  final String? category;          // null: genel kütüphane, "prophets": Din ve Ahlak → Peygamber Kıssaları
}

class StorySegment { String text; int? startMs; int? endMs; bool newParagraph; }
```

Hikâye JSON örneği (paketle gelen ve uzaktan gelen hikâyeler aynı biçimi kullanır):

```json
{
  "id": "de-flo-und-der-dunkle-wald",
  "version": 1,
  "language": "de",
  "levels": ["primary"],
  "minAge": 6, "maxAge": 8,
  "title": "Flo und der dunkle Wald",
  "cover": { "emoji": "🦊", "color": "#F28C38" },
  "coverUrl": null,
  "audioUrl": null,
  "segments": [
    { "text": "Flo ist ein kleiner Fuchs mit einem buschigen roten Schwanz." },
    { "text": "Eines Tages nimmt Flo all seinen Mut zusammen.", "newParagraph": true }
  ]
}
```

**Oynatma:** `audioUrl` yoksa hikâyeyi cihazın metin okuma motoru cümle cümle okur; bu her zaman internetsiz çalışır. `audioUrl` varsa ses kaydı çalınır. Kayıt cihaza indirildiyse oradan, indirilmediyse internetten açılır. Kayıt hiç yüklenemezse (ör. internet yoksa) cihaz sesine geçilir. Cümlelerde `startMs`/`endMs` varsa metin kayıtla birlikte ilerler; yoksa konum kelime sayısına göre tahmin edilir.
```

### 3.4 Kelime paketi ve kart ✅ (`lib/models/word_pack.dart`)

Her kelime üç dilde yazılır. Böylece aynı paket Almanca (varsayılan), Türkçe veya İngilizce öğrenmek için oynanabilir; çocuğun arayüz dilindeki karşılık, eşleşen kartın altında gösterilir.

```dart
class WordPack {
  final String id;                 // "animals"
  final int version;
  final String category;           // animals | school | verbs | daily_life …
  final LocalizedText title;       // {"tr": "Hayvanlar", "de": "Tiere", "en": "Animals"}
  final List<AgeLevel> levels;
  final String iconEmoji; final Color color;
  final List<WordCard> words;      // en az 8 (4×4 tahta için)
}

class WordCard {
  final String id;                 // "animals-dog"
  final LocalizedText text;        // {"de": "der Hund", "tr": "köpek", "en": "dog"}
  final String? emoji;             // "🐶" (görsel yoksa)
  final String? imageUrl;          // Opsiyonel uzak görsel (https)
  final Map<String, String> audioUrls; // Opsiyonel kayıtlı telaffuz, dile göre
}
```

Kart çevrilince kelime öğrenilen dilde okunur. Kayıtlı telaffuz varsa o çalar; yoksa cihazın metin okuma motoru kullanılır, bu her zaman internetsiz çalışır.

**Hafıza oyunu** (`lib/models/memory_game.dart`): Her çift bir resim kartı ve bir kelime kartından oluşur. Tahta boyutları 4×2 (8 kart), 4×3 (12 kart) ve 4×4 (16 kart). Bir hamle iki kart çevirmektir. Yıldızlar şöyle verilir: hamle sayısı çiftlerin 1,5 katını geçmezse 3, 2 katı + 2'yi geçmezse 2, aksi halde 1 yıldız. Sonuç `progress` tablosuna `wordPack` / `"<paket>:<tahta>"` olarak kaydedilir.

### 3.5 Rozet ✅ (`lib/models/badge.dart`, `lib/services/badge_service.dart`)

```dart
class BadgeDefinition { String id; String emoji; LocalizedText title; LocalizedText description; BadgeRule rule; int threshold; }
enum BadgeRule { storiesCompleted, memoryGames, memoryThreeStars, packsCompleted, quizLevels, totalStars }
```

Rozetler uygulamayla birlikte tanımlıdır (9 rozet). `BadgeService.evaluate()` her etkinlik bittiğinde (hikâye, hafıza oyunu, quiz turu) çağrılır. Koşulu yeni sağlanan rozetler `earned_badges` tablosuna yazılır ve kutlama penceresiyle gösterilir.

### 3.6 Müfredat: sınıf, okul haftası ve haftalık konu (`lib/models/curriculum.dart`)

Avusturya okul sistemine göre kurgulanmıştır. İlk ders **Religion**; yapı her ders için aynıdır.

```dart
enum SchoolGrade { vs1, vs2, vs3, vs4, nms1, nms2, nms3, nms4 }  // 1.–8. Schulstufe
// vs1–vs4 → AgeLevel.primary, nms1–nms4 → AgeLevel.secondary (otomatik)

class Profile { …; SchoolGrade? grade; }   // grade seçilince level ondan türetilir

class LangText { Map<String, String> values; }  // "de" zorunlu, "tr"/"en" isteğe bağlı; eksik dilde Almanca gösterilir

class Course {                       // Fach × Schulstufe × Schuljahr
  String id, subject;                // "religion" (ileride "deutsch", "mathematik" …)
  String? denomination;              // Din dersinde mezhep/din: "islam", "katholisch" …
  SchoolGrade grade; String schoolYear;   // "2026/27"
  LangText title; LangText? subjectTitle;
  CurriculumRef curriculum;          // country "AT", Lehrplan adı (+ opsiyonel URL)
  SchoolCalendar calendar;           // startDate, endDate, breaks (Ferien)
}

class WeekTopic {                    // Schulwoche + Wochenthema
  String id, courseId; int week;     // 1–45
  LangText title, summary?, lehrplanArea?;  // Lehrplan Kompetenzbereich
  List<LangText> goals;              // "Ich kann …"
  List<LearningMaterial> materials;  // Lernmaterial
  List<Exercise> exercises;          // Übungen
  List<ShortVideo> shorts;           // isteğe bağlı
}

sealed class LearningMaterial  → ReadingText (Lesetext) | Concept (Begriff) | StoryLink (sesli hikâye) | MemoryLink (hafıza paketi)
sealed class Exercise          → MultipleChoiceExercise | TrueFalseExercise | MatchingExercise   (+ explanation = anında geri bildirim)
class ShortVideo { id; title; url /* yalnızca https .mp4/.m4v/.webm/.mov */; durationSeconds ≤ 180 }
```

**Okul haftası hesabı:** `SchoolCalendar.schoolWeekOn(tarih)` başlangıç pazartesisinden itibaren haftaları sayar. Beş okul günü de tatile denk gelen haftalar sayılmaz. Tatil sırasında son okul haftası döner, yıl başlamadan önce 0, yaz tatilinde `null`.

**İleriye uyumluluk:** Uygulamanın tanımadığı bir `materials` veya `exercises` türü atlanır, haftanın geri kalanı yüklenir. Tanıdığı bir türdeki hatalı veri ise haftayı geçersiz kılar.

**İlerleme kaydı** (`progress` tablosu, yeni türler): `material` (`haftaId:materyalId`), `exercise` (`haftaId:alıştırmaId`), `weekExercises` (haftanın tüm alıştırmaları, yıldızlı).

## 4. Yerel veritabanı şeması (SQLite, `sqflite`)

✅ Şema `lib/data/database.dart` içinde. Sürüm 1: `content_meta`, `stories`, `media_files`, `progress`. Sürüm 2: `word_packs`, `earned_badges`. Sürüm 3: `courses`, `week_topics`. Eski bir veritabanı açıldığında eksik göçler sırayla uygulanır ve mevcut ilerleme korunur (testle doğrulandı).

Ayarlar ve küçük durumlar `shared_preferences`'ta kalır. İçerik ve ilerleme kayıtları sorgulanabilir ve büyüyebilir olduğu için SQLite'a taşınır. Şema sürüm numarasıyla yönetilir: her değişiklik `onUpgrade` içinde sıralı bir göç (migration) olarak eklenir.

```sql
-- İçerik sürüm takibi (senkronizasyon)
CREATE TABLE content_meta (
  key   TEXT PRIMARY KEY,          -- 'manifest_version', 'last_sync_at'
  value TEXT NOT NULL
);

-- Kurucunun yayınladığı hikâyeler (paketle gelenler assets/content içinde kalır).
-- Doğrulanmış hikâye JSON'u olduğu gibi saklanır; böylece yeni alanlar şema
-- değişikliği gerektirmez.
CREATE TABLE stories (
  id         TEXT PRIMARY KEY,
  version    INTEGER NOT NULL,
  language   TEXT NOT NULL,
  json       TEXT NOT NULL,        -- Story.toJson()
  source     TEXT NOT NULL,        -- 'remote'
  deleted    INTEGER NOT NULL DEFAULT 0,  -- kurucu kaldırdıysa 1
  updated_at INTEGER NOT NULL
);
CREATE INDEX idx_stories_language ON stories(language);

-- İndirilmiş medya dosyaları (çevrimdışı dinleme)
CREATE TABLE media_files (
  url           TEXT PRIMARY KEY,
  local_path    TEXT NOT NULL,     -- uygulamanın özel klasöründeki dosya adı
  bytes         INTEGER NOT NULL,
  downloaded_at INTEGER NOT NULL
);

-- Kurucunun yayınladığı kelime paketleri (sürüm 2). Kelimeler paket JSON'unun içindedir.
CREATE TABLE word_packs (
  id         TEXT PRIMARY KEY,
  version    INTEGER NOT NULL,
  json       TEXT NOT NULL,        -- WordPack.toJson()
  source     TEXT NOT NULL,
  deleted    INTEGER NOT NULL DEFAULT 0,
  updated_at INTEGER NOT NULL
);

-- Öğrenme ilerlemesi (her etkinlik için en iyi sonuç)
CREATE TABLE progress (
  item_type    TEXT NOT NULL,      -- 'story' | 'word_pack' | 'quiz'
  item_id      TEXT NOT NULL,      -- 'story-…' | 'animals-1:4x3' | 'math:2'
  stars        INTEGER NOT NULL DEFAULT 0,
  completed_at INTEGER,
  best_time_ms INTEGER,
  attempts     INTEGER NOT NULL DEFAULT 0,
  PRIMARY KEY (item_type, item_id)
);

-- Müfredat (sürüm 3). Paketle gelenler assets/content içinde, yayınlananlar burada.
CREATE TABLE courses (
  id TEXT PRIMARY KEY, version INTEGER NOT NULL, json TEXT NOT NULL,   -- Course.toJson()
  source TEXT NOT NULL, deleted INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL,
  subject TEXT NOT NULL, grade TEXT NOT NULL, school_year TEXT NOT NULL
);
CREATE INDEX idx_courses_grade ON courses(grade, subject);

CREATE TABLE week_topics (
  id TEXT PRIMARY KEY, version INTEGER NOT NULL, json TEXT NOT NULL,   -- WeekTopic.toJson()
  source TEXT NOT NULL, deleted INTEGER NOT NULL DEFAULT 0, updated_at INTEGER NOT NULL,
  course_id TEXT NOT NULL, week INTEGER NOT NULL
);
CREATE INDEX idx_week_topics_course ON week_topics(course_id, week);

-- Kazanılan rozetler (sürüm 2)
CREATE TABLE earned_badges (
  badge_id  TEXT PRIMARY KEY,
  earned_at INTEGER NOT NULL
);
```

Quiz yıldızları (matematik, kelime, din ve ahlak) `shared_preferences` içinde kalır. Hikâye ve hafıza oyunu sonuçları `progress` tablosundadır. Toplam yıldız ve rozetler ikisini birlikte sayar.

## 5. İçerik güncelleme (senkronizasyon) ✅ (`lib/services/content_sync.dart`)

**Barındırma:** Kurucu (admin) yeni içeriği depodaki `content/` klasörüne ekler. Uygulama bu klasörü `https://raw.githubusercontent.com/edutek2027-bot/lernzeit/HEAD/content/` adresinden okur. `HEAD` deponun varsayılan dalını gösterir; kaydedilen bir değişiklik yaklaşık 5 dakika içinde yayına girer. Ayrı bir sunucu, veritabanı veya yayınlama adımı gerekmez ve her değişiklik Git geçmişinde izlenir. Adres `lib/core/config.dart` içindedir ve derleme sırasında `--dart-define=LERNZEIT_CONTENT_URL=…` ile değiştirilebilir. Böylece aynı JSON biçimi ileride bir CDN, Supabase Storage veya Firebase Hosting üzerinden de sunulabilir. Kurucu için adım adım rehber: [`content/README.md`](../content/README.md).

**manifest.json**

```json
{
  "schema": 1,
  "version": 1,
  "publishedAt": "2026-11-30T15:00:00Z",
  "stories":   [{ "id": "de-der-kleine-drache-fridolin", "version": 1, "url": "stories/de-der-kleine-drache-fridolin.json" }],
  "wordPacks": [{ "id": "food", "version": 1, "url": "word_packs/food.json" }],
  "courses":   [],
  "weeks":     [{ "id": "religion-islam-vs2-w04", "version": 1, "url": "weeks/religion-islam-vs2-w04.json" }],
  "removed":   { "stories": [], "wordPacks": [], "courses": [], "weeks": [] }
}
```

**Akış:**

1. **Ne zaman:** Uygulama açıldığında ve öne geldiğinde arka planda kontrol yapılır. Kontrol en fazla 24 saatte bir yapılır; başarısız olursa bir saat beklenir. Ebeveyn panelindeki "Yeni içerik var mı kontrol et" butonu kontrolü hemen başlatır.
2. **Önce manifest:** `manifest.json` indirilir. `schema` uygulamanın desteklediğinden yeniyse içerik kurulmaz ve "uygulama güncellemesi gerekiyor" mesajı gösterilir. `version` cihazda kayıtlı sürümden büyük değilse işlem burada biter; başka hiçbir dosya indirilmez.
3. **Yalnızca yeniler:** Cihazdaki sürümü daha eski olan veya cihazda hiç olmayan öğeler indirilir. Her öğe uygulamanın kendi ayrıştırıcısıyla doğrulanır; `id` ve `version` değerleri manifestle eşleşmelidir.
4. **Tek işlem:** Tüm eklemeler, güncellemeler ve kaldırmalar tek bir SQLite işleminde (transaction) uygulanır. Geçersiz bir öğe atlanır, diğerleri kurulur. Bu durumda manifest sürümü kaydedilmez, böylece atlanan öğe bir sonraki kontrolde yeniden denenir.
5. **Yenileme:** Açık olan hikâye kütüphanesi ve kelime paketi ekranı yeni içerikle kendiliğinden yenilenir.
6. **Medya:** Ses ve görsel dosyaları otomatik indirilmez. Kullanıcı bir hikâyede "İndir" butonuna bastığında indirilir; bu mobil veri kullanımını korur.

**Güvenlik:**
- **Bağlantı:** Yalnızca HTTPS kullanılır. Öğe adresleri manifestle aynı sunucuda olmak zorundadır; manifest uygulamayı başka bir adrese yönlendiremez.
- **Boyut:** Boyut sınırları vardır (manifest 512 KB, öğe 2 MB, medya 80 MB).
- **Doğrulama:** JSON alanları tür ve uzunluk kontrolünden geçer. Çevrimdışıyken veya bir hata olduğunda mevcut içerik olduğu gibi kalır.

## 6. Kurulum adımları

Gereksinimler: Flutter 3.50 veya üzeri (Dart 3.14), Android için Android Studio, iOS için macOS ve Xcode.

```bash
git clone https://github.com/edutek2027-bot/lernzeit.git
```

```bash
cd lernzeit
```

```bash
flutter pub get
```

```bash
flutter test
```

```bash
flutter run
```

Web sürümü (GitHub Pages):

```bash
flutter build web --release --base-href /lernzeit/ --no-web-resources-cdn
```

Mağaza derlemeleri:

```bash
flutter build appbundle --release
```

```bash
flutter build ipa --release
```

## 7. Yol haritası

| Adım | İçerik | Durum |
|---|---|---|
| 0 | İlk sürüm: matematik, kelime, din ve ahlak dersleri, ebeveyn alanı, ekran süresi | ✅ |
| 1 | Kişisel stil: 5 renk teması, açık/koyu mod, avatar, 3 yazı tipi, 4 yazı boyutu, seviye altyapısı | ✅ |
| 2 | Sesli hikâye kütüphanesi: 12 hikâye (6 DE, 3 TR, 3 EN), oynatıcı (oynat/duraklat, ±10 sn, 0.75×/1×/1.25×), metin takibi, çevrimdışı indirme, SQLite, müzik ve efekt sesleri | ✅ |
| 3 | Hafıza kartı oyunu (4×2, 4×3, 4×4) ve animasyonlu kartlar, sesli telaffuz, 4 üç dilli kelime paketi (61 kelime), 9 rozet | ✅ |
| 4 | Kurucu içerik senkronizasyonu (`content/` → GitHub, günlük otomatik kontrol, ebeveyn panelinde manuel kontrol, kurucu rehberi) | ✅ |
| M1 | Müfredat veri modelleri ve şema v3 (VS 1–4 / NMS 1–4, Course, SchoolCalendar, WeekTopic, Lernmaterial, Übungen, Shorts) | ✅ |
| M2 | Sınıf seçimi, "Okul dersleri" ve kurs ekranı (Bu hafta, haftaya/konuya göre, arama), Wochenthema ekranı, Lernmaterial (okuma metni oynatıcıda, kavram kartı, kıssa ve hafıza bağlantısı), metin dili DE/TR/EN | ✅ |
| M3 | Übungen ekranı (çoktan seçmeli, doğru/yanlış, eşleştirme; anında geri bildirim, yıldız, yanlışları tekrar) ve Shorts (isteğe bağlı video, çevrimdışı uyarı) | ✅ |
| M4 | Kurs ve hafta senkronizasyonu (genel bölüm işleyici: stories, wordPacks, courses, weeks), VS 2 1. yarıyıl (16 hafta) örnek planı | ✅ |
