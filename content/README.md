# Lernzeit içerik klasörü (kurucu için)

Bu klasöre eklenen hikâyeler ve kelime paketleri, **uygulama güncellemesi beklemeden** çocukların cihazlarına ulaşır. Uygulama internet olduğunda günde bir kez bu klasörü kontrol eder, yeni içeriği indirir ve cihazdaki veritabanına kaydeder. Ebeveynler de "Ebeveyn paneli → Yeni içerik" bölümünden hemen kontrol başlatabilir.

Uygulama içeriği şu adresten okur:
`https://raw.githubusercontent.com/edutek2027-bot/lernzeit/HEAD/content/manifest.json`

`HEAD`, deponun varsayılan dalı demektir. Varsayılan dala kaydedilen değişiklik yaklaşık 5 dakika içinde yayına girer.

## Klasör yapısı

```
content/
├── manifest.json            # Yayındaki içeriklerin listesi (uygulama önce bunu okur)
├── stories/                 # Hikâyeler (her biri bir JSON dosyası)
└── word_packs/              # Hafıza oyunu kelime paketleri
```

## Yeni hikâye ekleme

1. `stories/` klasörüne yeni bir dosya oluşturun, örneğin `stories/de-mein-neuer-titel.json`. Biçim için `stories/de-der-kleine-drache-fridolin.json` dosyasını örnek alın:
   - `id`: Yalnızca küçük harf, rakam ve `-` içerir. Başına dil kodu yazın (`de-`, `tr-`, `en-`).
   - `language`: Hikâyenin dili, `de`, `tr` veya `en`.
   - `segments`: Hikâyenin cümleleri, sırayla. Yeni bir paragraf başlatan cümleye `"newParagraph": true` ekleyin.
   - `cover`: Kapakta gösterilecek emoji ve renk (`#RRGGBB`).
   - `category` (isteğe bağlı): Hikâyenin hangi bölümde görüneceğini belirler. Yazılmazsa hikâye genel "Hikâyeler" kütüphanesinde görünür. `"prophets"` yazılırsa **Din ve Ahlak → Peygamber Kıssaları** rafında görünür.
   - `levels`: `["primary"]` ilkokul (6–10), `["secondary"]` ortaokul (11–14) profillerinde görünür. İkisini birden yazarsanız her iki seviyede de görünür.
   - `audioUrl` (isteğe bağlı): Ses kaydının HTTPS adresi (mp3 veya m4a). Kayıt yoksa `null` bırakın; hikâyeyi cihazın sesi okur.
2. `manifest.json` dosyasındaki `stories` listesine bir satır ekleyin:
   ```json
   { "id": "de-mein-neuer-titel", "version": 1, "url": "stories/de-mein-neuer-titel.json" }
   ```
3. `manifest.json` dosyasının en üstündeki `version` sayısını **1 artırın**. Uygulama yalnızca bu sayı arttığında yeni içerik arar.

## Yeni kelime paketi ekleme

Adımlar hikâyeyle aynıdır; dosyalar `word_packs/` klasörüne, kayıt da `wordPacks` listesine yazılır. Örnek dosya: `word_packs/food.json`.

- Her kelime üç dilde yazılır: `"text": {"de": "der Apfel", "tr": "elma", "en": "apple"}`. Almanca isimleri artikelleriyle yazın.
- Her kelimenin bir `emoji`'si (ya da `imageUrl`'i) olmalı.
- Bir pakette en az 8 kelime olmalı (4×4 tahta için).
- Kayıtlı telaffuz eklemek için (isteğe bağlı): `"audio": {"de": "https://…/apfel.mp3"}`.

## Haftalık ders konusu ekleme (Schulwoche / Wochenthema)

Okul dersleri ("Okul dersleri" ekranı) iki tür dosyadan oluşur:

- **Kurs** (`courses/…json`): ders + sınıf + okul yılı, ör. *Islamische Religion · VS 2 · 2026/27*. Kursta Avusturya müfredatının adı ve **okul takvimi** (başlangıç, bitiş ve tatiller) bulunur. Uygulama "bu hafta kaçıncı Schulwoche" hesabını bu takvimden yapar. Örnek kurs uygulamanın içindedir: `assets/content/courses/religion-islam-vs2-2026-27.json`.
- **Hafta** (`weeks/…json`): bir Schulwoche'nin konusu. Her hafta ayrı bir dosyadır; böylece tek bir haftayı düzeltmek kolaydır. Örnek: `weeks/religion-islam-vs2-w05.json`.

Bir hafta dosyasının ana alanları:

