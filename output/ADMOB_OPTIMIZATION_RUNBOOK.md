# EB Stüdyo AdMob & Play Console Optimizasyon Rehberi (Runbook)

**Uygulama:** `Bol Gol Futbol: Soccer Sim` (`com.ebstudyo.bolgol`)
**AdMob Hesabı:** `accounts/pub-7323450546679743` (`pub-7323450546679743`)
**AdMob Uygulama Kimliği:** `ca-app-pub-7323450546679743~1161340980` (Android, Durum: `APPROVED`)
**Canlı Sürüm (Play Console):** Production `47 (1.2.6)` (`completed`), Alpha/Internal `46 (1.2.5)` (`completed`), 24 mağaza dili, 2 IAP (`ad_free_unlock`, `premium_unlock`)
**Veri Tabanı:** `output/ADMOB_WEEKLY_REPORT.json` (`2027-01-02T00:15:34Z`), `output/PLAY_CONSOLE_AUDIT.json` (`2027-01-01T03:29:53Z`)
**Eklenti:** `addons/AdmobPlugin` v6.0 (`cengiz-pz`), `enabled_networks = 0` (şu an aktif mediation ağı yok)
**Uzak Yapılandırma:** `webfutbol/api/ad_config.json` (`schema_version: 2`, `updated_at_utc: 2026-12-30T13:10:00Z`, `ads_enabled: true`, `max_ad_content_rating: "PG"`)

> **Önemli Not:** Bu rehber operasyonel kontrol listesidir. Uygulama kodu, `ad_config.json`, build/AAB veya FTP üzerinde otomatik değişiklik yapılmamıştır. Paneldeki adımlar ve onay gerektiren uzak yapılandırma güncellemeleri kullanıcı kontrolünde uygulanır.

---

## Mevcut Performans Özeti (Son 28 Gün: `2026-12-06` -> `2027-01-02`)

AdMob verisi `2026-12-30` itibarıyla akmaya başlamıştır (önceki 7 gün: `0` istek). Mevcut metrikler:

| Metrik | Mevcut Değer | Değerlendirme |
|---|---:|---|
| Toplam Gelir (EUR) | `0.0635 EUR` | Hesap ısınma aşamasında (3 günlük canlı veri: 30 Ara, 31 Ara, 1 Oca) |
| Toplam İstek | `398` | Günlük ortalama ~133 istek (henüz 1.000 günlük gösterim eşiğinin altında) |
| Eşleşen İstek | `241` | Match Rate `%60.55` (özellikle IT `%10.0`, IQ `%25.0`, AZ `%29.41`, HU `%41.46`, ES `%52.0` düşük) |
| Gösterim | `149` | Show Rate `%61.83` (92 eşleşen reklam gösterilmeden harcanmış) |
| Tıklama / CTR | `3` / `%2.01` | Sağlıklı başlangıç aralığı |
| Ortalama eCPM | `0.4262 EUR` | TR `0.49 EUR` (63 gösterim), US `15.15 EUR` (1 gösterim), IT `0.70 EUR` (2 gösterim) |

**Günlük Kırılım (Son 14 Gün):**
- `2026-12-30`: `211` istek, `114` eşleşen (`%54.03`), `73` gösterim (`%64.04`), `0.0269 EUR`, eCPM `0.3692 EUR`
- `2026-12-31`: `25` istek, `25` eşleşen (`%100.0`), `10` gösterim (`%40.0`), `0.0204 EUR`, eCPM `2.0355 EUR`
- `2027-01-01`: `162` istek, `102` eşleşen (`%62.96`), `66` gösterim (`%64.71`), `0.0162 EUR`, eCPM `0.2449 EUR`

---

## 1. Play Console Hedef Kitle & AdMob İçerik Derecesi (`PG` -> `T` Karar Kapısı)

Şu an üç katmanda da reklam içerik derecesi `PG` olarak ayarlıdır:
- `admob.tscn` satır 8: `max_ad_content_rating = 1` (`AdmobConfig.ContentRating` enum karşılığı: `0=G`, `1=PG`, `2=T`, `3=MA`)
- `Global.gd` satır 176: `var ad_max_content_rating: String = "PG"` (satır 4237-4242 arası uzak `ad_config.json` ile `"G"`, `"PG"` veya `"T"` değerine dinamik olarak güncellenir)
- `webfutbol/api/ad_config.json` satır 23: `"max_ad_content_rating": "PG"`

