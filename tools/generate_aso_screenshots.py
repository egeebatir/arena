"""
Studio-Grade Google Play Promotional Screenshot Generator (EB Stüdyo - Bol Gol Futbol)

Outputs:
  1. 96 Portrait Screenshots (1080x1920, 24-bit RGB PNG, zero alpha) across ALL 16 Google Play locales:
     tr-TR, en-US, en-GB, en-IN, es-ES, es-419, pt-BR, pt-PT, it-IT, de-DE, fr-FR, id, ar, nl-NL, ru-RU, uz
     -> store_assets/screenshots_captioned/<locale>/
  2. 24 Landscape Featuring Screenshots (1920x1080, 24-bit RGB PNG, zero alpha):
     tr-TR, en-US, id, pt-BR, es-419, ru-RU, uz, en-IN (3 slots each)
     -> store_assets/screenshots_landscape/<locale>/
  3. Clean Refreshed Web Gallery Captures (store-screen-1..4.jpg + responsive .webp)
     -> webfutbol/assets/

Design Architecture (Anti-Slop, Broadcast Sports Craft):
  - Rich #10383E -> #0F1834 stadium night floodlight gradient matching the official Bol Gol icon.
  - Panoramic angled pitch chalk arcs flowing continuously across Slides 1 -> 2 -> 3.
  - Varied RHYTHM 3 device framing (gentle energetic tilts on hero slides, crisp elevated bezel-less
    frames with metallic rim + emerald/gold stadium accents, zero boring flat black boxes).
  - Clean raw screens: crops top 126px debug 'ELITE CLUB MEMBER' strip on menu captures, and replaces
    global Slot 5 shop debug screen with live Ice Obsidian match action (06_match_bjk_ts_ice.png).
  - Native Headless Edge / DirectWrite HarfBuzz RTL rendering for Arabic ('ar').

Usage:
    python tools/generate_aso_screenshots.py
"""
import math
import os
import sys
import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont

ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "tools"))

from rtl_text_renderer import render_rtl_text_block, render_script_text_block

COMPLEX_SCRIPT_LOCALES = {"ar", "hi-IN", "th", "ja-JP", "ko-KR", "vi", "az-AZ", "pl-PL"}

RAW_DIR = os.path.join(ROOT, "store_assets", "screenshots")
OUT_PORTRAIT_DIR = os.path.join(ROOT, "store_assets", "screenshots_captioned")
OUT_LANDSCAPE_DIR = os.path.join(ROOT, "store_assets", "screenshots_landscape")
EB_HORIZ_LOGO = os.path.join(ROOT, "store_assets", "brand", "eb_studyo", "master", "eb_studyo_horizontal_transparent.png")
WEBFUTBOL_ASSETS = r"c:\Users\egebatir\Documents\Bol Gol Futbol\webfutbol\assets"

CANVAS_W = 1080
CANVAS_H = 1920

LAND_W = 1920
LAND_H = 1080

TEXT_CREAM = (245, 243, 234)   # #F5F3EA (high contrast on #0F1834 / #10383E)
TEXT_BABY_BLUE = (188, 226, 255)  # #BCE2FF (EB Stüdyo / Bol Gol 2027 signature)
TEXT_GOLD = (247, 195, 95)     # #F7C35F (Matchday Gold accent)
TEXT_EMERALD = (74, 222, 128)  # #4ADE80 (Pitch Emerald accent)

FONT_HEADLINE_CANDIDATES = [
    os.path.join(ROOT, "Teko-Bold.ttf"),
    r"C:\Windows\Fonts\segoeuib.ttf",
    r"C:\Windows\Fonts\arialbd.ttf",
]
FONT_HEADLINE_CYRILLIC_CANDIDATES = [
    r"C:\Windows\Fonts\impact.ttf",
    r"C:\Windows\Fonts\segoeuib.ttf",
    r"C:\Windows\Fonts\arialbd.ttf",
]
FONT_SUB_CANDIDATES = [
    r"C:\Windows\Fonts\segoeuib.ttf",
    r"C:\Windows\Fonts\arialbd.ttf",
    os.path.join(ROOT, "Teko-SemiBold.ttf"),
]

# Menu screenshots contain a 126px top VIP/debug bar that we cleanly trim off
MENU_CROP_FILES = {"01_home_match_setup.png", "02_stats_career.png", "04_lucky_wheel.png"}

# Slot definitions: (raw_folder, raw_filename, out_slug, tilt_deg, accent_rgb, panoramic_idx)
SLOTS_TR = [
    ("tr-TR", "05_match_fb_gs_obsidian.png", "01_live_derby_physics.png", -2.2, (74, 222, 128), 0),
    ("tr-TR", "07_match_psg_rma_lava.png", "02_european_giants.png", 2.0, (247, 195, 95), 1),
    ("tr-TR", "01_home_match_setup.png", "03_232_teams_8_leagues.png", 0.0, (188, 226, 255), 2),
    ("tr-TR", "06_match_bjk_ts_ice.png", "04_dynamic_match_events.png", -1.8, (120, 220, 255), None),
    ("tr-TR", "02_stats_career.png", "05_career_and_leaderboard.png", 0.0, (247, 195, 95), None),
    ("tr-TR", "04_lucky_wheel.png", "06_daily_rewards_skins.png", 1.6, (74, 222, 128), None),
]

# Global slots: ZERO debug shop screen! Slot 5 showcases crisp Ice Obsidian live arena & custom ball trails!
SLOTS_GLOBAL = [
    ("en-IN", "07_match_psg_rma_lava.png", "01_live_match_physics.png", -2.2, (247, 195, 95), 0),
    ("en-IN", "01_home_match_setup.png", "02_232_teams_8_leagues.png", 2.0, (74, 222, 128), 1),
    ("en-IN", "05_match_fb_gs_obsidian.png", "03_intense_derby_sim.png", 0.0, (188, 226, 255), 2),
    ("en-IN", "02_stats_career.png", "04_career_and_leaderboard.png", -1.8, (247, 195, 95), None),
    ("en-IN", "06_match_bjk_ts_ice.png", "05_custom_arenas_skins.png", 0.0, (120, 220, 255), None),
    ("en-IN", "04_lucky_wheel.png", "06_daily_wheel_offline.png", 1.6, (74, 222, 128), None),
]

