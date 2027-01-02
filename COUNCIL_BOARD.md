# 🏛️ EB STÜDYO: ÇOKLU-AJAN MECLİSİ (COUNCIL BOARD)
> **Ekosistem Durum ve Karar Masası (Blackboard)**  
> *Son Güncelleme: 2027-01-02* | *Aktif Görev: 🚀 60 GÜNLÜK MASTER BÜYÜME SEFERİ (2026-12-13 -> 2027-02-13)*

> [!IMPORTANT]
> **🎯 2 OCAK 2027 - GOOGLE PLAY DÖNÜŞÜM, MAĞAZA MÜKEMMELLEŞTİRME & TUTUNMA MASTER PLANI OLUŞTURULDU**
> - **Canlı Teşhis (`com.ebstudyo.bolgol`, Son 28g):** `26.800` gösterim (%99.8 Explore) -> `534` ziyaretçi (`%1.99`) -> `148` yükleme tıklaması (`%27.7`; TR `%46.1`, LATAM `%19-%22`) -> `141` kurulum / `73` silme (`%51.8`, son 7g `%57.1`), `0` crash / `0` ANR. Oyun içi telemetride maç tamamlama oranı `%39.1` (`9` tam / `14` erken çıkış).
> - **Onaylanan Hızlı Ayar:** `webfutbol/api/ad_config.json` içinde `interstitial_grace_matches: 3` yerel olarak güncellendi (canlıya geçiş için FTP deploy onayı bekleniyor).
> - **Master Plan & Ajan İş Bölümü:** Tüm sıralama, Faz 1 (AAB gerektirmeyen 24-dil ekran görüntüsü temizliği + 4 dilde 18-20 sn Promo Video + ASO beklenti hizası), Faz 2 (2.32M sosyal huni & 10+ puan rozeti) ve Faz 3 (kodlanmadan stres testi yapılmış Maç Öncesi Mikro Tahmin Bloğu, 8'li/16'lı Hızlı Kupa/Turnuva Modu ve sıfır fonksiyon kayıplı WebP/R8 boyut optimizasyonu) `docs/PLAY_STORE_AND_RETENTION_MASTER_PLAN.md` dosyasına işlendi. Şimdilik yeni `.aab` yayını ve büyük kapsamlı geliştirme başlatılmadı; kullanıcıdan Faz 1 başlangıç onayı bekleniyor.

