# Lernzeit 📚✨

Lernzeit, 6–10 yaş arası çocuklar için hazırlanmış bir eğitim uygulamasıdır. Hem **iOS** hem **Android**'de çalışır, Flutter ile geliştirilmiştir. Çevrimdışı çalışır, reklam ve takip içermez, çocuk dostudur.

## Özellikler

| Alan | İçerik |
|---|---|
| 🔢 **Matematik** | 6 seviye: elmalarla 10'a kadar toplama, çıkarma, 20 ve 100'e kadar işlemler, çarpım tablosu, bölme. Sorular her turda yeniden üretilir. |
| 🇩🇪 **Almanca** | 5 kategori (hayvanlar, yiyecekler, renkler, sayılar, okul ve aile). Resimden kelimeye ve kelimeden resme sorular sorulur. İsimler artikelleriyle (der/die/das) öğretilir. |
| 🇬🇧 **İngilizce** | Almanca ile aynı 5 kategori. |
| 🤲 **Din ve Ahlak** | 5 seviye: dürüstlük, yardımlaşma, saygı, şükür ve sabır, dinler ve bayramlar. Konular günlük hayattan senaryolarla işlenir ve her cevaptan sonra kısa bir ders verilir. |

**Çocuk dostu tasarım**
- Büyük dokunma alanları, emoji görseller, canlı renkler
- Yıldız sistemi (her seviyede en fazla 3 yıldız). Bir seviyede yıldız kazanılınca sonraki seviye açılır.
- Sesli okuma: Sorular ve kelimeler cihazın kendi metin-okuma (TTS) motoruyla, doğru telaffuzla okunur. Bu sayede henüz okuma bilmeyen çocuklar da uygulamayı kullanabilir.
- Arayüz dili: 🇹🇷 Türkçe, 🇩🇪 Deutsch, 🇬🇧 English

**Kişiselleştirme** (ana sayfada avatara dokununca "Profilim")
- 5 renk teması: Gökkuşağı, Orman, Uzay, Okyanus, Pastel. Her biri açık, koyu veya otomatik modda kullanılabilir.
- Avatar ve ad değiştirme
- Yazı tipi: Standart, **Okul yazısı** (Andika, okumayı yeni öğrenenler için) ve **Disleksi dostu** (OpenDyslexic). Yazı tipleri uygulamayla birlikte gelir, internet gerektirmez.
- 4 yazı boyutu
- Okul seviyesi (`primary` / `secondary`): Ebeveyn panelinden seçilir. Ortaokul seviyesi şimdilik daha sade bir tema getirir; içerik altyapısı hazırdır.

**Sesli hikâye kütüphanesi** 📖
- 12 özgün hikâye: 6 Almanca, 3 Türkçe, 3 İngilizce. Varsayılan dil Almanca; diğer diller tek dokunuşla seçilir.
- Oynatıcıda oynat/duraklat, 10 saniye ileri/geri, 0.75×/1×/1.25× hız ve okunan cümlenin vurgulandığı metin takibi var. Bir cümleye dokununca oradan devam edilir.
- Hikâyeler cihazın kendi sesiyle okunduğu için internetsiz çalışır. Ses kaydı olan hikâyeler cihaza indirilebilir.
- Biten her hikâye bir yıldız kazandırır.

**Hafıza oyunu** 🃏
- Resim kartı ile kelime kartını eşleştirme. Kartlar dönerek açılıyor, açılan kartın kelimesi sesli okunuyor.
- 4 kelime paketi (Hayvanlar, Okul eşyaları, Fiiller, Günlük hayat; toplam 61 kelime). Öğrenilen dil Almanca (varsayılan), Türkçe veya İngilizce olabilir. Almanca isimler artikelleriyle birlikte veriliyor.
- 3 zorluk seviyesi: 4×2, 4×3, 4×4. Hamle sayısına göre 1–3 yıldız kazanılıyor; en iyi süre kaydediliyor.

**Rozetler** 🏅: Hikâye, hafıza oyunu ve quiz başarıları için 9 rozet var. Yeni bir rozet kazanılınca kutlama penceresi açılıyor; "Rozetlerim" ekranında kilitli rozetlerin ilerlemesi görülebiliyor.

**Sesler** 🎵: Arka plan müziği (yalnızca ana sayfada), ödül ve efekt sesleri ve sesli okuma ayrı ayrı açılıp kapatılabilir. Ses dosyaları Lernzeit için sentezlendi, lisans gerektirmez.

**Yeni içerik (uygulama güncellemesi olmadan)** ☁️
- Kurucu, depodaki `content/` klasörüne hikâye veya kelime paketi ekler. Uygulama internet olduğunda günde bir kez bu klasörü kontrol edip yeni içeriği kurar. Ebeveynler de panelden hemen kontrol başlatabilir.
- Adım adım rehber: [content/README.md](content/README.md). Örnek olarak bir yeni hikâye (*Der kleine Drache Fridolin*) ve bir yeni kelime paketi (*Yiyecek ve içecekler*) yalnızca bu klasörde yayında.