# All 16 Google Play Store Locales (Short, punchy, thumbnail-legible 2-line headlines + high-contrast sublines)
CAPTIONS = {
    "tr-TR": [
        ("GERÇEK 2D\nFİZİK MOTORU", "36 saniyede bol gollü derbi simülasyonları"),
        ("AVRUPA VE\nDÜNYA DEVLERİ", "Şampiyonlar sahnesi cebinde, internetsiz oyna"),
        ("232 TAKIM VE\n46 MİLLİ TAKIM", "8 dünya liginden istediğin eşleşmeyi kur"),
        ("PENALTI BONUSU\nVE KARTLAR", "Son dakika geri dönüşleri ve dinamik uzatmalar"),
        ("KÜRESEL LİDERLİK\nTABLOSU", "Kaptanını seç, gollerini ebstudyo.com'a taşı"),
        ("ÖZEL TOPLAR VE\nŞANS ÇARKI", "Obsidyen, Lav, Buz arenaları ve günlük görevler"),
    ],
    "en-US": [
        ("REAL 2D PHYSICS\nSOCCER ARENA", "Unscripted 36-second circular arena matches"),
        ("232 CLUBS &\n46 NATIONS", "Build any dream matchup across 8 world leagues"),
        ("HIGH-SCORING\nDERBY CLASHES", "Cards, rotating goals & 3s Penalty Bonus"),
        ("GLOBAL CLUB\nLEADERBOARD", "Name your captain & sync goals at ebstudyo.com"),
        ("CUSTOM ARENAS\n& BALL SKINS", "Unlock Lava, Ice, Neon & Obsidian stadium themes"),
        ("PLAY OFFLINE\nANYTIME", "Daily quests, Lucky Wheel & zero Wi-Fi needed"),
    ],
    "en-GB": [
        ("REAL 2D PHYSICS\nFOOTBALL ARENA", "Unscripted 36-second circular pitch matches"),
        ("232 CLUBS &\n46 NATIONS", "Create any fixture across 8 world leagues"),
        ("FAST-PACED\nDERBY DRAMA", "Cards, rotating goals & 3s Penalty Bonus"),
        ("GLOBAL CLUB\nLEADERBOARD", "Name your captain & sync goals at ebstudyo.com"),
        ("CUSTOM ARENAS\n& BALL SKINS", "Unlock Lava, Ice, Neon & Obsidian pitch designs"),
        ("PLAY OFFLINE\nANYTIME", "Daily quests, Lucky Wheel & zero data needed"),
    ],
    "en-IN": [
        ("REAL 2D PHYSICS\nFOOTBALL SIM", "Fast 36-second circular arena match simulator"),
        ("232 CLUBS &\n46 NATIONS", "Play dream fixtures across 8 world leagues"),
        ("UNPREDICTABLE\nDERBY GOALS", "Cards, rotating goals & 3s Penalty Bonus"),
        ("GLOBAL FAN\nLEADERBOARD", "Set your captain & sync goals at ebstudyo.com"),
        ("EPIC STADIUM\nTHEMES & SKINS", "Collect Lava, Ice, Gold & Obsidian match arenas"),
        ("100% OFFLINE\nREADY TO PLAY", "Lightweight build with Daily Quests & Wheel"),
    ],
    "es-ES": [
        ("FÍSICA 2D EN\nTIEMPO REAL", "Partidos verticales de 36 s llenos de goles"),
        ("232 CLUBES Y\n46 SELECCIONES", "Crea cualquier clásico en 8 ligas mundiales"),
        ("REMONTADAS Y\nBONO PENALTI", "Tarjetas, tiempo añadido y porterías móviles"),
        ("RANKING MUNDIAL\nDE CLUBES", "Elige capitán y suma goles en ebstudyo.com"),
        ("ESTADIOS Y\nBALONES ÚNICOS", "Desbloquea arenas Lava, Hielo, Neón y Obsidiana"),
        ("JUEGA OFFLINE\nSIN DATOS", "Misiones diarias y Ruleta sin conexión"),
    ],
    "es-419": [
        ("FÍSICA 2D EN\nTIEMPO REAL", "Partidos rápidos de 36 s llenos de goles"),
        ("232 CLUBES Y\n46 SELECCIONES", "Arma cualquier clásico en 8 ligas del mundo"),
        ("REMONTADAS Y\nBONO DE PENAL", "Tarjetas, alargue dinámico y arcos móviles"),
        ("RANKING MUNDIAL\nDE HINCHADAS", "Pon tu nombre de capitán en ebstudyo.com"),
        ("ARENAS Y BALONES\nESPECIALES", "Consigue estilos Lava, Hielo, Oro y Obsidiana"),
        ("JUEGA OFFLINE\nSIN INTERNET", "Partidas al instante con una sola mano"),
    ],
    "pt-BR": [
        ("FÍSICA 2D EM\nTEMPO REAL", "Partidas rápidas de 36s cheias de gols"),
        ("232 CLUBES E\n46 SELEÇÕES", "Simule qualquer clássico em 8 ligas mundiais"),
        ("VIRADAS E BÔNUS\nDE PÊNALTI", "Cartões, acréscimos e gols em movimento"),
        ("RANKING MUNDIAL\nDE TORCIDAS", "Seja o capitão e some gols em ebstudyo.com"),
        ("ARENAS E BOLAS\nESPECIAIS", "Desbloqueie temas Lava, Gelo, Neon e Obsidiana"),
        ("JOGUE OFFLINE\nSEM INTERNET", "Missões diárias e Roleta em qualquer lugar"),
    ],
    "pt-PT": [
        ("FÍSICA 2D EM\nTEMPO REAL", "Desafios rápidos de 36s repletos de golos"),
        ("232 CLUBES E\n46 SELEÇÕES", "Cria qualquer dérbi em 8 ligas mundiais"),
        ("REVIRAVOLTAS E\nBÓNUS PENÁLTI", "Cartões, compensação e balizas giratórias"),
        ("RANKING MUNDIAL\nDE CLUBES", "Escolhe o capitão e soma golos em ebstudyo.com"),
        ("ARENAS E BOLAS\nEXCLUSIVAS", "Desbloqueia Lava, Gelo, Néon e Obsidiana"),
        ("JOGA OFFLINE\nEM QUALQUER LUGAR", "Missões diárias e Roda da Sorte sem Wi-Fi"),
    ],
    "it-IT": [
        ("FISICA 2D IN\nTEMPO REALE", "Sfide verticali da 36 secondi ricche di gol"),
        ("232 CLUB E\n46 NAZIONALI", "Crea qualsiasi derby in 8 campionati mondiali"),
        ("RIMONTE E\nBONUS RIGORE", "Cartellini, recupero dinamico e porte mobili"),
        ("CLASSIFICA\nMONDIALE CLUB", "Scegli il capitano e scala ebstudyo.com"),
        ("ARENE E PALLONI\nSPECIALI", "Sblocca stadi Lava, Ghiaccio, Neon e Ossidiana"),
        ("GIOCA OFFLINE\nOVUNQUE", "Missioni giornaliere e Ruota senza rete dati"),
    ],
    "de-DE": [
        ("ECHTE 2D-PHYSIK\nFUSSBALL-ARENA", "Spannende 36-Sekunden-Spiele voller Tore"),
        ("232 KLUBS &\n46 NATIONEN", "Erstelle jedes Derby aus 8 Weltligen"),
        ("PACKENDE\nDERBY-DRAMATIK", "Karten, Nachspielzeit & Elfmeter-Bonus"),
        ("WELTWEITE\nKLUB-RANGLISTE", "Wähle deinen Kapitän auf ebstudyo.com"),
        ("STADION-THEMEN\n& BALL-SKINS", "Lava, Eis, Neon & Obsidian freischalten"),
        ("100% OFFLINE\nSPIELBAR", "Tägliche Quests & Glücksrad ohne WLAN"),
    ],
    "fr-FR": [
        ("PHYSIQUE 2D EN\nTEMPS RÉEL", "Matchs rapides de 36 s remplis de buts"),
        ("232 CLUBS ET\n46 NATIONS", "Crée tous les derbys dans 8 ligues mondiales"),
        ("REMONTADAS ET\nBONUS PENALTY", "Cartons, arrêts de jeu et buts rotatifs"),
        ("CLASSEMENT\nMONDIAL CLUBS", "Choisis ton capitaine sur ebstudyo.com"),
        ("ARÈNES ET BALLONS\nUNIQUES", "Débloque Lave, Glace, Néon et Obsidienne"),
        ("JOUE HORS LIGNE\nPARTOUT", "Missions quotidiennes et Roue sans Wi-Fi"),
    ],
    "id": [
        ("FISIKA 2D NYATA\nARENA SEPAK BOLA", "Laga cepat 36 detik penuh gol tak terduga"),
        ("232 KLUB &\n46 TIMNAS DUNIA", "Buat laga impian dari 8 liga top dunia"),
        ("DRAMA DERBY &\nBONUS PENALTI", "Kartu, perpanjangan waktu & gawang berputar"),
        ("PAPAN PERINGKAT\nKLUB GLOBAL", "Pilih kapten & kumpulkan gol di ebstudyo.com"),
        ("TEMA ARENA &\nSKIN BOLA KEREN", "Buka arena Lava, Es, Neon & Obsidian"),
        ("MAIN OFFLINE\nKAPAN SAJA", "Misi harian & Roda Keberuntungan tanpa kuota"),
    ],
    "ar": [
        ("فيزياء 2D حقيقية\nساحة كرة القدم", "مباريات سريعة في 36 ثانية مليئة بالأهداف"),
        ("232 نادياً\nو46 منتخباً", "اصنع أي ديربي عبر 8 دوريات عالمية"),
        ("إثارة الديربي\nوركلات الجزاء", "بطاقات ووقت إضافي وأهداف دوارة حماسية"),
        ("ترتيب الأندية\nالعالمي المباشر", "اختر قائدك وارفع أهدافك على ebstudyo.com"),
        ("ملاعب وأشكال\nكرات مخصصة", "افتح تصاميم الحمم والجليد والنيون والأوبسيديان"),
        ("العب بدون إنترنت\nفي أي وقت", "مهام يومية وعجلة الحظ بدون الحاجة للواي فاي"),
    ],
    "nl-NL": [
        ("ECHTE 2D-FYSICA\nVOETBALARENA", "Snelle wedstrijden van 36s vol doelpunten"),
        ("232 CLUBS &\n46 LANDENTEAMS", "Speel elke derby uit 8 wereldcompetities"),
        ("SPANNING, KAARTEN\n& PENALTYBONUS", "Blessuretijd, comebacks & draaiend doel"),
        ("WERELDWIJDE\nCLUBRANGLIJST", "Kies je aanvoerder en scoor op ebstudyo.com"),
        ("UNIEKE ARENA'S\n& BAL-SKINS", "Ontgrendel Lava, IJs, Neon & Obsidiaan"),
        ("ALTIJD OFFLINE\nTE SPELEN", "Dagelijkse missies & Rad zonder wifi"),
    ],
    "ru-RU": [
        ("РЕАЛЬНАЯ 2D\nФИЗИКА ФУТБОЛА", "Быстрые 36-секундные матчи с морем голов"),
        ("232 КЛУБА И\n46 СБОРНЫХ", "Создай любое дерби из 8 мировых лиг"),
        ("КАМБЭКИ И\nБОНУС ПЕНАЛЬТИ", "Карточки, добавленное время и крутящиеся ворота"),
        ("МИРОВОЙ РЕЙТИНГ\nКЛУБОВ", "Выбери капитана и забей за клуб на ebstudyo.com"),
        ("УНИКАЛЬНЫЕ\nАРЕНЫ И МЯЧИ", "Открой стили Лава, Лёд, Неон и Обсидиан"),
        ("ИГРАЙ ОФЛАЙН\nБЕЗ ИНТЕРНЕТА", "Ежедневные квесты и Колесо удачи без Wi-Fi"),
    ],
    "uz": [
        ("HAQIQIY 2D\nFIZIKA ARENASI", "36 soniyada gollarga boy tezkor o'yinlar"),
        ("232 KLUB VA\n46 TERMA JAMOA", "8 ta jahon ligasidan istalgan derbini tuzing"),
        ("KESKIN DERBI VA\nPENALTI BONUSI", "Kartochkalar, qo'shimcha vaqt va aylanuvchi darvoza"),
        ("JAHON KLUBLAR\nREYTINGI", "Sardor tanlang va ebstudyo.com da gol qo'shing"),
        ("MAXSUS ARENA\nVA TO'P SKINLARI", "Lava, Muz, Neon va Obsidian stadionlarini oching"),
        ("INTERNETSIZ\nOFLAYN O'YNANG", "Kunlik vazifalar va Omad G'ildiragi Wi-Fi siz"),
    ],
    "az-AZ": [
        ("GERÇƏK 2D\nFİZİKA ARENASI", "36 saniyədə bol qollu sürətli derbi matçları"),
        ("232 KLUB VƏ\n46 MİLLİ KOMANDA", "8 dünya liqasından istədiyin derbini qur"),
        ("PENALTİ BONUSU\nVƏ KARTOÇKALAR", "Son dəqiqə qolları və fırlanan qapı həyəcanı"),
        ("DÜNYA KLUBLAR\nREYTİNQİ", "Kapitanını seç, qollarını ebstudyo.com-a daşı"),
        ("XÜSUSİ ARENALAR\nVƏ TOP SKİNLƏRİ", "Lava, Buz, Neon və Obsidian dizaynlarını aç"),
        ("100% İNTERNETSİZ\nOFLAYN OYNA", "Gündəlik tapşırıqlar və Şans Çarxı Wi-Fi-sız"),
    ],
    "pl-PL": [
        ("PRAWDZIWA FIZYKA\n2D NA ARENIE", "Szybkie 36-sekundowe mecze pełne goli"),
        ("232 KLUBY I\n46 REPREZENTACJI", "Twórz dowolne derby z 8 lig świata"),
        ("BONUS KARNY I\nKARTKI W MECZU", "Ruchome bramki, doliczony czas i powroty"),
        ("ŚWIATOWY RANKING\nKLUBÓW LIVE", "Wybierz kapitana i punktuj na ebstudyo.com"),
        ("UNIKALNE ARENY\nI SKÓRKI PIŁEK", "Odblokuj style Lawa, Lód, Neon i Obsydian"),
        ("GRAJ OFFLINE\nBEZ INTERNETU", "Codzienne misje i Koło Fortuny bez Wi-Fi"),
    ],
    "es-US": [
        ("FÍSICA 2D EN\nTIEMPO REAL", "Partidos rápidos de 36s llenos de goles"),
        ("232 CLUBES Y\n46 SELECCIONES", "Arma cualquier clásico en 8 ligas mundiales"),
        ("REMONTADAS Y\nBONO DE PENAL", "Tarjetas, tiempo extra y porterías móviles"),
        ("RANKING MUNDIAL\nDE CLUBES", "Nombra a tu capitán y suma en ebstudyo.com"),
        ("ARENAS Y BALONES\nEXCLUSIVOS", "Desbloquea Lava, Hielo, Neón y Obsidiana"),
        ("JUEGA OFFLINE\nSIN INTERNET", "Misiones diarias y Ruleta sin Wi-Fi ni datos"),
    ],
    "vi": [
        ("VẬT LÝ 2D THỰC\nĐẤU TRƯỜNG BÓNG", "Trận đấu 36 giây bùng nổ bàn thắng mọi lúc"),
        ("232 CÂU LẠC BỘ &\n46 ĐỘI TUYỂN", "Tự chọn mọi trận derby từ 8 giải đấu lớn"),
        ("THẺ PHẠT & THƯỞNG\nPENALTY 3 GIÂY", "Khung thành xoay, bù giờ và màn lội ngược dòng"),
        ("BẢNG XẾP HẠNG\nCLB TOÀN CẦU", "Đặt tên đội trưởng & ghi điểm tại ebstudyo.com"),
        ("SÂN ĐẤU & SKIN\nBÓNG ĐỘC ĐÁO", "Mở khóa Lava, Băng, Neon & Hắc Diện Thạch"),
        ("CHƠI OFFLINE\nKHÔNG CẦN MẠNG", "Nhiệm vụ hàng ngày & Vòng Quay không cần Wi-Fi"),
    ],
    "th": [
        ("ฟิสิกส์ 2D สมจริง\nสนามฟุตบอลเดือด", "แมตช์เร็ว 36 วินาที ยิงประตูมันส์แบบไร้สคริปต์"),
        ("232 สโมสร และ\n46 ทีมชาติทั่วโลก", "จัดศึกดาร์บี้ในฝันจาก 8 ลีกดังได้ทันที"),
        ("โบนัสจุดโทษ และ\nใบเหลืองใบแดง", "ประตูหมุน ทดเวลาบาดเจ็บ และคัมแบ็กสุดมันส์"),
        ("อันดับสโมสร\nระดับโลกแบบสด", "ตั้งชื่อกัปตันและสะสมประตูที่ ebstudyo.com"),
        ("ธีมสนาม และ\nสกินลูกบอลสุดเท่", "ปลดล็อกลาวา น้ำแข็ง นีออน และออบซิเดียน"),
        ("เล่นออฟไลน์ได้\nไม่ต้องใช้เน็ต", "ภารกิจรายวันและวงล้อนำโชค เล่นได้ทุกที่"),
    ],
    "hi-IN": [
        ("असली 2D फिजिक्स\nफुटबॉल एरीना", "36 सेकंड के तेज़ और गोल से भरे मैच"),
        ("232 क्लब और\n46 राष्ट्रीय टीमें", "8 विश्व लीग से अपना ड्रीम मैच बनाएं"),
        ("पेनल्टी बोनस और\nरोमांचक कार्ड्स", "घूमते गोल, एक्स्ट्रा टाइम और आखिरी कमबैक"),
        ("ग्लोबल क्लब\nलीडरबोर्ड लाइव", "कप्तान चुनें और ebstudyo.com पर स्कोर बढ़ाएं"),
        ("कस्टम एरीना और\nयूनिक बॉल स्किन", "लावा, आइस, नियॉन और ऑब्सीडियन अनलॉक करें"),
        ("100% ऑफलाइन\nबिना इंटरनेट खेलें", "डेली मिशन और लकी व्हील बिना वाई-फाई के"),
    ],
    "ms": [
        ("FIZIK 2D SEBENAR\nARENA BOLA SEPAK", "Perlawanan 36 saat penuh gol tanpa skrip"),
        ("232 KELAB &\n46 PASUKAN NEGARA", "Cipta aksi derbi daripada 8 liga terkemuka"),
        ("BONUS PENALTI &\nKAD PERLAWANAN", "Gol berputar, masa tambahan & kebangkitan dramatik"),
        ("KEDUDUKAN KELAB\nGLOBAL LANGSUNG", "Pilih kapten & kumpul gol di ebstudyo.com"),
        ("TEMA ARENA &\nSKIN BOLA UNIK", "Buka tema Lava, Ais, Neon & Obsidian"),
        ("MAIN OFFLINE\nBILA-BILA MASA", "Misi harian & Roda Bertuah tanpa internet"),
    ],
    "ja-JP": [
        ("本格2D物理\nサッカーアリーナ", "36秒でゴール連発のノンストップ試合"),
        ("232クラブ＆\n46代表チーム", "世界8リーグから好きなカードを作成"),
        ("PKボーナス＆\n回転ゴール演出", "カード判定と劇的な逆転ゴールを体験"),
        ("世界クラブ\nランキング連動", "キャプテン登録でebstudyo.comへ同期"),
        ("限定アリーナ＆\nボールスキン", "溶岩・氷・ネオン・黒曜石スキンを解放"),
        ("完全オフライン\nいつでも対戦", "通信不要でデイリー任務＆ルーレット"),
    ],
    "ko-KR": [
        ("리얼 2D 물리\n축구 아레나", "36초 만에 터지는 논스톱 골 대결"),
        ("232개 클럽 &\n46개 국가대표", "세계 8대 리그 드림 매치를 자유롭게 구성"),
        ("페널티 보너스 &\n회전 골대 연출", "옐로·레드카드와 짜릿한 추가시간 역전"),
        ("글로벌 클럽\n실시간 순위표", "주장 설정 후 ebstudyo.com 순위 도전"),
        ("커스텀 아레나 &\n특수 볼 스킨", "용암·얼음·네온·흑요석 디자인 잠금 해제"),
        ("100% 오프라인\n언제든 플레이", "와이파이 없이 일일 퀘스트와 럭키 휠"),
    ],
}

