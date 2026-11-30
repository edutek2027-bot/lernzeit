# Lernzeit – Mimari

Bu belge Lernzeit'in teknik mimarisini, veri modellerini, yerel veritabanı şemasını ve içerik güncelleme (senkronizasyon) tasarımını anlatır. ✅ işaretli bölümler kodda mevcuttur, 🔜 işaretliler sıradaki adımlarda yazılacaktır.

## 1. Mimari karar

**Framework: Flutter (Dart).** Tek kod tabanından iOS, Android ve web çıktısı alınır.

Expo da uygun bir seçenekti. Flutter ile devam edilmesinin nedenleri:

- Uygulamanın ilk sürümü (matematik, kelime, din ve ahlak, ebeveyn alanı, ekran süresi) Flutter ile yazıldı ve test edildi. Ayrıca web demosu olarak yayında.
- Tüm metinler, yazı tipleri ve animasyonlar Flutter'ın kendi motoruyla çizilir. Bu yüzden iOS ve Android'de birebir aynı görünür; çocuk arayüzünde bu önemlidir.
- Gerekli bütün parçaların olgun ve çevrimdışı çalışan Flutter karşılıkları var:

| İhtiyaç | Expo'daki karşılığı | Lernzeit'te |
|---|---|---|
| Ayarlar (anahtar–değer) | AsyncStorage | `shared_preferences` ✅ |
| Yerel veritabanı | expo-sqlite / WatermelonDB | `sqflite` 🔜 |
| Cihaz içi metin okuma (TTS) | expo-speech | `flutter_tts` ✅ |
| Ses oynatma (hız, ileri/geri sarma) | expo-av | `just_audio` 🔜 |
| Dosya / medya önbelleği | expo-file-system | `path_provider` + `dart:io` 🔜 |
| İçerik indirme | fetch | `http` 🔜 |
| PIN özeti | expo-crypto | `crypto` ✅ |

**Çevrimdışı öncelikli (offline-first) ilkesi:** Uygulamanın temel içeriği uygulama paketinin içinde gelir. İnternet yalnızca *yeni* içerik indirmek için kullanılır; bağlantı olmasa da her özellik çalışır. Yapay zekâ servisi kullanılmaz.

## 2. Klasör yapısı

```
lernzeit/
├── pubspec.yaml                  # Bağımlılıklar, yazı tipleri, varlıklar
├── l10n.yaml                     # Çeviri üretimi (TR / DE / EN)
├── assets/
│   ├── fonts/                    # ✅ Andika (okul yazısı), OpenDyslexic + lisansları
│   └── content/                  # 🔜 Paketle gelen başlangıç içeriği (JSON + ses + görsel)
│       ├── manifest.json
│       ├── stories/
│       └── word_packs/
├── content/                      # 🔜 Kurucunun yayınladığı uzak içerik (GitHub Pages'te)
│   ├── manifest.json
│   └── ...                       # Hikâye / kelime paketleri ve medya
├── docs/ARCHITECTURE.md          # Bu belge
├── lib/
│   ├── main.dart                 # ✅ Başlangıç, dikey ekran kilidi
│   ├── app.dart                  # ✅ MaterialApp, tema, dil, yazı boyutu, mola katmanı
│   ├── core/
│   │   ├── app_state.dart        # ✅ Profil, stil, ses, ilerleme, ekran süresi, PIN
│   │   ├── app_scope.dart        # ✅ Durumu ağaca dağıtan InheritedNotifier
│   │   └── theme.dart            # ✅ Stil + seviyeden ThemeData üreten tema fabrikası
│   ├── models/
│   │   ├── profile.dart          # ✅ Profile + AgeLevel (primary / secondary)
│   │   ├── user_style.dart       # ✅ ThemePalette, AppearanceMode, AppFont, TextSizeOption
│   │   ├── sound_settings.dart   # ✅ Sesli okuma, müzik, efekt
│   │   ├── subject.dart          # ✅ Mevcut dersler
│   │   ├── question.dart         # ✅ Çoktan seçmeli soru
│   │   ├── story.dart            # 🔜 Adım 2
│   │   ├── word_pack.dart        # 🔜 Adım 3
│   │   └── badge.dart            # 🔜 Adım 3
│   ├── data/                     # 🔜 Adım 2–4
│   │   ├── database.dart         # sqflite bağlantısı + sürümlü göçler (migrations)
│   │   ├── story_repository.dart
│   │   ├── word_repository.dart
│   │   └── progress_repository.dart
│   ├── services/
│   │   ├── pin_service.dart      # ✅
│   │   ├── speech_service.dart   # ✅ Cihaz içi TTS
│   │   ├── audio_service.dart    # 🔜 Adım 2: hikâye oynatıcı, müzik, efektler
│   │   ├── media_cache.dart      # 🔜 Adım 2: indirilen ses/görsel dosyaları
│   │   └── content_sync.dart     # 🔜 Adım 4: uzak içerik senkronizasyonu
│   ├── content/                  # ✅ Mevcut ders içerikleri (matematik, kelime, din ve ahlak)
│   ├── screens/                  # ✅ Karşılama, ana sayfa, profil/stil, quiz, ebeveyn …
│   │   ├── stories/              # 🔜 Adım 2: kütüphane + oynatıcı
│   │   └── memory/               # 🔜 Adım 3: hafıza kartı oyunu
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

### 3.3 Hikâye 🔜 (Adım 2)

```dart
class Story {
  final String id;                 // "story-the-brave-fox"
  final int version;               // İçerik güncellendikçe artar
  final Map<String, String> title; // {"tr": "...", "de": "...", "en": "..."}
  final String language;           // Hikâyenin dili: "de"
  final List<AgeLevel> levels;     // [primary]
  final int minAge, maxAge;        // 6, 8
  final String coverUrl;           // Uzak kapak görseli
  final String audioUrl;           // Uzak ses dosyası (mp3 / m4a)
  final int durationMs;
  final List<StorySegment> text;   // Metin takibi için zaman damgalı bölümler
}

