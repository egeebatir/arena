# EB Stüdyo — Resmi Marka & Logo Kiti

Bu klasör, **EB Stüdyo**'nun onaylı final logosunun tüm üretim varyantlarını ve marka kurallarını barındırır.

## 1. Marka Adı Kuralı
- Stüdyonun resmi adı tüm platformlarda ve uluslararası/yabancı kanallarda değişmez biçimde **EB Stüdyo** olarak kullanılır (`EB Studio` çevirisi yapılmaz).

## 2. Resmi Renk Paleti

| Rol | Ad | HEX | RGB |
| :--- | :--- | :--- | :--- |
| Ana Zemin & Negatif Alan | **Obsidyen İndigo** | `#121022` | `18, 16, 34` |
| Ana Monogram & Tipografi | **Berrak Bebek Mavisi** | `#BCE2FF` | `188, 226, 255` |
| İç Katlama / Derinlik Vurgusu | **Antrasit Bordo** | `#622D49` | `98, 45, 73` |
| Konsol Tuşu (Üst) | Sıcak Altın | `#F7C35F` | `247, 195, 95` |
| Konsol Tuşu (Sağ) | Mercan Gül | `#F26D7D` | `242, 109, 125` |
| Konsol Tuşu (Alt) | Nane Yeşili | `#5BD9A4` | `91, 217, 164` |
| Konsol Tuşu (Sol) | Açık Lavanta | `#B594FF` | `181, 148, 255` |

- **Doku:** Zemin ve logo yüzeylerinde parlak plastik efekt yerine ince mat kağıt / saten kumlama dokusu kullanılır.

## 3. Klasör & Dosya Envanteri

### `master/` — Ana Kaynak Dosyaları
- `eb_studyo_logo_master_1024.png` — Obsidyen İndigo (`#121022`) mat zeminli final logo (`1024x1024`)
- `eb_studyo_logo_transparent_1024.png` — Arka plansız tam logo (konsol içi koyu `#121022` korunur; hem açık hem koyu zeminde net görünür)
- `eb_studyo_logo_transparent_cutout_1024.png` — Konsol içi dahil tamamen oyuk şeffaf tam logo (koyu video/web üstüne bindirme için)
- `eb_studyo_monogram_dark_1024.png` — Sadece `EB` + konsol monogramı, Obsidyen İndigo zeminli (`1024x1024`)
- `eb_studyo_monogram_transparent_1024.png` — Sadece `EB` + konsol monogramı, arka plansız (evrensel kontrast)
- `eb_studyo_monogram_transparent_cutout_1024.png` — Sadece monogram, tam oyuk şeffaf
- `eb_studyo_horizontal_transparent.png` / `eb_studyo_horizontal_dark.png` — Yatay (Monogram + `EB STÜDYO`) web navbar & video başlık kilidi (`1600x500`)

### `sizes/` — Hızlı Kullanım Boyutları
- `512x512`, `256x256`, `128x128` boyutlarında tam logo ve monogramın hem şeffaf hem koyu zeminli sürümleri.

### `favicon/` — Web & PWA İkon Seti
- `favicon.ico` (`16`, `32`, `48`, `64` çoklu çözünürlük)
- `favicon-16x16.png`, `favicon-32x32.png`, `favicon-48x48.png`, `favicon-64x64.png`
- `apple-touch-icon.png` (`180x180`, köşesiz tam kare iOS standardı)
- `android-chrome-192x192.png`, `android-chrome-512x512.png`, `site.webmanifest`

### `youtube/` — YouTube & Video Otomasyonu
- `youtube_avatar_full_800x800.png` — Yuvarlak kırpma güvenli alanlı tam logo profil fotoğrafı
- `youtube_avatar_monogram_800x800.png` — Küçük yorum/Shorts simgelerinde maksimum okunabilirlik için büyük monogram profil fotoğrafı
- `youtube_avatar_circle_preview.png` — Yuvarlak kırpma önizlemesi
- `youtube_banner_2560x1440.png` — Mobil/masaüstü `1546x423` güvenli alanına hizalı YouTube kanal kapağı
- `youtube_watermark_150x150.png` — Şeffaf video içi abone ol filigranı
- `cta_badge_icon_256x256.png` — Shorts içi CTA rozeti için şeffaf monogram ikonu

### `splash/` — Oyun Açılış Ekranları
- `splash_mobile_portrait_1080x1920.png` — Dikey mobil oyun açılış ekranı (9:16)
- `splash_desktop_landscape_1920x1080.png` — Yatay oyun / video intro açılış ekranı (16:9)
- `splash_godot_icon_512x512.png` — Godot `welcome_screen.gd` açılış ekranı için arka plansız monogram ikonu

### `banners/` — Web, Mağaza & Sosyal Medya
- `og_banner_1200x630.png` — Open Graph / WhatsApp / Discord / X bağlantı önizleme kapağı
- `google_play_studio_banner_1024x500.png` — Google Play geliştirici/stüdyo kapağı
- `social_header_1500x500.png` — X / GitHub / LinkedIn üst banner

## 4. Depo Konumları
- **Ana Arşiv (Git `arena.git`):** `futbol/store_assets/brand/eb_studyo/` (`.gdignore` altında olduğundan mobil APK boyutunu artırmaz)
- **Otomasyon & YouTube Yedeği (Git `bolgolfutbolotonom.git`):** `futbol_automation/assets/branding/eb_studyo/`