### Kontrol Adımları (Google Play Console)
1. Google Play Console'u aç ve **`Bol Gol Futbol: Maç Simülatörü` (`com.ebstudyo.bolgol`)** uygulamasını seç.
2. Sol menüden **`Politika ve programlar > Uygulama içeriği > Hedef kitle ve içerik`** (İngilizce: **`Policy and programs > App content > Target audience and content`**) yoluna git.
3. İşaretli yaş gruplarını birebir doğrula.

### Kesin Politika Karar Kapısı

| Play Console Yaş Grubu Durumu | Alınacak Karar | AdMob & Uzak Config İşlemi | Beklenen Etki |
|---|---|---|---|
| **13 yaş altı yaş grupları (5 yaş ve altı, 6-8, 9-12) İŞARETLİ DEĞİL** (yalnızca 13-15, 16-17, 18+) | **`PG` -> `T` yükseltmesi UYGUN** | 1) AdMob Console: **`Engelleme kontrolleri > Reklam içeriği derecelendirmesi`** (`Blocking controls > Ad content rating`) içinde **`T` (Genç / Teen)** seç.<br>2) Kullanıcı onayı sonrası `webfutbol/api/ad_config.json` içinde `"max_ad_content_rating": "T"` yap ve FTP ile yayınla (yeni AAB gerekmez; `Global.gd` uzaktan uygular).<br>3) İsteğe bağlı olarak bir sonraki AAB sürümünde `admob.tscn` satır 8'i `max_ad_content_rating = 2` ile senkronize et. | Daha geniş açık artırma havuzu sayesinde tahmini **`+%30` ile `+%80` eCPM artışı** potansiyeli |
| **13 yaş altı yaş gruplarından HERHANGİ BİRİ İŞARETLİ** | **`PG` KALMAK ZORUNDA** | `max_ad_content_rating` kesinlikle **`PG`** (veya gerekirse `G`) olarak bırakılır. `T` yapılması Google Play Aile Politikası (Families Policy) ve COPPA ihlali doğurur. | Politika uyumluluğu ve hesap güvenliği korunur |

> **Hatırlatma:** `ad_config.json` güncellemesi FTP deploy gerektirdiğinden açık kullanıcı onayı olmadan yapılmaz.

---

## 2. AdMob Reklam Birimi Temizliği & İsimlendirme

Projede kayıtlı 5 AdMob reklam biriminin tamamı, kod içi gerçek yerleşimleri (`admob.tscn`, `Global.gd`, `main_menu.gd`, `pitch.gd`) ve son 28 günlük performans verileri (`ADMOB_WEEKLY_REPORT.json`) aşağıdadır:

