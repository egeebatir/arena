# Google Play Console Üretime Erişim Başvurusu (Production Access) — Kapalı Beta Test Günlüğü & Hazır Yanıt Taslağı

> **Uygulama:** Bol Gol Futbol (`com.ebstudyo.bolgol`)  
> **Süreç:** Google Play 14 Günlük Kapalı Test (Closed Testing — `internal` & `alpha`) -> **Production (Üretim)** Başvurusu **GÖNDERİLDİ (2026-12-07)**  
> **Son Güncelleme:** 2026-12-07 (v1.1.9 / Build 40 — Üretim başvurusu iletildi, Google incelemesi bekleniyor)

Bu dosya, kapalı test sürecinde gerçek testçilerden gelen tüm geri bildirimlerin ve bunlara karşılık uygulamada yapılan somut mühendislik/UI/UX geliştirmelerinin kaydını tutar. Üretim başvurusu ekranı açıldığında Google Play'in sorduğu **3 kritik açık uçlu soruya** doğrudan yapıştırılabilecek Türkçe ve İngilizce yanıt taslakları aşağıda hazır tutulmaktadır.

---

## 1. Kapalı Test Sürecinde Testçi Geri Bildirimleriyle Yapılan Değişiklikler (Kronolojik Kayıt)

### A. Takım Seçimi, Eşleşme Akışı ve Gezinme Ergonomisi
1. **Rastgele Takım Seçiminde Otomatik Lig Senkronizasyonu ve Seçili Takıma Kaydırma (`main_menu.gd`):**
   - *Testçi Geri Bildirimi:* "Rastgele" butonuna basıldığında üstte rastgele takımlar seçilmesine rağmen lig kategorisi Türkiye Ligi'nde sabit kalıyor ve aşağıdaki listede seçilen takımlar görünmüyordu.
   - *Çözüm:* Ev sahibi ve deplasman takım listeleri iki bağımsız kaydırma alanına (`home_scroll`, `away_scroll`) ayrıldı. Rastgele seçim yapıldığında her iki sütunun üstündeki lig/kategori açılır menüsü seçilen takımın gerçek ligine (`ABD Ligi`, `Milli Takımlar`, `İtalya Ligi` vb.) otomatik eşitlenecek ve liste doğrudan seçilen takıma odaklanacak şekilde güncellendi.
2. **VS Butonu ile Tek Dokunuşta Ev Sahibi / Deplasman Taraf Değiştirme (`main_menu.gd`):**
   - *Testçi Geri Bildirimi:* Seçilen iki takımın ev/deplasman yönünü değiştirmek için iki listeyi baştan seçmek gerekiyordu.
   - *Çözüm:* Ortadaki `VS` rozeti çift yönlü ok ipucuna sahip 3D dokunsal bir butona dönüştürüldü; tek dokunuşla takımları, lig filtrelerini ve arama metinlerini karşılıklı değiştirir hale getirildi.
3. **46 Milli Takım Adının 5 Dilde Yerelleştirilmesi (`Global.gd`, `main_menu.gd`, `pitch.gd`):**
   - *Testçi Geri Bildirimi:* Yabancı dil seçildiğinde milli takım adlarının Türkçe görünmesi arama ve seçim deneyimini zorlaştırıyordu.
   - *Çözüm:* 46 milli takımın tamamı 5 dilde (`TR, ENG, ESP, POR, ITA`) yerelleştirildi; kulüp adları evrensel korundu ve hem yerel hem kanonik adla arama desteği eklendi.

### B. Mağaza, Elit Kulüp Fiyatlandırma Doğruluğu & Google Play Billing
4. **Elit Kulüp Fiyat/Döviz Üst Üste Binme Hatası ve Gerçek Bölgesel Fiyat Senkronizasyonu (`Global.gd`, `main_menu.gd`, `Teko-Bold.ttf`):**
   - *Testçi Geri Bildirimi:* Mağaza ekranında Türk Lirası sembolü (`₺`) rakamın üstüne binerek fiyatın yanlış okunmasına yol açıyor ve ayrı fiyat kutusu temayla uyumsuz görünüyordu.
   - *Çözüm:*
     - `Teko-Bold.ttf` ve `Teko-SemiBold.ttf` yazı tiplerindeki `₺` (`U+20BA`) glifinin sıfır ilerleme genişliği (`advance_width: 0 -> 535`) font seviyesinde onarıldı.
     - Google Play Console üzerinde tanımlı **174 ülke/bölgenin gerçek fiyatları** (`TR: ₺49,99`, `US: $0.99`, `GB: £0.89`, `EUR: €0,89-€1,09` vb.) ve `GodotGooglePlayBilling` canlı sorgusu tam senkronize edildi; oyun içi dil değiştirildiğinde bile oyuncunun kendi Play Store bölgesindeki gerçek para birimi ve fiyat korunur hale getirildi.
     - Elit Kulüp kartı sadeleştirildi; uyumsuz ayrı fiyat kutusu kaldırılarak aktif temayla uyumlu tek parça 3D dokunsal satın alma butonu (`SATIN AL` + `₺49,99 TRY`) ve okunaklı alt bilgi yapısına geçildi.
5. **Satın Alımları Geri Yükle Durum Makinesi & Hesap Değiştirme (`main_menu.gd`, `Global.gd`):**
   - *Testçi Geri Bildirimi:* Cihaz veya Google hesabı değiştirildiğinde satın alımların ve ilerlemenin geri yüklenmesi konusunda net geri bildirim eksikti.
   - *Çözüm:* Bağlantı yeniden denemeli ve 8 saniye zaman aşımı korumalı "Satın Alımları Geri Yükle" durum makinesi ile Ayarlar menüsüne Google Play hesap yönetimi eklendi.