# Landscape Featuring Screenshots (1920x1080 RGB): 8 Top Explore Markets (3 slots each)
LANDSCAPE_SPECS = {
    "tr-TR": [
        (
            "01_landscape_derby_physics.png",
            "tr-TR", "05_match_fb_gs_obsidian.png", "07_match_psg_rma_lava.png",
            "GERÇEK 2D FİZİK\nFUTBOL ARENASI",
            "36 saniyede dinamik derbi simülasyonları, dönen kale ve anlık gol heyecanı",
            (74, 222, 128),
        ),
        (
            "02_landscape_232_teams.png",
            "tr-TR", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 KULÜP VE\n46 MİLLİ TAKIM",
            "Süper Lig, Avrupa devleri ve milli takımlarla istediğin maçı internetsiz kur",
            (247, 195, 95),
        ),
        (
            "03_landscape_career_rewards.png",
            "tr-TR", "02_stats_career.png", "04_lucky_wheel.png",
            "KARİYER, ÇARK VE\nLİDERLİK TABLOSU",
            "Kaptanını belirle, özel toplar kazan ve kulübünü ebstudyo.com zirvesine taşı",
            (188, 226, 255),
        ),
    ],
    "en-US": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "REAL 2D PHYSICS\nSOCCER ARENA",
            "Unscripted 36-second circular arena clashes with rotating goals & penalty drama",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 CLUBS &\n46 NATIONAL TEAMS",
            "Build any dream rivalry across 8 world leagues and play 100% offline anytime",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "CAREER STATS &\nGLOBAL LEADERBOARD",
            "Track every match, spin the Daily Lucky Wheel, and sync club goals at ebstudyo.com",
            (188, 226, 255),
        ),
    ],
    "id": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "FISIKA 2D NYATA\nARENA SEPAK BOLA",
            "Simulasi laga 36 detik penuh gol dengan gawang berputar dan drama penalti",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 KLUB &\n46 TIMNAS DUNIA",
            "Buat laga derbi impian dari 8 liga top dunia dan main 100% offline kapan saja",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "STATISTIK KARIER &\nPERINGKAT GLOBAL",
            "Catat rekor gol, putar Roda Keberuntungan, dan bawa klubmu ke puncak ebstudyo.com",
            (188, 226, 255),
        ),
    ],
    "pt-BR": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "FÍSICA 2D REAL\nARENA DE FUTEBOL",
            "Partidas rápidas de 36s com gols giratórios, cartões e bônus de pênalti",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 CLUBES E\n46 SELEÇÕES",
            "Simule qualquer clássico em 8 ligas mundiais e jogue 100% offline sem internet",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "CARREIRA, ROLETA E\nRANKING MUNDIAL",
            "Acompanhe cada gol, gire a Roleta Diária e suba seu clube em ebstudyo.com",
            (188, 226, 255),
        ),
    ],
    "es-419": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "FÍSICA 2D REAL\nARENA DE FÚTBOL",
            "Partidos intensos de 36s con arcos móviles, tarjetas y bono de penal",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 CLUBES Y\n46 SELECCIONES",
            "Arma cualquier clásico en 8 ligas del mundo y juega 100% offline sin internet",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "CARRERA, RULETA Y\nRANKING MUNDIAL",
            "Registra tus goles, gira la Ruleta Diaria y lleva tu club a ebstudyo.com",
            (188, 226, 255),
        ),
    ],
    "ru-RU": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "РЕАЛЬНАЯ 2D\nФУТБОЛЬНАЯ АРЕНА",
            "Динамичные матчи по 36 секунд с крутящимися воротами и бонусом пенальти",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 КЛУБА И\n46 СБОРНЫХ",
            "Собери любое дерби из 8 мировых лиг и играй 100% офлайн без интернета",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "КАРЬЕРА, КОЛЕСО И\nМИРОВОЙ РЕЙТИНГ",
            "Следи за статистикой, крути Колесо удачи и выведи клуб в топ ebstudyo.com",
            (188, 226, 255),
        ),
    ],
    "uz": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "HAQIQIY 2D\nFUTBOL ARENASI",
            "Aylanuvchi darvoza va penalti bonusi bilan 36 soniyalik shiddatli o'yinlar",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 KLUB VA\n46 TERMA JAMOA",
            "8 ta jahon ligasidan orzuingizdagi derbini tuzing va 100% oflayn o'ynang",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "KARYERA, G'ILDIRAK\nVA JAHON REYTINGI",
            "Har bir golni kuzating, Omad G'ildiragini aylantiring va ebstudyo.com da yetakchi bo'ling",
            (188, 226, 255),
        ),
    ],
    "en-IN": [
        (
            "01_landscape_physics_arena.png",
            "en-IN", "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png",
            "REAL 2D PHYSICS\nFOOTBALL ARENA",
            "Unscripted 36-second circular pitch matches with rotating goals & penalty bonus",
            (247, 195, 95),
        ),
        (
            "02_landscape_232_clubs.png",
            "en-IN", "01_home_match_setup.png", "06_match_bjk_ts_ice.png",
            "232 CLUBS &\n46 NATIONAL TEAMS",
            "Create any dream rivalry across 8 world leagues and play 100% offline anytime",
            (74, 222, 128),
        ),
        (
            "03_landscape_leaderboard_wheel.png",
            "en-IN", "02_stats_career.png", "04_lucky_wheel.png",
            "CAREER STATS &\nGLOBAL LEADERBOARD",
            "Track every match, spin the Daily Lucky Wheel, and sync club goals at ebstudyo.com",
            (188, 226, 255),
        ),
    ],
}