| Ad Unit ID | Mevcut AdMob Adı | Format | Gerçek Oyun İçi Yerleşim (Doğrulanmış) | 28g İstek / Eşleşen / Gösterim | Match % / Show % | 28g Gelir / eCPM | Önerilen Temiz İsim | Aksiyon |
|---|---|---|---|---:|---:|---:|---|---|
| `ca-app-pub-7323450546679743/4717442614` | `Stats bottom` | `BANNER` | **Ana Menü Üst Adaptif Banner:** `admob.tscn` (`android_real_banner_id`), `main_menu.gd` satır 1249 (`MENU_BANNER_ID`), `_ensure_menu_top_banner()` (`AdPosition.TOP`, `ADAPTIVE`, `anchor_to_safe_area = false`) ve `pitch.gd` satır 786 yalnızca fallback. İsim yanıltıcıdır (alt değil, ana menü üstü). | `207` / `98` / `95` | `%47.34` / `%96.94` | `0.0350 EUR` / `0.3682 EUR` | `Bol Gol - Menu Top Banner` | **Koru & Yeniden Adlandır** (en yüksek gelirli birim) |
| `ca-app-pub-7323450546679743/9404452927` | `Bol Gol - Stats Banner` | `BANNER` | **Maç İçi Alt Adaptif Banner:** `Global.gd` satır 139 (`MATCH_BANNER_AD_UNIT_ID`), `pitch.gd` satır 783 (`_get_match_banner_ad_unit`, `AdPosition.BOTTOM`, `ADAPTIVE`, `anchor_to_safe_area = true`). İsim yanıltıcıdır (stats ekranı değil, canlı maç altı). | `90` / `42` / `41` | `%46.67` / `%97.62` | `0.0101 EUR` / `0.2472 EUR` | `Bol Gol - Match Bottom Banner` | **Koru & Yeniden Adlandır** |
| `ca-app-pub-7323450546679743/2839044573` | `Bol Gol - Match End Interstitial` | `INTERSTITIAL` | **Maç Sonrası / Geçiş Tam Ekran:** `admob.tscn` (`android_real_interstitial_id`), `Global.gd` (`show_interstitial_ad`). `pitch.gd` satır 1024 (ikinci yarıda çıkış), satır 1667 (tekrar oyna) ve satır 1722 (sonraki derbi) noktalarında tetiklenir. `ad_config.json` kuralları: `grace=3`, `every_n=3`, `min_interval=120s`, `rewarded_shield=90s`. | `53` / `53` / `11` | `%100.0` / `%20.75` | `0.0156 EUR` / `1.4141 EUR` | `Bol Gol - Match End Interstitial` | **Koru** (en yüksek eCPM; Show Rate için preload zamanlaması izlenmeli) |
| `ca-app-pub-7323450546679743/9893418413` | `reklam token` | `REWARDED` | **Ödüllü Video (Tüm Yerleşimler):** `admob.tscn` (`android_real_rewarded_id`), `main_menu.gd` satır 2558 (`daily_login_2x`), satır 8078 (üst jeton butonu), satır 10723 (mağaza hediye butonu), satır 12525 (şans çarkı ekstra çevirme) ve `pitch.gd` satır 1872 (`pitch_rescue` maç hakkı kurtarma), satır 3439 (`post_match_3x` maç sonu ödül çarpanı). | `48` / `48` / `2` | `%100.0` / `%4.17` | `0.0028 EUR` / `1.3974 EUR` | `Bol Gol - Rewarded Video` | **Koru & Yeniden Adlandır** (Show Rate kritik: `%4.17`, agresif preload azaltılmalı) |
| `ca-app-pub-7323450546679743/3689820769` | `Bol Gol - Shop Banner` | `BANNER` | **KALDIRILDI:** Kod tabanında referansı yoktu, AdMob panelinden kalıcı olarak kaldırıldı. | `0` / `0` / `0` | `-` / `-` | `0.0000 EUR` / `-` | `(Kaldırıldı)` | **Tamamlandı (Kaldırıldı)** |
| `ca-app-pub-7323450546679743/1369666109` | `Bol Gol - App Open` | `APP_OPEN` | **Ön Plana Dönüş Açılış Reklamı:** `admob.tscn` (`android_real_app_open_id`, `auto_show_on_resume = false`), `Global.gd` (`maybe_preload_app_open_ad`, `try_show_app_open_ad_on_resume`). Kurallar: `grace=2` maç, `min_bg=45s`, `min_interval=120s`, `fullscreen_shield=90s`, `max_per_session=3`, `4h` geçerlilik kontrolü, maçta ve satın alma/link dönüşünde kapalı. | `0` / `0` / `0` (yeni) | `-` / `-` | `0.0000 EUR` / `-` | `Bol Gol - App Open` | **Oluşturuldu & Kodlandı (bir sonraki `.aab` ile aktif)** |

### AdMob Panelinde Uygulama Yolu
- **`Uygulamalar > Bol Gol Futbol: Soccer Sim > Reklam birimleri`** (`Apps > Bol Gol Futbol: Soccer Sim > Ad units`)
- Yukarıdaki 3 yeniden adlandırmayı uygula (`4717442614`, `9404452927`, `9893418413`). İsim değişikliği ID'yi değiştirmez ve çalışan uygulamayı etkilemez.
- `3689820769` (`Bol Gol - Shop Banner`) birimini seçip **`Kaldır / Arşivle`** (`Remove`) ile pasife al. (İleride ayrı bir mağaza banner ihtiyacı doğarsa yeni birim açılır.)

---

## 3. eCPM Tabanı (Floor) & Banner Yenileme Hızı

Günlük gösterim sayısı henüz `1.000` eşiğinin altında olduğundan (`2026-12-30`: `73`, `2026-12-31`: `10`, `2027-01-01`: `66`) manuel yüksek eCPM tabanı koymak doluluk oranını (`Match Rate`) daha da düşürür.