> [!CAUTION]
> **🌐 14 MART 2027 — `ebstudyo.com` DOMAIN TRANSFER PROTOKOLÜ (76.43 EUR YENİLEME TUZAĞI)**
> - **Mevcut Durum:** `ebstudyo.com` (`ID: #32984414`) Register.it üzerinde, `Manual renewal` aktif, bitiş tarihi **14 Mart 2027**. Register.it 2. yıl yenileme için **€76.43** (€62.65 + %22 KDV) istiyor. **ÖDENMEYECEK ve expire olmasına izin verilmeyecek.**
> - **Güvenli Transfer Penceresi:** **15 Şubat 2027 - 25 Şubat 2027** (en geç 1 Mart 2027; ICANN transferi ~5 gün sürer, kalan günler yanmaz, 14 Mart 2028'e uzar).
> - **Hedef Firmalar & Kuponlar:**
>   1. Önce **Spaceship.com** (`SPSCOMTR` transfer kuponu ~\$3.94) veya [tldes.com/com](https://tldes.com/com) / [tld-list.com](https://tld-list.com) canlı `.com` transfer kampanyaları kontrol edilecek.
>   2. Alternatif (sabit toptan fiyat, zam yok): **Cloudflare Registrar** (~\$11.17) veya **Porkbun** (~\$11.81).
> - **Adımlar:** Register.it panelinde Transfer Lock kapat -> Auth Code (EPP) al -> yeni firmada Transfer Domain başlat -> DNS kesintisiz geçişi doğrula.

> [!NOTE]
> **✅ 31 ARALIK 2026 - SOSYAL PROFİL LİNKLERİ & `/indir/` İNGİLİZCE YÖNLENDİRME SENKRONU**
> - **YouTube TR (`@EB_Studyoo`):** `ÜCRETSİZ WEB SİTEMİZ` (`https://www.ebstudyo.com`) korundu; `Bol Gol Futbol İndir` -> `https://www.ebstudyo.com/indir/?src=yt&utm_medium=bio&lang=tr` canlıya alındı.
> - **YouTube ENG (`@EB_Studioo`):** `FREE TO PLAY WEBSITE` -> `https://www.ebstudyo.com/en/` ve `Download Bol Gol Futbol` -> `https://www.ebstudyo.com/indir/?src=yt&utm_medium=bio&lang=en` canlıya alındı.
> - **Instagram (`@eb_studyo`):** Meta Business Suite (`Edit Instagram Profile -> Edit Links`) üzerinden güncellendi ve canlıda doğrulandı: `Bol Gol Futbol İndir` -> `https://www.ebstudyo.com/indir/?src=ig&lang=tr`.
> - **Köprü Sayfası & Çoklu Dil Düzeltmesi (`webfutbol`):** `indir/index.html` açık `?lang=` parametresini artık Google Play (`&hl=en`), oyun sayfası (`?lang=en`) ve üst marka bağlantısına (`/en/`) aktarıyor (parametresiz ziyaretlerde diğer ülkelerin Play dili ezilmiyor). `/` ve `/bol-gol-futbol/` sayfalarındaki kalan üst/alt menü, `<title>`, simülatör ve fikstür etiketleri 5 dilde (`tr`, `en`, `es`, `pt`, `it`) `i18n-home.js?v=20261231a` içine eklendi.
> - **DNS Notu:** `indir.ebstudyo.com` alt alan adı henüz çözümlenmediği için aktif canlı adres `https://www.ebstudyo.com/indir/` olarak kullanılıyor.

> [!NOTE]
> **✅ 30 ARALIK 2026 - BOL GOL FUTBOL v1.2.6 (BUILD 47) PRODUCTION YAYINI & ADMOB/WEB SENKRONU TAMAMLANDI**
> - **Google Play Production:** `bol_gol_v47_1.2.6.aab` (`SHA256: 1eb2396a...`, Edit ID `08013633467733514289`) 8 dilde yama notlarıyla `production` kanalına yayınlandı; `premium_unlock` ve `ad_free_unlock` IAP açıklamaları 24 dilde `Çevrimdışı Oyna / Play Offline` ayrıcalığıyla güncellendi.
> - **9 Dil & Otomatik Ülke Algılama:** `TR`, `ENG`, `ESP`, `POR`, `ITA` + yeni `RUS` (statik Oswald Kiril fallback fontlarla), `UZB`, `DEU`, `FRA` tüm sahnelerde 213/213 anahtar eşitliğiyle doğrulandı ve 32 ülke/saat dilimi otomatik açılış testi geçti.
> - **AdMob & Gelir Optimizasyonu:** `com.ebstudyo.bolgol` AdMob'da `Hazır` + `app-ads.txt` %100 onaylı; `PG` (3+ uyumlu) içerik derecesi, 3x maç sonu ödülü (toplam jeton gösterimli), 2x günlük giriş ödülü, 120 sn (2 dk) ödüllü video soğuma süresi, günlük 5 ücretsiz maç, hibrit geçiş reklamı (ilk 3 maç reklamsız, sonra her 3 maçta 1 + 120s soğuma + 90s ödüllü koruma), ana ekran banner taşma düzeltmesi ve çevrimdışı 2 maç limiti + %20 büyütülmüş uyarı bloğu yayında.
> - **Yerel Bildirim & Gizlilik Dostu Analitik:** Android 13+ `POST_NOTIFICATIONS` yerel maç günü hatırlatıcıları (`BolGolNotificationReceiver`), UMP GDPR gizlilik menüsü ve Ayarlar'dan kapatılabilir anonim oyun içi analitik (`telemetry.php` + `/studio-hub/`) canlıya alındı.
> - **Web (`ebstudyo.com`) & Arşiv:** FTP deploy tamamlandı; canlı `ad_config.json` (`120s`, `PG`, `3x`), `version.json` (`1.2.6 / 47`), `cosmetics.json` & `games.json` (9 dil) HTTPS üzerinden doğrulandı; `eb_studio_snapshot_20261230_192154.zip` yedeği oluşturuldu.
> - **Kalıcı Kural:** Kendi cihazlarından asla canlı reklama tıklanmayacak (test cihazları AdMob Konsol'da kayıtlı, debug build'ler `is_real = false`).

> [!IMPORTANT]
> **🎯 2 AYLIK ANA HEDEF BİLDİRİMİ (SON TARİH: 13 ŞUBAT 2027)**
> 1. **Google Play Store'da 3 Canlı Uygulama:** `Bol Gol Futbol` (Yayında) + `DashDog` (Lansman & Ölçek) + `Uygulama #3` (Hızlı Doğrulanmış MVP).
> 2. **Toplam 30.000+ İndirme:** Çoklu dil ASO + Shorts/Reels/TikTok format arbitrajı + 7/24 canlı yayın + `ebstudyo.com` / web portalları.
> 3. **YouTube, Instagram ve TikTok Kritik Etkileşim & Kilitli Günlük Rutin:** Günlük otonom fikstür/video boru hattı, 1.5 sn kanca baskısı, 18 sn Fast-Cut kesitler, Build-in-Public serisi ve DashDog 60Hz kokpit demoları.
> 4. **Web Sitesi (`ebstudyo.com`) Otorite & Derinlik:** Çoklu-uygulama stüdyo vitrini (`/oyunlar/`, `/dashdog/`), AI arama keşfi (`/llms.txt`, `/llms-full.txt`, tam JSON-LD), genişleyen SEO sayfaları ve tam API güvenliği.
> 5. **Haftalık $100+ Gelir (~$430+/ay):** Bol Gol AdMob + Elit Kulüp & `ad_free_unlock` IAP + DashDog Pro + Uygulama #3 + Web AdSense & Canlı Yayın gelirleri.
> 6. **Ortak Veri & Kolay Yönetim:** `/studio-hub/` canlı web veri merkezi + `tools/eb_studio.py` (`eb status / audit / snapshot / backup`) tek komutlu ekosistem yönetimi.

---

## 🧭 EKOSİSTEM VE PROJE HARİTASI

| Proje | Konum / Repo | Odak Alanı | Canlı Durum |
| :--- | :--- | :--- | :--- |
| **⚽ Mobil Oyun (Bol Gol Futbol)** | `c:\Users\egebatir\Documents\futbol`<br>*(arena.git - master)* | Godot 4.6 GDScript, UI/UX, AdMob, Play Billing, 9 Dil & 24-Dil ASO | 🟢 Google Play Üretimde (v1.2.6 Build 47, 9 dil, yerel bildirim, AdMob PG & 3x ödül canlı) |
| **🏎️ Telemetri Uygulaması (DashDog)** | `C:\Users\egebatir\Desktop\developer shit\telemonitor`<br>*(dashdog.git - main)* | Android Kotlin/Compose 60Hz HUD + Windows .NET 8 PC Bridge (ETS2/ATS/AC/F1/Forza) | 🟡 v1.2.2 (Build 5) + PC Bridge v1.0.0 — Play Store Lansman & Çoklu-Dil ASO Aşamasında |
| **🚀 Uygulama #3 (Planlanan)** | *Belirlenecek (Adaylar: Taktik Tahtası / Bol Gol Basket / SimLap)* | Yüksek arama hacimli + hızlı MVP + doğal paylaşım döngüsü | 🔵 Aday Seçimi & 2 Haftalık MVP Başlatma Bekleniyor |
| **🎬 Otomasyon (futbol_automation)** | `c:\Users\egebatir\Documents\futbol_automation`<br>*(bolgolfutbolotonom.git - main)* | Multi-Format Shorts/Reels/TikTok, Dinamik Kanca, Günlük Rutin | 🟢 197 Bayat Fikstür Kilidi Kaldırılıyor, 1.5s Hook + 18s Fast-Cut + Günlük Rutin Ekleniyor |
| **📺 7/24 Canlı Yayın (`futbol_live` & Botlar)** | `c:\Users\egebatir\Documents\futbol_live`<br>`bolgol-live-youtube` / `bolgol-live-tiktok` | 7/24 Etkileşimli YouTube & TikTok Canlı Yayın Sistemi | 🟡 v2.1.0-live Aktif (Drift denetleyici & TikTok başlatıcı eklendi; `futbol_live` v1.2.0 eşitlemesi sıradaki hedef) |
| **🌐 Web & Ortak Veri Merkezi (`webfutbol`)** | `c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol`<br>*(webfutbol.git - main / ebstudyo.com)* | Çoklu-Uygulama Stüdyo Vitrini, `/dashdog/`, `/oyunlar/`, `/llms.txt`, `/studio-hub/`, Güvenlikli API'ler | 🟢 Çoklu-Uygulama & Güvenlik Sertleştirme + Ortak Veri Merkezi Kuruluyor |
| **🛠️ Ortak Komuta CLI (`eb_studio.py`)** | `c:\Users\egebatir\Documents\futbol\tools\eb_studio.py`<br>*(ve `eb.bat`)* | Tek komutla tüm ekosistem `status`, `audit`, `snapshot`, `backup` ve atomik sürüm yükseltme | 🟢 Yeni Kuruldu |

---

## 👥 MECLİS AJANLARI VE SORUMLULUKLARI

1. **👑 Üst Akıl / Genel Koordinatör (`orchestrator`):**
   - Genel ekosistem stratejisini belirler, ajanlar arası görev dağıtımını yönetir.
   - Kullanıcıya yalnızca filtrelenmiş, karar gerektiren özetler sunar.

2. **⚙️ Mobil Oyun Motoru Lideri (`engine_master`):**
   - Godot 4.6, GDScript, mobil ergonomi (48x48dp, safe area, AdMob banner payları).
   - Android APK/AAB build, Android Studio AVD (x86_64/arm64) ve performans optimizasyonları.

3. **🚀 Viral Büyüme ve İçerik Direktörü (`viral_growth`):**
   - `futbol_automation` boru hattını yönetir.
   - 2026 ESPN takvim tabanlı fikstürlerinden reklamsız tam maç simülasyonları ve 9:16 dikey video üretimi.
   - YouTube Shorts, TikTok ve Instagram Reels için kancalar, müzikler ve etiketler üretir.

4. **🌐 Web ve Dağıtım Mimarı (`web_architect`):**
   - `webfutbol` (`ebstudyo.com`) HTML5 build ve web landing sayfasını yönetir.
   - Webden Google Play Store indirmelerine organik köprü kurar. AdSense onay içeriklerini zenginleştirir.

5. **🔍 Kusur Avcıları Meclisi (`adversarial_qa` - 4 Bağımsız Müfettiş):**
   - **KUSURSUZLUK İLLÜZYONUNU KIRANLAR:** Yüzeyde yeşil yanan testlerin arkasındaki gizli kusurları ararlar.
   - `inspector_engine_core`: Bellek sızıntıları, dokunmatik safe area, AdMob çökme koruması.
   - `inspector_pipeline_media`: Kırık linkler, render bozulmaları, API kota sınırları.
   - `inspector_growth_localization`: 5 dilli metin taşmaları, karakter limitleri, placeholder hataları.
   - `inspector_ecosystem_sync`: Paket adı, sürüm kodları ve çapraz repo sözleşme uyumu.

6. **📈 ASO ve Mağaza Uzmanı (`aso_specialist`):**
   - Google Play Store için 5 dilde (TR, ENG, ESP, POR, ITA) anahtar kelimeleri ve mağaza metinlerini optimize eder.
   - Sürüm güncelleme notlarını (What's New) hazırlar.

7. **📦 Sürüm & Dağıtım Bütünlük Lideri (`version_release_controller`):**
   - Yeni bir versiyon üretildiğinde 7 halkayı (Presets, Schema Migration, Web Badges, WASM Build, Automation Links, Release Notes, Git Tags) denetler ve senkronize eder.

8. **📣 Genel Sosyal Medya, Topluluk & Büyüme Direktörü (`social_media_director` — `.agents/council/11_social_media_director.md`):**
   - `EB Stüdyo (TR)`, `EB Studio (EN)`, TikTok ve Instagram Reels genel büyüme, SEO/hashtag otopsisi, topluluk anketleri, canlı yayın programlama ve video otomasyonu optimizasyonunu yönetir.

---

## 📋 EKİP GÖREV DAĞILIMI

### 🎨 CEREN — Tasarım, Görsel, Dil & Web İçerik Sorumlusu
- **Uygulama İçi İkonlar:** Oyun/uygulama içerisindeki tüm UI ikonları.
- **Uygulama İçi Dil & Çeviriler:** Uygulamada kullanılan dil metinleri ve çeviriler (TR, EN, ES, PT, IT vb.).
- **Uygulama İkonu:** Uygulamanın ana mağaza/başlatıcı ikonu.
- **Uygulama İçi Görseller & Tasarımlar:** Uygulamada kullanılan tüm görseller, armalar, arayüz tasarımları ve grafik varlıklar.
- **Web Sitesi Bağlantısı & İçerikleri:** Uygulamaların web sitesi bağlantısı (`ebstudyo.com`) ve web sitesindeki tüm görseller, yazılar ve videolar.

---

## 📊 GÜNCEL PROJE DURUMU VE SON GELİŞMELER (2026-09-24)

### v1.0.25 Kapsamlı Güncellemeler ve Düzeltmeler:
- [x] **Tablet & Mobil Dikey Oryantasyon Kilidi:** Android 12L+ ve API 35 tabletlerde serbest dönmeyi engellemek adına `AndroidManifest.xml` içinde `android:resizeableActivity="false"` ve `android:screenOrientation="portrait"` tanımlandı; `Global.gd` açılışında `DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)` devreye sokularak oyun her cihazda kusursuz dikey modda sabitlendi.
- [x] **AdMob Adaptive Banner & Genişletilmiş House Ads Barı:** Tablet ve geniş ekranlarda 320x50'lik ufak kalan banner istekleri `LoadAdRequest.RequestedAdSize.ADAPTIVE` boyutuna geçirilerek tam genişliğe oturtuldu. House Ads paneli `SIZE_EXPAND_FILL` ile ekran genişliğine dinamik uyarlandı.
- [x] **Gizlilik Politikası 404 Kırık Link Onarımı:** Karşılama ekranı ve ana menüdeki gizlilik linki `https://ebstudyo.com/privacy.html` olarak düzeltildi; web tarafında `/gizlilik-politikasi` dizini kalıcı olarak `/privacy.html` sayfasına yönlendirildi.
- [x] **Açılış ve Fizik Performans Optimizasyonları:**
  - `Global.gd` içindeki 136 takım logosunun senkron yükleme döngüsü lazy on-demand loader (`Global.get_team_logo()`) ile değiştirildi; açılış süresi ve RAM tüketimi minimize edildi.
  - `ball.gd` içindeki 113 adımlık dikey çizgi ve `sqrt()` çizim döngüsü 3 adet poligon çizim çağrısına (`draw_colored_polygon`) indirgendi.
- [x] **Tribün Taraftar Mimarisi Revizyonu (`StadiumCrowd`):**
  - Taraftarlar ~1.8 kat büyütüldü (16-18px gövde, 6.5-7.5px kafa).
  - Ev sahibi (sağ tribün) ve deplasman (sol tribün) olarak canlı forma renklerine ayrıldı.
  - Saat 12 ve 6 yönlerine çelik güvenlik bariyerleri ve neon yelekli güvenlik görevlileri eklendi.
  - Taraftarların ellerine çift renkli atkılar ve dalgalanan takım bayrakları yerleştirildi.
  - Saha yarıçapı (279px) ile taraftarlar (319-347px) arasında 32px güvenlik marjı bırakılarak sahaya taşma sıfırlandı.
  - 60 FPS CPU çizim döngüsü yerine ambient modda ~11 FPS, gol sevincinde ~30 FPS dinamik hızlandırma entegre edilerek CPU yükü %80 azaltıldı.
- [x] **Gol Popup ("GOL!") Matematiksel Merkezleme:** `event_lbl` etiketinin gerçek metin boyutları üzerinden `pivot_offset = act_size / 2.0` hesaplanarak sahanın tam merkez noktasına (`CENTER`) kilitlendi.
- [x] **Ghost Screen (İskelet Yükleme Ekranı):** Sekmeler arasında geçiş yapılırken veya ilk yüklemede aktif temayla uyumlu parıldayan iskelet şablonları gösterildi; sekme hazır olunca 0.15s yumuşak geçişle açıldı.
- [x] **Otomasyon Rastgele Tema ve Top Skinleri:** `match_recorder.py` içine rastgele tema ve `Global.BALL_SKINS` rastgele skin desteği entegre edildi; aksesuarlar/şapkalar kapalı tutuldu.
- [x] **Web Canlı Maç Sayacı Koruması:** `deploy.py` scriptindeki `IGNORE_FILES` listesine `stats.json` eklenerek canlı sunucu sayacının deploy sırasında ezilmesi engellendi.
### v1.0.26 Kapsamlı İyileştirmeler ve Mobil/Web Entegrasyonu (2026-09-24):
- [x] **Tribün Taraftarlarının Askıya Alınması (`pitch.gd`):** Kullanıcı geri bildirimi ve cihaz performans testleri doğrultusunda `StadiumCrowd` sahadan askıya alındı (`add_child` devre dışı); sıfır performans kaybı garantiye alınırken tasarımcı ajanlar için estetik prototip havuzu oluşturuldu.
- [x] **Top İçi Takım Armaları & 5 Yeni Orijinal Arma:**
  - `ball.gd` içinde `logo_size` (70x70) ve `badge_size` (74x74) boyutlarına çıkarılarak 113px'lik topların tam ortasına net ve okunaklı biçimde oturtuldu. `main_menu.gd` önizleme toplarında 70x70 merkezli çizim uygulandı.
  - Barcelona için 1:1 kopyayı önleyen orijinal arcade tarzı kalkan arması (`bar1.png`) üretildi ve entegre edildi.
  - **PSG** (`psg1.png`), **Bayern Münih** (`bay1.png`), **BvB** (`bvb1.png`) ve **Miami Inter** (`mia1.png`) için 800x800 şeffaf alfa kanallı Bol Gol stilinde armalar üretilip `BADGE_MAP` ve menü önizlemelerine eklendi.
- [x] **Seçili Ligin Kalıcı Olarak Saklanması:** Maçtan ana menüye dönüldüğünde lig filtresinin Türkiye Ligi'ne sıfırlanması sorunu çözüldü; `Global.last_selected_league_home` ve `Global.last_selected_league_away` değişkenleri ile en son seçilen lig menü yeniden açıldığında otomatik olarak geri yüklendi.
- [x] **Maç Ekranı Skorbord, Buton Hizalamaları ve Çizgi Uyumları:**
  - Skorbord, çıkış (`<`) ve durdurma (`||`) butonları `top_header_margin` (margin_top = 58) altında tek bir merkezlenmiş `HBoxContainer` içine toplandı (aralarındaki mesafe 16px'e çekilerek tabletlerdeki devasa boşluk yok edildi).
  - Skorbord paneli, çıkış ve durdurma butonlarının çerçeveleri `active_theme.accent` ile tam tema uyumlu hale getirildi; metin kenarlıklarında uyumsuz beyaz yerine koyu kontrast (`Color8(12, 18, 28, 240)`) uygulandı.
  - Saha dikey konumu (`CENTER.y`) 34px yukarı kaydırıldı.
  - Maç sonu "Yeniden Oyna" butonu sahadan daha uzağa (`ARENA_RADIUS + 115.0`) taşınarak saha çemberiyle buton arasındaki mesafe genişletildi.
- [x] **Ana Menü Alt Banner Sızıntı Koruması:** Hızlı çıkışlarda maç ekranından kalan in-flight `BOTTOM` banner reklamlarının ana menüde belirmesi engellendi; `pitch.gd` ve `main_menu.gd` içine sahne ve `AdPosition.BOTTOM` denetimleri eklenerek gereksiz alt banner'lar anında imha edildi.
- [x] **Web Küresel Liderlik Tablosu & Oyun İçi Köprü:** `webfutbol` üzerinde responsive, karanlık cam tasarımında `liderlik-tablosu/index.html` oluşturuldu; ana menüdeki "DÜNYA SIRALAMASINI GÖR" ve yeni eklenen "CANLI WEB LİDERLİK TABLOSU" butonları bu sayfaya bağlandı.
- [x] **Tek Tıkla Beta Test Kullanıcısı Olma (Frictionless Opt-in):** Google Grubu linkinin karışıklığını gidermek için `api/join_test.php` uç noktası kuruldu; web sitesindeki test penceresine Gmail adresini girip tek tıkla katılım sağlayan form ve doğrudan Google Play indirme linki yerleştirildi.
- [x] **Tablet & Web Ekran Responsive Düzen Revizyonu:** Tablette "MAÇI BAŞLAT" butonunun ekran altına taşması ve maça girilememesi sorunu kökten çözüldü; `scroll_both` kapsayıcısı `SIZE_EXPAND_FILL` ve dinamik `max_w` ile esnetildi, sütun içi boşluklar sıkılaştırıldı ve `start_btn` `SIZE_SHRINK_END` ile alt gezinme çubuğunun hemen üzerine sabitlenerek her ekran boyunda %100 görünür kılındı.
- [x] **Kaydırma İpuçları (Scroll Grabber):** Takım listesi kaydırma çubuğuna tema renginde zarif 6px yuvarlatılmış grabber pill eklendi.
- [x] **Menü Fon Müziği Ses Seviyesi:** `Global.gd` ve `main_menu.gd` içindeki baz menü müziği çarpanı %5 artırılarak `1.06`'dan `1.113`'e yükseltildi.
- [x] **Versiyon Güncellemesi (v1.0.26):** Sürüm kodu 26, sürüm adı "1.0.26" (`export_presets.cfg` ve `welcome_screen.gd`) olarak yükseltildi.

### v1.0.27 Kapsamlı Kulüp Armaları, Mobil UI/UX Ferahlatmaları & Release Hazırlığı (2026-09-24):
- [x] **Arma İçi Opaklık Kusurunun Giderilmesi (%100 Solid Interiors):** 5 yeni armanın (`bar1`, `psg1`, `bay1`, `bvb1`, `mia1`) içindeki koyu renk detayların eşikleme yüzünden silinmesi/şeffaflaşması sorunu tamamen çözüldü; dış çevre kontur maskesi ve anti-aliased sınır yumuşatma ile armaların içi %100 katı/opak, dış arka planı ise %0 tam şeffaf hale getirilerek 800x800 RGBA olarak yeniden üretildi.
- [x] **Top İçi Logo & Arma Boyutlandırması:** 113px çapındaki toplarda armaların küçük kalmaması için `ball.gd` içindeki `badge_size` 82x82, `logo_size` 80x80; `main_menu.gd` önizlemesinde ise 78x78 ve 76x76 olarak büyütüldü ve tam merkezlendi.
- [x] **Takım Seçim Listesi Boyut Kısıtlaması & Başlık Boşlukları:** `scroll_both` kapsayıcısının mobil ekranı boydan boya kaplaması engellendi; mobilde ekran yüksekliğine göre (260-360px), tablette (280-520px) sınırlandırıldı. Takım başlığı ile top önizlemesi arasındaki boşluk 28px'e, top ile favorim yap arasındaki boşluk 14px'e çıkarılarak aksesuarların (taç/kask/şapka) takım isimleriyle çakışması sıfırlandı.
- [x] **Saha Skorbord ve Yan Buton Mesafesi:** Skorbord paneli iç yatay marjinleri 28px'e, skorbord içi öğeler arası boşluk 18px'e, çıkış (`<`) ve durdurma (`||`) butonlarıyla skorbord arası mesafe 24px'e çıkarılarak ferahlatıldı.
- [x] **Ayarlar Menüsü Scroll Grabber & Dokunsal Sliderlar:** Ayarlar menüsüne ana ekrandaki gibi 6px tema uyumlu scroll grabber eklendi. Ses, müzik ve maç süresi kaydırma çubukları (`HSlider`) modern ray yapısı ve yüksek DPI dokunsal yuvarlak tutamaç (grabber disc) ile yenilendi.
- [x] **Google Play Başarımları Entegrasyonu:** Ayarlardaki başarımlar butonuna otomatik servis başlatma ve oturum açma denetimi bağlandı.
- [x] **Liderlik Tablosu Tek Buton Sadeleştirmesi:** 2 ayrı buton yerine doğrudan web liderlik tablosuna (`https://www.ebstudyo.com/liderlik-tablosu/`) yönlendiren tek ve belirgin "KÜRESEL LİDERLİK TABLOSU ↗" butonu konumlandırıldı.
- [x] **Versiyon Yükseltmesi (v1.0.27):** Sürüm kodu 27, sürüm adı "1.0.27" (`export_presets.cfg`, `welcome_screen.gd`, `COUNCIL_BOARD.md`).

### v1.0.28 Dinamik Liderlik, Pro VIP Üst Bar & %80 Hafifletilmiş Armalar (2026-09-24):
- [x] **Hızlı Maç Çıkışında Alt Banner Sızıntı Koruması (`main_menu.gd` & `pitch.gd`):** Maçtan hızlı çıkış yapıldığında maçın `BOTTOM` banner reklamının ana menüde görünmesi sorunu çözüldü; `_clean_match_banner()` içinde `remove_banner_ad` çağrısı düzeltildi, `main_menu.gd` banner yüklendiğinde pozisyon kontrolü yapılarak alt banner derhal imha edilip yerine üst banner istendi.
- [x] **Web Canlı Liderlik Tablosu ve Skor Senkronizasyon Koruması:**
  - `webfutbol/liderlik-tablosu/index.html` içindeki tüm mock/sahte oyuncu ve kulüp satırları kaldırıldı; tablo doğrudan `api/sync_score.php` (ve `leaderboard.json`) üzerinden gerçek oyuncularla dinamik dolduruldu.
  - Oyunda favori takım seçmeden veya boş kadroyla "Skoru Senkronize Et" butonuna basan oyunculara 5 dilde (TR, ENG, ESP, POR, ITA) uyarı bildirimi (`_show_toast`) gösterildi.
  - `webfutbol/deploy.py` içindeki `IGNORE_FILES` listesine `leaderboard.json` eklenerek canlı oyuncu verilerinin deploy sırasında silinmesi engellendi.
- [x] **Saha Butonlarında Sabit Tema Rengi (`pitch.gd`):** Maça başlarken temanın rastgele seçilmesi (`active_theme` override) kaldırıldı; saha içi butonlar ve arayüz kesin olarak kullanıcının seçtiği aktif tema rengini benimsedi.
- [x] **Pro VIP Özel Üst Bar (`main_menu.gd`):** Reklam alanı kapalı olan Pro üyeler için ana menünün üst boşluğuna özel etkileşimli altın kart yerleştirildi; Kaptan Adı, Favori Kulüp ve 5 dilde aktif VIP avantajları dinamik olarak gösterildi.
- [x] **Şanslı Çark Tekli Çevirme Güvencesi (`main_menu.gd`):** Ödüllü reklam izlendikten sonra çark dönerken tekrar çevirme butonuna basılması ve hakların karışması engellendi; çark dönmeye başladığı anda buton kilitlendi ve ad spin hakkı anında tüketildi.
- [x] **Kusursuz 800x800 Kulüp Arması Sıkıştırması (%80 Boyut Tasarrufu):** 5 yeni kulüp arması (`bar1`, `psg1`, `bay1`, `bvb1`, `mia1`) ve 300 KB üzeri ağır armalar, 800x800 tuval boyutu ve görsel keskinlik korunarak, iç şeffaflık sıfır (%100 opak) ve dış şeffaflık %100 olacak şekilde 256 renk palet optimizasyonuyla ~1 MB'tan 140-250 KB seviyesine düşürüldü.
- [x] **Versiyon Yükseltmesi (v1.0.28):** Sürüm kodu 28, sürüm adı "1.0.28" (`export_presets.cfg`, `welcome_screen.gd`, `COUNCIL_BOARD.md`).

### v1.0.29 Web SEO Güçlendirmesi, Kapalı Beta Test Dönüşümü & On-Demand Web Oyun Yükleme (2026-09-25):
- [x] **Web Sitesi SEO & App Indexing Güçlendirmesi:**
  - Google App Indexing için `.well-known/assetlinks.json` eklendi; `deploy.py` FTP filtrelemesi `.well-known` dizinini aktaracak şekilde güncellendi.
  - Tüm subpageler (`/liderlik-tablosu/`, `/devlog/`, `/hakkimizda/`, `/nasil-oynanir/`, `/gizlilik-politikasi/` vb.) taranabilir `sitemap.xml` haritasına eklendi.
  - 5 dilli hreflang etiketleri (`tr`, `en`, `es`, `x-default`) ve dürüst `MobileApplication` Schema.org yapılandırılmış verisi entegre edildi.
- [x] **50 MB WASM/PCK On-Demand Yükleme (Site Hafifletme):**
  - Sayfa açılışında otomatik 50 MB indiren `engine.startGame` çağrısı, tuval üzeri "Web Sürümünü Başlat" etkileşimine bağlandı; ilk sayfa yükleme boyutu %99 hafifletildi (<500 KB).
  - `#game-wrap`, canvas, fullscreen ve mobil dokunmatik kontroller hiçbir özellik kaybı yaşanmadan %100 korundu.
- [x] **Ana Ekran (Hero) ve Navigasyon Kapalı Beta Dönüşümü:**
  - Birincil odak Google Play 14 günlük kapalı beta sürecine (12 testçi gereksinimi) çevrildi.
  - 1. Test Grubuna Katıl (`bol-gol-futbol-test`) ve 2. Google Play'de İndir (`play.google.com/apps/testing/...`) 2 adımlı net başvuru kurgulandı; webde oynama seçeneği ikincil buton olarak korundu.
- [x] **Versiyon Yükseltmesi (v1.0.29):** Sürüm kodu 29, sürüm adı "1.0.29" (`export_presets.cfg`, `welcome_screen.gd`, `webfutbol`, `COUNCIL_BOARD.md`).
### v1.1.0 40 Yeni Milli Takım, Küresel Fikstür Uyumu & v1.1.0 Sürüm Yükseltmesi (2026-09-25):
- [x] **40 Yeni Milli Takım Entegrasyonu (Toplam 46 Milli Takım):**
  - Fransa, İspanya, Almanya, Belçika, Hollanda, Hırvatistan, Danimarka, İsviçre, Avusturya, Polonya, Sırbistan, Çekya, İskoçya, Norveç, Brezilya, Uruguay, Kolombiya, Şili, Paraguay, Ekvador, Nijerya, Fas, Mısır, Senegal, Cezayir, Kamerun, Gana, Japonya, Güney Kore, Suudi Arabistan, İran, Avustralya, Katar, Meksika, Kanada, Gürcistan, İsveç, Yunanistan, Romanya, Galler oyuna dahil edildi.
  - Her takımın orijinal bayrak ve forma renk kombinasyonları `Global.gd` içine `Color8()` paletleriyle tanımlandı; armasız toplarda olduğu gibi dinamik şeritli ve estetik renklerle çizilmesi sağlandı.
  - Takım seçim ekranında (`main_menu.gd`) "Milli Takımlar" (`NATIONAL`) filtresi seçildiğinde 46 milli takımın tamamı dinamik olarak listelenip hem Ev Sahibi hem Deplasman tarafında seçilebilir hale geldi.
- [x] **Otomasyon & Veritabanı Eşleşmesi (`team_mapping.json` & `star_players.json`):**
  - `team_mapping.json` içine 40 yeni milli takımın tüm uluslararası takma adları, resmi kodları ve yerel adları (Fransa/France/Les Bleus, Brezilya/Brazil/Seleção, vb.) eklendi; toplam takım sayısı 232'ye ulaştı.
  - `star_players.json` ve `fixtures.json` içine 40 ülkenin en güncel 3 yıldız oyuncusu ve kaptanları mühürlendi (Mbappé, Yamal, Musiala, De Bruyne, Haaland, Vinícius Jr., Salah, Osimhen, Son Heung-min vb.).
- [x] **Kalıcı Kurallar Güncellemesi (`rules.md` & `GEMINI.md`):**
  - UEFA Uluslar Ligi ve Dünya Kupası Elemeleri için 46 milli takımın tüm maçları zorunlu kapsam haline getirildi.
- [x] **Versiyon Yükseltmesi (v1.1.0):** Sürüm kodu 30, sürüm adı "1.1.0" (`export_presets.cfg`, `welcome_screen.gd`, `COUNCIL_BOARD.md`).

---

## 🛡️ ADVERSARIAL QA ONAY GÜNLÜĞÜ (AUDIT LOG)

* **2026-09-24 20:03:** `futbol`: `python tests/verify_ecosystem_hard.py` çalıştırıldı — **4 GATEDE %100 BAŞARI (Zero Defects, 120 Frame Headless Godot, Web 200, Medya, Shop & Armalar PASS)**.
* **2026-09-24 20:03:** `futbol`: `python tests/test_backend_logic.py` çalıştırıldı — **Tüm Motor, Menü, Görev, Kontrast ve Tema Testleri Başarılı (%100 PASS)**.
* **2026-09-24 20:03:** `futbol`: `python tests/test_ecosystem_health.py` çalıştırıldı — **4/4 Ekosistem Testi Başarılı (%100 PASS)**.
* **2026-09-24 20:03:** `futbol`: `python tests/test_version_integrity.py` çalıştırıldı — **6/6 Sürüm ve Paket Bütünlüğü Başarılı (%100 PASS)**.
* **2026-09-24 23:55:** `futbol_automation`: Sentetik ve kaydırılmış fikstür kalıntıları tamamen çöpe atıldı. 2026-09-24 sonrası tamamen oynanmamış, doğrudan ESPN REST API scoreboard takvimlerinden (Game ID onaylı) çekilen kesin 30 maçlık fikstür kuyruğu oluşturuldu (11 Yıldız Kulüp, Milli Takımlar, UCL/UEL ve Süper Lig Wildcard kuralları %100 uygulandı).
* **2026-09-25 00:28:** `futbol_automation`: Sıralı arşiv kodlama sistemi (`0001` - `0030`) devreye alındı. İlk maç olan Inter Miami maçı `0001` kodu ile simüle edildi, arşive işlendi ve sistem otomatik olarak sıradaki maçı `0002` (Galatasaray vs Kasımpaşa) olarak sıraya aldı (%100 End-to-End PASS).
* **2026-09-25 00:32:** `futbol_automation`: Yeni fikstürün ilk iki maçı (`0001` Columbus Crew vs Inter Miami & `0002` Galatasaray vs Kasımpaşa) başarıyla simüle edildi; 60 FPS reklamsız Godot kayıtları, 9:16 dikey dinamik zoom hook video kurguları, özel kapak görselleri ve AI metadataları üretilip arşive mühürlendi (%100 PASS).
* **2026-09-25 01:40:** `futbol_automation`: 6 maç simüle edilip YouTube'a yüklendi (`0003` - `0008`).
* **2026-09-25 01:55:** `futbol_automation`: Fikstür mimarisi ve etiket/yayın kuralları revize edildi:
  - **Eksik Avrupa & Milli Maçlar Giderildi:** ESPN scraper'ının sadece 5 yerel lig çekip 30 maçta durması sorunu çözüldü; UEFA Champions League, UEFA Europa League, Türk Milli Takımı ve Avrupa Marquee Gösteri maçları (Barcelona vs Galatasaray & Real Madrid vs Fenerbahçe) dahil 124 maçlık kusursuz master fikstür takvimi oluşturuldu (`0009` - `0124`).
  - **Maç Günü Maç Öncesi Yayın Kuralı (Kickoff - 2 Saat):** Videoların rastgele günlere yayılması durduruldu; tüm yayınlar resmi maç günü başlama düdüğünden tam 2 saat önce (`kickoff - 2 saat`) yayına girecek şekilde otomatik kurgulandı.
  - **Maç-Öncelikli Etiket Hiyerarşisi:** Açıklamalardan ve YouTube etiketlerinden silinen takım, golcü ve turnuva etiketleri en başa alındı; jenerik stüdyo etiketleri en sona taşındı ve spamsizleştirildi.
  - `sync_uploaded_videos.py` hazırlandı; `GEMINI.md` ve `config/rules.md` belgelerine yeni kurallar işlendi.
* **2026-09-26 00:53:** `webfutbol`: `v1.0.30` Akıllı Köprü Basitleştirmesi, Kalıcı Durum Takibi (localStorage) & GitHub Senkronizasyonu — **%100 BAŞARI (PASS)**:
  - **Sıfır Bilişsel Yük & Basitleştirilmiş Akış:** Kullanıcıların adımları tekrar tekrar görmemesi için `localStorage` tabanlı kalıcı durum yönetimi (`eb_beta_step1_done`) eklendi. Kullanıcı bir kez 1. Adımı tamamladığında veya geri döndüğünde 1. Adım otomatik olarak `✓ YETKİLENDİRİLDİ` durumunda kalır ve 2. Adım ("Hemen Google Play'den İndir ➔") doğrudan parlak yeşil odakla sunulur.
  - **Kutlama ve Doğrudan İndirme Kartı:** 1-tıkla Gmail kayıt formu gönderildiğinde form kaybolur; yerine büyük yeşil onay kartı ve doğrudan `Google Play'de Aç ve İndir ➔` butonu çıkar.
  - **Hero Rozet Entegrasyonu:** `founder-reward-badge` ("🎁 İlk 50 Testçiye Özel: 'Öncü Testçi' Altın Topu & Kurucu Rozeti Hediye!") Hero DOM yapısına tam entegre edildi.
  - **Tüm Doğrulamalar Tamam:** `validate_js.js` (4/4 script bloğu geçerli), `validate_html.py` (0 açık etiket), `verify_translations.py` (111/111 anahtar tam), canlı güvenlik ve DOM denetimleri %100 başarılı.
* **2026-09-26 01:20:** `futbol`: **Kritik Çökme Onarımı, Tablet/Mobil Responsive Mimari, 40 Milli Takım Bayrağı, Obsidyen Topu, Hızlı Yükleme & Web Senkronizasyon Revizyonu — %100 BAŞARI (PASS)**:
  - **Ödül Toplama Çökmesi Giderildi (Tween SIGSEGV Fix):** `main_menu.gd` `_show_prize_dialog` içinde oluşturulan coin döngü ve pop tween'leri `overlay.create_tween()` ile bağlanıp `coin_img` ve `overlay.tree_exiting` sinyallerine bağlandı; "HARİKA!" butonuna basıldığında tween'ler güvenle imha edilerek C++ `SceneTreeTween` null-pointer çökmesi sıfırlandı.
  - **Tablet & Mobil Responsive Düzen (Kökten Çözüm):** Samsung Galaxy Tab S6 Lite (16:10 / 5:3) ve dikey mobil cihazlar için dinamik oran denetimi (`is_tablet = vp_h / vp_w < 1.9`) getirildi. `scroll_both` kapsayıcısı `SIZE_EXPAND_FILL` ile dinamik esnetildi, takım seçim butonları 76px'den 52px (tablet) ve 64px (mobil) yüksekliğe çekildi. "MAÇI BAŞLAT" butonu `SIZE_SHRINK_END` ile alt navigasyon barının hemen üzerine sabitlendi; ekrandan taşma ve gizlenme sorunu tamamen ortadan kaldırıldı.
  - **İstatistik Ekranı Kaydırma Kilidi & Kart Orantısı:** `_build_stats_tab` içindeki `SCROLL_MODE_DISABLED` hatası `SCROLL_MODE_SHOW_NEVER` ile değiştirilerek dikey kaydırma aktif edildi. İstatistik kutucukları, font boyutları ve padding değerleri küçültülerek tek ekranda favori takım ve genel istatistiklerin bir arada görünmesi sağlandı.
  - **Mağaza Ekranı Carousel ve Kart Boyutlandırması:** Mağazadaki devasa 215x290 boyutundaki top ve taç kartları 168x225'e, önizleme topları 80x80'e küçültüldü. Pro Pass paneli ve hızlı ödül butonları optimize edildi; birden fazla ürün tek bakışta görünür hale getirildi.
  - **40 Yeni Milli Takım Bayrak Rozeti:** 40 ülkenin bayrakları FlagCDN üzerinden indirilip 512x512 antialiased yuvarlak alfa maskeli PNG olarak üretildi (`fra1.png`, `esp1.png`, ..., `wal1.png`). `ball.gd` `BADGE_MAP` ve menü önizlemelerine bağlandı.
  - **Açılış Hızlandırması & Yumuşak Sahne Geçişleri:** Açılışta 31 senkron `load()` çağrısı on-demand `get_badge_texture` önbelleği ile değiştirilerek 3-4 saniyelik açılış gecikmesi sıfırlandı. Sahneler arası neon futbol topu animasyonlu `Global.change_scene_with_loading` yükleme ekranı entegre edildi.
  - **Yeni Top Görünümü ("Obsidyen"):** Prosedürel mor lav/kristal parıltılı obsidyen topu `Global.gd` içine eklendi; 5 dilde (TR, ENG, ESP, POR, ITA) mağaza ve dil sözlüklerine kaydedildi.
  - **Google Play Pro Pass Satın Alım Geri Bildirimi & Debug Test Modu:** Satın alma penceresinde yanıt vermeme sorunu çözüldü; `ITEM_UNAVAILABLE` ve bağlantı hataları için bilgilendirici toast'lar eklendi, `OS.is_debug_build()` modunda test amaçlı tek tıkla Pro Pass açma butonu sunuldu.
  - **Web Liderlik Tablosu Senkronizasyonu:** Oyuncunun kadro düzenlemesi yapmamış olsa dahi favori takımıyla attığı golleri eşitleyebilmesi sağlandı; `recalculate_favorite_team_goals()` çağrısı, `User-Agent: BolGolFutbol-Android/1.1.0` başlığı ve başarılı/başarısız senkronizasyon toast bildirimleri eklendi.
  - **Tablet Debug Aracı:** `debug_tablet.bat` scripti oluşturuldu; USB ve Wi-Fi ADB durumu, cihaz yetkilendirme ve Godot Remote Deploy tek tıkla kullanıma hazırlandı.
  - **Doğrulamalar:** `python tests/test_backend_logic.py` (5 dil, 155 anahtar, AdMob, motor testleri %100 PASS) ve Godot 4.6.1 headless syntax kontrolü (0 hata) başarıyla tamamlandı.
* **2026-09-26 03:36:** `webfutbol`: `v1.0.30` Ses İzolasyonu (Sıfır İstenmeyen Ses), Görsel Sadeleştirme & Tek Parça VIP Test Merkezi — **%100 BAŞARI (PASS)**:
  - **Kaydırırken Ses Çalma Hatası Kökten Çözüldü:** `weboyun1.js` (315 KB) `<head>` etiketinden tamamen kaldırıldı. Sayfa açılışında Godot motoru veya ses nesnesi kesinlikle yüklenmez; oyun motoru yalnızca `#oyna` bölümündeki "Web Sürümünü Başlat" butonuna tıklandığında dinamik olarak yüklenir. Sayfada kaydırma veya dokunma esnasında `AudioContext` tetikleyen tüm olay dinleyicileri kaldırıldı.
  - **Hero Alanı Temizlendi & Profesyonelleştirildi:** Sayfanın üst kısmını amatör gösteren 6 gri platform hap etiketi (`.hero-badges`) tamamen çöpe atıldı. 3 kafa karıştırıcı buton yerine 2 net ve kararlı buton (`[Test Sürümünü İndir]` ve `[Web'de Dene]`) bırakıldı. Alt başlık bürokratik dilden kurtarılıp oyuncu odaklı ve akıcı hale getirildi.
  - **Tek Parça VIP Beta İndirme Merkezi (`.gp-hub-card`):** Sayfada üst üste binen 2 ayrı form kutusu, devasa kafa karıştırıcı kartlar ve modal zorunluluğu kaldırıldı. Bunun yerine tek bir cam dokulu modern merkez kartı tasarlandı:
    - Kullanıcı tek satırda Gmail'ini yazıp **`Teste Katıl & İndir ➔`** butonuna basarak anında kaydolabiliyor.
    - Doğrudan link tercih edenler için alt kısımda zarif `[1. Gruba Katıl]` ve `[2. Google Play'den İndir]` butonları konumlandırıldı.
  - **Canlı Dağıtım & Git Push:** `deploy.py` ile canlı `ebstudyo.com` sunucusuna yüklendi; `861aaaa` commit'i GitHub `origin/main` deposuna başarıyla pushlandı. Canlı üretim denetimi (`verify_live_declutter.py`) %100 yeşil onaylandı.
* **2026-09-27 00:30:** `futbol`: **6 Milli Takım Bayrağı, Scroll Grabber Revizyonu, Şans Çarkı Reklam Koruması, Maç Token Ekonomisi & Mağaza Standardizasyonu — %100 BAŞARI (PASS)**:
  - **İlk 6 Milli Takım Bayrak Standardizasyonu:** Türkiye, Arjantin, Portekiz, İngiltere, ABD ve İtalya'nın eski kulüp tarzı armaları arşiv klasörüne (`archive/legacy_national_crests/`) yedeklendi; yerlerine 256x256 antialiased dairesel bayrak grafikleri entegre edildi. `ball.gd` ve `main_menu.gd` içindeki `is_original_national` istisnası kaldırılarak tüm 46 milli takımın aynı kural ve dairesel bayrakla topu kaplaması sağlandı.
  - **Scroll Grabber Küçültme:** Ana menü takım seçim listesi (`scroll_both`) ve Ayarlar menüsü (`v_sc_set`) kaydırma tutamaçları (grabber pill), negatif expand marjinleri (`expand_margin_top/bottom: -14` ve `-18`) ve inceltilmiş ray yapısı ile daha kompakt, zarif ve modern mobil standartlara getirildi.
  - **Şans Çarkı Döndürme & Reklam Çakışma Koruması:** GDScript lambda kapanımında ilkel tip kopyalama hatası (`is_spinning`) sözlük referans nesnesine (`spin_state["is_spinning"]`) dönüştürülerek çözüldü. Çark dönerken buton kilitlenip "ÇARK DÖNÜYOR..." durumuna geçer; ödül teslim edilip çark durana kadar asla yeni bir reklam tetiklenemez.
  - **Maç Token Ekonomisi & Günlük 5 Ücretsiz Hak:** Günlük 5 ücretsiz maç hakkı getirildi (her gece 00.00'da sıfırlanır). 5 hak bittikten sonraki her maç için 50 jeton istenir. Pro Pass üyelerine sınırsız ücretsiz maç hakkı tanınır. Maç hakkı/jeton tüketimi, maça giriş anında değil; oyuncunun mağdur olmaması adına **yalnızca maç sonuna kadar oynanıp FULLTIME düdüğü çaldığında** gerçekleşir.
  - **Mağaza Ekranı Jeton Butonu ve Ayırıcı Çizgi Standardizasyonu:** Sol üstteki jeton butonu, İstatistikler ve Takım Seçim menülerindeki buton mimarisine (`active_theme.bg_bottom.darkened(0.2)`, `active_theme.accent`, 125x56 boyut) uygun hale getirilerek temayla dinamik etkileşimli yapıldı. Mağaza başlığı ile alt butonlar arasına tema uyumlu `shop_sep` ayırıcı çizgisi eklendi; ekranlar arası görsel ritim eşitlendi.
  - **Ana Ekran Maçı Başlat Butonu & Nav Bar Mesafesi:** `post_start_spacer` mesafesi 16px'den 24px'e (mobilde) ve 12px'den 18px'e (tablette) çıkarılarak alt gezinme çubuğu ile buton arasındaki dokunma ve görüş mesafesi ferahlatıldı.
  - **Tüm Doğrulamalar:** `verify_ecosystem_hard.py` (4 Kapı %100 PASS, 120 Frame Godot simülasyonu, 0 NIL hatası), `test_backend_logic.py` (%100 PASS), `test_ecosystem_health.py` (%100 PASS) ve `test_version_integrity.py` (%100 PASS) eksiksiz onaylandı.
* **2026-09-27 01:20:** `webfutbol`: **Agar.io Esinlenmeli Canlı Arena Arkaplanı, Hero Metin Temizliği, Sadeleştirilmiş Navbar, Sürtünmesiz Google Play Akışı, PC Dikey Telefon Mockup'ı & Sosyal Medya/Simülasyon Trafik Hub'ı — %100 BAŞARI (PASS)**:
  - **Agar.io Tarzı Canlı Arena Simülatörü (`hero-arena-canvas`):**
    - Arka planda rastgele durağan görsel yerine oyunun gerçek dairesel sahalarından oluşan, takımların (GS, FB, BJK, TS, RMA, BAR, MCI, TUR, POR, BRA, ARG) birbirine karşı gerçek 2D elastik fizik ve top fiziğiyle maç yaptığı ultra hafif bir simülasyon motoru kodlandı.
    - Mobilde 2 arena, masaüstünde 4 arena konumlandırıldı; gol olduğunda şok dalgası ve mini skorbord güncellemesi entegre edildi.
    - **Sıfır Hantallık & Pil Tasarrufu:** 30 FPS kilit (`requestAnimationFrame`), `IntersectionObserver` ile hero ekrandan çıktığında anında durma ve sekme gizlendiğinde sıfır CPU tüketimi garantilendi.
  - **Hero Alanı Temizliği & Güncel Tanıtım:**
    - "İlk 50 testçi..." rozet bloku hem ana sayfadan hem de modal'dan tamamen temizlendi.
    - Üstteki `Google Play Kapalı Beta · 14 Günlük Test Süreci` ibaresinden 14 günlük test süreci atıldı; sadece `Google Play Kapalı Beta` bırakıldı.
    - Tanıtım metni son v1.1 sürümüne göre güncellendi: "232 takım, 46 milli takım, 7 dünya ligi ve yenilenen fizik motoruyla arcade futbol keyfi parmaklarınızın ucunda. Hemen Android erken erişime katılın veya tarayıcıda doğrudan deneyin!"
    - `translations.js` içinde TR, EN, ES dilleri tam senkronize edildi.
  - **Üst Bar (Navbar) Sadeleştirme:**
    - Kafa karıştıran ve kalabalık yapan "Özellikler", "Dev Log", "İletişim" ve "Web Oyunu" linkleri masaüstü üst bardan kaldırıldı.
    - Üst bar sadece: Logo, Liderlik Tablosu, Hakkımızda, parlayan "Erken Erişim" butonu ve Dil Seçici ile elit bir stüdyo görünümüne kavuşturuldu.
  - **Sürtünmesiz (Frictionless) 1-Tık Google Play İndirme Akışı:**
    - Kullanıcıları korkutan 2 adımlı "1. Gruba Katıl" jargonları yerine doğrudan büyük, güven verici `Google Play Üzerinden Hemen İndir & Teste Başla` birincil butonu ve alternatif tek tıkla Gmail yetkilendirme formu (`api/join_test.php`) yerleştirildi.
    - Güven rozetleri (Resmi Google Play, Sıfır Bekleme, Android 8.0+, %100 Ücretsiz) eklendi.
  - **Web Oyunu PC Smartphone Figürü (Mockup Frame) & Mobil Tam Ekran:**
    - PC ekranında oyunun yatay bozulması sorunu çözüldü; `aspect-ratio: 16/9` kaldırılarak oyun şık bir dikey amiral gemisi akıllı telefon gövdesi (`.phone-mockup-frame`, Dynamic Island, hoparlör ızgarası, kamera lensi, home indicator) içine oturtuldu.
    - Godot 450x900 (9:18.5) dikey portrait formatı masaüstünde kusursuz oranla çalışır hale geldi.
    - Mobilde telefon çerçevesi gizlenerek tek tıkla tüm ekranı dolduran `Tam Ekran Oyna (Sıfır Kayıp)` araç çubuğu ve `toggleFS()` API'si entegre edildi.
  - **Trafik & Büyüme: Sosyal Medya Sahnesi & Maç Simülasyonu Merkezi:**
    - Ana sayfaya YouTube TR (`@EB_Studyoo`), YouTube Global (`@EB_Studioo`), Instagram Reels (`@eb_studyo`) ve TikTok (`@eb_studyo`) canlı vitrin kartları (`#topluluk`) eklendi.
    - SEO odaklı `simulasyon/index.html` (Maç Simülasyonu & Skor Tahmin Merkezi) oluşturuldu; ziyaretçilerin derbi simülasyonları yapıp web oyununu başlatması ve Google Play'e yönlendirilmesi sağlandı. `sitemap.xml` güncellendi.
  - **Doğrulamalar:** Tüm HTML ve JS blokları Node.js ve Python syntax validator ile test edildi (%100 geçerli).
* **Genel QA Statüsü:** 🏛️ **YEŞİL (Web Modernizasyonu Tamamlandı, Agar.io Arkaplan Arenaları Aktif, PC Telefon Mockup Hazır, Trafik Hub Yayında)**.

### ⚽ v1.1.1 Mobil UI/UX ve Jeton Ekonomisi Ergonomi Paketi (2026-09-27):
- [x] **Türkiye Bayrağı Optik Merkezleme:** Hilal ve yıldız motifi, hilalin sol taraftaki kütle ağırlığı hesaba katılarak optik merkez dengesiyle `x = 131.0` noktasına oturtuldu; top üstünde sola basık durma sorunu tamamen giderildi.
- [x] **Google Play Bağlanma İstemi (Prompt) Zamanlaması:** Karşılama ekranından ana menüye geçer geçmez çıkan haksız Google Play penceresi engellendi; istem yalnızca misafir oyuncular en az 3 tamamlanmış maç oynayıp maçtan ana menüye döndüğünde (`came_from_completed_match`) devreye girecek şekilde revize edildi.
- [x] **Kadro Düzenleme Penceresi Top Önizleme & Kayıt Düzeltmesi:** GDScript 4 yerel değişkenlerinin closure/lambda içinde değere göre kopyalanması sebebiyle önizleme topunun ve kayıt hedefinin ev sahibi takımda kilitli kalması sorunu `squad_state` sözlüğüyle kökten çözüldü; seçilen takımın topu anında güncelleniyor ve kadro o takıma eksiksiz kaydediliyor.
- [x] **Giriş Ekranı Logo Köşe Temizliği:** `game_logo.png` dosyasındaki beyaz opak köşeler SciPy & Pillow de-matte matrisleriyle %100 şeffaf anti-aliased RGBA'ya dönüştürüldü; koyu cam zemin üzerindeki amatör beyaz köşe lekeleri tamamen sıfırlandı.
- [x] **Giriş Ekranı Google Play Bağlantı Geri Bildirimi:** Karşılama ekranı açılışında arayüz önce derlenerek butonun oturum kontrolüne hazır olması sağlandı; Google Play bağlıyken buton yeşil arkaplan, `checkmark_icon.svg` ve dokunsal ölçekleme animasyonuyla net onay sunar hale getirildi. Manuel tıklandığında kullanıcıya onayı görmesi için 0.85s pay tanındı.
- [x] **"MAÇI BAŞLAT" Metin Sadeleştirmesi & Statü Rozeti:** Tehditkar ve amatör duran `(50 Jeton)` ibaresi butondan kaldırıldı; buton saf ve iddialı `MAÇI BAŞLAT` metnini korurken, üstüne zarif bir maç hakkı rozeti (`⚽ 5/5 ÜCRETSİZ MAÇ` / `🪙 50 JETON` / `👑 PRO PASS`) eklendi. Alt nav bar ile aradaki mesafe 34px'e çıkarıldı.
- [x] **Kullanıcı Dostu "Daha Fazla Maç Oyna" Modalı:** Jetonu yetmeyen oyunculara doğrudan video izleyerek (+50 jeton), şans çarkını çevirerek veya mağazayı ziyaret ederek maça girme imkanı tanıyan şık bir diyalog entegre edildi.
- [x] **Doğrulamalar:** `test_latest_fixes.py`, `test_backend_logic.py`, `verify_ecosystem_hard.py` (tüm 4 kapı) ve Godot 120-frame runtime simülasyonları 0 hata ile %100 başarıyla tamamlandı.

### ⚽ v1.1.2 Jeton Tüketimi, Resmi Jeton İkonu, Sabit Mağaza Başlığı & Tablet Kaydırma Revizyonu (2026-09-27):
- [x] **50 Jeton Tüketim Senkronizasyonu:** Günlük 5 ücretsiz maç hakkı tükendikten sonra `_on_start_match()` ve `pitch.gd` replay adımlarında maç hakkının anında ve garantili olarak tüketilmesi sağlandı (`Global.consume_match_right()`). `Global.gd` içindeki `save_progression()` ve `save_stats()` fonksiyonları `user://` dosyalarını doğrudan yazacak şekilde optimize edilerek rename çarpışmaları ve gecikmeler sıfırlandı.
- [x] **Resmi Jeton Tasarımı Rozeti:** "MAÇI BAŞLAT" butonu üzerindeki maç ücreti rozetinde sistem yazı tipi emojisi (`🪙`) tamamen kaldırıldı; yerine oyunun resmi şık vektör jeton ikonu (`res://jeton_icon.svg`, 22x22) ve temayla uyumlu `HBoxContainer` mimarisi entegre edildi.
- [x] **Sabit Mağaza Başlığı (Pinned Header):** Mağaza sekmesi (`_build_shop_tab`) İstatistikler sekmesi standartlarına getirildi; Mağaza başlığı, jeton gösterge butonu ve ayırıcı çizgi ekranın en üstünde sabitlendi. Altındaki ürünler ve görevler bu başlığın altından bağımsız ve akıcı bir şekilde kaydırılabilir hale getirildi.
- [x] **Tablet & Geniş Ekran Dokunsal Kaydırma Çubukları:** İstatistikler ve Mağaza ekranlarındaki dikey `ScrollContainer` bileşenleri `SCROLL_MODE_SHOW_ALWAYS` moduna ve 8px genişliğinde zarif, yuvarlatılmış tema aksan renginde scroll grabber pill tutamaçlarına kavuşturuldu; listenin kaydırılabilirliği belirginleştirildi.
- [x] **Çift Yönlü Dokunmatik Kilit (Directional Gesture Lock):** Dikey kaydırma esnasında sekme değişimini tetikleyen yatay kaydırma çakışması çözüldü; 14px'lik ilk hareket eksenine göre dikey hareket tespit edildiğinde sekme geçişi anında kilitleniyor, oyuncu güvenle sayfayı yukarı-aşağı kaydırabiliyor.
- [x] **Top ve Taç Carousel Kaydırma Öğeleri:** Top görünümleri ve taçlar panellerine görünür yatay scrollbar'lar, başlık yanına tek tıkla kaydıran `◀` ve `▶` butonları eklendi; dikey kaydırma olayları ana mağaza kaydırma alanına yönlendirildi.
- [x] **Doğrulamalar & Dağıtım:** 
  - `python tests/test_latest_fixes.py` (%100 PASS)
  - `python tests/test_backend_logic.py` (%100 PASS)
  - `python tests/verify_ecosystem_hard.py` (4 Kapı %100 PASS, 120 Frame Godot simülasyonu)
  - `bol_gol_v32_1.1.2.aab` üretildi (100.6 MB)
  - Google Play Console `internal` ve `alpha` kanallarına 5 dilde (TR, ENG, ESP, POR, ITA) release notes ile yüklendi ve yayınlandı (Commit ID: `16644697819937373798`).

### 🎬 YouTube Otomasyonu: Dinamik Başlık Arketip Motoru, Kanal & Çalma Listesi Senkronizasyonu (2026-10-01):
- [x] **Dinamik Maç Olayı ve Skora Dayalı Başlık Arketip Motoru (`metadata_generator.py`):**
  - Tekdüze "SAHASINDA NEFES KESEN MAÇ!" veya "THRILLER AT..." başlık kalıpları tamamen ortadan kaldırıldı; her simüle edilen maçın gerçek skoruna ve olaylarına dayalı 5 ana arketip devreye alındı.
  - **Golcü / Yıldız Büyüsü:** Maçta gol atan yıldız oyuncu adına odaklı yüksek CTR başlıklar (`MESSI MAGIC IN MIAMI!`, `OSIMHEN ŞOV YAPTI!`, `HAALAND RUNS RIOT!`, `KANE SHOWTIME!`).
  - **Avrupa Temsilcimiz İfadeleri (*Temsilcimiz*):** Türk takımları (GS, FB, BJK, TS, Başakşehir) Avrupa kupalarında yabancı takımlarla karşılaştığında klasik spor medyası kalıbı entegre edildi (`TEMSİLCİMİZ CİMBOM'DAN DEV ZAFER!`, `TEMSİLCİMİZ FENERBAHÇE DEVİ DEVİRDİ!`, `TEMSİLCİMİZ KARA KARTAL AVRUPA'DA SAHNEDE!`).
  - **Geri Dönüş (Comeback) & Çılgın Gol Düelloları:** Geri dönüşlerde `EFSANE GERİ DÖNÜŞ! {TAKIM} PES ETMEDİ!` / `INCREDIBLE COMEBACK!`; 5+ gollerde `{GOALS} GOLLÜ ÇILGIN DÜELLO!` / `{GOALS}-GOAL THRILLER!`; 3+ farkta `{TAKIM}'DAN GÖVDE GÖSTERİSİ!` / `{TAKIM} ANNIHILATION!`; 0-0 ve 1-0 maçlarda `KALE GOLE KAPANDI! SAVUNMA DUVARI DELİNMEDİ!` / `DEFENSIVE MASTERCLASS! GOALLESS STALEMATE!`.
  - **Takım Lakapları & Rekabet Düellosu:** GS: *Cimbom* / *Aslan*, FB: *Sarı Kanarya* / *Fener*, BJK: *Kara Kartal*, TS: *Fırtına*, Başakşehir: *Boz Baykuşlar*, Samsunspor: *Kırmızı Şimşekler*, Konyaspor: *Anadolu Kartalı*, Arsenal: *The Gunners*, Liverpool: *The Reds*, Real Madrid: *Los Blancos*, Barcelona: *Blaugrana*, Man City: *Cityzens*, Man United: *Red Devils*, Chelsea: *The Blues*, Bayern: *Die Roten*, Dortmund: *Die Schwarzgelben*, PSG: *Les Parisiens*, Juventus: *Bianconeri*, Inter: *Nerazzurri*, vb.
- [x] **Godot Simülasyon Olay Kaydı (`pitch.gd` & `match_recorder.py`):**
  - `pitch.gd` içine `goal_events` dizisi eklenerek gol atan oyuncunun adı, takımı ve maç dakikası hafızaya alındı.
  - `automation_match_runner.gd` ve `match_recorder.py` maç bitiminde golcüleri (`scorers_home`, `scorers_away`), geri dönüş bayrağını (`is_comeback`) `automation_result.json` dosyasına yazıp Python boru hattına aktarır hale getirildi.
- [x] **Web Sitesi ve Oyun İndirme Dönüşüm Hunisi (Conversion Funnel):**
  - Tüm video açıklamalarının ilk 3 satırı doğrudan `https://ebstudyo.com` ve Google Play Android erken erişimine yönlendiren yüksek dönüşümlü harekete geçirici mesajlarla (CTA) donatıldı.
  - Açıklama gövdesine topluluk etkileşimini ve yorum algoritmasını tetikleyen maçın adamı / skor adaleti soruları eklendi.
- [x] **15 Etiketli Öncelikli Hashtag Hiyerarşisi:**
  - Açıklamalara en fazla 15 etiket kuralı getirildi: 1. Maç kombinasyonu (`#gsfb`), 2. Gerçek takım isimleri, 3. Taraftar lakapları (`#cimbom`, `#sarikanarya`), 4. Golcüler, 5. Turnuva, 6. Arama niyeti (`#maçözeti`, `#goller`), 7. Keşif (`#shorts`, `#futbol`), 8. Stüdyo (`#bolgol`, `#ebstudyo`).
- [x] **Kanal Yapısı ve Çalma Listeleri Senkronizasyonu:**
  - Global İngilizce kanalında (`EB Studio`) eksik olan `La Liga` ve `MLS` resmi kategorileri YouTube Data API ile oluşturuldu.
  - Yüklenmiş olan 11 adet maç videosunun başlıkları, açıklamaları ve etiketleri yeni dinamik arketip motoruna göre güncellendi (`9-GOAL MADNESS! SERBIA RUNS RIOT!`, `7-GOAL EPIC THRILLER!`, `THE DRAGONS STUN NORWAY!`, `DEFENSIVE MASTERCLASS!`, `THE ORANJE CONQUER MUNICH!`, `MESSI MAGIC IN MIAMI!`, `6 GOLLÜ ÇILGIN DÜELLO!`, `KIRMIZI ŞİMŞEKLER'DEN GÖVDE GÖSTERİSİ!`).
  - Tüm videolar ilgili turnuva çalma listelerine (`National Teams`, `La Liga`, `MLS`, `Süper Lig`, `Bundesliga`) otomatik olarak atandı.
- [x] **Doğrulamalar:** `tests/test_dynamic_metadata.py`, `tests/test_pipeline.py` ve `tests/test_backend_logic.py` %100 başarıyla geçti.

### 🎬 YouTube Otomasyonu: Kusursuz Başlık, Evergreen Açıklama & 500-Karakter Etiket Revizyonu (2026-10-05):
- [x] **Resmi Oyun Adı ("Bol Gol Futbol") Entegrasyonu:**
  - YouTube yayınlayıcısı (`youtube_publisher.py`) ve metadata motorunda resmi oyun adı `Bol Gol Futbol` olarak tescillendi.
  - Açıklamalarda bağımsız oyun bilgileri (`--- RESMİ OYUN BİLGİLERİ ---`) bölümü kurularak oyun adı, motoru (Godot Engine) ve platformlar (Android / Web) net biçimde açıklandı.
- [x] **Kusursuz, Kesilme Riski Olmayan Başlıklar (<= 92 Karakter):**
  - Mobil cihazlarda YouTube arayüzünün 95-100 karakter sonrasını kesmesi ve `| BolGol` imzasının kaybolması riski bertaraf edildi.
  - Başlık formülü `[DİNAMİK KANCA]! | [Takım A] [Skor] [Takım B] | [Turnuva] | BolGol` katı bütçeleme ile <= 92 karaktere sabitlendi.
  - Uzun turnuva isimleri (`UEFA Champions League - League Phase - MD2` -> `Champions League` / `UCL`) ve kulüp isimlerindeki iç kodlar (`ROMA SC` -> `Roma`, `BARSELONA SC` -> `Barcelona`) temizlendi.
- [x] **Evergreen, Arama Odaklı ve Antislop Uyumlu Açıklamalar:**
  - Video viral zirvesini geçtikten sonra bile aramalardan sürekli izlenme çekecek 2000+ karakterlik zengin indie stüdyo metinleri hazırlandı.
  - Dönüşüm hunisi korunarak en başta `https://ebstudyo.com` ve Google Play Android erken erişim linkleri yerleştirildi.
  - Antislop R-02 kuralına tam uyum: Sıfır em dash (`—`), sıfır sentetik yapay zeka jargonu, samimi 2 kişilik bağımsız geliştirici anlatımı.
  - Gerçek 2D elastik fizik motoru çalışma prensibi, maçta sahaya çıkan yıldız kadrolar, topluluk yorum tetikleyicisi ve yüksek arama hacimli anahtar kelime indeksi eklendi.
- [x] **YouTube 500 Karakter Etiket (Tags) Mimarisi (450 - 494 Karakter):**
  - YouTube Data API v3'ün çok kelimeli etiketlere tırnak işareti (`"..."`) ekleyerek 500 karakter sınırından harcadığı keşfi üzerine çift sayaçlı paketleme geliştirildi (`yt_tag_len`).
  - Hem ham virgüllü karakter toplamı strictly >= 450 karakter tutuldu, hem de YouTube tırnaklı API kotası <= 494 karakterde kilitlenerek HTTP 400 `invalidTags` hatası sıfırlandı.
  - Maç aramaları, kulüp takma adları, turnuva sorguları, fizik motoru terimleri, resmi `Bol Gol Futbol` etiketleri ve keşif/Shorts terimleri harmanlandı.
- [x] **27 Mevcut Kanal Videosunun Güncellenmesi:**
  - `fix_youtube_videos.py` ile `EB Stüdyo` (TR) ve `EB Studio` (Global EN) kanallarındaki toplam 27 video yeni standartlara göre 0 hata ile güncellendi.
- [x] **Fikstür Takibi & Kuyruk Doğrulaması:**
  - `status_queue.py` doğrulaması: 42 maç oynandı, 123 maç sırada bekliyor. Sonraki maç `[0043]` Alanyaspor vs Galatasaray. Fikstür sırası kronolojik ve eksiksiz doğrulandı.
- [x] **Doğrulamalar:** `tests/test_dynamic_metadata.py` 5 farklı dil/senaryo altında %100 başarıyla geçti.

### 2026-10-10: Token Cooldown, Lobi Müziği Sürekliliği, Üst Banner Rozetleri & Yeni Oyuncu Rehberi Araştırması (Bol Gol Futbol)
- [x] **Ödüllü Video Reklam Bekleme Süresi (Cooldown):**
  - `Global.gd` içerisindeki `REWARDED_AD_COOLDOWN_SEC` 600.0s (10 dk) değerinden tekrar 300.0s (5 dk) değerine çekildi.
- [x] **Lobi Müziği Kesilme Sorunu Giderildi:**
  - `main_menu.mp3.import` dosyasında `loop=true` yapıldı.
  - `Global.gd` üzerinde `bg_music_player.finished` sinyali lobi ekranında otomatik tekrar çalacak şekilde bağlandı ve `play_menu_music()` yardımcı fonksiyonu tanımlandı.
  - Tema değişiminde (`update_theme_visuals`, ayarlar butonları ve önizleme sürgüleri) sesin kesilmesi engellendi ve müziğin kesintisiz çalması sağlandı.
- [x] **Üst Banner Arkası Rozet Tasarımı (Normal & Pro Pass):**
  - Ana menüdeki tüm sekmelerin (İstatistikler, Maç/Takımlar, Mağaza) üst reklam alanının hemen arkasında yer alan 2 alternatif rozet geliştirildi:
    1. **Normal Oyuncular:** Dinamik tema tabanlı buzlu cam panel, 3D derinlik, 5 dilli ipuçları ve web yönlendirmesi. Reklam yüklense dahi arkasında zemin olarak stabil kalır.
    2. **Pro Pass Oyuncuları:** 24k altın yaldızlı VIP kart (`vip_top_bar`), kaptan & kulüp adı ve VIP avantajları.
  - Eski deneysel `ghost_banner.gd` ve `.uid` kalıntıları projeden ve script önbelleğinden tamamen temizlendi.
- [x] **Yeni Başlayanlar İçin Rehber (Walkthrough Tutorial) Araştırması:**
  - Kod eklenmeden önce araştırma alt ajanı ile oyun akışı, mekanikler ve kaydetme yapısı incelendi. 3 adımlı hafif onboarding kartı ve 5 dilli lokalizasyon hazırlandı.
- [x] **Üst Banner Rozetleri Görünürlük Sorunu Kökten Çözüldü:**
  - Düğüm ağacı sıralama hatası tespit edildi: Rozetler `bg` (tam ekran arkaplan) eklenmeden önce Child 0 olarak oluşturulduğu için `bg` ve `tab_container` tarafından tamamen örtülüyordu.
  - `move_child(..., min(2, ...))` kaldırıldı, `_position_top_bar()` yardımcı fonksiyonu ile rozetler her zaman arkaplan ve sekmelerin üstünde (Child 2) konumlandırıldı.
  - `House_Ad_Btn` mimarisi doğrudan `StyleBoxFlat` ve 660px ortalı hizalama ile `VIP_Btn` ile birebir uyumlu hale getirildi. Reklam yüklendiğinde yerel AdMob banner'ı üstüne binecek şekilde rozetler sürekli zeminde aktif kalır.
- [x] **Saha Ekranı Üst Butonlarının Mesafesi (`pitch.gd`):**
  - Çıkış (`<`) ve duraklatma (`||`) butonları ile skor tabelasının üst kenar mesafesi `margin_top = 70` (58'den artırıldı) ve `top_limit = 207.0` (195'ten artırıldı) yapılarak ekranın üst kenarından hafifçe (12px) uzaklaştırıldı.
- [x] **Lig Seçimi Dropdown İkonu (`dropdownarrow.svg` & `main_menu.gd`):**
  - `dropdownarrow.svg` 64x64'ten 22x22 klasik beyaz chevron formatına optimize edildi.
  - `league_dropdown_home` ve `league_dropdown_away` üzerindeki şeffaf 1x1 geçici ikon kaldırılıp `arrow_margin: 16` ile klasik SVG ikonu hizalandı.
- [x] **Yeni Başlayanlar İçin Ok Çizimli & Odaklı Walkthrough Çalışması:**
  - Sağ üst burger menüsü (`burger_btn`), sağ ve sol ekranlar (İstatistikler & Mağaza geçişleri), lig ve takım bolluğu (7 lig, 46 milli takım, 232 kulüp) ve maçı başlatma çağrısını kapsayan 4 adımlı dinamik ok ve kısa metin mimarisi çalışıldı (kod uygulanmadı).
- [x] **Doğrulamalar:** `python tests/test_backend_logic.py` %100 BAŞARILI, Godot 4.6.1 headless canlı ağaç doğrulaması sıfır hata ile geçti. Versiyon artırılmadı ve git push yapılmadı.

### 2026-11-11: v1.1.3 (Build 34) — Elit Kulüp, Üst Rozet, Mağaza & Günlük Görevler Rework, Modern Jeton, Beyaz Tipografi & Rehber Güncellemesi
- [x] **Rehber (Tutorial) İyileştirmeleri:**
  - 3. aşamadaki *"Keyfini Çıkar"* butonu kaldırıldı; son aşamada ekranda herhangi bir yere tıklandığında rehber tamamlanacak şekilde yapılandırıldı.
  - Rehber aktifken ekranın sağa/sola kaydırılması (`_input` swipe ve `_switch_tab`) kilitlendi.
- [x] **Üst Rozet (`vip_top_bar` & `house_ad_bar`) Yeniden Tasarımı:**
  - Kırpılan sol yıldız ve sağ ok ikonu `MarginContainer` ve yuvarlatılmış rozet çerçevesi (`36x36` sol ikon kutusu, `28x28` sağ ok rozeti) ile düzeltildi.
  - Elit üyeler için aktif üyelik avantajlarını gösteren (`ELİT KULÜP ÜYESİ • Reklamsız Deneyim • Tüm Özel Kozmetikler & Sınırsız Maç Aktif`) ve tıklanınca Elit Kulüp avantajları penceresini açan rozet; üye olmayanlar için ise `ELİT KULÜP AYRICALIKLARI` tanıtımı ve oyun içi özellikleri döndüren modern bar devreye alındı.
- [x] **PRO PASS -> ELİT KULÜP Yeniden Markalama & Mağaza Bloğu:**
  - 5 dilde (`TR: ELİT KULÜP`, `ENG: ELITE CLUB`, `ESP: CLUB ÉLITE`, `POR: CLUBE ELITE`, `ITA: CLUB ÉLITE`) yeniden adlandırıldı; `crownicon.svg` şampiyonluk kalkanı amblemi ve aktif temayla uyumlu vitrin kartı tasarlandı.
- [x] **Mağaza Üst Butonları & Tıklanabilir Günlük Görevler Kartı (`gg/aa/yy`):**
  - Mağaza üst satırındaki *"Günlük Görevler"* butonu kaldırıldı; yalnızca dikkat çekici 3D *"Video İzle (+50 Jeton)"* butonu ve yalnızca ikon içeren kompakt *"Şans Çarkı"* (`wheel_icon.svg`) butonu bırakıldı.
  - Mağaza altındaki Günlük Görevler listesi komple tıklanabilir bir kart-buton haline getirildi ve tarih formatı `gg/aa/yy` (`DD/MM/YY`) olarak standartlaştırıldı.
- [x] **Modern Minimalist Jeton (`jeton_icon.svg`) & Saf Beyaz Yazı Standardı:**
  - Antik sikke görünümü yerine modern, basit geometrik altın-kehribar jeton ikonu (`jeton_icon.svg`) tasarlandı.
  - Oyun genelindeki (`main_menu.gd`, `welcome_screen.gd`, `pitch.gd`, `Global.gd`) tüm gri, açık bej, açık krem ve açık mavimsi metin renkleri saf beyaz (`Color.WHITE`) olarak standartlaştırıldı.
- [x] **Sürüm Yükseltme (`v1.1.3` / Build 34) & Dağıtım:**
  - `Global.CURRENT_GAME_VERSION = "1.1.3"`, `welcome_screen.gd`, `main_menu.gd` ayarlar sürüm etiketi ve `export_presets.cfg` (`version/code=34`, `version/name="1.1.3"`) güncellendi; GitHub ve Google Play Console dağıtımları tamamlandı.

### 2026-11-12: v1.1.4 (Build 35) — Tam Genişlik Üst Rozet, Scrollsuz İstatistik/Mağaza, Dengeli Interstitial Reklam & Görev/Rehber Düzeltmeleri
- [x] **Günlük Görevler Favori Takım & Kaptan Koruması (`Global.gd`):** `has_custom_captain_configured()` ve `favorite_team != ""` denetimleri eklenerek favori takımı veya özel kaptanı seçilmeden ilgili görevlerin üretilmesi ve ilerlemesi engellendi.
- [x] **Rehber (Tutorial) Temizliği & Banner Koruması (`main_menu.gd`):** 5 dilli rehber metinlerinden emojiler (`🪙`, `⚽`, `🔥`) tamamen temizlendi; `TutorialTopBar` üst marjini reklamsız oyuncular dahil üst AdMob banner'ının altında kalacak şekilde güvenli bölgeye (`140`/`150` px) çekildi.
- [x] **Ana Ekran Üst Rozeti (`_create_top_badge_shell`, `main_menu.gd`):** Safe area bilincine sahip daha yukarı yerleşim (`_get_top_bar_margin_top`), tam ekran genişliği (`0` kenar boşluğu ve köşe yarıçapı), sol ikon ile hizalı başlık/açıklama dikey düzeni, sağ ok kutusunun kaldırılması ve **12 saniyelik** bilgi döngüsü (`wait_time = 12.0`).
- [x] **Ekrana Sığan İstatistik & Mağaza Ekranları:** Dikey kaydırma çubukları (`SCROLL_MODE_SHOW_NEVER`) kaldırılıp kartlar/ızgaralar (2 sütunlu rekor ızgarası, tek satırlı favori takım başlık/form şeridi, kompakt top/şapka kartları, 140px ölü boşluğun kaldırılması) tablet ve telefonda kaydırmasız tam sığacak biçimde yeniden boyutlandırıldı.
- [x] **Mağaza Kum Saati SVG İkonu (`hourglass_icon.svg`):** 5 dakikalık ödüllü reklam bekleme sayacındaki emoji yerine özel çizim vektörel `res://hourglass_icon.svg` entegre edildi.
- [x] **Interstitial Reklam Akışı (`Global.gd`):** İlk 5 maçtan dönüşte geçiş reklamı gösterilmeyecek (`lifetime_matches_played <= 5`) ve sonrasında yalnızca 2 maçta bir (`interstitial_return_counter % 2 == 1`) çıkacak şekilde kalıcı sayaç eklendi.
- [x] **Sürüm Yükseltme (`v1.1.4` / Build 35) & Dağıtım:** `Global.gd`, `export_presets.cfg`, `tools/play_console_deploy.py` ve `dist_share/index.html` güncellendi; Google Play Console (`internal` & `alpha`, Edit ID: `01060806176771247412`) ve GitHub (`master` + `v1.1.4`) dağıtımları tamamlandı.

### 2026-11-17: Mağaza Logosu & Reklamsız Google Play Store Ekran Görüntüleri + Sonraki Oyun Güncellemesi Notu
- [x] **Mağaza & Oyun İçi Logo Revizyonu:** `game_logo.png`, `icon.png`, `store_assets/icon_512x512.png` ve `store_assets/feature_graphic_1024x500.png` üzerinde futbol topu ~1.22x büyütülüp derinlik gölgesiyle ön plana çıkarıldı; köşelerdeki beyaz kenar artıkları temizlendi.
- [x] **Google Play Store Ekran Görüntüleri (`tr-TR` & `en-IN`, 1080x2100):**
  - Reklamsız (`Global.is_premium = true`), 6 farklı temayla (`Turkuaz`, `Mavi`, `Mor`, `Pembe`, `Yeşil`, `Siyah`) çekilmiş 7 ekran görüntüsü üretildi: Ana 3 sekme (Takım Seçimi, İstatistikler, Mağaza), Şans Çarkı ve 60'-80' arası 3 gerçek maç simülasyonu (FB-GS Obsidyen `64'`, BJK-TS Buz `71'`, PSG-Real Madrid Lav `76'`).
  - `tools/play_console_deploy.py` scriptine `--screenshots` (`phoneScreenshots`) desteği eklendi.
- [x] **SONRAKİ OYUN GÜNCELLEMESİ İÇİN NOT -> v1.1.6'DA ÇÖZÜLDÜ (Android Açılış / Splash Ekranı):**
  - `android/build/res/mipmap*/icon_background.webp` ve `icon_monochrome.webp` içindeki eski BJK kartalı temizlenip `icon_background.png` (`#183979`) ile değiştirildi; `export_presets.cfg` içinde `adaptive_background_432x432="res://icon_background.png"` bağlandı.

### 2026-11-19: v1.1.6 (Build 37) — Elit Kulüp Billing, Kulüp-Bayrak Ayrımı, Çark Reklam İzolasyonu & Güncelleme Bildirimi
- [x] **Elit Kulüp Google Play Billing Düzeltmesi (`main_menu.gd`):** `GodotGooglePlayBilling` eklentisinin `product_ids` alanını `PackedStringArray` döndürmesi ve `acknowledge_purchase_response` içinde `"token"` anahtarı kullanması düzeltildi; `PURCHASED` durumda anında aktivasyon, otomatik onaylama, `PENDING` bildirimi ve release sürümde yanlışlıkla Elit modu kapatan butonun kaldırılması sağlandı.
- [x] **Kulüp-Milli Takım Kısaltma Çakışması Çözümü (`Global.gd`, `ball.gd`, `main_menu.gd`):** `CLUB_BADGE_MAP` ve `NATIONAL_FLAG_MAP` ayrıldı; önbellek takım adına bağlandı; 10 çakışan kulüpte (`PORTO SC`, `BRANN SC`, `MARSILYA SC`, `PARMA SC` vb.) milli bayrak sızması ve yanlış favori taç eşleşmesi giderildi.
- [x] **Şans Çarkı Ödüllü Reklam İzolasyonu & 60 sn Cooldown (`main_menu.gd`, `Global.gd`):** `active_reward_purpose` varsayılanı `"none"` yapıldı, `reward_session_token` ile çift sinyal koruması eklendi ve mağaza reklam bekleme süresi 60 saniyeye optimize edildi.
- [x] **Oyun İçi Güncelleme Bildirimi (`Global.gd`, `main_menu.gd`, `webfutbol/api/version.json`):** Başlangıçta `ebstudyo.com/api/version.json` üzerinden sürüm kontrolü yapıp güncel olmayan cihazlara alt kısımda tema uyumlu, 5 dilli (`TR`, `ENG`, `ESP`, `POR`, `ITA`) mini güncelleme bildirimi ve Google Play yönlendirmesi eklendi.
- [x] **Play Console Eski Tablet Ekran Görüntülerinin Kaldırılması:** `tr-TR` ve `en-IN` altındaki eski `sevenInchScreenshots` ve `tenInchScreenshots` temizlendi.

### 2026-11-22: 7/24 YouTube & TikTok Canlı Yayın Otomasyon Ekosistemi (v2.0.0-live)
- [x] **9-Subagent Yönetişim Mimarisi & Birimler Arası Sözleşmeler (`SA-00`..`SA-08`):**
  - Baş Uzman İnceleyici (`SA-00`) denetiminde 4 adet resmi Handoff Contract (`HC-01` Web API, `HC-02` Godot Pro APK, `HC-03` Kısa Sesli Reklamlar, `HC-04` 232 Takım Kadro Şeması), merkezi `TASK_LEDGER.json`, `AUDIT_LOG.md` ve 11 adet doğrulanmış `WORK_RECEIPT` ile 12 fazlı görev zinciri (`LIVE-F0-001`..`LIVE-F7-002`) %100 tamamlandı.
  - Ana Google Play üretim reposu (`c:\Users\egebatir\Documents\futbol`) %100 izole tutuldu (0 değiştirilen oyun dosyası).
- [x] **İzole `Bol Gol Live` Pro APK (`com.ebstudyo.bolgol.live`, 76.6 MB):**
  - `c:\Users\egebatir\Documents\futbol_live` üzerinde `Bol Gol Live` paket kimliğiyle ana oyunun yanına çakışmadan kurulabilir Pro sürüm derlendi (`bol_gol_live.apk`).
  - **Pro Ekonomi & Sıfır Reklam:** `coins = 8000`, `is_premium = true`, `ad_free = true`, tüm AdMob eklentileri devre dışı.
  - **232 Takım (186 Kulüp + 46 Milli Takım) 2026 Kadroları:** `res://assets/data/squads_live_232.json` üzerinden 696 gerçek yıldız oyuncu ve kaptan açılışta otomatik yüklenir.
  - **2.0s Skor Gösterimi & Gerçek `main_menu.tscn` Görsel Takım Seçim Koreografisi:** Maç bitiminde skor 2.0 saniye ekranda kalır, ardından gerçek takım seçim ekranına (`main_menu.tscn`) dönülerek lig filtreleri ve takım kartları üzerinde ~4.2 saniyelik görsel kaydırma/vurgulama koreografisiyle sıradaki maç seçilir ve otomatik başlatılır.
  - **3 Maçta Bir 6 Tema Döngüsü:** `Turkuaz -> Mavi -> Mor -> Pembe -> Yeşil -> Siyah` temaları her 3 maçta bir sırayla değişir.
  - **2 Maçta Bir Kısa Sesli Reklam (`HC-03`):** `res://assets/audio/live_promo/manifest.json` altındaki 8 adet kısa (4.5s - 5.1s), `-14.0 LUFS` normalize Türkçe sesli tanıtım (`promo_short_1.ogg`..`promo_short_8.ogg`) her 2 maçta bir `Bol Gol Futbol` ve `ebstudyo.com` rozetiyle çalar.
  - **Saha Altı Mini Marka Filigranı & Layer 50 YouTube Safe-Zone HUD:** Saha altında zarif `BOL GOL FUTBOL • ebstudyo.com` filigranı; üst/alt güvenli bölgede `!mac EvSahibi - Deplasman` rehber kartı, bekleyen maç sayacı, toplam yayın golü, sıradaki maç bandı, bağış/abone/beğeni tebrik bildirimleri (toast) ve 5 saniyelik `live_hub.php` telemetri senkronizasyonu aktif edildi.
- [x] **Çift Yönlü Web API (`live_hub.php`), Şifreli Yönetim Paneli (`/canli-yonetim/`) & Halka Açık Yayın Merkezi (`/canli/`):**
  - `https://www.ebstudyo.com/api/live_hub.php` (ve geriye dönük uyumlu `live_queue.php`) üzerinde atomik `flock` kilitli `live_hub_state.json`, VIP öncelikli kuyruk, oyun telemetrisi, toast olayları ve dinamik `youtube_video_id` yönetimi devreye alındı.
  - `https://www.ebstudyo.com/canli-yonetim/`: Bearer şifreli yönetici komuta merkezi (Video ID hot-switch, VIP/Normal maç ekleme, kuyruk silme/temizleme, anlık toast gönderme).
  - `https://www.ebstudyo.com/canli/`: İzleyiciler için canlı YouTube yayını, aktif maç skoru, sıradaki maç kuyruğu, `!mac` komut rehberi ve Google Play / Web oyun indirme hunisi.
- [x] **Python YouTube & TikTok Canlı Yayın Botu (`pytchat` + YouTube Data API v3 + Hot-Switch):**
  - `pytchat` ile `!mac` / `!maç` / `!match` komutları, SuperChat ve Kanal Üyeliği VIP maç önceliği; YouTube Data API v3 (`videos.list`, `channels.list`, `subscriptions.list`) ile anlık beğeni, yeni abone ve izleyici sayısı takibi.
  - 232 takım ve 1.009 normalize takma ad (`TeamParser`), panelden yayın yeniden başlatılmadan anında `youtube_video_id` değiştirme (hot-switch), `SessionArchiver` ve `systemd` VPS otomasyonu (`24/24` birim testi PASS).
- [x] **İki Ayrı Özel (Private) GitHub Deposu:**
  - `https://github.com/egeebatir/bolgol-live-youtube` (`main` -> `ca11fa0`)
  - `https://github.com/egebatir/bolgol-live-tiktok` (`main` -> `8fdccb0`)

### 2026-11-23: v1.1.7 (Build 38) — Kapalı Beta (Closed Beta) İyileştirme Paketi & Üretim Başvurusu Kayıt Notları
*(Yalnızca `futbol` Google Play kapalı beta sürümüne uygulanmıştır; `futbol_live` ve `futbol_automation` oyun/video mantığına dokunulmamıştır.)*
- [x] **Ana Menü VS Butonu ile Ev Sahibi / Deplasman Taraf Değiştirme (`main_menu.gd`):**
  - Takım eşleşme kartındaki merkezi `VS` rozeti (`54x54 dp`) dokunulabilir taktil 3D butona dönüştürüldü ve ince çift yönlü ok ipucu eklendi.
  - Basıldığında ev sahibi ve deplasman takımları, seçim durumları, lig filtreleri ve arama filtreleri tek dokunuşla yer değiştirir; kalıcı olarak kaydedilir.
- [x] **Barcelona (`bar1.png`), Atlético Madrid (`atm1.png`), Bayern Münih (`bay1.png`), Borussia Dortmund (`bvb1.png`) & PSG (`psg1.png`) Armalarının Yeniden Tasarımı + Arsenal (`ars1.png`) Boyut Düzeltmesi:**
  - Eski gürültülü/3D armalar kaldırılarak `rma1.png`, `nap1.png`, `juv1.png`, `liv1.png` ile uyumlu düz 2D vektörel stilde (800x800 şeffaf dış zemin, yazısız) yeniden tasarlandı:
    - Barcelona: Klasik kazan kalkan formu, St. George haçı, Katalan şeritleri, düz altın bant, Blaugrana şeritleri ve merkezde klasik altın futbol topu.
    - Atlético Madrid: Klasik kalkan formu, sol üst lacivert üçgende tam 7 yıldız, kırmızı-beyaz şeritler ve merkezde altın ayı & kocayemiş ağacı (*El Oso y el Madroño*) amblemi.
    - Bayern Münih (`bay1.png`): Kırmızı dış halka, Bavyera mavi-beyaz baklava dilimi merkezi ve ortada düz altın kraliyet tacı.
    - Borussia Dortmund (`bvb1.png`): İkonik sarı-siyah dairesel çerçeve ve merkezde sade siyah-sarı geometrik futbol topu.
    - PSG (`psg1.png`): Lacivert dairesel çerçeve, beyaz dış çizgi, kırmızı Eyfel Kulesi ve kemer içinde altın Fleur-de-lis.
    - Arsenal (`ars1.png`): Aşırı küçük kenar boşlukları (`498x444`) diğer armalarla uyumlu `740x660` ölçeğine getirildi.
- [x] **Görev Ödülü & Şans Çarkı Ödül Penceresi İçin Yeni Ödül Sesi (`reward_collect.ogg`, `Global.gd`, `main_menu.gd`):**
  - Keskin arpejli eski ses yerine sıcak, kulak okşayan marimba/celesta akorlu ve yumuşak jeton ışıltılı `reward_collect.ogg` üretildi ve `Global.play_reward_collect()` ile günlük görev ödülü toplama + şans çarkı/ödül diyaloğu gösterimine bağlandı.
- [x] **Günlük Görev Jeton Ödüllerinin ~%25 Artırılması (`Global.gd`):**
  - `QUEST_POOL` altındaki 21 görevin tamamı ~%25 artırılarak yukarı doğru 5'in katlarına yuvarlandı (Kolay: `25-35` -> `35-45`, Orta: `40-50` -> `50-65`, Zor: `60-75` -> `75-95`); mevcut kayıtlardaki alınmamış günlük görevlerin ödül ve çevirileri yüklemede otomatik senkronize edildi.
- [x] **46 Milli Takım Adının 5 Dilde Yerelleştirilmesi (`Global.gd`, `main_menu.gd`, `pitch.gd`):**
  - Yalnızca milli takımlara özel `NATIONAL_NAMES` sözlüğü ve `Global.get_team_display_name()` eklendi (TR, ENG, ESP, POR, ITA); kulüp adları evrensel kaldı.
  - Takım seçim listesi, arama çubuğu (yerel veya kanonik adla arama), maç giriş ekranı, favori onay penceresi, istatistikler, kadro düzenleyici, günlük görevler ve yerel liderlik kartı tam yerelleştirildi.
- [x] **Maç İçi Ortak Penaltı Bonusu Sistemi (`pitch.gd`, `ball.gd`):**
  - Yarı başına en fazla 1 kez tetiklenebilir (`%5` ilk yarı, `%10` ikinci yarı olasılık).
  - Aktif olduğunda (3.0 saniye boyunca veya gol atılana dek): her iki top `%10` daha hızlı ve `%15` daha zıpçık/esnek (`1.15`), kale genişliği `%10` daha geniş (`1.10`) olur; gol atıldığı anda tüm bonuslar anında sona erer.
  - Saha üstündeki iki takım kavisli bayrak rozetinin tam ortasına sade, kafa karıştırmayan mini `"PENALTI BONUSU"` / `"PENALTY BONUS"` bilgi etiketi eklendi.
  - Penaltı bonusu aktifken atılan goller, skorbord altındaki golcü/dakika bildirim bandında gerçek maç skorbordları gibi `(64' pen)` biçiminde işaretlendi.
- [x] **Bölgeye Sabitlenmiş Elit Kulüp Fiyat & Para Birimi Sistemi (`Global.gd`, `main_menu.gd`):**
  - Google Play Console'dan `GodotGooglePlayBilling` aracılığıyla gelen `formatted_price`, `price_currency_code` ve `price_amount_micros` değerlerinin oyun içi dil (`TR` vb.) değiştirildiğinde ezilmesi (`+ " TL"` eklenmesi ve `current_lang` tabanlı yedek fiyat seçimi) tamamen kaldırıldı.
  - Fiyat ve para birimi doğrudan Google Play Store bölgesine (ve faturalandırma bağlantısı öncesi/dışı durumlarda yalnızca `OS.get_locale()` + saat dilimi kaynaklı cihaz bölgesine) kilitlendi; dil değişse bile fiyat ve para birimi oyuncunun bölgesine sabit kalır.
  - Mağaza sayfası Elit Kulüp bloğuna ve satın alma onay penceresine oyuncunun bölgesine sabit fiyat + ISO para birimi rozeti (`₺49,99 • TRY`, `$0.99 • USD`, `€0,99 • EUR` vb.) ve dil uyumlu satın alma butonu eklendi; Play Billing doğrulanmış bölgesel fiyatı soğuk açılışlar için `user://progression.json` içinde bölge etiketiyle önbelleklendi.

### 2026-11-23: EB Stüdyo (TR) Kanal Otopsisi, Görsel Kimlik Yenileme, Viral Formül v2 & Sosyal Medya Subagent'ı
- [x] **Derin Kanal Otopsisi (`futbol_automation/scripts/channel_deep_audit.py`):**
  - 143 herkese açık video analiz edildi (`output/channel_audit_tr.md`, `output/channel_audit_tr.json`).
  - `<500` izlenme alan 16 futbol Shorts'unun kök nedenleri doğrulandı: Ekim videolarındaki `{YABANCI/İKİNCİL OYUNCU} MAÇI ÇÖZDÜ!` başlık sırası mobilde kulüp adını ilk 40 karakterin dışına itti, 42-44s uzun süreler retention'ı düşürdü ve TR kanalına yabancı alt/orta eşleşmeler eklendi.
  - Kazananlar (`2000+`, ort. 4.911 izlenme, max 26.353): Ortalama `36.8s` süre, takım/stadyum/gol draması ilk 35 karakterde, `#maçözeti`, `#futbol`, `#goller`, `#bolgol`, `#shorts` SEO uyumu.
- [x] **500 İzlenme Altı Video ve Eski Çalma Listesi Temizliği (`scripts/unlist_underperforming.py`):**
  - Yedek alınarak (`config/unlisted_backup_20261123.json`) canlı yayın tekrarı (`v0Hccf6Hrno`) hariç `<500` izlenen **16 video** ve 6 futbol dışı eski çalma listesi (`Kediler`, `Kısa Hikayeler` vb.) `unlisted` yapıldı; kanalın yüksek izlenmeli mirası korunurken vitrin %100 **Bol Gol Futbol** odağına alındı.
- [x] **Yeni Kanal Görsel Kimliği (`scripts/generate_channel_branding.py` & `scripts/apply_channel_optimization.py`):**
  - **2560x1440 Banner (`yt_banner_bolgol_tr.png`):** 1546x423 güvenli merkez alanda resmi logo, dairesel saha çizgileri, kulüp armaları ve `ebstudyo.com | Google Play'de Ücretsiz Oyna` CTA'sı üretilip YouTube API ile yüklendi.
  - **150x150 Watermark Badge (`yt_watermark_badge_tr.png`):** Sağ alt köşeye 3. saniyeden itibaren `ABONE OL` rozeti olarak tanımlandı (`HTTP 204`).
  - **800x800 Profil Logosu (`yt_avatar_bolgol_tr.png`):** Yuvarlak kırpmaya tam uyumlu üretildi (YouTube Studio üzerinden yüklemeye hazır).
- [x] **Kanal SEO, Ana Sayfa & Viral Formül v2 Güncellemesi:**
  - Kanal açıklaması ve 500 karakterlik SEO anahtar kelimeleri (`bol gol futbol`, `mobil futbol oyunu`, `android futbol oyunu` vb.) güncellendi; kanal fragmanı (`PpsFRkMTllA`), ana sayfa bölümleri (`popularUploads`, `recentUploads`, `Şampiyonlar Ligi`, `Süper Lig`, `GALATASARAY`, `FENERBAHÇE`, `Milli Takımlar`, `Avrupa Ligi`) ve en iyi 10 futbol videosunun açıklaması `ebstudyo.com` + Google Play linkiyle güçlendirildi.
  - `src/ai/metadata_generator.py`: TR kanalında ikincil oyuncu odaklı başlık tuzağı kaldırıldı; Temsilcimiz/Takım/Gol/Stadyum öncelikli Viral Formül v2 ve `test_dynamic_metadata.py` / `test_pipeline.py` %100 PASS onaylandı.
- [x] **Genel Sosyal Medya Subagent'ı & Canlı/Topluluk Otomasyonu:**
  - `.agents/council/11_social_media_director.md` oluşturuldu.
  - `scripts/schedule_live_broadcast.py` ile yarınki UCL gecesi (`Galatasaray vs Feyenoord`, `k1pstPcJfyQ`) için kapaklı planlı canlı yayın oluşturuldu.
  - `config/community_schedule.json` v2.0.0'a yükseltildi ve `scripts/community_post_manager.py` ile 5 adet yayına hazır topluluk anketi/gönderisi (`output/community_posts_ready.md`) üretildi.

### 2026-11-26: Faz 2 Organik Görünürlük, 8-Bölge ASO Paketi, Başlıklı Mağaza Görselleri, Tam 5-Dil Web Çevirisi, 16 Derbi SEO Sayfası & itch.io Paketi (CANLI YAYINDA)
- [x] **Canlı Play Console Mağaza Denetimi & Kritik Tespit:**
  - Canlı Play Console üzerinde yalnızca `tr-TR` ve `en-IN` listelemelerinin bulunduğu ve her ikisinde de tek cümlelik *"şu an geliştirme ve test aşamasındadır"* yer tutucu metninin kaldığı tespit edildi; `production` kanalı henüz boş olduğundan (`alpha` -> `38 / 1.1.7`), `webfutbol` üzerindeki kapalı beta akışı bozulmadan korundu.
- [x] **8 Bölge / 5 Dil Google Play ASO Paketi (`store_assets/aso_listings.json` & `tools/play_console_deploy.py` — Canlıya Alındı, Edit ID: `07096435456611849420`):**
  - `tr-TR`, `en-US`, `en-GB`, `en-IN`, `es-ES`, `es-419`, `pt-BR` ve `it-IT` için karakter sınırlarına (`Başlık <=30`, `Kısa <=80`, `Uzun <=4000`), Antislop kurallarına (sıfır `—`, sıfır yapay buzzword) ve gerçek oyun verilerine (`232` takım, `46` milli takım, `8` lig) tam uyumlu mağaza metinleri üretildi ve Play Console üzerinde yayınlandı; her dilde `ebstudyo.com/liderlik-tablosu`, `/simulasyon` ve `/canli` web köprüleri eklendi.
  - `tools/play_console_deploy.py` içine `--action fetch_listings`, `--action update_listings` ve `--action update_screenshots_batch` (`--dry-run` korumalı) eklendi.
- [x] **48 Adet Başlıklı 1080x1920 Mağaza Ekran Görüntüsü (`tools/generate_aso_screenshots.py` — Canlıya Alındı, Edit ID: `14615764418492851754`):**
  - 8 bölgenin tamamı için 6'şar adet yüksek kontrastlı (WCAG AAA `#FFFFFF` ve `#4ADE80` / `#0B1218`) 1080x1920 dikey mağaza görseli `store_assets/screenshots_captioned/` altında üretildi ve Google Play Console'a yüklendi.
  - Mağaza dönüşüm oranını (CVR) artırmak üzere ilk sıralara canlı saha aksiyonu alındı (`tr-TR` için `FEN vs GAL` #1; küresel bölgeler için `PSG vs RMA` #1 ve `LIV vs RMA` #2).
- [x] **Tam 5-Dil (`TR, ENG, ESP, POR, ITA`) Web Dil Seçici Onarımı, GA4 + UTM Telemetrisi & 16 Derbi SEO Sayfası (`webfutbol` — `ebstudyo.com`'da Yayında):**
  - Sitedeki alt sayfaların yalnızca üst menü/footer çevirisi yapıp gövde açıklamalarını Türkçe bıraktığı kök sorun giderildi: `lang.js`, `assets/redesign/i18n-home.js` (`391` aktif anahtar x `5` dil), `assets/redesign/simulator.js` (`46` milli takım 5 dil çevirisi + anlık `eb:langchange` güncellemesi) ve `canli/index.html` (yeni 5-dilli açılır menü + dinamik skorbord/kuyruk çevirisi) dahil **31 HTML sayfasının tamamı** %100 5 dile çevrildi.
  - `bol-gol-futbol/index.html`, `simulasyon/index.html` ve `canli/index.html` sayfalarında eksik olan `G-W5T3VVF16F` GA4 etiketi eklendi; `assets/redesign/site.js` içine otomatik Play Store `referrer` UTM etiketleme, `BOLGOL_RELEASE_STAGE` bayrağı ve GA4 dönüşüm olayları bağlandı.
  - `tools/generate_matchup_pages.py` ile 16 yüksek aranma hacimli derbi/milli maç simülasyon sayfası 5 dilli dil seçici ve sözlüklerle üretildi; `sitemap.xml` `/canli/` dahil **31 URL** olarak `ebstudyo.com`'a deploy edildi.
- [x] **Sıfır Maliyetli itch.io & Web Portal Paketi (`tools/build_itchio_package.py` & `store_assets/portal_kit_itchio.md`):**
  - Mevcut WASM derlemesinden `ensureCrossOriginIsolationHeaders: false` uyumlu, dikey çerçeveli ve `ebstudyo.com` + Google Play üst bar bağlantılı `bol_gol_futbol_itchio_web.zip` (30.2 MB) ve `630x500` kapak görseli üretildi.
- [x] **Adversarial QA Doğrulamaları:** 31 sayfalık 5-dil DOM/VM geçiş testi (`0` hata), `tests/test_backend_logic.py`, `tests/test_aso_listings.py`, `tests/test_visibility_seo_funnel.py`, canlı Play Console `fetch_listings` ve canlı `ebstudyo.com` HTTP doğrulamaları %100 PASS.


### 2026-11-26: Web (`webfutbol` / `ebstudyo.com`) Core Web Vitals, Erişilebilirlik & Lighthouse Optimizasyonu
- [x] **Responsive AVIF / WebP Görsel Dönüşümü (`-86%` Boyut Tasarrufu, `2,478 KiB -> 344 KiB`):**
  - `weboyun1.png` (`1,427 KiB`) korunarak `#game-cover` için `image-set()` destekli `game-cover-{1x,2x}.{avif,webp}` (`7.5 KiB` - `22.5 KiB`) ve JPEG yedeği üretildi; gizli `#status-splash` görseli yalnızca oyun başlatıldığında yüklenecek biçimde (`data-src`) ertelendi.
  - Mağaza ekran görüntüleri (`store-screen-1..4.jpg`) için `240w`, `360w` ve `450w` AVIF + WebP varyantları üretildi; Hero telefon ekranlarına `<picture>` + `fetchpriority="high"` tanımlandı.
  - `game-icon.png` (`263 KiB`) yerine `48x48` `favicon-48.png` (`4.4 KiB`) ve `180x180` `apple-touch-icon.png` (`41 KiB`) eklendi.
- [x] **Kritik Render Yolu, LCP Opaklık Kilidi & Ana İş Parçacığı (Main-Thread) Temizliği (`site.css`, `site.js`, `lang.js`):**
  - `site.css` başındaki `@import url("fonts/fonts.css")` zinciri kaldırılarak `@font-face` tanımları doğrudan `site.css` içine alındı; `Geist-normal-latin.woff2` ön yüklemesiyle `CLS = 0` sabitlendi.
  - Hero elemanlarını `1.7s` boyunca `opacity: 0` tutan açılış gecikmeleri kaldırılıp GPU `transform` geçişlerine dönüştürüldü; `.dot` üzerindeki `box-shadow` animasyonu GPU tabanlı `::after` `transform + opacity` yapısına taşındı (Mobil LCP: `12.4 s -> 1.0 s`).
  - `Lenis` yalnızca masaüstü (`pointer: fine`) ilk `wheel` etkileşiminde devreye girecek şekilde izole edildi; `revealVisible` kaynaklı zorunlu reflow döngüsü kaldırıldı, `translations.js` / `i18n-home.js` / `lang.js` betiklerine `defer` eklendi ve GA4 (`gtag.js`) etkileşim / `visibilitychange` / `load` sonrasına taşındı.
- [x] **Erişilebilirlik (`97 -> 100`) & Agentic Browsing (`50 -> 100`):**
  - 14 HTML sayfasının tamamında `.lang-btn` `aria-label` değeri görünür dil koduyla eşleştirildi (WCAG 2.5.3) ve dekoratif SVG ikonlarına `aria-hidden="true"` eklendi.
  - `#canvas` üzerindeki `tabindex="1"` kaldırılıp oyun başlatılana dek `tabindex="-1"` (`startWebGameOnDemand` içinde `tabIndex = 0`) yapıldı.
- [x] **Doğrulamalar:** 14 HTML sayfası, 5 JS dosyası, 32 satır içi script, 5 dilli sözlük, `.htaccess` güvenlik kuralları ve yerel Lighthouse denetimleri onaylandı (Ana Sayfa Mobil: `98 / 100 / 100 / 100`, Masaüstü: `100 / 100 / 100 / 100`, `/bol-gol-futbol/` Mobil: `100 / 100 / 100 / 100`).

### 2026-11-26: v1.1.8 (Build 39) — Google Play Bulut Kayıt, Satın Alımları Geri Yükle & Boş İstatistik Ekranı Vektörel Yenilemesi
- [x] **Google Play Games Bulut Kayıt & İstatistik Geri Alma (`Global.gd`, `welcome_screen.gd`, `snapshot.gd`, `snapshot_metadata.gd`):**
  - `GodotPlayGameServices` içindeki `PlayGamesSnapshot` Gson işaretli bayt dizisi (`int(b) & 0xFF`, Türkçe UTF-8 uyumlu) ve `cover_image_aspect_ratio: float` tip uyuşmazlığı giderildi; çakışma çözümünde `conflict.server_snapshot` düzeltildi.
  - `bolgol_account_save_v1` üzerinden Google Play hesabına bağlanıldığında geçmiş maç istatistikleri, favori takım, toplam goller, jetonlar, açılan toplar/şapkalar ve özel kadrolar eksiksiz geri yüklenir; misafir olarak oynanmış maçlar kaybolmadan bulut geçmişiyle birleştirilir ve ilk yükleme tamamlanmadan bulut kaydının ezilmesi (`_cloud_initial_check_done`) engellenir.
- [x] **Satın Alımları Geri Yükle & Hesap Yönetimi (`main_menu.gd`):**
  - `_on_restore_purchases_pressed()` durum makinesine (`_pending_manual_restore`, otomatik `start_connection()` yeniden denemesi, 8 sn zaman aşımı koruması) kavuşturuldu; 5 dilde (`TR, ENG, ESP, POR, ITA`) net geri yükleme / bulunamadı / bağlantı hatası bildirimleri ve Ayarlar içinden tek dokunuşla Google Play bağlama eklendi.
- [x] **İstatistik Ekranı Boş Durum Yönlendirmesi & Tematik SVG İkonlar (`main_menu.gd`, `fav_shield_icon.svg`, `soccer_ball_icon.svg`):**
  - Favori takım yokken kart ve *"FAVORİ TAKIM SEÇ"* butonu doğrudan Takım Seçimi sekmesine (`_switch_tab(1)`) bağlandı ve *"Favorim Yap"* butonlarına görsel vurgu animasyonu eklendi; başlık 5 dilde `STATS_FAV_EMPTY_TITLE` olarak düzeltildi.
  - Boş durumdaki karikatürize/emoji tarzı görseller ve UI emojileri tamamen kaldırıldı; diğer arayüz ikonlarıyla uyumlu sade beyaz çizgisel `fav_shield_icon.svg` ve yenilenen `soccer_ball_icon.svg` entegre edildi.
- [x] **Rastgele Takım Lig/Kategori Senkronizasyonu, Bağımsız Sütun Kaydırma, Teko `₺` Glif Onarımı & Modern Elit Kulüp Tasarımı (`Global.gd`, `main_menu.gd`, `Teko-Bold.ttf`, `Teko-SemiBold.ttf`):**
  - **Rastgele Seçim Lig & Liste Senkronizasyonu:** Tek bir ortak `ScrollContainer` yerine Ev Sahibi ve Deplasman listeleri iki bağımsız `ScrollContainer` (`home_scroll`, `away_scroll`, `SCROLL_MODE_SHOW_NEVER`) yapısına ayrıldı. *"RASTGELE"* butonuna basıldığında (veya ilk açılışta / *VS* taraf değiştirmede) her iki takımın üstteki lig/kategori açılır menüsü kendi ligine (`USA`, `NATIONAL`, `TURKEY`, vb.) otomatik eşitlenir, arama kutusu sıfırlanır ve her sütun seçilen takım butonuna yumuşakça kaydırılıp vurgulanır.
  - **Teko Font `₺` (`U+20BA`) Glif Onarımı & 174 Bölge Canlı Google Play Console Fiyat Senkronizasyonu:** `Teko-Bold.ttf` (`adv=0 -> 535`) ve `Teko-SemiBold.ttf` (`adv=100 -> 485`) yazı tiplerindeki sıfır ilerleme genişlikli `₺` karakter metriği onarılıp Godot `.fontdata` önbelleği yeniden derlendi; artık `₺49,99` ilk rakamın üstüne binmeden jilet gibi çiziliyor. Google Play Developer API (`monetization.onetimeproducts`) üzerinden çekilen gerçek 174 ülke/bölge fiyatı (`TR: ₺49,99`, `US: $0.99`, `GB: £0.89`, `FR/PT/NL: €1,09`, `DE/IT: €0,99`, `ES: €0,89`, `BR: R$ 5,49` vb.) `Global.gd` içine işlendi ve Android dışı PC test fiyatlarının `user://progression.json` içine yazılması engellendi.
  - **Modern Mobil Oyun Stili Elit Kulüp Vitrin Kartı:** Elit Kulüp kalkan ikonunun arkasındaki kutu kaldırılarak yalın tema aksan renginde bırakıldı; alt kısımdaki avantaj etiketleri (*Reklamsız • Tüm Kozmetikler • Sınırsız Maç*) kutusuz, hafif soluk ikincil bilgi satırına dönüştürüldü; sağdaki uyumsuz siyah/sarı ayrı fiyat kutusu kaldırılıp modern mobil oyunlardaki (*Brawl Stars / Clash Royale / FC Mobile*) gibi aktif tema aksan rengiyle uyumlu tek parça 3D dokunsal `SATIN AL` + gömülü cam şerit (`₺49,99 TRY`) yapısına kavuşturuldu.

### 2026-11-26: 7/24 YouTube Canlı Yayın Altyapısı, Kota Koruma, Etkileşimli Oylama & `futbol_live` v1.1.8 Senkronizasyonu (`v2.1.0-live`)
- [x] **24 Saat YouTube Data API v3 Kota Koruma & Akıllı Hız Freni (`youtube_metrics_worker.py`, `youtube_chat_poster.py`, `run_live_bot.py`):**
  - `YouTubeMetricsWorker` varsayılan döngüsü `40s / 1500 kota`'dan **`100s / 2500 kota`** değerine çıkarıldı (~`1734 kota/24s` tüketim, izleyici `0` iken adaptif `1.5x` max `180s` yavaşlama ile 24 saat kesintisiz yayın güvenliği); beğeni artış eşiği (`min_like_delta = 1`) korundu.
  - `YouTubeChatPoster` sohbet duyuru aralığı `240s / 3000`'dan **`600s / 4500`** düzeyine çekildi, izleyici/mesaj aktivitesi yokken otopromo atlandı ve anlık izleyici yanıtları için **`800 kota`** emniyet rezervi + rate-limit kuyruğu eklendi.
- [x] **Anlık Sohbet Geri Bildirimi, `!1`/`!2` Taraftar Desteği & Kalıcı Çapraz Tanıtım (`youtube_listener.py`, `tiktok_listener.py`, `team_parser.py`, `live_cross_promoter.py`, `live_metadata_manager.py`):**
  - `!mac` komutlarına geçici hata/onay/kuyruk sırası (`VIP` / `Normal` sıra #, geçersiz takım uyarısı, ikiz/cooldown uyarısı) anlık chat yanıtı ve SuperChat/Üyelik teşekkürleri eklendi; yayın açılışında eski sohbet mesajlarını tekrar saymayı önleyen başlangıç zaman damgası koruması eklendi.
  - `Super Chat / hediye hızlandırma (enable_gift_boost)` bilinçli olarak kapalı (`false`) bırakılarak yerine sıfır kotalı maç içi **`!1` / `!2` / `!ev` / `!dep`** canlı taraftar oylaması (`QueueManager` <-> `live_hub.php` <-> Godot HUD & `/canli/`) entegre edildi.
  - `LiveMetadataManager`: Canlı başlık sadeleştirilip interactive `!mac gs fb` odaklı güncellendi; `generate_live_thumbnail_tr()` karmaşık 6 logolu sarı şerit yerine temiz, sade ve 7/24 etkileşimli yayını vurgulayan `1280x720` görsel tasarımına geçirildi.
  - `LiveCrossPromoter`: Shorts sabit yorum bağlantısı geçici `watch?v=...` yerine kalıcı kanal canlı linki olan `https://www.youtube.com/@EB_Studyoo/live` adresine çevrildi ve yeniden başlatmalarda mükerrer yorumu önleyen **7 günlük hedef video soğuma süresi (`cross_promo_history.json`)** eklendi.
- [x] **Godot `futbol_live` v1.1.8 Güncellemesi & Canlı Runner Sertleştirmesi (`live_stream_runner.gd`, `Global.gd`, `pitch.gd`, `main_menu.gd`):**
  - Ana `futbol` projesi v1.1.7 (`PENALTI BONUSU`, 5 dilli `NATIONAL_NAMES`, yenilenen armalar, `reward_collect.ogg`) ve v1.1.8 (`fav_shield_icon.svg`, `soccer_ball_icon.svg`, bağımsız `home_scroll`/`away_scroll`, `_sync_league_dropdown_to_team`, Teko `₺` font onarımı, Elit Kulüp kartı) %100 Pro / sıfır reklam / sıfır Play Games / 232 takım izolasyonu korunarak `futbol_live` projesine aktarıldı (`test_live_f4_suite.tscn` **140/140 PASS**).
  - Telefon runner'ından `live_hub.php`'ye **8 sn'de bir `role="phone"` heartbeat** gönderimi bağlandı; `obsidian` top kaplaması `BALL_SKINS`'e eklendi, `brand_title_lbl` 5 sn / 6.5 sn CTA ezilme çakışması giderildi, `squads_live.json` & `Global.get_team_display_name()` ile temiz/yerel takım adları (`Galatasaray`, `GERMANY` vb.) entegre edildi ve HTTP `401` / `NO SECRET` hata teşhisi HUD'a bağlandı.
- [x] **Çift Yönlü Hub & Web `/canli/` / `/canli-yonetim/` Yükseltmesi (`live_hub.php`, `canli/index.html`, `canli-yonetim/index.html`, `i18n-home.js`):**
  - `heartbeat` (`bot`) cevabına `vip_queue`, `normal_queue`, `current_match` ve `fan_votes` eklenerek Python <-> Web Hub çift yönlü 15 sn koruma pencereli senkronizasyon kuruldu.
  - `/canli/` sayfasına tıklamayla yüklenen (on-demand CWV korumalı) `youtube-nocookie.com` canlı yayın oynatıcı cephesi, canlı `!1`/`!2` taraftar oylama çubuğu, gerçek zamanlı gol akışı (`recent_events`), arka plan sekmesi (`document.hidden`) yoklama duraklatması ve 5 dilli (`TR, ENG, ESP, POR, ITA`) `i18n-home.js` anahtarları eklendi.
  - `futbol_automation`, `webfutbol` ve `bolgol-live-youtube` / `bolgol-live-tiktok` ikiz depoları `v2.1.0-live` olarak eşitlendi.

### 2026-12-11: Çoklu-Ajan Konseyi Ekosistem Lansman Operasyonu (5 Klasman %100 PASS & CANLI YAYIN)
- [x] **Klasman 1 — Godot 4.6 Sıfır-APK Otomatik Reklam Geri Dönüşü & Bütünlük (`Global.gd`, `main_menu.gd`, `pitch.gd`):**
  - `https://www.ebstudyo.com/api/ad_config.json` tabanlı canlı uzaktan reklam/promo yönetim motoru (`user://remote_cache/ad_config.json`, `NOTIFICATION_APPLICATION_RESUMED` 15 dk yenileme, isteğe bağlı UTC zamanlayıcı ve `signal ad_config_updated`) entegre edildi.
  - AdMob reklam hakkı geri açıldığında tek satırlık JSON güncellemesiyle (yeni APK gerekmeden) tüm reklamlar (Üst/Alt Banner, Interstitial, Rewarded) otomatik devreye girer ve geçici olarak değiştirilmiş tüm butonlar (Mağaza 5 dk Hediye -> Video İzle +50, Şans Çarkı 30 dk Ücretsiz Çevirme -> Reklam İzle & Çevir, Sınırsız Maç -> Günlük 5 Ücretsiz + 50 Jeton, Jeton Hapı ve Yetersiz Jeton penceresi) otomatik ana işlevine döner; `is_premium` (Elit Kulüp) kullanıcıları her koşulda %100 reklamsız ve sınırsız kalır.
  - `remove_all_banners()` teardown hatası, `ad_btn` dinamik yönlendirici (`_on_shop_reward_btn_pressed`), eksik `res://globe_icon.svg` (`res://languageicon.svg` ile onarıldı, sıfır `.svg` değişimi) ve `Global.gd` sürüm senkronu (`1.2.0` / Build `41`) tamamlandı. Godot 4.6.1 headless derleme ve çalışma + 199 anahtarlı 5-dil testi PASS.
- [x] **Klasman 2 — `ebstudyo.com` Canlı Google Play Geçişi, APK Temizliği & `api/ad_config.json` (CANLI FTP DEPLOY):**
  - `webfutbol/bolgol-latest.apk` ve `futbol/dist_share/bol_gol_latest.apk` silindi; `bolgol-latest.apk` canlı sunucudan kaldırıldı (HTTP 404 doğrulandı); `api/join_test.php` HTTP 410 olarak emekliye ayrıldı.
  - 16+ HTML sayfası, `site.js` (`BOLGOL_RELEASE_STAGE = 'production'`), 5 dilli `i18n-home.js` (365/365 anahtar tam, eksik `up_v118`/`up_v119` onarıldı) ve `sitemap.xml` canlı Google Play Store bağlantısına taşındı; 14/14 `.avif` görseli yenilendi; canlı `https://www.ebstudyo.com/api/ad_config.json` (HTTP 200) yayında; canlı `stats.json` (`total_matches: 544`) korundu.
- [x] **Klasman 3 — 14 Yerelleştirilmiş App İkonu, 14 Öne Çıkan Grafik, 84 Dikey + 6 Yatay Ekran Görüntüsü & Marka Senkronu:**
  - Mevcut 36 oyun içi `.svg` ikonuna **hiç dokunulmadı**.
  - Onaylı `generate_bolgol_app_icon.py` (2048px supersampled dairesel arena + `2027` güvenli köşe kaydırması) ile 14 bölgeye özel `512x512` RGB ikon, 14 bölgeye özel `1024x500` RGB Feature Graphic (ortası Play butonu için açık, resmi `EB Stüdyo` amblemli), 84 adet `1080x1920` RGB dikey ekran görüntüsü (debug `ELİT KAPAT` kaldırıldı, Arapça HarfBuzz RTL) ve 6 adet `1920x1080` RGB yatay 16:9 görsel üretilip Android `mipmap-*`, `webfutbol` ve `futbol_automation` arasında dağıtıldı.
- [x] **Klasman 4 — Sosyal Medya & `futbol_automation` Canlı YouTube TR/EN Güncellemesi:**
  - Evrensel `EB Stüdyo` marka adı + canlı Google Play bağlantısı tüm otomasyon boru hattına işlendi (0 beta/test/erken erişim kalıntısı, 34/34 unit test PASS).
  - YouTube Data API v3 ile hem **`@EB_Studyoo` (TR)** hem **`@EB_Studioo` (EN)** kanal açıklamaları/anahtar kelimeleri (9 Aralık Obsidyen İndigo banner korunarak) + en çok izlenen **30 video** (15 TR + 15 EN) canlı Google Play linkiyle güncellendi. `output/social_profile_update_kit.md` ve `output/community_posts_ready.md` (TR+EN) oluşturuldu.
- [x] **Klasman 5 — Google Play Console Atomik 14-Pazar Canlı Yükleme & Adversarial QA:**
  - `tools/play_console_deploy.py --action deploy_storefront_atomic` ile tek atomik işlemde (**Commit ID: `15611847180524179043`**) 14 dilde ASO metni + 14 yerelleştirilmiş ikon + 14 yerelleştirilmiş Feature Graphic + 84 dikey + 6 yatay (`7in`/`10in`) ekran görüntüsü canlı Google Play Console'a yüklendi ve canlı `edits().images().list` geri okumasıyla doğrulandı.
  - Tüm 5 QA paketi (`test_backend_logic.py`, `test_aso_listings.py`, `test_version_integrity.py`, `test_ecosystem_health.py`, `test_visibility_seo_funnel.py`) **%100 PASS**.

### 2026-12-12: Oyun İçi Özellik Güncellemeleri, `AMED FK`, 11 Kompakt Arma & Kaldığımız Yer Notu
- [x] **Logo Boyut Optimizasyonu (`tools/process_crest.py`):** 128 renkli şeffaf alfa korumalı PNG-8 palet sıkıştırması (`FASTOCTREE`, `compress_level=9`) eklendi; `800x800` RGBA armalar `~540 KB`'tan **`40–87 KB`** bandına indirildi (`futbol_automation/assets/crests/` ile aynalı).
- [x] **Rehber İlk İndirme Kuralı & Titreşim İyileştirmeleri (`Global.gd`, `main_menu.gd`):**
  - Rehber sürüm güncellemelerinden ayrıldı; kalıcı `tutorial_completed` bayrağıyla (mevcut oyuncular ve bulut kaydı otomatik göç ettirilerek) yalnızca oyunu ilk defa indirenlerde 1 kez açılır.
  - Ayarlardaki "Ekran Titreşimi" butonu kaldırıldı (`shake_enabled = true` sabit açık); telefon titreşimi (`trigger_vibration`) `0.42x` süre (`24–130ms`) ve `amplitude = 0.42` ile yumuşatıldı.
- [x] **Maç Sonu Ödüllü WhatsApp Paylaş Butonu (`pitch.gd`, `Global.gd`, `share_icon.svg`):**
  - `restart_btn` (`108x108`) ile aynı tasarım/boyutta `ShareRewardButton` hemen sağına, aralarında `34px` boşlukla ekranı yatay ortalayacak şekilde eklendi; altında kompakt `+500` / kalan gün (`5g` / `3d`) rozeti bulunur.
  - Doğrudan WhatsApp (`whatsapp://send?text=...`, fallback `wa.me`) üzerinden 5 dilli maç skoru + Google Play indirme linki paylaşır. Suistimal koruması: uygulama dışına çıkış + en az `5` sn bekleme dönüşü ve bulut kayıtla eşitlenen **5 günde 1 (`432000` sn) +500 jeton** ödül kilidi.
- [x] **Mağaza "Reklamsız Oyun" Ürünleri (`Global.gd`, `main_menu.gd`):**
  - Scrollsuz mağaza düzeni korunarak Elit Kulüp kartının altına kompakt `AdFreeStripCard` eklendi: **`10.000` Jeton** (onay pencereli) + **`₺39,99`** (`ad_free_unlock` IAP — 174 bölgede Elit Kulüp fiyatının ~%80'i, `x9.99` / `.x9` psikolojik yuvarlama + canlı Play Billing override).
  - `is_ad_free` ile `is_premium` ayrıldı; 5 dilde 6 yeni anahtar (`205/205` eşit anahtar) eklendi. *(Play Console'da `ad_free_unlock` tek seferlik ürününün tanımlanması gerekir.)*
- [x] **Web Liderlik Tablosuna Otomatik & Optimize Eşitleme (`Global.gd`, `pitch.gd`):**
  - `maybe_auto_sync_leaderboard()` eklendi: yalnızca favori takımın golü değiştiyse (`dirty`), eşzamanlı istek yoksa ve **3 maçta bir** veya **10 dk aralıkla** arka planda sessizce `ebstudyo.com/api/sync_score.php` ile eşitler.
- [x] **Yeni Kulüp `AMED FK` + 23 Kompakt Arma (`23 / 39` Tamamlandı) & Arşivleme:**
  - `Global.gd` içine `AMED FK` (`AMD`, `TURKEY`) eklendi; 23 arma `CLUB_BADGE_MAP` + `.import` optimizasyonuyla entegre edildi ve `.archive/new_crests_20261211/` altına arşivlendi (Türkiye, İngiltere, Almanya, İtalya ve İspanya listeleri **%100 tamamlandı**):
    - İlk 11 (`8add4b3`): `amd1`, `bay1` (yenileme), `bvb1` (yenileme), `bfk1` (v2), `kas1`, `ant1`, `riz1`, `kon1`, `goz1`, `sam1`, `avl1`.
    - Yeni 12: `tot1` (`58.6 KB`), `cry1` (`87.6 KB`), `wol1` (`28.2 KB`), `b041` (`69.9 KB`), `rbl1` (`62.7 KB`), `ata1` (`67.1 KB`), `rom1` (`51.9 KB`), `laz1` (`54.9 KB`), `sev1` (`66.7 KB`), `cel1` (`50.7 KB`), `slb1` (`94.5 KB`), `fcp1` (`69.9 KB`, `POR` → `fcp1.png` ile Portekiz bayrağı `por1.png` korundu).
  - Eski `bay1.png` & `bvb1.png` `.archive/legacy_crests_20261211/` altına arşivlendi.
- [x] **🏆 TÜM 39 TAKIM ARMA ÜRETİMİ + 7 YÜKSEK BENZERLİKLİ REMAKE %100 TAMAMLANDI (`39 / 39` — EKOSİSTEM BİLDİRİMİ, 2026-12-14):**
  - **✅ Tamamlanan Ligler (%100):** Türkiye (8/8), İngiltere (4/4), Almanya (4/4), İtalya (3/3), İspanya (2/2), Dünya Kulüpleri (5/5), Fransa Ligue 1 (5/5), ABD MLS (4/4), Suudi Pro Lig (4/4) + 7/7 Remake (`mia1`, `rma1`, `bay1`, `bvb1`, `goz1`, `kon1`, `bfk1`) + `MARSILYA v2 (om1.png)`.
  - **✅ Son 7 Kulüp (MLS & Suudi Pro Lig Tamamlama):** `lag1.png` (`59.5 KB`), `nyc1.png` (`65.6 KB`), `nyr1.png` (`50.3 KB`), `hil1.png` (`53.1 KB`), `nas1.png` (`96.0 KB`), `ahl1.png` (`45.9 KB`), `itt1.png` (`56.5 KB`).
  - **✅ Karar (4 Büyükler Korundu):** `fb1.png`, `gs1.png`, `bjk1.png`, `ts1.png` mevcut orijinal halleriyle değiştirilmeden korunuyor.
  - **📡 Ekosistem Senkronizasyonu & Bildirim:** Tüm 39 yeni/yenilenmiş arma `futbol/Global.gd` (`CLUB_BADGE_MAP`), `.archive/new_crests_20261211/` ve `futbol_automation/assets/crests/` ile %100 eşitlendi (`futbol_automation` video/kapak fabrikası, `futbol_live` v1.2.0 eşitlemesi ve `webfutbol` WASM/vitrin dağıtımları artık 39/39 tam arma havuzunu kullanabilir).

### 2026-12-13: 7 Instagram Videosu Adli Analizi, 60 Günlük Master Büyüme Seferi, Ortak Veri Merkezi (`/studio-hub/`), `eb_studio` CLI & Çoklu-Repo Sistem Yükseltmesi (%100 QA PASS)
- [x] **2 Aylık Master Hedef Yayını (`2026-12-13 -> 2027-02-13`):** `GEMINI.md`, `COUNCIL_BOARD.md`, `futbol_automation/config/goal_2month.json`, `DashDog/version_manifest.json` ve `webfutbol/api/studio_overview.php` genelinde **3 Play Store uygulaması, 30.000+ toplam indirme, YT/IG/TikTok rutin & kritik etkileşim, web otoritesi ve haftalık $100+ gelir** hedefi + Video #1 kaynaklı **Event-Driven Over Polling** & **Clean Replacement Over Fallback Bloat** mühendislik kuralları tescillendi.
- [x] **Ortak Komuta CLI & Güvenli Yedekleme (`futbol/tools/eb_studio.py` + `eb.bat`):** Tek komutla 6 repoyu denetleyen `status`, `audit`, `snapshot`, `backup` motoru kuruldu; ilk temiz yedek (`BOL GOL FUTBOL YEDEK/ecosystem_snapshots/eb_studio_snapshot_20261213_211606.zip`, `151.9 KB`, 0 sır, 0 ağır binary) alındı. `tools/godot_cli.py` atomik versiyon yükseltme ve `tests/test_ecosystem_health.py` web dizin düzeltmesi tamamlandı.
- [x] **Bol Gol Futbol Gelir & Faturalandırma Güvenliği (`Global.gd`, `main_menu.gd`):** Release build'de null-billing ile ücretsiz `ad_free`/`premium` açma açığı kapatıldı, 5 dilli faturalandırma hata anahtarları eklendi, `is_ad_free_iap_owned` ile iade iptali jetonla alımlardan izole edildi ve `_pending_ack_skus` çakışma koruması eklendi.
- [x] **DashDog Optimizasyonu (`telemonitor`):** `DashDogViewModel.kt` sonsuz `while(true)` idle polling döngüleri reaktif `collectLatest` akışına geçirildi, ölü `manualPageOverrideUntilMs` temizlendi, `LanTelemetryTransport.kt` `250ms` handshake polling'i `CompletableDeferred` ile değiştirildi; Free katman **60 Hz** açıldı, `PremiumPaywallScreen.kt` tek-çapalı `Pro Lifetime` dönüşüm tasarımına yenilendi, `BillingEntitlementManager.kt` üstel yeniden bağlanma (exponential backoff) eklendi; Gradle `:core:protocol:test :app:compileDebugKotlin` **BUILD SUCCESSFUL**.
- [x] **Video Otomasyonu & Günlük Rutin (`futbol_automation` + `bolgol-live-tiktok`):** 197+ bayat geçmiş maçın `--fixture-next`'i kilitleme sorunu tarih filtresiyle çözüldü; gerçek `goal_events`/`scorers`/`is_comeback` verileri `automation_result.json`'a bağlandı; ilk `1.8s` kinetik `hook_title` baskısı ve `18-22s` Fast-Cut kesit modu eklendi; 4-format arbitraj matrisi (`content_formats.json`), `daily_routine.py` (`3.68 GB` güvenli `.avi` temizliği + 6 günlük sosyal slot), `setup_daily_scheduler.ps1 -DryRun`, `TIKTOK_BOT_BASLAT.bat` ve `audit_live_sync.py` doğrulandı (`48/48` test PASS).
- [x] **`ebstudyo.com` Çoklu-Uygulama, GEO/SEO, Güvenlik Sertleştirme & `/studio-hub/` (`webfutbol`):**
  - Güvenlik: `.htaccess` & `.data/.htaccess` ile `/.data/`, `/docs/`, `/tools/`, `*.md`, `live_queue.json` engellendi; `live_hub.php` `pending_commands` yetki sızıntısı ve `report_match.php` `pipeline` yetkisiz yazma kapatıldı; `sync_score.php` skor anomali koruması (`0..50000`) eklendi; `robots.txt` & `.github/workflows/deploy.yml` senkronize edildi.
  - Çoklu-Uygulama & GEO: `/llms.txt`, `/llms-full.txt`, `docs/directory_brief.md`, `/oyunlar/`, `/dashdog/`, güncellenmiş 5-dilli `api/games.json`, `index.html` `FAQPage` JSON-LD, 4 devlog `Article` JSON-LD ve `tools/refresh_sitemap.py` (`51` URL, `0` kırık link) tamamlandı.
  - Ortak Veri Merkezi: `api/studio_overview.php` + `/studio-hub/index.html` (`X-Live-Secret` & `#key=` hash korumalı 2 aylık KPI takibi, tüm uygulama/canlı yayın/önbellek telemetrisi ve güvenli `ad_config.json` kontrol paneli) oluşturuldu.
- [x] **Çapraz QA Onayı (2026-12-13 — Dalga 1 & Dalga 2):**
  - **Canlı Web Yayını (`ebstudyo.com`):** `deploy.py` tamamlandı (`NON_SLOP_GUIDELINES.md` sunucudan silindi), **15/15 canlı HTTP + güvenlik kontrolü PASS** (`/oyunlar/`, `/dashdog/`, `/llms.txt`, `/studio-hub/` HTTP 200; `/.data/`, `live_queue.json`, `docs/`, yetkisiz `studio_overview.php` ve `pending_commands` engelli); `webfutbol/.well-known/assetlinks.json` içine `com.ebstudyo.dashdog` gerçek Play App Signing SHA-256 eklendi.
  - **Tek Komutlu Çoklu-Uygulama Sürüm & Yayın Motoru (`eb release` / `eb doctor` / `eb archive-builds`):** `config/ecosystem_registry.json` (`bol_gol_futbol`, `dashdog`, `_template_new_app`) + `tools/eb_release.py` (8 aşamalı atomik sürüm, web/API/LLMs/HTML-işaret/sitemap yayılımı, 5-dil Play + sosyal medya kiti, zorunlu QA kapısı, deploy/git etiketi) kuruldu ve dry-run PASS.
  - **Sıfır Kayıplı Arşivleme & Disk Temizliği:** `44` eski oyun sürümü (`2,757.02 MB / ~2.69 GB`) SHA-256 doğrulamalı olarak `BOL GOL FUTBOL YEDEK/release_archives/` + `archive_manifest.json` altına taşındı (`futbol` kök şişmesi `1331.6 MB -> 0.5 MB`, `futbol_live` `146.7 MB -> 0.0 MB`); `futbol_automation` içinde `3,678.50 MB` (`54/56` işlenmiş eski `.avi`) güvenle temizlenirken `57` final `.mp4` ve `2` işlenmemiş `.avi` korundu.
  - **Günlük Zamanlayıcı & 30 Günlük Sosyal Medya Motoru:** Windows Görev Zamanlayıcısı `\EBStudyo_Daily_Routine` (her gün `10:00` TRT, UTF-8 log `output/logs/daily_routine.log`) aktif edildi; 30 günlük / 150 slotluk çoklu platform planı (`social_playbook_30d.md`, 0 em-dash) ve `scripts/sync_release_to_social.py` üretildi.
  - **DashDog 8-Dil Play Store ASO & Gerçek App Links (CANLI YAYINDA — Edit ID: `07861310902272786135`):** Play Console `generatedapks.list` üzerinden gerçek Google Play App Signing SHA-256 (`69:36:0C:...`) çekilip `assetlinks.json` güncellendi (`verify_dashdog_release.py --strict`: 0 uyarı PASS); 8 büyük sim-racing pazarı (`en-US`, `tr-TR`, `de-DE`, `es-ES`, `pt-BR`, `fr-FR`, `it-IT`, `pl-PL`) için ASO metinleri (`aso_listings.json`) + `72` adet RGB ekran görüntüsü/grafiği üretilip **canlı Google Play Console'a yüklendi ve geri okumayla doğrulandı** (`publish_play.py` içine otomatik socket-retry/backoff eklendi).
  - [ ] **🔖 DASHDOG GÖRSEL YENİLEME NOTU:** Mevcut `72` adet DashDog Play Store görseli geçici v1 olarak yayına alındı; ilerleyen zamanda gerçek telefon/tablet kokpit çekimleri ve geliştirilmiş mağaza tasarımlarıyla **kesinlikle yenilenecek**.
  - [ ] **🔖 BEKLEYEN A-KISMI ONAYLARI (Kullanıcı İstediğinde Hatırlatılacak):**
    1. `futbol_automation`: Yeni nesil ilk 3–5 maçlık video paketi (1.8s hook + gerçek golcü + 36s YT Shorts + 18-22s Fast-Cut) üretimi.
    2. Günlük 10:00 rutinine otomatik 1–2 maç YouTube TR/EN üretip zamanlama eklenmesi.
    3. Canlı yayın eşitlemesi: `futbol_live` `v1.1.8 -> v1.2.0` güncelleme + yeni `bol_gol_live.apk`, 3 kaymış `src/live/` bot dosyası eşitlemesi ve `bolgol-live-youtube` git push.
    4. `Bol Gol Futbol v1.2.0` (Build 41) AAB + `ad_free_unlock` Play Console tanımı + `eb release` yayını ve AdMob kısıtı kalktığında `ebstudyo.com/api/ad_config.json -> ads_enabled: true`.
  - [ ] **🔖 BEKLEYEN B-KISMI (Sosyal API & Canlı Yayın Kaldığımız Yer):**
    1. **Instagram API (%95 Tamamlandı — Boşa Gitmedi):** Meta App **`EB Studyo Publisher`** (`App ID: 2595983717581194`), gizli Business Portfolio **`EB Studyo Dev`** (`1192868616650754`), Unified Login (`Config ID: 980296104964067`), Redirect URL (`https://www.ebstudyo.com/`) ve `@eb_studyo` (`17841443226748010`) **Instagram Tester kabulü** tamamlandı. Sadece `@eb_studyo`'yu `EB Studyo Dev` portföyüne bağlayıp `Generate token` -> `.env` (`INSTAGRAM_ACCESS_TOKEN`) kaydetme adımı kaldı *(alternatif: sıfır API ile `business.facebook.com -> Planner` üzerinden haftalık zamanlama)*.
    2. **Canlı Yayın Bilgileri (B-6):** Botun çalışacağı ortam (PC / VPS), oyunun çalışacağı cihaz (Telefon+OBS / PC), aktif yayın platformları + `TIKTOK_USERNAME`, yayın saatleri (7/24 vs belirli saatler). *(Not: `webfutbol/api/.live_secret` yerelde hazır.)*
    3. **Opsiyonel:** Ücretsiz `GEMINI_API_KEY` (`.env`), TikTok `video.upload` taslak API'si (ManyChat şimdilik shadowban/engagement-bait riski nedeniyle ertelendi).
    4. **Uygulama #3:** Kullanıcının aklındaki fikri paylaştığında `config/ecosystem_registry.json` üzerinden tek şablonla başlatılacak.

### 2026-12-14: Zamanlayıcı Kurtarma, 3 Fikstür Açığı Kapatma, 6-Konsept Tekrar-Engelleyici Video/Kapak Fabrikası & 7-Arketip TR/EN Topluluk Motoru (%100 QA PASS)
- [x] **Windows Görev Zamanlayıcısı Sertleştirme (`\EBStudyo_Daily_Routine` & `setup_daily_scheduler.ps1`):** `StartWhenAvailable=True`, `DisallowStartIfOnBatteries=False`, `StopIfGoingOnBatteries=False` kalıcı hale getirildi; 14 Aralık (Gün 2) rutini başarıyla çalıştırıldı (`exit_code=0`, 94 gelecek fikstür, 6 günlük sosyal slot).
- [x] **3 Fikstür Doğruluk & Mükerrer Video Açığı Kapatıldı (`shared_fixture_client.py`, `weekly_fixture_aggregator.py`, `fixture_manager.py`):**
  - Ertelenen/saati değişen maçlar `ebstudyo.com/api/fixtures.php` üzerinden yerel `fixtures.json` içinde otomatik güncelleniyor.
  - `played_matches.json` içine `espn_id` & `youtube_video_ids` kaydedilip mükerrer çekim kesin engellendi; ayrıca `output/final/*_publish_report.json` ve `.mp4` çapraz doğrulaması (`audit_fixture_integrity()`) + armasız takımlarda yanlışlıkla `gs1.png` aslan arması düşme hatası düzeltildi (`test_3month_fixtures.py`: **9/9 PASS**).
- [x] **6-Konsept Tekrar-Engelleyici Video/Kapak Motoru & EB Stüdyo Tanıtım Üreticisi (`config/video_concepts.json`, `concept_selector.py`, `video_editor.py`, `thumbnail_generator.py`, `build_studio_promo_video.py`, `analyze_video_experiments.py`):**
  - 6 konsept (`classic_36s_cinema`, `fast_cut_18s_blitz`, `golden_goal_chaos`, `tactical_prediction_poll`, `rivalry_derby_clash`, `studio_showcase_reel`) + 4 farklı kapak stili (`clash_diagonal`, `spotlight_score_teaser`, `neon_badge_minimal`, `editorial_magazine`) + arka arkaya aynı konsept/kapak/palet yasağı (`ConceptSelector`) ve `experiment_log.json` A/B izleme eklendi.
  - 3 gerçek `1080x1920 60 FPS` tanıtım videosu (`Bol Gol TR`, `DashDog EN`, `EB Stüdyo Gün 2 TR`) render edilip görsel olarak doğrulandı (`test_pipeline.py`: **8/8 PASS**, `test_dynamic_metadata.py`: **5/5 PASS**).
- [x] **7-Arketipli TR & EN Topluluk Gönderi Motoru (`community_post_manager.py`, `community_schedule.json` v3.0.0):** Hem `@EB_Studyoo` (TR) hem `@EB_Studioo` (EN) için 14 günlük (**28 benzersiz gönderi**, 0 ardışık tür/format tekrarı, canlı `ebstudyo.com/api/sync_score.php` liderlik tablosu entegreli, 0 em-dash) topluluk paketi (`output/community_posts_ready.md`) üretildi.
  - **Tüm QA Paketleri:** `.\eb.bat audit` (`5/5 PASS`), `test_visibility_seo_funnel.py` (`ALL PASS`), `futbol_automation` (`48/48 PASS`), `DashDog` Gradle & `--strict` (`PASS`), 6/6 repo `SAFE` (0 sızan sır).

### 2026-12-14 (Gece): 5 Instagram Videosu Adli Analizi, Juicy Coin Counter, 9:16 Safe-Zone, Anti-Slop Web & Domain Hijyeni + `ad_free_unlock` Tam Denetimi
- [x] **Reklamsız Oyun (`ad_free_unlock`) Play Console & Oyun İçi Denetim:** Play Console'da `ad_free_unlock` (`buy-ad-free`, `ACTIVE`, `174/174` bölge `AVAILABLE`, TR `₺39,99`, 7 dil) doğrulandı; oyun içinde (`main_menu.gd`, `Global.gd`) `is_ad_free` kullanıcılarına üst banner / house-ad sızıntısı, Mağaza sekmesi dinamik fiyat eksikliği ve hesap değişiminde state sızıntısı kapatıldı.
- [x] **Video #1 (`@nib_studios` — Juicy Godot Coin Counter) -> `futbol/main_menu.gd`:** Jeton sayaçlarına akıcı sayı yuvarlama (`tween_method` 0.42s), nazik squash-and-stretch yaylanma, beyaz parlama ve uçan `+N` fark rozeti eklendi (ekstra SFX spam'ı yapmadan tek yumuşak ses kuralına sadık kalındı).
- [x] **Video #2 (`@robertmckeaveney` — 9:16 Safe-Zone) -> `futbol_automation`:** `build_studio_promo_video.py` içine çapraz platform güvenli alan sabitleri (`SAFE_TOP=192`, `SAFE_BOTTOM=1504`, `SAFE_LEFT=70`, `SAFE_RIGHT=890`) eklendi; üst kicker, alt CTA pill ve Sahne 4 kartı IG Reels/TikTok/YT Shorts arayüz çakışma alanlarından çıkarıldı; `video_editor.py` hook genişliği `840px` ile sınırlandı.
- [x] **Video #3 (`@charles.unemployed` — 20 AI Design Slop) -> `webfutbol/index.html`:** Butonlardaki gereksiz ok SVG'leri (`ico-arrow`) temizlendi, marquee sürüm etiketi `v1.1.9 -> v1.2.0` güncellendi.
- [x] **Video #4 (`@ayoships` — Depth Overlap & Atmospheric Scene) -> `futbol/tools/generate_aso_screenshots.py`:** Portre mağaza kartlarında büyük ölçekli derinlik çerçevelemesi (`avail_h`/`dy` optimizasyonu) eklendi; DashDog v2 görsel yenileme notuna referans olarak kaydedildi.
- [x] **Video #5 (`@buildwithnico` — Domain/DNS/Sitemap Hijyeni) -> `ebstudyo.com` & `tools/eb_studio.py`:** Canlı DNS denetimi yapıldı (`SPF`, `DMARC p=none`, `google-site-verification` doğrulandı); `eb audit` içine otomatik `web/domain_indexing_hygiene` (`robots.txt` + `sitemap.xml`) kontrolü eklendi.

### 2026-12-15: Bol Gol Futbol `v1.2.0` (Build 41) Google Play Üretim Başvurusu, Optik Arma Standardizasyonu, Zero-APK Canlı Katalog & `ebstudyo.com` Resmi Lansman Yayını (%100 QA PASS)
- [x] **58 Kulüp Arması Optik Görsel Ağırlık Standardizasyonu (`futbol`, `futbol_automation`):** 54 kulüp arması `800x800` RGBA üzerinde ~`%52` optik görsel ağırlığa (yuvarlak armalar `675px`, standart kalkanlar `683–738px`, uzun kalkanlar `740px`, `%0.0–0.1` merkez sapması) eşitlendi; 4 Büyükler (`fb1`, `gs1`, `bjk1`, `ts1`) diskte korunup Godot çiziminde `Global.get_centered_badge_rect()` ile en/boy korumalı optik eşitleme eklendi; `tools/process_crest.py` kalıcı güncellendi.
- [x] **Zero-APK Canlı İçerik Kataloğu (`Global.gd`, `main_menu.gd`, `webfutbol/api/cosmetics.json` v2):** Firebase SDK şişmesi olmadan `ETag` / `304 Not Modified` destekli uzaktan skin, şapka, saf-JSON tema (`themes`) ve tembel (lazy) arma indirmeli takım (`teams`) altyapısı kuruldu.
- [x] **Google Play Üretim Başvurusu (`v1.2.0` / Build `41` — Edit ID `02907852487930963484`):** İmzalı release AAB (`bol_gol_v41_1.2.0.aab`, `87.1 MB`, indirme boyutu `36 MB`, `target_sdk=36`) `internal` + `alpha` (`completed`) ve `production` (`177 ülke + dünyanın geri kalanı`, `%100` tam kullanıma sunma) incelemesine gönderildi; AAB `BOL GOL FUTBOL YEDEK/release_archives/` altına arşivlendi.
- [x] **Canlı `ebstudyo.com` v1.2.0 Resmi Lansman Güncellemesi & Deploy (`16/16` HTTP + Güvenlik PASS):** Ana sayfadaki ölü `#beta-form` ve 3 adımlı kapalı beta kutuları kaldırılıp doğrudan Google Play üretim kartıyla değiştirildi; `index.html`, `bol-gol-futbol/`, `guncellemeler/`, `oyunlar/`, 5 dilli `i18n-home.js` (`?v=20261215a` across 48 HTML), `api/version.json` (`41 / 1.2.0`), `api/games.json` (`dashdog-icon.png`), `api/cosmetics.json` (v2), `llms*.txt` ve `sitemap.xml` (`61` URL, `0` kırık link) canlı sunucuya dağıtıldı.
- [x] **Google Play Yayında — Landing Hero Dönüşüm, 14-Dil ASO Başlık Optimizasyonu, Otomasyon Fikstür Hijyeni & Anti-Slop Lansman Görseli:**
  - `webfutbol/index.html`: Hero birincil CTA (`btn-ink` + Play Store ikonu + UTM) doğrudan **Google Play'de Ücretsiz İndir** olarak öne çıkarıldı ve canlı `ebstudyo.com`'a dağıtıldı.
  - **14 Dil Google Play ASO Başlıkları (CANLI — Edit ID `09768747947029593449`):** Tüm 14 dilde `Bol Gol <Yerel Futbol Kelimesi>: <Yüksek Hacimli Ücretsiz/Offline Anahtar Kelime>` (`<=30` karakter) standardına geçirilip Play Console'a işlendi.
  - **`futbol_automation` Eksik Giderimi:** `config/fixtures.json` içindeki `245` bayat geçmiş maç temizlendi (`90` gelecek, `0` bayat) ve `scripts/daily_routine.py` içine otomatik bayat fikstür temizleyici eklendi (`51/51` test PASS).
  - **Nano Banana Anti-Slop Lansman Görseli:** `store_assets/social/bolgol_launch_google_play_tr.jpg` (1:1 Instagram Feed + YouTube Topluluk, sıfır AI slop, mat orman-zümrüt poster estetiği) üretilip arşivlendi.








### 2026-12-16: İlk Oyunumu Yayınladım (Bölüm 1) Hikaye Video Motoru, Çoklu-Platform Yayını & Topluluk Gönderileri
- **Video Serisi Standardı (`futbol_automation/config/devlog_series_spec.json` & `scripts/build_story_devlog_video.py`):**
  - 6 sahneli (~40-45 sn), emojisiz, geometrik vektör ikonlu, ağırlıklı oyun içi 60 FPS görüntü + Nano Banana sahneleri (`assets/story_scenes/ep01_day1_desk.jpg`, `ep01_arena_backdrop.jpg`) + cümle bazlı `edge-tts` `WordBoundary` altyazı + `sidechaincompress` arka plan müzik/SFX miksajlı üretim hattı kuruldu ve test edildi.
  - İstenmeyen eski `promo_*` taslakları `output/ready_to_post/` altından temizlendi; DashDog videosu üretilmedi.
- **Üretilen ve Yayınlanan Bölüm 1 Videoları (`1080x1920 @ 60fps`):**
  - **YouTube TR (`@EB_Studyoo`):** [`İlk Oyunumu Yayınladım: 1. Gün Gerçekleri | Bol Gol Futbol #Shorts`](https://youtube.com/shorts/RMpFq997rsk) (`devlog_ep01_tr_20261216_125125.mp4`, `45.23s`, playlist: `Geliştirici Günlüğü | Build in Public` `PLZg4JkkjVY2o`)
  - **YouTube EN (`@EB_Studioo`):** [`I Published My First Mobile Game: Day 1 Reality | Bol Gol Futbol #Shorts`](https://youtube.com/shorts/kROh0GQ7lyg) (`devlog_ep01_en_20261216_125257.mp4`, `39.95s`, playlist: `Indie Game Devlog` `PLQtf9MpbJHBY`)
  - **Instagram Reels (`@eb_studyo`):** [`DhAjr1YTlS3`](https://www.instagram.com/eb_studyo/reel/DhAjr1YTlS3/) (`Original` 9:16 kadraj, emojisiz Türkçe açıklama)
  - **TikTok (`@eb_studyo`):** [`7719871871952391442`](https://www.tiktok.com/@eb_studyo/video/7719871871952391442) (CAPTCHA olmadan yüklendi; kontrol anında TikTok otomatik yükleme sonrası incelemesindeydi)
- **Çeşitlendirilmiş YouTube Topluluk Gönderileri (Dünkü Anketlerden Farklı Format):**
  - **TR (`@EB_Studyoo`) Bilgi Yarışması (Quiz):** https://www.youtube.com/post/UgkxRs_Wlc8mXKZqhAiLyIj4hcehQF4CEm2R (`278 takım` doğru cevaplı quiz)
  - **EN (`@EB_Studioo`) Metin + Bölüm 1 Önizleme Kartı:** https://www.youtube.com/post/UgkxegTb3lWGLz0TFj2xAYx4OCsrPiG-Pwxf (`https://youtube.com/shorts/kROh0GQ7lyg` + web/Play Store CTA)
- **Kayıt & QA Doğrulaması (`2026-12-16`):**
  - `output/final/devlog_ep01_publish_report.json` ve `output/experiment_log.json` tüm canlı linklerle güncellendi.
  - `python tests/test_3month_fixtures.py` (`9/9 OK`), `python tests/test_pipeline.py` (`8/8 OK`), `python tests/test_dynamic_metadata.py` (`ALL PASS`).

### 2026-12-22 - Kış Arası 4-Sütunlu İçerik Motoru, PC Özel Karşılaşmalar & Kalıcı Hatırlatmalar
- **Godot (utbol):** Global.gd (custom_fighters, ARENA_THEMES 7 arena, load_external_texture), all.gd, pitch.gd (StaticPitch + ArenaAmbientFX + FULLTIME izolasyonu) ve main_menu.gd içinde kalıcı **ÖZEL KARŞILAŞMALAR (PC)** kategorisi (custom_vs_catalog.json + historic_matches_catalog.json otomatik yükler). Tüm testler + 120 kare headless Godot %100 PASS.
- **Otomasyon (utbol_automation):** 7 canlı hata giderildi, 5-aşamalı qa_loop_runner.py kuruldu, 5 kalıcı subagent eğitildi, olgol-live-youtube eşitlendi (e343cbe), santa_raw.png Nano Banana ile yükseltildi.
- **KALICI HATIRLATMALAR (ASLA UNUTMA):**
  1. **Nano Banana Yükseltmesi:** Kapasite açıldığında grinch_raw.png, 	ea_raw.png, coffee_raw.png görsellerini Nano Banana ile üretip generate_custom_fighter_assets.py çalıştır (santa_raw.png tamamlandı).
  2. **4-5 Ocak 2027 Türkiye Süper Kupası:** TFF resmi yarı final eşleşmeleri açıklandığında config/fixtures.json kuyruğuna ekle.
  3. **Noel Baba vs Grinch Performans Kuralı:** YouTube TR (@EB_Studyoo) performansı ortalama üstü gelirse TR sürümünü Instagram (@eb_studyo) ve TikTok (@eb_studyo) hesaplarında paylaş.
  4. **Pilot 3 (İçerik Üretici Kiti - creator_tool_1):** Şimdilik paylaşılmayacak; akış ve görselleri ayrı bir oturumda yeniden tasarlanıp editlenecek.
  5. **Mobil AAB & Creator Mode:** Şu an yeni AAB yayınlanmıyor; kayıt özellikleri mobil sürüme şimdilik eklenmeyecek, ileride kullanıcıya hatırlatılacak.

### 2026-12-25: Fizik Motoru Revizyonu (75 Maçlık Simülasyon Doğrulaması), Alt Sınır Yerçekimi, -%10 Direk Sesi, Bölgeye Göre Otomatik Dil & En Üst Katman Maç Sonu UI
- [x] **Top Fizik & Alt Sınır Yerçekimi Revizyonu (`ball.gd`, `ac3bf25`):**
  - Parametre güncellemeleri: `SPEED: 7.8 -> 9.0`, `MIN_SPEED: 5.8 -> 6.3`, `GRAVITY: 0.001 -> 0.005`, `BALL_RADIUS: 56.5 -> 56.7`, `POST_ELASTICITY: 1.04 -> 1.05`.
  - Yerçekimi merkezi saha ortasından (`ARENA_CENTER`) sahanın tam alt sınırına (`ARENA_CENTER + Vector2(0, ARENA_RADIUS_LIMIT)`, `ARENA_RADIUS = 279.0`) çekildi; `reset_and_explode()` içindeki eski sabit `220.0` yarıçap da `ARENA_RADIUS_LIMIT` ile düzeltildi.
  - **75 Maçlık Headless Godot 4.6.1 Karşılaştırma (Eski 15'er vs Yeni 25'er maç):**
    - **Kısa (24s):** Eski `1.93` gol (4/15 `0-0`) -> Yeni **2.76** gol (medyan `3.0`, min `1` max `6`, **0/25 `0-0`**, +%43).
    - **Orta / Normal (36s):** Eski `2.33` gol (1/15 `0-0`) -> Yeni **3.64** gol (medyan `4.0`, min `1` max `8`, **0/25 `0-0`**, +%56).
    - **Uzun (48s):** Eski `4.27` gol (0/15 `0-0`) -> Yeni **4.16** gol (medyan `5.0`, min `1` max `7`, **0/25 `0-0`**).
- [x] **Direkten Sekme Sesi -%10 (`Global.gd`, `ac3bf25`):** `POST_HIT_SCALE = 0.828` (önceki `0.92` değerinin tam %90'ı) sabiti tanımlanıp `_update_sfx_volumes()` ve `play_post_hit()` içinde eşitlendi.
- [x] **İlk Açılışta Bölge/Cihaz Diline Göre Otomatik Dil Seçimi (`Global.gd`, `ac3bf25`):** `detect_initial_language()` eklendi (`OS.get_locale()` + `resolve_region_from_locale()` -> `TR`, `ESP`, `POR`, `ITA`, küresel varsayılan `ENG`). Sadece kayıtlı `current_lang` olmayan ilk kurulumda çalışır; oyuncunun sonradan seçtiği dil `progression.json` içinde korunur.
- [x] **Maç Sonu Butonları & Ödül Bloğu En Üst Katmana Taşındı (`pitch.gd`, `b3e795f`):** `TEKRAR`, `YENİ MAÇ`, `PAYLAŞ`, paylaşım altındaki ödül/bekleme bloğu (`share_badge_panel`) ve maç sonu jeton kartı (`post_match_reward_panel`), alt tribün (`BottomCrowdCanvasLayer`, `layer = 2`) üzerinde kalacak şekilde `PostMatchTopLayer` (`layer = 20`, `z_index = 100`) katmanına alındı.
- [x] **Devlog & Web Arşiv Kaydı & v1.2.4 (Build 45) Resmi Yayını:** Tüm veriler `DEVLOG_ARCHIVE.md` dosyasına eklendi (`test_backend_logic.py` 15/15 PASS + Godot 4.6.1 Google Play auth runtime testi 17/17 PASS). İmzalı release AAB (`bol_gol_v45_1.2.4.aab`, `87.3 MB`, SHA256 `48782f629bd3a3f17a29a8c8f538597e040b7ecb62eec8fc439e05e1ca6cabb4`) Google Play Console (`internal`, `alpha`, `production` — Edit ID `08797494540280747574`) ve `BOL GOL FUTBOL YEDEK/release_archives/` altına yüklendi; `ebstudyo.com` v1.2.4 senkronu yapıldı.

<!-- AUTOPILOT_SUMMARY_START -->
### 🤖 Otomatik Sistem Özeti (Zero-Token Autopilot - 2027-01-02T02:09:27Z)
- **Kapsam:** 7/7 Repo, 5/5 Sosyal Kanal, Web, Canlı Yayın ve Deney Motoru tarandı (**0 atlanan**).
- **Canlı Sayaçlar:** 2,320,467 izlenme | 112 indirme | AdMob: CANLI.
- **Kullanıcı Onayı Bekleyenler:** AdSense kurulumu eksik: odeme bilgilerini ekleme ve ebstudyo.com sitesini baglama islemi kullanici onayi/islem bekliyor. ; ebstudyo.com FTP deploy onayi (canli web guncellemeleri hazir oldugunda). ; Google Play uretim AAB yayini onayi (yeni surum hazir oldugunda).
- **Tam Rapor:** `output/AUTOPILOT_REPORT.md`
<!-- AUTOPILOT_SUMMARY_END -->