def load_font(candidates, size):
    for path in candidates:
        if os.path.exists(path):
            return ImageFont.truetype(path, size)
    return ImageFont.load_default()


def fit_multiline_font(draw, lines, candidates, start_size, min_size, max_width):
    size = start_size
    while size >= min_size:
        font = load_font(candidates, size)
        max_w = max(draw.textbbox((0, 0), ln, font=font)[2] - draw.textbbox((0, 0), ln, font=font)[0] for ln in lines)
        if max_w <= max_width:
            return font
        size -= 2
    return load_font(candidates, min_size)


def clean_raw_screenshot(raw_path: str) -> Image.Image:
    im = Image.open(raw_path).convert("RGBA")
    fname = os.path.basename(raw_path)
    if fname in MENU_CROP_FILES and im.height >= 2000:
        # Remove top 126px debug/VIP banner cleanly so only crisp game UI remains
        im = im.crop((0, 126, im.width, im.height))
    return im


def make_stadium_canvas(w: int, h: int, accent_rgb: tuple, panoramic_idx=None) -> Image.Image:
    """Builds Bol Gol Futbol's signature #10383E -> #0F1834 stadium night floodlight canvas."""
    yy, xx = np.mgrid[0:h, 0:w].astype(np.float32)
    ny = yy / max(1.0, h - 1.0)
    nx = xx / max(1.0, w - 1.0)

    # Rich vertical stadium depth (#10383E upper floodlight turf -> #0F1834 deep night navy)
    top_col = np.array([16.0, 56.0, 62.0], dtype=np.float32)
    bot_col = np.array([15.0, 24.0, 52.0], dtype=np.float32)
    bg = top_col * (1.0 - ny[:, :, None] ** 0.85) + bot_col * (ny[:, :, None] ** 0.85)

    # Top stadium floodlight beams sweeping diagonally
    beam1 = np.exp(-(((nx - 0.16) * 0.82 - (ny - 0.04) * 0.52) / 0.28) ** 2) * np.exp(-ny * 1.45)
    beam2 = np.exp(-(((nx - 0.86) * 0.82 + (ny - 0.04) * 0.52) / 0.28) ** 2) * np.exp(-ny * 1.45)
    beams = (beam1 + beam2) * 0.34
    bg[:, :, 0] += beams * (28.0 + accent_rgb[0] * 0.14)
    bg[:, :, 1] += beams * (72.0 + accent_rgb[1] * 0.16)
    bg[:, :, 2] += beams * (98.0 + accent_rgb[2] * 0.16)

    # Soft accent stadium glow positioned behind the device center
    glow = np.exp(-(((nx - 0.50) / 0.56) ** 2 + ((ny - 0.58) / 0.38) ** 2) * 1.65) * 0.24
    bg[:, :, 0] += glow * accent_rgb[0]
    bg[:, :, 1] += glow * accent_rgb[1]
    bg[:, :, 2] += glow * accent_rgb[2]

    # Subtle matte noise to prevent gradient banding
    bg += np.random.default_rng(1080 + (panoramic_idx or 9)).normal(0.0, 1.3, size=(h, w, 1)).astype(np.float32)
    canvas = Image.fromarray(np.clip(bg, 0, 255).astype(np.uint8), mode="RGB").convert("RGBA")

    # Subtle chalk stadium pitch geometry (continuous panoramic arc across Slides 0 -> 1 -> 2!)
    overlay = Image.new("RGBA", (w, h), (0, 0, 0, 0))
    od = ImageDraw.Draw(overlay)
    chalk = (210, 240, 255, 22)
    chalk_accent = (*accent_rgb, 36)

    if panoramic_idx is not None and w == CANVAS_W:
        # Giant continuous circular arena chalk arc spanning 3 slides (3240px total width)
        # Global center sits at X = 1620 (center of Slide 2), Y = 1240, radius = 1280
        gx_off = panoramic_idx * w
        acx = 1620 - gx_off
        acy = 1260
        ar = 1220
        od.ellipse([acx - ar, acy - ar, acx + ar, acy + ar], outline=chalk_accent, width=6)
        od.ellipse([acx - ar + 46, acy - ar + 46, acx + ar - 46, acy + ar - 46], outline=chalk, width=3)
        # Midfield horizontal chalk line flowing across all 3 slides
        od.line([(0, 1260), (w, 1260)], fill=chalk, width=3)
        # Center circle visible on Slide 2
        od.ellipse([acx - 240, acy - 240, acx + 240, acy + 240], outline=chalk, width=4)
    else:
        # Subtle asymmetric tactical circle & diagonal lines
        od.ellipse([int(w * 0.12), int(h * 0.34), int(w * 0.88), int(h * 0.34 + w * 0.76)], outline=chalk, width=4)
        od.line([(0, int(h * 0.62)), (w, int(h * 0.44))], fill=chalk_accent, width=4)

    canvas.alpha_composite(overlay)
    return canvas