**Ebeveyn alanı** 🔒
- İlk girişte bir yetişkin sorusu (örneğin 7 × 8) sorulur, ardından 4 haneli PIN oluşturulur.
- PIN düz metin olarak saklanmaz. Rastgele salt ile 10.000 tur SHA-256 özeti alınır. 5 yanlış denemeden sonra giriş 30 saniye kilitlenir.
- Ders bazında ilerleme takibi
- **Günlük ekran süresi sınırı** (15–90 dk). Süre dolunca uygulamanın üzerine "Mola zamanı" ekranı gelir. Ebeveynler bu ekrandan da panele girebilir.
- Sesli okumayı açıp kapatma, dil değiştirme, ilerlemeyi sıfırlama, tüm verileri silme

**Gizlilik ve güvenlik**
- Hesap, sunucu, reklam, analitik ve uygulama içi satın alma yoktur.
- Uygulamada `INTERNET` izni yoktur (Android release build).
- Çocuktan yalnızca bir ad/takma ad ve emoji avatar alınır. Veriler sadece cihazda (`shared_preferences`) tutulur.
- Android'de yedekleme kapalıdır (`allowBackup=false`).

## Mimari

Ayrıntılı mimari, veri modelleri, SQLite şeması ve içerik senkronizasyonu tasarımı için: [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md)

```
lib/
├── main.dart                 # Başlangıç, dikey ekran kilidi
├── app.dart                  # MaterialApp, dil, ekran süresi sayacı, mola katmanı
├── core/
│   ├── app_state.dart        # Tüm durum + kalıcı depolama (ChangeNotifier)
│   ├── app_scope.dart        # InheritedNotifier ile durum paylaşımı
│   └── theme.dart
├── content/                  # Ders içerikleri
│   ├── math_generator.dart
│   ├── vocabulary.dart
│   ├── values_content.dart   # Din ve Ahlak (TR/DE/EN)
│   └── question_bank.dart    # Seviyeye göre soru turu üretir
├── models/                   # Question, Subject, Profile
├── services/                 # PIN hash, sesli okuma (TTS)
├── screens/                  # Karşılama, Ana sayfa, Seviyeler, Quiz, Sonuç, Ebeveyn, Mola
├── widgets/
└── l10n/                     # app_tr.arb, app_de.arb, app_en.arb
```

- **Flutter 3.50 / Dart 3.14.** Material bileşenleri yeni `material_ui` paketinden gelir.
- Durum yönetimi için harici bir kütüphane kullanılmaz (`ChangeNotifier` + `InheritedNotifier`).
- Bağımlılıklar: `shared_preferences`, `flutter_tts`, `crypto`, `intl`

## Çalıştırma

```bash
flutter pub get
```

```bash
flutter run
```

```bash
flutter test
```

Mağaza derlemeleri:

```bash
flutter build appbundle --release
```

```bash
flutter build ipa --release
```

> iOS derlemesi için macOS ve Xcode gerekir. Yayın öncesinde `com.lernzeit.lernzeit` paket kimliğini, uygulama ikonlarını ve imzalama ayarlarını güncelleyin.

## Yeni içerik ekleme

- **Kelime paketi:** `assets/content/word_packs/` klasörüne bir JSON dosyası ekleyin (her kelime `de`, `tr` ve `en` yazılışıyla, en az 8 kelime) ve dosyayı `assets/content/manifest.json` içindeki `wordPacks` listesine yazın.
- **Hikâye:** `assets/content/stories/` klasörüne bir JSON dosyası ekleyin (biçim için [docs/ARCHITECTURE.md](docs/ARCHITECTURE.md#33-hikâye--libmodelsstorydart)) ve dosyayı `assets/content/manifest.json` listesine yazın. Ses kaydı yoksa hikâyeyi cihazın sesi okur. Kayıt eklemek için `audioUrl` alanına bir HTTPS adresi yazın. Uygulama güncellemesi beklemeden yayınlamak için [content/README.md](content/README.md) rehberine bakın.

- **Kelime:** `lib/content/vocabulary.dart` dosyasındaki ilgili listeye bir `VocabItem` ekleyin.
- **Din ve Ahlak senaryosu:** `lib/content/values_content.dart` dosyasına bir `ValuesItem` ekleyin. Doğru cevap her zaman ilk seçenektir; seçenekler çalışma anında karıştırılır.
- **Arayüz metni:** Metni üç `.arb` dosyasının hepsine ekleyin.

Testler, her içeriğin üç dilde de eksiksiz olduğunu ve şıkların tekrarlanmadığını otomatik olarak kontrol eder.
