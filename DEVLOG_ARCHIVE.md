# Bol Gol Futbol - Devlog & Web Arşiv Notları

> Bu dosya, YouTube/Instagram/TikTok Devlog video serisi (`futbol_automation/config/devlog_series_spec.json`) ve `ebstudyo.com/devlog/` teknik yazıları için doğrulanan geliştirme kilometre taşlarını, gerçek benchmark sayılarını ve hikaye açılarını saklar.

---

## 2026-12-25 | Fizik Motoru Revizyonu, Alt Sınır Yerçekimi, Bölgeye Göre Otomatik Dil ve Katman Düzeltmesi

**Sürüm:** `v1.2.4` (`versionCode = 45`) | **Play Console Edit ID:** `08797494540280747574` (`internal`, `alpha`, `production`)
**İlgili Commitler (`futbol`):** `ac3bf25`, `b3e795f`, `c741cd5`, `f21dfb4` + `v1.2.4` release commit
**Doğrulama:** `python tests/test_backend_logic.py` (15/15 PASS) + Godot 4.6.1 Google Play auth runtime testi (17/17 PASS) + Headless Godot 4.6.1 ile 75 maçlık yeni fizik + 45 maçlık eski fizik karşılaştırma simülasyonu.

### 1. Fizik Motoru ve Alt Sınır Yerçekimi (`ball.gd`)
- **Sorun:** Önceki fiziklerde toplar sahanın tam merkezine doğru çekiliyor (`GRAVITY = 0.001`) ve düşük hızda (`SPEED = 7.8`, `MIN_SPEED = 5.8`) kalıyordu. Bu yüzden Kısa (24s) maçların %27'si `0-0` bitiyor, Orta (36s) maçlar ortalama sadece `2.33` gol görüyordu.
- **Çözüm:**
  - `SPEED`: `7.8` -> `9.0`
  - `MIN_SPEED`: `5.8` -> `6.3`
  - `GRAVITY`: `0.001` -> `0.005`
  - `BALL_RADIUS`: `56.5` -> `56.7`
  - `POST_ELASTICITY`: `1.04` -> `1.05`
  - Yerçekimi merkezi `ARENA_CENTER` noktasından sahanın tam alt sınırına (`ARENA_CENTER + Vector2(0, ARENA_RADIUS_LIMIT)`) çekildi. Böylece topların yerçekimine bağlı hareketi görsel olarak çok daha doğal ve mantıklı hale geldi.

### 2. 75 Maçlık Simülasyon Benchmark Sonuçları (Eski vs Yeni Fizik)
Her süre için sabit 60 FPS fizik adımıyla (`test_sim.gd`) yapılan karşılaştırma:

| Maç Süresi | Eski Fizik (15 Maç Ort.) | Yeni Fizik Tur 1 (15 Maç) | Yeni Fizik Tur 2 (10 Maç) | Yeni Fizik Birleşik (25 Maç) | Medyan | Min - Max | Eski 0-0 | Yeni 0-0 |
| :--- | :---: | :---: | :---: | :---: | :---: | :---: | :---: | :---: |
| **Kısa (24s)** | 1.93 | 3.07 (46 gol) | 2.30 (23 gol) | **2.76** (69 gol) | 3.0 | 1 - 6 | 4 / 15 | **0 / 25** |
| **Orta / Normal (36s)** | 2.33 | 3.87 (58 gol) | 3.30 (33 gol) | **3.64** (91 gol) | 4.0 | 1 - 8 | 1 / 15 | **0 / 25** |
| **Uzun (48s)** | 4.27 | 4.00 (60 gol) | 4.40 (44 gol) | **4.16** (104 gol) | 5.0 | 1 - 7 | 0 / 15 | **0 / 25** |

- **Öne Çıkan Sonuç:** Yeni fizikte oynanan **75 maçın hiçbirinde `0-0` beraberlik çıkmadı** (`0/75`). Kısa maç gol ortalaması **+%43**, Orta (varsayılan) maç gol ortalaması **+%56** artarak tam ideal `3.0 - 3.8` arcade dengesine (`3.64`) oturdu.

### 3. Ses ve Arayüz Cilası (`Global.gd`, `pitch.gd`)
- **Direkten Sekme Sesi -%10:** `POST_HIT_SCALE = 0.828` (önceki `0.92` değerinden %10 düşürüldü) ile yüksek tempolu direk vuruşlarında ses yorgunluğu azaltıldı.
- **Maç Sonu UI En Üst Katman Koruması (`PostMatchTopLayer`):** Alt tribün katmanının (`BottomCrowdCanvasLayer`, `layer = 2`) maç sonu butonlarının üstüne binme ihtimali ortadan kaldırıldı. `TEKRAR`, `YENİ MAÇ`, `PAYLAŞ`, paylaşım altındaki ödül bloğu ve maç sonu jeton kartı `layer = 20`, `z_index = 100` katmanına alındı.
- **Karşılama Ekranı Hiyerarşi & Tipografi Cilası (`welcome_screen.gd`):** `Google Play ile Bağlan` butonu birincil hero CTA olarak üste taşınıp büyütüldü (`74px`, parlak zümrüt 3D yüzey + saha çizgisi + nabız animasyonu), `HEMEN OYNA` ikincil seçenek (`54px`) olarak altına alındı. Üstteki `EB STÜDYO   ebstudyo.com` alt başlığı kutudan çıkarılıp arasındaki `•` ayırıcı kaldırılarak stroke + drop shadow ile temiz tipografiye geçirildi.

### 4. Google Play Bölgesine Göre Otomatik Açılış Dili (`Global.gd`)
- **Problem:** Oyun ilk açılışta herkese varsayılan olarak Türkçe (`TR`) açılıyordu; İtalya, Brezilya, İspanya veya ABD'den indiren oyuncular ilk ekranda dil değiştirmek zorunda kalıyordu.
- **Çözüm:** `detect_initial_language()` fonksiyonu eklendi. İlk kurulumda (kayıtlı dil yoksa) cihazın dilini ve bölge kodunu (`OS.get_locale()` + `resolve_region_from_locale()`) okuyarak 5 dilden (`TR`, `ENG`, `ESP`, `POR`, `ITA`) en uygun olanıyla açılıyor. Oyuncunun manuel dil seçimi `progression.json` içinde kalıcı olarak korunuyor.

### 5. Devlog Video & Web Yazısı İçin Hazır Kanca Fikirleri
- **Devlog Shorts Kancası (TR):** "Bol Gol Futbol'da yerçekimini sahanın altına çektim ve 75 maç simüle ettim: 0-0 biten maç sayısı sıfıra indi!"
- **Devlog Shorts Kancası (EN):** "I moved gravity to the bottom of the pitch and simulated 75 matches in Bol Gol Futbol: zero 0-0 draws and +56% more goals!"
- **Web Devlog Makale Başlığı (`ebstudyo.com/devlog/`):** "75 Maçlık Simülasyonla Fizik Dengeleme ve 5 Dilde Otomatik Açılış"