### C. Bulut Kayıt, İstatistik Ekranı & Oyun İçi Deneyim
6. **Google Play Games Bulut Kayıt (Snapshots API) & Misafir İlerleme Birleştirme (`Global.gd`, `snapshot.gd`):**
   - *Testçi Geri Bildirimi:* Oyunu silip yeniden yükleyen veya farklı cihazdan giren testçilerin maç geçmişi ve favori takım istatistikleri sıfırlanıyordu; ayrıca Türkçe karakter içeren kayıtlarda JSON ayrıştırma sorunu yaşanabiliyordu.
   - *Çözüm:* `GodotPlayGameServices` Snapshots UTF-8 bayt dizisi dönüşümü onarıldı; `bolgol_account_save_v1` üzerinden maç geçmişi, favori takım, jetonlar, açılan toplar/taçlar ve özel kadrolar bulutta yedeklenip misafir maçlarıyla kayıpsız birleştirilir hale getirildi.
7. **İstatistik Ekranı Boş Durum Yönlendirmesi & Vektörel İkon Standardizasyonu (`main_menu.gd`):**
   - *Testçi Geri Bildirimi:* Henüz favori takım seçmemiş yeni oyuncular İstatistikler sekmesine girdiğinde nereden favori takım seçeceklerini hemen anlayamıyordu.
   - *Çözüm:* Boş durum kartı doğrudan Takım Seçimi sekmesine bağlandı ve "Favorim Yap" butonlarına görsel odak animasyonu eklendi; tüm sistem emojileri temizlenip sade beyaz vektörel SVG ikonlarla değiştirildi.
8. **Maç İçi Penaltı Bonusu, Ödül Sesleri, Görev Dengesi ve Kulüp Armaları (`pitch.gd`, `ball.gd`, `Global.gd`):**
   - Maç heyecanını artırmak için yarı başına düşük olasılıklı 3 saniyelik dinamik *Penaltı Bonusu* (`(64' pen)` skorbord işaretiyle) eklendi.
   - Günlük görev jeton ödülleri oyuncu ilerleme hızını dengelemek adına ~%25 artırıldı; kulak yormayan yeni `reward_collect.ogg` ses efekti ve yenilenmiş 800x800 2D vektörel kulüp armaları eklendi.
   - Tablet ve farklı ekran oranlarında (16:9 - 21:9, 16:10 tablet) AdMob adaptive banner güvenli alanları ve dokunma hedefleri (`>= 48dp`) doğrulandı.

---

## 2. Google Play Console "Üretime Başvur" Formu Hazır Yanıt Taslakları

*(Not: Google Play Console genellikle her soru için ~300 karakter sınırı uygular; aşağıdaki özet paragraflar hem karakter bütçesine uygun hem de Google inceleme ekibinin aradığı somut mühendislik kanıtlarını içerir.)*

### Soru 1: Kapalı testiniz sırasında test kullanıcılarını nasıl buldunuz / dahil ettiniz?
- **TR:** Web sitemiz (`ebstudyo.com`), YouTube ve sosyal medya topluluğumuz ile futbol oyunu seven çevremiz üzerinden gönüllü Android oyuncularını davet ettik. Katılımcılar Google Grubu ve doğrudan Google Play test bağlantısı üzerinden farklı telefon ve tablet modelleriyle 14 gün boyunca testi gerçekleştirdi.
- **EN:** We recruited voluntary Android players via our official website (`ebstudyo.com`), our YouTube/social football community, and direct tester invitations. Testers enrolled via Google Groups and the Play testing opt-in link across diverse Android phones and tablets over the 14-day period.

### Soru 2: Test kullanıcılarından nasıl geri bildirim topladınız ve hangi değişiklikleri yaptınız?
- **TR:** Geri bildirimleri doğrudan mesajlaşma grubu, ekran görüntülü hata raporları ve Play Console üzerinden topladık. Bu bildirimlerle: 1) Rastgele takım seçiminde otomatik lig eşitleme ve listeyi seçili takıma kaydırma ekledik, 2) Teko fontundaki `₺` sembol çakışmasını onarıp Mağaza Elit Kulüp bölgesel fiyat/satın alım bloğunu yeniledik, 3) Google Play Games Bulut Kayıt, Satın Alımları Geri Yükle, VS taraf değiştirme, 5 dil milli takım çevirisi ve görev ödül iyileştirmelerini yayınladık.
- **EN:** We gathered feedback via tester messaging channels, screenshot bug reports, and Play Console. Based on feedback, we: 1) Added auto league-filter sync and list auto-scroll on Random Team selection, 2) Fixed `₺` glyph overlap in our font and redesigned the Elite Club regional Google Play Billing UI, 3) Implemented Play Games Cloud Save, Restore Purchases, VS side-swap, 5-language national team localization, and quest balance updates.

### Soru 3: Uygulamanızın üretime hazır olduğuna nasıl karar verdiniz?
- **TR:** Birden fazla kapalı test sürümü (v1.1.2 - v1.1.8+) boyunca bildirilen tüm UI, yerelleştirme, faturalandırma ve bulut kayıt sorunlarını çözdük. Farklı ekran boyutlarında çökme/ANR yaşanmadığını, Google Play Billing, Play Games Bulut Kayıt ve AdMob akışlarının 5 dilde sorunsuz çalıştığını doğrulayarak üretime hazır olduğuna karar verdik.
- **EN:** Across multiple closed beta releases (v1.1.2 to v1.1.8+), we resolved all reported UI, localization, billing, and cloud-save issues. After verifying zero crashes/ANRs across varied phone/tablet aspect ratios and confirming stable Google Play Billing, Play Games Cloud Save, and AdMob flows across all 5 languages, we confirmed production readiness.