class StorySegment { final int startMs; final int endMs; final String text; }
```

### 3.4 Kelime paketi ve kart 🔜 (Adım 3)

```dart
class WordPack {
  final String id;                 // "animals-1"
  final int version;
  final Map<String, String> title;
  final String category;           // animals | school | verbs | daily_life …
  final String language;           // Öğretilen dil: "de"
  final List<AgeLevel> levels;
  final List<WordCard> words;
}

class WordCard {
  final String id;
  final String text;               // "der Hund"
  final Map<String, String> translations; // {"tr": "köpek", "en": "dog"}
  final String? emoji;             // "🐶"  (görsel yoksa)
  final String? imageUrl;          // Uzak görsel (opsiyonel)
  final String? audioUrl;          // Kayıtlı telaffuz (opsiyonel, yoksa TTS)
}
```

### 3.5 Rozet 🔜 (Adım 3)

```dart
class BadgeDefinition { String id; String emoji; Map<String,String> title; String rule; int threshold; }
// rule: "stories_completed" | "word_packs_completed" | "stars_total" | "streak_days"
```

## 4. Yerel veritabanı şeması (SQLite, `sqflite`) 🔜

Ayarlar ve küçük durumlar `shared_preferences`'ta kalır. İçerik ve ilerleme kayıtları sorgulanabilir ve büyüyebilir olduğu için SQLite'a taşınır. Şema sürüm numarasıyla yönetilir: her değişiklik `onUpgrade` içinde sıralı bir göç (migration) olarak eklenir.

```sql
-- İçerik sürüm takibi (senkronizasyon)
CREATE TABLE content_meta (
  key   TEXT PRIMARY KEY,          -- 'manifest_version', 'last_sync_at'
  value TEXT NOT NULL
);

-- Hikâyeler
CREATE TABLE stories (
  id            TEXT PRIMARY KEY,
  version       INTEGER NOT NULL,
  title_json    TEXT NOT NULL,     -- {"tr": "...", "de": "...", "en": "..."}
  language      TEXT NOT NULL,
  levels        TEXT NOT NULL,     -- 'primary,secondary'
  min_age       INTEGER NOT NULL,
  max_age       INTEGER NOT NULL,
  cover_url     TEXT,
  audio_url     TEXT NOT NULL,
  duration_ms   INTEGER NOT NULL,
  segments_json TEXT NOT NULL,     -- [{startMs, endMs, text}]
  source        TEXT NOT NULL,     -- 'bundled' | 'remote'
  deleted       INTEGER NOT NULL DEFAULT 0  -- kurucu kaldırdıysa 1
);

-- İndirilmiş medya dosyaları (çevrimdışı dinleme)
CREATE TABLE media_files (
  url         TEXT PRIMARY KEY,
  local_path  TEXT NOT NULL,
  bytes       INTEGER NOT NULL,
  sha256      TEXT,
  downloaded_at INTEGER NOT NULL
);

