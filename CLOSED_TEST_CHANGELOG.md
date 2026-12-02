# Kapalı Test & Reklamsız Lansman Değişiklik Günlüğü (v1.1.9 — Build 40)

**Sürüm:** `v1.1.9` (`versionCode = 40`)  
**Tarih:** 2026-12-02  
**Bağlam:** AdMob 29 günlük geçici askıya alma süreci ve ilk çıkış (lansman) oyuncu deneyimi optimizasyonu.  
**Geri Dönüş Politikası:** Mevcut AdMob altyapısının tamamı kod tabanında korunmuştur. Askı süreci bitince `Global.gd` içindeki iki bayrak değiştirilerek eski reklamlı akışa tek hamlede dönülebilir.

---

## 1. Merkezi Kontrol Bayrakları (`Global.gd`)
| Bayrak | Mevcut Değer | 29 Gün Sonra (Reklamlar Açılınca) | Açıklama |
| :--- | :---: | :---: | :--- |
| `ADS_ENABLED` | `false` | `true` | Tüm AdMob başlatma, banner, geçiş (interstitial) ve ödüllü reklam (rewarded) çağrılarını kontrol eder. `false` iken AdMob SDK'sına sıfır istek gider, üst menüde mevcut `house_ad_bar` gösterilir. |
| `UNLIMITED_MATCHES_PROMO` | `true` | `false` | 1 ay süresince tüm oyunculara sınırsız maç hakkı tanır. Günlük 5 maç limiti ve 50 jetonluk maç giriş ücreti geçici olarak kaldırılır. |

---

## 2. Reklamsız Jeton Ekonomisi & UI Değişiklikleri

### A. Hediye Jeton Butonu (Mağaza)
- **Eski Sistem:** `VİDEO İZLE (+50 Jeton)` (60 sn cooldown, AdMob Rewarded).
- **Yeni Sistem (`ADS_ENABLED == false`):** `HEDİYE AL (+50 Jeton)` (5 dilde: TR, ENG, ESP, POR, ITA), **5 dakika (`300 sn`) cooldown**, **günlük sınır yok**. Cooldown süresi `user://progression.json` içine `last_free_gift_time` olarak kaydedilir.
- **Üst Jeton Bakiye Butonu (`cred_btn`):** `ADS_ENABLED == false` iken tıklandığında ödüllü reklam yerine **Şans Çarkı** ekranını açar.
- **Tutorial Metni:** Değiştirilmedi (olduğu gibi korundu).

### B. Şans Çarkı (Lucky Wheel)
- **Eski Sistem:** Günde 1 ücretsiz + 3 reklamlı çevirme (gece yarısı sıfırlanır).
- **Yeni Sistem (`ADS_ENABLED == false`):**
  - Gece yarısı sıfırlama korundu (`check_daily_reset()`).
  - Günde **1 anında ücretsiz çevirme** + ardından **30 dakikalık (`1800 sn`) cooldown** ile **3 ekstra ücretsiz çevirme** (toplam 4 ücretsiz hak/gün).
  - Cooldown zaman damgası `lucky_wheel_last_spin_time` olarak kaydedilir ve uygulama kapanıp açılsa da korunur.

### C. Sınırsız Maç Hakkı (1 Aylık Lansman Promosyonu)
- `UNLIMITED_MATCHES_PROMO = true` ile `has_match_right()` ve `consume_match_right()` tüm oyuncular için ücretsiz geçer.
- Ana menü maç hakkı rozeti 5 dilde **"SINIRSIZ MAÇ"** olarak görünür; *"Maç Hakkı Bitti"* penceresi tetiklenmez.

### D. Maç Sonu Animasyonlu Jeton Ödülü (Kalıcı Özellik)
- **Formül (`Global.award_post_match_coins`):**
  - Maç Oynama: **+5 Jeton**
  - Gol Bonusu: Maçtaki her gol için **+5 Jeton** (`(score1 + score2) * 5`)
  - Favori Takım Galibiyeti: **+10 Jeton**
- **Sunum (`pitch.gd` — `_show_post_match_coin_reward`):**
  - Bitiş düdüğünden `0.85 sn` sonra `restart_btn` üzerinde kompakt, temaya uyumlu mini kart olarak belirir (`is_automation_mode == true` iken gizlidir, YouTube Shorts kayıtlarını etkilemez).
  - Satırlar sırayla animasyonla açılır, toplam sayaç artarken prosedürel para tınısı (`Global.play_coin_tick`) ve finalde ödül toplama sesi (`Global.play_reward_collect`) çalar.

---

## 3. Mağaza Fiyat Güncellemeleri (Kalıcı)
Hem `main_menu.gd` mağaza dizisi hem de `Global.gd` (`HATS`) senkronize edildi:

| Ürün | Eski Fiyat | Değişim | Yeni Fiyat |
| :--- | :---: | :---: | :---: |
| Klasik Top (`default`) | 0 | — | **0** |
| Altın Top (`gold`) | 100 | +100 | **200** |
| Neon Top (`neon`) | 300 | +100 | **400** |
| Krom Top (`chrome`) | 400 | +100 | **500** |
| Lav Top (`lava`) | 500 | +100 | **600** |
| Buz Top (`ice`) | 500 | +100 | **600** |
| Obsidyen Top (`obsidian`) | 600 | +100 | **700** |
| Kral Tacı (`kings_crown`) | 500 | +200 | **700** |
| Kraliçe Tacı (`queens_crown`) | 500 | — | **500** |
| Futbolcu Maskesi (`player_mask`) | 1000 | +200 | **1200** |
| Viking Miğferi (`viking_helmet`) | 1250 | — | **1250** |
| Büyücü Şapkası (`magic_hat`) | 1500 | -500 | **1000** |

---

## 4. Bekleyen Adım (Faz 5 — Test Cihazı Koruması)
- Kullanıcıdan telefon + tablet AdMob test cihazı hash ID'leri alındığında `admob.tscn` (`test_device_hashed_ids`) listesine eklenecek.
