# Bol Gol Futbol — Google Play Console ASO, Görünürlük & Büyüme Rehberi (v2.0 — 24 Pazar)

Bu rehber, 2025/2026 Google Play algoritması, canlı `androidpublisher v3` / `playdeveloperreporting` denetimi ve `com.ebstudyo.bolgol` teknik mimarisi esas alınarak hazırlanmıştır.

## 1. Google Play Console Kategori, Etiket ve Harici Pazarlama Ayarları
**Grow users > Store presence > Store settings:**
- **Ana Kategori:** `Games > Sports` (Oyunlar > Spor)
- **5 Zorunlu Etiket (Manage tags):**
  1. `Sports` (Spor)
  2. `Soccer` (Futbol)
  3. `Offline` (İnternetsiz — en yüksek dönüşümlü orta rekabetli niş)
  4. `Single player` (Tek oyunculu)
  5. `Arcade` *(veya `Stylized`)*
- **Harici Pazarlama (External marketing):** Açık (Google'ın oyunu Play Store dışı yüzeylerde tanıtmasına izin verir).

## 2. 24 Yerelleştirilmiş Mağaza Listesi + 24 Dil IAP + 24 Dil Yatay Tablet Görseli
- **Tam 24 Google Play Pazarı (`store_assets/aso_listings.json`):**
  `tr-TR`, `en-US`, `en-GB`, `en-IN`, `es-ES`, `es-419`, `es-US`, `pt-BR`, `pt-PT`, `it-IT`, `de-DE`, `fr-FR`, `id`, `ar`, `nl-NL`, `ru-RU`, `az-AZ`, `pl-PL`, `vi`, `th`, `hi-IN`, `ms`, `ja-JP`, `ko-KR`.
- **Tam Görsel Kapsam (0 Eksik Yuvaya İndirildi):**
  - `24x` yerelleştirilmiş 512x512 RGB Uygulama İkonu (`store_assets/icons_localized/`)
  - `24x` yerelleştirilmiş 1024x500 RGB Öne Çıkan Grafik (`store_assets/feature_graphics_localized/`)
  - `144x` yerelleştirilmiş 1080x1920 RGB Telefon Ekran Görüntüsü (`store_assets/screenshots_captioned/`, 24 × 6)
  - `72x` yerelleştirilmiş 1920x1080 RGB Yatay 16:9 Tablet/Öne Çıkarma Ekran Görüntüsü (`store_assets/screenshots_landscape/`, 24 × 3 — 7" ve 10" tablet yuvalarının tamamına yüklü!)
- **In-App Product (IAP) 24 Dil Yerelleştirme (`store_assets/play_console_growth_pack/iap_listings_localized.json`):**
  - Hem `ad_free_unlock` hem `premium_unlock` Google Play ödeme penceresinde tüm 24 dilde yerel başlık ve açıklama gösterir.

## 3. Resmi 30 Saniyelik 16:9 1080p60 Tanıtım Videoları (TR & EN)
- **TR & AZ (`tr-TR`, `az-AZ`):** 30 sn 16:9 60fps sessiz-öncelikli oynanış fragmanı (`@EB_Studyoo`)
- **Global 22 Pazar:** 30 sn 16:9 60fps sessiz-öncelikli oynanış fragmanı (`@EB_Studioo`)
- İlk 1 saniyede canlı gol, reklamsız (monetization kapalı), yaş kısıtsız, 16:9 tam çerçeve.

## 4. Play Console Büyüme Süper Paketi (`store_assets/play_console_growth_pack/`)
Detaylı adım adım kurulum: `store_assets/play_console_growth_pack/PLAY_CONSOLE_GROWTH_RUNBOOK.md`
1. **Promotional Content (LiveOps — 3 Kampanya):** Sıfır metinli (`ZERO TEXT`) 1920x1080 + 1080x1080 RGB görseller ve 10 dilde başlık/açıklama (`promotional_content_liveops/`).
2. **Custom Store Listings (5 Özel Mağaza Girişi):** `youtube-shorts-tr`, `youtube-shorts-en`, `tiktok-reels-tr`, `kw-offline-football`, `kw-match-simulator` (`custom_store_listings/`).
3. **Store Listing Experiments (3 A/B Testi):** Yılsız temiz ikon (Variant B), Altın-arena ikon (Variant C), Aksiyon odaklı özellik grafiği (Variant B) ve kısa açıklama testleri (`ab_experiments/`).
4. **Play Games Services (5 Dil Başarım & Yorum Şablonları):** `play_games_services/`.

## 5. Uygulama İçi Google Play Teknik Büyüme Altyapısı (Sonraki AAB İçin Hazır)
- **Doğrulanmış Android App Links (`autoVerify="true"`):** `AndroidManifest.xml` + `GodotApp.java` + `Global.gd` -> `ebstudyo.com/simulasyon/...` linkleri doğrudan ilgili derbiyle oyunu açar.
- **Native Google Play In-App Updates:** `com.google.android.play:app-update:2.1.0` esnek güncelleme akışı (`GodotApp.java` + `Global.gd`).
- **Android Vitals Native Debug Symbols:** `build.gradle` `debugSymbolLevel 'SYMBOL_TABLE'` aktif.
- **Play Games Liderlik Tablosu UI & İndirimli IAP Teklif Desteği:** `main_menu.gd` üzerinde Google Play Sıralamaları butonu, en ucuz aktif Play Console promosyon teklifini otomatik seçme ve `NOTIFICATION_APPLICATION_RESUMED` promosyon kodu / bekleyen satın alım senkronizasyonu aktif.

## 6. Sıfır-Token Canlı Denetim & Dağıtım Komutları
```powershell
# Canlı Google Play Console tam görünürlük ve Vitals denetimi:
python tools/play_console_audit.py

# Kuru test (Google Play server-side edits().validate()):
python tools/play_console_deploy.py --action deploy_storefront_atomic --include-video --dry-run
python tools/play_console_deploy.py --action sync_iap_listings --dry-run

# Canlı mağaza güncellemesi (Production AAB hariç):
python tools/play_console_deploy.py --action deploy_storefront_atomic --include-video
python tools/play_console_deploy.py --action sync_iap_listings
```