| Alan | Anlamı |
|---|---|
| `id` | ör. `religion-islam-vs2-w17` (küçük harf, rakam, `-`) |
| `courseId` | Haftanın ait olduğu kurs |
| `week` | Schulwoche numarası (1–45). Tatil haftaları sayılmaz. |
| `title`, `summary` | Wochenthema ve kısa özet |
| `lehrplanArea` | Müfredattaki yetkinlik alanı, ör. "Propheten". "Konuya göre" görünümünde gruplama buna göre yapılır. |
| `goals` | Öğrenme hedefleri ("Ich kann …") |
| `materials` | Lernmaterial: `text` (okuma metni), `concept` (kavram), `story` (bir hikâyeye bağlantı), `memory` (bir kelime paketine bağlantı) |
| `exercises` | Übungen: `multipleChoice`, `trueFalse`, `matching` (her birine isteğe bağlı `explanation`) |
| `shorts` | İsteğe bağlı kısa videolar: yalnızca `https://…mp4` dosyaları, en fazla 3 dakika |
| `quiz` | İsteğe bağlı: haftanın sonundaki bilgi yarışması (Kahoot tarzı) için `multipleChoice` ve `trueFalse` soruları (öneri: 8 soru, en fazla 40). Boş bırakılırsa uygulama soruları `exercises` ve `concept` kayıtlarından kendisi oluşturur. |

Tüm metinler `{"de": "…", "tr": "…"}` biçimindedir. **Almanca zorunludur**, Türkçe ve İngilizce isteğe bağlıdır; çeviri yoksa Almanca gösterilir.

**Haftalık plan:** Uygulama her haftayı dört adımda gösterir: 1) Öğren (`materials` içindeki metinler ve kavramlar, kart kart ve sesli), 2) Alıştırma (`exercises`), 3) Bilgi yarışması (`quiz`), 4) Hedef kontrolü (`goals`: çocuk her hedefi kendisi değerlendirir). Yarışmada en az %70 doğru ve hedef kontrolünde "henüz değil" cevabı olmazsa "Lernziel erreicht" (hedefe ulaşıldı) gösterilir.

Yeni bir hafta eklemek için:
1. Dosyayı `weeks/` klasörüne koyun.
2. Dosyayı `manifest.json` içindeki `"weeks"` listesine ekleyin.
3. Manifestin en üstündeki `version` değerini artırın.

Yeni bir sınıf (ör. VS 3) için önce bir kurs dosyası (`courses/`), sonra o kursun haftaları eklenir.

## İçerik ilkeleri (din dersi)

İçerikler Avusturya okullarındaki çocuklar için yazılır ve Avusturya'nın İslam din dersi müfredatına (Lehrplan, BGBl. II Nr. 234/2011) uygun olmalıdır:

- Savaş, cihad, aşırılıkçılık gibi kavramlar ve siyasi açıdan hassas konular (ör. Ortadoğu çatışması) kullanılmaz.
- Başörtüsü ile ilgili görsel ya da emoji (🧕) kullanılmaz.
- Barış, saygı, dinler arası diyalog, demokrasi ve insan onuru ön plandadır.

`flutter test test/content_folder_test.dart` komutu bu kelimeleri ve emojiyi otomatik olarak kontrol eder.

## Var olan bir içeriği düzeltme

1. Dosyayı düzenleyin ve dosyanın içindeki `version` değerini 1 artırın.
2. `manifest.json` içinde o öğenin `version` değerini de aynı sayıya getirin.
3. `manifest.json` dosyasının en üstündeki `version` değerini 1 artırın.

Uygulamayla birlikte gelen bir hikâyeyi (ör. `de-flo-und-der-dunkle-wald`) düzeltmek için de aynı `id`'yi kullanın ve `version` değerini 2 yapın.

## İçerik kaldırma

`manifest.json` içindeki `removed` bölümüne öğenin `id`'sini yazın ve en üstteki `version` değerini artırın:

```json
"removed": { "stories": ["de-lina-und-der-rote-ball"], "wordPacks": [], "courses": [], "weeks": [] }
```

Kaldırılan içerik cihazlarda gizlenir. Çocuğun kazandığı yıldızlar ve rozetler silinmez.

## Yayınlamadan önce kontrol

Bilgisayarınızda Flutter kuruluysa şu komutla tüm dosyaların geçerli olduğunu kontrol edebilirsiniz:

```bash
flutter test test/content_folder_test.dart
```

Bu kontrol yapılmasa bile güvenlik ağı vardır: Uygulama geçersiz bir dosyayı atlar, diğer içerikleri yine kurar ve mevcut içerik bozulmaz.

## Güvenlik kuralları

- **HTTPS:** Bütün adresler `https://` ile başlamalı.
- **Aynı sunucu:** Hikâye ve paket dosyaları `manifest.json` ile aynı sunucuda olmalı. Başka bir sunucuyu gösteren girişler reddedilir.
- **Boyut sınırı:** Bir dosya en fazla 2 MB, `manifest.json` en fazla 512 KB olabilir.
- **Yeni biçimler:** `schema` değeri yalnızca uygulamanın desteklediği sürüm (şu an `1`) olabilir. İleride biçim değişirse eski uygulamalar o içeriği yüklemez, güncellemeyi bekler.
