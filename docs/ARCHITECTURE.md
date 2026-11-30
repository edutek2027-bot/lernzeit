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
├── content/                      # 🔜 Kurucunun yayınladığı uzak içerik (GitHub Pages'te)
│   ├── manifest.json
│   └── ...                       # Hikâye / kelime paketleri ve medya
├── docs/ARCHITECTURE.md          # Bu belge
├── lib/
│   ├── main.dart                 # ✅ Başlangıç, dikey ekran kilidi
│   ├── app.dart                  # ✅ MaterialApp, tema, dil, yazı boyutu, mola katmanı
│   ├── core/
│   │   ├── app_state.dart        # ✅ Profil, stil, ses, ilerleme, ekran süresi, PIN
│   │   ├── app_scope.dart        # ✅ Durum + servisleri ağaca dağıtır
│   │   ├── app_services.dart     # ✅ Veritabanı, ses, indirme, hikâye servisleri
│   │   ├── platform_storage*.dart # ✅ Mobil: yerel SQLite / Web: WebAssembly SQLite
│   │   └── theme.dart            # ✅ Stil + seviyeden ThemeData üreten tema fabrikası
│   ├── models/
│   │   ├── profile.dart          # ✅ Profile + AgeLevel (primary / secondary)
│   │   ├── user_style.dart       # ✅ ThemePalette, AppearanceMode, AppFont, TextSizeOption
│   │   ├── sound_settings.dart   # ✅ Sesli okuma, müzik, efekt
│   │   ├── subject.dart          # ✅ Mevcut dersler
│   │   ├── question.dart         # ✅ Çoktan seçmeli soru
│   │   ├── story.dart            # ✅ Hikâye + cümleler
│   │   ├── word_pack.dart        # ✅ Kelime paketi + kart
│   │   ├── memory_game.dart      # ✅ Hafıza oyunu kuralları
│   │   ├── localized_text.dart   # ✅ Üç dilli metin
│   │   └── badge.dart            # ✅ Rozet tanımları
│   ├── data/
│   │   ├── database.dart         # ✅ sqflite bağlantısı + sürümlü göçler (migrations)
│   │   ├── story_repository.dart # ✅ Paketle gelen + uzaktan gelen hikâyeler
│   │   ├── content_repository.dart # ✅ Paketle gelen + yayınlanan içerik (ortak)
│   │   ├── content_bundle.dart   # ✅ assets/content manifest okuyucu
│   │   ├── word_pack_repository.dart # ✅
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
│   │   └── content_sync.dart     # 🔜 Adım 4: uzak içerik senkronizasyonu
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

## 4. Yerel veritabanı şeması (SQLite, `sqflite`)

✅ Şema `lib/data/database.dart` içinde. Sürüm 1: `content_meta`, `stories`, `media_files`, `progress`. Sürüm 2: `word_packs`, `earned_badges`. Eski bir veritabanı açıldığında eksik göçler sırayla uygulanır ve mevcut ilerleme korunur (testle doğrulandı).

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

-- Kazanılan rozetler (sürüm 2)
CREATE TABLE earned_badges (
  badge_id  TEXT PRIMARY KEY,
  earned_at INTEGER NOT NULL
);
```

Quiz yıldızları (matematik, kelime, din ve ahlak) `shared_preferences` içinde kalır. Hikâye ve hafıza oyunu sonuçları `progress` tablosundadır. Toplam yıldız ve rozetler ikisini birlikte sayar.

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
| 2 | Sesli hikâye kütüphanesi: 12 hikâye (6 DE, 3 TR, 3 EN), oynatıcı (oynat/duraklat, ±10 sn, 0.75×/1×/1.25×), metin takibi, çevrimdışı indirme, SQLite, müzik ve efekt sesleri | ✅ |
| 3 | Hafıza kartı oyunu (4×2, 4×3, 4×4) ve animasyonlu kartlar, sesli telaffuz, 4 üç dilli kelime paketi (61 kelime), 9 rozet | ✅ |
| 4 | Kurucu içerik senkronizasyonu (`content/manifest.json`), ebeveyn panelinde "İçeriği güncelle" | 🔜 |