def build_bezel_device(raw_img: Image.Image, target_w: int, target_h: int, accent_rgb: tuple, radius: int = 44) -> Image.Image:
    """Wraps a real game screenshot in a sleek modern bezel-less phone chassis with subtle metallic rim."""
    bezel = 12
    fw = target_w + bezel * 2
    fh = target_h + bezel * 2
    pad = 54
    cw, ch = fw + pad * 2, fh + pad * 2

    comp = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))

    # Deep layered drop shadow + subtle accent rim ambient glow
    sh = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    sd = ImageDraw.Draw(sh)
    sd.rounded_rectangle([pad - 4, pad + 18, pad + fw + 4, pad + fh + 22], radius=radius + bezel, fill=(4, 8, 18, 185))
    sh = sh.filter(ImageFilter.GaussianBlur(radius=22))
    comp.alpha_composite(sh)

    rim_glow = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    ImageDraw.Draw(rim_glow).rounded_rectangle(
        [pad - 3, pad - 3, pad + fw + 3, pad + fh + 3],
        radius=radius + bezel + 3,
        outline=(*accent_rgb, 110),
        width=8,
    )
    comp.alpha_composite(rim_glow.filter(ImageFilter.GaussianBlur(radius=10)))

    # Outer metallic rim + obsidian bezel
    fd = ImageDraw.Draw(comp)
    fd.rounded_rectangle([pad - 3, pad - 3, pad + fw + 3, pad + fh + 3], radius=radius + bezel + 2, fill=(130, 165, 190, 210))
    fd.rounded_rectangle([pad, pad, pad + fw, pad + fh], radius=radius + bezel, fill=(10, 16, 28, 255))

    # Supersampled rounded mask for crisp antialiasing
    ss = 2
    mask_hi = Image.new("L", (target_w * ss, target_h * ss), 0)
    ImageDraw.Draw(mask_hi).rounded_rectangle([0, 0, target_w * ss - 1, target_h * ss - 1], radius=radius * ss, fill=255)
    mask = mask_hi.resize((target_w, target_h), Image.Resampling.LANCZOS)

    resized = raw_img.resize((target_w, target_h), Image.Resampling.LANCZOS).convert("RGBA")
    resized.putalpha(mask)
    comp.alpha_composite(resized, (pad + bezel, pad + bezel))

    # Subtle top-edge screen glass specular line
    hl = Image.new("RGBA", (cw, ch), (0, 0, 0, 0))
    ImageDraw.Draw(hl).rounded_rectangle(
        [pad + bezel, pad + bezel, pad + bezel + target_w - 1, pad + bezel + target_h - 1],
        radius=radius,
        outline=(255, 255, 255, 42),
        width=2,
    )
    comp.alpha_composite(hl)
    return comp