-- Kelime paketleri ve kartlar
CREATE TABLE word_packs (
  id         TEXT PRIMARY KEY,
  version    INTEGER NOT NULL,
  title_json TEXT NOT NULL,
  category   TEXT NOT NULL,
  language   TEXT NOT NULL,
  levels     TEXT NOT NULL,
  source     TEXT NOT NULL,
  deleted    INTEGER NOT NULL DEFAULT 0
);

CREATE TABLE words (
  id                TEXT PRIMARY KEY,
  pack_id           TEXT NOT NULL REFERENCES word_packs(id) ON DELETE CASCADE,
  position          INTEGER NOT NULL,
  text              TEXT NOT NULL,
  translations_json TEXT NOT NULL,
  emoji             TEXT,
  image_url         TEXT,
  audio_url         TEXT
);
CREATE INDEX idx_words_pack ON words(pack_id, position);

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

-- Kazanılan rozetler
CREATE TABLE earned_badges (
  badge_id  TEXT PRIMARY KEY,
  earned_at INTEGER NOT NULL
);
```

Mevcut sürümdeki yıldızlar şu an `shared_preferences` içinde. Adım 3'te bunlar bir defalığına `progress` tablosuna aktarılacak, kullanıcıların ilerlemesi kaybolmayacak.

## 5. İçerik güncelleme (senkronizasyon) tasarımı 🔜 (Adım 4)

**Barındırma:** Kurucu (admin) içeriği bu depodaki `content/` klasöründe tutar. Site GitHub Pages'e her yayınlandığında bu klasör de birlikte yayınlanır, örneğin `https://edutek2027-bot.github.io/lernzeit/content/manifest.json`. Bu yöntem ücretsizdir, sunucu bakımı gerektirmez ve her değişiklik Git geçmişinde izlenir. İstenirse aynı JSON biçimi daha sonra Supabase veya Firebase Storage'a da taşınabilir; uygulamada yalnızca adres değişir.

**manifest.json**

```json
{
  "schema": 1,
  "version": 7,
  "publishedAt": "2026-12-01T10:00:00Z",
  "minAppVersion": "1.1.0",
  "stories":   [{ "id": "story-the-brave-fox", "version": 2, "url": "stories/the-brave-fox.json" }],
  "wordPacks": [{ "id": "animals-1",           "version": 1, "url": "word_packs/animals-1.json" }],
  "removed":   ["story-old-draft"]
}
```

**Akış:**

1. Uygulama açıldığında ve en geç 24 saatte bir, bağlantı varsa arka planda `manifest.json` indirilir. Ebeveyn panelinde ayrıca "İçeriği güncelle" butonu bulunur.
2. `version` yereldeki `manifest_version` değerinden büyük değilse işlem burada biter.
3. Yerel sürümü eski olan veya yerelde hiç olmayan her öğenin JSON dosyası indirilir ve şemaya göre doğrulanır. Geçersiz bir öğe atlanır ve kaydedilir; diğer öğeler işlenmeye devam eder.
4. Tüm değişiklikler tek bir SQLite işleminde (transaction) uygulanır: ekleme, güncelleme ve `removed` listesindeki öğeler için `deleted = 1`. Herhangi bir adım hata verirse işlem geri alınır, eski içerik bozulmadan kalır.
5. Medya (ses ve görsel) otomatik indirilmez. Çocuk veya ebeveyn bir hikâyede "İndir" butonuna bastığında indirilir; bu mobil veri kullanımını korur.

**Güvenlik:** Yalnızca HTTPS kullanılır. JSON alanları tür ve uzunluk kontrolünden geçer. URL'ler yalnızca izin verilen alan adından kabul edilir. Medya dosyaları manifestteki `sha256` ile doğrulanır.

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
| 2 | Sesli hikâye kütüphanesi: oynatıcı (oynat/duraklat, ±10 sn, 0.75×/1×/1.25×), metin takibi, çevrimdışı indirme, SQLite | 🔜 |
| 3 | Hafıza kartı oyunu (4×2, 4×3, 4×4), sesli telaffuz, kelime paketleri, yıldız ve rozetler | 🔜 |
| 4 | Kurucu içerik senkronizasyonu (`content/manifest.json`), ebeveyn panelinde "İçeriği güncelle" | 🔜 |