### Her 4 Aktif Birim İçin Yapılacak Panel Ayarları
1. **eCPM Tabanı (`eCPM floor`):**
   - Yol: **`Reklam birimleri > [Birim] > Gelişmiş ayarlar > eCPM tabanı`** (`Advanced settings > eCPM floor`)
   - **4 aktif birimin tamamında** (`4717442614`, `9404452927`, `2839044573`, `9893418413`) **`Google tarafından optimize edildi` (`Google optimized`) > `Tüm fiyatlar` (`All prices`)** seç.
   - Manuel eCPM tabanı veya "Yüksek taban (High floor)" **en az günlük 1.000+ gösterim** ve istikrarlı ülke dağılımı oluşana kadar kapalı tutulmalıdır.
2. **Banner Otomatik Yenileme (`Automatic refresh`):**
   - Yol: **`Reklam birimleri > [Banner Birimi] > Gelişmiş ayarlar > Otomatik yenileme`** (`Automatic refresh`)
   - Hem `4717442614` (`Bol Gol - Menu Top Banner`) hem `9404452927` (`Bol Gol - Match Bottom Banner`) için **`Google tarafından optimize edildi`** (`Google optimized`) seçili olmalıdır. (Sabit 30s gibi agresif süreler görünürlüğü ve eCPM'i bozar; sabit 120s ise gereksiz gösterim kaybettirir.)
3. **Sıklık Sınırı (`Frequency capping`):**
   - `2839044573` (`Bol Gol - Match End Interstitial`) için istemci tarafında zaten `ad_config.json` ile 3 maçta bir ve minimum `120s` ara uygulanıyor. Panelde ek bir daraltıcı sınır koyma; yalnızca koruma amaçlı "Kullanıcı başına 1 saatte max 15 gösterim" gibi geniş bir üst limit bırakılabilir.

---

## 4. UMP GDPR / EEA Gizlilik Mesajı Denetimi (IT `%10` ve ES `%52` Match Rate Düzeltmesi)

Son 28 günlük ülke verisinde (`ADMOB_WEEKLY_REPORT.json`) Avrupa Birliği (EEA) ülkelerinde dikkat çekici Match Rate farkları vardır:
- **İtalya (`IT`):** `40` istek, yalnızca `4` eşleşen (**`%10.0`** Match Rate), `2` gösterim, eCPM `0.70 EUR`
- **Macaristan (`HU`):** `41` istek, `17` eşleşen (**`%41.46`** Match Rate), `11` gösterim, eCPM `0.24 EUR`
- **İspanya (`ES`):** `50` istek, `26` eşleşen (**`%52.0`** Match Rate), `23` gösterim, eCPM `0.21 EUR`
- **Hollanda (`NL`):** `19` istek, `19` eşleşen (`%100.0` Match Rate), `16` gösterim, eCPM `0.24 EUR`

EEA/UK/İsviçre kullanıcılarında geçerli TCF v2.2 onayı alınamadığında veya mesaj yayınlı olmadığında Google ve reklam verenler isteği doldurmaz.

### AdMob Panel Kontrol Listesi
Yol: **`Gizlilik ve mesajlaşma > Avrupa yönetmelikleri`** (`Privacy & messaging > European regulations`)

- [ ] **Mesaj Durumu:** En az bir Avrupa yönetmelikleri (GDPR) mesajı **`Yayınlandı` (`Published`)** durumunda mı?
- [ ] **Bağlı Uygulama:** Mesaja **`Bol Gol Futbol: Soccer Sim` (`com.ebstudyo.bolgol`)** ekli mi?
- [ ] **Gizlilik Politikası URL'si:** `https://ebstudyo.com/` altında çalışan ve güncel gizlilik politikası sayfası bağlı mı?
- [ ] **Reklam İş Ortakları (`Ad partners`):** TCF uyumlu reklam ortakları listesi onaylı ve Google varsayılan ortakları dahil mi?
- [ ] **Buton Seçenekleri:** Kullanıcıya **`İzin ver` (`Consent`)** ve **`Seçenekleri yönet` (`Manage options`)** butonları aktif mi? (EEA kuralları ve daha yüksek onay oranı için "İzin verme" butonunun görünürlüğü/yerel yasal uyumluluğu da gözden geçirilmeli.)
- [ ] **Diller:** Uygulama kullanıcılarının yoğun olduğu TR, EN, ES, IT, DE, FR, NL, HU, PL dilleri mesaj ayarında destekleniyor mu?

### İstemci Tarafı UMP Timeout Notu (Doğrulanmış Kod Durumu)
- `Global.gd` satır 1735'te şu an UMP rıza zaman aşımı **`6.0` saniye** olarak tanımlıdır (`get_tree().create_timer(6.0, true, false, true).timeout.connect(...)`).
- Yavaş mobil ağlarda (özellikle EEA ülkelerinde UMP form indirmesi 6 saniyeyi aştığında) erken fallback yapılıp `initialize()` çağrılabilmektedir; bu da geçersiz/eksik rıza stringi nedeniyle `No fill` (düşük Match Rate) üretebilir.
- Planlanan **`8.0s` istemci tarafı timeout güncellemesi** bir sonraki kod/AAB sürümünde `Global.gd` satır 1735'te `6.0` -> `8.0` olarak uygulanmalı ve cihaz logunda `[Global] UMP consent timeout fallback` satırının düşüp düşmediği doğrulanmalıdır. (Bu denetimde koda dokunulmamıştır.)

---

## 5. Mediation / Bidding Yol Haritası (`AdmobPlugin` v6.0 Gerçek Desteği)

`addons/AdmobPlugin/model/MediationNetwork.gd` dosyası birebir incelenmiştir. Eklentinin Android Gradle entegrasyonu (`AdmobPlugin.gd` satır 69-89) **15 gerçek mediation ağını** yerleşik olarak destekler. Şu an `admob.tscn` içinde `enabled_networks` ayarlanmadığı için değer `0`dır (hiçbir mediation ağı etkin değildir) ve `addons/AdmobPlugin/android_export.cfg` dosyası mevcut değildir.

### `AdmobPlugin` İçinde Doğrudan Desteklenen 15 Ağ (`MediationNetwork.gd`)

| # | Tag (`MEDIATION_NETWORK_TAGS`) | Ağ Adı | Android Dependency (Eklenti Sürümü) | Ek Maven Deposu |
|---:|---|---|---|---|
| 1 | `applovin` | AppLovin | `com.google.ads.mediation:applovin:13.4.0.1` | Standart |
| 2 | `chartboost` | Chartboost | `com.google.ads.mediation:chartboost:9.10.0.1` | `https://cboost.jfrog.io/artifactory/chartboost-ads/` |
| 3 | `dtexchange` | DT Exchange (eski Fyber) | `com.google.ads.mediation:fyber:8.4.0.0` | Standart |
| 4 | `imobile` | i-mobile | `com.google.ads.mediation:imobile:2.3.2.1` | `https://imobile.github.io/adnw-sdk-android` |
| 5 | `inmobi` | InMobi | `com.google.ads.mediation:inmobi:10.8.8.1` | Standart |
| 6 | `ironsource` | ironSource | `com.google.ads.mediation:ironsource:9.0.0.1` | Standart |
| 7 | `liftoff` | Liftoff Monetize (eski Vungle) | `com.google.ads.mediation:vungle:7.6.0.0` | Standart |
| 8 | `line` | LINE Ads Network | `com.google.ads.mediation:line:2.9.20250924.1` | Standart |
| 9 | `maio` | maio | `com.google.ads.mediation:maio:2.0.6.0` | `https://imobile-maio.github.io/maven` |
| 10 | `meta` | Meta Audience Network (eski Facebook) | `com.google.ads.mediation:facebook:6.20.0.2` | Standart |
| 11 | `mintegral` | Mintegral | `com.google.ads.mediation:mintegral:16.9.91.2` | `https://dl-maven-android.mintegral.com/repository/mbridge_android_sdk_oversea` |
| 12 | `moloco` | Moloco | `com.google.ads.mediation:moloco:4.2.0.0` | Standart |
| 13 | `mytarget` | myTarget | `com.google.ads.mediation:mytarget:5.27.3.0` | Standart |
| 14 | `pangle` | Pangle | `com.google.ads.mediation:pangle:7.6.0.5.0` | `https://artifact.bytedance.com/repository/pangle/` |
| 15 | `unity` | Unity Ads | `com.unity3d.ads:unity-ads:4.16.2`, `com.google.ads.mediation:unity:4.16.3.0` | Standart |

### Faz 1 (Şimdi: `< 1.000` Günlük Gösterim)
Şu an mediation SDK eklemek APK/AAB boyutunu, ANR riskini ve gizlilik/Data Safety bakım yükünü gereksiz yere artırır; ayrıca düşük hacimde bidding ağları anlamlı rekabet üretmez. Öncelikler:
1. **Show Rate düzeltmesi (`%61.83` -> `%80+`):** Özellikle `reklam token` (`%4.17`, 2/48) ve `Bol Gol - Match End Interstitial` (`%20.75`, 11/53) için gereksiz ön yükleme (preload) çağrılarını yalnızca ilgili ekran/hazırlık aşamasına daraltmak.
2. **`app-ads.txt` doğrulaması:** Bölüm 6'daki canlı doğrulamanın AdMob panelinde yeşil (`Authorized`) görünmesi.
3. **Hesap ısınma süreci:** `2026-12-30`'da açılan canlı trafiğin ilk 2-4 haftasında doğal öğrenme penceresine müdahale etmeden (`All prices` floor ile) veri toplamak.
4. **UMP GDPR kontrolü:** Bölüm 4'teki Avrupa yönetmelikleri denetimi ve planlanan `6.0s` -> `8.0s` client-side UMP timeout güncellemesi.
5. **İsteğe bağlı `PG` -> `T` kararı:** Play Console yaş grupları 13+ ise Bölüm 1'deki karar kapısını uygulamak.

### Faz 2 (`1.000+` Günlük Gösterim Eşiği Aşıldığında)
Günlük gösterim istikrarlı şekilde `1.000+` üzerine çıktığında Bidding / Mediation devreye alınır:
1. **Öncelikli Bidding Seti (İlk 3-4 Ağ):**
   - `unity` (Unity Ads: oyun kategorisinde güçlü Rewarded/Interstitial doluluğu)
   - `applovin` (AppLovin: yüksek Tier-1 eCPM rekabeti)
   - `meta` (Meta Audience Network: TR ve Global güçlü banner/interstitial talebi)
   - `liftoff` (Liftoff Monetize / eski Vungle: Rewarded video desteği)
   - *(Opsiyonel ikinci dalga: `mintegral`, `pangle`, `inmobi`, `ironsource`)*
2. **Teknik Kurulum:**
   - İlgili ağların geliştirici panellerinde `com.ebstudyo.bolgol` uygulamasını oluştur ve Bidding Placement ID'lerini al.
   - AdMob Console > **`Aracılık > Aracılık grupları`** (`Mediation > Mediation groups`) altında format bazlı (`Banner`, `Interstitial`, `Rewarded`) bidding grupları oluştur.
   - `admob.tscn` (veya `addons/AdmobPlugin/android_export.cfg`) içinde `enabled_networks` bayrağını yalnızca seçilen ağlarla güncelle (`AdmobPlugin.gd` Gradle bağımlılıklarını ve özel Maven depolarını otomatik ekler).
   - **Kritik Gereklilik (`app-ads.txt`):** Her yeni mediation ağı eklendiğinde, o ağın verdiği `app-ads.txt` satırları `webfutbol/app-ads.txt` dosyasına eksiksiz eklenmeli ve Play Console **Veri Güvenliği (Data Safety)** ile **AdMob UMP Reklam Ortakları** listesi güncellenmelidir.

---

## 6. `app-ads.txt` Doğrulama Kontrolü

- **Yerel Dosya:** `c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol\app-ads.txt`
- **Doğrulanan Mevcut İçerik (tek satır):**
  ```text
  google.com, pub-7323450546679743, DIRECT, f08c47fec0942fa0
  ```
- **Yayıncı Kimliği Uyumu:** `pub-7323450546679743` değeri `ADMOB_WEEKLY_REPORT.json` (`accounts/pub-7323450546679743`) ile birebir eşleşiyor.
- **Canlı URL:** `https://ebstudyo.com/app-ads.txt` (Play Console `contactWebsite` değeri: `https://ebstudyo.com/` ile kök alan adı uyumlu).

### AdMob Panel Doğrulama Adımları
1. AdMob Console'da **`Uygulamalar > Tüm uygulamalar > app-ads.txt`** (`Apps > View all apps > app-ads.txt`) sekmesini aç.
2. `Bol Gol Futbol: Soccer Sim` satırındaki durumu kontrol et:
   - **Beklenen:** Yeşil onay (`app-ads.txt dosyası bulundu ve doğrulandı` / `Authorized`).
   - **Hata/Bulunamadı ise:** Tarayıcıdan `https://ebstudyo.com/app-ads.txt` adresinin HTTP `200 OK`, `text/plain` ve yönlendirmesiz (veya geçerli tek yönlendirme ile) tam olarak yukarıdaki satırı döndürdüğünü kontrol et. Yeni taramalar 24-48 saat sürebilir; değişiklik yoksa paneldeki **"Güncellemeleri kontrol et"** (`Check for updates`) butonuna bas.

---

## 7. Öncesi / Sonrası Hedef KPI Tablosu & Haftalık Takip Döngüsü

Aşağıdaki hedefler mevcut 28 günlük temel ölçüm (`2027-01-02`) ile Faz 1 optimizasyonlarının ardından izlenecek 4 haftalık gerçekçi hedefleri ve Faz 2 ölçek eşiğini gösterir:

| KPI | Mevcut (2027-01-02) | Faz 1 Hedefi (4 Hafta) | Faz 2 Eşiği (Mediation Tetikleyici) | Ana Kaldıraç |
|---|---:|---:|---:|---|
| Günlük Gösterim | `~50 / gün` (`149` / 3 gün) | `250 - 500 / gün` | **`1.000+ / gün`** | Organik Shorts/Reels/TikTok + 24 dil ASO |
| Genel Match Rate | `%60.55` (`241/398`) | **`%80+`** | `%85+` | `All prices` floor + UMP GDPR düzeltmesi + `app-ads.txt` |
| İtalya (`IT`) Match Rate | **`%10.0`** (`4/40`) | **`%65+`** | `%80+` | Avrupa yönetmelikleri mesajı + 8s UMP timeout |
| İspanya (`ES`) Match Rate | **`%52.0`** (`26/50`) | **`%75+`** | `%85+` | Avrupa yönetmelikleri mesajı + 8s UMP timeout |
| Genel Show Rate | `%61.83` (`149/241`) | **`%80+`** | `%85+` | Banner koruma + Interstitial/Rewarded preload daraltma |
| Interstitial Show Rate (`2839044573`) | **`%20.75`** (`11/53`) | **`%55 - %70`** | `%70+` | Yalnızca grace/cadence yaklaştığında preload |
| Rewarded Show Rate (`9893418413`) | **`%4.17`** (`2/48`) | **`%35 - %60`** | `%50+` | Başlangıçta otomatik preload yerine bağlamsal preload |
| Ortalama eCPM (EUR) | `0.4262 EUR` | `0.55 - 0.85 EUR` | `0.85 - 1.50+ EUR` | `PG` -> `T` kararı (13+ ise) + EN/US payı + Bidding |
| Haftalık Gelir (EUR) | `0.0635 EUR` | `1.00 - 3.00 EUR` | `$100+/hafta` Master Goal yolu | Gösterim hacmi + eCPM çarpanı + IAP (`ad_free_unlock`, `premium_unlock`) |
| Pasif Reklam Birimi Sayısı | `1` (`3689820769`) | **`0`** | `0` | `Bol Gol - Shop Banner` arşivleme |

### Haftalık Pazar `20:00` (`Europe/Rome`) Takip Döngüsü
Her Pazar `20:00` (`Europe/Rome`) rutininde aşağıdaki 5 adım sırasıyla kontrol edilir:

1. **Rapor Yenileme:** `output/ADMOB_WEEKLY_REPORT.json` ve `output/ADMOB_WEEKLY_REPORT.md` verilerini taze çek; son 7 gün vs önceki 7 gün (WoW) gelir, gösterim ve eCPM değişimini karşılaştır.
2. **Ülke & Match Rate Alarmı:** `>= 20` istek alan ülkelerde Match Rate `< %50` ise (şu an `IT`, `HU`) UMP onay oranını ve AdMob `Gizlilik ve mesajlaşma` raporunu kontrol et.
3. **Show Rate Alarmı:** Herhangi bir Interstitial veya Rewarded biriminde Show Rate `< %40` ise istemci preload tetik noktalarını incele.
4. **`app-ads.txt` & Politika Kontrolü:** AdMob **`Politika merkezi`** (`Policy center`) altında yeni kısıtlama/ihlale ve `app-ads.txt` yetkilendirme durumuna bak.
5. **Faz 2 Eşik Kontrolü:** Son 7 günün günlük ortalama gösterimi `>= 1.000` seviyesine ulaşıp 7 gün üst üste korunduğunda Faz 2 Mediation (`unity`, `applovin`, `meta`, `liftoff`) kurulum kararını kullanıcı onayına sun.