def render_portrait_card(raw_path: str, out_path: str, headline: str, subline: str, locale: str, tilt_deg: float, accent_rgb: tuple, panoramic_idx):
    canvas = make_stadium_canvas(CANVAS_W, CANVAS_H, accent_rgb, panoramic_idx=panoramic_idx)
    draw = ImageDraw.Draw(canvas)

    header_bottom = 358
    if locale in COMPLEX_SCRIPT_LOCALES:
        # Native DirectWrite/HarfBuzz rendering via headless Edge (zero tofu boxes for AR/HI/TH/JA/KO/VI/AZ/PL)
        h_lines = headline.split("\n")
        h_sz = 62 if locale in {"th", "hi-IN", "ja-JP", "ko-KR", "vi"} else 68
        s_sz = 30 if locale in {"th", "hi-IN", "ja-JP", "ko-KR", "vi"} else 34
        block_lines = []
        for idx, hl in enumerate(h_lines):
            block_lines.append({
                "text": hl,
                "size": h_sz,
                "color": "#F5F3EA" if idx == 0 else "#F7C35F",
                "weight": 900,
                "margin_top": 0 if idx == 0 else 4,
                "line_height": 1.18,
            })
        block_lines.append({
            "text": subline,
            "size": s_sz,
            "color": "#BCE2FF",
            "weight": 700,
            "margin_top": 18,
            "line_height": 1.25,
        })
        script_im = render_script_text_block(block_lines, width=980, height=318, locale=locale, align="center")
        canvas.alpha_composite(script_im, (50, 28))
    else:
        max_w = CANVAS_W - 110
        h_lines = headline.split("\n")
        h_candidates = FONT_HEADLINE_CYRILLIC_CANDIDATES if locale == "ru-RU" else FONT_HEADLINE_CANDIDATES
        h_font = fit_multiline_font(draw, h_lines, h_candidates, start_size=98, min_size=56, max_width=max_w)
        s_font = fit_multiline_font(draw, [subline], FONT_SUB_CANDIDATES, start_size=34, min_size=24, max_width=max_w)

        txt_layer = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
        td = ImageDraw.Draw(txt_layer)
        sh_layer = Image.new("RGBA", (CANVAS_W, CANVAS_H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh_layer)

        cur_y = 58
        for idx, ln in enumerate(h_lines):
            hb = td.textbbox((0, 0), ln, font=h_font, stroke_width=4)
            hw, hh = hb[2] - hb[0], hb[3] - hb[1]
            hx = (CANVAS_W - hw) // 2 - hb[0]
            hy = cur_y - hb[1]
            col = (*TEXT_CREAM, 255) if idx == 0 else (*TEXT_GOLD, 255)
            sd.text((hx, hy + 6), ln, font=h_font, fill=(6, 12, 24, 210), stroke_width=5, stroke_fill=(6, 12, 24, 210))
            td.text((hx, hy), ln, font=h_font, fill=col, stroke_width=3, stroke_fill=(10, 18, 38, 255))
            cur_y += hh + 12

        # Compact gold/emerald accent divider bar
        bar_w = 136
        bar_y = cur_y + 10
        td.rounded_rectangle([(CANVAS_W - bar_w) // 2, bar_y, (CANVAS_W + bar_w) // 2, bar_y + 6], radius=3, fill=(*accent_rgb, 235))

        sb = td.textbbox((0, 0), subline, font=s_font)
        sw = sb[2] - sb[0]
        sx = (CANVAS_W - sw) // 2 - sb[0]
        sy = bar_y + 22 - sb[1]
        sd.text((sx, sy + 3), subline, font=s_font, fill=(6, 12, 24, 195))
        td.text((sx, sy), subline, font=s_font, fill=(*TEXT_BABY_BLUE, 255))

        canvas.alpha_composite(sh_layer.filter(ImageFilter.GaussianBlur(radius=6)))
        canvas.alpha_composite(txt_layer)

    # Clean raw screenshot inside modern bezel-less phone chassis (oversized hero depth framing)
    raw = clean_raw_screenshot(raw_path)
    avail_h = CANVAS_H - header_bottom - 26
    avail_w = CANVAS_W - (154 if abs(tilt_deg) > 0.1 else 120)
    scale = min(avail_w / raw.width, avail_h / raw.height)
    tw = int(round(raw.width * scale))
    th = int(round(raw.height * scale))

    device = build_bezel_device(raw, tw, th, accent_rgb, radius=42)
    if abs(tilt_deg) > 0.05:
        device = device.rotate(tilt_deg, resample=Image.Resampling.BICUBIC, expand=True)

    dx = (CANVAS_W - device.width) // 2
    dy = header_bottom + (CANVAS_H - header_bottom - device.height) // 2 - 10
    canvas.alpha_composite(device, (dx, dy))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    out_rgb = canvas.convert("RGB")
    out_rgb.save(out_path, format="PNG", optimize=True)


def render_landscape_card(locale: str, out_path: str, raw_folder: str, fg_file: str, bg_file: str, headline: str, subline: str, accent_rgb: tuple):
    canvas = make_stadium_canvas(LAND_W, LAND_H, accent_rgb, panoramic_idx=None)
    draw = ImageDraw.Draw(canvas)

    # Left Broadcast Typography Zone (X: 88..890)
    left_x = 92
    eyebrow_font = load_font(FONT_HEADLINE_CANDIDATES, 54)
    h_lines = headline.split("\n")

    if locale in COMPLEX_SCRIPT_LOCALES:
        txt = Image.new("RGBA", (LAND_W, LAND_H), (0, 0, 0, 0))
        td = ImageDraw.Draw(txt)
        td.text((left_x, 146), "BOL GOL FUTBOL", font=eyebrow_font, fill=(*accent_rgb, 255))
        canvas.alpha_composite(txt)
        h_sz = 68 if locale in {"th", "hi-IN", "ja-JP", "ko-KR", "vi"} else 76
        s_sz = 32 if locale in {"th", "hi-IN", "ja-JP", "ko-KR", "vi"} else 36
        block_lines = []
        for idx, hl in enumerate(h_lines):
            block_lines.append({
                "text": hl,
                "size": h_sz,
                "color": "#F5F3EA" if idx == 0 else "#F7C35F",
                "weight": 900,
                "margin_top": 0 if idx == 0 else 6,
                "line_height": 1.18,
            })
        block_lines.append({
            "text": subline,
            "size": s_sz,
            "color": "#BCE2FF",
            "weight": 700,
            "margin_top": 28,
            "line_height": 1.32,
        })
        al = "right" if locale == "ar" else "left"
        script_im = render_script_text_block(block_lines, width=810, height=560, locale=locale, align=al)
        canvas.alpha_composite(script_im, (left_x - 16, 224))
    else:
        h_candidates = FONT_HEADLINE_CYRILLIC_CANDIDATES if locale == "ru-RU" else FONT_HEADLINE_CANDIDATES
        h_font = fit_multiline_font(draw, h_lines, h_candidates, start_size=124, min_size=72, max_width=810)
        s_font = load_font(FONT_SUB_CANDIDATES, 34)

        txt = Image.new("RGBA", (LAND_W, LAND_H), (0, 0, 0, 0))
        td = ImageDraw.Draw(txt)
        sh = Image.new("RGBA", (LAND_W, LAND_H), (0, 0, 0, 0))
        sd = ImageDraw.Draw(sh)

        # Brand eyebrow wordmark (plain typography, NO AI pill badge)
        td.text((left_x, 152), "BOL GOL FUTBOL", font=eyebrow_font, fill=(*accent_rgb, 255))

        cur_y = 228
        for idx, ln in enumerate(h_lines):
            hb = td.textbbox((0, 0), ln, font=h_font, stroke_width=4)
            hh = hb[3] - hb[1]
            hy = cur_y - hb[1]
            col = (*TEXT_CREAM, 255) if idx == 0 else (*TEXT_GOLD, 255)
            sd.text((left_x, hy + 8), ln, font=h_font, fill=(6, 12, 24, 210), stroke_width=6, stroke_fill=(6, 12, 24, 210))
            td.text((left_x, hy), ln, font=h_font, fill=col, stroke_width=4, stroke_fill=(10, 18, 38, 255))
            cur_y += hh + 14

        # Accent divider bar
        bar_y = cur_y + 18
        td.rounded_rectangle([left_x, bar_y, left_x + 190, bar_y + 7], radius=3, fill=(*accent_rgb, 240))

        # Wrapped subline cleanly under bar (max width 760px)
        words = subline.split()
        wrapped = []
        line = ""
        for w in words:
            test = (line + " " + w).strip()
            if td.textbbox((0, 0), test, font=s_font)[2] <= 760:
                line = test
            else:
                wrapped.append(line)
                line = w
        if line:
            wrapped.append(line)

        sy = bar_y + 34
        for wln in wrapped:
            sd.text((left_x, sy + 3), wln, font=s_font, fill=(6, 12, 24, 195))
            td.text((left_x, sy), wln, font=s_font, fill=(*TEXT_BABY_BLUE, 255))
            sy += 48

        canvas.alpha_composite(sh.filter(ImageFilter.GaussianBlur(radius=8)))
        canvas.alpha_composite(txt)

    # Official transparent EB Stüdyo seal bottom-left
    if os.path.exists(EB_HORIZ_LOGO):
        eb = Image.open(EB_HORIZ_LOGO).convert("RGBA")
        bbox = eb.getbbox()
        if bbox:
            eb = eb.crop(bbox)
        ew = 275
        eh = int(round(eb.height * (ew / eb.width)))
        eb = eb.resize((ew, eh), Image.Resampling.LANCZOS)
        canvas.alpha_composite(eb, (left_x, LAND_H - eh - 74))

    # Right Dual-Device Showcase Zone (X: 930..1865)
    raw_bg = clean_raw_screenshot(os.path.join(RAW_DIR, raw_folder, bg_file))
    raw_fg = clean_raw_screenshot(os.path.join(RAW_DIR, raw_folder, fg_file))

    bg_dev = build_bezel_device(raw_bg, 382, int(round(382 * (raw_bg.height / raw_bg.width))), (188, 226, 255), radius=34)
    bg_dev = bg_dev.rotate(-6.5, resample=Image.Resampling.BICUBIC, expand=True)

    fg_dev = build_bezel_device(raw_fg, 442, int(round(442 * (raw_fg.height / raw_fg.width))), accent_rgb, radius=38)
    fg_dev = fg_dev.rotate(3.5, resample=Image.Resampling.BICUBIC, expand=True)

    # Compose back device slightly right-down, front hero device crisp left-center of right zone
    canvas.alpha_composite(bg_dev, (1330, 128))
    canvas.alpha_composite(fg_dev, (955, 42))

    os.makedirs(os.path.dirname(out_path), exist_ok=True)
    canvas.convert("RGB").save(out_path, format="PNG", optimize=True)


def refresh_webfutbol_screens():
    if not os.path.isdir(WEBFUTBOL_ASSETS):
        return
    # 6 clean full-frame v1.2.4 tr-TR screenshots exported with ZERO cropping (exact natural ratios):
    # Match screens (1080x2100 -> 18:35): 360x700, 540x1050, 720x1400
    # Menu screens (1080x1974 after 126px debug strip trim -> 180:329): 360x658, 540x987, 720x1316
    picks = [
        ("store-screen-1", os.path.join(RAW_DIR, "tr-TR", "05_match_fb_gs_obsidian.png")),
        ("store-screen-2", os.path.join(RAW_DIR, "tr-TR", "07_match_psg_rma_lava.png")),
        ("store-screen-3", os.path.join(RAW_DIR, "tr-TR", "01_home_match_setup.png")),
        ("store-screen-4", os.path.join(RAW_DIR, "tr-TR", "02_stats_career.png")),
        ("store-screen-5", os.path.join(RAW_DIR, "tr-TR", "06_match_bjk_ts_ice.png")),
        ("store-screen-6", os.path.join(RAW_DIR, "tr-TR", "04_lucky_wheel.png")),
    ]
    # Remove stale legacy cropped widths so browsers never serve old Dec 11 AVIF/WebP files
    for legacy in os.listdir(WEBFUTBOL_ASSETS):
        if legacy.startswith("store-screen-") and any(s in legacy for s in ("-240w.", "-450w.")):
            try:
                os.remove(os.path.join(WEBFUTBOL_ASSETS, legacy))
            except OSError:
                pass

    for slug, src in picks:
        if not os.path.exists(src):
            continue
        im = clean_raw_screenshot(src).convert("RGB")
        for w in (360, 540, 720):
            h = int(round(im.height * (w / im.width)))
            res = im.resize((w, h), Image.Resampling.LANCZOS)
            res.save(os.path.join(WEBFUTBOL_ASSETS, f"{slug}-{w}w.webp"), "WEBP", quality=88, method=6)
            res.save(os.path.join(WEBFUTBOL_ASSETS, f"{slug}-{w}w.avif"), "AVIF", quality=68)
            if w == 540:
                res.save(os.path.join(WEBFUTBOL_ASSETS, f"{slug}.jpg"), "JPEG", quality=90, optimize=True)
    print(f"[SYNC] Refreshed uncropped webfutbol store-screen-1..6 (.jpg + responsive .webp/.avif) in {WEBFUTBOL_ASSETS}")


def _build_landscape_specs_for_locale(locale: str) -> list:
    if locale in LANDSCAPE_SPECS:
        return LANDSCAPE_SPECS[locale]
    caps = CAPTIONS[locale]
    raw_folder = "tr-TR" if locale in {"tr-TR", "az-AZ"} else "en-IN"
    return [
        ("01_landscape_physics_arena.png", raw_folder, "07_match_psg_rma_lava.png", "05_match_fb_gs_obsidian.png", caps[0][0], caps[0][1], (247, 195, 95)),
        ("02_landscape_232_clubs.png", raw_folder, "01_home_match_setup.png", "06_match_bjk_ts_ice.png", caps[1][0], caps[1][1], (74, 222, 128)),
        ("03_landscape_leaderboard_wheel.png", raw_folder, "02_stats_career.png", "04_lucky_wheel.png", caps[3][0], caps[3][1], (188, 226, 255)),
    ]


def generate_all(only_locales=None, skip_portrait=False):
    target_locales = list(CAPTIONS.keys())
    if only_locales:
        wanted = {x.strip() for x in only_locales.split(",") if x.strip()}
        target_locales = [l for l in target_locales if l in wanted]

    p_count = 0
    if not skip_portrait:
        for locale in target_locales:
            caption_list = CAPTIONS[locale]
            slots = SLOTS_TR if locale in {"tr-TR", "az-AZ"} else SLOTS_GLOBAL
            assert len(slots) == len(caption_list), f"Slot mismatch for {locale}"
            loc_dir = os.path.join(OUT_PORTRAIT_DIR, locale)
            os.makedirs(loc_dir, exist_ok=True)
            expected_names = {s[2] for s in slots}
            for existing in os.listdir(loc_dir):
                if existing.endswith(".png") and existing not in expected_names:
                    os.remove(os.path.join(loc_dir, existing))

            for idx, (src_folder, src_file, out_name, tilt_deg, accent_rgb, pan_idx) in enumerate(slots):
                raw_path = os.path.join(RAW_DIR, src_folder, src_file)
                if not os.path.exists(raw_path):
                    raise FileNotFoundError(f"Missing raw screenshot: {raw_path}")
                out_path = os.path.join(loc_dir, out_name)
                headline, subline = caption_list[idx]
                render_portrait_card(raw_path, out_path, headline, subline, locale, tilt_deg, accent_rgb, pan_idx)
                p_count += 1
            print(f"[{locale:6s}] Rendered 6 portrait 1080x1920 RGB screenshots -> {loc_dir}", flush=True)

    l_count = 0
    for locale in target_locales:
        specs = _build_landscape_specs_for_locale(locale)
        loc_dir = os.path.join(OUT_LANDSCAPE_DIR, locale)
        for out_name, raw_folder, fg_file, bg_file, headline, subline, accent_rgb in specs:
            out_path = os.path.join(loc_dir, out_name)
            render_landscape_card(locale, out_path, raw_folder, fg_file, bg_file, headline, subline, accent_rgb)
            l_count += 1
        print(f"[{locale:6s}] Rendered {len(specs)} landscape 1920x1080 RGB screenshots -> {loc_dir}", flush=True)

    if not only_locales:
        refresh_webfutbol_screens()
    print(f"[PASS] Generated {p_count} portrait + {l_count} landscape RGB screenshots across {len(target_locales)} locales.")


if __name__ == "__main__":
    import argparse
    parser = argparse.ArgumentParser()
    parser.add_argument("--locales", default=None, help="Comma-separated locales to render")
    parser.add_argument("--landscape-only", action="store_true", help="Only render 1920x1080 landscape tablet screenshots")
    args = parser.parse_args()
    generate_all(only_locales=args.locales, skip_portrait=args.landscape_only)
