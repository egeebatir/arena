# Bol Gol Futbol — App İkonu Tasarım Tekniği & Bölgesel Yerelleştirme Rehberi

Bu rehber, **Bol Gol Futbol 2027** app ikonunun sıfır AI slop ve sıfır telif riskiyle nasıl üretildiğini ve **Google Play Özel Mağaza Girişleri (Custom Store Listings)** ile her ülkenin kendi derbisine göre nasıl çoğaltılacağını belgeler.

## 1. Üretim Tekniğimiz (2048×2048 Supersampled Kompozit)
Tüm ikonlar [generate_bolgol_app_icon.py](file:///c:/Users/egebatir/Documents/futbol/tools/generate_bolgol_app_icon.py) ile deterministik ve piksel-hassas olarak üretilir:
1. **Gerçek Oyun İçi Saha (`pitch.gd` uyumlu):** Yatay biçilmiş zümrüt çim şeritleri (`#168044` / `#1F9C54`), yatay orta saha çizgisi, santra çemberi ve projektör ışığı.
2. **Kesintisiz Kale & Arena Birleşimi:** Arena halkası tam `R` yarıçapında sürekli polyline (`width=24`) ile çizilir; düz radyal kale direkleri ve düz arka direkle `r_joint = width / 2` yarıçapında taşmasız birleşir.
3. **Atmosferik Stadyum Gecesi Dış Zemin:** Düz siyah yerine derin stadyum zümrüt-lacivert gradyanı (`#10383E → #0F1834`), yumuşak projektör ışığı ve ince mat kağıt dokusu.
4. **7 Çubuklu Gerçek Takım Diskleri (`ball.gd` uyumlu):** Oyunun kendi telifsiz yüksek çözünürlüklü armaları (`fb1.png`, `gs1.png`, `rma1.png`, `bar1.png` vb.) 7 çubuklu forma zemini, 3D disk gölgeleme, saten üst yansıma ve takım rengi parlayan dış halka ile birleştirilir.
5. **Organik Teğet Çarpışma VFX:** Yapay karikatür yıldız yerine iki diskin tam teğet temas düzleminde uzanan sıcak beyaz-altın optik parlama, çift konsantrik şok dalgası ve teğet kaçış konilerine doğru fırlayan hareket bulanıklı kıvılcımlar.
6. **Arka Plansız Konturlu `2027` Rozeti:** Oyunun kendi `Teko-Bold.ttf` fontuyla sol üst köşede 45° eğimli, kalın `#0E162E` konturlu ve neon bebek mavisi parlayan sezon yılı.

## 2. Bölgesel App İkonu Yerelleştirme (Google Play Custom Store Listings)
Google Play Console (`Büyüt → Mağaza varlığı → Özel mağaza girişleri → Ülke/bölgeye göre hedefle`) üzerinden her ülke için ayrı **512×512 PNG** ikonu yüklenebilir:

| Ülke / Bölge | Komut | Derbi Eşleşmesi |
| :--- | :--- | :--- |
| **Türkiye (TR)** *(Varsayılan)* | `python tools/generate_bolgol_app_icon.py --region TR` | Galatasaray (`gs1`) vs Fenerbahçe (`fb1`) |
| **İspanya & LATAM (ES)** | `python tools/generate_bolgol_app_icon.py --region ES` | Barcelona (`bar1`) vs Real Madrid (`rma1`) |
| **İngiltere & Global (EN)** | `python tools/generate_bolgol_app_icon.py --region EN` | Liverpool (`liv1`) vs Man City (`mc1`) |
| **İtalya (IT)** | `python tools/generate_bolgol_app_icon.py --region IT` | Milan (`mil1`) vs Inter (`int1`) |
| **Almanya (DE)** | `python tools/generate_bolgol_app_icon.py --region DE` | Bayern (`bay1`) vs Dortmund (`bvb1`) |
| **Tümü (Toplu Üretim)** | `python tools/generate_bolgol_app_icon.py --region ALL` | Tüm bölgeler tek komutla `regional/` altına üretilir |

- **A/B Testi (`--no-year`):** `2027` yazılı vs yazısız ikonları Google Play Store Listing Experiments ile 14 gün test etmek için `--no-year` bayrağı kullanılabilir.
