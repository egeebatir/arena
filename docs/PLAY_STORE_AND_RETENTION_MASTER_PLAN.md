# Bol Gol Futbol - Google Play Dönüşüm, Mağaza Mükemmelleştirme & Tutunma Master Planı
> **Tarih:** 2027-01-02 | **Hedef Paket:** `com.ebstudyo.bolgol` (Mevcut Canlı: `v1.2.6 / Build 47`)
> **Kapsam Kuralı:** Bu belge yalnızca **planlama, tasarım stres testi, sıralama ve ajan iş bölümü** içindir. Yeni `.aab` yayını ve büyük kapsamlı geliştirme adımları kullanıcı onayıyla Faz sırasına göre başlatılacaktır.

---

## 1. Canlı Veri Özeti (Neyi Optimize Ediyoruz?)

Google Play Console (`4-31 Ara 2026`), canlı Play Store (`hl=tr`), AdMob ve `ebstudyo.com/api/studio_overview.php` canlı telemetrisi:
- **Gösterim -> Mağaza Ziyareti:** `26.800` gösterim (`%99.8` Google Play Explore) -> `534` ziyaretçi (**`%1.99`**).
- **Mağaza Ziyareti -> Yükleme Tıklaması:** Toplam **`%27.72`**, ancak keskin coğrafi ayrışma var:
  - Türkiye (`tr-TR`): **`%46.10`** (`141` ziyaret / `65` tıklama, kategori medyanı `%35`'in üstünde).
  - Brezilya (`pt-BR`): **`%22.58`** | Meksika (`es-419`): **`%21.43`** | Arjantin (`es-419`): **`%19.05`**.
  - 29-30 Aralık'ta Explore trafiği LATAM'a kayınca günlük CTR **`%19.30` / `%17.24`** seviyesine (Simülasyon en alt `%25` diliminin altına) düştü.
- **Kurulum -> İlk Açılış:** `141` -> `93` (`%66.0`, son 1-2 gün raporlama gecikmesi düzeltilse bile `~%70-71`).
- **Maç Tamamlama (Oyun İçi, Son 7 Gün):** `9` tamamlanan / `14` yarıda bırakılan (**`%39.1` tamamlama, `%60.9` erken çıkış**).
- **Silme / Tutunma:** `73` silme / `141` kurulum (`%51.8` 28g; `%57.1` son 7g), `7` günlük tutunma `2` cihaz, `0` crash / `0` ANR.
- **Sosyal Kanıt:** Konsolda `5` puan (`4.80` ort, son puan `20 Ara`), canlı mağazada **henüz görünür yıldız puanı yok** (`~10+` puan eşiği altında).

---

## 2. Faz Yapısı ve Kesin Uygulama Sırası

```
[FAZ 0: Hemen - Sunucu Ayarı (FTP Onayıyla)]
   └─ ad_config.json: interstitial_grace_matches 2 -> 3 (hazır, yerel kaydedildi)
         │
         ▼
[FAZ 1: EN YÜKSEK ÖNCELİK - AAB GEREKTİRMEZ - Google Play Sayfası Kusursuzlaştırma]
   ├─ 1A. Ham Ekran Görüntüsü Altyapısı Onarımı (dil başına gerçek UI + aksiyon anları + sıfır debug sızıntısı)
   ├─ 1B. 24-Dil Ekran Görüntüsü Yeniden Üretimi (TR, PT-BR, ES-419, ES-ES, EN + 9 oyun dili haritalaması)
   ├─ 1C. Yüksek Tempolu 18-20 sn Mağaza Promo Videoları (TR, PT-BR, ES-419/ES-ES, EN -> 24/24 dil kapsamı)
   ├─ 1D. Mağaza Metin & Dürüst Beklenti Temizliği (yanıltıcı "%100 Offline" çelişkisinin giderilmesi, "2D Fizik Simülatörü" netliği)
   ├─ 1E. Adversarial Görsel & Metin QA Kapısı (0 Türkçe/İngilizce sızıntı, 0 debug butonu, 0 kırık karakter)
   └─ 1F. Google Play Console API Dağıtımı + Store Listing A/B Deneyi (İkon & İlk 2 Ekran)
         │
         ▼
[FAZ 2: Sosyal Huni & Puan Rozeti Kırılımı (AAB Gerektirmez, Faz 1 ile Paralel Başlayabilir)]
   ├─ 2A. 2.32M Video Kitlesini Play Store Search + /indir/ Köprüsüne Bağlama (Son 2 sn sesli/görsel Play Search CTA)
   └─ 2B. Organik 10+ Puan Barajı & 4.8★ Rozetinin Mağazada Açılması (ilk aşamada topluluk/web/canlı yayın çağrısı)
         │
         ▼
[FAZ 3: v1.2.7 Ürün & Tutunma Sürümü (Planlandı & Stres Testi Yapıldı - Onay Sonrası Kodlanacak)]
   ├─ 3A. Maç Öncesi Mikro Tahmin Bloğu (0 sn tempo kaybı, 1-tık tahmin + seri ödülü)
   ├─ 3B. Hızlı Kupa & Turnuva Modları (8'li Hızlı Kupa + 16'lı Büyük Turnuva, Kupa Vitrinli)
   ├─ 3C. Boyut & Vitals Optimizasyonu (WebP -5.56 MB + R8 minifyEnabled + Edge-to-Edge temizliği, 0 fonksiyon kaybı)
   └─ 3D. Rating Prompt Eşiği (3 -> 2 tamamlanmış maç) + Çevrimdışı/Maç Hakları Dengelemesi -> QA -> AAB Yayın
```

---

## 3. FAZ 1 DETAY PLANI: Google Play Sayfasını Kusursuzlaştırma (0 Kusur Hedefi)

### 3.1 Tespit Edilen Mevcut Hatalar (Birebir Dosya ve Kök Neden)
1. **Tek İngilizce Kaynak Hatası (`tools/generate_aso_screenshots.py` satır 88-96):** `SLOTS_GLOBAL` tüm 23 yabancı dil (`pt-BR`, `es-419`, `es-ES`, `de-DE`, `fr-FR`, `it-IT`, `ru-RU`, vb.) için `en-IN/` klasöründeki ham İngilizce ekran görüntülerini kullanıyor. Oysa oyun 9 dili (`TR`, `ENG`, `ESP`, `POR`, `ITA`, `RUS`, `UZB`, `DEU`, `FRA`) yerel olarak destekliyor.
2. **Ekran Görüntüsünde Debug & Dil Sızıntısı:**
   - `es-419/06_daily_wheel_offline.png`: `"1 FREE SPIN Hazır!"` (Türkçe sızıntı), arka planda `TURN OFF ELITE` debug butonu, İngilizce menü ve Şans Çarkı görüntüsünün üstünde alakasız `"JUEGA OFFLINE SIN INTERNET"` başlığı.
   - `tr-TR/06_daily_rewards_skins.png`: `"Obsidyen, Lav, Buz arenaları"` başlığının altında tüm ekranı kaplayan Şans Çarkı (hiçbir arena/top görünmüyor) + arkada `ELİT KAPAT` debug butonu.
   - `pt-BR/02_232_teams_8_leagues.png`: İngilizce menü içinde Türkçe yazılı `BARSELONA SC` takım adı.
3. **Statik / Hareketsiz Maç Kareleri:** İlk 2 ekran görüntüsünde toplar boş çemberde hareketsiz duruyor; `"GOL!"` patlaması, hareket izi, dönen kale aksiyonu, sarı/kırmızı kart veya Penaltı Bonusu görünmüyor.
4. **Promo Video Eksikliği (`3/24` Dil):** `tools/build_play_store_trailers.py` sadece `tr` ve `en` şablonuna sahip; `tr-TR` dahil `21/24` dilde Google Play'de promo video boş. Ayrıca mevcut video 30 sn ve `"%100 İNTERNETSİZ OYNA"` çelişkisi içeriyor.
5. **Yanıltıcı "%100 Offline" Vaadi (`store_assets/aso_listings.json` + `generate_aso_screenshots.py`):** 2 maçlık çevrimdışı kilit varken mağaza başlık/alt başlıklarında `"İnternetsiz"` / `"100% Offline"` / `"Sin Internet"` demek doğrudan beklenti kırılması ve silme üretiyor.

### 3.2 Faz 1 Alt İş Paketleri ve Ajan Dağılımı

| İş Paketi | Sorumlu Ajan | Yapılacak Net İşler | Çıktı / Kabul Kriteri |
| :--- | :--- | :--- | :--- |
| **P1.1 - Ham Yakalama Motoru Temizliği** | `engine_master` (veya `eb-video-producer`) | `tools/capture_web_screenshots.gd` / `tools/showcase_menu_runner.gd` güncellenir: (a) 9 oyun dilinin tamamında (`TR, ENG, ESP, POR, ITA, RUS, UZB, DEU, FRA`) ayrı temiz ham ekranlar çekilir (`is_premium=false` veya debug `PRO_OFF` butonu gizli), (b) Maç içi yakalamalar tam **"GOL!" patlaması + hareket izi + Penaltı Bonusu / Kart aktif** tepe karelerinde dondurulur, (c) Mağaza/Skin ekranı Şans Çarkı kapalıyken Obsidyen/Lav/Buz toplarını doğrudan gösterir, (d) Yabancı dil ekranlarında `BARSELONA SC` görünümü yerine temiz lig/derbi eşleşmeleri (örn. `R. MADRID vs LIVERPOOL`, `BRAZIL vs ARGENTINA`, `GALATA vs FENER` TR'de) seçilir. | 9 dilde sıfır debug butonlu, aksiyonlu, yüksek çözünürlüklü ham PNG seti. |
| **P1.2 - 24-Dil Ekran Görüntüsü Pipeline & Metin Hizası** | `aso_specialist` + `eb-creative-director` | `tools/generate_aso_screenshots.py` güncellenir: (a) `LOCALE_RAW_MAP` eklenir (`pt-BR/pt-PT -> POR`, `es-419/es-ES/es-US -> ESP`, `de-DE -> DEU`, `fr-FR -> FRA`, `it-IT -> ITA`, `ru-RU -> RUS`, `uz -> UZB`, `tr-TR/az-AZ -> TR`, diğerleri -> `ENG`), (b) İlk 2 slayt başlıkları oyunun doğasını ilk 1 saniyede netleştirir: **"SEÇ • TAHMİN ET • SİMÜLE ET"** / **"2D FİZİK MAÇ SİMÜLATÖRÜ"** (yanlış joystick beklentisini keser), (c) Slayt 6'daki yanıltıcı `"100% OFFLINE"` başlığı yerine gerçek güç vurgulanır: **"ÖZEL TOPLAR, ARENALAR VE ŞANS ÇARKI"** (veya offline kilit kalkacaksa ancak o zaman offline yazılır), (d) 6 telefon + 3 tablet 7" + 3 tablet 10" tüm 24 dilde yenilenir. | 24 dilde 1080x1920 + 1920x1080 hatasız RGB PNG seti; sıfır dil karışımı. |
| **P1.3 - 4 Dilde 18-20 sn Yüksek Tempolu Promo Video** | `eb-video-producer` + `eb-creative-director` | `tools/build_play_store_trailers.py` genişletilir: 30 sn yerine **18-20 sn** hızlı kesimli, ilk **2.5 saniyede gol patlaması + skorbord + fizik sekmesi** gösteren 4 ayrı 16:9 1080p60 trailer üretilir: **TR** (`tr-TR`, `az-AZ`), **PT-BR** (`pt-BR`, `pt-PT`), **ES** (`es-419`, `es-ES`, `es-US`), **EN** (kalan 17 global dil). `"%100 Offline"` alt yazısı çıkarılır. YouTube kanallarına (TR -> `@EB_Studyoo`, EN/PT/ES -> `@EB_Studioo` liste dışı/herkese açık politikaya uygun) yüklenir. | `24/24` dilde canlı Promo Video URL kapsama oranı (`3/24 -> 24/24`). |
| **P1.4 - Mağaza Metin (ASO) & Beklenti Dürüstlüğü Denetimi** | `aso_specialist` + `eb-youtube-seo` | `store_assets/aso_listings.json` 24 dilde taranır: (a) Kısa açıklamalardaki çelişkili `"%100 Offline"` / `"İnternetsiz"` vurgusu gerçek durumla hizalanır (ya kilit v1.2.7'de kalkana kadar `"Hızlı 2D Fizik Futbol Simülatörü"` olarak yazılır ya da açıkça belirtilir), (b) `ja-JP` (`982` karakter) ve `ko-KR` (`1116` karakter) zayıf açıklamaları `2000+` karaktere çıkarılır, (c) İlk 2 cümlede oyunun **"gerçek zamanlı 2D fizik maç simülatörü"** olduğu şeffafça vurgulanır, (d) Sıfır em-dash (`—`), sıfır AI-slop. | 24/24 dilde `>=1800` karakter, %100 dürüst ve yüksek arama niyetli ASO metni. |
| **P1.5 - Adversarial Görsel & Dil QA Kapısı** | `eb-distribution-qa` + `adversarial_qa` | Üretilen her ana dilin (`tr-TR`, `pt-BR`, `es-419`, `es-ES`, `en-US`, `de-DE`, `fr-FR`, `ru-RU`, `ar`) 6 ekran görüntüsü ve 4 promo videosu tek tek görsel olarak okunur/izlenir: (a) Debug butonu var mı? (b) Farklı dil kelimesi sızmış mı? (c) Başlıkla alt görsel eşleşiyor mu? (d) Metin kırpılması / kontrast hatası var mı? | %100 `PASS` raporu olmadan `play_console_deploy.py` çalıştırılmaz. |
| **P1.6 - Play Console API Yayını & Store Listing A/B Testi** | `aso_specialist` | `tools/play_console_deploy.py` ile metinler, ekran görüntüleri ve 24/24 promo video URL'leri Play Console'a işlenir. Ardından Play Console'da **Store Listing Experiment (A/B Testi)** kurgulanır: `tr-TR` ve `pt-BR`/`es-419` için Mevcut İkon vs Yüksek Kontrastlı Dinamik Aksiyon İkonu (ve/veya `"2027"` rozetli vs rozetsiz ikon). | Canlı 24/24 güncelleme + ölçülebilir CTR artış deneyi. |

---

## 4. FAZ 3 TASARIM & STRES TESTİ: Yeni Oynanış Özellikleri (Kodlanmayacak - En İdeal Tasarım)

Bu bölümdeki iki özellik henüz **kodlanmayacaktır**. Amaç, uygulanmadan önce tüm zayıf noktalarını stres testine sokarak en sade, en hızlı ve tutunmayı en çok artıran şekle getirmektir.

### 4.1 Maç Öncesi Mikro Tahmin Bloğu (Pre-Match Micro Prediction)

#### Stres Testi (Neler Yanlış Gidebilirdi?)
- **Hata Riski 1 (Tempo Katili Modal):** Maça basınca ekrana kocaman bir "Tahminini Seç" penceresi açmak, 36 saniyelik hızlı oyunun en büyük gücünü (hız) öldürür.
- **Hata Riski 2 (Zorunlu Seçim):** Sadece hemen simülasyon izlemek isteyen oyuncuyu zorla 2. kez tıklatmak sürtünme yaratır.
- **Hata Riski 3 (Skor Tahmini Fazla Zor):** "Tam skor bil (örn. 3-2)" istemek tutturma oranını `%5`'e düşürür, oyuncu hep kaybedip sıkılır.

#### En İdeal Tasarım (Sıfır Tempo Kaybı, Maksimum Dopamin)
- **Konum:** `main_menu.gd` içinde takım önizleme kartı ile `MAÇI BAŞLAT` butonu arasına oturan **tek satırlık ince pill şeridi (`44-48 px` yükseklik)** - ek pencere/modal YOK!
- **Görünüm:**
  - `[ 🔥 GAL ]   [ 🤝 X ]   [ FEN ]` (3 kompakt dokunmatik pill + sağda ufak `+40 🪙` rozeti).
  - **Varsayılan:** Seçimsiz (veya isteğe bağlı son tercih kapalı). Oyuncu isterse **hiç dokunmadan** doğrudan `MAÇI BAŞLAT`'a basar (**0.0 sn ekstra bekleme**).
  - Oyuncu tek dokunuşla bir tarafı (veya Berabere'yi) seçerse pill altın/yeşil parlar ve hemen `MAÇI BAŞLAT`'a basar.
- **Maç İçi Geri Bildirim (`pitch.gd`):**
  - Skorbordun hemen altında çok küçük bir rozet: `TAHMİN: GAL` (aktif olarak öndeyse yeşil parlar, gerideyse nabız atar). Bu tek küçük rozet, 36 saniyelik pasif izlemeyi **aktif heyecana** çevirir ve `%60.9` erken maç terk oranını sert düşürür!
- **Maç Sonu Ödülü & Seri (Streak):**
  - Doğru Ev/Dep tahmini: **`+40 Jeton` + `🔥 Seri x2, x3...`** (Berabere doğru tahmini daha zor olduğu için **`+90 Jeton`**!).
  - Yanlış tahmin: **Ceza yok (0 jeton kaybı)** - asla oyuncu cezalandırılmaz, sadece seri sıfırlanır.
  - 3 üst üste doğru tahmin = **"Kahin / Maç Uzmanı" mini kutlaması + ekstra bonus** -> Oyuncuyu "1 maç daha tahmin edip seriyi bozmayayım" döngüsüne sokar.
- **İstatistik & Liderlik Bağlantısı:** İstatistik sekmesine `En Uzun Tahmin Serisi` ve `Doğru Tahmin %` eklenir (sıfır sunucu maliyeti, tamamen yerel + Cloud Save uyumlu).

### 4.2 Hızlı Kupa & Turnuva Modları (Quick Cup & Tournament)

#### Stres Testi (Neler Yanlış Gidebilirdi?)
- **Hata Riski 1 (Uzun Sıkıcı Lig):** 20 takımlı 38 haftalık lig yapmak mobilde kimsenin bitiremeyeceği bir yük olur.
- **Hata Riski 2 (Yarı Finalde Enerji Duvarı):** Günlük 5 maç hakkı varken 4 maçlık turnuvanın Finalinde "Maç hakkın bitti, 50 jeton ver / reklam izle" demek oyuncuyu anında uygulamayı sildirir!
- **Hata Riski 3 (Kapanınca İlerleme Kaybı):** Oyuncu Çeyrek Finalden sonra uygulamayı kapatıp ertesi gün açtığında turnuva silinirse hayal kırıklığı yaşar.
- **Hata Riski 4 (Beraberlik Kilitlenmesi):** Eleme maçı `2-2` biterse turu kim geçecek? (Mutlaka Altın Gol / Seri Uzatma kuralı şart!)

#### En İdeal Tasarım (2-3 Dakikalık Yüksek Tutunma Döngüsü)
1. **Format Seçenekleri (Başlangıç İçin 2 Sade Format):**
   - **Hızlı Kupa (8 Takım - 3 Maç):** Çeyrek Final -> Yarı Final -> Final. (24 sn veya 36 sn maçla toplam **1.5 - 2.5 dakika** = 1 otobüs durağında kupa kaldırılabilir!)
   - **Büyük Turnuva (16 Takım - 4 Maç):** Son 16 -> Çeyrek -> Yarı -> Final (Hızlı Kupa'da 1 kupa kazandıktan sonra veya doğrudan seçilebilir).
2. **Hazır Kupa Şablonları (Mevcut 232 Takım + 46 Milli Takımla Sıfır Yeni Varlık İhtiyacı):**
   - `Türkiye Kupası` (Süper Lig + 1. Lig devleri)
   - `Avrupa Şampiyonlar Kupası` (Real Madrid, Barcelona, Liverpool, Bayern, PSG, Inter, GS, FB...)
   - `Dünya Kupası` (46 Milli Takım havuzundan 8/16 ülke)
   - `Özel Kupa` (Oyuncu kendi takımını seçer, rakipler rastgele veya seçili ligden kurayla gelir)
3. **Sıfır Tempo Kaybı Akışı:**
   - Oyuncu kendi takımını seçer. Diğer eşleşmelerin skorları (yapay zeka maçları) **anında fizik/hızlı hesaplama ile** şemada görünür; oyuncu **sadece kendi takımının maçlarını** izler (diğer 3 çeyrek finali beklemek zorunda kalmaz!).
   - **Beraberlik Çözümü (Altın Gol - Golden Goal):** Eleme maçı berabere biterse `ALTIN GOL!` pop-up'ı ile kale büyür/hız artar, **ilk golü atan anında turu geçer** (en fazla 5-10 sn ek heyecan, müthiş drama!).
4. **Ekonomi & Reklam Kuralı (Kritik!):**
   - Turnuvaya başlarken **tek seferde sadece 1 maç hakkı** tüketilir (veya tamamen ücretsiz günlük 1 Kupa hakkı verilir). **Turnuva ortasında (Yarı Final / Final) asla "Maç hakkı bitti" duvarı çıkmaz.**
   - Oyuncu elenirse: Tek seferlik **"Rövanş Hakkı (Ödüllü Video ile bu turu tekrar oyna)"** seçeneği sunulur -> Hem doğal, rahatsız etmeyen Rewarded Ad geliri üretir hem oyuncu kazanır!
   - Şampiyonluk ödülü: **Konfetili Kupa Kaldırma Ekranı + `+150 Jeton` + İstatistiklerde "Kupa Müzesi" sayacı + Google Play Başarımı + Paylaşılabilir Şampiyonluk Kartı (`ebstudyo.com/indir/`)**.
5. **Kalıcı Kayıt:** Turnuva ağacı (`bracket_state`) her tur sonrası `user://` içine kaydedilir; oyuncu ertesi gün dönüp Final maçını oynayabilir (Day-1 / Day-7 retention motoru).

### 4.3 Faz 3 Teknik Boyut & Vitals İyileştirmesi (Sıfır Fonksiyon Kaybı)
- **WebP Dönüşümü:** Play Console'un doğrudan işaret ettiği `5.56 MB` (`%15.2`) görsel tasarrufu (kayıpsız/yüksek kaliteli WebP; 0 görsel kalite kaybı).
- **R8 Kod Küçültme (`minifyEnabled true` + `shrinkResources true`):** `android/build/build.gradle` release bloğunda Godot JNI, AdMob, Google Play Billing, Play Games ve `GodotApp` keep-rule dosyası (`proguard-rules.pro`) ile kullanılmayan kütüphane DEX kodunun (`16.6 MB` raw DEX) temizlenmesi -> `~36.5 MB` indirme boyutunu **`~27-29 MB`** bandına indirir, soğuk açılışı hızlandırır. (Mutlaka gerçek Android cihaz / AVD smoke testi ile doğrulanır).
- **Edge-to-Edge Deprecated API Temizliği:** Play Console'daki uyarıyı kaldıracak modern `WindowInsetsController` / `EdgeToEdge` uyumu.
- **Puanlama Eşiği:** `should_show_rating_prompt()` eşiği `3` maçtan `2` tamamlanmış pozitif maça (veya ilk Kupa Finali / 2x Tahmin Serisi anına) çekilerek `4.8★` rozetinin hızla mağazada görünür olması sağlanır.

---

## 5. Tam Ajan İş Bölümü Özeti (Kimin Ne Zaman Ne Yapacağı)

| Sıra | Faz | Ajan / Rol | Görev Özeti | Paralel mi? |
| :---: | :--- | :--- | :--- | :--- |
| **1** | Faz 0 | `web_architect` | `webfutbol/api/ad_config.json` (`interstitial_grace_matches: 3`) canlı FTP deploy (kullanıcı onayıyla) | Tekil (1 dk) |
| **2** | Faz 1 | `engine_master` | Ham ekran yakalama scriptlerini (`showcase_menu_runner.gd` vb.) 9 dilde temiz + aksiyonlu ("GOL!", kart, penaltı, skinler) hale getir | Sıralı başlangıç |
| **3** | Faz 1 | `eb-creative-director` + `aso_specialist` | `generate_aso_screenshots.py` 24-dil haritalaması + yeni dürüst başlıklar + `aso_listings.json` 24-dil temizliği (`ja-JP`, `ko-KR`, offline hizası) | 2 bittikten sonra (4 ile paralel) |
| **4** | Faz 1 | `eb-video-producer` | `build_play_store_trailers.py` ile 4 dilde (TR, PT-BR, ES, EN) 18-20 sn aksiyonlu promo video render + YouTube yükleme | 3 ile paralel |
| **5** | Faz 1 | `eb-distribution-qa` + `adversarial_qa` | Tüm ekran görüntüleri (TR/PT-BR/ES-419/EN/DE/FR/RU/AR) + 4 video + 24 dil metin üzerinde sıfır hata QA kapısı | 3 & 4 sonrası zorunlu kapı |
| **6** | Faz 1 | `aso_specialist` | `play_console_deploy.py` ile Play Console canlı mağaza güncellemesi + Store Listing A/B Testi kurulumu | 5 PASS sonrası |
| **7** | Faz 2 | `eb-social-dispatcher` + `eb-youtube-seo` | Shorts/Reels/TikTok son 2 sn "Google Play'de Bol Gol Futbol ara" sesli/görsel CTA + sabit yorum hunisi | Faz 1 ile paralel |
| **8** | Faz 3 | `engine_master` + `ui-ux-designer` | *(Onay sonrası)* `v1.2.7`: Mikro Tahmin Bloğu + 8'li/16'lı Hızlı Kupa/Turnuva + WebP/R8/Edge-to-Edge | Faz 1 sonuçları görüldükten sonra |
| **9** | Faz 3 | `adversarial_qa` + `version_release_controller` | Headless + AVD/Cihaz R8/AdMob/Billing/Turnuva doğrulama + kullanıcı onayıyla `v1.2.7` AAB yayını | 8 sonrası |

---

## 6. Başarı Ölçüm Metrikleri (Faz 1 Sonrası 14 Günlük Hedefler)
- **LATAM (`pt-BR`, `es-419`) Mağaza CTR:** `%19-%22` -> **`%32-%40+`**
- **Genel Mağaza CTR:** `%17-%27` -> **`%38+`** (Simülasyon kategori medyanı `%35`'in kalıcı olarak üstü)
- **Promo Video Kapsama:** `3/24` -> **`24/24`**
- **Canlı Görünür Yıldız Puanı:** `Yok (5 puan)` -> **`10+ puan / 4.7★+ görünür rozet`** (Explore -> Ziyaretçi oranını `%1.99`'dan `%3.5-%5.0`'a taşır)
- **Faz 3 (`v1.2.7`) Sonrası Hedefler:** Maç tamamlama `%39.1 -> %70+`, 28g silme oranı `%51.8 -> <%30`, 7 günlük tutunma `2 cihaz -> %15+ D7`.
