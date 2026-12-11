# Bol Gol Futbol — Google Play Console ASO, Görünürlük & Büyüme Rehberi

Bu rehber, 2025/2026 Google Play algoritması, indie geliştirici deneyimleri (`r/gamedev`, `r/androiddev`, `r/AppStoreOptimization`) ve mevcut `com.ebstudyo.bolgol` analizine göre hazırlanmıştır.

## 1. Google Play Console Kategori ve Etiket (Tags) Ayarları
Google Play "Benzer Oyunlar" (Similar Apps) ve Keşfet (Browse) önerileri büyük ölçüde **1 Ana Kategori + 5 Etiket** kombinasyonuyla tetiklenir:
- **Ana Kategori:** `Games > Sports` (Oyunlar > Spor)
- **5 Zorunlu Etiket (Store Settings > Manage tags):**
  1. `Sports` (Spor)
  2. `Soccer` (Futbol)
  3. `Offline` (Çevrimdışı / İnternetsiz — en yüksek dönüşümlü orta rekabetli niş!)
  4. `Single player` (Tek oyunculu)
  5. `Stylized` (Stilize) *(alternatif A/B: `Arcade` veya `Casual`)*

## 2. 14 Yerelleştirilmiş Mağaza Listesi (Hazır: `store_assets/aso_listings.json`)
- **8 Çekirdek Pazar (Yükseltildi):** `tr-TR`, `en-US`, `en-GB`, `en-IN`, `es-ES`, `es-419`, `pt-BR`, `it-IT`
  - `tr-TR` kısa açıklamasında düşük hacimli *"çevrimdışı"* yerine yüksek hacimli **"internetsiz futbol oyunu"** başa alındı.
  - `en-US` ("soccer game"), `en-GB/en-IN` ("football game"), `es-*` ("juego de fútbol sin internet"), `pt-*` ("jogo de futebol sem internet"), `it-IT` ("gioco di calcio senza internet") anahtar kelime çekirdekleri doğal metin akışıyla başlık ve kısa açıklamaya yerleştirildi.
- **6 Yeni Yüksek Hacimli Android Futbol Pazarı (Eklendi):** `de-DE` (Almanya), `fr-FR` (Fransa), `pt-PT` (Portekiz), `id` (Endonezya — dünyanın en büyük 3 Android futbol pazarından biri), `ar` (MENA & Suudi Pro Lig), `nl-NL` (Hollanda).
  - Tüm yeni pazarlarda oyun içi menü dillerinin (TR, EN, ES, PT, IT) dürüst açıklaması eklendi.

## 3. Görsel Varlıklar & Google Play Öne Çıkarma (Featuring) Uygunluğu
- **Uygulama İkonu (`store_assets/icon_512x512.png`):** 512x512, 24-bit RGB (şeffaflıksız), 48dp küçültmede anında okunan çember saha + ağa giden top + altın hareket yayı.
- **Öne Çıkan Grafik (`store_assets/feature_graphic_1024x500.png`):** 1024x500, 24-bit RGB. Merkez `x=435..589` bölgesi Google Play tanıtım videosunun **Oynat (Play)** butonu için bilinçli olarak boş bırakıldı; sağda gerçek dairesel arena + RMA vs BAR çarpışması, solda net `BOL GOL FUTBOL` + `EB STÜDYO` kilidi yer alır.
- **Dikey Ekran Görüntüleri (`store_assets/screenshots_captioned/<locale>/`):** 14 dil × 6 adet = 84 adet 1080x1920 24-bit RGB. İlk 3 slaytta yatay kaydırmayı tetikleyen kesintisiz panoramik saha yayı, sıfır debug butonu (`ELİT KAPAT` kaldırıldı), Arapça (`ar`) için yerel RTL HarfBuzz dizgisi.
- **Yatay 16:9 Öne Çıkarma Ekran Görüntüleri (`store_assets/screenshots_landscape/`):** Google Play'in Ana Sayfa/Önerilen Oyunlar algoritmasına girmek için istediği **en az 3 adet 1920x1080 yatay 16:9 görsel** (`tr-TR` ve `en-US`) üretildi. Tablet (7" / 10") ve Chromebook bölümlerine veya telefon slaytlarının 6-8. yuvalarına yüklenebilir.

## 4. Tanıtım Videosu (Promo Video) Kontrol Listesi
- Mevcut URL: `https://www.youtube.com/watch?v=PpsFRkMTllA`
- **Doğrula:**
  1. Video **16:9 yatay** veya temiz çerçeveli mi? (Google Play mağaza başlığında 16:9 oynar; dikey Shorts videosu kenarlarda siyah boşluk bırakabilir — en iyi dönüşüm için 25-30 saniyelik 16:9 dinamik derbi/gol kolajı önerilir.)
  2. Videoda **YouTube reklamları (monetization) kapalı** olmalı ve **yaş kısıtlaması olmamalı**.
  3. İlk **5 saniyede** doğrudan gol ve dairesel arena fiziği gösterilmeli (sessiz otomatik oynatma için görsel aksiyon şart).

## 5. Google Play Store Listing Experiments (A/B Test Planı)
Canlı yayın sonrası veriye dayalı dönüşüm artışı (CVR hedefi: organik %3-%5+, YouTube/TikTok trafiği %15+):
1. **Test 1 (14 Gün — İkon):** Yeni çember saha + ağa giden top ikonu vs. kulüp çarpışmalı alternatif varyant.
2. **Test 2 (14 Gün — İlk 2 Ekran Görüntüsü Sırası):** `TR` için Slot 1 `FEN 2-1 GAL` vs. Slot 1 `232 Takım Seçim Ekranı`.
3. **Test 3 (14 Gün — Özel Mağaza Girişi / Custom Store Listing):** YouTube Shorts ve TikTok'tan gelen trafik (`?utm_source=youtube_shorts`) için doğrudan canlı derbi maçını ilk sırada açan özel mağaza girişi.

## 6. Algoritma Dışı (Off-Metadata) Büyüme Döngüsü
- **Android Vitals:** Çökme oranı `< %0.5`, ANR `< %0.2` (mevcut 33.72 MB indirme boyutu, düşük boyutlu oyun avantajı sağlar).
- **Yorum Hızı (In-App Review):** Oyuncu 3. galibiyetini veya ilk farklı derbi galibiyetini aldığında Google Play In-App Review API tetiklenerek yüksek puanlı organik yorum akışı hızlandırılabilir (gelecek sürüm önerisi).
- **Canlı Yayın + Web Köprüsü:** `ebstudyo.com` ve YouTube Shorts'taki görsel dil (Gece Çimi `#091914` + Stadyum Yeşili `#1F9D63` + Gol Altını `#F5A623`) Google Play sayfasıyla artık %100 aynı; reklam/video ile mağaza sayfası arasındaki görsel tutarlılık hemen çıkma (bounce) oranını düşürür.

## 7. Onay Sonrası Güvenli Yayın Komutları (Kullanıcı Onayı Gerektirir)
```powershell
# 1. Önce kuru test (dry-run):
python tools/play_console_deploy.py --action update_listings --dry-run
python tools/play_console_deploy.py --action update_screenshots_batch --dry-run

# 2. Kullanıcı onayladıktan sonra canlı güncelleme:
python tools/play_console_deploy.py --action update_listings --include-video
python tools/play_console_deploy.py --action update_screenshots_batch
python tools/play_console_deploy.py --action update_graphics --lang tr-TR
python tools/play_console_deploy.py --action update_graphics --lang en-US
```
