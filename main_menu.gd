extends Control

var custom_font = preload("res://Teko-Bold.ttf")
const TEX_RANDOM_SHUFFLE = preload("res://random_shuffle_icon.svg")
const TEX_MATCH_TICKET = preload("res://match_ticket_icon.svg")
const TEX_MATCH_START_ARROW = preload("res://match_start_arrow.svg")
const TEX_GOOGLE_PLAY = preload("res://google_play_logo.svg")
const TEX_VIDEO = preload("res://video.svg")
const TEX_WHEEL = preload("res://wheel_icon.svg")
const TEX_SHOPPING_CART = preload("res://shoppingcarticon.svg")
const TEX_JETON = preload("res://jeton_icon.svg")
const TEX_HOURGLASS = preload("res://hourglass_icon.svg")
const TEX_CHECKMARK = preload("res://checkmark_icon.svg")
const TEX_QUEST = preload("res://quest_icon.svg")
var _hat_tex_cache: Dictionary = {}
var our_games_overlay: Control = null
var daily_login_overlay: Control = null
var billing
var _last_displayed_credits: int = -1
var _coin_counter_tween: Tween = null
var premium_purchase_option_id: String = ""
var premium_offer_id: String = ""
var ad_free_purchase_option_id: String = ""
var ad_free_offer_id: String = ""
var premium_dialog_price_lbl: Label = null
var premium_dialog_currency_lbl: Label = null
var _pending_manual_restore: bool = false
var _restore_timeout_token: int = 0
var _pending_ack_skus: Dictionary = {}

func _apply_text_outline(ctrl: Control, outline_sz: int = 3, outline_col: Color = Color8(0, 0, 0, 235)):
	if not is_instance_valid(ctrl):
		return
	ctrl.add_theme_color_override("font_outline_color", outline_col)
	ctrl.add_theme_constant_override("outline_size", outline_sz)



var LANG = {
	"TR": {
		"TUTORIAL_TITLE_1": "HOŞ GELDİN!",
		"TUTORIAL_DESC_1": "Bol Gol Futbol'a hoş geldin!\nBuradan ligleri ve maç yapmak istediğin iki takımı seçebilir, favori kulübünü belirleyebilirsin.",
		"TUTORIAL_TITLE_2": "DİL & HIZLI MENÜ",
		"TUTORIAL_DESC_2": "Sol üstten oyun dilini anında değiştirebilirsin.\nSağ üstteki menüden ise Kadro Kurucu ile özel kadronu oluşturabilir, oyuncu isimlerini düzenleyebilir ve ayarlara ulaşabilirsin!",
		"TUTORIAL_TITLE_3": "İSTATİSTİKLER, MAĞAZA & JETONLAR",
		"TUTORIAL_DESC_3": "Alt çubuktan geçmiş maç istatistiklerini görebilir ve Mağaza'ya geçebilirsin.\n\nJetonlar: Maç kazanarak, video izleyerek, çark çevirerek veya görevlerle jeton kazanabilir; bunlarla özel top görünümleri, taçlar ve maç hakları alabilirsin!\n\nSahaya çık ve keyfini çıkar!",
		"TUTORIAL_BTN_NEXT": "İLERİ ➔",
		"TUTORIAL_BTN_FINISH": "KEYFİNİ ÇIKAR!",
		"TUTORIAL_BTN_SKIP": "ATLA",
		"TUTORIAL_MENU_ITEM": "Rehber",
		"TUTORIAL_STEP_FMT": "AŞAMA %d / 3",
		"TEAM_SELECTION": "TAKIM SEÇİMİ", "SETTINGS": "AYARLAR",
		"HOME": "EV SAHİBİ", "AWAY": "DEPLASMAN", "SEARCH": "Takım Ara...",
		"START_MATCH": "MAÇI BAŞLAT", "LANG_BTN": "TR", "CLOSE": "KAPAT", "SAVE": "KAYDET",
		"LBL_MASTER": "GENEL SES", "LBL_MENU_MUSIC": "MENÜ MÜZİĞİ", "LBL_STADIUM": "STADYUM", "LBL_MUSIC": "GOL MÜZİĞİ", "LBL_SFX": "EFEKT SESİ",
		"LBL_THEME": "TEMA SEÇİMİ", "LBL_SHAKE": "EKRAN TİTREŞİMİ", "LBL_VIBRATION": "TİTREŞİM", "LBL_ANALYTICS": "ANONİM ANALİTİK", "LBL_NOTIFICATIONS": "MAÇ BİLDİRİMLERİ", "LBL_SPEED": "MAÇ SÜRESİ",
		"SEC_THEME": "TEMA", "SEC_GAME": "OYUN AYARLARI", "SEC_AUDIO": "SES AYARLARI",
		"STATS_TITLE": "İSTATİSTİKLER", "SHOP_TITLE": "MAĞAZA",
		"STATS_NO_DATA": "Henüz maç oynanmadı.\nBir maç oyna ve istatistiklerin burada görünecek!",
		"STATS_RECENT": "Son Maçlar", "STATS_TOTAL": "Toplam Maç",
		"STATS_HOME_W": "Galibiyet (Ev)", "STATS_AWAY_W": "Dep. Galibiyet",
		"STATS_DRAW": "Beraberlik", "STATS_MOST_GOALS": "En Çok Gol", "STATS_BIGGEST_WIN": "En Büyük Fark",
		"SHOP_COSMETICS": "KOZMETİKLER", "SHOP_BALL_SKINS": "Top Görünümleri",
		"PRO_PASS_TITLE": "ELİT KULÜP",
		"SHOP_BUY": "%s — SATIN AL", "SHOP_CANCEL": "VAZGEÇ",
		"SHOP_PRO_DESC": "Reklamsız ve çevrimdışı deneyim, tüm özel temalar, toplar, taçlar ve sınırsız maç hakkı",
		"REPLAY_ASK": "Aynı maçı tekrar oynatmak istediğinize emin misiniz?",
		"RANDOM": "RASTGELE",
		"AD_COOLDOWN_WAIT": "Lütfen bekle: %02d:%02d",
		"SHOP_WATCH_AD": "VİDEO İZLE (+100 Jeton)", "SHOP_EQUIPPED": "SEÇİLİ", "SHOP_EQUIP": "KULLAN",
		"SKIN_CLASSIC": "Klasik", "SKIN_GOLD": "Altın", "SKIN_NEON": "Neon", 
		"SKIN_CHROME": "Krom", "SKIN_LAVA": "Lav", "SKIN_ICE": "Buz", "SKIN_OBSIDIAN": "Obsidyen",
		"FAV_YOURS": "Favori Takım", "FAV_MAKE": "Favorim Yap",
		"FAV_CONFIRM_TITLE": "Favori Takımı Değiştir",
		"FAV_CONFIRM_DESC": "Favori takımını \"%s\" olarak değiştirmek istediğine emin misin?",
		"CONFIRM_YES": "ONAYLA",
		"CURRENCY": "Jeton",
		"FAV_STATS_PLAYED": "Oynanan Maç",
		"FAV_STATS_WINRATE": "Galibiyet Oranı",
		"FAV_STATS_GOALS_FOR": "Atılan / Yenilen",
		"FAV_STATS_GOALS_AGAINST": "Yenilen Gol",
		"FAV_STATS_BIGGEST_WIN": "En Farklı Galibiyet",
		"FAV_STATS_BIGGEST_LOSS": "En Farklı Mağlubiyet",
		"FAV_STATS_CARDS": "Kartlar",
		"ON": "AÇIK", "OFF": "KAPALI",
		"STATS_GENERAL": "GENEL İSTATİSTİKLER", "STATS_TEAM": "%s İSTATİSTİKLERİ",
		"GOALS_DIFF_LABEL": "Averaj: %+d",
		"FAV_STATS_YELLOW_CARDS": "Sarı Kart", "FAV_STATS_RED_CARDS": "Kırmızı Kart",
		"PLAYER_LIST_TITLE": "KADRO", "PLAYER_LIST_BTN": "Oyuncu Kadrosu",
		"NO_FAV_TEAM_WARN": "Favori Takım Seçilmedi",
		"MAX_CHAR_WARN": "Maksimum 20 karakter yazabilirsiniz!", "ADD_PLAYER": "+ OYUNCU EKLE",
		"PRO_ACTIVE": "ELİT AKTİF", "PRO_OFF": "ELİT KAPAT", "PRO_OFF_TOAST": "ELİT KULÜP KAPATILDI", "RESTORE_PURCHASES": "Satın Alımları Geri Yükle",
		"PRIVACY_POLICY": "Gizlilik Politikası", "PRIVACY_TITLE": "GİZLİLİK POLİTİKASI", "AD_PRIVACY_OPTIONS": "Reklam ve Gizlilik Tercihleri", "AD_PRIVACY_UNAVAILABLE": "Gizlilik tercihleri bu bölge için otomatik ayarlı.",
		"RESTORE_CHECK": "Satın alımlar kontrol ediliyor...", "RESTORE_SUCCESS": "Satın alımlar geri yüklendi!",
		"RESTORE_NONE": "Bu hesapta aktif satın alım bulunamadı.", "RESTORE_UNAVAILABLE": "Google Play Mağaza bağlantısı kurulamadı. Lütfen internetinizi kontrol edin.",
		"AD_FREE_TITLE": "REKLAMSIZ OYUN", "AD_FREE_DESC": "Banner ve geçiş reklamlarını kalıcı kaldır + çevrimdışı oyna", "AD_FREE_ACTIVE": "REKLAMSIZ AKTİF",
		"AD_FREE_CONFIRM_COINS": "10.000 Jeton karşılığında reklamları kalıcı olarak kaldırmak istiyor musun?", "AD_FREE_UNLOCKED_TOAST": "Reklamsız Oyun kalıcı olarak açıldı!", "AD_FREE_NOT_ENOUGH_COINS": "Yetersiz Jeton! (10.000 Jeton gerekli)",
		"CLOUD_RESTORED_TOAST": "Google Play istatistiklerin ve kayıtların geri yüklendi!", "CONNECT_GOOGLE_PLAY_BTN": "Google Play ile Bağlan",
		"STATS_FAV_EMPTY_TITLE": "FAVORİ TAKIMINI BELİRLE",
		"EXIT_CONFIRM": "Çıkmak istediğinize emin misiniz?", "EXIT_TITLE": "ÇIKIŞ", "SEC_ACCOUNT": "HESAP & GİZLİLİK", "SWITCH_ACCOUNT_BTN": "Hesap Değiştir",
		"SHOP_HATS": "Taçlar & Aksesuarlar", "HAT_KINGS_CROWN": "Kral Tacı", "HAT_QUEENS_CROWN": "Kraliçe Tacı",
		"HAT_VIKING": "Viking Miğferi", "HAT_MAGIC": "Büyücü Şapkası", "HAT_PLAYER_MASK": "Futbolcu Maskesi",
		"HAT_NONE": "Taç Yok", "HAT_FAV_NOTICE": "Taçlar yalnızca favori takımının topunda görünür.",
		"SHOP_UNEQUIP": "ÇIKAR", "NEED_MORE_COINS": "Yetersiz Jeton!",
		"ACHIEVEMENTS_BTN": "Google Play Başarımları", "PLAY_LEADERBOARDS_BTN": "Google Play Sıralamaları", "AD_PREPARING": "Reklam hazırlanıyor, lütfen birkaç saniye sonra tekrar deneyin...",
		"DAILY_QUESTS_TITLE": "GÜNLÜK GÖREVLER", "DAILY_QUESTS_BTN": "Günlük Görevler",
		"QUEST_CLAIM": "AL", "QUEST_CLAIMED": "ALINDI", "QUEST_IN_PROGRESS": "Devam Ediyor",
		"LUCKY_WHEEL_TITLE": "ŞANS ÇARKI", "LUCKY_WHEEL_BTN": "Şans Çarkı",
		"LUCKY_WHEEL_SPIN": "ÇEVİR", "LUCKY_WHEEL_FREE": "ÜCRETSİZ ÇEVİR", "LUCKY_WHEEL_AD": "REKLAM İZLE & ÇEVİR",
		"LUCKY_WHEEL_NO_SPINS": "Bugünlük çevirme hakkın bitti! Yarın tekrar gel.",
		"LEADERBOARD_TITLE": "LİDERLİK TABLOSU", "LEADERBOARD_BTN": "Liderlik Tablosu",
		"LEADERBOARD_PLAYER": "Oyuncu - Takım", "LEADERBOARD_GOALS": "Toplam Gol", "LEADERBOARD_RANK": "Sıra",
		"QUEST_PROGRESS": "İlerleme", "QUEST_REWARD": "Ödül", "REMAINING_AD_SPINS": "Kalan Reklamlı Çevirme",
		"LEADERBOARD_OPEN": "DÜNYA SIRALAMASINI GÖR", "LEADERBOARD_SYNC": "SKORU EŞİTLE",
		"LEADERBOARD_HINT": "Google Play Games ile dünya sıralamasına katıl ve diğer oyuncularla yarış!",
		"GOALS_SUFFIX": "Gol", "STATS_DIFF_FORMAT": "(%d Gol Fark)", "SAME_TEAM_WARN": "Aynı iki takım karşı karşıya getirilemez!", "PRO_UPGRADE_TITLE": "ELİT KULÜP'E KATIL", "LEADERBOARD_LOCAL_TITLE": "Skor Kartın",
		"LEADERBOARD_GLOBAL_TITLE": "Google Play Games Dünya Sıralaması",
		"LEAGUE_TURKEY": "Türkiye Ligi", "LEAGUE_NATIONAL": "Milli Takımlar", "LEAGUE_ENGLAND": "İngiltere Ligi", "LEAGUE_SPAIN": "İspanya Ligi",
		"LEAGUE_GERMANY": "Almanya Ligi", "LEAGUE_ITALY": "İtalya Ligi", "LEAGUE_FRANCE": "Fransa Ligi",
		"LEAGUE_USA": "Amerika Ligi", "LEAGUE_SAUDI": "Suudi Arabistan Ligi", "LEAGUE_WORLD": "Dünya Kulüpleri",
		"LEAGUE_ALL": "Tüm Takımlar", "LEAGUE_SELECT": "Lig Seç...",
		"STATS_FORM": "Son 5 Maç", "STATS_CLEAN_SHEETS": "%d Maç Gol Yemedi",
		"STATS_TOTAL_GOALS": "Toplam Gol", "STATS_AVG_GOALS": "Maç Başı Gol",
		"STATS_SELECT_FAV_PROMPT": "Takımına özel rekorları ve detaylı istatistikleri görmek için favori takımını seç!",
		"STATS_CHOOSE_FAV_BTN": "FAVORİ TAKIM SEÇ",
		"DUR_SHORT": "Kısa", "DUR_NORMAL": "Normal", "DUR_LONG": "Uzun",
		"EARNED_REWARD": "+%s %s Kazandın!",
		"SQUAD_SUFFIX": "KADROSU", "TAP_TO_SWITCH_TEAM": "Takım değiştirmek için dokun",
		"SELECT_TEAM": "TAKIM SEÇ", "SEARCH_TEAM": "Takım ara...",
		"VIP_TITLE": "ELİT KULÜP ÜYESİ", "VIP_DESC": "Reklamsız Deneyim • Tüm Özel Kozmetikler & Sınırsız Maç Aktif",
		"HOUSE_AD_WHEEL_TITLE": "ŞANS ÇARKI",
		"HOUSE_AD_WHEEL_DESC": "Günün ücretsiz çevirmesini kullan, jetonları kap!",
		"HOUSE_AD_FAV_TITLE": "FAVORİ TAKIM & KARİYER",
		"HOUSE_AD_FAV_DESC": "Takımını seç, kupa ve gol istatistiklerini takip et!",
		"HOUSE_AD_PRO_TITLE": "ELİT KULÜP AYRICALIKLARI",
		"HOUSE_AD_PRO_DESC": "Reklamsız deneyim, tüm özel toplar, taçlar ve sınırsız maç hakkı!",
		"HOUSE_AD_QUEST_TITLE": "GÜNLÜK GÖREVLER",
		"HOUSE_AD_QUEST_DESC": "Günün görevlerini tamamla, ekstra jeton ödüllerini topla!",
		"HOUSE_AD_TIP1_TITLE": "MAÇ TAKTİĞİ: ÇEMBER AÇISI",
		"HOUSE_AD_TIP1_DESC": "Topu çember kenarlarına çarptırarak falso ver ve kaleciyi avla!",
		"HOUSE_AD_TIP2_TITLE": "KADRO KURUCU & KAPTAN",
		"HOUSE_AD_TIP2_DESC": "Takımının ilk 11'ini ve kaptanını belirle, sahaya kendi kadronla çık!",
		"HOUSE_AD_WEB_TITLE": "CANLI SIRALAMA: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Küresel liderlik tablosunu ve turnuva rekorlarını webden takip et!",
		"UPDATE_BANNER_FMT": "Yeni sürüm (v%s) yayında! Güncellemeyi indir.",
		"UPDATE_BTN": "GÜNCELLE",
		"OUR_GAMES_BTN": "Tüm Oyunlarımız",
		"OUR_GAMES_TITLE": "TÜM OYUNLARIMIZ",
		"OUR_GAMES_SUBTITLE": "EB Stüdyo oyun kataloğu",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "OYLA",
		"OUR_GAMES_OPEN_WEB": "WEB SİTESİ",
		"OUR_GAMES_COMING_SOON": "YAKINDA",
		"OUR_GAMES_STUDIO_BTN": "ZİYARET ET",
		"OUR_GAMES_MORE_SOON": "Yeni EB Stüdyo oyunları yakında burada olacak.",
		"SHOP_FREE_GIFT": "HEDİYE AL (+50 Jeton)",
		"FREE_GIFT_TITLE": "HEDİYE JETON!",
		"WHEEL_EXTRA_REMAINING": "Kalan Ekstra Hak",
		"WHEEL_EXTRA_READY": "Ekstra ücretsiz çevirme hazır!",
		"WHEEL_NEXT_SPIN_PREFIX": "Sonraki Çevirme: ",
		"UNLIMITED_MATCHES_LABEL": "SINIRSIZ MAÇ"
	},
	"ENG": {
		"TUTORIAL_TITLE_1": "WELCOME!",
		"TUTORIAL_DESC_1": "Welcome to Bol Gol Futbol!\nSelect leagues and pick the two teams for your matchup. Set your favorite club right here!",
		"TUTORIAL_TITLE_2": "LANGUAGE & QUICK MENU",
		"TUTORIAL_DESC_2": "Switch the game language instantly at top-left.\nTap the top-right menu for Squad Builder to create custom lineups, edit player names, and access settings!",
		"TUTORIAL_TITLE_3": "STATS, SHOP & COINS",
		"TUTORIAL_DESC_3": "Use the bottom navigation bar to review match stats and browse the Shop.\n\nCoins: Earn coins by winning matches, watching videos, spinning the wheel, or completing quests. Spend coins on ball skins, crowns, and match entries!\n\nHit the pitch and have fun!",
		"TUTORIAL_BTN_NEXT": "NEXT ➔",
		"TUTORIAL_BTN_FINISH": "LET'S PLAY!",
		"TUTORIAL_BTN_SKIP": "SKIP",
		"TUTORIAL_MENU_ITEM": "Guide",
		"TUTORIAL_STEP_FMT": "STEP %d / 3",
		"TEAM_SELECTION": "TEAM SELECTION", "SETTINGS": "SETTINGS",
		"HOME": "HOME", "AWAY": "AWAY", "SEARCH": "Search Team...",
		"START_MATCH": "START MATCH", "LANG_BTN": "ENG", "CLOSE": "CLOSE", "SAVE": "SAVE",
		"LBL_MASTER": "MASTER VOL", "LBL_MENU_MUSIC": "MENU MUSIC", "LBL_STADIUM": "STADIUM", "LBL_MUSIC": "GOAL MUSIC", "LBL_SFX": "SFX VOL",
		"LBL_THEME": "SELECT THEME", "LBL_SHAKE": "SCREEN SHAKE", "LBL_VIBRATION": "VIBRATION", "LBL_ANALYTICS": "ANONYMOUS ANALYTICS", "LBL_NOTIFICATIONS": "MATCH ALERTS", "LBL_SPEED": "MATCH DURATION",
		"SEC_THEME": "THEME", "SEC_GAME": "GAME SETTINGS", "SEC_AUDIO": "AUDIO SETTINGS",
		"STATS_TITLE": "STATISTICS", "SHOP_TITLE": "SHOP",
		"STATS_NO_DATA": "No matches played yet.\nPlay a match and your stats will appear here!",
		"STATS_RECENT": "Recent Matches", "STATS_TOTAL": "Total Matches",
		"STATS_HOME_W": "Home Wins", "STATS_AWAY_W": "Away Wins",
		"STATS_DRAW": "Draws", "STATS_MOST_GOALS": "Most Goals", "STATS_BIGGEST_WIN": "Biggest Win",
		"SHOP_COSMETICS": "COSMETICS", "SHOP_BALL_SKINS": "Ball Skins",
		"PRO_PASS_TITLE": "ELITE CLUB",
		"SHOP_BUY": "%s — BUY NOW", "SHOP_CANCEL": "CANCEL",
		"SHOP_PRO_DESC": "Ad-free & offline play, all custom themes, balls, crowns and unlimited matches",
		"REPLAY_ASK": "Are you sure you want to replay the exact same match?",
		"RANDOM": "RANDOM",
		"AD_COOLDOWN_WAIT": "Please wait: %02d:%02d",
		"SHOP_WATCH_AD": "WATCH VIDEO (+100 Coins)", "SHOP_EQUIPPED": "EQUIPPED", "SHOP_EQUIP": "EQUIP",
		"SKIN_CLASSIC": "Classic", "SKIN_GOLD": "Gold", "SKIN_NEON": "Neon", 
		"SKIN_CHROME": "Chrome", "SKIN_LAVA": "Lava", "SKIN_ICE": "Ice", "SKIN_OBSIDIAN": "Obsidian",
		"FAV_YOURS": "Your Favorite", "FAV_MAKE": "Make Favorite",
		"FAV_CONFIRM_TITLE": "Change Favorite Team",
		"FAV_CONFIRM_DESC": "Are you sure you want to change your favorite team to \"%s\"?",
		"CONFIRM_YES": "CONFIRM",
		"CURRENCY": "Coins",
		"FAV_STATS_PLAYED": "Matches Played",
		"FAV_STATS_WINRATE": "Win Rate",
		"FAV_STATS_GOALS_FOR": "Goals (For / Ag.)",
		"FAV_STATS_GOALS_AGAINST": "Goals Conceded",
		"FAV_STATS_BIGGEST_WIN": "Biggest Win",
		"FAV_STATS_BIGGEST_LOSS": "Biggest Loss",
		"FAV_STATS_CARDS": "Cards",
		"ON": "ON", "OFF": "OFF",
		"STATS_GENERAL": "GENERAL STATS", "STATS_TEAM": "%s STATS",
		"GOALS_DIFF_LABEL": "Diff: %+d",
		"FAV_STATS_YELLOW_CARDS": "Yellow Cards", "FAV_STATS_RED_CARDS": "Red Cards",
		"PLAYER_LIST_TITLE": "PLAYER LIST", "PLAYER_LIST_BTN": "Player Squad",
		"NO_FAV_TEAM_WARN": "No Favorite Team Selected",
		"MAX_CHAR_WARN": "Maximum 20 characters!", "ADD_PLAYER": "+ ADD PLAYER",
		"PRO_ACTIVE": "ELITE ACTIVE", "PRO_OFF": "TURN OFF ELITE", "PRO_OFF_TOAST": "ELITE CLUB DEACTIVATED", "RESTORE_PURCHASES": "Restore Purchases",
		"PRIVACY_POLICY": "Privacy Policy", "PRIVACY_TITLE": "PRIVACY POLICY", "AD_PRIVACY_OPTIONS": "Ad & Privacy Settings", "AD_PRIVACY_UNAVAILABLE": "Privacy preferences are managed automatically for your region.",
		"RESTORE_CHECK": "Checking purchases...", "RESTORE_SUCCESS": "Purchases restored!",
		"RESTORE_NONE": "No active purchases found on this account.", "RESTORE_UNAVAILABLE": "Could not connect to Google Play Store. Please check your connection.",
		"AD_FREE_TITLE": "AD-FREE GAME", "AD_FREE_DESC": "Remove banner & interstitial ads forever + play offline", "AD_FREE_ACTIVE": "AD-FREE ACTIVE",
		"AD_FREE_CONFIRM_COINS": "Spend 10,000 Coins to permanently remove banner and interstitial ads?", "AD_FREE_UNLOCKED_TOAST": "Ad-Free Game permanently unlocked!", "AD_FREE_NOT_ENOUGH_COINS": "Not enough coins! (10,000 Coins needed)",
		"CLOUD_RESTORED_TOAST": "Your Google Play stats and progress have been restored!", "CONNECT_GOOGLE_PLAY_BTN": "Sign in with Google Play",
		"STATS_FAV_EMPTY_TITLE": "SET YOUR FAVORITE TEAM",
		"EXIT_CONFIRM": "Are you sure you want to exit?", "EXIT_TITLE": "EXIT", "SEC_ACCOUNT": "ACCOUNT & PRIVACY", "SWITCH_ACCOUNT_BTN": "Switch Account",
		"SHOP_HATS": "Crowns & Accessories", "HAT_KINGS_CROWN": "King's Crown", "HAT_QUEENS_CROWN": "Queen's Crown",
		"HAT_VIKING": "Viking Helmet", "HAT_MAGIC": "Magic Hat", "HAT_PLAYER_MASK": "Player Mask",
		"HAT_NONE": "No Crown", "HAT_FAV_NOTICE": "Crowns only appear on your favorite team's ball.",
		"SHOP_UNEQUIP": "UNEQUIP", "NEED_MORE_COINS": "Insufficient Coins!",
		"ACHIEVEMENTS_BTN": "Google Play Achievements", "PLAY_LEADERBOARDS_BTN": "Google Play Leaderboards", "AD_PREPARING": "Ad is preparing, please try again in a few seconds...",
		"DAILY_QUESTS_TITLE": "DAILY QUESTS", "DAILY_QUESTS_BTN": "Daily Quests",
		"QUEST_CLAIM": "CLAIM", "QUEST_CLAIMED": "CLAIMED", "QUEST_IN_PROGRESS": "In Progress",
		"LUCKY_WHEEL_TITLE": "LUCKY WHEEL", "LUCKY_WHEEL_BTN": "Lucky Wheel",
		"LUCKY_WHEEL_SPIN": "SPIN", "LUCKY_WHEEL_FREE": "FREE SPIN", "LUCKY_WHEEL_AD": "WATCH AD & SPIN",
		"LUCKY_WHEEL_NO_SPINS": "No spins left today! Come back tomorrow.",
		"LEADERBOARD_TITLE": "LEADERBOARD", "LEADERBOARD_BTN": "Leaderboard",
		"LEADERBOARD_PLAYER": "Player - Team", "LEADERBOARD_GOALS": "Total Goals", "LEADERBOARD_RANK": "Rank",
		"QUEST_PROGRESS": "Progress", "QUEST_REWARD": "Reward", "REMAINING_AD_SPINS": "Remaining Ad Spins",
		"LEADERBOARD_OPEN": "VIEW GLOBAL LEADERBOARD", "LEADERBOARD_SYNC": "SYNC SCORE",
		"LEADERBOARD_HINT": "Join Google Play Games global leaderboard and compete worldwide!",
		"GOALS_SUFFIX": "Goals", "STATS_DIFF_FORMAT": "(%d Goal Diff)", "SAME_TEAM_WARN": "The same team cannot play against itself!", "PRO_UPGRADE_TITLE": "JOIN ELITE CLUB", "LEADERBOARD_LOCAL_TITLE": "Your Scorecard",
		"LEADERBOARD_GLOBAL_TITLE": "Google Play Games Global Leaderboard",
		"LEAGUE_TURKEY": "Turkish League", "LEAGUE_NATIONAL": "National Teams", "LEAGUE_ENGLAND": "English League", "LEAGUE_SPAIN": "Spanish League",
		"LEAGUE_GERMANY": "German League", "LEAGUE_ITALY": "Italian League", "LEAGUE_FRANCE": "French League",
		"LEAGUE_USA": "American League", "LEAGUE_SAUDI": "Saudi League", "LEAGUE_WORLD": "World Clubs",
		"LEAGUE_ALL": "All Teams", "LEAGUE_SELECT": "Select League...",
		"STATS_FORM": "Last 5 Matches", "STATS_CLEAN_SHEETS": "%d Clean Sheets",
		"STATS_TOTAL_GOALS": "Total Goals", "STATS_AVG_GOALS": "Goals Per Match",
		"STATS_SELECT_FAV_PROMPT": "Select your favorite team to track custom records and deep stats!",
		"STATS_CHOOSE_FAV_BTN": "SELECT FAVORITE TEAM",
		"DUR_SHORT": "Short", "DUR_NORMAL": "Normal", "DUR_LONG": "Long",
		"EARNED_REWARD": "Earned +%s %s!",
		"SQUAD_SUFFIX": "SQUAD", "TAP_TO_SWITCH_TEAM": "Tap to switch team",
		"SELECT_TEAM": "SELECT TEAM", "SEARCH_TEAM": "Search team...",
		"VIP_TITLE": "ELITE CLUB MEMBER", "VIP_DESC": "Ad-Free Experience • All Custom Cosmetics & Unlimited Matches",
		"HOUSE_AD_WHEEL_TITLE": "LUCKY WHEEL",
		"HOUSE_AD_WHEEL_DESC": "Claim your daily free spin and collect coins!",
		"HOUSE_AD_FAV_TITLE": "FAVORITE TEAM & STATS",
		"HOUSE_AD_FAV_DESC": "Pick your favorite team, track deep stats & records!",
		"HOUSE_AD_PRO_TITLE": "ELITE CLUB PRIVILEGES",
		"HOUSE_AD_PRO_DESC": "Ad-free play, all custom balls, crowns & unlimited matches!",
		"HOUSE_AD_QUEST_TITLE": "DAILY QUESTS",
		"HOUSE_AD_QUEST_DESC": "Complete daily quests and earn bonus coins!",
		"HOUSE_AD_TIP1_TITLE": "MATCH TACTIC: ARENA REBOUND",
		"HOUSE_AD_TIP1_DESC": "Bank shots off the arena curve to curve the ball past the keeper!",
		"HOUSE_AD_TIP2_TITLE": "SQUAD BUILDER & CAPTAIN",
		"HOUSE_AD_TIP2_DESC": "Customize your team's starting lineup & captain to play your way!",
		"HOUSE_AD_WEB_TITLE": "LIVE LEADERBOARD: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Check global live rankings and tournament records online!",
		"UPDATE_BANNER_FMT": "New update (v%s) is live!",
		"UPDATE_BTN": "UPDATE",
		"OUR_GAMES_BTN": "Our Games",
		"OUR_GAMES_TITLE": "OUR GAMES",
		"OUR_GAMES_SUBTITLE": "EB Stüdyo game catalog",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "RATE APP",
		"OUR_GAMES_OPEN_WEB": "WEBSITE",
		"OUR_GAMES_COMING_SOON": "COMING SOON",
		"OUR_GAMES_STUDIO_BTN": "VISIT",
		"OUR_GAMES_MORE_SOON": "More EB Stüdyo games will appear here soon.",
		"SHOP_FREE_GIFT": "FREE GIFT (+50 Coins)",
		"FREE_GIFT_TITLE": "FREE GIFT!",
		"WHEEL_EXTRA_REMAINING": "Remaining Free Spins",
		"WHEEL_EXTRA_READY": "Extra free spin is ready!",
		"WHEEL_NEXT_SPIN_PREFIX": "Next Spin in: ",
		"UNLIMITED_MATCHES_LABEL": "UNLIMITED MATCHES"
	},
	"ESP": {
		"TUTORIAL_TITLE_1": "¡BIENVENIDO!",
		"TUTORIAL_DESC_1": "¡Bienvenido a Bol Gol Futbol!\nElige las ligas y selecciona los dos equipos para tu partido. ¡Define tu club favorito aquí mismo!",
		"TUTORIAL_TITLE_2": "IDIOMA Y MENÚ RÁPIDO",
		"TUTORIAL_DESC_2": "Cambia el idioma al instante arriba a la izquierda.\n¡Abre el menú superior derecho para el Creador de Plantillas, editar nombres y configurar ajustes!",
		"TUTORIAL_TITLE_3": "ESTADÍSTICAS, TIENDA Y MONEDAS",
		"TUTORIAL_DESC_3": "Usa la barra inferior para ver tus estadísticas y visitar la Tienda.\n\nMonedas: Gana monedas ganando partidos, viendo videos, girando la ruleta o con misiones. ¡Úsalas para balones, coronas y entradas!\n\n¡Entra a la cancha y disfruta!",
		"TUTORIAL_BTN_NEXT": "SIGUIENTE ➔",
		"TUTORIAL_BTN_FINISH": "¡A JUGAR!",
		"TUTORIAL_BTN_SKIP": "SALTAR",
		"TUTORIAL_MENU_ITEM": "Guía",
		"TUTORIAL_STEP_FMT": "PASO %d / 3",
		"TEAM_SELECTION": "SELECCIÓN DE EQUIPO", "SETTINGS": "AJUSTES",
		"HOME": "LOCAL", "AWAY": "VISITANTE", "SEARCH": "Buscar...",
		"START_MATCH": "INICIAR PARTIDO", "LANG_BTN": "ESP", "CLOSE": "CERRAR", "SAVE": "GUARDAR",
		"LBL_MASTER": "VOL MAESTRO", "LBL_MENU_MUSIC": "MÚSICA DEL MENÚ", "LBL_STADIUM": "ESTADIO", "LBL_MUSIC": "MÚSICA", "LBL_SFX": "EFECTOS",
		"LBL_THEME": "TEMA", "LBL_SHAKE": "VIBRACIÓN", "LBL_VIBRATION": "VIBRACIÓN", "LBL_ANALYTICS": "ANALÍTICA ANÓNIMA", "LBL_NOTIFICATIONS": "ALERTAS DE PARTIDO", "LBL_SPEED": "DURACIÓN",
		"SEC_THEME": "TEMA", "SEC_GAME": "AJUSTES DE JUEGO", "SEC_AUDIO": "AUDIO",
		"STATS_TITLE": "ESTADÍSTICAS", "SHOP_TITLE": "TIENDA",
		"STATS_NO_DATA": "Aún no hay partidos.\n¡Juega un partido y tus estadísticas aparecerán aquí!",
		"STATS_RECENT": "Partidos Recientes", "STATS_TOTAL": "Total Partidos",
		"STATS_HOME_W": "Victorias (Local)", "STATS_AWAY_W": "Vic. (Visitante)",
		"STATS_DRAW": "Empates", "STATS_MOST_GOALS": "Más Goles", "STATS_BIGGEST_WIN": "Mayor Diferencia",
		"SHOP_COSMETICS": "COSMÉTICOS", "SHOP_BALL_SKINS": "Apariencias de Balón",
		"PRO_PASS_TITLE": "CLUB ÉLITE",
		"SHOP_BUY": "%s — COMPRAR", "SHOP_CANCEL": "CANCELAR",
		"SHOP_PRO_DESC": "Experiencia sin anuncios y sin conexión, todos los temas, balones, coronas y partidos ilimitados",
		"REPLAY_ASK": "¿Estás seguro de que quieres volver a jugar el mismo partido?",
		"RANDOM": "ALEATORIO",
		"AD_COOLDOWN_WAIT": "Por favor espera: %02d:%02d",
		"SHOP_WATCH_AD": "VER VIDEO (+100 Monedas)", "SHOP_EQUIPPED": "EQUIPADO", "SHOP_EQUIP": "EQUIPAR",
		"SKIN_CLASSIC": "Clásico", "SKIN_GOLD": "Oro", "SKIN_NEON": "Neón", 
		"SKIN_CHROME": "Cromo", "SKIN_LAVA": "Lava", "SKIN_ICE": "Hielo", "SKIN_OBSIDIAN": "Obsidiana",
		"FAV_YOURS": "Tu Favorito", "FAV_MAKE": "Hacer Favorito",
		"FAV_CONFIRM_TITLE": "Cambiar Equipo Favorito",
		"FAV_CONFIRM_DESC": "¿Estás seguro de que quieres cambiar tu equipo favorito a \"%s\"?",
		"CONFIRM_YES": "CONFIRMAR",
		"CURRENCY": "Monedas",
		"FAV_STATS_PLAYED": "Partidos Jugados",
		"FAV_STATS_WINRATE": "Tasa de Victorias",
		"FAV_STATS_GOALS_FOR": "Goles (Fav / Con)",
		"FAV_STATS_GOALS_AGAINST": "Goles en Contra",
		"FAV_STATS_BIGGEST_WIN": "Mayor Diferencia",
		"FAV_STATS_BIGGEST_LOSS": "Mayor Derrota",
		"FAV_STATS_CARDS": "Tarjetas",
		"ON": "ENCENDIDO", "OFF": "APAGADO",
		"STATS_GENERAL": "ESTADÍSTICAS GENERALES", "STATS_TEAM": "ESTADÍSTICAS DE %s",
		"GOALS_DIFF_LABEL": "Dif: %+d",
		"FAV_STATS_YELLOW_CARDS": "Tarjetas Amarillas", "FAV_STATS_RED_CARDS": "Tarjetas Rojas",
		"PLAYER_LIST_TITLE": "LISTA DE JUGADORES", "PLAYER_LIST_BTN": "Lista de Jugadores",
		"NO_FAV_TEAM_WARN": "Sin Equipo Favorito",
		"MAX_CHAR_WARN": "¡Máximo 20 caracteres!", "ADD_PLAYER": "+ AÑADIR JUGADOR",
		"PRO_ACTIVE": "ÉLITE ACTIVO", "PRO_OFF": "DESACTIVAR ÉLITE", "PRO_OFF_TOAST": "CLUB ÉLITE DESACTIVADO", "RESTORE_PURCHASES": "Restaurar Compras",
		"PRIVACY_POLICY": "Política de Privacidad", "PRIVACY_TITLE": "POLÍTICA DE PRIVACIDAD", "AD_PRIVACY_OPTIONS": "Privacidad y Anuncios", "AD_PRIVACY_UNAVAILABLE": "Las preferencias de privacidad se gestionan automáticamente en tu región.",
		"RESTORE_CHECK": "Comprobando compras...", "RESTORE_SUCCESS": "¡Compras restauradas!",
		"RESTORE_NONE": "No se encontraron compras activas en esta cuenta.", "RESTORE_UNAVAILABLE": "No se pudo conectar a Google Play Store. Comprueba tu conexión.",
		"AD_FREE_TITLE": "JUEGO SIN ANUNCIOS", "AD_FREE_DESC": "Elimina banners e intersticiales para siempre + juega sin conexión", "AD_FREE_ACTIVE": "SIN ANUNCIOS",
		"AD_FREE_CONFIRM_COINS": "¿Usar 10.000 Monedas para eliminar anuncios permanentemente?", "AD_FREE_UNLOCKED_TOAST": "¡Juego Sin Anuncios desbloqueado!", "AD_FREE_NOT_ENOUGH_COINS": "¡Monedas insuficientes! (Se requieren 10.000)",
		"CLOUD_RESTORED_TOAST": "¡Tus estadísticas y progreso de Google Play se han restaurado!", "CONNECT_GOOGLE_PLAY_BTN": "Conectar con Google Play",
		"STATS_FAV_EMPTY_TITLE": "ELIGE TU EQUIPO FAVORITO",
		"EXIT_CONFIRM": "¿Estás seguro de que quieres salir?", "EXIT_TITLE": "SALIR", "SEC_ACCOUNT": "CUENTA Y PRIVACIDAD", "SWITCH_ACCOUNT_BTN": "Cambiar Cuenta",
		"SHOP_HATS": "Coronas y Accesorios", "HAT_KINGS_CROWN": "Corona de Rey", "HAT_QUEENS_CROWN": "Corona de Reina",
		"HAT_VIKING": "Casco Vikingo", "HAT_MAGIC": "Sombrero Mágico", "HAT_PLAYER_MASK": "Máscara de Jugador",
		"HAT_NONE": "Sin Corona", "HAT_FAV_NOTICE": "Las coronas solo aparecen en el balón favorito.",
		"SHOP_UNEQUIP": "QUITAR", "NEED_MORE_COINS": "¡Monedas insuficientes!",
		"ACHIEVEMENTS_BTN": "Logros de Google Play", "PLAY_LEADERBOARDS_BTN": "Clasificación Google Play", "AD_PREPARING": "El anuncio se está preparando, por favor intenta en unos segundos...",
		"DAILY_QUESTS_TITLE": "MISIONES DIARIAS", "DAILY_QUESTS_BTN": "Misiones Diarias",
		"QUEST_CLAIM": "RECLAMAR", "QUEST_CLAIMED": "RECLAMADO", "QUEST_IN_PROGRESS": "En Progreso",
		"LUCKY_WHEEL_TITLE": "RULETA DE LA SUERTE", "LUCKY_WHEEL_BTN": "Ruleta",
		"LUCKY_WHEEL_SPIN": "GIRAR", "LUCKY_WHEEL_FREE": "GIRO GRATIS", "LUCKY_WHEEL_AD": "VER ANUNCIO & GIRAR",
		"LUCKY_WHEEL_NO_SPINS": "¡Sin giros hoy! Vuelve mañana.",
		"LEADERBOARD_TITLE": "TABLA DE CLASIFICACIÓN", "LEADERBOARD_BTN": "Clasificación",
		"LEADERBOARD_PLAYER": "Jugador - Equipo", "LEADERBOARD_GOALS": "Goles Totales", "LEADERBOARD_RANK": "Puesto",
		"QUEST_PROGRESS": "Progreso", "QUEST_REWARD": "Recompensa", "REMAINING_AD_SPINS": "Giros Restantes",
		"LEADERBOARD_OPEN": "VER CLASIFICACIÓN GLOBAL", "LEADERBOARD_SYNC": "SINCRONIZAR PUNTUACIÓN",
		"LEADERBOARD_HINT": "¡Únete a la clasificación global de Google Play Games y compite mundialmente!",
		"GOALS_SUFFIX": "Goles", "STATS_DIFF_FORMAT": "(Dif. %d Goles)", "SAME_TEAM_WARN": "¡El mismo equipo no puede enfrentarse a sí mismo!", "PRO_UPGRADE_TITLE": "ÚNETE AL CLUB ÉLITE", "LEADERBOARD_LOCAL_TITLE": "Tu Tarjeta de Puntuación",
		"LEADERBOARD_GLOBAL_TITLE": "Clasificación Global de Google Play Games",
		"LEAGUE_TURKEY": "Liga Turca", "LEAGUE_NATIONAL": "Selecciones", "LEAGUE_ENGLAND": "Liga Inglesa", "LEAGUE_SPAIN": "Liga Española",
		"LEAGUE_GERMANY": "Liga Alemana", "LEAGUE_ITALY": "Liga Italiana", "LEAGUE_FRANCE": "Liga Francesa",
		"LEAGUE_USA": "Liga Americana", "LEAGUE_SAUDI": "Liga Saudí", "LEAGUE_WORLD": "Clubes del Mundo",
		"LEAGUE_ALL": "Todos los Equipos", "LEAGUE_SELECT": "Elegir Liga...",
		"STATS_FORM": "Últimos 5 Partidos", "STATS_CLEAN_SHEETS": "%d Vallas Invictas",
		"STATS_TOTAL_GOALS": "Goles Totales", "STATS_AVG_GOALS": "Promedio de Goles",
		"STATS_SELECT_FAV_PROMPT": "¡Elige tu equipo favorito para seguir récords y estadísticas detalladas!",
		"STATS_CHOOSE_FAV_BTN": "ELEGIR EQUIPO",
		"DUR_SHORT": "Corto", "DUR_NORMAL": "Normal", "DUR_LONG": "Largo",
		"EARNED_REWARD": "¡Ganaste +%s %s!",
		"SQUAD_SUFFIX": "PLANTILLA", "TAP_TO_SWITCH_TEAM": "Toca para cambiar de equipo",
		"SELECT_TEAM": "SELECCIONAR EQUIPO", "SEARCH_TEAM": "Buscar equipo...",
		"VIP_TITLE": "MIEMBRO CLUB ÉLITE", "VIP_DESC": "Sin Anuncios • Todos los Cosméticos y Partidos Ilimitados",
		"HOUSE_AD_WHEEL_TITLE": "RULETA DE LA SUERTE",
		"HOUSE_AD_WHEEL_DESC": "¡Reclama tu giro gratis diario y gana monedas!",
		"HOUSE_AD_FAV_TITLE": "EQUIPO FAVORITO Y RÉCORDS",
		"HOUSE_AD_FAV_DESC": "¡Elige tu equipo favorito y sigue tus estadísticas!",
		"HOUSE_AD_PRO_TITLE": "PRIVILEGIOS CLUB ÉLITE",
		"HOUSE_AD_PRO_DESC": "¡Juego sin anuncios, todos los balones, coronas y partidos ilimitados!",
		"HOUSE_AD_QUEST_TITLE": "MISIONES DIARIAS",
		"HOUSE_AD_QUEST_DESC": "¡Completa las misiones de hoy y gana monedas extra!",
		"HOUSE_AD_TIP1_TITLE": "TÁCTICA: REBOTE EN LA CURVA",
		"HOUSE_AD_TIP1_DESC": "¡Usa la curvatura del estadio para dar efecto al balón y superar al portero!",
		"HOUSE_AD_TIP2_TITLE": "EDICIÓN DE PLANTILLA Y CAPITÁN",
		"HOUSE_AD_TIP2_DESC": "¡Define tu alineación titular y capitán para saltar al campo a tu estilo!",
		"HOUSE_AD_WEB_TITLE": "CLASIFICACIÓN EN VIVO: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "¡Sigue los récords mundiales y tablas de clasificación en la web!",
		"UPDATE_BANNER_FMT": "¡Nueva versión (v%s) disponible!",
		"UPDATE_BTN": "ACTUALIZAR",
		"OUR_GAMES_BTN": "Nuestros Juegos",
		"OUR_GAMES_TITLE": "NUESTROS JUEGOS",
		"OUR_GAMES_SUBTITLE": "Catálogo de juegos de EB Stüdyo",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "CALIFICAR",
		"OUR_GAMES_OPEN_WEB": "SITIO WEB",
		"OUR_GAMES_COMING_SOON": "PRÓXIMAMENTE",
		"OUR_GAMES_STUDIO_BTN": "VISITAR",
		"OUR_GAMES_MORE_SOON": "Pronto verás más juegos de EB Stüdyo aquí.",
		"SHOP_FREE_GIFT": "REGALO GRATIS (+50 Monedas)",
		"FREE_GIFT_TITLE": "¡REGALO GRATIS!",
		"WHEEL_EXTRA_REMAINING": "Giros Extra Restantes",
		"WHEEL_EXTRA_READY": "¡Giro gratis extra listo!",
		"WHEEL_NEXT_SPIN_PREFIX": "Próximo giro en: ",
		"UNLIMITED_MATCHES_LABEL": "PARTIDOS ILIMITADOS"
	},
	"POR": {
		"TUTORIAL_TITLE_1": "BEM-VINDO!",
		"TUTORIAL_DESC_1": "Bem-vindo ao Bol Gol Futbol!\nSelecione as ligas e escolha os dois times para a partida. Defina o seu clube favorito bem aqui!",
		"TUTORIAL_TITLE_2": "IDIOMA E MENU RÁPIDO",
		"TUTORIAL_DESC_2": "Mude o idioma instantaneamente no topo esquerdo.\nAbra o menu superior direito para o Criador de Elenco, editar nomes e acessar as definições!",
		"TUTORIAL_TITLE_3": "ESTATÍSTICAS, LOJA E MOEDAS",
		"TUTORIAL_DESC_3": "Use a barra inferior para ver estatísticas e visitar a Loja.\n\nMoedas: Ganhe moedas vencendo partidas, assistindo vídeos, girando a roleta ou com missões. Desbloqueie bolas, coroas e partidas!\n\nEntre em campo e divirta-se!",
		"TUTORIAL_BTN_NEXT": "AVANÇAR ➔",
		"TUTORIAL_BTN_FINISH": "JOGAR AGORA!",
		"TUTORIAL_BTN_SKIP": "PULAR",
		"TUTORIAL_MENU_ITEM": "Guia",
		"TUTORIAL_STEP_FMT": "PASSO %d / 3",
		"TEAM_SELECTION": "SELEÇÃO DE EQUIPA", "SETTINGS": "DEFINIÇÕES",
		"HOME": "CASA", "AWAY": "FORA", "SEARCH": "Pesquisar...",
		"START_MATCH": "INICIAR JOGO", "LANG_BTN": "POR", "CLOSE": "FECHAR", "SAVE": "GUARDAR",
		"LBL_MASTER": "VOL PRINCIPAL", "LBL_MENU_MUSIC": "MÚSICA DO MENU", "LBL_STADIUM": "ESTÁDIO", "LBL_MUSIC": "MÚSICA", "LBL_SFX": "EFEITOS",
		"LBL_THEME": "TEMA", "LBL_SHAKE": "VIBRAÇÃO", "LBL_VIBRATION": "VIBRAÇÃO", "LBL_ANALYTICS": "ANALÍTICA ANÓNIMA", "LBL_NOTIFICATIONS": "ALERTAS DE JOGO", "LBL_SPEED": "DURAÇÃO",
		"SEC_THEME": "TEMA", "SEC_GAME": "DEFINIÇÕES DE JOGO", "SEC_AUDIO": "ÁUDIO",
		"STATS_TITLE": "ESTATÍSTICAS", "SHOP_TITLE": "LOJA",
		"STATS_NO_DATA": "Ainda não há jogos.\nJogue uma partida e as suas estatísticas aparecerão aqui!",
		"STATS_RECENT": "Jogos Recentes", "STATS_TOTAL": "Total de Jogos",
		"STATS_HOME_W": "Vitórias (Casa)", "STATS_AWAY_W": "Vit. (Fora)",
		"STATS_DRAW": "Empates", "STATS_MOST_GOALS": "Mais Golos", "STATS_BIGGEST_WIN": "Maior Diferença",
		"SHOP_COSMETICS": "COSMÉTICOS", "SHOP_BALL_SKINS": "Visuais de Bola",
		"PRO_PASS_TITLE": "CLUBE ELITE",
		"SHOP_BUY": "%s — COMPRAR", "SHOP_CANCEL": "CANCELAR",
		"SHOP_PRO_DESC": "Experiência sem anúncios e offline, todos os temas, bolas, coroas e partidas ilimitadas",
		"REPLAY_ASK": "Tem certeza de que deseja jogar a mesma partida?",
		"RANDOM": "ALEATÓRIO",
		"AD_COOLDOWN_WAIT": "Por favor aguarde: %02d:%02d",
		"SHOP_WATCH_AD": "VER VÍDEO (+100 Moedas)", "SHOP_EQUIPPED": "EQUIPADO", "SHOP_EQUIP": "EQUIPAR",
		"SKIN_CLASSIC": "Clássico", "SKIN_GOLD": "Ouro", "SKIN_NEON": "Neon", 
		"SKIN_CHROME": "Cromo", "SKIN_LAVA": "Lava", "SKIN_ICE": "Gelo", "SKIN_OBSIDIAN": "Obsidiana",
		"FAV_YOURS": "O Seu Favorito", "FAV_MAKE": "Tornar Favorito",
		"FAV_CONFIRM_TITLE": "Alterar Equipa Favorita",
		"FAV_CONFIRM_DESC": "Tem certeza de que deseja alterar a sua equipa favorita para \"%s\"?",
		"CONFIRM_YES": "CONFIRMAR",
		"CURRENCY": "Moedas",
		"FAV_STATS_PLAYED": "Jogos Realizados",
		"FAV_STATS_WINRATE": "Taxa de Vitórias",
		"FAV_STATS_GOALS_FOR": "Golos (Pró / Con)",
		"FAV_STATS_GOALS_AGAINST": "Golos Sofridos",
		"FAV_STATS_BIGGEST_WIN": "Maior Diferença",
		"FAV_STATS_BIGGEST_LOSS": "Maior Derrota",
		"FAV_STATS_CARDS": "Cartões",
		"ON": "LIGADO", "OFF": "DESLIGADO",
		"STATS_GENERAL": "ESTATÍSTICAS GERAIS", "STATS_TEAM": "ESTATÍSTICAS DE %s",
		"GOALS_DIFF_LABEL": "Dif: %+d",
		"FAV_STATS_YELLOW_CARDS": "Cartões Amarelos", "FAV_STATS_RED_CARDS": "Cartões Vermelhos",
		"PLAYER_LIST_TITLE": "PLANTEL", "PLAYER_LIST_BTN": "Plantel",
		"NO_FAV_TEAM_WARN": "Nenhuma Equipa Favorita",
		"MAX_CHAR_WARN": "Máximo 20 caracteres!", "ADD_PLAYER": "+ ADICIONAR JUGADOR",
		"PRO_ACTIVE": "ELITE ATIVO", "PRO_OFF": "DESATIVAR ELITE", "PRO_OFF_TOAST": "CLUBE ELITE DESATIVADO", "RESTORE_PURCHASES": "Restaurar Compras",
		"PRIVACY_POLICY": "Política de Privacidade", "PRIVACY_TITLE": "POLÍTICA DE PRIVACIDADE", "AD_PRIVACY_OPTIONS": "Privacidade e Anúncios", "AD_PRIVACY_UNAVAILABLE": "As preferências de privacidade são geridas automaticamente na tua região.",
		"RESTORE_CHECK": "A verificar compras...", "RESTORE_SUCCESS": "Compras restauradas!",
		"RESTORE_NONE": "Nenhuma compra ativa encontrada nesta conta.", "RESTORE_UNAVAILABLE": "Não foi possível ligar à Google Play Store. Verifique a sua ligação.",
		"AD_FREE_TITLE": "JOGO SEM ANÚNCIOS", "AD_FREE_DESC": "Remove banners e intersticiais para sempre + jogue offline", "AD_FREE_ACTIVE": "SEM ANÚNCIOS",
		"AD_FREE_CONFIRM_COINS": "Usar 10.000 Moedas para remover anúncios permanentemente?", "AD_FREE_UNLOCKED_TOAST": "Jogo Sem Anúncios desbloqueado!", "AD_FREE_NOT_ENOUGH_COINS": "Moedas insuficientes! (10.000 necessárias)",
		"CLOUD_RESTORED_TOAST": "As suas estatísticas e progresso do Google Play foram restaurados!", "CONNECT_GOOGLE_PLAY_BTN": "Ligar ao Google Play",
		"STATS_FAV_EMPTY_TITLE": "ESCOLHA A SUA EQUIPA FAVORITA",
		"EXIT_CONFIRM": "Tem certeza de que deseja sair?", "EXIT_TITLE": "SAIR", "SEC_ACCOUNT": "CONTA E PRIVACIDADE", "SWITCH_ACCOUNT_BTN": "Trocar Conta",
		"SHOP_HATS": "Coroas e Acessórios", "HAT_KINGS_CROWN": "Coroa de Rei", "HAT_QUEENS_CROWN": "Coroa de Rainha",
		"HAT_VIKING": "Capacete Viking", "HAT_MAGIC": "Chapéu Mágico", "HAT_PLAYER_MASK": "Máscara de Jogador",
		"HAT_NONE": "Sem Coroa", "HAT_FAV_NOTICE": "As coroas só aparecem na bola favorita.",
		"SHOP_UNEQUIP": "REMOVER", "NEED_MORE_COINS": "Moedas insuficientes!",
		"ACHIEVEMENTS_BTN": "Conquistas do Google Play", "PLAY_LEADERBOARDS_BTN": "Ranking Google Play", "AD_PREPARING": "O anúncio está a preparar-se, tente novamente em algun segundos...",
		"DAILY_QUESTS_TITLE": "MISSÕES DIÁRIAS", "DAILY_QUESTS_BTN": "Missões Diárias",
		"QUEST_CLAIM": "RESCATAR", "QUEST_CLAIMED": "RESCATADO", "QUEST_IN_PROGRESS": "Em Progresso",
		"LUCKY_WHEEL_TITLE": "RODA DA SORTE", "LUCKY_WHEEL_BTN": "Roda da Sorte",
		"LUCKY_WHEEL_SPIN": "GIRAR", "LUCKY_WHEEL_FREE": "GIRO GRÁTIS", "LUCKY_WHEEL_AD": "VER ANÚNCIO & GIRAR",
		"LUCKY_WHEEL_NO_SPINS": "Sem giros hoje! Volte amanhã.",
		"LEADERBOARD_TITLE": "TABELA DE LIDERANÇA", "LEADERBOARD_BTN": "Liderança",
		"LEADERBOARD_PLAYER": "Jogador - Equipa", "LEADERBOARD_GOALS": "Golos Totais", "LEADERBOARD_RANK": "Posição",
		"QUEST_PROGRESS": "Progresso", "QUEST_REWARD": "Recompensa", "REMAINING_AD_SPINS": "Giros Restantes",
		"LEADERBOARD_OPEN": "VER CLASSIFICAÇÃO GLOBAL", "LEADERBOARD_SYNC": "SINCRONIZAR PONTUAÇÃO",
		"LEADERBOARD_HINT": "Junte-se à classificação global do Google Play Games e compita mundialmente!",
		"GOALS_SUFFIX": "Golos", "STATS_DIFF_FORMAT": "(Dif. %d Golos)", "SAME_TEAM_WARN": "A mesma equipa não pode jogar contra si mesma!", "PRO_UPGRADE_TITLE": "ENTRE NO CLUBE ELITE", "LEADERBOARD_LOCAL_TITLE": "O Seu Cartão de Pontuação",
		"LEADERBOARD_GLOBAL_TITLE": "Classificação Global do Google Play Games",
		"LEAGUE_TURKEY": "Liga Turca", "LEAGUE_NATIONAL": "Seleções", "LEAGUE_ENGLAND": "Liga Inglesa", "LEAGUE_SPAIN": "Liga Espanhola",
		"LEAGUE_GERMANY": "Liga Alemã", "LEAGUE_ITALY": "Liga Italiana", "LEAGUE_FRANCE": "Liga Francesa",
		"LEAGUE_USA": "Liga Americana", "LEAGUE_SAUDI": "Liga Saudita", "LEAGUE_WORLD": "Clubes do Mundo",
		"LEAGUE_ALL": "Todas as Equipas", "LEAGUE_SELECT": "Escolher Liga...",
		"STATS_FORM": "Últimos 5 Jogos", "STATS_CLEAN_SHEETS": "%d Jogos sem Sofrer Gol",
		"STATS_TOTAL_GOALS": "Golos Totais", "STATS_AVG_GOALS": "Média de Golos",
		"STATS_SELECT_FAV_PROMPT": "Escolha a sua equipa favorita para acompanhar recordes e estatísticas!",
		"STATS_CHOOSE_FAV_BTN": "ESCOLHER EQUIPA",
		"DUR_SHORT": "Curto", "DUR_NORMAL": "Normal", "DUR_LONG": "Longo",
		"EARNED_REWARD": "Ganhou +%s %s!",
		"SQUAD_SUFFIX": "PLANTEL", "TAP_TO_SWITCH_TEAM": "Toque para mudar de equipa",
		"SELECT_TEAM": "SELECIONAR EQUIPA", "SEARCH_TEAM": "Pesquisar equipa...",
		"VIP_TITLE": "MEMBRO CLUBE ELITE", "VIP_DESC": "Sem Anúncios • Todos os Cosméticos e Partidas Ilimitadas",
		"HOUSE_AD_WHEEL_TITLE": "RODA DA SORTE",
		"HOUSE_AD_WHEEL_DESC": "Resgate o seu giro grátis diário e ganhe moedas!",
		"HOUSE_AD_FAV_TITLE": "EQUIPA FAVORITA E RECORDES",
		"HOUSE_AD_FAV_DESC": "Escolha a sua equipa favorita e acompanhe estatísticas!",
		"HOUSE_AD_PRO_TITLE": "PRIVILÉGIOS CLUBE ELITE",
		"HOUSE_AD_PRO_DESC": "Jogo sem anúncios, todas as bolas, coroas e partidas ilimitadas!",
		"HOUSE_AD_QUEST_TITLE": "MISSÕES DIÁRIAS",
		"HOUSE_AD_QUEST_DESC": "Complete as missões de hoje e ganhe moedas extras!",
		"HOUSE_AD_TIP1_TITLE": "TÁTICA: RESSALTO NA CURVA",
		"HOUSE_AD_TIP1_DESC": "Use a curva da arena para dar efeito à bola e surpreender o guarda-redes!",
		"HOUSE_AD_TIP2_TITLE": "EDIÇÃO DE PLANTEL E CAPITÃO",
		"HOUSE_AD_TIP2_DESC": "Defina o onze titular e o capitão da equipa para jogar à sua maneira!",
		"HOUSE_AD_WEB_TITLE": "CLASSIFICAÇÃO ONLINE: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Acompanhe recordes mundiais e tabelas em tempo real na web!",
		"UPDATE_BANNER_FMT": "Nova versão (v%s) disponível!",
		"UPDATE_BTN": "ATUALIZAR",
		"OUR_GAMES_BTN": "Nossos Jogos",
		"OUR_GAMES_TITLE": "NOSSOS JOGOS",
		"OUR_GAMES_SUBTITLE": "Catálogo de jogos do EB Stüdyo",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "AVALIAR",
		"OUR_GAMES_OPEN_WEB": "SITE",
		"OUR_GAMES_COMING_SOON": "EM BREVE",
		"OUR_GAMES_STUDIO_BTN": "VISITAR",
		"OUR_GAMES_MORE_SOON": "Mais jogos do EB Stüdyo aparecerão aqui em breve.",
		"SHOP_FREE_GIFT": "PRESENTE GRÁTIS (+50 Moedas)",
		"FREE_GIFT_TITLE": "PRESENTE GRÁTIS!",
		"WHEEL_EXTRA_REMAINING": "Rodadas Extra Restantes",
		"WHEEL_EXTRA_READY": "Rodada grátis extra pronta!",
		"WHEEL_NEXT_SPIN_PREFIX": "Próxima rodada em: ",
		"UNLIMITED_MATCHES_LABEL": "PARTIDAS ILIMITADAS"
	},
	"ITA": {
		"TUTORIAL_TITLE_1": "BENVENUTO!",
		"TUTORIAL_DESC_1": "Benvenuto a Bol Gol Futbol!\nSeleziona i campionati e scegli le due squadre per la partita. Imposta la tua squadra del cuore qui!",
		"TUTORIAL_TITLE_2": "LINGUA & MENU RAPIDO",
		"TUTORIAL_DESC_2": "Cambia lingua istantaneamente in alto a sinistra.\nApri il menu in alto a destra per il Creatore Rosa, modificare i nomi e accedere alle impostazioni!",
		"TUTORIAL_TITLE_3": "STATISTICHE, NEGOZIO & MONETE",
		"TUTORIAL_DESC_3": "Usa la barra in basso per consultare le statistiche e visitare il Negozio.\n\nMonete: Guadagna monete vincendo partite, guardando video, girando la ruota o completando missioni. Usale per palloni, corone e partite!\n\nScendi in campo e divertiti!",
		"TUTORIAL_BTN_NEXT": "AVANTI ➔",
		"TUTORIAL_BTN_FINISH": "INIZIA ORA!",
		"TUTORIAL_BTN_SKIP": "SALTA",
		"TUTORIAL_MENU_ITEM": "Guida",
		"TUTORIAL_STEP_FMT": "PASSO %d / 3",
		"TEAM_SELECTION": "SELEZIONE SQUADRA", "SETTINGS": "IMPOSTAZIONI",
		"HOME": "CASA", "AWAY": "TRASFERTA", "SEARCH": "Cerca Squadra...",
		"START_MATCH": "INIZIA PARTITA", "LANG_BTN": "ITA", "CLOSE": "CHIUDI", "SAVE": "SALVA",
		"LBL_MASTER": "VOLUME GENERALE", "LBL_MENU_MUSIC": "MUSICA MENU", "LBL_STADIUM": "STADIO", "LBL_MUSIC": "MUSICA GOL", "LBL_SFX": "EFFETTI",
		"LBL_THEME": "TEMA", "LBL_SHAKE": "VIBRAZIONE SCHERMO", "LBL_VIBRATION": "VIBRAZIONE", "LBL_ANALYTICS": "ANALITICA ANONIMA", "LBL_NOTIFICATIONS": "AVVISI PARTITE", "LBL_SPEED": "DURATA PARTITA",
		"SEC_THEME": "TEMA", "SEC_GAME": "IMPOSTAZIONI DI GIOCO", "SEC_AUDIO": "AUDIO",
		"STATS_TITLE": "STATISTICHE", "SHOP_TITLE": "NEGOZIO",
		"STATS_NO_DATA": "Nessuna partita giocata.\nGioca una partita e le tue statistiche appariranno qui!",
		"STATS_RECENT": "Partite Recenti", "STATS_TOTAL": "Partite Totali",
		"STATS_HOME_W": "Vittorie (Casa)", "STATS_AWAY_W": "Vittorie (Trasf.)",
		"STATS_DRAW": "Pareggi", "STATS_MOST_GOALS": "Più Gol", "STATS_BIGGEST_WIN": "Miglior Vittoria",
		"SHOP_COSMETICS": "COSMETICI", "SHOP_BALL_SKINS": "Aspetti Pallone",
		"PRO_PASS_TITLE": "CLUB ÉLITE",
		"SHOP_BUY": "%s — ACQUISTA", "SHOP_CANCEL": "ANNULLA",
		"SHOP_PRO_DESC": "Esperienza senza pubblicità e offline, tutti i temi, palloni, corone e partite illimitate",
		"REPLAY_ASK": "Sei sicuro di voler rigiocare la stessa partita?",
		"RANDOM": "CASUALE",
		"AD_COOLDOWN_WAIT": "Attendi: %02d:%02d",
		"SHOP_WATCH_AD": "GUARDA VIDEO (+100 Monete)", "SHOP_EQUIPPED": "IN USO", "SHOP_EQUIP": "USA",
		"SKIN_CLASSIC": "Classico", "SKIN_GOLD": "Oro", "SKIN_NEON": "Neon", 
		"SKIN_CHROME": "Cromo", "SKIN_LAVA": "Lava", "SKIN_ICE": "Ghiaccio", "SKIN_OBSIDIAN": "Ossidiana",
		"FAV_YOURS": "La Tua Preferita", "FAV_MAKE": "Imposta Preferita",
		"FAV_CONFIRM_TITLE": "Cambia Squadra Preferita",
		"FAV_CONFIRM_DESC": "Sei sicuro di voler cambiare la tua squadra preferita in \"%s\"?",
		"CONFIRM_YES": "CONFERMA",
		"CURRENCY": "Monete",
		"FAV_STATS_PLAYED": "Partite Giocate",
		"FAV_STATS_WINRATE": "Percentuale Vittorie",
		"FAV_STATS_GOALS_FOR": "Gol (Fatti / Subiti)",
		"FAV_STATS_GOALS_AGAINST": "Gol Subiti",
		"FAV_STATS_BIGGEST_WIN": "Miglior Vittoria",
		"FAV_STATS_BIGGEST_LOSS": "Peggior Sconfitta",
		"FAV_STATS_CARDS": "Cartellini",
		"ON": "ATTIVO", "OFF": "DISATTIVO",
		"STATS_GENERAL": "STATISTICHE GENERALI", "STATS_TEAM": "STATISTICHE DI %s",
		"GOALS_DIFF_LABEL": "Diff: %+d",
		"FAV_STATS_YELLOW_CARDS": "Cartellini Gialli", "FAV_STATS_RED_CARDS": "Cartellini Rossi",
		"PLAYER_LIST_TITLE": "ROSA", "PLAYER_LIST_BTN": "Rosa Giocatori",
		"NO_FAV_TEAM_WARN": "Nessuna Squadra Preferita",
		"MAX_CHAR_WARN": "Massimo 20 caratteri!", "ADD_PLAYER": "+ AGGIUNGI GIOCATORE",
		"PRO_ACTIVE": "ÉLITE ATTIVO", "PRO_OFF": "DISATTIVA ÉLITE", "PRO_OFF_TOAST": "CLUB ÉLITE DISATTIVATO", "RESTORE_PURCHASES": "Ripristina Acquisti",
		"PRIVACY_POLICY": "Informativa sulla Privacy", "PRIVACY_TITLE": "INFORMATIVA SULLA PRIVACY", "AD_PRIVACY_OPTIONS": "Privacy e Annunci", "AD_PRIVACY_UNAVAILABLE": "Le preferenze sulla privacy sono gestite automaticamente per la tua area.",
		"RESTORE_CHECK": "Verifica acquisti...", "RESTORE_SUCCESS": "Acquisti ripristinati!",
		"RESTORE_NONE": "Nessun acquisto attivo trovato su questo account.", "RESTORE_UNAVAILABLE": "Impossibile connettersi a Google Play Store. Controlla la connessione.",
		"AD_FREE_TITLE": "GIOCO SENZA PUBBLICITÀ", "AD_FREE_DESC": "Rimuovi banner e interstitial per sempre + gioca offline", "AD_FREE_ACTIVE": "SENZA PUBBLICITÀ",
		"AD_FREE_CONFIRM_COINS": "Usare 10.000 Monete per rimuovere gli annunci per sempre?", "AD_FREE_UNLOCKED_TOAST": "Gioco Senza Pubblicità sbloccato!", "AD_FREE_NOT_ENOUGH_COINS": "Monete insufficienti! (Servono 10.000)",
		"CLOUD_RESTORED_TOAST": "Statistiche e progressi di Google Play ripristinati!", "CONNECT_GOOGLE_PLAY_BTN": "Accedi con Google Play",
		"STATS_FAV_EMPTY_TITLE": "SCEGLI LA TUA SQUADRA PREFERITA",
		"EXIT_CONFIRM": "Sei sicuro di voler uscire?", "EXIT_TITLE": "ESCI", "SEC_ACCOUNT": "ACCOUNT E PRIVACY", "SWITCH_ACCOUNT_BTN": "Cambia Account",
		"SHOP_HATS": "Corone e Accessori", "HAT_KINGS_CROWN": "Corona del Re", "HAT_QUEENS_CROWN": "Corona della Regina",
		"HAT_VIKING": "Elmo Vichingo", "HAT_MAGIC": "Cappello Magico", "HAT_PLAYER_MASK": "Maschera da Giocatore",
		"HAT_NONE": "Nessuna Corona", "HAT_FAV_NOTICE": "Le corone appaiono solo sul pallone della squadra preferita.",
		"SHOP_UNEQUIP": "RIMUOVI", "NEED_MORE_COINS": "Monete insufficienti!",
		"ACHIEVEMENTS_BTN": "Obiettivi Google Play", "PLAY_LEADERBOARDS_BTN": "Classifiche Google Play", "AD_PREPARING": "Annuncio in preparazione, riprova tra qualche secondo...",
		"DAILY_QUESTS_TITLE": "MISSIONI GIORNALIERE", "DAILY_QUESTS_BTN": "Missioni Giornaliere",
		"QUEST_CLAIM": "RISCATTA", "QUEST_CLAIMED": "RISCATTATO", "QUEST_IN_PROGRESS": "In Corso",
		"LUCKY_WHEEL_TITLE": "RUOTA DELLA FORTUNA", "LUCKY_WHEEL_BTN": "Ruota della Fortuna",
		"LUCKY_WHEEL_SPIN": "GIRA", "LUCKY_WHEEL_FREE": "GIRO GRATIS", "LUCKY_WHEEL_AD": "GUARDA PUBBLICITÀ & GIRA",
		"LUCKY_WHEEL_NO_SPINS": "Nessun giro rimasto oggi! Torna domani.",
		"LEADERBOARD_TITLE": "CLASSIFICA", "LEADERBOARD_BTN": "Classifica",
		"LEADERBOARD_PLAYER": "Giocatore - Squadra", "LEADERBOARD_GOALS": "Gol Totali", "LEADERBOARD_RANK": "Posizione",
		"QUEST_PROGRESS": "Progresso", "QUEST_REWARD": "Ricompensa", "REMAINING_AD_SPINS": "Giri Pubblicitari Rimasti",
		"LEADERBOARD_OPEN": "VEDI CLASSIFICA MONDIALE", "LEADERBOARD_SYNC": "SINCRONIZZA PUNTEGGIO",
		"LEADERBOARD_HINT": "Unisciti alla classifica mondiale di Google Play Games e sfida gli altri giocatori!",
		"GOALS_SUFFIX": "Gol", "STATS_DIFF_FORMAT": "(Diff. %d Gol)", "SAME_TEAM_WARN": "La stessa squadra non può affrontare se stessa!", "PRO_UPGRADE_TITLE": "UNISCITI AL CLUB ÉLITE", "LEADERBOARD_LOCAL_TITLE": "La Tua Scheda Punteggio",
		"LEADERBOARD_GLOBAL_TITLE": "Classifica Globale Google Play Games",
		"LEAGUE_TURKEY": "Campionato Turco", "LEAGUE_NATIONAL": "Nazionali", "LEAGUE_ENGLAND": "Campionato Inglese", "LEAGUE_SPAIN": "Campionato Spagnolo",
		"LEAGUE_GERMANY": "Campionato Tedesco", "LEAGUE_ITALY": "Campionato Italiano", "LEAGUE_FRANCE": "Campionato Francese",
		"LEAGUE_USA": "Campionato Americano", "LEAGUE_SAUDI": "Campionato Saudita", "LEAGUE_WORLD": "Club Mondiali",
		"LEAGUE_ALL": "Tutte le Squadre", "LEAGUE_SELECT": "Seleziona Campionato...",
		"STATS_FORM": "Ultime 5 Partite", "STATS_CLEAN_SHEETS": "%d Partite con Porta Inviolata",
		"STATS_TOTAL_GOALS": "Gol Totali", "STATS_AVG_GOALS": "Media Gol a Partita",
		"STATS_SELECT_FAV_PROMPT": "Scegli la tua squadra preferita per visualizzare record e statistiche approfondite!",
		"STATS_CHOOSE_FAV_BTN": "SCEGLI SQUADRA PREFERITA",
		"DUR_SHORT": "Breve", "DUR_NORMAL": "Normale", "DUR_LONG": "Lunga",
		"EARNED_REWARD": "Hai guadagnato +%s %s!",
		"SQUAD_SUFFIX": "ROSA", "TAP_TO_SWITCH_TEAM": "Tocca per cambiare squadra",
		"SELECT_TEAM": "SELEZIONA SQUADRA", "SEARCH_TEAM": "Cerca squadra...",
		"VIP_TITLE": "MEMBRO CLUB ÉLITE", "VIP_DESC": "Senza Pubblicità • Tutti i Cosmetici e Partite Illimitate",
		"HOUSE_AD_WHEEL_TITLE": "RUOTA DELLA FORTUNA",
		"HOUSE_AD_WHEEL_DESC": "Riscatta il tuo giro gratis giornaliero e vinci monete!",
		"HOUSE_AD_FAV_TITLE": "SQUADRA PREFERITA E STATS",
		"HOUSE_AD_FAV_DESC": "Scegli la tua squadra e segui le tue statistiche!",
		"HOUSE_AD_PRO_TITLE": "PRIVILEGI CLUB ÉLITE",
		"HOUSE_AD_PRO_DESC": "Gioco senza pubblicità, tutti i palloni, corone e partite illimitate!",
		"HOUSE_AD_QUEST_TITLE": "MISSIONI GIORNALIERE",
		"HOUSE_AD_QUEST_DESC": "Completa le missioni di oggi e guadagna monete!",
		"HOUSE_AD_TIP1_TITLE": "TATTICA: RIMBALZO SULLA CURVA",
		"HOUSE_AD_TIP1_DESC": "Sfrutta la curva dello stadio per dare effetto alla palla e battere il portiere!",
		"HOUSE_AD_TIP2_TITLE": "GESTIONE SQUADRA E CAPITANO",
		"HOUSE_AD_TIP2_DESC": "Scegli l'undici titolare e il capitano della squadra per scendere in campo a modo tuo!",
		"HOUSE_AD_WEB_TITLE": "CLASSIFICA WEB LIVE: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Guarda i record mondiali e le classifiche globali in diretta sul web!",
		"UPDATE_BANNER_FMT": "Nuova versione (v%s) disponibile!",
		"UPDATE_BTN": "AGGIORNA",
		"OUR_GAMES_BTN": "I Nostri Giochi",
		"OUR_GAMES_TITLE": "I NOSTRI GIOCHI",
		"OUR_GAMES_SUBTITLE": "Catalogo giochi di EB Stüdyo",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "VALUTA",
		"OUR_GAMES_OPEN_WEB": "SITO WEB",
		"OUR_GAMES_COMING_SOON": "PRESTO",
		"OUR_GAMES_STUDIO_BTN": "VISITA",
		"OUR_GAMES_MORE_SOON": "Altri giochi di EB Stüdyo arriveranno presto qui.",
		"SHOP_FREE_GIFT": "REGALO GRATIS (+50 Monete)",
		"FREE_GIFT_TITLE": "REGALO GRATIS!",
		"WHEEL_EXTRA_REMAINING": "Giri Extra Rimasti",
		"WHEEL_EXTRA_READY": "Giro gratis extra pronto!",
		"WHEEL_NEXT_SPIN_PREFIX": "Prossimo giro tra: ",
		"UNLIMITED_MATCHES_LABEL": "PARTITE ILLIMITATE"
	},
	"RUS": {
		"TUTORIAL_TITLE_1": "ДОБРО ПОЖАЛОВАТЬ!",
		"TUTORIAL_DESC_1": "Добро пожаловать в Bol Gol Futbol!\nВыбирай лиги и две команды для матча, а также укажи свой любимый клуб прямо здесь!",
		"TUTORIAL_TITLE_2": "ЯЗЫК И БЫСТРОЕ МЕНЮ",
		"TUTORIAL_DESC_2": "Меняй язык игры мгновенно в левом верхнем углу.\nВ правом верхнем меню доступен Конструктор состава, имена игроков и настройки!",
		"TUTORIAL_TITLE_3": "СТАТИСТИКА, МАГАЗИН И МОНЕТЫ",
		"TUTORIAL_DESC_3": "В нижней панели смотри статистику матчей и заходи в Магазин.\n\nМонеты: зарабатывай их за победы, видео, колесо удачи и задания. Трать на скины мяча, короны и матчи!\n\nВыходи на поле и побеждай!",
		"TUTORIAL_BTN_NEXT": "ДАЛЕЕ ➔",
		"TUTORIAL_BTN_FINISH": "ИГРАТЬ!",
		"TUTORIAL_BTN_SKIP": "ПРОПУСТИТЬ",
		"TUTORIAL_MENU_ITEM": "Обучение",
		"TUTORIAL_STEP_FMT": "ШАГ %d / 3",
		"TEAM_SELECTION": "ВЫБОР КОМАНД", "SETTINGS": "НАСТРОЙКИ",
		"HOME": "ХОЗЯЕВА", "AWAY": "ГОСТИ", "SEARCH": "Поиск команды...",
		"START_MATCH": "НАЧАТЬ МАТЧ", "LANG_BTN": "RUS", "CLOSE": "ЗАКРЫТЬ", "SAVE": "СОХРАНИТЬ",
		"LBL_MASTER": "ОБЩАЯ ГРОМКОСТЬ", "LBL_MENU_MUSIC": "МУЗЫКА МЕНЮ", "LBL_STADIUM": "СТАДИОН", "LBL_MUSIC": "МУЗЫКА ГОЛА", "LBL_SFX": "ЭФФЕКТЫ",
		"LBL_THEME": "ВЫБОР ТЕМЫ", "LBL_SHAKE": "ТРЯСКА ЭКРАНА", "LBL_VIBRATION": "ВИБРАЦИЯ", "LBL_ANALYTICS": "АНОНИМ. АНАЛИТИКА", "LBL_NOTIFICATIONS": "УВЕДОМЛ. О МАТЧАХ", "LBL_SPEED": "ДЛИТЕЛЬНОСТЬ",
		"SEC_THEME": "ТЕМА", "SEC_GAME": "НАСТРОЙКИ ИГРЫ", "SEC_AUDIO": "ЗВУК",
		"STATS_TITLE": "СТАТИСТИКА", "SHOP_TITLE": "МАГАЗИН",
		"STATS_NO_DATA": "Матчи еще не сыграны.\nСыграй матч, и твоя статистика появится здесь!",
		"STATS_RECENT": "Последние матчи", "STATS_TOTAL": "Всего матчей",
		"STATS_HOME_W": "Победы (Дома)", "STATS_AWAY_W": "Победы (Гости)",
		"STATS_DRAW": "Ничьи", "STATS_MOST_GOALS": "Макс. голов", "STATS_BIGGEST_WIN": "Крупнейшая победа",
		"SHOP_COSMETICS": "КОСМЕТИКА", "SHOP_BALL_SKINS": "Скины мяча",
		"PRO_PASS_TITLE": "ЭЛИТ КЛУБ",
		"SHOP_BUY": "%s - КУПИТЬ", "SHOP_CANCEL": "ОТМЕНА",
		"SHOP_PRO_DESC": "Без рекламы и игра офлайн, все темы, мячи, короны и безлимит матчей",
		"REPLAY_ASK": "Уверен, что хочешь переиграть этот же матч?",
		"RANDOM": "СЛУЧАЙНО",
		"AD_COOLDOWN_WAIT": "Подождите: %02d:%02d",
		"SHOP_WATCH_AD": "СМОТРЕТЬ ВИДЕО (+100 Монет)", "SHOP_EQUIPPED": "ВЫБРАНО", "SHOP_EQUIP": "ВЫБРАТЬ",
		"SKIN_CLASSIC": "Классика", "SKIN_GOLD": "Золото", "SKIN_NEON": "Неон",
		"SKIN_CHROME": "Хром", "SKIN_LAVA": "Лава", "SKIN_ICE": "Лед", "SKIN_OBSIDIAN": "Обсидиан",
		"FAV_YOURS": "Любимый клуб", "FAV_MAKE": "В избранное",
		"FAV_CONFIRM_TITLE": "Сменить любимый клуб",
		"FAV_CONFIRM_DESC": "Сделать \"%s\" своей любимой командой?",
		"CONFIRM_YES": "ПОДТВЕРДИТЬ",
		"CURRENCY": "Монет",
		"FAV_STATS_PLAYED": "Сыграно матчей",
		"FAV_STATS_WINRATE": "Процент побед",
		"FAV_STATS_GOALS_FOR": "Забито / Пропущ.",
		"FAV_STATS_GOALS_AGAINST": "Пропущено голов",
		"FAV_STATS_BIGGEST_WIN": "Крупнейшая победа",
		"FAV_STATS_BIGGEST_LOSS": "Крупнейшее поражение",
		"FAV_STATS_CARDS": "Карточки",
		"ON": "ВКЛ", "OFF": "ВЫКЛ",
		"STATS_GENERAL": "ОБЩАЯ СТАТИСТИКА", "STATS_TEAM": "СТАТИСТИКА: %s",
		"GOALS_DIFF_LABEL": "Разница: %+d",
		"FAV_STATS_YELLOW_CARDS": "Желтые карточки", "FAV_STATS_RED_CARDS": "Красные карточки",
		"PLAYER_LIST_TITLE": "СОСТАВ", "PLAYER_LIST_BTN": "Состав команды",
		"NO_FAV_TEAM_WARN": "Любимая команда не выбрана",
		"MAX_CHAR_WARN": "Максимум 20 символов!", "ADD_PLAYER": "+ ДОБАВИТЬ ИГРОКА",
		"PRO_ACTIVE": "ЭЛИТ АКТИВЕН", "PRO_OFF": "ВЫКЛ. ЭЛИТ", "PRO_OFF_TOAST": "ЭЛИТ КЛУБ ОТКЛЮЧЕН", "RESTORE_PURCHASES": "Восстановить покупки",
		"PRIVACY_POLICY": "Политика конфиденциальности", "PRIVACY_TITLE": "КОНФИДЕНЦИАЛЬНОСТЬ", "AD_PRIVACY_OPTIONS": "Настройки рекламы и приватности", "AD_PRIVACY_UNAVAILABLE": "Настройки приватности управляются автоматически для вашего региона.",
		"RESTORE_CHECK": "Проверка покупок...", "RESTORE_SUCCESS": "Покупки восстановлены!",
		"RESTORE_NONE": "На этом аккаунте активных покупок не найдено.", "RESTORE_UNAVAILABLE": "Нет связи с Google Play. Проверьте интернет.",
		"AD_FREE_TITLE": "ИГРА БЕЗ РЕКЛАМЫ", "AD_FREE_DESC": "Убрать баннеры и межстраничную рекламу навсегда + игра офлайн", "AD_FREE_ACTIVE": "БЕЗ РЕКЛАМЫ",
		"AD_FREE_CONFIRM_COINS": "Потратить 10 000 Монет, чтобы навсегда убрать рекламу?", "AD_FREE_UNLOCKED_TOAST": "Игра без рекламы разблокирована навсегда!", "AD_FREE_NOT_ENOUGH_COINS": "Недостаточно монет! (Нужно 10 000)",
		"CLOUD_RESTORED_TOAST": "Ваша статистика и прогресс Google Play восстановлены!", "CONNECT_GOOGLE_PLAY_BTN": "Войти через Google Play",
		"STATS_FAV_EMPTY_TITLE": "ВЫБЕРИ ЛЮБИМУЮ КОМАНДУ",
		"EXIT_CONFIRM": "Вы уверены, что хотите выйти?", "EXIT_TITLE": "ВЫХОД", "SEC_ACCOUNT": "АККАУНТ И ПРИВАТНОСТЬ", "SWITCH_ACCOUNT_BTN": "Сменить аккаунт",
		"SHOP_HATS": "Короны и аксессуары", "HAT_KINGS_CROWN": "Корона короля", "HAT_QUEENS_CROWN": "Корона королевы",
		"HAT_VIKING": "Шлем викинга", "HAT_MAGIC": "Шляпа мага", "HAT_PLAYER_MASK": "Маска игрока",
		"HAT_NONE": "Без короны", "HAT_FAV_NOTICE": "Короны отображаются только на мяче любимой команды.",
		"SHOP_UNEQUIP": "СНЯТЬ", "NEED_MORE_COINS": "Недостаточно монет!",
		"ACHIEVEMENTS_BTN": "Достижения Google Play", "PLAY_LEADERBOARDS_BTN": "Рейтинги Google Play", "AD_PREPARING": "Реклама загружается, повторите через пару секунд...",
		"DAILY_QUESTS_TITLE": "ЕЖЕДНЕВНЫЕ ЗАДАНИЯ", "DAILY_QUESTS_BTN": "Ежедневные задания",
		"QUEST_CLAIM": "ЗАБРАТЬ", "QUEST_CLAIMED": "ПОЛУЧЕНО", "QUEST_IN_PROGRESS": "В процессе",
		"LUCKY_WHEEL_TITLE": "КОЛЕСО УДАЧИ", "LUCKY_WHEEL_BTN": "Колесо удачи",
		"LUCKY_WHEEL_SPIN": "КРУТИТЬ", "LUCKY_WHEEL_FREE": "БЕСПЛАТНЫЙ СПИН", "LUCKY_WHEEL_AD": "ВИДЕО И СПИН",
		"LUCKY_WHEEL_NO_SPINS": "Попытки на сегодня закончились! Возвращайся завтра.",
		"LEADERBOARD_TITLE": "ТАБЛИЦА ЛИДЕРОВ", "LEADERBOARD_BTN": "Таблица лидеров",
		"LEADERBOARD_PLAYER": "Игрок - Команда", "LEADERBOARD_GOALS": "Всего голов", "LEADERBOARD_RANK": "Место",
		"QUEST_PROGRESS": "Прогресс", "QUEST_REWARD": "Награда", "REMAINING_AD_SPINS": "Осталось спинов за видео",
		"LEADERBOARD_OPEN": "МИРОВОЙ РЕЙТИНГ", "LEADERBOARD_SYNC": "СИНХРОНИЗИРОВАТЬ",
		"LEADERBOARD_HINT": "Присоединяйся к мировому рейтингу Google Play Games и соревнуйся со всеми!",
		"GOALS_SUFFIX": "Голов", "STATS_DIFF_FORMAT": "(Разн. %d)", "SAME_TEAM_WARN": "Команда не может играть сама против себя!", "PRO_UPGRADE_TITLE": "ВСТУПИТЬ В ЭЛИТ КЛУБ", "LEADERBOARD_LOCAL_TITLE": "Твоя карточка",
		"LEADERBOARD_GLOBAL_TITLE": "Мировой рейтинг Google Play Games",
		"LEAGUE_TURKEY": "Лига Турции", "LEAGUE_NATIONAL": "Сборные", "LEAGUE_ENGLAND": "Лига Англии", "LEAGUE_SPAIN": "Лига Испании",
		"LEAGUE_GERMANY": "Лига Германии", "LEAGUE_ITALY": "Лига Италии", "LEAGUE_FRANCE": "Лига Франции",
		"LEAGUE_USA": "Лига США", "LEAGUE_SAUDI": "Лига Саудии", "LEAGUE_WORLD": "Клубы мира",
		"LEAGUE_ALL": "Все команды", "LEAGUE_SELECT": "Выберите лигу...",
		"STATS_FORM": "Последние 5 матчей", "STATS_CLEAN_SHEETS": "%d сухих матчей",
		"STATS_TOTAL_GOALS": "Всего голов", "STATS_AVG_GOALS": "Голов за матч",
		"STATS_SELECT_FAV_PROMPT": "Выбери любимую команду, чтобы отслеживать рекорды и подробную статистику!",
		"STATS_CHOOSE_FAV_BTN": "ВЫБРАТЬ ЛЮБИМЫЙ КЛУБ",
		"DUR_SHORT": "Короткий", "DUR_NORMAL": "Обычный", "DUR_LONG": "Длинный",
		"EARNED_REWARD": "Получено +%s %s!",
		"SQUAD_SUFFIX": "СОСТАВ", "TAP_TO_SWITCH_TEAM": "Нажми, чтобы сменить команду",
		"SELECT_TEAM": "ВЫБРАТЬ КОМАНДУ", "SEARCH_TEAM": "Поиск команды...",
		"VIP_TITLE": "УЧАСТНИК ЭЛИТ КЛУБА", "VIP_DESC": "Без рекламы • Игра офлайн • Вся косметика и безлимит матчей",
		"HOUSE_AD_WHEEL_TITLE": "КОЛЕСО УДАЧИ",
		"HOUSE_AD_WHEEL_DESC": "Используй бесплатный спин дня и забери монеты!",
		"HOUSE_AD_FAV_TITLE": "ЛЮБИМЫЙ КЛУБ И СТАТИСТИКА",
		"HOUSE_AD_FAV_DESC": "Выбери свою команду и следи за рекордами и голами!",
		"HOUSE_AD_PRO_TITLE": "ПРИВИЛЕГИИ ЭЛИТ КЛУБА",
		"HOUSE_AD_PRO_DESC": "Игра без рекламы, офлайн режим, все мячи, короны и безлимит матчей!",
		"HOUSE_AD_QUEST_TITLE": "ЕЖЕДНЕВНЫЕ ЗАДАНИЯ",
		"HOUSE_AD_QUEST_DESC": "Выполняй задания дня и получай бонусные монеты!",
		"HOUSE_AD_TIP1_TITLE": "ТАКТИКА: ОТСКОК ОТ БОРТА",
		"HOUSE_AD_TIP1_DESC": "Используй угол арены, чтобы закрутить мяч мимо вратаря!",
		"HOUSE_AD_TIP2_TITLE": "СОСТАВ И КАПИТАН",
		"HOUSE_AD_TIP2_DESC": "Настрой стартовый состав и капитана своей команды!",
		"HOUSE_AD_WEB_TITLE": "ЖИВОЙ РЕЙТИНГ: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Смотри мировой рейтинг и рекорды турниров на сайте!",
		"UPDATE_BANNER_FMT": "Доступна новая версия (v%s)!",
		"UPDATE_BTN": "ОБНОВИТЬ",
		"OUR_GAMES_BTN": "Наши игры",
		"OUR_GAMES_TITLE": "НАШИ ИГРЫ",
		"OUR_GAMES_SUBTITLE": "Каталог игр EB Stüdyo",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "ОЦЕНИТЬ",
		"OUR_GAMES_OPEN_WEB": "САЙТ",
		"OUR_GAMES_COMING_SOON": "СКОРО",
		"OUR_GAMES_STUDIO_BTN": "ПЕРЕЙТИ",
		"OUR_GAMES_MORE_SOON": "Новые игры EB Stüdyo скоро появятся здесь.",
		"SHOP_FREE_GIFT": "ПОДАРОК (+50 Монет)",
		"FREE_GIFT_TITLE": "ПОДАРОК!",
		"WHEEL_EXTRA_REMAINING": "Осталось доп. спинов",
		"WHEEL_EXTRA_READY": "Дополнительный спин готов!",
		"WHEEL_NEXT_SPIN_PREFIX": "Следующий спин через: ",
		"UNLIMITED_MATCHES_LABEL": "БЕЗЛИМИТ МАТЧЕЙ"
	},
	"UZB": {
		"TUTORIAL_TITLE_1": "XUSH KELIBSIZ!",
		"TUTORIAL_DESC_1": "Bol Gol Futbol'ga xush kelibsiz!\nBu yerdan ligalar va o'yin uchun ikki jamoani tanlashingiz, sevimli klubingizni belgilashingiz mumkin.",
		"TUTORIAL_TITLE_2": "TIL VA TEZKOR MENYU",
		"TUTORIAL_DESC_2": "Chap yuqoridan o'yin tilini darhol o'zgartirishingiz mumkin.\nO'ng yuqori menyudan tarkib tuzish, futbolchi nomlarini tahrirlash va sozlamalarga kiring!",
		"TUTORIAL_TITLE_3": "STATISTIKA, DO'KON VA TANGALAR",
		"TUTORIAL_DESC_3": "Pastki paneldan o'yin statistikasini ko'ring va Do'konga o'ting.\n\nTangalar: o'yin yutib, video ko'rib, charx aylantirib yoki topshiriqlar bilan tanga yig'ing va to'p ko'rinishlari, tojlar hamda o'yin huquqlari oling!\n\nMaydonga tushing va zavqlaning!",
		"TUTORIAL_BTN_NEXT": "KEYINGI ➔",
		"TUTORIAL_BTN_FINISH": "BOSHLAYMIZ!",
		"TUTORIAL_BTN_SKIP": "O'TKAZISH",
		"TUTORIAL_MENU_ITEM": "Qo'llanma",
		"TUTORIAL_STEP_FMT": "BOSQICH %d / 3",
		"TEAM_SELECTION": "JAMOA TANLASH", "SETTINGS": "SOZLAMALAR",
		"HOME": "MEZBON", "AWAY": "MEHMON", "SEARCH": "Jamoa qidirish...",
		"START_MATCH": "O'YINNI BOSHLASH", "LANG_BTN": "UZB", "CLOSE": "YOPISH", "SAVE": "SAQLASH",
		"LBL_MASTER": "UMUMIY OVOZ", "LBL_MENU_MUSIC": "MENYU MUSIQASI", "LBL_STADIUM": "STADION", "LBL_MUSIC": "GOL MUSIQASI", "LBL_SFX": "EFFEKTLAR",
		"LBL_THEME": "MAVZU TANLASH", "LBL_SHAKE": "EKRAN TITRASHI", "LBL_VIBRATION": "TEBRANISH", "LBL_ANALYTICS": "ANONIM ANALITIKA", "LBL_NOTIFICATIONS": "O'YIN BILDIRISHLARI", "LBL_SPEED": "O'YIN DAVOMIYLIGI",
		"SEC_THEME": "MAVZU", "SEC_GAME": "O'YIN SOZLAMALARI", "SEC_AUDIO": "OVOZ SOZLAMALARI",
		"STATS_TITLE": "STATISTIKA", "SHOP_TITLE": "DO'KON",
		"STATS_NO_DATA": "Hali o'yin o'ynalmadi.\nBir o'yin o'ynang va statistikangiz shu yerda ko'rinadi!",
		"STATS_RECENT": "So'nggi o'yinlar", "STATS_TOTAL": "Jami o'yinlar",
		"STATS_HOME_W": "Mezbon g'alabasi", "STATS_AWAY_W": "Mehmon g'alabasi",
		"STATS_DRAW": "Durang", "STATS_MOST_GOALS": "Eng ko'p gol", "STATS_BIGGEST_WIN": "Eng yirik g'alaba",
		"SHOP_COSMETICS": "BEZAKLAR", "SHOP_BALL_SKINS": "To'p ko'rinishlari",
		"PRO_PASS_TITLE": "ELIT KLUB",
		"SHOP_BUY": "%s - SOTIB OLISH", "SHOP_CANCEL": "BEKOR QILISH",
		"SHOP_PRO_DESC": "Reklamasiz va oflayn o'yin, barcha mavzular, to'plar, tojlar va cheksiz o'yinlar",
		"REPLAY_ASK": "Ayni o'yinni qayta o'ynashni xohlaysizmi?",
		"RANDOM": "TASODIFIY",
		"AD_COOLDOWN_WAIT": "Kuting: %02d:%02d",
		"SHOP_WATCH_AD": "VIDEO KO'RISH (+100 Tanga)", "SHOP_EQUIPPED": "TANLANGAN", "SHOP_EQUIP": "TANLASH",
		"SKIN_CLASSIC": "Klassik", "SKIN_GOLD": "Oltin", "SKIN_NEON": "Neon",
		"SKIN_CHROME": "Xrom", "SKIN_LAVA": "Lava", "SKIN_ICE": "Muz", "SKIN_OBSIDIAN": "Obsidian",
		"FAV_YOURS": "Sevimli jamoa", "FAV_MAKE": "Sevimli qilish",
		"FAV_CONFIRM_TITLE": "Sevimli jamoani o'zgartirish",
		"FAV_CONFIRM_DESC": "Sevimli jamoangizni \"%s\" ga o'zgartirasizmi?",
		"CONFIRM_YES": "TASDIQLASH",
		"CURRENCY": "Tanga",
		"FAV_STATS_PLAYED": "O'ynalgan o'yinlar",
		"FAV_STATS_WINRATE": "G'alaba foizi",
		"FAV_STATS_GOALS_FOR": "Urilgan / O'tkaz.",
		"FAV_STATS_GOALS_AGAINST": "O'tkazilgan gol",
		"FAV_STATS_BIGGEST_WIN": "Eng yirik g'alaba",
		"FAV_STATS_BIGGEST_LOSS": "Eng yirik mag'lubiyat",
		"FAV_STATS_CARDS": "Kartochkalar",
		"ON": "YOQILGAN", "OFF": "O'CHIK",
		"STATS_GENERAL": "UMUMIY STATISTIKA", "STATS_TEAM": "%s STATISTIKASI",
		"GOALS_DIFF_LABEL": "Farq: %+d",
		"FAV_STATS_YELLOW_CARDS": "Sariq kartochka", "FAV_STATS_RED_CARDS": "Qizil kartochka",
		"PLAYER_LIST_TITLE": "TARKIB", "PLAYER_LIST_BTN": "Jamoa tarkibi",
		"NO_FAV_TEAM_WARN": "Sevimli jamoa tanlanmagan",
		"MAX_CHAR_WARN": "Maksimum 20 belgi!", "ADD_PLAYER": "+ O'YINCHI QO'SHISH",
		"PRO_ACTIVE": "ELIT FAOL", "PRO_OFF": "ELITNI O'CHIRISH", "PRO_OFF_TOAST": "ELIT KLUB O'CHIRILDI", "RESTORE_PURCHASES": "Xaridlarni tiklash",
		"PRIVACY_POLICY": "Maxfiylik siyosati", "PRIVACY_TITLE": "MAXFIYLIK SIYOSATI", "AD_PRIVACY_OPTIONS": "Reklama va maxfiylik", "AD_PRIVACY_UNAVAILABLE": "Maxfiylik sozlamalari hududingiz uchun avtomatik sozlangan.",
		"RESTORE_CHECK": "Xaridlar tekshirilmoqda...", "RESTORE_SUCCESS": "Xaridlar tiklandi!",
		"RESTORE_NONE": "Ushbu hisobda faol xarid topilmadi.", "RESTORE_UNAVAILABLE": "Google Play bilan ulanib bo'lmadi. Internetni tekshiring.",
		"AD_FREE_TITLE": "REKLAMASIZ O'YIN", "AD_FREE_DESC": "Banner va o'tish reklamalarini butunlay o'chirish + oflayn o'ynash", "AD_FREE_ACTIVE": "REKLAMASIZ FAOL",
		"AD_FREE_CONFIRM_COINS": "Reklamalarni butunlay o'chirish uchun 10 000 Tanga sarflaysizmi?", "AD_FREE_UNLOCKED_TOAST": "Reklamasiz o'yin doimiy ochildi!", "AD_FREE_NOT_ENOUGH_COINS": "Tanga yetarli emas! (10 000 Tanga kerak)",
		"CLOUD_RESTORED_TOAST": "Google Play statistikangiz va ma'lumotlaringiz tiklandi!", "CONNECT_GOOGLE_PLAY_BTN": "Google Play bilan ulanish",
		"STATS_FAV_EMPTY_TITLE": "SEVIMLI JAMOANGIZNI TANLANG",
		"EXIT_CONFIRM": "Chiqishni xohlaysizmi?", "EXIT_TITLE": "CHIQISH", "SEC_ACCOUNT": "HISOB VA MAXFIYLIK", "SWITCH_ACCOUNT_BTN": "Hisobni almashtirish",
		"SHOP_HATS": "Tojlar va aksessuarlar", "HAT_KINGS_CROWN": "Qirol toji", "HAT_QUEENS_CROWN": "Qirolicha toji",
		"HAT_VIKING": "Viking dubulg'asi", "HAT_MAGIC": "Sehrgar shlyapasi", "HAT_PLAYER_MASK": "Futbolchi niqobi",
		"HAT_NONE": "Toj yo'q", "HAT_FAV_NOTICE": "Tojlar faqat sevimli jamoangiz to'pida ko'rinadi.",
		"SHOP_UNEQUIP": "YECHISH", "NEED_MORE_COINS": "Tanga yetarli emas!",
		"ACHIEVEMENTS_BTN": "Google Play yutuqlari", "PLAY_LEADERBOARDS_BTN": "Google Play reytinglari", "AD_PREPARING": "Reklama tayyorlanmoqda, birozdan keyin urinib ko'ring...",
		"DAILY_QUESTS_TITLE": "KUNLIK TOPSHIRIQLAR", "DAILY_QUESTS_BTN": "Kunlik topshiriqlar",
		"QUEST_CLAIM": "OLISH", "QUEST_CLAIMED": "OLINDI", "QUEST_IN_PROGRESS": "Jarayonda",
		"LUCKY_WHEEL_TITLE": "OMAD CHARXI", "LUCKY_WHEEL_BTN": "Omad charxi",
		"LUCKY_WHEEL_SPIN": "AYLANTIRISH", "LUCKY_WHEEL_FREE": "BEPUL AYLANTIRISH", "LUCKY_WHEEL_AD": "VIDEO KO'R VA AYLANTIR",
		"LUCKY_WHEEL_NO_SPINS": "Bugungi urinishlar tugadi! Ertaga yana keling.",
		"LEADERBOARD_TITLE": "REYTING JADVALI", "LEADERBOARD_BTN": "Reyting jadvali",
		"LEADERBOARD_PLAYER": "O'yinchi - Jamoa", "LEADERBOARD_GOALS": "Jami gollar", "LEADERBOARD_RANK": "O'rin",
		"QUEST_PROGRESS": "Jarayon", "QUEST_REWARD": "Mukofot", "REMAINING_AD_SPINS": "Qolgan video urinishlar",
		"LEADERBOARD_OPEN": "JAHON REYTINGI", "LEADERBOARD_SYNC": "HISOBNI SINXRONLASH",
		"LEADERBOARD_HINT": "Google Play Games jahon reytingiga qo'shiling va boshqalar bilan bellashing!",
		"GOALS_SUFFIX": "Gol", "STATS_DIFF_FORMAT": "(%d gol farq)", "SAME_TEAM_WARN": "Bir xil jamoa o'ziga qarshi o'ynay olmaydi!", "PRO_UPGRADE_TITLE": "ELIT KLUBGA QO'SHILING", "LEADERBOARD_LOCAL_TITLE": "Natija kartangiz",
		"LEADERBOARD_GLOBAL_TITLE": "Google Play Games Jahon Reytingi",
		"LEAGUE_TURKEY": "Turkiya ligasi", "LEAGUE_NATIONAL": "Terma jamoalar", "LEAGUE_ENGLAND": "Angliya ligasi", "LEAGUE_SPAIN": "Ispaniya ligasi",
		"LEAGUE_GERMANY": "Germaniya ligasi", "LEAGUE_ITALY": "Italiya ligasi", "LEAGUE_FRANCE": "Fransiya ligasi",
		"LEAGUE_USA": "AQSh ligasi", "LEAGUE_SAUDI": "Saudiya ligasi", "LEAGUE_WORLD": "Jahon klublari",
		"LEAGUE_ALL": "Barcha jamoalar", "LEAGUE_SELECT": "Liga tanlang...",
		"STATS_FORM": "So'nggi 5 o'yin", "STATS_CLEAN_SHEETS": "%d quruq o'yin",
		"STATS_TOTAL_GOALS": "Jami gollar", "STATS_AVG_GOALS": "O'yindagi o'rtacha gol",
		"STATS_SELECT_FAV_PROMPT": "Jamoangiz rekordlari va batafsil statistikani ko'rish uchun sevimli jamoani tanlang!",
		"STATS_CHOOSE_FAV_BTN": "SEVIMLI JAMOA TANLASH",
		"DUR_SHORT": "Qisqa", "DUR_NORMAL": "O'rtacha", "DUR_LONG": "Uzun",
		"EARNED_REWARD": "+%s %s yutdingiz!",
		"SQUAD_SUFFIX": "TARKIBI", "TAP_TO_SWITCH_TEAM": "Jamoani almashtirish uchun bosing",
		"SELECT_TEAM": "JAMOA TANLASH", "SEARCH_TEAM": "Jamoa qidirish...",
		"VIP_TITLE": "ELIT KLUB A'ZOSI", "VIP_DESC": "Reklamasiz va oflayn o'yin • Barcha bezaklar va cheksiz o'yin",
		"HOUSE_AD_WHEEL_TITLE": "OMAD CHARXI",
		"HOUSE_AD_WHEEL_DESC": "Kunlik bepul aylantirishdan foydalaning va tanga yuting!",
		"HOUSE_AD_FAV_TITLE": "SEVIMLI JAMOA VA STATISTIKA",
		"HOUSE_AD_FAV_DESC": "Jamoangizni tanlang, rekord va gollarni kuzating!",
		"HOUSE_AD_PRO_TITLE": "ELIT KLUB IMTIYOZLARI",
		"HOUSE_AD_PRO_DESC": "Reklamasiz, oflayn o'yin, barcha to'plar, tojlar va cheksiz o'yinlar!",
		"HOUSE_AD_QUEST_TITLE": "KUNLIK TOPSHIRIQLAR",
		"HOUSE_AD_QUEST_DESC": "Kunlik topshiriqlarni bajaring va bonus tangalar oling!",
		"HOUSE_AD_TIP1_TITLE": "TAKTIKA: ARENA BURCHAGI",
		"HOUSE_AD_TIP1_DESC": "To'pni devordan sakratib darvozabonni dog'da qoldiring!",
		"HOUSE_AD_TIP2_TITLE": "TARKIB VA SARDOR",
		"HOUSE_AD_TIP2_DESC": "O'z tarkibingiz va sardoringizni sozlab maydonga tushing!",
		"HOUSE_AD_WEB_TITLE": "JONLI REYTING: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Global reyting va turnir rekordlarini vebda kuzating!",
		"UPDATE_BANNER_FMT": "Yangi versiya (v%s) chiqdi!",
		"UPDATE_BTN": "YANGILASH",
		"OUR_GAMES_BTN": "Barcha o'yinlarimiz",
		"OUR_GAMES_TITLE": "BARCHA O'YINLARIMIZ",
		"OUR_GAMES_SUBTITLE": "EB Stüdyo o'yinlar katalogi",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "BAHOLASH",
		"OUR_GAMES_OPEN_WEB": "VEB-SAYT",
		"OUR_GAMES_COMING_SOON": "TEZ KUNDA",
		"OUR_GAMES_STUDIO_BTN": "KO'RISH",
		"OUR_GAMES_MORE_SOON": "Yangi EB Stüdyo o'yinlari tez kunda shu yerda bo'ladi.",
		"SHOP_FREE_GIFT": "SOVG'A OLISH (+50 Tanga)",
		"FREE_GIFT_TITLE": "BEPUL SOVG'A!",
		"WHEEL_EXTRA_REMAINING": "Qolgan qo'shimcha urinish",
		"WHEEL_EXTRA_READY": "Qo'shimcha bepul aylantirish tayyor!",
		"WHEEL_NEXT_SPIN_PREFIX": "Keyingi aylantirish: ",
		"UNLIMITED_MATCHES_LABEL": "CHEKSIZ O'YINLAR"
	},
	"DEU": {
		"TUTORIAL_TITLE_1": "WILLKOMMEN!",
		"TUTORIAL_DESC_1": "Willkommen bei Bol Gol Futbol!\nWähle Ligen und zwei Teams für dein Match und lege hier direkt deinen Lieblingsverein fest!",
		"TUTORIAL_TITLE_2": "SPRACHE & SCHNELLMENÜ",
		"TUTORIAL_DESC_2": "Oben links wechselst du sofort die Sprache.\nIm Menü oben rechts findest du den Kader-Editor, Spielernamen und Einstellungen!",
		"TUTORIAL_TITLE_3": "STATISTIK, SHOP & MÜNZEN",
		"TUTORIAL_DESC_3": "Über die untere Leiste erreichst du Spielstatistiken und den Shop.\n\nMünzen: Verdiene Münzen durch Siege, Videos, Glücksrad oder Aufgaben für Ball-Skins, Kronen und Spiele!\n\nAb auf den Platz und viel Spaß!",
		"TUTORIAL_BTN_NEXT": "WEITER ➔",
		"TUTORIAL_BTN_FINISH": "LOS GEHT'S!",
		"TUTORIAL_BTN_SKIP": "ÜBERSPRINGEN",
		"TUTORIAL_MENU_ITEM": "Anleitung",
		"TUTORIAL_STEP_FMT": "SCHRITT %d / 3",
		"TEAM_SELECTION": "TEAMAUSWAHL", "SETTINGS": "EINSTELLUNGEN",
		"HOME": "HEIM", "AWAY": "GAST", "SEARCH": "Team suchen...",
		"START_MATCH": "SPIEL STARTEN", "LANG_BTN": "DEU", "CLOSE": "SCHLIESSEN", "SAVE": "SPEICHERN",
		"LBL_MASTER": "GESAMTLAUTSTÄRKE", "LBL_MENU_MUSIC": "MENÜMUSIK", "LBL_STADIUM": "STADION", "LBL_MUSIC": "TORMUSIK", "LBL_SFX": "EFFEKTE",
		"LBL_THEME": "DESIGN WÄHLEN", "LBL_SHAKE": "BILDSCHIRMWACKELN", "LBL_VIBRATION": "VIBRATION", "LBL_ANALYTICS": "ANONYME ANALYTIK", "LBL_NOTIFICATIONS": "SPIEL-ALERTS", "LBL_SPEED": "SPIELDAUER",
		"SEC_THEME": "DESIGN", "SEC_GAME": "SPIELEINSTELLUNGEN", "SEC_AUDIO": "AUDIO",
		"STATS_TITLE": "STATISTIKEN", "SHOP_TITLE": "SHOP",
		"STATS_NO_DATA": "Noch keine Spiele gespielt.\nSpiele ein Match und deine Statistiken erscheinen hier!",
		"STATS_RECENT": "Letzte Spiele", "STATS_TOTAL": "Spiele gesamt",
		"STATS_HOME_W": "Heimsiege", "STATS_AWAY_W": "Auswärtssiege",
		"STATS_DRAW": "Unentschieden", "STATS_MOST_GOALS": "Meiste Tore", "STATS_BIGGEST_WIN": "Höchster Sieg",
		"SHOP_COSMETICS": "KOSMETIK", "SHOP_BALL_SKINS": "Ball-Skins",
		"PRO_PASS_TITLE": "ELITE CLUB",
		"SHOP_BUY": "%s - KAUFEN", "SHOP_CANCEL": "ABBRECHEN",
		"SHOP_PRO_DESC": "Werbefrei & offline spielen, alle Designs, Bälle, Kronen und unbegrenzte Spiele",
		"REPLAY_ASK": "Möchtest du genau dasselbe Spiel wiederholen?",
		"RANDOM": "ZUFALL",
		"AD_COOLDOWN_WAIT": "Bitte warten: %02d:%02d",
		"SHOP_WATCH_AD": "VIDEO ANSEHEN (+100 Münzen)", "SHOP_EQUIPPED": "AKTIV", "SHOP_EQUIP": "WÄHLEN",
		"SKIN_CLASSIC": "Klassik", "SKIN_GOLD": "Gold", "SKIN_NEON": "Neon",
		"SKIN_CHROME": "Chrom", "SKIN_LAVA": "Lava", "SKIN_ICE": "Eis", "SKIN_OBSIDIAN": "Obsidian",
		"FAV_YOURS": "Dein Favorit", "FAV_MAKE": "Als Favorit",
		"FAV_CONFIRM_TITLE": "Lieblingsteam ändern",
		"FAV_CONFIRM_DESC": "Möchtest du \"%s\" als dein Lieblingsteam festlegen?",
		"CONFIRM_YES": "BESTÄTIGEN",
		"CURRENCY": "Münzen",
		"FAV_STATS_PLAYED": "Gespielte Spiele",
		"FAV_STATS_WINRATE": "Siegquote",
		"FAV_STATS_GOALS_FOR": "Tore (Für / Geg.)",
		"FAV_STATS_GOALS_AGAINST": "Gegentore",
		"FAV_STATS_BIGGEST_WIN": "Höchster Sieg",
		"FAV_STATS_BIGGEST_LOSS": "Höchste Niederlage",
		"FAV_STATS_CARDS": "Karten",
		"ON": "AN", "OFF": "AUS",
		"STATS_GENERAL": "ALLGEMEINE STATS", "STATS_TEAM": "%s STATISTIK",
		"GOALS_DIFF_LABEL": "Diff: %+d",
		"FAV_STATS_YELLOW_CARDS": "Gelbe Karten", "FAV_STATS_RED_CARDS": "Rote Karten",
		"PLAYER_LIST_TITLE": "KADER", "PLAYER_LIST_BTN": "Spielerkader",
		"NO_FAV_TEAM_WARN": "Kein Lieblingsteam gewählt",
		"MAX_CHAR_WARN": "Maximal 20 Zeichen!", "ADD_PLAYER": "+ SPIELER HINZUFÜGEN",
		"PRO_ACTIVE": "ELITE AKTIV", "PRO_OFF": "ELITE AUS", "PRO_OFF_TOAST": "ELITE CLUB DEAKTIVIERT", "RESTORE_PURCHASES": "Käufe wiederherstellen",
		"PRIVACY_POLICY": "Datenschutz", "PRIVACY_TITLE": "DATENSCHUTZ", "AD_PRIVACY_OPTIONS": "Werbe- & Datenschutzoptionen", "AD_PRIVACY_UNAVAILABLE": "Datenschutzeinstellungen werden für deine Region automatisch verwaltet.",
		"RESTORE_CHECK": "Käufe werden geprüft...", "RESTORE_SUCCESS": "Käufe wiederhergestellt!",
		"RESTORE_NONE": "Keine aktiven Käufe in diesem Konto gefunden.", "RESTORE_UNAVAILABLE": "Keine Verbindung zu Google Play. Bitte prüfe dein Internet.",
		"AD_FREE_TITLE": "WERBEFREIES SPIEL", "AD_FREE_DESC": "Banner & Zwischenwerbung dauerhaft entfernen + offline spielen", "AD_FREE_ACTIVE": "WERBEFREI AKTIV",
		"AD_FREE_CONFIRM_COINS": "10.000 Münzen ausgeben, um Werbung dauerhaft zu entfernen?", "AD_FREE_UNLOCKED_TOAST": "Werbefreies Spiel dauerhaft freigeschaltet!", "AD_FREE_NOT_ENOUGH_COINS": "Nicht genug Münzen! (10.000 benötigt)",
		"CLOUD_RESTORED_TOAST": "Deine Google Play Statistiken und Daten wurden wiederhergestellt!", "CONNECT_GOOGLE_PLAY_BTN": "Mit Google Play anmelden",
		"STATS_FAV_EMPTY_TITLE": "WÄHLE DEIN LIEBLINGSTEAM",
		"EXIT_CONFIRM": "Möchtest du das Spiel wirklich beenden?", "EXIT_TITLE": "BEENDEN", "SEC_ACCOUNT": "KONTO & DATENSCHUTZ", "SWITCH_ACCOUNT_BTN": "Konto wechseln",
		"SHOP_HATS": "Kronen & Zubehör", "HAT_KINGS_CROWN": "Königskrone", "HAT_QUEENS_CROWN": "Königinnenkrone",
		"HAT_VIKING": "Wikingerhelm", "HAT_MAGIC": "Zauberhut", "HAT_PLAYER_MASK": "Spielermaske",
		"HAT_NONE": "Keine Krone", "HAT_FAV_NOTICE": "Kronen erscheinen nur auf dem Ball deines Lieblingsteams.",
		"SHOP_UNEQUIP": "ABLEGEN", "NEED_MORE_COINS": "Nicht genug Münzen!",
		"ACHIEVEMENTS_BTN": "Google Play Erfolge", "PLAY_LEADERBOARDS_BTN": "Google Play Ranglisten", "AD_PREPARING": "Werbung wird geladen, bitte gleich erneut versuchen...",
		"DAILY_QUESTS_TITLE": "TÄGLICHE AUFGABEN", "DAILY_QUESTS_BTN": "Tägliche Aufgaben",
		"QUEST_CLAIM": "ABHOLEN", "QUEST_CLAIMED": "ERHALTEN", "QUEST_IN_PROGRESS": "In Arbeit",
		"LUCKY_WHEEL_TITLE": "GLÜCKSRAD", "LUCKY_WHEEL_BTN": "Glücksrad",
		"LUCKY_WHEEL_SPIN": "DREHEN", "LUCKY_WHEEL_FREE": "GRATIS DREH", "LUCKY_WHEEL_AD": "VIDEO & DREHEN",
		"LUCKY_WHEEL_NO_SPINS": "Heute keine Drehs mehr übrig! Komm morgen wieder.",
		"LEADERBOARD_TITLE": "RANGLISTE", "LEADERBOARD_BTN": "Rangliste",
		"LEADERBOARD_PLAYER": "Spieler - Team", "LEADERBOARD_GOALS": "Tore gesamt", "LEADERBOARD_RANK": "Rang",
		"QUEST_PROGRESS": "Fortschritt", "QUEST_REWARD": "Belohnung", "REMAINING_AD_SPINS": "Verbleibende Video-Drehs",
		"LEADERBOARD_OPEN": "WELTRANGLISTE ANSEHEN", "LEADERBOARD_SYNC": "PUNKTE SYNCHRONISIEREN",
		"LEADERBOARD_HINT": "Tritt der globalen Google Play Games Rangliste bei und miss dich weltweit!",
		"GOALS_SUFFIX": "Tore", "STATS_DIFF_FORMAT": "(Diff. %d)", "SAME_TEAM_WARN": "Dasselbe Team kann nicht gegen sich selbst spielen!", "PRO_UPGRADE_TITLE": "ELITE CLUB BEITRETEN", "LEADERBOARD_LOCAL_TITLE": "Deine Punktekarte",
		"LEADERBOARD_GLOBAL_TITLE": "Google Play Games Weltrangliste",
		"LEAGUE_TURKEY": "Türkische Liga", "LEAGUE_NATIONAL": "Nationalteams", "LEAGUE_ENGLAND": "Englische Liga", "LEAGUE_SPAIN": "Spanische Liga",
		"LEAGUE_GERMANY": "Deutsche Liga", "LEAGUE_ITALY": "Italienische Liga", "LEAGUE_FRANCE": "Französische Liga",
		"LEAGUE_USA": "US-Liga", "LEAGUE_SAUDI": "Saudi-Liga", "LEAGUE_WORLD": "Weltklubs",
		"LEAGUE_ALL": "Alle Teams", "LEAGUE_SELECT": "Liga wählen...",
		"STATS_FORM": "Letzte 5 Spiele", "STATS_CLEAN_SHEETS": "%d Spiele zu Null",
		"STATS_TOTAL_GOALS": "Tore gesamt", "STATS_AVG_GOALS": "Tore pro Spiel",
		"STATS_SELECT_FAV_PROMPT": "Wähle dein Lieblingsteam für Rekorde und detaillierte Statistiken!",
		"STATS_CHOOSE_FAV_BTN": "LIEBLINGSTEAM WÄHLEN",
		"DUR_SHORT": "Kurz", "DUR_NORMAL": "Normal", "DUR_LONG": "Lang",
		"EARNED_REWARD": "+%s %s erhalten!",
		"SQUAD_SUFFIX": "KADER", "TAP_TO_SWITCH_TEAM": "Tippen zum Teamwechsel",
		"SELECT_TEAM": "TEAM WÄHLEN", "SEARCH_TEAM": "Team suchen...",
		"VIP_TITLE": "ELITE CLUB MITGLIED", "VIP_DESC": "Werbefrei • Offline spielen • Alle Kosmetikartikel & Unbegrenzte Spiele",
		"HOUSE_AD_WHEEL_TITLE": "GLÜCKSRAD",
		"HOUSE_AD_WHEEL_DESC": "Hol dir deinen täglichen Gratis-Dreh und gewinne Münzen!",
		"HOUSE_AD_FAV_TITLE": "LIEBLINGSTEAM & STATS",
		"HOUSE_AD_FAV_DESC": "Wähle dein Team und verfolge Rekorde und Tore!",
		"HOUSE_AD_PRO_TITLE": "ELITE CLUB VORTEILE",
		"HOUSE_AD_PRO_DESC": "Werbefrei, offline spielen, alle Bälle, Kronen & unbegrenzte Spiele!",
		"HOUSE_AD_QUEST_TITLE": "TÄGLICHE AUFGABEN",
		"HOUSE_AD_QUEST_DESC": "Erfülle heutige Aufgaben und verdiene Extra-Münzen!",
		"HOUSE_AD_TIP1_TITLE": "TAKTIK: BANDENABPRALLER",
		"HOUSE_AD_TIP1_DESC": "Nutze die Arena-Kurve für angeschnittene Schüsse am Torwart vorbei!",
		"HOUSE_AD_TIP2_TITLE": "KADER & KAPITÄN",
		"HOUSE_AD_TIP2_DESC": "Stelle deine eigene Startelf und deinen Kapitän zusammen!",
		"HOUSE_AD_WEB_TITLE": "LIVE-RANGLISTE: EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Sieh dir globale Ranglisten und Rekorde live im Web an!",
		"UPDATE_BANNER_FMT": "Neue Version (v%s) verfügbar!",
		"UPDATE_BTN": "UPDATEN",
		"OUR_GAMES_BTN": "Unsere Spiele",
		"OUR_GAMES_TITLE": "UNSERE SPIELE",
		"OUR_GAMES_SUBTITLE": "EB Stüdyo Spielekatalog",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "BEWERTEN",
		"OUR_GAMES_OPEN_WEB": "WEBSEITE",
		"OUR_GAMES_COMING_SOON": "BALD",
		"OUR_GAMES_STUDIO_BTN": "BESUCHEN",
		"OUR_GAMES_MORE_SOON": "Weitere Spiele von EB Stüdyo erscheinen bald hier.",
		"SHOP_FREE_GIFT": "GRATIS GESCHENK (+50 Münzen)",
		"FREE_GIFT_TITLE": "GRATIS GESCHENK!",
		"WHEEL_EXTRA_REMAINING": "Verbleibende Extra-Drehs",
		"WHEEL_EXTRA_READY": "Extra Gratis-Dreh bereit!",
		"WHEEL_NEXT_SPIN_PREFIX": "Nächster Dreh in: ",
		"UNLIMITED_MATCHES_LABEL": "UNBEGRENZTE SPIELE"
	},
	"FRA": {
		"TUTORIAL_TITLE_1": "BIENVENUE !",
		"TUTORIAL_DESC_1": "Bienvenue sur Bol Gol Futbol !\nChoisis tes ligues, sélectionne deux équipes pour le match et définis ton club favori ici !",
		"TUTORIAL_TITLE_2": "LANGUE & MENU RAPIDE",
		"TUTORIAL_DESC_2": "Change la langue instantanément en haut à gauche.\nOuvre le menu en haut à droite pour l'Éditeur d'effectif, les noms des joueurs et les paramètres !",
		"TUTORIAL_TITLE_3": "STATS, BOUTIQUE & PIÈCES",
		"TUTORIAL_DESC_3": "Utilise la barre inférieure pour voir tes statistiques et ouvrir la Boutique.\n\nPièces : gagne des pièces en remportant des matchs, via les vidéos, la roue ou les quêtes pour débloquer ballons, couronnes et matchs !\n\nEntre sur le terrain et amuse-toi !",
		"TUTORIAL_BTN_NEXT": "SUIVANT ➔",
		"TUTORIAL_BTN_FINISH": "C'EST PARTI !",
		"TUTORIAL_BTN_SKIP": "PASSER",
		"TUTORIAL_MENU_ITEM": "Guide",
		"TUTORIAL_STEP_FMT": "ÉTAPE %d / 3",
		"TEAM_SELECTION": "CHOIX DES ÉQUIPES", "SETTINGS": "PARAMÈTRES",
		"HOME": "DOMICILE", "AWAY": "EXTÉRIEUR", "SEARCH": "Chercher une équipe...",
		"START_MATCH": "LANCER LE MATCH", "LANG_BTN": "FRA", "CLOSE": "FERMER", "SAVE": "ENREGISTRER",
		"LBL_MASTER": "VOLUME GÉNÉRAL", "LBL_MENU_MUSIC": "MUSIQUE MENU", "LBL_STADIUM": "STADE", "LBL_MUSIC": "MUSIQUE BUT", "LBL_SFX": "EFFETS",
		"LBL_THEME": "THÈME", "LBL_SHAKE": "SECOUSSE ÉCRAN", "LBL_VIBRATION": "VIBRATION", "LBL_ANALYTICS": "ANALYTIQUE ANONYME", "LBL_NOTIFICATIONS": "ALERTES MATCHS", "LBL_SPEED": "DURÉE DU MATCH",
		"SEC_THEME": "THÈME", "SEC_GAME": "PARAMÈTRES DE JEU", "SEC_AUDIO": "AUDIO",
		"STATS_TITLE": "STATISTIQUES", "SHOP_TITLE": "BOUTIQUE",
		"STATS_NO_DATA": "Aucun match joué pour le moment.\nJoue un match et tes statistiques apparaîtront ici !",
		"STATS_RECENT": "Matchs récents", "STATS_TOTAL": "Total matchs",
		"STATS_HOME_W": "Victoires (Dom.)", "STATS_AWAY_W": "Victoires (Ext.)",
		"STATS_DRAW": "Nuls", "STATS_MOST_GOALS": "Record de buts", "STATS_BIGGEST_WIN": "Plus large victoire",
		"SHOP_COSMETICS": "COSMÉTIQUES", "SHOP_BALL_SKINS": "Skins de ballon",
		"PRO_PASS_TITLE": "CLUB ÉLITE",
		"SHOP_BUY": "%s - ACHETER", "SHOP_CANCEL": "ANNULER",
		"SHOP_PRO_DESC": "Sans pub et jeu hors ligne, tous les thèmes, ballons, couronnes et matchs illimités",
		"REPLAY_ASK": "Veux-tu vraiment rejouer le même match ?",
		"RANDOM": "ALÉATOIRE",
		"AD_COOLDOWN_WAIT": "Patientez : %02d:%02d",
		"SHOP_WATCH_AD": "VOIR VIDÉO (+100 Pièces)", "SHOP_EQUIPPED": "ÉQUIPÉ", "SHOP_EQUIP": "ÉQUIPER",
		"SKIN_CLASSIC": "Classique", "SKIN_GOLD": "Or", "SKIN_NEON": "Néon",
		"SKIN_CHROME": "Chrome", "SKIN_LAVA": "Lave", "SKIN_ICE": "Glace", "SKIN_OBSIDIAN": "Obsidienne",
		"FAV_YOURS": "Équipe favorite", "FAV_MAKE": "Mettre en favori",
		"FAV_CONFIRM_TITLE": "Changer d'équipe favorite",
		"FAV_CONFIRM_DESC": "Veux-tu définir \"%s\" comme ton équipe favorite ?",
		"CONFIRM_YES": "CONFIRMER",
		"CURRENCY": "Pièces",
		"FAV_STATS_PLAYED": "Matchs joués",
		"FAV_STATS_WINRATE": "Taux de victoire",
		"FAV_STATS_GOALS_FOR": "Buts (Pour / Contre)",
		"FAV_STATS_GOALS_AGAINST": "Buts encaissés",
		"FAV_STATS_BIGGEST_WIN": "Plus large victoire",
		"FAV_STATS_BIGGEST_LOSS": "Plus lourde défaite",
		"FAV_STATS_CARDS": "Cartons",
		"ON": "ACTIVÉ", "OFF": "DÉSACTIVÉ",
		"STATS_GENERAL": "STATS GÉNÉRALES", "STATS_TEAM": "STATS DE %s",
		"GOALS_DIFF_LABEL": "Diff : %+d",
		"FAV_STATS_YELLOW_CARDS": "Cartons jaunes", "FAV_STATS_RED_CARDS": "Cartons rouges",
		"PLAYER_LIST_TITLE": "EFFECTIF", "PLAYER_LIST_BTN": "Effectif",
		"NO_FAV_TEAM_WARN": "Aucune équipe favorite choisie",
		"MAX_CHAR_WARN": "20 caractères maximum !", "ADD_PLAYER": "+ AJOUTER UN JOUEUR",
		"PRO_ACTIVE": "ÉLITE ACTIF", "PRO_OFF": "DÉSACTIVER ÉLITE", "PRO_OFF_TOAST": "CLUB ÉLITE DÉSACTIVÉ", "RESTORE_PURCHASES": "Restaurer les achats",
		"PRIVACY_POLICY": "Confidentialité", "PRIVACY_TITLE": "CONFIDENTIALITÉ", "AD_PRIVACY_OPTIONS": "Confidentialité & Pubs", "AD_PRIVACY_UNAVAILABLE": "Les préférences de confidentialité sont gérées automatiquement dans votre région.",
		"RESTORE_CHECK": "Vérification des achats...", "RESTORE_SUCCESS": "Achats restaurés !",
		"RESTORE_NONE": "Aucun achat actif trouvé sur ce compte.", "RESTORE_UNAVAILABLE": "Impossible de joindre Google Play. Vérifiez votre connexion.",
		"AD_FREE_TITLE": "JEU SANS PUB", "AD_FREE_DESC": "Supprime les bannières et interstitiels à vie + joue hors ligne", "AD_FREE_ACTIVE": "SANS PUB ACTIF",
		"AD_FREE_CONFIRM_COINS": "Dépenser 10 000 Pièces pour supprimer définitivement la publicité ?", "AD_FREE_UNLOCKED_TOAST": "Jeu Sans Pub débloqué définitivement !", "AD_FREE_NOT_ENOUGH_COINS": "Pièces insuffisantes ! (10 000 requis)",
		"CLOUD_RESTORED_TOAST": "Vos statistiques et sauvegardes Google Play ont été restaurées !", "CONNECT_GOOGLE_PLAY_BTN": "Se connecter avec Google Play",
		"STATS_FAV_EMPTY_TITLE": "CHOISIS TON ÉQUIPE FAVORITE",
		"EXIT_CONFIRM": "Veux-tu vraiment quitter ?", "EXIT_TITLE": "QUITTER", "SEC_ACCOUNT": "COMPTE & CONFIDENTIALITÉ", "SWITCH_ACCOUNT_BTN": "Changer de compte",
		"SHOP_HATS": "Couronnes & Accessoires", "HAT_KINGS_CROWN": "Couronne du roi", "HAT_QUEENS_CROWN": "Couronne de la reine",
		"HAT_VIKING": "Casque viking", "HAT_MAGIC": "Chapeau magique", "HAT_PLAYER_MASK": "Masque de joueur",
		"HAT_NONE": "Aucune couronne", "HAT_FAV_NOTICE": "Les couronnes apparaissent uniquement sur le ballon de ton équipe favorite.",
		"SHOP_UNEQUIP": "RETIRER", "NEED_MORE_COINS": "Pièces insuffisantes !",
		"ACHIEVEMENTS_BTN": "Succès Google Play", "PLAY_LEADERBOARDS_BTN": "Classements Google Play", "AD_PREPARING": "Chargement de la pub, réessaie dans quelques secondes...",
		"DAILY_QUESTS_TITLE": "QUÊTES DU JOUR", "DAILY_QUESTS_BTN": "Quêtes du jour",
		"QUEST_CLAIM": "RÉCLAMER", "QUEST_CLAIMED": "RÉCLAMÉ", "QUEST_IN_PROGRESS": "En cours",
		"LUCKY_WHEEL_TITLE": "ROUE DE LA CHANCE", "LUCKY_WHEEL_BTN": "Roue de la chance",
		"LUCKY_WHEEL_SPIN": "TOURNER", "LUCKY_WHEEL_FREE": "TOUR GRATUIT", "LUCKY_WHEEL_AD": "PUB & TOURNER",
		"LUCKY_WHEEL_NO_SPINS": "Plus de tours aujourd'hui ! Reviens demain.",
		"LEADERBOARD_TITLE": "CLASSEMENT", "LEADERBOARD_BTN": "Classement",
		"LEADERBOARD_PLAYER": "Joueur - Équipe", "LEADERBOARD_GOALS": "Total buts", "LEADERBOARD_RANK": "Rang",
		"QUEST_PROGRESS": "Progression", "QUEST_REWARD": "Récompense", "REMAINING_AD_SPINS": "Tours pub restants",
		"LEADERBOARD_OPEN": "CLASSEMENT MONDIAL", "LEADERBOARD_SYNC": "SYNCHRONISER",
		"LEADERBOARD_HINT": "Rejoins le classement mondial Google Play Games et défie les joueurs !",
		"GOALS_SUFFIX": "Buts", "STATS_DIFF_FORMAT": "(Diff. %d)", "SAME_TEAM_WARN": "Une équipe ne peut pas jouer contre elle-même !", "PRO_UPGRADE_TITLE": "REJOINDRE LE CLUB ÉLITE", "LEADERBOARD_LOCAL_TITLE": "Ta carte de score",
		"LEADERBOARD_GLOBAL_TITLE": "Classement mondial Google Play Games",
		"LEAGUE_TURKEY": "Ligue turque", "LEAGUE_NATIONAL": "Sélections", "LEAGUE_ENGLAND": "Ligue anglaise", "LEAGUE_SPAIN": "Ligue espagnole",
		"LEAGUE_GERMANY": "Ligue allemande", "LEAGUE_ITALY": "Ligue italienne", "LEAGUE_FRANCE": "Ligue française",
		"LEAGUE_USA": "Ligue américaine", "LEAGUE_SAUDI": "Ligue saoudienne", "LEAGUE_WORLD": "Clubs du monde",
		"LEAGUE_ALL": "Toutes les équipes", "LEAGUE_SELECT": "Choisir une ligue...",
		"STATS_FORM": "5 derniers matchs", "STATS_CLEAN_SHEETS": "%d matchs sans encaisser",
		"STATS_TOTAL_GOALS": "Total buts", "STATS_AVG_GOALS": "Buts par match",
		"STATS_SELECT_FAV_PROMPT": "Choisis ton équipe favorite pour suivre tes records et statistiques détaillées !",
		"STATS_CHOOSE_FAV_BTN": "CHOISIR UNE ÉQUIPE FAVORITE",
		"DUR_SHORT": "Court", "DUR_NORMAL": "Normal", "DUR_LONG": "Long",
		"EARNED_REWARD": "+%s %s gagnées !",
		"SQUAD_SUFFIX": "EFFECTIF", "TAP_TO_SWITCH_TEAM": "Appuie pour changer d'équipe",
		"SELECT_TEAM": "CHOISIR ÉQUIPE", "SEARCH_TEAM": "Chercher une équipe...",
		"VIP_TITLE": "MEMBRE CLUB ÉLITE", "VIP_DESC": "Sans pub • Jeu hors ligne • Tous les cosmétiques et matchs illimités",
		"HOUSE_AD_WHEEL_TITLE": "ROUE DE LA CHANCE",
		"HOUSE_AD_WHEEL_DESC": "Utilise ton tour gratuit du jour et gagne des pièces !",
		"HOUSE_AD_FAV_TITLE": "ÉQUIPE FAVORITE & STATS",
		"HOUSE_AD_FAV_DESC": "Choisis ton équipe et suis tes records et tes buts !",
		"HOUSE_AD_PRO_TITLE": "AVANTAGES CLUB ÉLITE",
		"HOUSE_AD_PRO_DESC": "Sans pub, hors ligne, tous les ballons, couronnes et matchs illimités !",
		"HOUSE_AD_QUEST_TITLE": "QUÊTES DU JOUR",
		"HOUSE_AD_QUEST_DESC": "Termine les quêtes du jour et gagne des pièces bonus !",
		"HOUSE_AD_TIP1_TITLE": "TACTIQUE : REBOND SUR LA BANDE",
		"HOUSE_AD_TIP1_DESC": "Utilise la courbe de l'arène pour tromper le gardien !",
		"HOUSE_AD_TIP2_TITLE": "EFFECTIF & CAPITAINE",
		"HOUSE_AD_TIP2_DESC": "Compose ton onze de départ et choisis ton capitaine !",
		"HOUSE_AD_WEB_TITLE": "CLASSEMENT LIVE : EBSTUDYO.COM",
		"HOUSE_AD_WEB_DESC": "Consulte le classement mondial et les records en ligne !",
		"UPDATE_BANNER_FMT": "Nouvelle version (v%s) disponible !",
		"UPDATE_BTN": "METTRE À JOUR",
		"OUR_GAMES_BTN": "Nos jeux",
		"OUR_GAMES_TITLE": "NOS JEUX",
		"OUR_GAMES_SUBTITLE": "Catalogue de jeux EB Stüdyo",
		"OUR_GAMES_PLAY_STORE": "GOOGLE PLAY",
		"OUR_GAMES_RATE": "NOTER",
		"OUR_GAMES_OPEN_WEB": "SITE WEB",
		"OUR_GAMES_COMING_SOON": "BIENTÔT",
		"OUR_GAMES_STUDIO_BTN": "VISITER",
		"OUR_GAMES_MORE_SOON": "D'autres jeux EB Stüdyo arriveront bientôt ici.",
		"SHOP_FREE_GIFT": "CADEAU GRATUIT (+50 Pièces)",
		"FREE_GIFT_TITLE": "CADEAU GRATUIT !",
		"WHEEL_EXTRA_REMAINING": "Tours bonus restants",
		"WHEEL_EXTRA_READY": "Tour gratuit bonus prêt !",
		"WHEEL_NEXT_SPIN_PREFIX": "Prochain tour dans : ",
		"UNLIMITED_MATCHES_LABEL": "MATCHS ILLIMITÉS"
	}
}


var white = Color.WHITE
var neon_green = Color8(57, 255, 20)
var glass_panel = Color8(25, 35, 55, 200)
var header_glass = Color8(20, 30, 45, 180)

var TEAM_NAMES = []
var search_bar_home: LineEdit
var search_bar_away: LineEdit
var league_dropdown_home: OptionButton
var league_dropdown_away: OptionButton
var home_list: VBoxContainer
var away_list: VBoxContainer
var home_lbl: Label
var away_lbl: Label
var home_selected: bool = false
var away_selected: bool = false
var lang_btn: Button
var settings_overlay: ColorRect
var player_list_overlay: ColorRect
var ui_labels = []
var burger_menu_overlay: Control = null
var ui_separators = []

var home_preview: Control
var away_preview: Control
var team_matchup_panel: PanelContainer
var home_team_card: PanelContainer
var away_team_card: PanelContainer
var versus_badge: Button

var active_theme: Dictionary
var bg_grad: Gradient
var bg_pattern_canvas: Control = null

var fav_h_btn: Button
var fav_a_btn: Button

var temp_settings = {}
var start_match_btn: Button
var match_fee_badge: PanelContainer = null
var match_fee_lbl: Label = null
var match_fee_icon: TextureRect = null
var match_fee_chip: PanelContainer = null
var match_fee_chip_lbl: Label = null
var match_fee_divider: ColorRect = null
var match_fee_dots: Control = null
var rand_h_btn: Button
var rand_a_btn: Button
var single_random_btn: Button = null
var top_stripe_panel: PanelContainer
var main_scroll: ScrollContainer
var home_scroll: ScrollContainer = null
var away_scroll: ScrollContainer = null

# --- TAB NAVIGATION ---
var current_tab: int = 1   # 0=Stats, 1=Home, 2=Shop
var tabs_hbox: HBoxContainer
var tab_container: Control
var nav_bar_panel: PanelContainer
var nav_bar_btns: Array = []
var swipe_start: Vector2 = Vector2.ZERO
var swipe_active: bool = false
var gesture_direction: String = "none"
var is_rewarded_loading: bool = false
var is_refreshing_shop: bool = false
var shop_cosmetic_category: int = 0
var swipe_threshold: float = 60.0
var stats_scroll: ScrollContainer = null
var shop_scroll_node: ScrollContainer = null
var shop_balls_scroll: ScrollContainer = null
var shop_hats_scroll: ScrollContainer = null
var badge_textures: Dictionary = {}  # Preloaded at _ready() for badge overlay on preview balls
var burger_btn: Button
var is_refreshing_stats: bool = false
var tutorial_overlay: Control = null
var tutorial_step: int = 1
var tutorial_card: PanelContainer = null
var tutorial_canvas: Control = null
var tutorial_step_bars: Array[Panel] = []
var tutorial_next_btn: Button = null
var tutorial_title_lbl: Label = null
var tutorial_desc_lbl: Label = null
var tutorial_finish_panel: PanelContainer = null
var tutorial_finish_lbl: Label = null
var vip_top_bar: Control = null
var vip_title_lbl: Label = null
var vip_desc_lbl: Label = null
var house_ad_bar: Control = null
var house_ad_timer: Timer = null
var house_ad_idx: int = 0
var house_ad_icon_lbl: Label = null
var house_ad_icon_rect: TextureRect = null
var house_ad_title_lbl: Label = null
var house_ad_desc_lbl: Label = null
var house_ad_panel: PanelContainer = null

const SKETCH_COL: Color = Color(0.95, 0.96, 0.98, 0.82)
const SKETCH_SHADOW_COL: Color = Color(0.02, 0.06, 0.10, 0.40)
const SKETCH_ACCENT_COL: Color = Color(0.0, 0.92, 0.80, 0.90)
const MENU_BANNER_ID = "ca-app-pub-7323450546679743/4717442614"
var menu_banner_ad_id: String = ""
var shop_notification_dot: Panel
var update_notice_banner: Control = null

var is_banner_loading: bool = false
var menu_banner_retry_count: int = 0
var rewarded_retry_count: int = 0
const MAX_MENU_AD_RETRIES: int = 3
var is_tablet: bool = false

# ======================================================
# 3D TACTILE BUTTON STYLING HELPER
# ======================================================
func create_3d_button_style(bg_col: Color, border_bottom_col: Color = Color.TRANSPARENT, radius: int = 14, depth: int = 4, pad_x: int = 20, pad_y: int = 10) -> Dictionary:
	if border_bottom_col == Color.TRANSPARENT:
		border_bottom_col = bg_col.darkened(0.32)
	
	var norm = StyleBoxFlat.new()
	norm.bg_color = bg_col
	norm.corner_radius_top_left = radius; norm.corner_radius_top_right = radius
	norm.corner_radius_bottom_left = radius; norm.corner_radius_bottom_right = radius
	norm.border_width_bottom = depth
	norm.border_color = border_bottom_col
	norm.content_margin_top = pad_y
	norm.content_margin_bottom = pad_y
	norm.content_margin_left = pad_x
	norm.content_margin_right = pad_x
	
	var hov = norm.duplicate()
	hov.bg_color = bg_col.lightened(0.08)
	
	var pres = norm.duplicate()
	pres.border_width_bottom = 0
	pres.content_margin_top = pad_y + depth
	pres.content_margin_bottom = max(0, pad_y - depth)
	
	var dis = norm.duplicate()
	dis.bg_color = Color8(35, 45, 60, 200)
	dis.border_color = Color8(20, 25, 35, 200)
	
	return {"normal": norm, "hover": hov, "pressed": pres, "disabled": dis, "focus": norm}

func apply_3d_style_to_button(btn: Button, bg_col: Color, border_bottom_col: Color = Color.TRANSPARENT, radius: int = 14, depth: int = 4, pad_x: int = 20, pad_y: int = 10):
	var styles = create_3d_button_style(bg_col, border_bottom_col, radius, depth, pad_x, pad_y)
	btn.add_theme_stylebox_override("normal", styles["normal"])
	btn.add_theme_stylebox_override("hover", styles["hover"])
	btn.add_theme_stylebox_override("pressed", styles["pressed"])
	btn.add_theme_stylebox_override("focus", styles["focus"])
	btn.add_theme_stylebox_override("disabled", styles["disabled"])

func _ready():
	Engine.time_scale = 1.0 
	print("READY IS RUNNING")
	
	active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	if not Global.cloud_save_restored.is_connected(_on_cloud_save_restored):
		Global.cloud_save_restored.connect(_on_cloud_save_restored)
	if not Global.account_identity_changed.is_connected(_on_account_identity_changed):
		Global.account_identity_changed.connect(_on_account_identity_changed)
	
	# Initialize Google Play Billing
	if Engine.has_singleton("GodotGooglePlayBilling"):
		billing = BillingClient.new()
		add_child(billing)
		
		# Connect signals
		billing.connected.connect(_on_billing_connected)
		billing.disconnected.connect(_on_billing_disconnected)
		billing.connect_error.connect(_on_billing_connect_error)
		billing.on_purchase_updated.connect(_on_billing_purchases_updated_dict)
		billing.acknowledge_purchase_response.connect(_on_billing_acknowledge_purchase_response)
		billing.query_purchases_response.connect(_on_billing_query_purchases_response)
		billing.query_product_details_response.connect(_on_billing_query_product_details_response)
		
		# Start connection
		billing.start_connection()
	
	# Initialize or retrieve AdMob singleton node safely
	var admob_node = Global.init_admob()
	
	if admob_node:
		var sig_map = {
			"rewarded_ad_user_earned_reward": "_on_rewarded_video_earned",
			"rewarded_ad_loaded": "_on_rewarded_ad_loaded",
			"rewarded_ad_dismissed_full_screen_content": "_on_rewarded_dismissed",
			"rewarded_ad_failed_to_show_full_screen_content": "_on_rewarded_failed_to_show",
			"rewarded_ad_failed_to_load": "_on_rewarded_failed_to_load",
			"banner_ad_loaded": "_on_banner_loaded",
			"banner_ad_failed_to_load": "_on_banner_failed_to_load",
			"initialization_completed": "_on_admob_initialized"
		}
		for sig in sig_map:
			var method = sig_map[sig]
			if admob_node.has_signal(sig):
				for conn in admob_node.get_signal_connection_list(sig):
					var target = conn.get("callable", null)
					if target and not is_instance_valid(target.get_object()):
						admob_node.disconnect(sig, target)
				if not admob_node.is_connected(sig, Callable(self, method)):
					admob_node.connect(sig, Callable(self, method))
		
		_request_rewarded_ad()
		Global.maybe_preload_interstitial_if_due()
	_update_shop_notification()

	# Lobi müziği: menüye her dönüşte (oyun başlatılıp geri dönüldü de dahil) güvenli şekilde çalsın.
	Global.play_menu_music()
	Global.load_stats()  # Load persisted match history from disk
	# Badge overlay textures loaded on-demand and cached in badge_textures for instant startup
	badge_textures = {}
	
	var bg = TextureRect.new()
	bg_grad = Gradient.new()
	var grad_tex = GradientTexture2D.new()
	grad_tex.gradient = bg_grad
	grad_tex.fill_from = Vector2(0, 0)
	grad_tex.fill_to = Vector2(0, 1)
	grad_tex.width = 64 
	grad_tex.height = 64
	bg.texture = grad_tex
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg)
	
	bg_pattern_canvas = Control.new()
	bg_pattern_canvas.name = "BgWatermarkPattern"
	bg_pattern_canvas.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	bg_pattern_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bg_pattern_canvas.draw.connect(func(): _draw_bg_watermark_pattern(bg_pattern_canvas))
	add_child(bg_pattern_canvas)
	
	active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	bg_grad.set_color(0, active_theme.bg_top)
	bg_grad.set_color(1, active_theme.bg_bottom)
	
	await get_tree().process_frame
	# --- TAB CONTAINER SYSTEM ---
	# A clipping Control that holds 3 side-by-side pages
	tab_container = Control.new()
	tab_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	tab_container.clip_contents = true
	add_child(tab_container)

	# Horizontal strip of 3 pages, each screen-width wide
	tabs_hbox = HBoxContainer.new()
	tabs_hbox.add_theme_constant_override("separation", 0)
	tabs_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tabs_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	tab_container.add_child(tabs_hbox)
	# We'll size tabs_hbox after viewport is known (call_deferred)
	call_deferred("_init_tab_sizes")

	# --- PAGE 0: STATS TAB (Lazy Loaded with Ghost Screen placeholder) ---
	var stats_placeholder = _create_skeleton_loader("stats")
	stats_placeholder.name = "Stats_Placeholder"
	tabs_hbox.add_child(stats_placeholder)

	# --- PAGE 1: HOME TAB (existing main menu UI) ---
	var vp_size = get_viewport_rect().size
	var vp_w = vp_size.x
	var vp_h = vp_size.y
	is_tablet = (vp_h / vp_w) < 1.9
	var max_w = min(vp_w - 32.0, 660.0)

	var main_margin = MarginContainer.new()
	main_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	main_margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_margin.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_margin.add_theme_constant_override("margin_top", 135 if is_tablet else 145)
	main_margin.add_theme_constant_override("margin_bottom", 110 if is_tablet else 118)
	main_margin.add_theme_constant_override("margin_left", 20)
	main_margin.add_theme_constant_override("margin_right", 20)
	tabs_hbox.add_child(main_margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	main_vbox.add_theme_constant_override("separation", 10)
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_margin.add_child(main_vbox)

	# --- ÜST BAR (Dil Butonu & Menü Butonu & Başlık) ---
	var top_hbox = HBoxContainer.new()
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.custom_minimum_size = Vector2(660, 60)
	main_vbox.add_child(top_hbox)
	
	var lang_box = HBoxContainer.new()
	lang_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	lang_box.custom_minimum_size = Vector2(125, 60)
	top_hbox.add_child(lang_box)
	
	# --- DİL SEÇİMİ (Modern Cam Kapsül Buton [ 🌐 TR ]) ---
	var lang_pill_style = StyleBoxFlat.new()
	lang_pill_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	lang_pill_style.corner_radius_top_left = 16; lang_pill_style.corner_radius_top_right = 16
	lang_pill_style.corner_radius_bottom_left = 16; lang_pill_style.corner_radius_bottom_right = 16
	lang_pill_style.border_width_left = 2; lang_pill_style.border_width_right = 2
	lang_pill_style.border_width_top = 2; lang_pill_style.border_width_bottom = 4
	lang_pill_style.border_color = active_theme.accent
	lang_pill_style.shadow_color = Color8(0, 0, 0, 100)
	lang_pill_style.shadow_size = 6
	lang_pill_style.content_margin_left = 14; lang_pill_style.content_margin_right = 16
	lang_pill_style.content_margin_top = 8; lang_pill_style.content_margin_bottom = 8
	
	var lang_pill_hover = lang_pill_style.duplicate()
	lang_pill_hover.bg_color = active_theme.bg_bottom.darkened(0.1)
	lang_pill_hover.border_color = active_theme.accent.lightened(0.2)
	
	var lang_pill_pressed = lang_pill_style.duplicate()
	lang_pill_pressed.border_width_bottom = 2
	lang_pill_pressed.content_margin_top = 10
	
	lang_btn = Button.new()
	var lang_icon = preload("res://languageicon.svg")
	lang_btn.icon = lang_icon
	lang_btn.text = " " + Global.current_lang
	lang_btn.add_theme_font_override("font", custom_font)
	lang_btn.add_theme_font_size_override("font_size", 30)
	lang_btn.add_theme_color_override("font_color", Color.WHITE)
	lang_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 150))
	lang_btn.add_theme_constant_override("shadow_offset_y", 1)
	lang_btn.expand_icon = true
	lang_btn.add_theme_constant_override("icon_max_width", 30)
	lang_btn.add_theme_constant_override("h_separation", 10)
	# Keep the controls compact without compromising their 48 px touch target.
	lang_btn.custom_minimum_size = Vector2(128, 50)
	lang_btn.add_theme_stylebox_override("normal", lang_pill_style)
	lang_btn.add_theme_stylebox_override("hover", lang_pill_hover)
	lang_btn.add_theme_stylebox_override("pressed", lang_pill_pressed)
	lang_btn.add_theme_stylebox_override("focus", lang_pill_style)
	lang_box.add_child(lang_btn)
	
	ui_labels.append({"node": lang_btn, "key": "LANG_BTN", "type": "button_lang"})
	
	var lang_popup = PopupMenu.new()
	lang_popup.add_theme_font_override("font", custom_font)
	lang_popup.add_theme_font_size_override("font_size", 30)
	var popup_style = StyleBoxFlat.new()
	popup_style.bg_color = Color8(12, 22, 38, 248)
	popup_style.corner_radius_top_left = 12; popup_style.corner_radius_top_right = 12
	popup_style.corner_radius_bottom_left = 12; popup_style.corner_radius_bottom_right = 12
	popup_style.border_width_left = 2; popup_style.border_width_right = 2
	popup_style.border_width_top = 2; popup_style.border_width_bottom = 3
	popup_style.border_color = active_theme.accent
	popup_style.content_margin_left = 14; popup_style.content_margin_right = 14
	popup_style.content_margin_top = 8; popup_style.content_margin_bottom = 8
	lang_popup.add_theme_stylebox_override("panel", popup_style)
	var lang_hover = StyleBoxFlat.new()
	lang_hover.bg_color = active_theme.accent
	lang_hover.corner_radius_top_left = 8; lang_hover.corner_radius_top_right = 8
	lang_hover.corner_radius_bottom_left = 8; lang_hover.corner_radius_bottom_right = 8
	lang_hover.content_margin_left = 14; lang_hover.content_margin_right = 14
	lang_hover.content_margin_top = 6; lang_hover.content_margin_bottom = 6
	lang_popup.add_theme_stylebox_override("hover", lang_hover)
	lang_popup.add_theme_color_override("font_hover_color", Color.BLACK)
	lang_popup.add_item(" Türkçe (TR)", 0)
	lang_popup.add_item(" English (ENG)", 1)
	lang_popup.add_item(" Español (ESP)", 2)
	lang_popup.add_item(" Português (POR)", 3)
	lang_popup.add_item(" Italiano (ITA)", 4)
	lang_popup.add_item(" Русский (RUS)", 5)
	lang_popup.add_item(" O'zbekcha (UZB)", 6)
	lang_popup.add_item(" Deutsch (DEU)", 7)
	lang_popup.add_item(" Français (FRA)", 8)
	add_child(lang_popup)
	
	lang_btn.pressed.connect(func():
		lang_popup.position = Vector2(lang_btn.global_position.x, lang_btn.global_position.y + 54)
		lang_popup.popup()
	)
	
	lang_popup.id_pressed.connect(func(id):
		var lang_map = {0: "TR", 1: "ENG", 2: "ESP", 3: "POR", 4: "ITA", 5: "RUS", 6: "UZB", 7: "DEU", 8: "FRA"}
		_change_language(lang_map.get(id, "TR"))
	)
	
	var spacer1 = Control.new(); spacer1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(spacer1)
	
	var title_lbl = create_label_node("TEAM_SELECTION", white, 55)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title_lbl.add_theme_color_override("font_shadow_color", Color8(0,0,0,150))
	title_lbl.add_theme_constant_override("shadow_offset_y", 4)
	top_hbox.add_child(title_lbl)
	
	var spacer2 = Control.new(); spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(spacer2)
	
	var burger_box = HBoxContainer.new()
	burger_box.alignment = BoxContainer.ALIGNMENT_END
	burger_box.custom_minimum_size = Vector2(133, 60)
	top_hbox.add_child(burger_box)

	burger_btn = Button.new()
	burger_btn.icon = preload("res://menuburgericon.svg")
	burger_btn.expand_icon = true
	burger_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	burger_btn.add_theme_constant_override("icon_max_width", 32)
	burger_btn.custom_minimum_size = Vector2(66, 50)
	
	var burger_style = StyleBoxFlat.new()
	burger_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	burger_style.corner_radius_top_left = 16; burger_style.corner_radius_top_right = 16
	burger_style.corner_radius_bottom_left = 16; burger_style.corner_radius_bottom_right = 16
	burger_style.border_width_left = 2; burger_style.border_width_right = 2
	burger_style.border_width_top = 2; burger_style.border_width_bottom = 4
	burger_style.border_color = active_theme.accent
	burger_style.shadow_color = Color8(0, 0, 0, 100)
	burger_style.shadow_size = 6
	burger_style.content_margin_left = 10; burger_style.content_margin_right = 10
	burger_style.content_margin_top = 6; burger_style.content_margin_bottom = 6
	
	var burger_hover = burger_style.duplicate()
	burger_hover.bg_color = active_theme.bg_bottom.darkened(0.1)
	burger_hover.border_color = active_theme.accent.lightened(0.2)
	
	var burger_pressed = burger_style.duplicate()
	burger_pressed.border_width_bottom = 2
	burger_pressed.content_margin_top = 8

	burger_btn.add_theme_stylebox_override("normal", burger_style)
	burger_btn.add_theme_stylebox_override("hover", burger_hover)
	burger_btn.add_theme_stylebox_override("pressed", burger_pressed)
	burger_btn.add_theme_stylebox_override("focus", burger_style)
	burger_btn.pressed.connect(_toggle_burger_menu)
	burger_box.add_child(burger_btn)
	
	var menu_sep = HSeparator.new()
	main_vbox.add_child(menu_sep)
	ui_separators.append(menu_sep)
	
	var list_shifter = MarginContainer.new()
	list_shifter.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_shifter.size_flags_vertical = Control.SIZE_EXPAND_FILL
	main_vbox.add_child(list_shifter)
	
	var list_shifter_vbox = VBoxContainer.new()
	list_shifter_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	list_shifter_vbox.add_theme_constant_override("separation", 10)
	list_shifter_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_shifter_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	list_shifter.add_child(list_shifter_vbox)
	
	# --- YENI HAVALI LISTE PANELI ---
	var list_panel = PanelContainer.new()
	var lp_style = StyleBoxFlat.new()
	lp_style.bg_color = Color(0,0,0,0)
	list_panel.add_theme_stylebox_override("panel", lp_style)
	list_panel.custom_minimum_size = Vector2(660, 0)
	list_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list_shifter_vbox.add_child(list_panel)
	
	var main_cols_hbox = HBoxContainer.new()
	main_cols_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_cols_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_cols_hbox.add_theme_constant_override("separation", 20)

	# A single, compact matchup block keeps both selected teams together.
	team_matchup_panel = PanelContainer.new()
	team_matchup_panel.custom_minimum_size = Vector2(660, 152 if is_tablet else 164)
	team_matchup_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	list_shifter_vbox.add_child(team_matchup_panel)
	var matchup_hbox = HBoxContainer.new()
	matchup_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	matchup_hbox.add_theme_constant_override("separation", 12)
	team_matchup_panel.add_child(matchup_hbox)
	var make_team_card = func(is_home: bool) -> Dictionary:
		var card = PanelContainer.new()
		card.custom_minimum_size = Vector2(278, 130 if is_tablet else 142)
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		matchup_hbox.add_child(card)
		var card_hbox = HBoxContainer.new()
		card_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card_hbox.add_theme_constant_override("separation", 10)
		card.add_child(card_hbox)
		var preview = Control.new()
		preview.custom_minimum_size = Vector2(84, 84) if is_tablet else Vector2(96, 96)
		preview.draw.connect(func(): draw_ball_preview(preview, is_home))
		card_hbox.add_child(preview)
		var details = VBoxContainer.new()
		details.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		details.alignment = BoxContainer.ALIGNMENT_CENTER
		details.add_theme_constant_override("separation", 4)
		card_hbox.add_child(details)
		var name_label = Label.new()
		name_label.custom_minimum_size = Vector2(0, 42)
		name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		details.add_child(name_label)
		var favorite_btn = Button.new()
		favorite_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		favorite_btn.pressed.connect(func(): _set_favorite_team(is_home))
		details.add_child(favorite_btn)
		return {"card": card, "preview": preview, "label": name_label, "favorite": favorite_btn}
	var home_card = make_team_card.call(true)
	home_team_card = home_card["card"]
	home_preview = home_card["preview"]
	home_lbl = home_card["label"]
	fav_h_btn = home_card["favorite"]
	versus_badge = Button.new()
	versus_badge.custom_minimum_size = Vector2(54, 54)
	versus_badge.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	versus_badge.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	versus_badge.text = ""
	versus_badge.set_meta("custom_sfx", true)
	versus_badge.pressed.connect(_on_swap_teams_pressed)
	matchup_hbox.add_child(versus_badge)
	var vs_vbox = VBoxContainer.new()
	vs_vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vs_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vs_vbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vs_vbox.add_theme_constant_override("separation", -4)
	versus_badge.add_child(vs_vbox)
	var versus_label = Label.new()
	versus_label.text = "VS"
	versus_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	versus_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	versus_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	versus_label.add_theme_font_override("font", custom_font)
	versus_label.add_theme_font_size_override("font_size", 24)
	versus_label.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 160))
	versus_label.add_theme_constant_override("shadow_offset_y", 2)
	vs_vbox.add_child(versus_label)
	var swap_hint = Control.new()
	swap_hint.custom_minimum_size = Vector2(26, 10)
	swap_hint.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	swap_hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	swap_hint.draw.connect(func():
		var col = Color(1.0, 1.0, 1.0, 0.85)
		var y_mid = 5.0
		swap_hint.draw_line(Vector2(4, y_mid), Vector2(22, y_mid), col, 1.8, true)
		swap_hint.draw_polyline(PackedVector2Array([Vector2(8, y_mid - 3.0), Vector2(4, y_mid), Vector2(8, y_mid + 3.0)]), col, 1.8, true)
		swap_hint.draw_polyline(PackedVector2Array([Vector2(18, y_mid - 3.0), Vector2(22, y_mid), Vector2(18, y_mid + 3.0)]), col, 1.8, true)
	)
	vs_vbox.add_child(swap_hint)
	var away_card = make_team_card.call(false)
	away_team_card = away_card["card"]
	away_preview = away_card["preview"]
	away_lbl = away_card["label"]
	fav_a_btn = away_card["favorite"]

	list_panel.add_child(main_cols_hbox)
	
	var home_col = VBoxContainer.new()
	home_col.custom_minimum_size = Vector2(320, 0)
	home_col.add_theme_constant_override("separation", 0)
	main_cols_hbox.add_child(home_col)
	
	var away_col = VBoxContainer.new()
	away_col.custom_minimum_size = Vector2(320, 0)
	away_col.add_theme_constant_override("separation", 0)
	main_cols_hbox.add_child(away_col)
	
	# The shared matchup block above replaces the old Home/Away headings.
	
	var filter_style = StyleBoxFlat.new()
	filter_style.bg_color = active_theme.bg_bottom
	filter_style.corner_radius_top_left = 12; filter_style.corner_radius_top_right = 12
	filter_style.corner_radius_bottom_left = 12; filter_style.corner_radius_bottom_right = 12
	filter_style.border_width_bottom = 3
	filter_style.border_color = active_theme.accent.darkened(0.5)
	filter_style.content_margin_left = 20; filter_style.content_margin_right = 20
	
	var dropdown_arrow = preload("res://dropdownarrow.svg")
	
	league_dropdown_home = OptionButton.new()
	league_dropdown_home.custom_minimum_size = Vector2(320, 48 if is_tablet else 56)
	league_dropdown_home.alignment = HORIZONTAL_ALIGNMENT_CENTER
	league_dropdown_home.add_theme_font_override("font", custom_font)
	league_dropdown_home.add_theme_font_size_override("font_size", 26 if is_tablet else 30)
	league_dropdown_home.add_theme_stylebox_override("normal", filter_style)
	league_dropdown_home.add_theme_stylebox_override("hover", filter_style)
	league_dropdown_home.add_theme_stylebox_override("pressed", filter_style)
	league_dropdown_home.add_theme_icon_override("arrow", dropdown_arrow)
	league_dropdown_home.add_theme_constant_override("arrow_margin", 16)
	home_col.add_child(league_dropdown_home)
	league_dropdown_home.item_selected.connect(_on_filter_changed)
	
	league_dropdown_away = OptionButton.new()
	league_dropdown_away.custom_minimum_size = Vector2(320, 48 if is_tablet else 56)
	league_dropdown_away.alignment = HORIZONTAL_ALIGNMENT_CENTER
	league_dropdown_away.add_theme_font_override("font", custom_font)
	league_dropdown_away.add_theme_font_size_override("font_size", 26 if is_tablet else 30)
	league_dropdown_away.add_theme_stylebox_override("normal", filter_style)
	league_dropdown_away.add_theme_stylebox_override("hover", filter_style)
	league_dropdown_away.add_theme_stylebox_override("pressed", filter_style)
	league_dropdown_away.add_theme_icon_override("arrow", dropdown_arrow)
	league_dropdown_away.add_theme_constant_override("arrow_margin", 16)
	away_col.add_child(league_dropdown_away)
	league_dropdown_away.item_selected.connect(_on_filter_changed)
	
	# Gap between league dropdown and search bar
	var s_gap_h = Control.new(); s_gap_h.custom_minimum_size = Vector2(0, 6 if is_tablet else 8); home_col.add_child(s_gap_h)
	var s_gap_a = Control.new(); s_gap_a.custom_minimum_size = Vector2(0, 6 if is_tablet else 8); away_col.add_child(s_gap_a)
	
	search_bar_home = LineEdit.new()
	search_bar_home.custom_minimum_size = Vector2(320, 48 if is_tablet else 56)
	search_bar_home.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	search_bar_home.alignment = HORIZONTAL_ALIGNMENT_CENTER
	search_bar_home.clear_button_enabled = true
	search_bar_home.add_theme_font_override("font", custom_font)
	search_bar_home.add_theme_font_size_override("font_size", 26 if is_tablet else 30)
	search_bar_home.add_theme_stylebox_override("normal", filter_style)
	search_bar_home.add_theme_stylebox_override("focus", filter_style)
	search_bar_home.text_changed.connect(_on_filter_changed)
	ui_labels.append({"node": search_bar_home, "key": "SEARCH", "type": "placeholder"})
	home_col.add_child(search_bar_home)
	
	search_bar_away = LineEdit.new()
	search_bar_away.custom_minimum_size = Vector2(320, 48 if is_tablet else 56)
	search_bar_away.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	search_bar_away.alignment = HORIZONTAL_ALIGNMENT_CENTER
	search_bar_away.clear_button_enabled = true
	search_bar_away.add_theme_font_override("font", custom_font)
	search_bar_away.add_theme_font_size_override("font_size", 26 if is_tablet else 30)
	search_bar_away.add_theme_stylebox_override("normal", filter_style)
	search_bar_away.add_theme_stylebox_override("focus", filter_style)
	search_bar_away.text_changed.connect(_on_filter_changed)
	ui_labels.append({"node": search_bar_away, "key": "SEARCH", "type": "placeholder"})
	away_col.add_child(search_bar_away)
	
	setup_filters()
	
	# Discrete column spacer below search bar
	var s_gap_search_h = Control.new(); s_gap_search_h.custom_minimum_size = Vector2(0, 4 if is_tablet else 6); home_col.add_child(s_gap_search_h)
	var s_gap_search_a = Control.new(); s_gap_search_a.custom_minimum_size = Vector2(0, 4 if is_tablet else 6); away_col.add_child(s_gap_search_a)
	
	var create_team_col_scroll = func(scroll_name: String) -> ScrollContainer:
		var sc = ScrollContainer.new()
		sc.name = scroll_name
		sc.custom_minimum_size = Vector2(320, 140 if is_tablet else 200)
		sc.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
		sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		return sc
	
	var lists_hbox = HBoxContainer.new()
	lists_hbox.name = "TeamListsHBox"
	lists_hbox.custom_minimum_size = Vector2(max_w, 140 if is_tablet else 200)
	lists_hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	lists_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	lists_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lists_hbox.add_theme_constant_override("separation", 20) # Match header columns gap
	list_shifter_vbox.add_child(lists_hbox)
	
	home_scroll = create_team_col_scroll.call("HomeScrollContainer")
	lists_hbox.add_child(home_scroll)
	main_scroll = home_scroll
	
	away_scroll = create_team_col_scroll.call("AwayScrollContainer")
	lists_hbox.add_child(away_scroll)
	
	home_list = VBoxContainer.new()
	home_list.mouse_filter = Control.MOUSE_FILTER_PASS
	home_list.custom_minimum_size = Vector2(320, 0)
	home_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	home_list.add_theme_constant_override("separation", 6 if is_tablet else 8)
	home_scroll.add_child(home_list)
	
	away_list = VBoxContainer.new()
	away_list.mouse_filter = Control.MOUSE_FILTER_PASS
	away_list.custom_minimum_size = Vector2(320, 0)
	away_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	away_list.add_theme_constant_override("separation", 6 if is_tablet else 8)
	away_scroll.add_child(away_list)
	
	Global.apply_pending_deep_link()
	TEAM_NAMES = Global.TEAMS.keys()
	home_selected = Global.home_selected
	away_selected = Global.away_selected
	_sync_league_dropdown_to_team(Global.home_team_name, true, false)
	_sync_league_dropdown_to_team(Global.away_team_name, false, false)
	populate_teams()
	call_deferred("_scroll_team_lists_to_selected", true, true, false)
	
	# --- RASTGELE, MAC HAKKI KARTI & MACI BASLAT DOCK ALANI ---
	var pre_action_gap = Control.new()
	pre_action_gap.custom_minimum_size = Vector2(0, 6 if is_tablet else 8)
	list_shifter_vbox.add_child(pre_action_gap)

	# Ust Satir: Rastgele Butonu (Sol) & Mac Giris / Ucretsiz Mac Durum Karti (Sag)
	var action_top_hbox = HBoxContainer.new()
	action_top_hbox.name = "ActionTopHBox"
	action_top_hbox.custom_minimum_size = Vector2(max_w, 50 if is_tablet else 54)
	action_top_hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	action_top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	action_top_hbox.add_theme_constant_override("separation", 12)
	list_shifter_vbox.add_child(action_top_hbox)

	# 1. RASTGELE BUTONU (Modern Cam Panel, Crisp SVG Shuffle Ikon & Taktil 3D Cerceve)
	single_random_btn = Button.new()
	single_random_btn.name = "SingleRandomButton"
	single_random_btn.custom_minimum_size = Vector2(0, 50 if is_tablet else 54)
	single_random_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	single_random_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var s_rand_style = StyleBoxFlat.new()
	s_rand_style.bg_color = active_theme.bg_bottom.darkened(0.28)
	s_rand_style.bg_color.a = 0.94
	s_rand_style.corner_radius_top_left = 14; s_rand_style.corner_radius_top_right = 14
	s_rand_style.corner_radius_bottom_left = 14; s_rand_style.corner_radius_bottom_right = 14
	s_rand_style.border_width_left = 2; s_rand_style.border_width_right = 2
	s_rand_style.border_width_top = 2; s_rand_style.border_width_bottom = 4
	s_rand_style.border_color = active_theme.accent.lightened(0.12)
	s_rand_style.shadow_color = Color8(0, 0, 0, 140)
	s_rand_style.shadow_size = 8
	s_rand_style.shadow_offset = Vector2(0, 2)
	single_random_btn.add_theme_stylebox_override("normal", s_rand_style)

	var s_rand_hover = s_rand_style.duplicate()
	s_rand_hover.bg_color = active_theme.bg_bottom.lightened(0.06)
	s_rand_hover.border_color = active_theme.accent.lightened(0.3)
	single_random_btn.add_theme_stylebox_override("hover", s_rand_hover)

	var s_rand_press = s_rand_style.duplicate()
	s_rand_press.border_width_bottom = 2
	s_rand_press.content_margin_top = 4
	single_random_btn.add_theme_stylebox_override("pressed", s_rand_press)
	single_random_btn.add_theme_stylebox_override("focus", s_rand_style)

	var rand_hb = HBoxContainer.new()
	rand_hb.name = "RandHBox"
	rand_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	rand_hb.set_anchors_preset(Control.PRESET_FULL_RECT)
	rand_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rand_hb.add_theme_constant_override("separation", 10)
	single_random_btn.add_child(rand_hb)

	var rand_icon_rect = TextureRect.new()
	rand_icon_rect.name = "RandomIcon"
	if ResourceLoader.exists("res://random_shuffle_icon.svg"):
		rand_icon_rect.texture = TEX_RANDOM_SHUFFLE
	rand_icon_rect.custom_minimum_size = Vector2(22, 22)
	rand_icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rand_icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	rand_icon_rect.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	rand_icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rand_icon_rect.modulate = active_theme.get("text", Color.WHITE)
	rand_icon_rect.draw.connect(func():
		if rand_icon_rect.texture == null:
			var sz = rand_icon_rect.size
			rand_icon_rect.draw_line(Vector2(3, sz.y - 5), Vector2(sz.x - 4, 5), Color.WHITE, 2.4, true)
			rand_icon_rect.draw_line(Vector2(3, 5), Vector2(sz.x - 4, sz.y - 5), Color.WHITE, 2.4, true)
	)
	rand_hb.add_child(rand_icon_rect)

	var rand_lbl = Label.new()
	rand_lbl.name = "RandomLabel"
	rand_lbl.text = LANG[Global.current_lang]["RANDOM"]
	rand_lbl.add_theme_font_override("font", custom_font)
	rand_lbl.add_theme_font_size_override("font_size", 24 if is_tablet else 26)
	rand_lbl.add_theme_color_override("font_color", Color.WHITE)
	rand_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 160))
	rand_lbl.add_theme_constant_override("shadow_offset_y", 2)
	rand_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	rand_hb.add_child(rand_lbl)

	single_random_btn.pressed.connect(_on_single_random_pressed)
	action_top_hbox.add_child(single_random_btn)
	ui_labels.append({"node": rand_lbl, "key": "RANDOM", "type": "label"})

	# 2. MAC HAKKI / ENERJI DURUM KARTI (Rastgele Butonuyla Dengeli 2. Sutun)
	match_fee_badge = PanelContainer.new()
	match_fee_badge.name = "MatchFeeBadge"
	match_fee_badge.custom_minimum_size = Vector2(0, 50 if is_tablet else 54)
	match_fee_badge.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var mfb_style = StyleBoxFlat.new()
	mfb_style.corner_radius_top_left = 14; mfb_style.corner_radius_top_right = 14
	mfb_style.corner_radius_bottom_left = 14; mfb_style.corner_radius_bottom_right = 14
	mfb_style.border_width_left = 2; mfb_style.border_width_right = 2
	mfb_style.border_width_top = 2; mfb_style.border_width_bottom = 4
	mfb_style.content_margin_left = 12; mfb_style.content_margin_right = 12
	mfb_style.content_margin_top = 4; mfb_style.content_margin_bottom = 5
	match_fee_badge.add_theme_stylebox_override("panel", mfb_style)

	var mfb_hbox = HBoxContainer.new()
	mfb_hbox.name = "MatchFeeHBox"
	mfb_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mfb_hbox.add_theme_constant_override("separation", 8)
	match_fee_badge.add_child(mfb_hbox)

	# Gold "PRO" chip replaces the crown emoji for a cleaner, premium label.
	match_fee_chip = PanelContainer.new()
	match_fee_chip.name = "ProChip"
	match_fee_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	match_fee_chip.visible = false
	var chip_style = StyleBoxFlat.new()
	chip_style.bg_color = Color8(255, 205, 78)
	chip_style.corner_radius_top_left = 7; chip_style.corner_radius_top_right = 7
	chip_style.corner_radius_bottom_left = 7; chip_style.corner_radius_bottom_right = 7
	chip_style.content_margin_left = 7; chip_style.content_margin_right = 8
	chip_style.content_margin_top = 1; chip_style.content_margin_bottom = 2
	chip_style.shadow_color = Color8(255, 190, 50, 90)
	chip_style.shadow_size = 5
	match_fee_chip.add_theme_stylebox_override("panel", chip_style)
	mfb_hbox.add_child(match_fee_chip)

	var chip_hbox = HBoxContainer.new()
	chip_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	chip_hbox.add_theme_constant_override("separation", 3)
	match_fee_chip.add_child(chip_hbox)

	var chip_crown = TextureRect.new()
	chip_crown.texture = preload("res://star_gold.svg")
	chip_crown.custom_minimum_size = Vector2(13, 13)
	chip_crown.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	chip_crown.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	chip_crown.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	chip_crown.modulate = Color8(52, 34, 6)
	chip_hbox.add_child(chip_crown)

	match_fee_chip_lbl = Label.new()
	match_fee_chip_lbl.text = "PRO"
	match_fee_chip_lbl.add_theme_font_override("font", custom_font)
	match_fee_chip_lbl.add_theme_font_size_override("font_size", 14)
	match_fee_chip_lbl.add_theme_color_override("font_color", Color8(52, 34, 6))
	match_fee_chip_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	chip_hbox.add_child(match_fee_chip_lbl)

	match_fee_divider = ColorRect.new()
	match_fee_divider.name = "MatchFeeDivider"
	match_fee_divider.custom_minimum_size = Vector2(1, 16)
	match_fee_divider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	match_fee_divider.color = Color8(255, 215, 120, 70)
	match_fee_divider.visible = false
	match_fee_divider.mouse_filter = Control.MOUSE_FILTER_IGNORE
	mfb_hbox.add_child(match_fee_divider)

	match_fee_icon = TextureRect.new()
	match_fee_icon.name = "MatchFeeIcon"
	if ResourceLoader.exists("res://match_ticket_icon.svg"):
		match_fee_icon.texture = TEX_MATCH_TICKET
	else:
		match_fee_icon.texture = preload("res://jeton_icon.svg")
	match_fee_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	match_fee_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	match_fee_icon.custom_minimum_size = Vector2(22, 22)
	match_fee_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	match_fee_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match_fee_icon.draw.connect(func():
		if match_fee_icon.texture == null:
			var sz = match_fee_icon.size
			match_fee_icon.draw_rect(Rect2(2, 5, sz.x - 4, sz.y - 10), Color.WHITE, false, 2.0)
			match_fee_icon.draw_circle(Vector2(sz.x * 0.5, sz.y * 0.5), 2.5, Color.WHITE)
	)
	mfb_hbox.add_child(match_fee_icon)

	var mfb_info_vbox = VBoxContainer.new()
	mfb_info_vbox.name = "MatchFeeInfoVBox"
	mfb_info_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	mfb_info_vbox.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	mfb_info_vbox.add_theme_constant_override("separation", 2)
	mfb_hbox.add_child(mfb_info_vbox)

	match_fee_lbl = Label.new()
	match_fee_lbl.name = "FeeLabel"
	match_fee_lbl.add_theme_font_override("font", custom_font)
	match_fee_lbl.add_theme_font_size_override("font_size", 20 if is_tablet else 22)
	match_fee_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	match_fee_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	mfb_info_vbox.add_child(match_fee_lbl)

	match_fee_dots = Control.new()
	match_fee_dots.name = "MatchFeeDots"
	match_fee_dots.custom_minimum_size = Vector2(96, 5)
	match_fee_dots.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	match_fee_dots.mouse_filter = Control.MOUSE_FILTER_IGNORE
	match_fee_dots.draw.connect(func():
		var rem = Global.get_remaining_free_matches()
		var total_dots = 5
		var seg_w = 15.0
		var gap = 4.5
		var total_w = total_dots * seg_w + (total_dots - 1) * gap
		var start_x = (match_fee_dots.size.x - total_w) * 0.5
		for i in range(total_dots):
			var r_box = Rect2(start_x + i * (seg_w + gap), 0.0, seg_w, 4.5)
			var c = Color8(64, 245, 138, 245) if i < rem else Color8(255, 255, 255, 42)
			match_fee_dots.draw_rect(r_box, c, true)
	)
	mfb_info_vbox.add_child(match_fee_dots)
	action_top_hbox.add_child(match_fee_badge)

	var badge_gap = Control.new()
	badge_gap.custom_minimum_size = Vector2(0, 4)
	list_shifter_vbox.add_child(badge_gap)

	# 3. YENI MACI BASLAT BUTONU (Arcade Saha Dokusu, Neon Cerceve & Ideal SVG Yon Oku)
	var start_btn = Button.new()
	start_btn.name = "StartMatchButton"
	start_btn.custom_minimum_size = Vector2(max_w, 74 if is_tablet else 82)
	start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	start_btn.size_flags_vertical = Control.SIZE_SHRINK_END
	start_btn.clip_contents = true

	var sb_normal = StyleBoxFlat.new()
	sb_normal.bg_color = active_theme.bg_bottom.darkened(0.20)
	sb_normal.bg_color.a = 0.96
	sb_normal.corner_radius_top_left = 18; sb_normal.corner_radius_top_right = 18
	sb_normal.corner_radius_bottom_left = 18; sb_normal.corner_radius_bottom_right = 18
	sb_normal.border_width_left = 2; sb_normal.border_width_right = 2
	sb_normal.border_width_top = 2; sb_normal.border_width_bottom = 5
	sb_normal.border_color = active_theme.accent.lightened(0.25)
	sb_normal.shadow_color = Color8(0, 0, 0, 160)
	sb_normal.shadow_size = 12
	sb_normal.shadow_offset = Vector2(0, 3)
	start_btn.add_theme_stylebox_override("normal", sb_normal)

	var sb_hover = sb_normal.duplicate()
	sb_hover.bg_color = active_theme.bg_bottom.lightened(0.08)
	sb_hover.border_color = active_theme.accent.lightened(0.40)
	start_btn.add_theme_stylebox_override("hover", sb_hover)

	var sb_press = sb_normal.duplicate()
	sb_press.border_width_bottom = 2
	sb_press.content_margin_top = 4
	start_btn.add_theme_stylebox_override("pressed", sb_press)
	start_btn.add_theme_stylebox_override("focus", sb_normal)

	# Saha Dokusu Katmani
	var field_tex = TextureRect.new()
	field_tex.name = "FieldTexture"
	field_tex.texture = preload("res://match_btn_pitch_lines.png")
	field_tex.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	field_tex.stretch_mode = TextureRect.STRETCH_SCALE
	field_tex.set_anchors_preset(Control.PRESET_FULL_RECT)
	field_tex.mouse_filter = Control.MOUSE_FILTER_IGNORE
	field_tex.modulate = Color(1, 1, 1, 0.40)
	start_btn.add_child(field_tex)

	# Buton Icerigi: Ortali Baslik ve Ideal SVG Sag Yon Oku
	var btn_hbox = HBoxContainer.new()
	btn_hbox.name = "BtnHBox"
	btn_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	btn_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	btn_hbox.add_theme_constant_override("separation", 12)
	start_btn.add_child(btn_hbox)

	var start_lbl = Label.new()
	start_lbl.name = "ButtonLabel"
	start_lbl.text = LANG[Global.current_lang]["START_MATCH"]
	start_lbl.add_theme_font_override("font", custom_font)
	start_lbl.add_theme_font_size_override("font_size", 42 if is_tablet else 48)
	start_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	start_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	start_lbl.add_theme_color_override("font_color", Color.WHITE)
	start_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	start_lbl.add_theme_constant_override("shadow_offset_y", 3)
	btn_hbox.add_child(start_lbl)

	var start_arrow_icon = TextureRect.new()
	start_arrow_icon.name = "ButtonArrowIcon"
	if ResourceLoader.exists("res://match_start_arrow.svg"):
		start_arrow_icon.texture = TEX_MATCH_START_ARROW
	start_arrow_icon.custom_minimum_size = Vector2(26, 26) if is_tablet else Vector2(28, 28)
	start_arrow_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	start_arrow_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	start_arrow_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	start_arrow_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	start_arrow_icon.modulate = active_theme.accent.lightened(0.35)
	start_arrow_icon.draw.connect(func():
		if start_arrow_icon.texture == null:
			var sz = start_arrow_icon.size
			var cy = sz.y * 0.5
			var pts1 = PackedVector2Array([
				Vector2(sz.x * 0.18, cy - sz.y * 0.34),
				Vector2(sz.x * 0.54, cy),
				Vector2(sz.x * 0.18, cy + sz.y * 0.34)
			])
			var pts2 = PackedVector2Array([
				Vector2(sz.x * 0.48, cy - sz.y * 0.34),
				Vector2(sz.x * 0.84, cy),
				Vector2(sz.x * 0.48, cy + sz.y * 0.34)
			])
			start_arrow_icon.draw_polyline(pts1, Color.WHITE, 3.2, true)
			start_arrow_icon.draw_polyline(pts2, Color.WHITE, 3.2, true)
	)
	btn_hbox.add_child(start_arrow_icon)

	start_btn.set_meta("custom_sfx", true)
	start_btn.pressed.connect(_on_start_match)
	list_shifter_vbox.add_child(start_btn)
	ui_labels.append({"node": start_lbl, "key": "START_MATCH", "type": "label"})
	start_match_btn = start_btn

	# Permanent PC-only Special Clashes category (auto-loads custom_vs_catalog.json & historic_matches_catalog.json)
	if OS.get_name() in ["Windows", "macOS", "Linux"]:
		var special_btn = Button.new()
		special_btn.text = "ÖZEL KARŞILAŞMALAR (PC)" if Global.current_lang == "TR" else "SPECIAL CLASHES (PC)"
		special_btn.custom_minimum_size = Vector2(280, 48)
		special_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		special_btn.add_theme_font_override("font", custom_font)
		special_btn.add_theme_font_size_override("font_size", 24)
		var sp_style = StyleBoxFlat.new()
		sp_style.bg_color = active_theme.bg_bottom.darkened(0.18)
		sp_style.border_color = active_theme.accent
		sp_style.set_border_width_all(2)
		sp_style.set_corner_radius_all(12)
		sp_style.content_margin_left = 18
		sp_style.content_margin_right = 18
		special_btn.add_theme_stylebox_override("normal", sp_style)
		var sp_hover = sp_style.duplicate()
		sp_hover.bg_color = active_theme.bg_bottom.lightened(0.08)
		special_btn.add_theme_stylebox_override("hover", sp_hover)
		special_btn.add_theme_stylebox_override("pressed", sp_hover)
		special_btn.pressed.connect(_show_pc_special_clashes_modal)
		list_shifter_vbox.add_child(special_btn)
	
	var post_start_spacer = Control.new()
	post_start_spacer.custom_minimum_size = Vector2(0, 26 if is_tablet else 34)
	list_shifter_vbox.add_child(post_start_spacer)
	
	temp_settings["master_vol"] = Global.master_vol
	temp_settings["vol_settings"] = Global.vol_settings.duplicate()
	temp_settings["shake_enabled"] = Global.shake_enabled
	temp_settings["vibration_enabled"] = Global.vibration_enabled
	temp_settings["analytics_enabled"] = Global.analytics_enabled
	temp_settings["notifications_enabled"] = Global.notifications_enabled
	temp_settings["match_duration"] = Global.match_duration
	temp_settings["current_theme"] = Global.current_theme
	
	setup_settings_overlay()
	update_theme_visuals()

	# --- PAGE 2: SHOP TAB (Lazy Loaded with Ghost Screen placeholder) ---
	var shop_placeholder = _create_skeleton_loader("shop")
	shop_placeholder.name = "Shop_Placeholder"
	tabs_hbox.add_child(shop_placeholder)

	# --- BOTTOM NAVIGATION BAR ---
	_build_bottom_nav()

	# Start on Home (tab index 1), instantly, no tween
	_switch_tab(1, true)
	_update_start_button_display()
	
	if Global.is_premium:
		_ensure_vip_top_bar()
	elif not Global.has_no_ads():
		_ensure_house_ad_bar()
		_ensure_menu_top_banner()
	
	_setup_admob()
	
	_connect_all_buttons(self)
	
	var returned_from_match = Global.came_from_completed_match
	Global.came_from_completed_match = false
	if Global.should_show_rating_prompt(returned_from_match):
		Global.call_deferred("request_native_in_app_review")
	elif returned_from_match and Global.login_method == "guest" and Global.matches_played_since_prompt >= 3:
		call_deferred("show_google_play_prompt")
	else:
		call_deferred("_maybe_show_daily_login_reward")
	call_deferred("_maybe_show_notification_permission_prompt")

	if not Global.update_available_detected.is_connected(_on_update_available_detected):
		Global.update_available_detected.connect(_on_update_available_detected)
	if not Global.remote_cosmetics_updated.is_connected(_on_remote_cosmetics_updated):
		Global.remote_cosmetics_updated.connect(_on_remote_cosmetics_updated)
	if not Global.remote_games_updated.is_connected(_on_remote_games_updated):
		Global.remote_games_updated.connect(_on_remote_games_updated)
	if not Global.remote_asset_downloaded.is_connected(_on_remote_asset_downloaded):
		Global.remote_asset_downloaded.connect(_on_remote_asset_downloaded)
	if not Global.ad_config_updated.is_connected(_on_ad_config_updated):
		Global.ad_config_updated.connect(_on_ad_config_updated)
	if not Global.network_restored.is_connected(_on_network_restored):
		Global.network_restored.connect(_on_network_restored)
	Global.check_for_app_update()
	Global.fetch_remote_cosmetics()
	Global.fetch_remote_games()
	Global.fetch_remote_ad_config(not Global._is_network_verified)
	if Global.update_available and not Global.update_notice_dismissed_this_session:
		call_deferred("_show_update_notice_banner", Global.latest_remote_version_name, Global.latest_store_url)


func _maybe_show_daily_login_reward():
	if not is_inside_tree() or Global.is_automation_mode:
		return
	if max(Global.lifetime_matches_played, Global.match_history.size()) < 1:
		return
	if not Global.can_claim_daily_login_reward():
		return
	if is_instance_valid(daily_login_overlay):
		daily_login_overlay.queue_free()
		daily_login_overlay = null

	var next_day = Global.get_next_login_streak_day()
	var reward_coins = int(Global.DAILY_LOGIN_REWARDS[next_day - 1])
	var lang = Global.current_lang
	var body_font = preload("res://Teko-SemiBold.ttf")

	var title_txt = "GÜNLÜK GİRİŞ ÖDÜLÜ"
	var sub_txt = "Her gün gir, serini bozmadan 500 Jetona kadar kazan!"
	var day_prefix = "GÜN"
	var claim_txt = "ÖDÜLÜ AL  +%d" % reward_coins
	if lang == "ENG":
		title_txt = "DAILY LOGIN REWARD"
		sub_txt = "Return daily to keep your streak and earn up to 500 Coins!"
		day_prefix = "DAY"
		claim_txt = "CLAIM  +%d" % reward_coins
	elif lang == "ESP":
		title_txt = "RECOMPENSA DIARIA"
		sub_txt = "¡Vuelve cada día y gana hasta 500 Monedas!"
		day_prefix = "DÍA"
		claim_txt = "RECLAMAR  +%d" % reward_coins
	elif lang == "POR":
		title_txt = "PRÉMIO DIÁRIO"
		sub_txt = "Volta todos os dias e ganha até 500 Moedas!"
		day_prefix = "DIA"
		claim_txt = "RECEBER  +%d" % reward_coins
	elif lang == "ITA":
		title_txt = "PREMIO GIORNALIERO"
		sub_txt = "Torna ogni giorno per guadagnare fino a 500 Monete!"
		day_prefix = "GIORNO"
		claim_txt = "RISCATTA  +%d" % reward_coins
	elif lang == "RUS":
		title_txt = "ЕЖЕДНЕВНАЯ НАГРАДА"
		sub_txt = "Заходи каждый день и получи до 500 Монет!"
		day_prefix = "ДЕНЬ"
		claim_txt = "ЗАБРАТЬ  +%d" % reward_coins
	elif lang == "UZB":
		title_txt = "KUNLIK KIRISH MUKOFOTI"
		sub_txt = "Har kuni kiring va 500 Tangagacha yutib oling!"
		day_prefix = "KUN"
		claim_txt = "OLISH  +%d" % reward_coins
	elif lang == "DEU":
		title_txt = "TÄGLICHE BELOHNUNG"
		sub_txt = "Komm täglich wieder und verdiene bis zu 500 Münzen!"
		day_prefix = "TAG"
		claim_txt = "ABHOLEN  +%d" % reward_coins
	elif lang == "FRA":
		title_txt = "RÉCOMPENSE DU JOUR"
		sub_txt = "Reviens chaque jour et gagne jusqu'à 500 Pièces !"
		day_prefix = "JOUR"
		claim_txt = "RÉCLAMER  +%d" % reward_coins

	var jeton_tex: Texture2D = load("res://jeton_icon.svg") if ResourceLoader.exists("res://jeton_icon.svg") else null
	var vp = get_viewport_rect().size
	var modal_w = clampf(vp.x * 0.92, 350.0, 500.0)

	daily_login_overlay = Control.new()
	daily_login_overlay.name = "DailyLoginRewardOverlay"
	daily_login_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	daily_login_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	daily_login_overlay.z_index = 125
	add_child(daily_login_overlay)

	var dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.74)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	daily_login_overlay.add_child(dim)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	daily_login_overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(modal_w, 0)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var p_sb = StyleBoxFlat.new()
	var bg_col = active_theme.bg_bottom.darkened(0.24)
	p_sb.bg_color = Color(bg_col.r, bg_col.g, bg_col.b, 0.98)
	p_sb.corner_radius_top_left = 24; p_sb.corner_radius_top_right = 24
	p_sb.corner_radius_bottom_left = 24; p_sb.corner_radius_bottom_right = 24
	p_sb.border_width_left = 2; p_sb.border_width_right = 2
	p_sb.border_width_top = 2; p_sb.border_width_bottom = 4
	p_sb.border_color = active_theme.accent
	p_sb.shadow_color = Color8(0, 0, 0, 200)
	p_sb.shadow_size = 28
	p_sb.content_margin_left = 20; p_sb.content_margin_right = 20
	p_sb.content_margin_top = 18; p_sb.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", p_sb)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	# Standardized Modal Header (matches Our Games & Daily Quests)
	var header_hb = HBoxContainer.new()
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hb.add_theme_constant_override("separation", 12)
	vbox.add_child(header_hb)

	var hdr_badge = PanelContainer.new()
	hdr_badge.custom_minimum_size = Vector2(48, 48)
	var hbs = StyleBoxFlat.new()
	hbs.bg_color = active_theme.accent.darkened(0.18)
	hbs.corner_radius_top_left = 14; hbs.corner_radius_top_right = 14
	hbs.corner_radius_bottom_left = 14; hbs.corner_radius_bottom_right = 14
	hbs.border_width_bottom = 3
	hbs.border_color = active_theme.accent.darkened(0.45)
	hbs.content_margin_left = 10; hbs.content_margin_right = 10
	hbs.content_margin_top = 10; hbs.content_margin_bottom = 10
	hdr_badge.add_theme_stylebox_override("panel", hbs)
	if jeton_tex:
		var hdr_icon = TextureRect.new()
		hdr_icon.texture = jeton_tex
		hdr_icon.custom_minimum_size = Vector2(28, 28)
		hdr_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		hdr_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		hdr_badge.add_child(hdr_icon)
	header_hb.add_child(hdr_badge)

	var title_vb = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_vb.add_theme_constant_override("separation", -2)
	header_hb.add_child(title_vb)

	var t_lbl = Label.new()
	t_lbl.text = title_txt
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 30)
	t_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(t_lbl, 2, Color8(0, 0, 0, 220))
	title_vb.add_child(t_lbl)

	var s_lbl = Label.new()
	s_lbl.text = sub_txt
	s_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	s_lbl.add_theme_font_override("font", body_font)
	s_lbl.add_theme_font_size_override("font_size", 18)
	s_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96, 0.88))
	title_vb.add_child(s_lbl)

	var close_btn = Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(48, 48)
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(close_btn, active_theme.bg_bottom.darkened(0.36), active_theme.bg_bottom.darkened(0.54), 14, 3.0, 6, 4)
	close_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(daily_login_overlay):
			daily_login_overlay.queue_free()
			daily_login_overlay = null
		call_deferred("_maybe_show_notification_permission_prompt")
	)
	header_hb.add_child(close_btn)

	var top_div = ColorRect.new()
	top_div.custom_minimum_size = Vector2(0, 2)
	top_div.color = Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.35)
	vbox.add_child(top_div)

	# 7-Day Grid (Row 1: Days 1-4, Row 2: Days 5-7 centered)
	var slot_w = clampf((modal_w - 64.0) / 4.0, 74.0, 106.0)
	var build_day_slot = func(idx: int) -> PanelContainer:
		var day_num = idx + 1
		var amt = int(Global.DAILY_LOGIN_REWARDS[idx])
		var is_today = (day_num == next_day)
		var is_past = (day_num < next_day)
		var is_jackpot = (day_num == 7)
		var slot = PanelContainer.new()
		slot.custom_minimum_size = Vector2(slot_w * (1.28 if is_jackpot else 1.0), 82)
		var sl_sb = StyleBoxFlat.new()
		if is_today:
			sl_sb.bg_color = active_theme.accent.darkened(0.28)
			sl_sb.border_color = Color8(255, 212, 72)
			sl_sb.border_width_left = 2; sl_sb.border_width_right = 2
			sl_sb.border_width_top = 2; sl_sb.border_width_bottom = 4
		elif is_past:
			sl_sb.bg_color = active_theme.bg_bottom.darkened(0.42)
			sl_sb.border_color = Color8(52, 211, 153, 175)
			sl_sb.border_width_left = 2; sl_sb.border_width_right = 2
			sl_sb.border_width_top = 2; sl_sb.border_width_bottom = 3
		else:
			sl_sb.bg_color = active_theme.bg_bottom.darkened(0.36)
			sl_sb.border_color = Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.38 if is_jackpot else 0.22)
			sl_sb.border_width_left = 1; sl_sb.border_width_right = 1
			sl_sb.border_width_top = 1; sl_sb.border_width_bottom = 3
		sl_sb.corner_radius_top_left = 14; sl_sb.corner_radius_top_right = 14
		sl_sb.corner_radius_bottom_left = 14; sl_sb.corner_radius_bottom_right = 14
		sl_sb.content_margin_left = 6; sl_sb.content_margin_right = 6
		sl_sb.content_margin_top = 7; sl_sb.content_margin_bottom = 7
		slot.add_theme_stylebox_override("panel", sl_sb)

		var sv = VBoxContainer.new()
		sv.alignment = BoxContainer.ALIGNMENT_CENTER
		sv.add_theme_constant_override("separation", 4)
		slot.add_child(sv)

		var dl = Label.new()
		dl.text = "%s %d" % [day_prefix, day_num]
		dl.add_theme_font_override("font", custom_font)
		dl.add_theme_font_size_override("font_size", 17)
		dl.add_theme_color_override("font_color", Color8(255, 228, 115) if is_today else Color(0.84, 0.90, 0.96, 0.85))
		dl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sv.add_child(dl)

		var val_hb = HBoxContainer.new()
		val_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		val_hb.add_theme_constant_override("separation", 4)
		sv.add_child(val_hb)

		if is_past:
			var ck = Label.new()
			ck.text = "✓"
			ck.add_theme_font_override("font", custom_font)
			ck.add_theme_font_size_override("font_size", 24)
			ck.add_theme_color_override("font_color", Color8(110, 245, 165))
			val_hb.add_child(ck)
		else:
			if jeton_tex:
				var c_ic = TextureRect.new()
				c_ic.texture = jeton_tex
				c_ic.custom_minimum_size = Vector2(20, 20)
				c_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				c_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				val_hb.add_child(c_ic)
			var al = Label.new()
			al.text = "+" + str(amt)
			al.add_theme_font_override("font", custom_font)
			al.add_theme_font_size_override("font_size", 23)
			al.add_theme_color_override("font_color", Color8(255, 238, 150) if (is_today or is_jackpot) else Color.WHITE)
			_apply_text_outline(al, 2, Color8(0, 0, 0, 220))
			val_hb.add_child(al)
		return slot

	var row1 = HBoxContainer.new()
	row1.alignment = BoxContainer.ALIGNMENT_CENTER
	row1.add_theme_constant_override("separation", 8)
	for i in range(4):
		row1.add_child(build_day_slot.call(i))
	vbox.add_child(row1)

	var row2 = HBoxContainer.new()
	row2.alignment = BoxContainer.ALIGNMENT_CENTER
	row2.add_theme_constant_override("separation", 8)
	for i in range(4, 7):
		row2.add_child(build_day_slot.call(i))
	vbox.add_child(row2)

	var claim_btn = Button.new()
	claim_btn.text = " " + claim_txt
	if jeton_tex:
		claim_btn.icon = jeton_tex
		claim_btn.expand_icon = true
		claim_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
		claim_btn.add_theme_constant_override("icon_max_width", 24)
		claim_btn.add_theme_constant_override("h_separation", 8)
	claim_btn.custom_minimum_size = Vector2(246, 56)
	claim_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	claim_btn.add_theme_font_override("font", custom_font)
	claim_btn.add_theme_font_size_override("font_size", 26)
	claim_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(claim_btn, 2, Color8(0, 0, 0, 220))
	apply_3d_style_to_button(claim_btn, active_theme.accent.darkened(0.08), active_theme.accent.darkened(0.42), 14, 4, 18, 6)
	claim_btn.set_meta("custom_sfx", true)
	claim_btn.pressed.connect(func():
		var res = Global.claim_daily_login_reward(1)
		if bool(res.get("claimed", false)):
			Global.play_reward_collect()
			Global.track_economy_event("daily_login_claim", "1x", reward_coins)
			_update_shop_notification()
			_update_start_button_display()
		if is_instance_valid(daily_login_overlay):
			daily_login_overlay.queue_free()
			daily_login_overlay = null
		call_deferred("_maybe_show_notification_permission_prompt")
	)

	if Global.is_rewarded_ads_enabled() and Global.daily_login_2x_enabled:
		var claim_2x_txt = "2x AL  +%d (VİDEO)" % (reward_coins * 2)
		if lang == "ENG":
			claim_2x_txt = "CLAIM 2x  +%d (VIDEO)" % (reward_coins * 2)
		elif lang == "ESP":
			claim_2x_txt = "RECLAMAR 2x  +%d (VIDEO)" % (reward_coins * 2)
		elif lang == "POR":
			claim_2x_txt = "RECEBER 2x  +%d (VÍDEO)" % (reward_coins * 2)
		elif lang == "ITA":
			claim_2x_txt = "RISCATTA 2x  +%d (VIDEO)" % (reward_coins * 2)
		elif lang == "RUS":
			claim_2x_txt = "ЗАБРАТЬ 2x  +%d (ВИДЕО)" % (reward_coins * 2)
		elif lang == "UZB":
			claim_2x_txt = "2x OLISH  +%d (VIDEO)" % (reward_coins * 2)
		elif lang == "DEU":
			claim_2x_txt = "2x ABHOLEN  +%d (VIDEO)" % (reward_coins * 2)
		elif lang == "FRA":
			claim_2x_txt = "RÉCLAMER 2x  +%d (VIDÉO)" % (reward_coins * 2)

		var claim_2x_btn = Button.new()
		claim_2x_btn.name = "DailyLoginDoubleRewardButton"
		claim_2x_btn.text = " " + claim_2x_txt
		if ResourceLoader.exists("res://video.svg"):
			claim_2x_btn.icon = TEX_VIDEO
			claim_2x_btn.expand_icon = true
			claim_2x_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			claim_2x_btn.add_theme_constant_override("icon_max_width", 24)
			claim_2x_btn.add_theme_constant_override("h_separation", 8)
		claim_2x_btn.custom_minimum_size = Vector2(270, 56)
		claim_2x_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		claim_2x_btn.add_theme_font_override("font", custom_font)
		claim_2x_btn.add_theme_font_size_override("font_size", 25)
		claim_2x_btn.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(claim_2x_btn, 2, Color8(0, 0, 0, 225))
		apply_3d_style_to_button(claim_2x_btn, Color8(224, 152, 18), Color8(140, 82, 5), 14, 4, 18, 6)
		claim_2x_btn.set_meta("custom_sfx", true)
		claim_2x_btn.pressed.connect(func():
			Global.play_click()
			claim_2x_btn.disabled = true
			Global.show_rewarded_ad_for_reward(
				func():
					var res2 = Global.claim_daily_login_reward(2)
					if bool(res2.get("claimed", false)):
						Global.play_reward_collect()
						Global.track_ad_event("rewarded", "earned", "daily_login_2x")
						Global.track_economy_event("daily_login_claim", "2x", reward_coins * 2)
						_update_shop_notification()
						_update_start_button_display()
					if is_instance_valid(daily_login_overlay):
						daily_login_overlay.queue_free()
						daily_login_overlay = null
					var curr_n = LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
					_show_prize_dialog(title_txt, "+%d %s (2x)" % [reward_coins * 2, curr_n], ""),
				func():
					if is_instance_valid(claim_2x_btn):
						claim_2x_btn.disabled = false,
				func():
					if is_instance_valid(claim_2x_btn):
						claim_2x_btn.disabled = false
					_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("AD_PREPARING", "Reklam hazırlanıyor, lütfen birkaç saniye sonra tekrar deneyin..."))
			)
		)
		vbox.add_child(claim_2x_btn)

	vbox.add_child(claim_btn)

	panel.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _maybe_show_notification_permission_prompt():
	if not is_inside_tree() or Global.is_automation_mode:
		return
	if is_instance_valid(daily_login_overlay):
		return
	if not Global.should_prompt_notification_permission():
		return

	var lang = Global.current_lang
	var has_fav = Global.favorite_team != ""
	var fav_disp = Global.get_team_display_name(Global.favorite_team) if has_fav else ""
	var title_txt = "MAÇ GÜNÜ BİLDİRİMLERİ"
	var desc_txt = ("%s maçından 2 saat önce sana haber verelim! Spam yok, yalnızca maç günleri." % fav_disp) if has_fav else "Haftanın en büyük maç günlerinde (haftada en fazla 2 kez) sana haber verelim. Spam yok!"
	var allow_txt = "İZİN VER"
	var later_txt = "ŞİMDİ DEĞİL"
	if lang == "ENG":
		title_txt = "MATCHDAY ALERTS"
		desc_txt = ("Get a heads-up 2h before %s kicks off! Zero spam, matchdays only." % fav_disp) if has_fav else "Get notified on the biggest matchdays (max 2 per week). Zero spam!"
		allow_txt = "ALLOW"
		later_txt = "NOT NOW"
	elif lang == "ESP":
		title_txt = "ALERTAS DE PARTIDO"
		desc_txt = ("¡Te avisamos 2h antes del partido de %s! Sin spam, solo días de partido." % fav_disp) if has_fav else "Te avisamos en las grandes jornadas (máx. 2 por semana). ¡Sin spam!"
		allow_txt = "PERMITIR"
		later_txt = "AHORA NO"
	elif lang == "POR":
		title_txt = "ALERTAS DE JOGO"
		desc_txt = ("Avisamos 2h antes do jogo do %s! Sem spam, só em dias de jogo." % fav_disp) if has_fav else "Avisamos nos maiores dias de jogo (máx. 2 por semana). Sem spam!"
		allow_txt = "PERMITIR"
		later_txt = "AGORA NÃO"
	elif lang == "ITA":
		title_txt = "AVVISI PARTITE"
		desc_txt = ("Ti avvisiamo 2 ore prima della partita di %s! Zero spam, solo giorni di gara." % fav_disp) if has_fav else "Ti avvisiamo nelle grandi giornate di calcio (max 2 a settimana). Zero spam!"
		allow_txt = "CONSENTI"
		later_txt = "NON ORA"
	elif lang == "RUS":
		title_txt = "УВЕДОМЛЕНИЯ О МАТЧАХ"
		desc_txt = ("Напомним за 2 часа до матча %s! Без спама, только дни матчей." % fav_disp) if has_fav else "Сообщим о главных матчах недели (не чаще 2 раз в неделю). Без спама!"
		allow_txt = "РАЗРЕШИТЬ"
		later_txt = "ПОЗЖЕ"
	elif lang == "UZB":
		title_txt = "O'YIN BILDIRISHNOMALARI"
		desc_txt = ("%s o'yinidan 2 soat oldin xabar beramiz! Spam yo'q, faqat o'yin kunlari." % fav_disp) if has_fav else "Haftaning eng katta o'yin kunlarida (haftada ko'pi bilan 2 marta) xabar beramiz!"
		allow_txt = "RUXSAT BERISH"
		later_txt = "KEYINROQ"
	elif lang == "DEU":
		title_txt = "SPIELTAG-BENACHRICHTIGUNGEN"
		desc_txt = ("Wir erinnern dich 2 Std. vor dem Spiel von %s! Kein Spam, nur Spieltage." % fav_disp) if has_fav else "Erhalte Hinweise an großen Spieltagen (max. 2x pro Woche). Kein Spam!"
		allow_txt = "ERLAUBEN"
		later_txt = "NICHT JETZT"
	elif lang == "FRA":
		title_txt = "ALERTES JOUR DE MATCH"
		desc_txt = ("Alerte 2h avant le match de %s ! Zéro spam, uniquement les jours de match." % fav_disp) if has_fav else "Reçois une alerte lors des grosses journées (max 2 par semaine). Zéro spam !"
		allow_txt = "AUTORISER"
		later_txt = "PLUS TARD"

	var overlay = ColorRect.new()
	overlay.name = "NotificationPermissionOverlay"
	overlay.color = Color(0, 0, 0, 0.78)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 124
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var vp = get_viewport_rect().size
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(clampf(vp.x * 0.88, 330.0, 460.0), 0)
	var p_sb = StyleBoxFlat.new()
	var bg_c = active_theme.bg_bottom.darkened(0.24)
	p_sb.bg_color = Color(bg_c.r, bg_c.g, bg_c.b, 0.98)
	p_sb.corner_radius_top_left = 22; p_sb.corner_radius_top_right = 22
	p_sb.corner_radius_bottom_left = 22; p_sb.corner_radius_bottom_right = 22
	p_sb.border_width_left = 2; p_sb.border_width_right = 2
	p_sb.border_width_top = 2; p_sb.border_width_bottom = 5
	p_sb.border_color = active_theme.accent
	p_sb.content_margin_left = 24; p_sb.content_margin_right = 24
	p_sb.content_margin_top = 22; p_sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", p_sb)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var t_lbl = Label.new()
	t_lbl.text = title_txt
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 32)
	t_lbl.add_theme_color_override("font_color", Color8(255, 224, 90))
	_apply_text_outline(t_lbl, 2, Color8(0, 0, 0, 220))
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(t_lbl)

	var d_lbl = Label.new()
	d_lbl.text = desc_txt
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_lbl.add_theme_font_override("font", custom_font)
	d_lbl.add_theme_font_size_override("font_size", 22)
	d_lbl.add_theme_color_override("font_color", Color.WHITE)
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(d_lbl)

	var allow_btn = Button.new()
	allow_btn.text = allow_txt
	allow_btn.custom_minimum_size = Vector2(240, 56)
	allow_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	allow_btn.add_theme_font_override("font", custom_font)
	allow_btn.add_theme_font_size_override("font_size", 26)
	allow_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(allow_btn, Color8(34, 175, 85), Color8(18, 110, 50), 14, 4, 24, 8)
	allow_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(overlay):
			overlay.queue_free()
		Global.request_native_notification_permission()
	)
	vbox.add_child(allow_btn)

	var later_btn = Button.new()
	later_btn.text = later_txt
	later_btn.custom_minimum_size = Vector2(200, 48)
	later_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	later_btn.add_theme_font_override("font", custom_font)
	later_btn.add_theme_font_size_override("font_size", 22)
	later_btn.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
	apply_3d_style_to_button(later_btn, active_theme.bg_top.darkened(0.28), active_theme.bg_top.darkened(0.50), 12, 3, 16, 6)
	later_btn.pressed.connect(func():
		Global.play_click()
		Global.notification_permission_asked = true
		Global.save_progression(false)
		if is_instance_valid(overlay):
			overlay.queue_free()
	)
	vbox.add_child(later_btn)

func _connect_all_buttons(node: Node):
	if node is Button and not node.has_meta("custom_sfx"):
		node.pressed.connect(Global.play_click)
	for child in node.get_children():
		_connect_all_buttons(child)

func _connect_tap_handler(ctrl: Control, on_tap: Callable):
	var state = {"pos": Vector2.ZERO, "active": false, "last_ms": 0}
	ctrl.gui_input.connect(func(event: InputEvent):
		if event is InputEventMouseButton and event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				state["pos"] = event.global_position
				state["active"] = true
			elif state["active"]:
				state["active"] = false
				var now_ms = Time.get_ticks_msec()
				if now_ms - int(state["last_ms"]) >= 150 and event.global_position.distance_to(state["pos"]) < 14.0:
					state["last_ms"] = now_ms
					get_viewport().set_input_as_handled()
					on_tap.call()
		elif event is InputEventScreenTouch:
			if event.pressed:
				state["pos"] = event.position
				state["active"] = true
			elif state["active"]:
				state["active"] = false
				var now_ms = Time.get_ticks_msec()
				if now_ms - int(state["last_ms"]) >= 150 and event.position.distance_to(state["pos"]) < 14.0:
					state["last_ms"] = now_ms
					get_viewport().set_input_as_handled()
					on_tap.call()
	)

func show_google_play_prompt():
	# Dimmed background overlay
	var bg_overlay = ColorRect.new()
	bg_overlay.color = Color8(0, 0, 0, 180)
	bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg_overlay)
	
	var dlg = PanelContainer.new()
	var dlg_style = StyleBoxFlat.new()
	dlg_style.bg_color = active_theme.bg_bottom
	dlg_style.corner_radius_top_left = 20; dlg_style.corner_radius_top_right = 20
	dlg_style.corner_radius_bottom_left = 20; dlg_style.corner_radius_bottom_right = 20
	dlg_style.border_width_top = 3; dlg_style.border_width_bottom = 3
	dlg_style.border_width_left = 3; dlg_style.border_width_right = 3
	dlg_style.border_color = active_theme.accent
	dlg_style.shadow_color = Color8(0, 0, 0, 180)
	dlg_style.shadow_size = 30
	dlg_style.content_margin_left = 40; dlg_style.content_margin_right = 40
	dlg_style.content_margin_top = 35; dlg_style.content_margin_bottom = 35
	dlg.add_theme_stylebox_override("panel", dlg_style)
	dlg.custom_minimum_size = Vector2(600, 0)

	var dlg_center = CenterContainer.new()
	dlg_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg_center.add_child(dlg)
	bg_overlay.add_child(dlg_center)

	var dlg_vbox = VBoxContainer.new()
	dlg_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_vbox.add_theme_constant_override("separation", 25)
	dlg.add_child(dlg_vbox)

	var lang = Global.current_lang
	
	# Translations for prompt:
	var titles = {"TR": "Google Play Bağlantısı", "ENG": "Google Play Connection", "ESP": "Conexión a Google Play", "POR": "Conexão Google Play", "ITA": "Connessione Google Play", "RUS": "Подключение Google Play", "UZB": "Google Play ulanishi", "DEU": "Google Play Verbindung", "FRA": "Connexion Google Play"}
	var descs = {"TR": "Maç istatistiklerinizi kaydetmek ve liderlik tablolarına katılmak için Google Play hesabınızı bağlamak ister misiniz?",
				 "ENG": "Would you like to connect your Google Play account to save stats and join leaderboards?",
				 "ESP": "¿Te gustaría conectar tu cuenta de Google Play para guardar estadísticas y unirte a las tablas de clasificación?",
				 "POR": "Gostaria de ligar a sua conta Google Play para guardar estatísticas e juntar-se às tabelas de classificação?",
				 "ITA": "Vuoi collegare il tuo account Google Play per salvare le statistiche e partecipare alle classifiche?",
				 "RUS": "Подключить аккаунт Google Play, чтобы сохранять статистику и участвовать в рейтингах?",
				 "UZB": "Statistikangizni saqlash va reytinglarga qo'shilish uchun Google Play hisobingizni ulaysizmi?",
				 "DEU": "Möchtest du dein Google Play Konto verbinden, um Statistiken zu speichern und Ranglisten beizutreten?",
				 "FRA": "Souhaites-tu connecter ton compte Google Play pour sauvegarder tes stats et rejoindre les classements ?"}
	var yes_texts = {"TR": "BAĞLAN", "ENG": "CONNECT", "ESP": "CONECTAR", "POR": "CONECTAR", "ITA": "CONNETTI", "RUS": "ПОДКЛЮЧИТЬ", "UZB": "ULANISH", "DEU": "VERBINDEN", "FRA": "CONNECTER"}
	var no_texts = {"TR": "DAHA SONRA", "ENG": "LATER", "ESP": "MÁS TARDE", "POR": "MAIS TARDE", "ITA": "PIÙ TARDI", "RUS": "ПОЗЖЕ", "UZB": "KEYINROQ", "DEU": "SPÄTER", "FRA": "PLUS TARD"}

	var dlg_title = Label.new()
	dlg_title.text = titles.get(lang, titles["TR"])
	dlg_title.add_theme_font_override("font", custom_font)
	dlg_title.add_theme_font_size_override("font_size", 40)
	dlg_title.add_theme_color_override("font_color", active_theme.accent)
	dlg_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_vbox.add_child(dlg_title)

	var dlg_desc = Label.new()
	dlg_desc.text = descs.get(lang, descs["TR"])
	dlg_desc.add_theme_font_override("font", custom_font)
	dlg_desc.add_theme_font_size_override("font_size", 26)
	dlg_desc.add_theme_color_override("font_color", Color.WHITE)
	dlg_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	dlg_vbox.add_child(dlg_desc)

	var dlg_hbox = HBoxContainer.new()
	dlg_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_hbox.add_theme_constant_override("separation", 20)
	dlg_vbox.add_child(dlg_hbox)

	var cancel_btn = Button.new()
	cancel_btn.text = no_texts.get(lang, no_texts["TR"])
	cancel_btn.add_theme_font_override("font", custom_font)
	cancel_btn.add_theme_font_size_override("font_size", 26)
	cancel_btn.custom_minimum_size = Vector2(200, 62)
	apply_3d_style_to_button(cancel_btn, active_theme.bg_top.lightened(0.15), active_theme.bg_bottom.darkened(0.3), 14, 4)
	cancel_btn.pressed.connect(func():
		Global.play_click()
		Global.matches_played_since_prompt = 0
		Global.save_progression()
		bg_overlay.queue_free()
	)
	dlg_hbox.add_child(cancel_btn)

	var confirm_btn = Button.new()
	confirm_btn.text = yes_texts.get(lang, yes_texts["TR"])
	confirm_btn.add_theme_font_override("font", custom_font)
	confirm_btn.add_theme_font_size_override("font_size", 26)
	confirm_btn.add_theme_color_override("font_color", Color.WHITE)
	confirm_btn.custom_minimum_size = Vector2(200, 62)
	apply_3d_style_to_button(confirm_btn, active_theme.accent, active_theme.accent.darkened(0.35), 14, 4)
	confirm_btn.pressed.connect(func():
		Global.play_click()
		# Reset counter and go to login
		Global.matches_played_since_prompt = 0
		Global.save_progression()
		bg_overlay.queue_free()
		# Go to welcome screen and auto-login
		Global.login_method = "google" # set this to force auto-login on welcome screen
		get_tree().change_scene_to_file("res://welcome_screen.tscn")
	)
	dlg_hbox.add_child(confirm_btn)

# ======================================================
# GOOGLE PLAY BILLING CALLBACKS
# ======================================================
func _on_billing_connected():
	print("Billing connected!")
	if billing:
		billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
		billing.query_purchases(BillingClient.ProductType.INAPP)

func _safe_billing_str(val) -> String:
	if val == null:
		return ""
	var s = str(val)
	return "" if s == "<null>" else s

func _extract_purchase_product_ids(purchase: Dictionary) -> Array:
	var out: Array = []
	for key in ["product_ids", "products", "skus"]:
		if purchase.has(key):
			var raw = purchase[key]
			if raw is Array or raw is PackedStringArray:
				for item in raw:
					out.append(str(item))
				return out
	for single_key in ["sku", "product_id", "productId"]:
		if purchase.has(single_key) and purchase[single_key] != null:
			out.append(str(purchase[single_key]))
			return out
	return out

func _activate_premium_entitlement(show_feedback: bool = true):
	var was_premium = Global.is_premium
	Global.set_premium(true)
	Global.remove_all_banners()
	_set_house_ad_visible(false)
	if is_inside_tree() and is_instance_valid(tabs_hbox):
		_ensure_vip_top_bar()
	_update_start_button_display()
	_refresh_shop_tab()
	if show_feedback and not was_premium:
		Global.play_prize_win()
		_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("PRO_ACTIVE", "ELİT AKTİF"))

func _revoke_premium_entitlement():
	if not Global.is_premium:
		return
	Global.set_premium(false)
	if is_instance_valid(vip_top_bar):
		vip_top_bar.visible = false
	if not Global.has_no_ads():
		_ensure_house_ad_bar()
		_ensure_menu_top_banner()
	_update_start_button_display()
	_refresh_shop_tab()

func _revoke_ad_free_iap_entitlement():
	if not Global.is_ad_free or not Global.is_ad_free_iap_owned:
		return
	Global.set_ad_free(false, true)
	if not Global.is_premium:
		_ensure_house_ad_bar()
		_ensure_menu_top_banner()
	_refresh_shop_tab()

func _get_billing_error_message(r_code: int) -> String:
	if r_code == BillingClient.BillingResponseCode.ITEM_UNAVAILABLE:
		return Global.get_text("BILLING_ERR_ITEM_UNAVAILABLE")
	if r_code == BillingClient.BillingResponseCode.BILLING_UNAVAILABLE:
		return Global.get_text("BILLING_ERR_UNAVAILABLE")
	if r_code == BillingClient.BillingResponseCode.DEVELOPER_ERROR:
		return Global.get_text("BILLING_ERR_DEV")
	return Global.get_text("BILLING_ERR_CONN") % r_code

func _on_cloud_save_restored():
	if Global.has_no_ads():
		Global.remove_all_banners()
		menu_banner_ad_id = ""
		_set_house_ad_visible(false)
	_update_fav_buttons()
	_update_start_button_display()
	_refresh_stats_tab()
	_refresh_shop_tab()
	if is_instance_valid(settings_overlay) and settings_overlay.visible:
		settings_overlay.queue_free()
		setup_settings_overlay()
		settings_overlay.visible = true
	_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("CLOUD_RESTORED_TOAST", "Google Play istatistiklerin ve kayıtların geri yüklendi!"))

func _on_account_identity_changed():
	if billing and billing.is_ready():
		billing.query_purchases(BillingClient.ProductType.INAPP)
	elif billing:
		billing.start_connection()
	if not Global.is_premium and is_instance_valid(vip_top_bar):
		vip_top_bar.visible = false
	if not Global.has_no_ads():
		_ensure_house_ad_bar()
		_ensure_menu_top_banner()
	else:
		Global.remove_all_banners()
		menu_banner_ad_id = ""
		_set_house_ad_visible(false)
	_update_fav_buttons()
	_update_start_button_display()
	_refresh_stats_tab()
	_refresh_shop_tab()
	if is_instance_valid(settings_overlay) and settings_overlay.visible:
		settings_overlay.queue_free()
		setup_settings_overlay()
		settings_overlay.visible = true

func _get_premium_cta_verb() -> String:
	var lang = Global.current_lang
	var verbs = {
		"TR": "SATIN AL",
		"ENG": "BUY NOW",
		"ESP": "COMPRAR",
		"POR": "COMPRAR",
		"ITA": "ACQUISTA",
		"RUS": "КУПИТЬ",
		"UZB": "SOTIB OLISH",
		"DEU": "KAUFEN",
		"FRA": "ACHETER"
	}
	return verbs.get(lang, "BUY NOW")

func _format_premium_buy_text() -> String:
	var lang = Global.current_lang
	var price_str = Global.get_formatted_premium_price()
	var fmt = LANG.get(lang, LANG["ENG"]).get("SHOP_BUY", "%s : BUY NOW").replace("—", ":")
	if "%s" in fmt:
		return fmt % price_str
	return price_str + " : " + fmt

func _get_elite_club_feature_tags() -> Array:
	var lang = Global.current_lang
	var tags_map = {
		"TR": ["Reklamsız", "Çevrimdışı Oyna", "Tüm Kozmetikler", "Sınırsız Maç"],
		"ENG": ["Ad-Free", "Play Offline", "All Cosmetics", "Unlimited Matches"],
		"ESP": ["Sin Anuncios", "Juega Sin Conexión", "Todos Cosméticos", "Partidos Ilimitados"],
		"POR": ["Sem Anúncios", "Jogue Offline", "Todos Cosméticos", "Jogos Ilimitados"],
		"ITA": ["Zero Pubblicità", "Gioca Offline", "Tutti Cosmetici", "Partite Illimitate"],
		"RUS": ["Без рекламы", "Игра офлайн", "Вся косметика", "Безлимит матчей"],
		"UZB": ["Reklamasiz", "Oflayn O'yna", "Barcha Bezaklar", "Cheksiz O'yin"],
		"DEU": ["Werbefrei", "Offline Spielen", "Alle Kosmetik", "Unbegrenzte Spiele"],
		"FRA": ["Sans Pub", "Jouer Hors Ligne", "Tous Cosmétiques", "Matchs Illimités"]
	}
	return tags_map.get(lang, tags_map["ENG"])

func _get_elite_club_muted_perks_line() -> String:
	return "  •  ".join(PackedStringArray(_get_elite_club_feature_tags()))

func _get_elite_club_onetime_note() -> String:
	var lang = Global.current_lang
	var notes = {
		"TR": "TEK SEFERLİK ÖDEME",
		"ENG": "ONE-TIME UNLOCK",
		"ESP": "PAGO ÚNICO",
		"POR": "PAGAMENTO ÚNICO",
		"ITA": "ACQUISTO SINGOLO",
		"RUS": "РАЗОВАЯ ПОКУПКА",
		"UZB": "BIR MARTALIK TO'LOV",
		"DEU": "EINMALIGER KAUF",
		"FRA": "ACHAT UNIQUE"
	}
	return notes.get(lang, notes["ENG"])

func _format_premium_currency_badge_text() -> String:
	var price_str = Global.get_formatted_premium_price()
	var cc = Global.get_premium_currency_code()
	if cc != "" and not (cc in price_str):
		return "%s  •  %s" % [price_str, cc]
	return price_str

func _on_billing_query_product_details_response(response: Dictionary):
	print("Billing query product details response: ", response)
	var response_code = response.get("response_code", -1)
	if response_code == 0:
		var product_details = response.get("product_details", [])
		print("Found product details: ", product_details)
		for p in product_details:
			if not (p is Dictionary):
				continue
			var p_id = p.get("productId", p.get("product_id", ""))
			if p_id == "premium_unlock" or p_id == Global.AD_FREE_PRODUCT_ID:
				var is_ad_free_sku = (p_id == Global.AD_FREE_PRODUCT_ID)
				var price_str = ""
				var currency_code = ""
				var amount_micros: int = 0
				var opt_id = ""
				var off_id = ""
				if p.has("one_time_purchase_offer_details_list"):
					var ot_list = p.get("one_time_purchase_offer_details_list")
					if ot_list is Array and ot_list.size() > 0:
						var chosen_offer = null
						var chosen_micros: int = -1
						for offer_item in ot_list:
							if offer_item is Dictionary:
								var fp_cand = _safe_billing_str(offer_item.get("formatted_price", offer_item.get("formattedPrice", "")))
								var micros_cand = int(offer_item.get("price_amount_micros", offer_item.get("priceAmountMicros", 0)))
								if fp_cand == "" and micros_cand <= 0:
									continue
								if chosen_offer == null:
									chosen_offer = offer_item
									chosen_micros = micros_cand
								elif micros_cand > 0 and (chosen_micros <= 0 or micros_cand < chosen_micros):
									# Prefer eligible Play Console promotional/discounted offer (lowest price)
									chosen_offer = offer_item
									chosen_micros = micros_cand
						if chosen_offer is Dictionary:
							price_str = _safe_billing_str(chosen_offer.get("formatted_price", chosen_offer.get("formattedPrice", "")))
							currency_code = _safe_billing_str(chosen_offer.get("price_currency_code", chosen_offer.get("priceCurrencyCode", "")))
							amount_micros = int(chosen_offer.get("price_amount_micros", chosen_offer.get("priceAmountMicros", 0)))
							opt_id = _safe_billing_str(chosen_offer.get("purchase_option_id", chosen_offer.get("purchaseOptionId", "")))
							off_id = _safe_billing_str(chosen_offer.get("offer_id", chosen_offer.get("offerId", "")))
				if price_str == "":
					if p.has("formattedPrice") or p.has("formatted_price"):
						price_str = _safe_billing_str(p.get("formattedPrice", p.get("formatted_price", "")))
						currency_code = _safe_billing_str(p.get("priceCurrencyCode", p.get("price_currency_code", "")))
						amount_micros = int(p.get("priceAmountMicros", p.get("price_amount_micros", 0)))
					elif p.has("oneTimePurchaseOfferDetails"):
						var ot = p.get("oneTimePurchaseOfferDetails")
						if ot is Dictionary:
							price_str = _safe_billing_str(ot.get("formattedPrice", ot.get("formatted_price", "")))
							currency_code = _safe_billing_str(ot.get("priceCurrencyCode", ot.get("price_currency_code", "")))
							amount_micros = int(ot.get("priceAmountMicros", ot.get("price_amount_micros", 0)))
					elif p.has("one_time_purchase_offer_details"):
						var ot = p.get("one_time_purchase_offer_details")
						if ot is Dictionary:
							price_str = _safe_billing_str(ot.get("formattedPrice", ot.get("formatted_price", "")))
							currency_code = _safe_billing_str(ot.get("priceCurrencyCode", ot.get("price_currency_code", "")))
							amount_micros = int(ot.get("priceAmountMicros", ot.get("price_amount_micros", 0)))
							if opt_id == "":
								opt_id = _safe_billing_str(ot.get("purchase_option_id", ""))
								off_id = _safe_billing_str(ot.get("offer_id", ""))
				if is_ad_free_sku:
					ad_free_purchase_option_id = opt_id
					ad_free_offer_id = off_id
					if price_str != "" or amount_micros > 0:
						Global.set_ad_free_play_billing_price(price_str, currency_code, amount_micros)
						print("[Billing] Loaded dynamic ad-free regional price: ", Global.get_formatted_ad_free_price(), " currency=", currency_code)
						_refresh_shop_tab()
				else:
					premium_purchase_option_id = opt_id
					premium_offer_id = off_id
					if price_str != "" or amount_micros > 0:
						Global.set_play_billing_price(price_str, currency_code, amount_micros)
						print("[Billing] Loaded dynamic regional price: ", Global.get_formatted_premium_price(), " currency=", currency_code, " option_id=", premium_purchase_option_id, " offer_id='", premium_offer_id, "'")
						if is_instance_valid(premium_dialog_price_lbl):
							premium_dialog_price_lbl.text = Global.get_formatted_premium_price()
						if is_instance_valid(premium_dialog_currency_lbl):
							var dlg_cc = Global.get_premium_currency_code()
							var dlg_fp = Global.get_formatted_premium_price()
							var show_cc = (dlg_cc != "" and not (dlg_cc in dlg_fp))
							premium_dialog_currency_lbl.text = dlg_cc
							if is_instance_valid(premium_dialog_currency_lbl.get_parent()):
								premium_dialog_currency_lbl.get_parent().visible = show_cc
						update_theme_visuals()
						_refresh_shop_tab()
	else:
		print("Product details query returned code: ", response_code, " msg: ", response.get("debug_message", ""))

func _on_billing_disconnected():
	print("Billing disconnected.")

func _on_billing_connect_error(response_code, debug_message):
	print("Billing connect error: ", response_code, " msg: ", debug_message)
	if _pending_manual_restore:
		_pending_manual_restore = false
		_restore_timeout_token += 1
		Global.play_ui_error()
		_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("RESTORE_UNAVAILABLE", "Google Play Mağaza bağlantısı kurulamadı."))

func _on_billing_purchases_updated_dict(response: Dictionary):
	print("Billing purchases updated dict: ", response)
	var response_code = int(response.get("response_code", -1))
	if response_code == BillingClient.BillingResponseCode.OK:
		if response.has("purchases"):
			_on_billing_purchases_updated(response.purchases)
	elif response_code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED:
		if billing and billing.is_ready():
			billing.query_purchases(BillingClient.ProductType.INAPP)
	else:
		_on_billing_purchase_error(response_code, _safe_billing_str(response.get("debug_message", "")))

func _on_billing_purchases_updated(purchases, is_authoritative_query: bool = false, is_manual_restore: bool = false):
	print("Billing purchases updated: ", purchases)
	var purchase_list: Array = []
	if purchases is Array or purchases is PackedStringArray:
		for item in purchases:
			purchase_list.append(item)
	elif purchases is Dictionary:
		purchase_list.append(purchases)

	var found_purchased_premium := false
	var found_pending_premium := false
	var found_purchased_ad_free := false
	var found_pending_ad_free := false
	for purchase in purchase_list:
		if not (purchase is Dictionary):
			continue
		var product_ids = _extract_purchase_product_ids(purchase)
		if "premium_unlock" in product_ids:
			var p_state = int(purchase.get("purchase_state", 0))
			var p_ack = bool(purchase.get("is_acknowledged", false))
			var p_token = _safe_billing_str(purchase.get("purchase_token", purchase.get("token", "")))
			if p_state == BillingClient.PurchaseState.PURCHASED:
				found_purchased_premium = true
				# Grant entitlement immediately on verified PURCHASED state; acknowledge async to prevent 3-day refund
				_activate_premium_entitlement(not is_manual_restore)
				if not p_ack and p_token != "" and billing:
					_pending_ack_skus[p_token] = "premium_unlock"
					billing.acknowledge_purchase(p_token)
			elif p_state == BillingClient.PurchaseState.PENDING:
				found_pending_premium = true
				_show_toast(Global.get_text("BILLING_PENDING"))
		if Global.AD_FREE_PRODUCT_ID in product_ids:
			var af_state = int(purchase.get("purchase_state", 0))
			var af_ack = bool(purchase.get("is_acknowledged", false))
			var af_token = _safe_billing_str(purchase.get("purchase_token", purchase.get("token", "")))
			if af_state == BillingClient.PurchaseState.PURCHASED:
				found_purchased_ad_free = true
				_activate_ad_free_entitlement(not is_manual_restore, true)
				if not af_ack and af_token != "" and billing:
					_pending_ack_skus[af_token] = Global.AD_FREE_PRODUCT_ID
					billing.acknowledge_purchase(af_token)
			elif af_state == BillingClient.PurchaseState.PENDING:
				found_pending_ad_free = true
				_show_toast(Global.get_text("BILLING_PENDING"))

	if is_manual_restore and (found_purchased_premium or found_purchased_ad_free):
		Global.play_reward_collect()
		_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("RESTORE_SUCCESS", "Satın alımlar geri yüklendi!"))

	if is_authoritative_query:
		if not found_purchased_premium and not found_pending_premium:
			_revoke_premium_entitlement()
		if not found_purchased_ad_free and not found_pending_ad_free:
			_revoke_ad_free_iap_entitlement()
		if is_manual_restore and not found_purchased_premium and not found_pending_premium and not found_purchased_ad_free and not found_pending_ad_free:
			Global.play_ui_error()
			_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("RESTORE_NONE", "Bu hesapta aktif satın alım bulunamadı."))

func _on_billing_query_purchases_response(query_result):
	var was_manual_restore = _pending_manual_restore
	_pending_manual_restore = false
	_restore_timeout_token += 1
	var response_code = int(query_result.get("response_code", -1)) if query_result is Dictionary else -1
	if response_code == BillingClient.BillingResponseCode.OK and query_result is Dictionary:
		var purchases_payload = query_result.get("purchases", query_result.get("purchases_list", []))
		_on_billing_purchases_updated(purchases_payload, true, was_manual_restore)
	elif was_manual_restore:
		Global.play_ui_error()
		_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("RESTORE_UNAVAILABLE", "Google Play Mağaza bağlantısı kurulamadı."))

func _on_billing_purchase_acknowledged(purchase_token):
	print("Billing purchase acknowledged! Token: ", purchase_token)
	var sku = str(_pending_ack_skus.get(purchase_token, ""))
	_pending_ack_skus.erase(purchase_token)
	if sku == "premium_unlock":
		_activate_premium_entitlement(true)
	elif sku == Global.AD_FREE_PRODUCT_ID:
		_activate_ad_free_entitlement(true, true)

func _on_billing_acknowledge_purchase_response(response: Dictionary):
	var response_code = int(response.get("response_code", -1))
	if response_code == BillingClient.BillingResponseCode.OK:
		var purchase_token = _safe_billing_str(response.get("token", response.get("purchase_token", "")))
		_on_billing_purchase_acknowledged(purchase_token)
	else:
		_on_billing_purchase_acknowledgement_error(response_code, _safe_billing_str(response.get("debug_message", "")))

func _on_billing_purchase_acknowledgement_error(response_code, debug_message):
	print("Billing acknowledgement error: ", response_code, " msg: ", debug_message)

func _on_billing_purchase_error(response_code, debug_message):
	print("Billing purchase error: ", response_code, " msg: ", debug_message)
	if int(response_code) == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED and billing and billing.is_ready():
		billing.query_purchases(BillingClient.ProductType.INAPP)

func update_theme_visuals():
	active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	bg_grad.set_color(0, active_theme.bg_top)
	bg_grad.set_color(1, active_theme.bg_bottom)
	if is_instance_valid(bg_pattern_canvas):
		bg_pattern_canvas.queue_redraw()
	Global.play_menu_music()
	_style_matchup_block()
	_update_fav_buttons()
	if is_instance_valid(home_preview): home_preview.queue_redraw()
	if is_instance_valid(away_preview): away_preview.queue_redraw()
	
	if is_instance_valid(lang_btn):
		var lp_style = lang_btn.get_theme_stylebox("normal")
		if lp_style is StyleBoxFlat:
			lp_style.bg_color = active_theme.bg_bottom.darkened(0.2)
			lp_style.border_color = active_theme.accent
			lang_btn.add_theme_stylebox_override("normal", lp_style)
			lang_btn.add_theme_stylebox_override("focus", lp_style)

	if is_instance_valid(burger_btn):
		var b_btn_style = burger_btn.get_theme_stylebox("normal")
		if b_btn_style is StyleBoxFlat:
			b_btn_style.bg_color = active_theme.bg_bottom.darkened(0.2)
			b_btn_style.border_color = active_theme.accent
			burger_btn.add_theme_stylebox_override("normal", b_btn_style)
			burger_btn.add_theme_stylebox_override("focus", b_btn_style)
		var b_hover = burger_btn.get_theme_stylebox("hover")
		if b_hover is StyleBoxFlat:
			b_hover.bg_color = active_theme.bg_bottom.darkened(0.1)
			b_hover.border_color = active_theme.accent.lightened(0.2)
			burger_btn.add_theme_stylebox_override("hover", b_hover)
		var b_pressed = burger_btn.get_theme_stylebox("pressed")
		if b_pressed is StyleBoxFlat:
			b_pressed.bg_color = active_theme.bg_bottom.darkened(0.2)
			b_pressed.border_color = active_theme.accent
			burger_btn.add_theme_stylebox_override("pressed", b_pressed)

	if is_instance_valid(burger_menu_overlay):
		burger_menu_overlay.queue_free()
		burger_menu_overlay = null

	if is_instance_valid(nav_bar_panel):
		var nb_style = nav_bar_panel.get_theme_stylebox("panel")
		if nb_style is StyleBoxFlat:
			nb_style.bg_color = active_theme.bg_top
			nb_style.bg_color.a = 0.97
			nb_style.border_color = active_theme.accent.darkened(0.4)
			nav_bar_panel.add_theme_stylebox_override("panel", nb_style)
	# Refresh indicator colors
	for btn_data in nav_bar_btns:
		var ind: Control = btn_data["indicator"]
		ind.queue_redraw()

	if is_instance_valid(house_ad_bar):
		var ad_b = house_ad_bar.get_node_or_null("House_Ad_Btn")
		if ad_b:
			var ad_s = ad_b.get_theme_stylebox("normal")
			if ad_s is StyleBoxFlat:
				ad_s.bg_color = active_theme.bg_bottom.darkened(0.28)
				ad_s.bg_color.a = 0.94
				ad_s.border_color = active_theme.accent.lightened(0.15)
				ad_b.add_theme_stylebox_override("normal", ad_s)

	if is_instance_valid(vip_top_bar):
		var vip_b = vip_top_bar.get_node_or_null("VIP_Btn")
		if vip_b:
			var vp_style = vip_b.get_theme_stylebox("normal")
			if vp_style is StyleBoxFlat:
				vp_style.bg_color = active_theme.bg_bottom.darkened(0.25)
				vp_style.border_color = Color8(255, 215, 0)
				vip_b.add_theme_stylebox_override("normal", vp_style)

	var filter_style = StyleBoxFlat.new()
	filter_style.bg_color = active_theme.bg_bottom
	filter_style.corner_radius_top_left = 12; filter_style.corner_radius_top_right = 12
	filter_style.corner_radius_bottom_left = 12; filter_style.corner_radius_bottom_right = 12
	filter_style.border_width_bottom = 3
	filter_style.border_color = active_theme.accent.darkened(0.5)
	filter_style.content_margin_left = 20; filter_style.content_margin_right = 20
	
	if league_dropdown_home:
		league_dropdown_home.add_theme_stylebox_override("normal", filter_style)
		league_dropdown_home.add_theme_stylebox_override("hover", filter_style)
		league_dropdown_home.add_theme_stylebox_override("pressed", filter_style)
		league_dropdown_home.add_theme_stylebox_override("focus", filter_style)
	if league_dropdown_away:
		league_dropdown_away.add_theme_stylebox_override("normal", filter_style)
		league_dropdown_away.add_theme_stylebox_override("hover", filter_style)
		league_dropdown_away.add_theme_stylebox_override("pressed", filter_style)
		league_dropdown_away.add_theme_stylebox_override("focus", filter_style)
	if search_bar_home:
		search_bar_home.add_theme_stylebox_override("normal", filter_style)
		search_bar_home.add_theme_stylebox_override("focus", filter_style)
	if search_bar_away:
		search_bar_away.add_theme_stylebox_override("normal", filter_style)
		search_bar_away.add_theme_stylebox_override("focus", filter_style)
	
	if is_instance_valid(start_match_btn):
		var sb_norm = start_match_btn.get_theme_stylebox("normal")
		if sb_norm is StyleBoxFlat:
			sb_norm.bg_color = active_theme.bg_bottom.darkened(0.20)
			sb_norm.border_color = active_theme.accent.lightened(0.25)
			start_match_btn.add_theme_stylebox_override("normal", sb_norm)
			start_match_btn.add_theme_stylebox_override("focus", sb_norm)
		var sb_hov = start_match_btn.get_theme_stylebox("hover")
		if sb_hov is StyleBoxFlat:
			sb_hov.bg_color = active_theme.bg_bottom.lightened(0.08)
			sb_hov.border_color = active_theme.accent.lightened(0.40)
			start_match_btn.add_theme_stylebox_override("hover", sb_hov)
		var btn_arrow_icon = start_match_btn.get_node_or_null("BtnHBox/ButtonArrowIcon")
		if btn_arrow_icon:
			btn_arrow_icon.modulate = active_theme.accent.lightened(0.35)
			btn_arrow_icon.queue_redraw()
		_update_start_button_display()

	if is_instance_valid(single_random_btn):
		var s_norm = single_random_btn.get_theme_stylebox("normal")
		if s_norm is StyleBoxFlat:
			s_norm.bg_color = active_theme.bg_bottom.darkened(0.28)
			s_norm.border_color = active_theme.accent.lightened(0.12)
			single_random_btn.add_theme_stylebox_override("normal", s_norm)
			single_random_btn.add_theme_stylebox_override("focus", s_norm)
		var s_hov = single_random_btn.get_theme_stylebox("hover")
		if s_hov is StyleBoxFlat:
			s_hov.bg_color = active_theme.bg_bottom.lightened(0.06)
			s_hov.border_color = active_theme.accent.lightened(0.30)
			single_random_btn.add_theme_stylebox_override("hover", s_hov)
		var s_press = single_random_btn.get_theme_stylebox("pressed")
		if s_press is StyleBoxFlat:
			s_press.border_color = active_theme.accent.lightened(0.12)
			single_random_btn.add_theme_stylebox_override("pressed", s_press)
		var r_icon = single_random_btn.get_node_or_null("RandHBox/RandomIcon")
		if r_icon:
			r_icon.modulate = active_theme.get("text", Color.WHITE)

	# Buz (light blue) theme: force dark text on background elements, remove outline
	var buz_active = (Global.current_theme == "Buz")
	var buz_text_color = Color.BLACK
	
	# Update separators
	var sep_style = StyleBoxLine.new()
	sep_style.color = active_theme.bg_bottom
	sep_style.thickness = 3
	for sep in ui_separators:
		if is_instance_valid(sep):
			sep.add_theme_stylebox_override("separator", sep_style)

	# Update stats panel accents if they exist
	for node in get_tree().get_nodes_in_group("ThemeStatValueNodes"):
		node.add_theme_color_override("font_color", active_theme.accent)
		node.add_theme_color_override("font_shadow_color", active_theme.accent.darkened(0.5))

	for entry in ui_labels:
		if not is_instance_valid(entry["node"]): continue
		var t = entry.get("type", "label")
		var on_bg = entry.get("on_bg", false)
		# Update language text
		var lang = Global.current_lang
		if t == "button_lang" and entry["node"] is Button:
			entry["node"].text = " " + Global.current_lang
		elif t == "currency_val" and entry["node"] is Label:
			_apply_coin_label_value(entry["node"], "")
		elif t == "currency" and entry["node"] is Label:
			_apply_coin_label_value(entry["node"], " " + LANG[lang]["CURRENCY"])
		elif t == "button_buy_premium" and entry["node"] is Button:
			if Global.is_premium:
				if OS.is_debug_build():
					entry["node"].text = " " + LANG[lang].get("PRO_OFF", "ELİT KAPAT")
				else:
					entry["node"].text = " " + LANG[lang].get("PRO_ACTIVE", "ELİT AKTİF")
			else:
				entry["node"].text = ""
		elif t == "label_premium_cta_verb" and entry["node"] is Label:
			entry["node"].text = _get_premium_cta_verb()
		elif t == "label_premium_price_badge" and entry["node"] is Label:
			entry["node"].text = Global.get_formatted_premium_price()
		elif t == "label_premium_price_amount" and entry["node"] is Label:
			entry["node"].text = Global.get_formatted_premium_price()
		elif t == "label_premium_currency_code" and entry["node"] is Label:
			var p_cc = Global.get_premium_currency_code()
			var p_fp = Global.get_formatted_premium_price()
			entry["node"].text = p_cc
			entry["node"].visible = (p_cc != "" and not (p_cc in p_fp))
		elif t == "label_premium_muted_perks" and entry["node"] is Label:
			entry["node"].text = _get_elite_club_muted_perks_line()
		elif t == "label_premium_onetime_note" and entry["node"] is Label:
			entry["node"].text = _get_elite_club_onetime_note()
		elif LANG[lang].has(entry["key"]):
			var txt = LANG[lang][entry["key"]]
			if t == "label" and entry["node"] is Label:
				entry["node"].text = txt.replace("I", "I")
			elif t == "label_upper" and entry["node"] is Label:
				entry["node"].text = txt.to_upper().replace("I", "I")
			elif t == "label_team_stats" and entry["node"] is Label:
				entry["node"].text = (txt % Global.get_team_display_name(Global.favorite_team)).to_upper().replace("I", "I")
			elif t == "button" and entry["node"] is Button:
				entry["node"].text = txt.replace("I", "I")
			elif t == "placeholder" and entry["node"] is LineEdit:
				entry["node"].placeholder_text = txt.replace("I", "I")
		# Buz: recolor only labels that are ON the gradient background (on_bg:true)
		# and the lang button, and remove text outline
		if buz_active and (on_bg or t == "button"):
			if entry["node"] is Label:
				entry["node"].add_theme_color_override("font_color", buz_text_color)
				entry["node"].add_theme_constant_override("outline_size", 0)
				entry["node"].remove_theme_color_override("font_shadow_color")
			elif entry["node"] is Button:
				if entry["node"] != start_match_btn:
					entry["node"].add_theme_color_override("font_color", buz_text_color)
					entry["node"].remove_theme_color_override("font_shadow_color")
			elif t == "placeholder" and entry["node"] is LineEdit:
				entry["node"].add_theme_color_override("font_placeholder_color", buz_text_color)
		elif not buz_active and (on_bg or t == "button"):
			if entry["node"] is Label:
				entry["node"].add_theme_color_override("font_color", Color.WHITE)
				entry["node"].remove_theme_constant_override("outline_size")
				# Standard title shadow
				entry["node"].add_theme_color_override("font_shadow_color", Color8(0,0,0,150))
				entry["node"].add_theme_constant_override("shadow_offset_y", 4)
			elif entry["node"] is Button:
				if entry["node"] != start_match_btn:
					entry["node"].add_theme_color_override("font_color", Color.WHITE)
					entry["node"].add_theme_color_override("font_shadow_color", Color8(0,0,0,150))
					entry["node"].add_theme_constant_override("shadow_offset_y", 4)
			elif t == "placeholder" and entry["node"] is LineEdit:
				entry["node"].add_theme_color_override("font_placeholder_color", Color.WHITE)

	for sc_node in [home_scroll, away_scroll]:
		if is_instance_valid(sc_node):
			var v_sc = sc_node.get_v_scroll_bar()
			var gb_style = v_sc.get_theme_stylebox("grabber")
			if gb_style is StyleBoxFlat:
				gb_style.bg_color = active_theme.accent.darkened(0.2)
				gb_style.expand_margin_top = -14
				gb_style.expand_margin_bottom = -14
				v_sc.add_theme_stylebox_override("grabber", gb_style)
				v_sc.add_theme_stylebox_override("grabber_highlight", gb_style)
				v_sc.add_theme_stylebox_override("grabber_pressed", gb_style)
	
	if league_dropdown_home: style_popup_menu(league_dropdown_home.get_popup())
	if league_dropdown_away: style_popup_menu(league_dropdown_away.get_popup())

	if home_list != null and away_list != null:
		populate_teams()

	ui_labels = ui_labels.filter(func(e): return is_instance_valid(e.get("node")))

	if not is_refreshing_shop:
		is_refreshing_shop = true
		_refresh_shop_tab()
		is_refreshing_shop = false

	if not is_refreshing_stats:
		is_refreshing_stats = true
		_refresh_stats_tab()
		is_refreshing_stats = false

	_refresh_top_bars_theme()

func style_popup_menu(popup: PopupMenu):
	if not popup: return
	var popup_style = StyleBoxFlat.new()
	popup_style.bg_color = active_theme.bg_bottom
	popup_style.corner_radius_top_left = 12
	popup_style.corner_radius_top_right = 12
	popup_style.corner_radius_bottom_left = 12
	popup_style.corner_radius_bottom_right = 12
	popup_style.border_width_left = 3
	popup_style.border_width_right = 3
	popup_style.border_width_top = 3
	popup_style.border_width_bottom = 3
	popup_style.border_color = active_theme.accent
	popup_style.content_margin_left = 15
	popup_style.content_margin_right = 15
	popup_style.content_margin_top = 10
	popup_style.content_margin_bottom = 10

	var hover_style = StyleBoxFlat.new()
	hover_style.bg_color = active_theme.accent
	hover_style.corner_radius_top_left = 8
	hover_style.corner_radius_top_right = 8
	hover_style.corner_radius_bottom_left = 8
	hover_style.corner_radius_bottom_right = 8
	hover_style.content_margin_left = 15
	hover_style.content_margin_right = 15
	hover_style.content_margin_top = 8
	hover_style.content_margin_bottom = 8

	popup.add_theme_stylebox_override("panel", popup_style)
	popup.add_theme_stylebox_override("hover", hover_style)
	popup.add_theme_font_override("font", custom_font)
	popup.add_theme_font_size_override("font_size", 32)
	popup.add_theme_color_override("font_color", Color.WHITE)
	popup.add_theme_color_override("font_hover_color", Color.BLACK)

func _open_tutorial_from_menu():
	_start_tutorial(1)

func _toggle_burger_menu():
	if is_instance_valid(burger_menu_overlay):
		burger_menu_overlay.queue_free()
		burger_menu_overlay = null
		return
		
	Global.play_click()
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	
	burger_menu_overlay = Control.new()
	burger_menu_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	burger_menu_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	burger_menu_overlay.gui_input.connect(func(event):
		if event is InputEventMouseButton and event.pressed:
			if is_instance_valid(burger_menu_overlay):
				burger_menu_overlay.queue_free()
				burger_menu_overlay = null
	)
	add_child(burger_menu_overlay)
	
	var panel_w = clamp(sw * 0.64, 340.0, 410.0)
	var pop_panel = PanelContainer.new()
	var pp_style = StyleBoxFlat.new()
	pp_style.bg_color = active_theme.bg_bottom.darkened(0.24)
	pp_style.corner_radius_top_left = 22; pp_style.corner_radius_top_right = 22
	pp_style.corner_radius_bottom_left = 22; pp_style.corner_radius_bottom_right = 22
	pp_style.border_width_left = 2; pp_style.border_width_right = 2
	pp_style.border_width_top = 2; pp_style.border_width_bottom = 4
	pp_style.border_color = active_theme.accent
	pp_style.shadow_color = Color8(0, 0, 0, 180)
	pp_style.shadow_size = 28
	pp_style.content_margin_left = 16; pp_style.content_margin_right = 16
	pp_style.content_margin_top = 16; pp_style.content_margin_bottom = 16
	pop_panel.add_theme_stylebox_override("panel", pp_style)
	pop_panel.custom_minimum_size = Vector2(panel_w, 0)
	
	var btn_pos = burger_btn.global_position
	var px = clamp(btn_pos.x + burger_btn.size.x - panel_w, 16.0, sw - panel_w - 16.0)
	var py = btn_pos.y + burger_btn.size.y + 10.0
	pop_panel.position = Vector2(px, py)
	burger_menu_overlay.add_child(pop_panel)
	
	var vb = VBoxContainer.new()
	vb.add_theme_constant_override("separation", 12)
	pop_panel.add_child(vb)
	
	var menu_items = [
		{"icon": "res://settingsicon.svg", "key": "SETTINGS", "fallback": "Ayarlar", "action": _open_settings},
		{"icon": "res://squad_icon.svg", "key": "PLAYER_LIST_BTN", "fallback": "Oyuncu Kadrosu", "action": _open_player_list},
		{"icon": "res://quest_icon.svg", "key": "DAILY_QUESTS_BTN", "fallback": "Günlük Görevler", "action": _open_daily_quests},
		{"icon": "res://wheel_icon.svg", "key": "LUCKY_WHEEL_BTN", "fallback": "Şans Çarkı", "action": _open_lucky_wheel},
		{"icon": "res://trophy_icon.svg", "key": "LEADERBOARD_BTN", "fallback": "Liderlik Tablosu", "action": _open_leaderboard},
		{"icon": "res://our_games_icon.svg", "key": "OUR_GAMES_BTN", "fallback": "Tüm Oyunlarımız", "action": _open_our_games},
		{"icon": "res://info_icon.svg", "key": "TUTORIAL_MENU_ITEM", "fallback": "Rehber", "action": _open_tutorial_from_menu}
	]
	
	for item in menu_items:
		var btn = Button.new()
		btn.custom_minimum_size = Vector2(panel_w - 32.0, 68)
		apply_3d_style_to_button(btn, active_theme.bg_bottom.darkened(0.32), active_theme.bg_bottom.darkened(0.52), 14, 3.5, 14, 8)
		
		var hb = HBoxContainer.new()
		hb.set_anchors_preset(Control.PRESET_FULL_RECT)
		hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_theme_constant_override("separation", 16)
		
		var m_left = MarginContainer.new()
		m_left.mouse_filter = Control.MOUSE_FILTER_IGNORE
		m_left.add_theme_constant_override("margin_left", 12)
		hb.add_child(m_left)
		
		var ic = TextureRect.new()
		ic.texture = load(item["icon"])
		ic.custom_minimum_size = Vector2(36, 36)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(ic)
		
		var lbl = Label.new()
		lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get(item["key"], item["fallback"])
		lbl.add_theme_font_override("font", custom_font)
		lbl.add_theme_font_size_override("font_size", 30)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		lbl.add_theme_constant_override("shadow_offset_y", 2)
		_apply_text_outline(lbl, 3, Color8(0, 0, 0, 220))
		lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hb.add_child(lbl)
		
		btn.add_child(hb)
		
		var act = item["action"]
		btn.pressed.connect(func():
			if is_instance_valid(burger_menu_overlay):
				burger_menu_overlay.queue_free()
				burger_menu_overlay = null
			act.call()
		)
		vb.add_child(btn)

func _open_settings():
	temp_settings["master_vol"] = Global.master_vol
	temp_settings["vol_settings"] = Global.vol_settings.duplicate()
	temp_settings["shake_enabled"] = Global.shake_enabled
	temp_settings["vibration_enabled"] = Global.vibration_enabled
	temp_settings["analytics_enabled"] = Global.analytics_enabled
	temp_settings["notifications_enabled"] = Global.notifications_enabled
	temp_settings["match_duration"] = Global.match_duration
	temp_settings["current_theme"] = Global.current_theme
	temp_settings["original_theme"] = Global.current_theme
	
	if is_instance_valid(settings_overlay):
		settings_overlay.queue_free()
	
	setup_settings_overlay()
	settings_overlay.visible = true

# --- AYARLAR EKRANI (660px Genişliğe Sabitlendi) ---
func setup_settings_overlay():
	settings_overlay = ColorRect.new()
	settings_overlay.color = Color8(0, 0, 0, 0) 
	settings_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	settings_overlay.visible = false
	add_child(settings_overlay)
	
	var center_container = CenterContainer.new()
	center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_container.position.y += 30.0 # Shifted settings down by 30 pixels
	settings_overlay.add_child(center_container)
	
	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(660, 0) # TAKIM LISTESIYLE AYNI GENIŞLIK
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	p_style.corner_radius_top_left = 25; p_style.corner_radius_top_right = 25
	p_style.corner_radius_bottom_left = 25; p_style.corner_radius_bottom_right = 25
	p_style.shadow_color = Color8(0, 0, 0, 200)
	p_style.shadow_size = 40
	p_style.border_width_top = 4; p_style.border_width_bottom = 4
	p_style.border_width_left = 4; p_style.border_width_right = 4
	p_style.border_color = active_theme.accent
	p_style.content_margin_left = 30; p_style.content_margin_right = 30
	p_style.content_margin_top = 30; p_style.content_margin_bottom = 40
	panel.add_theme_stylebox_override("panel", p_style)
	center_container.add_child(panel)
	
	var s_vbox = VBoxContainer.new()
	s_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	s_vbox.add_theme_constant_override("separation", 20)
	panel.add_child(s_vbox)
	
	# Make a distinct top bar for AYARLAR inside the window
	var window_title_bg = PanelContainer.new()
	var wtb_style = StyleBoxFlat.new()
	wtb_style.bg_color = active_theme.bg_bottom.darkened(0.1)
	wtb_style.corner_radius_top_left = 20; wtb_style.corner_radius_top_right = 20
	wtb_style.corner_radius_bottom_left = 20; wtb_style.corner_radius_bottom_right = 20
	wtb_style.content_margin_top = 15; wtb_style.content_margin_bottom = 15
	window_title_bg.add_theme_stylebox_override("panel", wtb_style)
	s_vbox.add_child(window_title_bg)
	
	var s_title = create_label_node("SETTINGS", white, 55)
	s_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	window_title_bg.add_child(s_title)
	
	var scroll = ScrollContainer.new()
	var screen_h = get_viewport_rect().size.y
	scroll.custom_minimum_size = Vector2(600, min(800.0, screen_h * 0.65)) 
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_AUTO
	var v_sc_set = scroll.get_v_scroll_bar()
	v_sc_set.custom_minimum_size.x = 5
	var sb_style_set = StyleBoxFlat.new(); sb_style_set.bg_color = Color.TRANSPARENT
	var gb_style_set = StyleBoxFlat.new(); gb_style_set.bg_color = active_theme.accent.lightened(0.1)
	gb_style_set.corner_radius_top_left = 3; gb_style_set.corner_radius_top_right = 3
	gb_style_set.corner_radius_bottom_left = 3; gb_style_set.corner_radius_bottom_right = 3
	gb_style_set.expand_margin_top = -18
	gb_style_set.expand_margin_bottom = -18
	v_sc_set.add_theme_stylebox_override("scroll", sb_style_set)
	v_sc_set.add_theme_stylebox_override("grabber", gb_style_set)
	v_sc_set.add_theme_stylebox_override("grabber_highlight", gb_style_set)
	v_sc_set.add_theme_stylebox_override("grabber_pressed", gb_style_set)
	s_vbox.add_child(scroll)
	
	var scroll_vbox = VBoxContainer.new()
	scroll_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll_vbox.add_theme_constant_override("separation", 40)
	scroll.add_child(scroll_vbox)
	
	# SECTION 1: TEMA
	add_section_header(scroll_vbox, "SEC_THEME")
	var theme_grid = GridContainer.new()
	theme_grid.columns = 6
	theme_grid.add_theme_constant_override("h_separation", 20)
	theme_grid.add_theme_constant_override("v_separation", 25)
	scroll_vbox.add_child(theme_grid)
	
	for theme_name in Global.THEMES.keys():
		var t_color = Global.THEMES[theme_name].pitch_1
		var t_color2 = Global.THEMES[theme_name].pitch_2
		var t_btn = Button.new()
		var t_style = StyleBoxFlat.new()
		t_style.bg_color = t_color
		t_style.border_width_left = 8; t_style.border_width_right = 8
		t_style.border_width_top = 8; t_style.border_width_bottom = 8
		t_style.border_color = t_color2
		t_style.corner_radius_top_left = 10; t_style.corner_radius_top_right = 10
		t_style.corner_radius_bottom_left = 10; t_style.corner_radius_bottom_right = 10
		
		# Current theme highlight check with buffered property
		if temp_settings["current_theme"] == theme_name:
			t_style.border_color = Color.WHITE
		else:
			t_style.border_color = t_color2.lightened(0.3)
		
		t_btn.add_theme_stylebox_override("normal", t_style)
		t_btn.add_theme_stylebox_override("hover", t_style)
		t_btn.add_theme_stylebox_override("pressed", t_style)
		t_btn.custom_minimum_size = Vector2(80, 80)
		t_btn.pressed.connect(func():
			temp_settings["current_theme"] = theme_name
			Global.current_theme = theme_name
			update_theme_visuals()
			Global.play_menu_music()
			# Rebuild the overlay quickly to show selected outline update
			settings_overlay.queue_free()
			setup_settings_overlay()
			settings_overlay.visible = true
		)
		theme_grid.add_child(t_btn)
	
	# SECTION 2: OYUN AYARLARI
	add_section_header(scroll_vbox, "SEC_GAME")
	var game_vbox = VBoxContainer.new()
	game_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	game_vbox.add_theme_constant_override("separation", 30)
	scroll_vbox.add_child(game_vbox)
	add_magnetic_slider_to_vbox(game_vbox, "SPEED", "LBL_SPEED", temp_settings["match_duration"])
	add_centered_toggle_to_vbox(game_vbox, "VIBRATION", "LBL_VIBRATION", temp_settings.get("vibration_enabled", true))
	add_centered_toggle_to_vbox(game_vbox, "NOTIFICATIONS", "LBL_NOTIFICATIONS", temp_settings.get("notifications_enabled", true))
	add_centered_toggle_to_vbox(game_vbox, "ANALYTICS", "LBL_ANALYTICS", temp_settings.get("analytics_enabled", true))
	
	# SECTION 3: SES
	add_section_header(scroll_vbox, "SEC_AUDIO")
	var audio_grid = GridContainer.new(); audio_grid.columns = 2
	audio_grid.add_theme_constant_override("h_separation", 20)
	audio_grid.add_theme_constant_override("v_separation", 25)
	scroll_vbox.add_child(audio_grid)
	add_slider_to_grid(audio_grid, "MASTER", "LBL_MASTER", temp_settings["master_vol"], 0.0, 1.0)
	var menu_m_vol = temp_settings["vol_settings"].get("menu_music", 0.20)
	add_slider_to_grid(audio_grid, "menu_music", "LBL_MENU_MUSIC", menu_m_vol, 0.0, 1.0)
	add_slider_to_grid(audio_grid, "stadium", "LBL_STADIUM", temp_settings["vol_settings"]["stadium"], 0.0, 1.0)
	add_slider_to_grid(audio_grid, "music", "LBL_MUSIC", temp_settings["vol_settings"]["music"], 0.0, 1.0)
	add_slider_to_grid(audio_grid, "sfx", "LBL_SFX", temp_settings["vol_settings"].get("sfx", 0.75), 0.0, 1.0)
	
	# SECTION 4: HESAP VE GİZLİLİK
	add_section_header(scroll_vbox, "SEC_ACCOUNT")
	var acc_vbox = VBoxContainer.new()
	acc_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	acc_vbox.add_theme_constant_override("separation", 15)
	scroll_vbox.add_child(acc_vbox)

	var acc_status_lbl = Label.new()
	var acc_disp = Global.player_name.strip_edges()
	if Global.login_method == "google":
		acc_status_lbl.text = "Google Play: " + (acc_disp if acc_disp != "" else "Connected")
	else:
		acc_status_lbl.text = "Misafir / Guest"
	acc_status_lbl.add_theme_font_override("font", custom_font)
	acc_status_lbl.add_theme_font_size_override("font_size", 21)
	acc_status_lbl.add_theme_color_override("font_color", Color8(180, 235, 255) if Global.login_method == "google" else Color.WHITE)
	acc_status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	acc_vbox.add_child(acc_status_lbl)

	if Global.login_method != "google":
		var gp_link_btn = Button.new()
		gp_link_btn.text = LANG[Global.current_lang].get("CONNECT_GOOGLE_PLAY_BTN", "Google Play ile Bağlan")
		gp_link_btn.icon = preload("res://google_play_logo.svg") if ResourceLoader.exists("res://google_play_logo.svg") else null
		gp_link_btn.expand_icon = true
		gp_link_btn.add_theme_constant_override("icon_max_width", 26)
		gp_link_btn.add_theme_constant_override("h_separation", 10)
		gp_link_btn.add_theme_font_override("font", custom_font)
		gp_link_btn.add_theme_font_size_override("font_size", 24)
		gp_link_btn.add_theme_color_override("font_color", Color.WHITE)
		gp_link_btn.custom_minimum_size = Vector2(400, 56)
		apply_3d_style_to_button(gp_link_btn, Color8(16, 108, 60), Color8(10, 68, 36), 14, 3)
		gp_link_btn.pressed.connect(func():
			Global.play_click()
			Global.sign_in_google_play()
		)
		acc_vbox.add_child(gp_link_btn)
		ui_labels.append({"node": gp_link_btn, "key": "CONNECT_GOOGLE_PLAY_BTN", "type": "button"})

	var switch_acc_btn = Button.new()
	switch_acc_btn.text = LANG[Global.current_lang].get("SWITCH_ACCOUNT_BTN", "Hesap Değiştir")
	switch_acc_btn.add_theme_font_override("font", custom_font)
	switch_acc_btn.add_theme_font_size_override("font_size", 24)
	switch_acc_btn.add_theme_color_override("font_color", Color.WHITE)
	switch_acc_btn.custom_minimum_size = Vector2(400, 56)
	apply_3d_style_to_button(switch_acc_btn, active_theme.bg_top.lightened(0.14), active_theme.bg_bottom.darkened(0.28), 14, 3)
	switch_acc_btn.pressed.connect(func():
		Global.play_click()
		_open_switch_account_modal()
	)
	acc_vbox.add_child(switch_acc_btn)
	ui_labels.append({"node": switch_acc_btn, "key": "SWITCH_ACCOUNT_BTN", "type": "button"})
	
	var ach_btn = Button.new()
	ach_btn.custom_minimum_size = Vector2(400, 60)
	
	var ach_hbox = HBoxContainer.new()
	ach_hbox.name = "AchHBox"
	ach_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	ach_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	ach_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_hbox.add_theme_constant_override("separation", 10)
	ach_btn.add_child(ach_hbox)
	
	var ach_icon = TextureRect.new()
	ach_icon.name = "AchIcon"
	if ResourceLoader.exists("res://google_play_logo.svg"):
		ach_icon.texture = TEX_GOOGLE_PLAY
	ach_icon.custom_minimum_size = Vector2(26, 26)
	ach_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ach_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	ach_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_hbox.add_child(ach_icon)
	
	var ach_lbl = Label.new()
	ach_lbl.name = "AchLabel"
	ach_lbl.text = LANG[Global.current_lang].get("ACHIEVEMENTS_BTN", "Google Play Başarımları")
	ach_lbl.add_theme_font_override("font", custom_font)
	ach_lbl.add_theme_font_size_override("font_size", 26)
	ach_lbl.add_theme_color_override("font_color", Color.WHITE)
	ach_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ach_hbox.add_child(ach_lbl)
	
	var ach_s = StyleBoxFlat.new()
	ach_s.bg_color = Color8(15, 60, 35, 230)
	ach_s.corner_radius_top_left = 14; ach_s.corner_radius_top_right = 14
	ach_s.corner_radius_bottom_left = 14; ach_s.corner_radius_bottom_right = 14
	ach_s.border_width_bottom = 3; ach_s.border_color = Color8(15, 157, 88)
	ach_btn.add_theme_stylebox_override("normal", ach_s)
	
	var ach_hover = ach_s.duplicate()
	ach_hover.bg_color = Color8(25, 90, 50, 240)
	ach_btn.add_theme_stylebox_override("hover", ach_hover)
	
	var ach_pressed = ach_s.duplicate()
	ach_pressed.border_width_bottom = 0
	ach_pressed.content_margin_top = 3
	ach_btn.add_theme_stylebox_override("pressed", ach_pressed)
	ach_btn.add_theme_stylebox_override("focus", ach_s)
	
	ach_btn.pressed.connect(func():
		Global.play_click()
		Global.show_achievements()
	)
	acc_vbox.add_child(ach_btn)
	ui_labels.append({"node": ach_lbl, "key": "ACHIEVEMENTS_BTN", "type": "label"})

	var lb_btn = Button.new()
	lb_btn.name = "PlayLeaderboardsButton"
	lb_btn.custom_minimum_size = Vector2(400, 60)
	var lb_hbox = HBoxContainer.new()
	lb_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	lb_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	lb_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_hbox.add_theme_constant_override("separation", 10)
	lb_btn.add_child(lb_hbox)
	var lb_icon = TextureRect.new()
	lb_icon.name = "PlayLbIcon"
	if ResourceLoader.exists("res://google_play_logo.svg"):
		lb_icon.texture = TEX_GOOGLE_PLAY
	lb_icon.custom_minimum_size = Vector2(26, 26)
	lb_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	lb_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	lb_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_hbox.add_child(lb_icon)
	var lb_lbl = Label.new()
	lb_lbl.name = "PlayLbLabel"
	lb_lbl.text = LANG[Global.current_lang].get("PLAY_LEADERBOARDS_BTN", "Google Play Sıralamaları")
	lb_lbl.add_theme_font_override("font", custom_font)
	lb_lbl.add_theme_font_size_override("font_size", 26)
	lb_lbl.add_theme_color_override("font_color", Color.WHITE)
	lb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	lb_hbox.add_child(lb_lbl)
	var lb_s = StyleBoxFlat.new()
	lb_s.bg_color = Color8(20, 52, 74, 230)
	lb_s.corner_radius_top_left = 14; lb_s.corner_radius_top_right = 14
	lb_s.corner_radius_bottom_left = 14; lb_s.corner_radius_bottom_right = 14
	lb_s.border_width_bottom = 3; lb_s.border_color = Color8(45, 190, 245)
	lb_btn.add_theme_stylebox_override("normal", lb_s)
	var lb_hover = lb_s.duplicate()
	lb_hover.bg_color = Color8(30, 76, 108, 240)
	lb_btn.add_theme_stylebox_override("hover", lb_hover)
	var lb_pressed = lb_s.duplicate()
	lb_pressed.border_width_bottom = 0
	lb_pressed.content_margin_top = 3
	lb_btn.add_theme_stylebox_override("pressed", lb_pressed)
	lb_btn.add_theme_stylebox_override("focus", lb_s)
	lb_btn.pressed.connect(func():
		Global.play_click()
		Global.show_leaderboards()
	)
	acc_vbox.add_child(lb_btn)
	ui_labels.append({"node": lb_lbl, "key": "PLAY_LEADERBOARDS_BTN", "type": "label"})

	var rest_btn = Button.new()
	rest_btn.text = LANG[Global.current_lang].get("RESTORE_PURCHASES", "Satın Alımları Geri Yükle")
	rest_btn.add_theme_font_override("font", custom_font)
	rest_btn.add_theme_font_size_override("font_size", 26)
	rest_btn.custom_minimum_size = Vector2(400, 60)
	var rest_s = StyleBoxFlat.new()
	rest_s.bg_color = Color8(25, 45, 70, 220)
	rest_s.corner_radius_top_left = 14; rest_s.corner_radius_top_right = 14
	rest_s.corner_radius_bottom_left = 14; rest_s.corner_radius_bottom_right = 14
	rest_s.border_width_bottom = 3; rest_s.border_color = Color8(0, 180, 255)
	rest_btn.add_theme_stylebox_override("normal", rest_s)
	
	var rest_hover = rest_s.duplicate()
	rest_hover.bg_color = Color8(35, 65, 100, 230)
	rest_btn.add_theme_stylebox_override("hover", rest_hover)
	
	var rest_pressed = rest_s.duplicate()
	rest_pressed.border_width_bottom = 0
	rest_pressed.content_margin_top = 3
	rest_btn.add_theme_stylebox_override("pressed", rest_pressed)
	rest_btn.add_theme_stylebox_override("focus", rest_s)
	rest_btn.pressed.connect(_on_restore_purchases_pressed)
	acc_vbox.add_child(rest_btn)
	ui_labels.append({"node": rest_btn, "key": "RESTORE_PURCHASES", "type": "button"})
	
	var priv_btn = Button.new()
	priv_btn.text = LANG[Global.current_lang].get("PRIVACY_POLICY", "Gizlilik Politikası")
	priv_btn.add_theme_font_override("font", custom_font)
	priv_btn.add_theme_font_size_override("font_size", 24)
	priv_btn.add_theme_color_override("font_color", Color.WHITE)
	priv_btn.custom_minimum_size = Vector2(400, 55)
	var priv_s = StyleBoxFlat.new()
	priv_s.bg_color = Color8(255, 255, 255, 20)
	priv_s.corner_radius_top_left = 14; priv_s.corner_radius_top_right = 14
	priv_s.corner_radius_bottom_left = 14; priv_s.corner_radius_bottom_right = 14
	priv_s.border_width_bottom = 3; priv_s.border_color = Color8(100, 150, 200, 100)
	priv_btn.add_theme_stylebox_override("normal", priv_s)
	
	var priv_hover = priv_s.duplicate()
	priv_hover.bg_color = Color8(255, 255, 255, 35)
	priv_btn.add_theme_stylebox_override("hover", priv_hover)
	
	var priv_pressed = priv_s.duplicate()
	priv_pressed.border_width_bottom = 0
	priv_pressed.content_margin_top = 3
	priv_btn.add_theme_stylebox_override("pressed", priv_pressed)
	priv_btn.add_theme_stylebox_override("focus", priv_s)
	priv_btn.pressed.connect(func():
		Global.play_click()
		OS.shell_open("https://ebstudyo.com/privacy.html")
	)
	acc_vbox.add_child(priv_btn)
	ui_labels.append({"node": priv_btn, "key": "PRIVACY_POLICY", "type": "button"})

	if Global.is_ads_enabled() and (Global.is_ump_privacy_options_available() or (OS.get_name() in ["Android", "iOS"])):
		var ump_btn = Button.new()
		ump_btn.name = "AdPrivacyOptionsButton"
		ump_btn.text = LANG[Global.current_lang].get("AD_PRIVACY_OPTIONS", "Reklam ve Gizlilik Tercihleri")
		ump_btn.add_theme_font_override("font", custom_font)
		ump_btn.add_theme_font_size_override("font_size", 24)
		ump_btn.add_theme_color_override("font_color", Color.WHITE)
		ump_btn.custom_minimum_size = Vector2(400, 55)
		ump_btn.add_theme_stylebox_override("normal", priv_s)
		ump_btn.add_theme_stylebox_override("hover", priv_hover)
		ump_btn.add_theme_stylebox_override("pressed", priv_pressed)
		ump_btn.add_theme_stylebox_override("focus", priv_s)
		ump_btn.pressed.connect(func():
			Global.play_click()
			var ok = Global.show_ump_privacy_options(func(shown: bool):
				if not shown:
					_show_toast(LANG[Global.current_lang].get("AD_PRIVACY_UNAVAILABLE", "Gizlilik tercihleri bu bölge için otomatik ayarlı."))
			)
			if not ok:
				_show_toast(LANG[Global.current_lang].get("AD_PRIVACY_UNAVAILABLE", "Gizlilik tercihleri bu bölge için otomatik ayarlı."))
		)
		acc_vbox.add_child(ump_btn)
		ui_labels.append({"node": ump_btn, "key": "AD_PRIVACY_OPTIONS", "type": "button"})
	
	var web_btn = Button.new()
	web_btn.text = "ebstudyo.com ↗"
	web_btn.add_theme_font_override("font", custom_font)
	web_btn.add_theme_font_size_override("font_size", 24)
	web_btn.add_theme_color_override("font_color", Color.WHITE)
	web_btn.custom_minimum_size = Vector2(400, 55)
	var web_s = StyleBoxFlat.new()
	web_s.bg_color = Color8(255, 255, 255, 18)
	web_s.corner_radius_top_left = 14; web_s.corner_radius_top_right = 14
	web_s.corner_radius_bottom_left = 14; web_s.corner_radius_bottom_right = 14
	web_s.border_width_bottom = 3; web_s.border_color = Color8(0, 140, 220, 120)
	web_btn.add_theme_stylebox_override("normal", web_s)
	
	var web_hover = web_s.duplicate()
	web_hover.bg_color = Color8(255, 255, 255, 30)
	web_btn.add_theme_stylebox_override("hover", web_hover)
	
	var web_pressed = web_s.duplicate()
	web_pressed.border_width_bottom = 0
	web_pressed.content_margin_top = 3
	web_btn.add_theme_stylebox_override("pressed", web_pressed)
	web_btn.add_theme_stylebox_override("focus", web_s)
	web_btn.pressed.connect(func():
		Global.play_click()
		OS.shell_open("https://ebstudyo.com")
	)
	acc_vbox.add_child(web_btn)
	
	var ver_lbl = Label.new()
	ver_lbl.text = "Bol Gol Futbol v" + Global.CURRENT_GAME_VERSION
	ver_lbl.add_theme_font_override("font", custom_font)
	ver_lbl.add_theme_font_size_override("font_size", 20)
	ver_lbl.add_theme_color_override("font_color", Color.WHITE)
	ver_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	acc_vbox.add_child(ver_lbl)
	
	var bot_hbox = HBoxContainer.new()
	bot_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bot_hbox.add_theme_constant_override("separation", 20)
	bot_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_vbox.add_child(bot_hbox)
	
	var c_style = StyleBoxFlat.new()
	c_style.bg_color = active_theme.bg_bottom.darkened(0.1)
	c_style.border_width_bottom = 4
	c_style.border_color = Color8(220, 50, 50, 255)
	c_style.corner_radius_top_left = 15; c_style.corner_radius_top_right = 15
	c_style.corner_radius_bottom_left = 15; c_style.corner_radius_bottom_right = 15
	
	var c_hover = c_style.duplicate()
	c_hover.bg_color = active_theme.bg_bottom
	
	var c_pressed = c_style.duplicate()
	c_pressed.border_width_bottom = 0
	c_pressed.content_margin_top = 4
	
	var close_btn = Button.new()
	close_btn.text = LANG[Global.current_lang]["CLOSE"]
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 30)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	close_btn.add_theme_stylebox_override("normal", c_style)
	close_btn.add_theme_stylebox_override("hover", c_hover)
	close_btn.add_theme_stylebox_override("pressed", c_pressed)
	close_btn.add_theme_stylebox_override("focus", c_style)
	close_btn.custom_minimum_size = Vector2(250, 75)
	close_btn.pressed.connect(func():
		Global.current_theme = temp_settings.get("original_theme", Global.current_theme)
		update_theme_visuals()
		Global._update_bg_music_volume()
		Global._update_goal_music_volume()
		Global._update_sfx_volumes()
		Global.play_click()
		settings_overlay.visible = false
	)
	bot_hbox.add_child(close_btn)
	ui_labels.append({"node": close_btn, "key": "CLOSE", "type": "button"})

	var ok_style = StyleBoxFlat.new()
	ok_style.bg_color = active_theme.bg_bottom.darkened(0.1)
	ok_style.border_width_bottom = 4
	ok_style.border_color = active_theme.accent
	ok_style.corner_radius_top_left = 15; ok_style.corner_radius_top_right = 15
	ok_style.corner_radius_bottom_left = 15; ok_style.corner_radius_bottom_right = 15

	var ok_hover = ok_style.duplicate()
	ok_hover.bg_color = active_theme.bg_bottom
	
	var ok_pressed = ok_style.duplicate()
	ok_pressed.border_width_bottom = 0
	ok_pressed.content_margin_top = 4

	var save_btn = Button.new()
	save_btn.text = LANG[Global.current_lang]["SAVE"]
	save_btn.add_theme_font_override("font", custom_font)
	save_btn.add_theme_font_size_override("font_size", 30)
	save_btn.add_theme_color_override("font_color", Color.WHITE)
	save_btn.add_theme_stylebox_override("normal", ok_style)
	save_btn.add_theme_stylebox_override("hover", ok_hover)
	save_btn.add_theme_stylebox_override("pressed", ok_pressed)
	save_btn.add_theme_stylebox_override("focus", ok_style)
	save_btn.custom_minimum_size = Vector2(250, 75)
	save_btn.pressed.connect(func():
		Global.master_vol = temp_settings["master_vol"]
		Global.vol_settings = temp_settings["vol_settings"].duplicate()
		Global.shake_enabled = temp_settings["shake_enabled"]
		Global.vibration_enabled = temp_settings.get("vibration_enabled", true)
		Global.set_notifications_enabled(temp_settings.get("notifications_enabled", true), true)
		Global.set_analytics_enabled(temp_settings.get("analytics_enabled", true))
		Global.match_duration = temp_settings["match_duration"]
		Global.current_theme = temp_settings["current_theme"]
		temp_settings["original_theme"] = temp_settings["current_theme"]
		Global.save_progression()
		
		# Immediately update node hierarchy
		update_theme_visuals()
		Global._update_bg_music_volume()
		Global._update_goal_music_volume()
		Global._update_sfx_volumes()
		Global.play_click()
		settings_overlay.visible = false
	)
	bot_hbox.add_child(save_btn)
	ui_labels.append({"node": save_btn, "key": "SAVE", "type": "button"})

func _open_player_list():
	if is_instance_valid(player_list_overlay):
		player_list_overlay.queue_free()
	setup_player_list_overlay()
	player_list_overlay.visible = true

func setup_player_list_overlay():
	# 1. Touch Event Isolation - Stop mouse filter prevents touches bleeding through to main menu
	player_list_overlay = ColorRect.new()
	player_list_overlay.color = Color8(0, 0, 0, 180)
	player_list_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	player_list_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	player_list_overlay.visible = false
	add_child(player_list_overlay)
	
	var center_container = CenterContainer.new()
	center_container.mouse_filter = Control.MOUSE_FILTER_STOP
	center_container.set_anchors_preset(Control.PRESET_FULL_RECT)
	center_container.position.y += 15.0
	player_list_overlay.add_child(center_container)
	
	var panel = PanelContainer.new()
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	panel.custom_minimum_size = Vector2(700, 0)
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.18)
	p_style.corner_radius_top_left = 24; p_style.corner_radius_top_right = 24
	p_style.corner_radius_bottom_left = 24; p_style.corner_radius_bottom_right = 24
	p_style.shadow_color = Color8(0, 0, 0, 220)
	p_style.shadow_size = 40
	p_style.border_width_top = 3; p_style.border_width_bottom = 5
	p_style.border_width_left = 3; p_style.border_width_right = 3
	p_style.border_color = active_theme.accent
	p_style.content_margin_left = 25; p_style.content_margin_right = 25
	p_style.content_margin_top = 20; p_style.content_margin_bottom = 25
	panel.add_theme_stylebox_override("panel", p_style)
	center_container.add_child(panel)
	
	var s_vbox = VBoxContainer.new()
	s_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	s_vbox.add_theme_constant_override("separation", 14)
	panel.add_child(s_vbox)
	
	# Target team state
	var initial_target_team = Global.home_team_name
	if initial_target_team == "" or not Global.TEAMS.has(initial_target_team):
		initial_target_team = Global.TEAMS.keys()[0]
	var squad_state = {"target_team": initial_target_team}

	# Window title: "[TEAM] SQUAD" / "[TAKIM] KADROSU"
	var window_title_bg = PanelContainer.new()
	var wtb_style = StyleBoxFlat.new()
	wtb_style.bg_color = active_theme.bg_bottom.darkened(0.1)
	wtb_style.corner_radius_top_left = 16; wtb_style.corner_radius_top_right = 16
	wtb_style.corner_radius_bottom_left = 16; wtb_style.corner_radius_bottom_right = 16
	wtb_style.border_width_bottom = 3; wtb_style.border_color = active_theme.accent
	wtb_style.content_margin_top = 10; wtb_style.content_margin_bottom = 10
	wtb_style.content_margin_left = 20; wtb_style.content_margin_right = 20
	window_title_bg.add_theme_stylebox_override("panel", wtb_style)
	s_vbox.add_child(window_title_bg)
	
	var s_title = Label.new()
	s_title.text = (Global.get_team_display_name(squad_state["target_team"]) + " " + LANG.get(Global.current_lang, LANG["ENG"]).get("SQUAD_SUFFIX", "KADROSU")).to_upper()
	s_title.add_theme_font_override("font", custom_font)
	s_title.add_theme_font_size_override("font_size", 38)
	s_title.add_theme_color_override("font_color", Color.WHITE)
	s_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	s_title.add_theme_constant_override("shadow_offset_y", 2)
	s_title.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 240))
	s_title.add_theme_constant_override("outline_size", 3)
	s_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	window_title_bg.add_child(s_title)
	
	# Top section: Team ball preview & interactive team switcher
	var header_vbox = VBoxContainer.new()
	header_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	header_vbox.add_theme_constant_override("separation", 4)
	s_vbox.add_child(header_vbox)

	var ball_btn = Button.new()
	ball_btn.custom_minimum_size = Vector2(90, 90)
	ball_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bb_style = StyleBoxFlat.new()
	bb_style.bg_color = Color(0, 0, 0, 0)
	ball_btn.add_theme_stylebox_override("normal", bb_style)
	ball_btn.add_theme_stylebox_override("hover", bb_style)
	ball_btn.add_theme_stylebox_override("pressed", bb_style)
	ball_btn.add_theme_stylebox_override("focus", bb_style)

	var ball_preview = Control.new()
	ball_preview.set_anchors_preset(Control.PRESET_FULL_RECT)
	ball_preview.mouse_filter = Control.MOUSE_FILTER_IGNORE
	ball_preview.draw.connect(func():
		draw_ball_preview(ball_preview, true, squad_state["target_team"])
	)
	ball_btn.add_child(ball_preview)
	header_vbox.add_child(ball_btn)
	
	var team_btn = Button.new()
	team_btn.text = Global.get_team_display_name(squad_state["target_team"]) + " ▾"
	team_btn.custom_minimum_size = Vector2(0, 48)
	team_btn.add_theme_font_override("font", custom_font)
	team_btn.add_theme_font_size_override("font_size", 32)
	team_btn.add_theme_color_override("font_color", Color8(255, 215, 0))
	var tb_style = StyleBoxFlat.new()
	tb_style.bg_color = Color(0, 0, 0, 0)
	team_btn.add_theme_stylebox_override("normal", tb_style)
	team_btn.add_theme_stylebox_override("hover", tb_style)
	team_btn.add_theme_stylebox_override("pressed", tb_style)
	team_btn.add_theme_stylebox_override("focus", tb_style)
	header_vbox.add_child(team_btn)

	var switch_hint = Label.new()
	switch_hint.text = LANG.get(Global.current_lang, LANG["ENG"]).get("TAP_TO_SWITCH_TEAM", "Takım değiştirmek için dokun")
	switch_hint.add_theme_font_override("font", custom_font)
	switch_hint.add_theme_font_size_override("font_size", 18)
	switch_hint.add_theme_color_override("font_color", Color.WHITE)
	switch_hint.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 180))
	switch_hint.add_theme_constant_override("outline_size", 2)
	switch_hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	header_vbox.add_child(switch_hint)

	# Toast Notification Label
	var toast_lbl = Label.new()
	toast_lbl.add_theme_font_override("font", custom_font)
	toast_lbl.add_theme_font_size_override("font_size", 24)
	toast_lbl.add_theme_color_override("font_color", Color8(255, 225, 80))
	toast_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_lbl.visible = false
	s_vbox.add_child(toast_lbl)
	
	var show_toast = func(msg: String):
		toast_lbl.text = msg
		toast_lbl.visible = true
		get_tree().create_timer(2.5).timeout.connect(func():
			if is_instance_valid(toast_lbl):
				toast_lbl.visible = false
		)

	# Scrollable player list (touch isolated)
	var scroll = ScrollContainer.new()
	var screen_h = get_viewport_rect().size.y
	scroll.custom_minimum_size = Vector2(650, min(screen_h * 0.46, 450))
	scroll.mouse_filter = Control.MOUSE_FILTER_STOP
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	scroll.follow_focus = true
	s_vbox.add_child(scroll)
	
	var list_vbox = VBoxContainer.new()
	list_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vbox.add_theme_constant_override("separation", 10)
	scroll.add_child(list_vbox)

	# Localization maps
	var cap_badge_names = {
		"TR": "★ KAPTAN",
		"ENG": "★ CAPTAIN",
		"ESP": "★ CAPITÁN",
		"POR": "★ CAPITÃO",
		"ITA": "★ CAPITANO",
		"RUS": "★ КАПИТАН",
		"UZB": "★ SARDOR",
		"DEU": "★ KAPITÄN",
		"FRA": "★ CAPITAINE"
	}
	var cap_ph_map = {
		"TR": "Kaptan Adı...",
		"ENG": "Captain Name...",
		"ESP": "Nombre del Capitán...",
		"POR": "Nome do Capitão...",
		"ITA": "Nome del Capitano...",
		"RUS": "Имя капитана...",
		"UZB": "Sardor ismi...",
		"DEU": "Kapitänsname...",
		"FRA": "Nom du capitaine..."
	}
	var player_ph_map = {
		"TR": "Oyuncu Adı...",
		"ENG": "Player Name...",
		"ESP": "Nombre del Jugador...",
		"POR": "Nome do Jogador...",
		"ITA": "Nome del Giocatore...",
		"RUS": "Имя игрока...",
		"UZB": "O'yinchi ismi...",
		"DEU": "Spielername...",
		"FRA": "Nom du joueur..."
	}
	var add_player_text_map = {
		"TR": "+ OYUNCU EKLE",
		"ENG": "+ ADD PLAYER",
		"ESP": "+ AÑADIR JUGADOR",
		"POR": "+ ADICIONAR JOGADOR",
		"ITA": "+ AGGIUNGI GIOCATORE",
		"RUS": "+ ДОБАВИТЬ ИГРОКА",
		"UZB": "+ O'YINCHI QO'SHISH",
		"DEU": "+ SPIELER HINZUFÜGEN",
		"FRA": "+ AJOUTER UN JOUEUR"
	}

	# Array to track all active player row dictionaries
	var player_rows: Array = []

	# Updates roles, styles, badges and placeholders for all rows
	var update_all_row_roles = func():
		for i in range(player_rows.size()):
			var r = player_rows[i]
			var is_cap = (i == 0)
			
			# Captain badge visibility
			if is_instance_valid(r["badge_panel"]):
				r["badge_panel"].visible = is_cap
			
			# Border and accent colors
			var num_border_col = Color8(255, 215, 0) if is_cap else active_theme.accent
			var hash_col = Color8(255, 215, 0) if is_cap else active_theme.accent
			var name_border_col = Color8(255, 215, 0, 220) if is_cap else active_theme.accent.darkened(0.3)
			
			if is_instance_valid(r["hash_lbl"]):
				r["hash_lbl"].add_theme_color_override("font_color", hash_col)
			
			if is_instance_valid(r["num_panel"]):
				var np_style = StyleBoxFlat.new()
				np_style.bg_color = active_theme.bg_bottom.darkened(0.35)
				np_style.corner_radius_top_left = 10; np_style.corner_radius_top_right = 10
				np_style.corner_radius_bottom_left = 10; np_style.corner_radius_bottom_right = 10
				np_style.border_width_left = 2; np_style.border_width_right = 2
				np_style.border_width_top = 2; np_style.border_width_bottom = 3
				np_style.border_color = num_border_col
				np_style.content_margin_left = 8; np_style.content_margin_right = 8
				r["num_panel"].add_theme_stylebox_override("panel", np_style)
			
			if is_instance_valid(r["name_edit"]):
				var ph = cap_ph_map.get(Global.current_lang, cap_ph_map["ENG"]) if is_cap else player_ph_map.get(Global.current_lang, player_ph_map["ENG"])
				r["name_edit"].placeholder_text = ph
				
				var ne_style = StyleBoxFlat.new()
				ne_style.bg_color = active_theme.bg_bottom.darkened(0.3)
				ne_style.corner_radius_top_left = 10; ne_style.corner_radius_top_right = 10
				ne_style.corner_radius_bottom_left = 10; ne_style.corner_radius_bottom_right = 10
				ne_style.border_width_left = 2; ne_style.border_width_right = 2
				ne_style.border_width_top = 2; ne_style.border_width_bottom = 3
				ne_style.border_color = name_border_col
				ne_style.content_margin_left = 12; ne_style.content_margin_right = 12
				r["name_edit"].add_theme_stylebox_override("normal", ne_style)
				r["name_edit"].add_theme_stylebox_override("focus", ne_style)

	# Helper to create a single player row
	var create_player_row = func(num_val: String, default_name: String = "") -> Dictionary:
		var row = HBoxContainer.new()
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row.add_theme_constant_override("separation", 10)
		
		# 1. Number box with "#" label and editable number LineEdit
		var num_panel = PanelContainer.new()
		num_panel.custom_minimum_size = Vector2(76, 52)
		
		var num_hbox = HBoxContainer.new()
		num_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		num_hbox.add_theme_constant_override("separation", 2)
		num_panel.add_child(num_hbox)
		
		var hash_lbl = Label.new()
		hash_lbl.text = "#"
		hash_lbl.add_theme_font_override("font", custom_font)
		hash_lbl.add_theme_font_size_override("font_size", 24)
		hash_lbl.add_theme_color_override("font_color", active_theme.accent)
		num_hbox.add_child(hash_lbl)
		
		var num_edit = LineEdit.new()
		num_edit.custom_minimum_size = Vector2(40, 48)
		num_edit.max_length = 3
		num_edit.text = num_val
		num_edit.alignment = HORIZONTAL_ALIGNMENT_CENTER
		num_edit.add_theme_font_override("font", custom_font)
		num_edit.add_theme_font_size_override("font_size", 26)
		num_edit.add_theme_color_override("font_color", Color.WHITE)
		var empty_style = StyleBoxEmpty.new()
		num_edit.add_theme_stylebox_override("normal", empty_style)
		num_edit.add_theme_stylebox_override("focus", empty_style)
		num_hbox.add_child(num_edit)
		row.add_child(num_panel)
		
		# 2. Captain Badge (Gold pill badge)
		var badge_panel = PanelContainer.new()
		var bp_style = StyleBoxFlat.new()
		bp_style.bg_color = Color8(255, 215, 0, 35)
		bp_style.border_color = Color8(255, 215, 0)
		bp_style.border_width_left = 2; bp_style.border_width_right = 2
		bp_style.border_width_top = 2; bp_style.border_width_bottom = 3
		bp_style.corner_radius_top_left = 8; bp_style.corner_radius_top_right = 8
		bp_style.corner_radius_bottom_left = 8; bp_style.corner_radius_bottom_right = 8
		bp_style.content_margin_left = 10; bp_style.content_margin_right = 10
		bp_style.content_margin_top = 4; bp_style.content_margin_bottom = 4
		badge_panel.add_theme_stylebox_override("panel", bp_style)
		badge_panel.custom_minimum_size = Vector2(100, 52)
		
		var cap_lbl = Label.new()
		cap_lbl.text = cap_badge_names.get(Global.current_lang, cap_badge_names["ENG"])
		cap_lbl.add_theme_font_override("font", custom_font)
		cap_lbl.add_theme_font_size_override("font_size", 22)
		cap_lbl.add_theme_color_override("font_color", Color8(255, 225, 60))
		cap_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
		cap_lbl.add_theme_constant_override("outline_size", 2)
		cap_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cap_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		badge_panel.add_child(cap_lbl)
		badge_panel.visible = false
		row.add_child(badge_panel)
		
		# 3. LineEdit name input with 20 max length
		var name_edit = LineEdit.new()
		name_edit.custom_minimum_size = Vector2(250, 52)
		name_edit.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_edit.max_length = 20
		name_edit.text = default_name
		name_edit.add_theme_font_override("font", custom_font)
		name_edit.add_theme_font_size_override("font_size", 26)
		name_edit.add_theme_color_override("font_color", Color.WHITE)
		name_edit.add_theme_color_override("font_placeholder_color", Color.WHITE)
		name_edit.text_changed.connect(func(new_text: String):
			if new_text.length() >= 20:
				show_toast.call(LANG.get(Global.current_lang, LANG["ENG"]).get("MAX_CHAR_WARN", "Maksimum 20 karakter!"))
		)
		row.add_child(name_edit)
		
		# 4. Delete (✕) Button (min 48x48 touch target: 52x52)
		var del_btn = Button.new()
		del_btn.text = "✕"
		del_btn.custom_minimum_size = Vector2(52, 52)
		del_btn.add_theme_font_override("font", custom_font)
		del_btn.add_theme_font_size_override("font_size", 26)
		del_btn.add_theme_color_override("font_color", Color.WHITE)
		apply_3d_style_to_button(del_btn, Color8(220, 50, 50), Color8(150, 25, 25), 10, 3)
		row.add_child(del_btn)
		
		var entry = {
			"row": row,
			"num_panel": num_panel,
			"hash_lbl": hash_lbl,
			"num_edit": num_edit,
			"badge_panel": badge_panel,
			"name_edit": name_edit,
			"del_btn": del_btn
		}
		
		del_btn.pressed.connect(func():
			Global.play_click()
			if player_rows.size() <= 1:
				# Cannot remove the only row (Captain slot); clear text instead
				entry["name_edit"].text = ""
				return
			player_rows.erase(entry)
			row.queue_free()
			update_all_row_roles.call()
		)
		
		list_vbox.add_child(row)
		player_rows.append(entry)
		return entry

	# Dynamic loader for any selected team
	var load_team_players = func(t_name: String):
		squad_state["target_team"] = t_name
		s_title.text = (Global.get_team_display_name(squad_state["target_team"]) + " " + LANG.get(Global.current_lang, LANG["ENG"]).get("SQUAD_SUFFIX", "KADROSU")).to_upper()
		team_btn.text = Global.get_team_display_name(squad_state["target_team"]) + " ▾"
		ball_preview.queue_redraw()
		
		for r in player_rows:
			if is_instance_valid(r["row"]):
				r["row"].queue_free()
		player_rows.clear()
		
		var existing_names = {}
		if Global.custom_player_names.has(squad_state["target_team"]):
			var raw = Global.custom_player_names[squad_state["target_team"]]
			if typeof(raw) == TYPE_DICTIONARY:
				existing_names = raw
				
		var saved_list = []
		var has_10 = false
		for k in existing_names.keys():
			if str(k) == "10":
				has_10 = true
				var p_val = String(existing_names[k]).strip_edges()
				saved_list.append({"num": "10", "name": p_val})
				break
		for k in existing_names.keys():
			var sk = str(k)
			if has_10 and sk == "10":
				continue
			var p_val = String(existing_names[k]).strip_edges()
			saved_list.append({"num": sk, "name": p_val})
		
		if saved_list.size() == 0:
			# Slot 1: Captain (#10)
			create_player_row.call("10", "")
			# Slot 2: Empty slot (#9)
			create_player_row.call("9", "")
		elif saved_list.size() == 1:
			# Slot 1: Captain (saved player)
			create_player_row.call(saved_list[0].num, saved_list[0].name)
			# Slot 2: Empty slot
			var second_num = "9" if saved_list[0].num != "9" else "10"
			create_player_row.call(second_num, "")
		else:
			# Show all saved players (first is Captain)
			for item in saved_list:
				create_player_row.call(item.num, item.name)
				
		update_all_row_roles.call()

	# Initial squad populate
	load_team_players.call(squad_state["target_team"])

	# Interactive Team Picker Modal
	var open_team_picker = func():
		Global.play_click()
		var p_overlay = ColorRect.new()
		p_overlay.color = Color(0, 0, 0, 0.85)
		p_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
		p_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
		player_list_overlay.add_child(p_overlay)
		
		var p_center = CenterContainer.new()
		p_center.mouse_filter = Control.MOUSE_FILTER_STOP
		p_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		p_overlay.add_child(p_center)
		
		var p_panel = PanelContainer.new()
		p_panel.mouse_filter = Control.MOUSE_FILTER_STOP
		p_panel.custom_minimum_size = Vector2(660, min(screen_h * 0.82, 760))
		var pp_style = StyleBoxFlat.new()
		pp_style.bg_color = active_theme.bg_bottom.darkened(0.2)
		pp_style.corner_radius_top_left = 20; pp_style.corner_radius_top_right = 20
		pp_style.corner_radius_bottom_left = 20; pp_style.corner_radius_bottom_right = 20
		pp_style.border_width_left = 3; pp_style.border_width_right = 3
		pp_style.border_width_top = 3; pp_style.border_width_bottom = 5
		pp_style.border_color = active_theme.accent
		pp_style.content_margin_left = 20; pp_style.content_margin_right = 20
		pp_style.content_margin_top = 18; pp_style.content_margin_bottom = 20
		p_panel.add_theme_stylebox_override("panel", pp_style)
		p_center.add_child(p_panel)
		
		var p_vb = VBoxContainer.new()
		p_vb.add_theme_constant_override("separation", 14)
		p_panel.add_child(p_vb)
		
		var p_title = Label.new()
		p_title.text = LANG.get(Global.current_lang, LANG["ENG"]).get("SELECT_TEAM", "TAKIM SEÇ")
		p_title.add_theme_font_override("font", custom_font)
		p_title.add_theme_font_size_override("font_size", 36)
		p_title.add_theme_color_override("font_color", Color.WHITE)
		p_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
		p_title.add_theme_constant_override("shadow_offset_y", 2)
		p_title.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 240))
		p_title.add_theme_constant_override("outline_size", 3)
		p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		p_vb.add_child(p_title)
		
		var search_box = LineEdit.new()
		search_box.placeholder_text = LANG.get(Global.current_lang, LANG["ENG"]).get("SEARCH_TEAM", "Takım ara...")
		search_box.custom_minimum_size = Vector2(580, 54)
		search_box.add_theme_font_override("font", custom_font)
		search_box.add_theme_font_size_override("font_size", 24)
		search_box.add_theme_color_override("font_color", Color.WHITE)
		search_box.add_theme_color_override("font_placeholder_color", Color.WHITE)
		var sb_style = StyleBoxFlat.new()
		sb_style.bg_color = active_theme.bg_bottom.darkened(0.35)
		sb_style.corner_radius_top_left = 12; sb_style.corner_radius_top_right = 12
		sb_style.corner_radius_bottom_left = 12; sb_style.corner_radius_bottom_right = 12
		sb_style.border_width_bottom = 2
		sb_style.border_color = active_theme.accent.darkened(0.3)
		sb_style.content_margin_left = 14; sb_style.content_margin_right = 14
		search_box.add_theme_stylebox_override("normal", sb_style)
		search_box.add_theme_stylebox_override("focus", sb_style)
		p_vb.add_child(search_box)
		
		var t_scroll = ScrollContainer.new()
		t_scroll.custom_minimum_size = Vector2(600, min(screen_h * 0.55, 520))
		t_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
		t_scroll.mouse_filter = Control.MOUSE_FILTER_PASS
		t_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
		t_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
		p_vb.add_child(t_scroll)
		
		var t_grid = GridContainer.new()
		t_grid.columns = 2
		t_grid.add_theme_constant_override("h_separation", 10)
		t_grid.add_theme_constant_override("v_separation", 10)
		t_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t_scroll.add_child(t_grid)
		
		var populate_team_buttons = func(query: String = ""):
			for ch in t_grid.get_children():
				ch.queue_free()
			var q = query.strip_edges().to_lower()
			for tm in Global.TEAMS.keys():
				var disp_tm = Global.get_team_display_name(tm)
				if q != "" and not tm.to_lower().contains(q) and not disp_tm.to_lower().contains(q):
					continue
				var b = Button.new()
				b.text = disp_tm
				b.custom_minimum_size = Vector2(285, 58)
				b.mouse_filter = Control.MOUSE_FILTER_PASS
				b.add_theme_font_override("font", custom_font)
				b.add_theme_font_size_override("font_size", 26)
				b.add_theme_color_override("font_color", Color.WHITE)
				if tm == squad_state["target_team"]:
					apply_3d_style_to_button(b, active_theme.accent, active_theme.accent.darkened(0.4), 12, 3.5, 12, 8)
					b.add_theme_color_override("font_color", Color8(20, 15, 0) if active_theme.accent.get_luminance() > 0.5 else Color.WHITE)
				else:
					apply_3d_style_to_button(b, active_theme.bg_bottom.darkened(0.28), active_theme.bg_bottom.darkened(0.5), 12, 3.5, 12, 8)
				var chosen = tm
				b.pressed.connect(func():
					Global.play_click()
					load_team_players.call(chosen)
					p_overlay.queue_free()
				)
				t_grid.add_child(b)
				
		populate_team_buttons.call("")
		search_box.text_changed.connect(func(new_text: String):
			populate_team_buttons.call(new_text)
		)
		
		var p_close_btn = Button.new()
		p_close_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
		p_close_btn.custom_minimum_size = Vector2(200, 56)
		p_close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		p_close_btn.add_theme_font_override("font", custom_font)
		p_close_btn.add_theme_font_size_override("font_size", 26)
		apply_3d_style_to_button(p_close_btn, Color8(200, 45, 45), Color8(130, 25, 25), 12, 3.5, 20, 8)
		p_close_btn.add_theme_color_override("font_color", Color.WHITE)
		p_close_btn.pressed.connect(func():
			Global.play_click()
			p_overlay.queue_free()
		)
		p_vb.add_child(p_close_btn)

	ball_btn.pressed.connect(open_team_picker)
	team_btn.pressed.connect(open_team_picker)

	# --- Explicit "+ OYUNCU EKLE" / "+ ADD PLAYER" Button ---
	var add_player_btn = Button.new()
	var add_txt = add_player_text_map.get(Global.current_lang, LANG.get(Global.current_lang, {}).get("ADD_PLAYER", "+ ADD PLAYER"))
	add_player_btn.text = add_txt
	add_player_btn.custom_minimum_size = Vector2(650, 54)
	add_player_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	add_player_btn.add_theme_font_override("font", custom_font)
	add_player_btn.add_theme_font_size_override("font_size", 28)
	add_player_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(add_player_btn, active_theme.accent.darkened(0.15), active_theme.accent.darkened(0.45), 14, 4, 16, 8)
	
	add_player_btn.pressed.connect(func():
		Global.play_click()
		if player_rows.size() >= 23:
			show_toast.call("Maksimum 23 oyuncu ekleyebilirsiniz!")
			return
		
		# Find next unused squad number
		var pref_numbers = ["10", "9", "7", "11", "8", "6", "5", "4", "3", "2", "1", "14", "17", "19", "20", "21", "22", "23"]
		var used_nums = {}
		for r in player_rows:
			if is_instance_valid(r["num_edit"]):
				used_nums[r["num_edit"].text.strip_edges()] = true
		
		var chosen_num = ""
		for pn in pref_numbers:
			if not used_nums.has(pn):
				chosen_num = pn
				break
		if chosen_num == "":
			chosen_num = str(player_rows.size() + 1)
			
		var new_entry = create_player_row.call(chosen_num, "")
		update_all_row_roles.call()
		
		# Auto-scroll to bottom and focus new input
		get_tree().create_timer(0.05).timeout.connect(func():
			if is_instance_valid(scroll):
				scroll.scroll_vertical = int(scroll.get_v_scroll_bar().max_value)
			if is_instance_valid(new_entry["name_edit"]):
				new_entry["name_edit"].grab_focus()
		)
	)
	s_vbox.add_child(add_player_btn)
	ui_labels.append({"node": add_player_btn, "key": "ADD_PLAYER", "type": "button"})

	# Bottom buttons (CLOSE & SAVE)
	var bot_hbox = HBoxContainer.new()
	bot_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	bot_hbox.add_theme_constant_override("separation", 20)
	bot_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	s_vbox.add_child(bot_hbox)
	
	var close_btn = Button.new()
	close_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("CLOSE", "KAPAT")
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 30)
	close_btn.custom_minimum_size = Vector2(250, 65)
	apply_3d_style_to_button(close_btn, active_theme.bg_top.lightened(0.12), active_theme.bg_bottom.darkened(0.35), 15, 4)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	close_btn.pressed.connect(func():
		Global.play_click()
		player_list_overlay.visible = false
	)
	bot_hbox.add_child(close_btn)
	ui_labels.append({"node": close_btn, "key": "CLOSE", "type": "button"})

	var save_btn = Button.new()
	save_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("SAVE", "KAYDET")
	save_btn.add_theme_font_override("font", custom_font)
	save_btn.add_theme_font_size_override("font_size", 30)
	save_btn.custom_minimum_size = Vector2(250, 65)
	apply_3d_style_to_button(save_btn, Color8(34, 197, 94), Color8(20, 130, 60), 15, 4)
	save_btn.add_theme_color_override("font_color", Color.WHITE)
	
	save_btn.pressed.connect(func():
		var editing_team = squad_state["target_team"]
		if editing_team != "":
			var team_saved_names = {}
			var used_saved_nums = {}
			for r in player_rows:
				if is_instance_valid(r["name_edit"]):
					var txt = r["name_edit"].text.strip_edges()
					if txt != "":
						var n_str = ""
						if is_instance_valid(r["num_edit"]):
							n_str = r["num_edit"].text.strip_edges()
						if n_str == "" or not n_str.is_valid_int():
							n_str = "10" if r == player_rows[0] else str(team_saved_names.size() + 1)
						var final_n = n_str
						var dupe_idx = 1
						while used_saved_nums.has(final_n):
							final_n = str(int(n_str) + dupe_idx)
							dupe_idx += 1
						used_saved_nums[final_n] = true
						team_saved_names[final_n] = txt
			Global.custom_player_names[editing_team] = team_saved_names
			Global.save_progression()
		Global.play_click()
		player_list_overlay.visible = false
	)
	bot_hbox.add_child(save_btn)
	ui_labels.append({"node": save_btn, "key": "SAVE", "type": "button"})

func add_section_header(vbox: VBoxContainer, lang_key: String):
	var header = create_label_node(lang_key, white, 35)
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(header)
	var sep = HSeparator.new()
	vbox.add_child(sep)
	ui_separators.append(sep)

func create_label_node(lang_key, color, f_size) -> Label: 
	var lbl = Label.new()
	var current_dict = LANG.get(Global.current_lang, LANG["ENG"])
	lbl.text = current_dict.get(lang_key, LANG["ENG"].get(lang_key, String(lang_key)))
	lbl.add_theme_color_override("font_color", color)
	lbl.add_theme_font_size_override("font_size", f_size) 
	lbl.add_theme_font_override("font", custom_font)
	lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	lbl.add_theme_constant_override("outline_size", 3)
	ui_labels.append({"node": lbl, "key": lang_key, "type": "label", "on_bg": true})
	return lbl

func add_slider_to_grid(grid: GridContainer, id: String, lang_key: String, default_val: float, min_val: float, max_val: float):
	var lbl = create_label_node(lang_key, white, 30)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(lbl)
	
	var slider = HSlider.new()
	slider.custom_minimum_size = Vector2(240, 40) # TELEFONA UYGUN KÜÇÜLTÜLDÜ
	slider.min_value = min_val
	slider.max_value = max_val
	slider.step = 0.05
	slider.value = default_val
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(val):
		if id == "MASTER": 
			temp_settings["master_vol"] = val
			# Preview the master volume bound live on menu music
			if is_instance_valid(Global.bg_music_player):
				if is_instance_valid(Global.menu_music_tween):
					Global.menu_music_tween.kill()
				var live_target = Global.get_menu_music_linear_volume(val, temp_settings["vol_settings"].get("menu_music", 0.20))
				if live_target <= 0.01:
					Global.bg_music_player.volume_db = -80.0
				else:
					Global.bg_music_player.volume_db = linear_to_db(live_target)
					if not Global.bg_music_player.playing and not Global.is_on_match_pitch():
						Global.bg_music_player.play()
		else: 
			temp_settings["vol_settings"][id] = val
			if id == "music":
				if is_instance_valid(Global.goal_music_player):
					var live_target = temp_settings["master_vol"] * val * 1.10
					if live_target <= 0.01:
						Global.goal_music_player.volume_db = -80.0
					else:
						Global.goal_music_player.volume_db = linear_to_db(clamp(live_target, 0.0001, 1.0))
			if id == "menu_music":
				# Live preview for menu music slider
				if is_instance_valid(Global.bg_music_player):
					if is_instance_valid(Global.menu_music_tween):
						Global.menu_music_tween.kill()
					var live_target = Global.get_menu_music_linear_volume(temp_settings["master_vol"], val)
					if live_target <= 0.01:
						Global.bg_music_player.volume_db = -80.0
					else:
						Global.bg_music_player.volume_db = linear_to_db(live_target)
						if not Global.bg_music_player.playing and not Global.is_on_match_pitch():
							Global.bg_music_player.play()
			if id == "sfx":
				var live_sfx = Global.get_sfx_linear_volume(temp_settings["master_vol"], val)
				if is_instance_valid(Global.click_player):
					if live_sfx <= 0.01:
						Global.click_player.volume_db = -80.0
					else:
						Global.click_player.volume_db = linear_to_db(clamp(live_sfx, 0.0001, 1.0))
						var now_ms = Time.get_ticks_msec()
						var prev_ms = int(slider.get_meta("last_sfx_ms", 0))
						if (now_ms - prev_ms) >= 140:
							slider.set_meta("last_sfx_ms", now_ms)
							Global.click_player.pitch_scale = randf_range(0.96, 1.04)
							Global.click_player.play()
	)
	
	apply_modern_slider(slider)
	grid.add_child(slider)

func add_magnetic_slider_to_vbox(parent: Control, id: String, lang_key: String, default_val: float):
	var cont = VBoxContainer.new()
	cont.alignment = BoxContainer.ALIGNMENT_CENTER
	parent.add_child(cont)
	
	var lbl = create_label_node(lang_key, white, 30)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cont.add_child(lbl)
	
	var vst = VBoxContainer.new()
	vst.alignment = BoxContainer.ALIGNMENT_CENTER
	cont.add_child(vst)
	
	var slider = HSlider.new()
	slider.custom_minimum_size = Vector2(280, 40)
	apply_modern_slider(slider)
	slider.min_value = 0
	slider.max_value = 2
	slider.step = 1
	var def_step = 1
	if default_val < 0.9: def_step = 0
	elif default_val > 1.1: def_step = 2
	slider.value = def_step
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.value_changed.connect(func(val):
		if val == 0: temp_settings["match_duration"] = 0
		elif val == 1: temp_settings["match_duration"] = 1
		elif val == 2: temp_settings["match_duration"] = 2
	)
	vst.add_child(slider)
	
	var lbl_box = HBoxContainer.new()
	var l_kisa = create_label_node("DUR_SHORT", white, 24); l_kisa.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l_norm = create_label_node("DUR_NORMAL", white, 24); l_norm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER; l_norm.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var l_uzun = create_label_node("DUR_LONG", white, 24); l_uzun.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT; l_uzun.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	lbl_box.add_child(l_kisa); lbl_box.add_child(l_norm); lbl_box.add_child(l_uzun)
	vst.add_child(lbl_box)

func apply_modern_slider(slider: HSlider):
	var track_h = 4
	var slider_sb = StyleBoxFlat.new()
	slider_sb.bg_color = active_theme.bg_bottom.darkened(0.35)
	slider_sb.corner_radius_top_left = 6; slider_sb.corner_radius_top_right = 6
	slider_sb.corner_radius_bottom_left = 6; slider_sb.corner_radius_bottom_right = 6
	slider_sb.expand_margin_top = track_h; slider_sb.expand_margin_bottom = track_h
	slider_sb.border_width_left = 1; slider_sb.border_width_right = 1
	slider_sb.border_width_top = 1; slider_sb.border_width_bottom = 1
	slider_sb.border_color = Color8(255, 255, 255, 40)

	var grabber_sb = StyleBoxFlat.new()
	grabber_sb.bg_color = active_theme.accent
	grabber_sb.corner_radius_top_left = 6; grabber_sb.corner_radius_bottom_left = 6
	grabber_sb.corner_radius_top_right = 6; grabber_sb.corner_radius_bottom_right = 6
	grabber_sb.expand_margin_top = track_h; grabber_sb.expand_margin_bottom = track_h

	slider.add_theme_stylebox_override("slider", slider_sb)
	slider.add_theme_stylebox_override("grabber_area", grabber_sb)
	slider.add_theme_stylebox_override("grabber_area_highlight", grabber_sb)
	
	# High-DPI tactile grabber disc (34x34) with outer ring, anti-aliased edge, and accent dot
	var s = 34
	var img = Image.create(s, s, false, Image.FORMAT_RGBA8)
	var img_hl = Image.create(s, s, false, Image.FORMAT_RGBA8)
	img.fill(Color.TRANSPARENT)
	img_hl.fill(Color.TRANSPARENT)
	var c = Vector2(s / 2.0, s / 2.0)
	var r_outer = 15.0
	var r_border = 13.0
	var r_inner = 5.0
	
	for x in range(s):
		for y in range(s):
			var dist = Vector2(x + 0.5, y + 0.5).distance_to(c)
			if dist <= r_outer:
				var alpha = clamp(r_outer - dist + 0.5, 0.0, 1.0)
				# Normal state
				var col = Color.WHITE
				if dist <= r_inner:
					col = active_theme.accent
				elif dist > r_border:
					col = active_theme.accent.lightened(0.2)
				else:
					col = Color8(240, 245, 250)
				col.a = alpha
				img.set_pixel(x, y, col)
				
				# Highlight state
				var col_hl = Color.WHITE
				if dist <= r_inner:
					col_hl = Color.WHITE
				elif dist > r_border:
					col_hl = Color8(255, 255, 255)
				else:
					col_hl = active_theme.accent.lightened(0.1)
				col_hl.a = alpha
				img_hl.set_pixel(x, y, col_hl)
				
	var tex = ImageTexture.create_from_image(img)
	var tex_hl = ImageTexture.create_from_image(img_hl)
	slider.add_theme_icon_override("grabber", tex)
	slider.add_theme_icon_override("grabber_highlight", tex_hl)

func add_dropdown_to_grid(grid: GridContainer, id: String, lang_key: String, options: Array, default_val: String):
	var lbl = create_label_node(lang_key, white, 30)
	lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	grid.add_child(lbl)
	
	var drop = OptionButton.new()
	drop.add_theme_font_override("font", custom_font)
	drop.add_theme_font_size_override("font_size", 28)
	drop.custom_minimum_size = Vector2(240, 50) # TELEFONA UYGUN KÜÇÜLTÜLDÜ
	var default_idx = 0
	for i in range(options.size()):
		drop.add_item(options[i])
		if options[i] == default_val: default_idx = i
	drop.selected = default_idx
	drop.item_selected.connect(func(idx):
		if id == "THEME":
			Global.current_theme = drop.get_item_text(idx)
			update_theme_visuals()
			settings_overlay.queue_free()
			setup_settings_overlay()
	)
	grid.add_child(drop)
	style_popup_menu(drop.get_popup())

func _draw_bg_watermark_pattern(canvas: Control):
	var vp = canvas.size
	if vp.x < 10.0 or vp.y < 10.0:
		vp = get_viewport_rect().size
	var accent_col: Color = active_theme.get("accent", Color.WHITE) if not active_theme.is_empty() else Color.WHITE
	var base_col: Color = Color.WHITE.lerp(accent_col, 0.25)
	var line_col = Color(base_col.r, base_col.g, base_col.b, 0.06)
	var faint_col = Color(base_col.r, base_col.g, base_col.b, 0.042)
	var motif_col = Color(base_col.r, base_col.g, base_col.b, 0.072)
	var accent_watermark = Color(accent_col.r, accent_col.g, accent_col.b, 0.065)

	# 1. Subtle stadium pitch geometry across full viewport
	var margin_x = vp.x * 0.05
	var margin_y = vp.y * 0.06
	var pitch_rect = Rect2(Vector2(margin_x, margin_y), Vector2(vp.x - margin_x * 2.0, vp.y - margin_y * 2.0))
	canvas.draw_rect(pitch_rect, faint_col, false, 2.0)

	# Halfway line, center circle & center spot
	var mid_y = vp.y * 0.50
	var center_pt = Vector2(vp.x * 0.50, mid_y)
	canvas.draw_line(Vector2(pitch_rect.position.x, mid_y), Vector2(pitch_rect.end.x, mid_y), line_col, 2.0)
	canvas.draw_arc(center_pt, min(vp.x, vp.y) * 0.21, 0.0, TAU, 64, line_col, 2.2, true)
	canvas.draw_arc(center_pt, min(vp.x, vp.y) * 0.24, 0.0, TAU, 64, faint_col, 1.2, true)
	canvas.draw_circle(center_pt, 5.0, line_col)

	# Top & bottom penalty boxes and penalty arcs
	var pen_w = pitch_rect.size.x * 0.56
	var pen_h = pitch_rect.size.y * 0.14
	var goal_w = pitch_rect.size.x * 0.28
	var goal_h = pitch_rect.size.y * 0.055
	canvas.draw_rect(Rect2(center_pt.x - pen_w * 0.5, pitch_rect.position.y, pen_w, pen_h), line_col, false, 1.8)
	canvas.draw_rect(Rect2(center_pt.x - goal_w * 0.5, pitch_rect.position.y, goal_w, goal_h), faint_col, false, 1.5)
	canvas.draw_arc(Vector2(center_pt.x, pitch_rect.position.y + pen_h), pen_w * 0.22, 0.15 * PI, 0.85 * PI, 32, line_col, 1.8, true)

	canvas.draw_rect(Rect2(center_pt.x - pen_w * 0.5, pitch_rect.end.y - pen_h, pen_w, pen_h), line_col, false, 1.8)
	canvas.draw_rect(Rect2(center_pt.x - goal_w * 0.5, pitch_rect.end.y - goal_h, goal_w, goal_h), faint_col, false, 1.5)
	canvas.draw_arc(Vector2(center_pt.x, pitch_rect.end.y - pen_h), pen_w * 0.22, 1.15 * PI, 1.85 * PI, 32, line_col, 1.8, true)

	# Corner arcs
	var c_rad = 28.0
	canvas.draw_arc(pitch_rect.position, c_rad, 0.0, 0.5 * PI, 16, line_col, 1.8, true)
	canvas.draw_arc(Vector2(pitch_rect.end.x, pitch_rect.position.y), c_rad, 0.5 * PI, PI, 16, line_col, 1.8, true)
	canvas.draw_arc(Vector2(pitch_rect.position.x, pitch_rect.end.y), c_rad, 1.5 * PI, TAU, 16, line_col, 1.8, true)
	canvas.draw_arc(pitch_rect.end, c_rad, PI, 1.5 * PI, 16, line_col, 1.8, true)

	# Helper lambdas for vector football/tactical motifs
	var draw_soccer_ball_motif = func(pos: Vector2, r: float, col: Color):
		canvas.draw_arc(pos, r, 0.0, TAU, 36, col, 2.0, true)
		var pent_pts = PackedVector2Array()
		var inner_r = r * 0.36
		for i in range(5):
			var a = -PI * 0.5 + i * TAU / 5.0
			pent_pts.append(pos + Vector2(cos(a), sin(a)) * inner_r)
		pent_pts.append(pent_pts[0])
		canvas.draw_polyline(pent_pts, col, 1.6, true)
		for i in range(5):
			var a = -PI * 0.5 + i * TAU / 5.0
			var p_in = pos + Vector2(cos(a), sin(a)) * inner_r
			var p_out = pos + Vector2(cos(a), sin(a)) * (r * 0.86)
			canvas.draw_line(p_in, p_out, col, 1.5, true)
			var a_left = a - 0.32
			var a_right = a + 0.32
			canvas.draw_line(p_out, pos + Vector2(cos(a_left), sin(a_left)) * r, col, 1.4, true)
			canvas.draw_line(p_out, pos + Vector2(cos(a_right), sin(a_right)) * r, col, 1.4, true)

	var draw_trophy_motif = func(pos: Vector2, s: float, col: Color):
		# Cup bowl
		canvas.draw_arc(pos + Vector2(0, -s * 0.2), s * 0.45, 0.0, PI, 24, col, 2.0, true)
		canvas.draw_line(pos + Vector2(-s * 0.45, -s * 0.2), pos + Vector2(s * 0.45, -s * 0.2), col, 2.0, true)
		# Handles
		canvas.draw_arc(pos + Vector2(-s * 0.45, -s * 0.02), s * 0.18, 0.5 * PI, 1.5 * PI, 14, col, 1.6, true)
		canvas.draw_arc(pos + Vector2(s * 0.45, -s * 0.02), s * 0.18, -0.5 * PI, 0.5 * PI, 14, col, 1.6, true)
		# Stem & pedestal base
		canvas.draw_line(pos + Vector2(0, s * 0.25), pos + Vector2(0, s * 0.55), col, 2.2, true)
		canvas.draw_rect(Rect2(pos.x - s * 0.34, pos.y + s * 0.55, s * 0.68, s * 0.16), col, false, 1.8)

	var draw_shield_motif = func(pos: Vector2, s: float, col: Color):
		var pts = PackedVector2Array([
			pos + Vector2(0, -s * 0.62),
			pos + Vector2(s * 0.52, -s * 0.42),
			pos + Vector2(s * 0.44, s * 0.14),
			pos + Vector2(0, s * 0.64),
			pos + Vector2(-s * 0.44, s * 0.14),
			pos + Vector2(-s * 0.52, -s * 0.42),
			pos + Vector2(0, -s * 0.62)
		])
		canvas.draw_polyline(pts, col, 2.0, true)
		canvas.draw_line(pos + Vector2(-s * 0.34, -s * 0.25), pos + Vector2(s * 0.32, s * 0.24), col, 1.6, true)

	var draw_star_motif = func(pos: Vector2, r: float, col: Color):
		var pts = PackedVector2Array()
		for i in range(10):
			var rad = r if i % 2 == 0 else r * 0.42
			var a = -PI * 0.5 + i * PI / 5.0
			pts.append(pos + Vector2(cos(a), sin(a)) * rad)
		pts.append(pts[0])
		canvas.draw_polyline(pts, col, 1.6, true)

	var draw_hex_cluster = func(pos: Vector2, r: float, col: Color):
		var offsets = [Vector2.ZERO, Vector2(r * 1.75, 0), Vector2(r * 0.875, r * 1.52)]
		for off in offsets:
			var c = pos + off
			var h_pts = PackedVector2Array()
			for i in range(6):
				var a = i * TAU / 6.0
				h_pts.append(c + Vector2(cos(a), sin(a)) * r)
			h_pts.append(h_pts[0])
			canvas.draw_polyline(h_pts, col, 1.5, true)

	var draw_tactical_play = func(start_p: Vector2, end_p: Vector2, ctrl_offset: Vector2, col: Color):
		# Draw tactical X at start and O near end
		var x_sz = 9.0
		canvas.draw_line(start_p + Vector2(-x_sz, -x_sz), start_p + Vector2(x_sz, x_sz), col, 2.0, true)
		canvas.draw_line(start_p + Vector2(x_sz, -x_sz), start_p + Vector2(-x_sz, x_sz), col, 2.0, true)
		canvas.draw_arc(end_p + Vector2(0, -18), 10.0, 0.0, TAU, 20, col, 2.0, true)
		# Dashed quadratic bezier curve
		var mid_p = (start_p + end_p) * 0.5 + ctrl_offset
		var steps = 14
		for i in range(0, steps, 2):
			var t0 = float(i) / float(steps)
			var t1 = float(i + 1) / float(steps)
			var p0 = start_p.lerp(mid_p, t0).lerp(mid_p.lerp(end_p, t0), t0)
			var p1 = start_p.lerp(mid_p, t1).lerp(mid_p.lerp(end_p, t1), t1)
			canvas.draw_line(p0, p1, col, 1.8, true)
		# Arrowhead at end_p
		var dir = (end_p - mid_p).normalized()
		var ortho = Vector2(-dir.y, dir.x)
		canvas.draw_line(end_p, end_p - dir * 13.0 + ortho * 7.0, col, 2.0, true)
		canvas.draw_line(end_p, end_p - dir * 13.0 - ortho * 7.0, col, 2.0, true)

	# 2. Scattered football, trophy, shield, hex & tactical motifs across all vertical bands
	draw_soccer_ball_motif.call(Vector2(vp.x * 0.14, vp.y * 0.13), 34.0, motif_col)
	draw_trophy_motif.call(Vector2(vp.x * 0.86, vp.y * 0.14), 38.0, motif_col)
	draw_hex_cluster.call(Vector2(vp.x * 0.08, vp.y * 0.28), 18.0, accent_watermark)
	draw_shield_motif.call(Vector2(vp.x * 0.90, vp.y * 0.31), 36.0, motif_col)

	draw_tactical_play.call(Vector2(vp.x * 0.16, vp.y * 0.23), Vector2(vp.x * 0.34, vp.y * 0.16), Vector2(-18, -28), accent_watermark)
	draw_tactical_play.call(Vector2(vp.x * 0.84, vp.y * 0.44), Vector2(vp.x * 0.68, vp.y * 0.36), Vector2(22, -24), motif_col)

	draw_soccer_ball_motif.call(Vector2(vp.x * 0.88, vp.y * 0.56), 38.0, motif_col)
	draw_shield_motif.call(Vector2(vp.x * 0.11, vp.y * 0.58), 36.0, motif_col)
	draw_hex_cluster.call(Vector2(vp.x * 0.83, vp.y * 0.70), 18.0, accent_watermark)
	draw_trophy_motif.call(Vector2(vp.x * 0.14, vp.y * 0.75), 36.0, motif_col)

	draw_tactical_play.call(Vector2(vp.x * 0.18, vp.y * 0.68), Vector2(vp.x * 0.36, vp.y * 0.76), Vector2(20, -26), motif_col)
	draw_tactical_play.call(Vector2(vp.x * 0.82, vp.y * 0.84), Vector2(vp.x * 0.62, vp.y * 0.78), Vector2(-18, 24), accent_watermark)

	draw_soccer_ball_motif.call(Vector2(vp.x * 0.24, vp.y * 0.89), 30.0, motif_col)
	draw_shield_motif.call(Vector2(vp.x * 0.78, vp.y * 0.90), 32.0, motif_col)

	# Accent stars scattered symmetrically
	var star_positions = [
		Vector2(vp.x * 0.50, vp.y * 0.11),
		Vector2(vp.x * 0.26, vp.y * 0.38),
		Vector2(vp.x * 0.74, vp.y * 0.26),
		Vector2(vp.x * 0.22, vp.y * 0.50),
		Vector2(vp.x * 0.78, vp.y * 0.50),
		Vector2(vp.x * 0.30, vp.y * 0.64),
		Vector2(vp.x * 0.70, vp.y * 0.66),
		Vector2(vp.x * 0.50, vp.y * 0.88)
	]
	for sp in star_positions:
		draw_star_motif.call(sp, 11.0, accent_watermark)

func draw_ball_preview(ctrl: Control, is_home: bool = true, team_name_override: String = ""):
	var team_name = team_name_override if team_name_override != "" else (Global.home_team_name if is_home else Global.away_team_name)
	var team_data = Global.TEAMS.get(team_name)

	var ctrl_size = ctrl.size if ctrl.size.x > 1.0 else ctrl.custom_minimum_size
	var center = ctrl_size / 2.0
	# The same renderer used during a match is used here, scaled to the compact card.
	var radius = min(54.0, max(28.0, min(ctrl_size.x, ctrl_size.y) * 0.40))

	# Soft contact shadow grounds the sphere inside the card.
	ctrl.draw_set_transform(center + Vector2(0, radius * 0.94), 0.0, Vector2(1.0, 0.30))
	ctrl.draw_circle(Vector2.ZERO, radius * 0.94, Color(0, 0, 0, 0.32))
	ctrl.draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)

	if not team_data:
		# Draw a placeholder ball (empty state)
		ctrl.draw_circle(center, radius, Color(1, 1, 1, 0.08))
		ctrl.draw_arc(center, radius, 0, TAU, 64, Color(1, 1, 1, 0.22), 1.4, true)
		return

	var colors = team_data["colors"]
	var short_name = team_data.get("short", "")
	var is_national = team_data.get("type", "") == "national"
	var badge_tex = Global.get_team_badge_texture(team_name)
	var is_flag_ball = is_national and badge_tex != null

	if is_flag_ball:
		# Circular flag completely covering the inside of the ball
		ctrl.draw_circle(center, radius + 2.0, Color(0, 0, 0, 0.30))
		var flag_rect = Rect2(center - Vector2(radius, radius), Vector2(radius * 2.0, radius * 2.0))
		ctrl.draw_texture_rect(badge_tex, flag_rect, false)
	else:
		# Dark base ring separates the sphere from the card surface
		ctrl.draw_circle(center, radius + 1.5, Color(0, 0, 0, 0.45))
		ctrl.draw_circle(center, radius, colors[0])

		# Smooth polygon stripes matching ball.gd
		var stripe_w = (radius * 2.0) / 6.0
		var c1 = colors[1]
		for s_idx in [1, 3, 5]:
			var x_start = -radius + s_idx * stripe_w
			var x_end = -radius + (s_idx + 1) * stripe_w
			var pts = PackedVector2Array()
			var step = 2.0
			var x = x_start
			while x <= x_end:
				var y = -sqrt(max(0.0, radius * radius - x * x))
				pts.append(center + Vector2(x, y))
				x += step
			var y_end_top = -sqrt(max(0.0, radius * radius - x_end * x_end))
			pts.append(center + Vector2(x_end, y_end_top))
			x = x_end
			while x >= x_start:
				var y = sqrt(max(0.0, radius * radius - x * x))
				pts.append(center + Vector2(x, y))
				x -= step
			var y_start_bot = sqrt(max(0.0, radius * radius - x_start * x_start))
			pts.append(center + Vector2(x_start, y_start_bot))
			ctrl.draw_colored_polygon(pts, c1)

	var skin_id = Global.equipped_ball_skin
	Global.draw_ball_skin(ctrl, center, radius, skin_id)

	# Curved shading inside the rim keeps the ball reading as a sphere.
	ctrl.draw_arc(center, radius * 0.86, 0.18 * PI, 0.82 * PI, 40, Color(0, 0, 0, 0.16), radius * 0.18, true)
	ctrl.draw_arc(center, radius * 0.80, -0.82 * PI, -0.30 * PI, 24, Color(1, 1, 1, 0.18), radius * 0.13, true)

	if not is_flag_ball:
		# Render team crest/badge at the exact same proportional scale as ball.gd (82/56.5 = 1.45, 80/56.5 = 1.42)
		# without any small white disc trapping the logo.
		var logo_tex = Global.get_team_logo(team_name)
		if badge_tex != null:
			var crest_rect = Global.get_centered_badge_rect(badge_tex, center, radius * 1.45, team_name)
			var shadow_rect = Rect2(crest_rect.position + Vector2(0, radius * 0.04), crest_rect.size)
			ctrl.draw_texture_rect(badge_tex, shadow_rect, false, Color(0, 0, 0, 0.28))
			ctrl.draw_texture_rect(badge_tex, crest_rect, false)
		elif logo_tex != null:
			var crest_rect = Global.get_centered_badge_rect(logo_tex, center, radius * 1.42, team_name)
			var shadow_rect = Rect2(crest_rect.position + Vector2(0, radius * 0.04), crest_rect.size)
			ctrl.draw_texture_rect(logo_tex, shadow_rect, false, Color(0, 0, 0, 0.28))
			ctrl.draw_texture_rect(logo_tex, crest_rect, false)

	# Fine rim pass over everything for a crisp edge
	if skin_id != "default" and skin_id != "":
		ctrl.draw_arc(center, radius - 0.8, 0, TAU, 64, Color(0, 0, 0, 0.38), 1.3, true)
	ctrl.draw_arc(center, radius - 1.9, -0.80 * PI, -0.20 * PI, 24, Color(1, 1, 1, 0.28), 1.0, true)

	# Draw favorite team crown cosmetic on top of ball preview
	if team_name == Global.favorite_team and Global.equipped_hat != "none":
		var h_tex = Global.get_hat_texture(Global.equipped_hat)
		if h_tex:
			var h_cfg = Global.get_hat_config(Global.equipped_hat)
			var hw = radius * float(h_cfg.get("menu_w_scale", 1.08))
			var hh = radius * float(h_cfg.get("menu_h_scale", 0.75))
			var y_overlap = radius * float(h_cfg.get("menu_y_overlap", 0.26))
			if not h_cfg.has("menu_w_scale"):
				if Global.equipped_hat == "viking_helmet":
					hw = radius * 1.55
					hh = radius * 1.02
					y_overlap = radius * 0.34
				elif Global.equipped_hat == "player_mask":
					hw = radius * 1.10
					hh = radius * 0.78
					y_overlap = radius * 0.44
			var hr = Rect2(center.x - hw / 2.0, center.y - radius - hh + y_overlap, hw, hh)
			ctrl.draw_texture_rect(h_tex, hr, false)

func _get_hat_texture(hat_path: String) -> Texture2D:
	if _hat_tex_cache.has(hat_path):
		return _hat_tex_cache[hat_path]
	var tex: Texture2D = null
	if ResourceLoader.exists(hat_path):
		var loaded = load(hat_path)
		if loaded is Texture2D:
			tex = loaded
	_hat_tex_cache[hat_path] = tex
	return tex

func get_badge_texture(team_or_short: String) -> Texture2D:
	if Global.TEAMS.has(team_or_short):
		return Global.get_team_badge_texture(team_or_short)
	return null

func add_centered_toggle_to_vbox(parent: Control, id: String, lang_key: String, default_val: bool):
	var cont = VBoxContainer.new()
	cont.alignment = BoxContainer.ALIGNMENT_CENTER
	cont.add_theme_constant_override("separation", 10)
	parent.add_child(cont)
	
	var lbl = create_label_node(lang_key, white, 30)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cont.add_child(lbl)
	
	var btn = Button.new()
	btn.custom_minimum_size = Vector2(200, 60)
	btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	btn.add_theme_font_override("font", custom_font)
	btn.add_theme_font_size_override("font_size", 30)
	
	var update_btn = func(st: bool):
		var sb = StyleBoxFlat.new()
		sb.corner_radius_top_left = 15; sb.corner_radius_top_right = 15
		sb.corner_radius_bottom_left = 15; sb.corner_radius_bottom_right = 15
		sb.content_margin_top = 10; sb.content_margin_bottom = 10
		if st:
			sb.bg_color = active_theme.accent
			btn.text = LANG[Global.current_lang]["ON"]
			btn.add_theme_color_override("font_color", Color.WHITE)
		else:
			sb.bg_color = Color8(40, 45, 55, 230)
			btn.text = LANG[Global.current_lang]["OFF"]
			btn.add_theme_color_override("font_color", Color.WHITE)
		btn.add_theme_stylebox_override("normal", sb)
		btn.add_theme_stylebox_override("hover", sb)
		btn.add_theme_stylebox_override("pressed", sb)
		
		# Trigger side-effects if needed
		if id == "SHAKE": temp_settings["shake_enabled"] = st
		elif id == "VIBRATION": temp_settings["vibration_enabled"] = st
		elif id == "NOTIFICATIONS": temp_settings["notifications_enabled"] = st
		elif id == "ANALYTICS": temp_settings["analytics_enabled"] = st
	
	# Initial state
	update_btn.call(default_val)
	
	btn.pressed.connect(func():
		var is_on = false
		if id == "SHAKE": is_on = not temp_settings["shake_enabled"]
		elif id == "VIBRATION": is_on = not temp_settings.get("vibration_enabled", true)
		elif id == "NOTIFICATIONS": is_on = not temp_settings.get("notifications_enabled", true)
		elif id == "ANALYTICS": is_on = not temp_settings.get("analytics_enabled", true)
		update_btn.call(is_on)
		Global.play_click()
	)
	
	cont.add_child(btn)

func _style_matchup_block():
	if not is_instance_valid(team_matchup_panel):
		return
	var accent = active_theme.accent
	var panel_style = StyleBoxFlat.new()
	panel_style.bg_color = active_theme.bg_bottom.darkened(0.30)
	panel_style.bg_color.a = 0.98
	panel_style.corner_radius_top_left = 22; panel_style.corner_radius_top_right = 22
	panel_style.corner_radius_bottom_left = 22; panel_style.corner_radius_bottom_right = 22
	panel_style.border_width_left = 1; panel_style.border_width_right = 1
	panel_style.border_width_top = 2; panel_style.border_width_bottom = 4
	panel_style.border_color = accent.darkened(0.12)
	panel_style.shadow_color = Color8(0, 0, 0, 135)
	panel_style.shadow_size = 14
	panel_style.shadow_offset = Vector2(0, 5)
	panel_style.content_margin_left = 10; panel_style.content_margin_right = 10
	panel_style.content_margin_top = 9; panel_style.content_margin_bottom = 9
	team_matchup_panel.add_theme_stylebox_override("panel", panel_style)
	for card in [home_team_card, away_team_card]:
		if is_instance_valid(card):
			var card_style = StyleBoxFlat.new()
			card_style.bg_color = active_theme.bg_bottom.lightened(0.06)
			card_style.bg_color.a = 0.88
			card_style.corner_radius_top_left = 16; card_style.corner_radius_top_right = 16
			card_style.corner_radius_bottom_left = 16; card_style.corner_radius_bottom_right = 16
			card_style.border_width_left = 2; card_style.border_width_right = 2
			card_style.border_width_top = 1; card_style.border_width_bottom = 1
			card_style.border_color = accent.lightened(0.05)
			card_style.border_color.a = 0.42
			card_style.shadow_color = accent.darkened(0.55)
			card_style.shadow_color.a = 0.16
			card_style.shadow_size = 8
			card_style.shadow_offset = Vector2(0, 2)
			card_style.content_margin_left = 10; card_style.content_margin_right = 10
			card_style.content_margin_top = 4; card_style.content_margin_bottom = 4
			card.add_theme_stylebox_override("panel", card_style)
	if is_instance_valid(versus_badge):
		var versus_style = StyleBoxFlat.new()
		versus_style.bg_color = accent.darkened(0.32)
		versus_style.bg_color.a = 0.96
		versus_style.corner_radius_top_left = 27; versus_style.corner_radius_top_right = 27
		versus_style.corner_radius_bottom_left = 27; versus_style.corner_radius_bottom_right = 27
		versus_style.border_width_left = 2; versus_style.border_width_right = 2
		versus_style.border_width_top = 2; versus_style.border_width_bottom = 3
		versus_style.border_color = accent.lightened(0.28)
		versus_style.shadow_color = accent.darkened(0.20)
		versus_style.shadow_color.a = 0.38
		versus_style.shadow_size = 10
		var versus_hover = versus_style.duplicate()
		versus_hover.bg_color = accent.darkened(0.18)
		versus_hover.border_color = accent.lightened(0.45)
		var versus_pressed = versus_style.duplicate()
		versus_pressed.bg_color = accent.darkened(0.42)
		versus_pressed.border_width_bottom = 1
		versus_badge.add_theme_stylebox_override("normal", versus_style)
		versus_badge.add_theme_stylebox_override("hover", versus_hover)
		versus_badge.add_theme_stylebox_override("pressed", versus_pressed)
		versus_badge.add_theme_stylebox_override("focus", versus_style)
		if versus_badge.get_child_count() > 0:
			var vs_vbox = versus_badge.get_child(0)
			if vs_vbox.get_child_count() > 0 and vs_vbox.get_child(0) is Label:
				(vs_vbox.get_child(0) as Label).add_theme_color_override("font_color", Color.WHITE)

func _on_swap_teams_pressed():
	Global.play_click()
	var tmp_team = Global.home_team_name
	Global.home_team_name = Global.away_team_name
	Global.away_team_name = tmp_team
	var tmp_sel = home_selected
	home_selected = away_selected
	away_selected = tmp_sel
	Global.home_selected = home_selected
	Global.away_selected = away_selected

	var tmp_lg = Global.last_selected_league_home
	Global.last_selected_league_home = Global.last_selected_league_away
	Global.last_selected_league_away = tmp_lg
	if is_instance_valid(league_dropdown_home) and is_instance_valid(league_dropdown_away):
		if Global.last_selected_league_home >= 0 and Global.last_selected_league_home < league_dropdown_home.item_count:
			league_dropdown_home.select(Global.last_selected_league_home)
		if Global.last_selected_league_away >= 0 and Global.last_selected_league_away < league_dropdown_away.item_count:
			league_dropdown_away.select(Global.last_selected_league_away)

	if is_instance_valid(search_bar_home) and is_instance_valid(search_bar_away):
		var tmp_txt = search_bar_home.text
		search_bar_home.text = search_bar_away.text
		search_bar_away.text = tmp_txt

	Global.save_progression()
	populate_teams()
	call_deferred("_scroll_team_lists_to_selected", true, true, true)

	if is_instance_valid(versus_badge):
		versus_badge.pivot_offset = versus_badge.size * 0.5
		var tw = create_tween()
		tw.tween_property(versus_badge, "scale", Vector2(0.88, 0.88), 0.06)
		tw.tween_property(versus_badge, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

func populate_teams():
	if not home_list or not away_list: return
	
	for child in home_list.get_children(): 
		home_list.remove_child(child); child.queue_free()
	for child in away_list.get_children(): 
		away_list.remove_child(child); child.queue_free()
	
	var shared_btn_style = StyleBoxFlat.new()
	shared_btn_style.bg_color = active_theme.bg_bottom
	shared_btn_style.border_width_bottom = 3
	shared_btn_style.border_color = active_theme.accent.darkened(0.5)
	shared_btn_style.corner_radius_top_left = 12; shared_btn_style.corner_radius_top_right = 12
	shared_btn_style.corner_radius_bottom_left = 12; shared_btn_style.corner_radius_bottom_right = 12

	var txt_filter_home = search_bar_home.text.strip_edges().to_lower() if search_bar_home else ""
	var txt_filter_away = search_bar_away.text.strip_edges().to_lower() if search_bar_away else ""
	var lg_filter_h = "TURKEY"
	if league_dropdown_home and league_dropdown_home.item_count > 0:
		var meta = league_dropdown_home.get_item_metadata(league_dropdown_home.selected)
		lg_filter_h = meta if meta != null else league_dropdown_home.get_item_text(league_dropdown_home.selected)
	var lg_filter_a = "TURKEY"
	if league_dropdown_away and league_dropdown_away.item_count > 0:
		var meta = league_dropdown_away.get_item_metadata(league_dropdown_away.selected)
		lg_filter_a = meta if meta != null else league_dropdown_away.get_item_text(league_dropdown_away.selected)
	
	var create_team_btn = func(team: String, is_home_col: bool) -> Button:
		var btn = Button.new()
		btn.set_meta("team_key", team)
		btn.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.custom_minimum_size = Vector2(320, 52 if is_tablet else 64)
		
		var is_active = (team == Global.home_team_name) if is_home_col else (team == Global.away_team_name)
		var btn_style = shared_btn_style
		if is_active:
			btn_style = shared_btn_style.duplicate()
			btn_style.bg_color = active_theme.bg_bottom.lightened(0.06)
			btn_style.border_color = active_theme.accent
			btn_style.border_width_left = 2
			btn_style.border_width_right = 2
			btn_style.border_width_top = 2
			btn_style.border_width_bottom = 4
			btn_style.shadow_color = active_theme.accent.darkened(0.4)
			btn_style.shadow_color.a = 0.35
			btn_style.shadow_size = 6
		
		var btn_hover = btn_style.duplicate()
		btn_hover.bg_color = btn_style.bg_color.lightened(0.05)
		
		var btn_pressed = btn_style.duplicate()
		btn_pressed.border_width_bottom = 0
		btn_pressed.content_margin_top = 3

		btn.add_theme_stylebox_override("normal", btn_style)
		btn.add_theme_stylebox_override("hover", btn_hover)
		btn.add_theme_stylebox_override("pressed", btn_pressed)
		btn.add_theme_stylebox_override("focus", btn_style)
		
		# HBox to align label and star
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_PASS
		btn.add_child(hbox)
		
		var lbl = Label.new()
		lbl.text = Global.get_team_display_name(team)
		lbl.add_theme_font_override("font", custom_font)
		lbl.add_theme_font_size_override("font_size", 24 if is_tablet else 28)
		
		if is_active:
			lbl.add_theme_color_override("font_color", active_theme.accent)
		elif team == Global.favorite_team:
			lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
		else:
			lbl.add_theme_color_override("font_color", Color.WHITE)
		hbox.add_child(lbl)
			
		btn.pressed.connect(func():
			if is_home_col:
				if team == Global.away_team_name:
					Global.play_ui_error()
					_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("SAME_TEAM_WARN", "Aynı iki takım karşı karşıya getirilemez!"))
					return
				Global.play_click()
				Global.home_team_name = team
				home_selected = true
				Global.home_selected = true
			else:
				if team == Global.home_team_name:
					Global.play_ui_error()
					_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("SAME_TEAM_WARN", "Aynı iki takım karşı karşıya getirilemez!"))
					return
				Global.play_click()
				Global.away_team_name = team
				away_selected = true
				Global.away_selected = true
			Global.save_progression()
			populate_teams()
		)
		return btn
	
	for team in TEAM_NAMES:
		var team_league = Global.TEAMS[team].get("league", "WORLD")
		var disp_lower = Global.get_team_display_name(team).to_lower()
		var key_lower = team.to_lower()
		
		# Home column filtering: searching scans ALL teams globally regardless of selected league
		var match_h_search = (txt_filter_home == "" or txt_filter_home in key_lower or txt_filter_home in disp_lower)
		var match_h_league = (txt_filter_home != "" or lg_filter_h == "ALL" or lg_filter_h == "SELECT" or lg_filter_h == "All Teams" or team_league == lg_filter_h)
		if match_h_league and match_h_search:
			home_list.add_child(create_team_btn.call(team, true))
			
		# Away column filtering: searching scans ALL teams globally regardless of selected league
		var match_a_search = (txt_filter_away == "" or txt_filter_away in key_lower or txt_filter_away in disp_lower)
		var match_a_league = (txt_filter_away != "" or lg_filter_a == "ALL" or lg_filter_a == "SELECT" or lg_filter_a == "All Teams" or team_league == lg_filter_a)
		if match_a_league and match_a_search:
			away_list.add_child(create_team_btn.call(team, false))
			
	if is_instance_valid(home_lbl):
		for child in home_lbl.get_children():
			child.queue_free()
		
		var text_val = Global.TEAMS.get(Global.home_team_name, {}).get("short", Global.home_team_name)
			
		home_lbl.text = ""
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		home_lbl.add_child(hbox)
		
		var t_lbl = Label.new()
		t_lbl.text = text_val
		t_lbl.add_theme_font_override("font", custom_font)
		t_lbl.add_theme_font_size_override("font_size", 36)
		t_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		t_lbl.add_theme_constant_override("shadow_offset_y", 4)
		t_lbl.add_theme_constant_override("shadow_offset_x", 0)
		t_lbl.add_theme_constant_override("shadow_outline_size", 3)
		t_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 150))
		t_lbl.add_theme_constant_override("outline_size", 3)
		if Global.home_team_name == Global.favorite_team:
			t_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
		else:
			t_lbl.add_theme_color_override("font_color", Color.WHITE)
		hbox.add_child(t_lbl)
			
	if is_instance_valid(away_lbl):
		for child in away_lbl.get_children():
			child.queue_free()
		
		var text_val = Global.TEAMS.get(Global.away_team_name, {}).get("short", Global.away_team_name)
			
		away_lbl.text = ""
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		away_lbl.add_child(hbox)
		
		var t_lbl = Label.new()
		t_lbl.text = text_val
		t_lbl.add_theme_font_override("font", custom_font)
		t_lbl.add_theme_font_size_override("font_size", 36)
		t_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		t_lbl.add_theme_constant_override("shadow_offset_y", 4)
		t_lbl.add_theme_constant_override("shadow_offset_x", 0)
		t_lbl.add_theme_constant_override("shadow_outline_size", 3)
		t_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 150))
		t_lbl.add_theme_constant_override("outline_size", 3)
		if away_selected and Global.away_team_name == Global.favorite_team:
			t_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
		else:
			t_lbl.add_theme_color_override("font_color", Color.WHITE)
		hbox.add_child(t_lbl)
			
	_style_matchup_block()
	if home_preview: home_preview.queue_redraw()
	if away_preview: away_preview.queue_redraw()
	_update_fav_buttons()

func _set_favorite_team(is_home: bool):
	Global.play_click()
	var target_team = Global.home_team_name if is_home else Global.away_team_name
	
	if Global.favorite_team != "" and Global.favorite_team != target_team:
		show_fav_change_confirmation(target_team)
	else:
		_execute_favorite_team_change(target_team)

func show_fav_change_confirmation(target_team: String):
	# Dimmed background overlay
	var bg_overlay = ColorRect.new()
	bg_overlay.color = Color8(0, 0, 0, 180)
	bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg_overlay)
	
	var dlg = PanelContainer.new()
	var dlg_style = StyleBoxFlat.new()
	dlg_style.bg_color = active_theme.bg_bottom
	dlg_style.corner_radius_top_left = 20; dlg_style.corner_radius_top_right = 20
	dlg_style.corner_radius_bottom_left = 20; dlg_style.corner_radius_bottom_right = 20
	dlg_style.border_width_top = 3; dlg_style.border_width_bottom = 3
	dlg_style.border_width_left = 3; dlg_style.border_width_right = 3
	dlg_style.border_color = active_theme.accent
	dlg_style.shadow_color = Color8(0, 0, 0, 180)
	dlg_style.shadow_size = 30
	dlg_style.content_margin_left = 40; dlg_style.content_margin_right = 40
	dlg_style.content_margin_top = 35; dlg_style.content_margin_bottom = 35
	dlg.add_theme_stylebox_override("panel", dlg_style)
	dlg.custom_minimum_size = Vector2(600, 0)

	var dlg_center = CenterContainer.new()
	dlg_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg_center.add_child(dlg)
	bg_overlay.add_child(dlg_center)

	var dlg_vbox = VBoxContainer.new()
	dlg_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_vbox.add_theme_constant_override("separation", 25)
	dlg.add_child(dlg_vbox)

	var lang = Global.current_lang
	
	var dlg_title = Label.new()
	dlg_title.text = LANG[lang]["FAV_CONFIRM_TITLE"]
	dlg_title.add_theme_font_override("font", custom_font)
	dlg_title.add_theme_font_size_override("font_size", 44)
	dlg_title.add_theme_color_override("font_color", active_theme.accent)
	dlg_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_vbox.add_child(dlg_title)

	var dlg_desc = Label.new()
	dlg_desc.text = LANG[lang]["FAV_CONFIRM_DESC"] % Global.get_team_display_name(target_team)
	dlg_desc.add_theme_font_override("font", custom_font)
	dlg_desc.add_theme_font_size_override("font_size", 28)
	dlg_desc.add_theme_color_override("font_color", Color.WHITE)
	dlg_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	dlg_vbox.add_child(dlg_desc)

	var dlg_hbox = HBoxContainer.new()
	dlg_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_hbox.add_theme_constant_override("separation", 20)
	dlg_vbox.add_child(dlg_hbox)

	var cancel_btn = Button.new()
	cancel_btn.text = LANG[lang]["SHOP_CANCEL"]
	cancel_btn.add_theme_font_override("font", custom_font)
	cancel_btn.add_theme_font_size_override("font_size", 28)
	var cancel_style = StyleBoxFlat.new()
	cancel_style.bg_color = Color8(60, 60, 80, 220)
	cancel_style.corner_radius_top_left = 12; cancel_style.corner_radius_top_right = 12
	cancel_style.corner_radius_bottom_left = 12; cancel_style.corner_radius_bottom_right = 12
	cancel_btn.add_theme_stylebox_override("normal", cancel_style)
	cancel_btn.add_theme_stylebox_override("hover", cancel_style)
	cancel_btn.add_theme_stylebox_override("pressed", cancel_style)
	cancel_btn.add_theme_stylebox_override("focus", cancel_style)
	cancel_btn.custom_minimum_size = Vector2(200, 65)
	cancel_btn.pressed.connect(func():
		Global.play_click()
		bg_overlay.queue_free()
	)
	dlg_hbox.add_child(cancel_btn)

	var confirm_btn = Button.new()
	confirm_btn.text = LANG[lang]["CONFIRM_YES"]
	confirm_btn.add_theme_font_override("font", custom_font)
	confirm_btn.add_theme_font_size_override("font_size", 28)
	confirm_btn.add_theme_color_override("font_color", Color.WHITE)
	var confirm_style = StyleBoxFlat.new()
	confirm_style.bg_color = active_theme.accent
	confirm_style.corner_radius_top_left = 12; confirm_style.corner_radius_top_right = 12
	confirm_style.corner_radius_bottom_left = 12; confirm_style.corner_radius_bottom_right = 12
	confirm_btn.add_theme_stylebox_override("normal", confirm_style)
	confirm_btn.add_theme_stylebox_override("hover", confirm_style)
	confirm_btn.add_theme_stylebox_override("pressed", confirm_style)
	confirm_btn.add_theme_stylebox_override("focus", confirm_style)
	confirm_btn.custom_minimum_size = Vector2(200, 65)
	confirm_btn.pressed.connect(func():
		Global.play_click()
		_execute_favorite_team_change(target_team)
		bg_overlay.queue_free()
	)
	dlg_hbox.add_child(confirm_btn)

func _execute_favorite_team_change(target_team: String):
	Global.favorite_team = target_team
	Global.recalculate_favorite_team_goals()
	Global.save_progression()
	Global.refresh_matchday_notifications(false)
	_update_fav_buttons()
	populate_teams()
	_refresh_stats_tab()

func _refresh_stats_tab():
	if not is_instance_valid(tabs_hbox) or tabs_hbox.get_child_count() == 0: return
	var stats_node = tabs_hbox.get_child(0)
	if stats_node and not stats_node.name.ends_with("_Placeholder"):
		var sw = get_viewport_rect().size.x
		var sh = get_viewport_rect().size.y
		tabs_hbox.remove_child(stats_node)
		stats_node.queue_free()
		var new_stats = _build_stats_tab()
		new_stats.custom_minimum_size = Vector2(sw, sh)
		new_stats.size_flags_vertical = Control.SIZE_EXPAND_FILL
		tabs_hbox.add_child(new_stats)
		tabs_hbox.move_child(new_stats, 0)
		_connect_all_buttons(new_stats)

func _update_fav_buttons():
	if not is_instance_valid(fav_h_btn) or not is_instance_valid(fav_a_btn): return
	
	var lang = Global.current_lang
	
	var style_fav_btn = func(btn: Button, text_val: String, is_disabled: bool, is_gold: bool):
		for child in btn.get_children():
			child.queue_free()
		btn.text = ""
		btn.disabled = is_disabled
		btn.custom_minimum_size = Vector2(150, 48)
		btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		
		# Sleek rounded pill StyleBox
		var p_style = StyleBoxFlat.new()
		p_style.corner_radius_top_left = 24; p_style.corner_radius_top_right = 24
		p_style.corner_radius_bottom_left = 24; p_style.corner_radius_bottom_right = 24
		p_style.content_margin_left = 14; p_style.content_margin_right = 14
		p_style.content_margin_top = 4; p_style.content_margin_bottom = 4
		
		if is_gold:
			p_style.bg_color = active_theme.bg_bottom.darkened(0.18)
			p_style.border_width_left = 2; p_style.border_width_right = 2
			p_style.border_width_top = 2; p_style.border_width_bottom = 3
			p_style.border_color = active_theme.accent.lightened(0.35)
			p_style.shadow_color = active_theme.accent.darkened(0.1)
			p_style.shadow_color.a = 0.35
			p_style.shadow_size = 10
		else:
			p_style.bg_color = active_theme.bg_bottom.lightened(0.10)
			p_style.bg_color.a = 0.92
			p_style.border_width_left = 1; p_style.border_width_right = 1
			p_style.border_width_top = 1; p_style.border_width_bottom = 2
			p_style.border_color = active_theme.accent.darkened(0.05)
			p_style.border_color.a = 0.55
			p_style.shadow_color = Color8(0, 0, 0, 90)
			p_style.shadow_size = 6
			
		var p_hover = p_style.duplicate()
		if not is_gold:
			p_hover.bg_color = active_theme.bg_bottom.lightened(0.16)
			p_hover.border_color = active_theme.accent.lightened(0.15)
		
		var p_pressed = p_style.duplicate()
		p_pressed.border_width_bottom = 1
		p_pressed.content_margin_top = 6
		
		btn.add_theme_stylebox_override("normal", p_style)
		btn.add_theme_stylebox_override("hover", p_hover)
		btn.add_theme_stylebox_override("pressed", p_pressed)
		btn.add_theme_stylebox_override("disabled", p_style)
		btn.add_theme_stylebox_override("focus", p_style)
		
		var hbox = HBoxContainer.new()
		hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
		hbox.mouse_filter = Control.MOUSE_FILTER_PASS
		hbox.add_theme_constant_override("separation", 8)
		btn.add_child(hbox)
		
		var lbl = Label.new()
		lbl.text = text_val
		lbl.add_theme_font_override("font", custom_font)
		lbl.add_theme_font_size_override("font_size", 19)
		lbl.add_theme_color_override("font_color", Color.WHITE)
		lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		hbox.add_child(lbl)
		
	if Global.favorite_team == Global.home_team_name:
		style_fav_btn.call(fav_h_btn, LANG[lang]["FAV_YOURS"], true, true)
	else:
		style_fav_btn.call(fav_h_btn, LANG[lang]["FAV_MAKE"], false, false)
		
	if Global.favorite_team == Global.away_team_name:
		style_fav_btn.call(fav_a_btn, LANG[lang]["FAV_YOURS"], true, true)
	else:
		style_fav_btn.call(fav_a_btn, LANG[lang]["FAV_MAKE"], false, false)

const LEAGUE_FILTER_CONFIG = [
	{"key": "LEAGUE_SELECT", "id": "SELECT"},
	{"key": "LEAGUE_TURKEY", "id": "TURKEY"},
	{"key": "LEAGUE_NATIONAL", "id": "NATIONAL"},
	{"key": "LEAGUE_ENGLAND", "id": "ENGLAND"},
	{"key": "LEAGUE_SPAIN", "id": "SPAIN"},
	{"key": "LEAGUE_GERMANY", "id": "GERMANY"},
	{"key": "LEAGUE_ITALY", "id": "ITALY"},
	{"key": "LEAGUE_FRANCE", "id": "FRANCE"},
	{"key": "LEAGUE_USA", "id": "USA"},
	{"key": "LEAGUE_SAUDI", "id": "SAUDI"},
	{"key": "LEAGUE_WORLD", "id": "WORLD"},
	{"key": "LEAGUE_ALL", "id": "ALL"}
]

func setup_filters():
	var lang = Global.current_lang
	if league_dropdown_home:
		var prev_sel_h = Global.last_selected_league_home
		league_dropdown_home.clear()
		league_dropdown_home.alignment = HORIZONTAL_ALIGNMENT_CENTER
		league_dropdown_home.add_theme_font_override("font", custom_font)
		league_dropdown_home.add_theme_font_size_override("font_size", 32)
		for i in range(LEAGUE_FILTER_CONFIG.size()):
			var item = LEAGUE_FILTER_CONFIG[i]
			var text_val = LANG[lang].get(item.key, item.id)
			league_dropdown_home.add_item(text_val)
			league_dropdown_home.set_item_metadata(i, item.id)
		league_dropdown_home.select(prev_sel_h if prev_sel_h >= 0 and prev_sel_h < league_dropdown_home.item_count else 1)
		style_popup_menu(league_dropdown_home.get_popup())
			
	if league_dropdown_away:
		var prev_sel_a = Global.last_selected_league_away
		league_dropdown_away.clear()
		league_dropdown_away.alignment = HORIZONTAL_ALIGNMENT_CENTER
		league_dropdown_away.add_theme_font_override("font", custom_font)
		league_dropdown_away.add_theme_font_size_override("font_size", 32)
		for i in range(LEAGUE_FILTER_CONFIG.size()):
			var item = LEAGUE_FILTER_CONFIG[i]
			var text_val = LANG[lang].get(item.key, item.id)
			league_dropdown_away.add_item(text_val)
			league_dropdown_away.set_item_metadata(i, item.id)
		league_dropdown_away.select(prev_sel_a if prev_sel_a >= 0 and prev_sel_a < league_dropdown_away.item_count else 1)
		style_popup_menu(league_dropdown_away.get_popup())
		
	if search_bar_home:
		search_bar_home.placeholder_text = LANG[Global.current_lang]["SEARCH"]
		search_bar_home.add_theme_font_override("font", custom_font)
		search_bar_home.add_theme_font_size_override("font_size", 25)
		
	if search_bar_away:
		search_bar_away.placeholder_text = LANG[Global.current_lang]["SEARCH"]
		search_bar_away.add_theme_font_override("font", custom_font)
		search_bar_away.add_theme_font_size_override("font_size", 25)

func _on_filter_changed(_arg = null):
	if league_dropdown_home and league_dropdown_home.selected >= 0:
		Global.last_selected_league_home = league_dropdown_home.selected
	if league_dropdown_away and league_dropdown_away.selected >= 0:
		Global.last_selected_league_away = league_dropdown_away.selected
	populate_teams()

func _change_language(lang_code: String):
	Global.current_lang = lang_code
	Global.refresh_matchday_notifications(false)
	if is_instance_valid(lang_btn):
		lang_btn.text = " " + Global.current_lang
	
	update_theme_visuals()
	setup_filters()
	populate_teams()
	_update_fav_buttons()
	_update_start_button_display()
	_refresh_stats_tab()
	_refresh_shop_tab()
	_update_house_ad_content()
	_update_vip_top_bar_content()
	
	if is_instance_valid(tabs_hbox):
		var sw = get_viewport_rect().size.x
		tabs_hbox.position.x = -current_tab * sw
	
	if is_instance_valid(burger_menu_overlay):
		burger_menu_overlay.queue_free()
		burger_menu_overlay = null

func _on_lang_dropdown_selected(idx: int):
	var lang_map = {0: "TR", 1: "ENG", 2: "ESP", 3: "POR", 4: "ITA", 5: "RUS", 6: "UZB", 7: "DEU", 8: "FRA"}
	_change_language(lang_map.get(idx, "TR"))

func _update_start_button_display():
	if not is_instance_valid(start_match_btn): return
	var btn_lbl = start_match_btn.get_node_or_null("BtnHBox/ButtonLabel")
	if not btn_lbl:
		btn_lbl = start_match_btn.get_node_or_null("ButtonLabel")
	if btn_lbl:
		# Main CTA is always clean, confident action verb without ugly numbers or parentheses
		btn_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("START_MATCH", "MAÇI BAŞLAT")
	var btn_arrow_ic = start_match_btn.get_node_or_null("BtnHBox/ButtonArrowIcon")
	if btn_arrow_ic:
		btn_arrow_ic.modulate = active_theme.get("accent", Color.WHITE).lightened(0.35)
		btn_arrow_ic.queue_redraw()
	
	if not is_instance_valid(match_fee_badge) or not is_instance_valid(match_fee_lbl): return
	
	var sb = match_fee_badge.get_theme_stylebox("panel") as StyleBoxFlat
	if not sb:
		sb = StyleBoxFlat.new()
		sb.corner_radius_top_left = 14; sb.corner_radius_top_right = 14
		sb.corner_radius_bottom_left = 14; sb.corner_radius_bottom_right = 14
		sb.content_margin_left = 12; sb.content_margin_right = 14
		sb.content_margin_top = 3; sb.content_margin_bottom = 4
		match_fee_badge.add_theme_stylebox_override("panel", sb)

	if Global.is_premium:
		sb.bg_color = Color8(30, 23, 9, 238)
		sb.border_color = Color8(255, 199, 64)
		sb.shadow_color = Color8(255, 176, 32, 60)
		sb.shadow_size = 10
		sb.shadow_offset = Vector2(0, 1)
		if is_instance_valid(match_fee_chip): match_fee_chip.visible = true
		if is_instance_valid(match_fee_divider): match_fee_divider.visible = true
		if is_instance_valid(match_fee_icon): match_fee_icon.visible = false
		if is_instance_valid(match_fee_dots): match_fee_dots.visible = false
		match_fee_lbl.add_theme_color_override("font_color", Color.WHITE)
		match_fee_lbl.add_theme_font_size_override("font_size", 19 if is_tablet else 20)
		var vip_txt = "SINIRSIZ MAÇ"
		if Global.current_lang == "ENG": vip_txt = "UNLIMITED MATCHES"
		elif Global.current_lang == "ESP": vip_txt = "PARTIDOS ILIMITADOS"
		elif Global.current_lang == "POR": vip_txt = "PARTIDAS ILIMITADAS"
		elif Global.current_lang == "ITA": vip_txt = "PARTITE ILLIMITATE"
		elif Global.current_lang == "RUS": vip_txt = "БЕЗЛИМИТ МАТЧЕЙ"
		elif Global.current_lang == "UZB": vip_txt = "CHEKSIZ O'YINLAR"
		elif Global.current_lang == "DEU": vip_txt = "UNBEGRENZTE SPIELE"
		elif Global.current_lang == "FRA": vip_txt = "MATCHS ILLIMITÉS"
		match_fee_lbl.text = vip_txt
	elif Global.is_unlimited_matches_promo_active():
		if is_instance_valid(match_fee_chip): match_fee_chip.visible = false
		if is_instance_valid(match_fee_divider): match_fee_divider.visible = false
		sb.bg_color = Color8(12, 40, 24, 232)
		sb.border_color = Color8(34, 197, 94)
		sb.shadow_color = Color8(0, 0, 0, 90)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 2)
		if is_instance_valid(match_fee_icon):
			match_fee_icon.visible = true
			if ResourceLoader.exists("res://match_ticket_icon.svg"):
				match_fee_icon.texture = TEX_MATCH_TICKET
			else:
				match_fee_icon.texture = null
			match_fee_icon.modulate = Color8(110, 255, 160)
			match_fee_icon.queue_redraw()
		if is_instance_valid(match_fee_dots):
			match_fee_dots.visible = false
		match_fee_lbl.add_theme_color_override("font_color", Color.WHITE)
		match_fee_lbl.add_theme_font_size_override("font_size", 18 if is_tablet else 19)
		match_fee_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("UNLIMITED_MATCHES_LABEL", "SINIRSIZ MAÇ")
	else:
		if is_instance_valid(match_fee_chip): match_fee_chip.visible = false
		if is_instance_valid(match_fee_divider): match_fee_divider.visible = false
		sb.shadow_color = Color8(0, 0, 0, 90)
		sb.shadow_size = 6
		sb.shadow_offset = Vector2(0, 2)
		var rem_free = Global.get_remaining_free_matches()
		if rem_free > 0:
			sb.bg_color = Color8(12, 40, 24, 232)
			sb.border_color = Color8(34, 197, 94)
			if is_instance_valid(match_fee_icon):
				match_fee_icon.visible = true
				if ResourceLoader.exists("res://match_ticket_icon.svg"):
					match_fee_icon.texture = TEX_MATCH_TICKET
				else:
					match_fee_icon.texture = null
				match_fee_icon.modulate = Color8(110, 255, 160)
				match_fee_icon.queue_redraw()
			if is_instance_valid(match_fee_dots):
				match_fee_dots.visible = true
				match_fee_dots.queue_redraw()
			match_fee_lbl.add_theme_color_override("font_color", Color.WHITE)
			match_fee_lbl.add_theme_font_size_override("font_size", 18 if is_tablet else 19)
			var free_txt = "ÜCRETSİZ MAÇ: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			if Global.current_lang == "ENG": free_txt = "FREE MATCHES: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "ESP": free_txt = "PARTIDOS GRATIS: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "POR": free_txt = "PARTIDAS GRÁTIS: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "ITA": free_txt = "PARTITE GRATUITE: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "RUS": free_txt = "БЕСПЛАТНЫХ МАТЧЕЙ: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "UZB": free_txt = "BEPUL O'YINLAR: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "DEU": free_txt = "GRATIS SPIELE: %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			elif Global.current_lang == "FRA": free_txt = "MATCHS GRATUITS : %d/%d" % [rem_free, Global.DAILY_FREE_MATCH_LIMIT]
			match_fee_lbl.text = free_txt
		else:
			sb.bg_color = Color8(38, 26, 12, 232)
			sb.border_color = Color8(245, 158, 11)
			if is_instance_valid(match_fee_icon):
				match_fee_icon.visible = true
				match_fee_icon.modulate = Color.WHITE
				match_fee_icon.texture = preload("res://jeton_icon.svg")
			if is_instance_valid(match_fee_dots):
				match_fee_dots.visible = false
			match_fee_lbl.add_theme_color_override("font_color", Color.WHITE)
			match_fee_lbl.add_theme_font_size_override("font_size", 18 if is_tablet else 19)
			var curr = LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
			var cost_txt = "MAÇ ÜCRETİ: 50 " + curr.to_upper()
			if Global.current_lang == "ENG": cost_txt = "MATCH ENTRY: 50 COINS"
			elif Global.current_lang == "ESP": cost_txt = "ENTRADA: 50 MONEDAS"
			elif Global.current_lang == "POR": cost_txt = "ENTRADA: 50 MOEDAS"
			elif Global.current_lang == "ITA": cost_txt = "INGRESSO: 50 MONETE"
			elif Global.current_lang == "RUS": cost_txt = "ВХОД: 50 МОНЕТ"
			elif Global.current_lang == "UZB": cost_txt = "KIRISH: 50 TANGA"
			elif Global.current_lang == "DEU": cost_txt = "EINSATZ: 50 MÜNZEN"
			elif Global.current_lang == "FRA": cost_txt = "ENTRÉE : 50 PIÈCES"
			match_fee_lbl.text = cost_txt

func _on_start_match():
	Global.clear_custom_fighters()
	if Global.home_team_name == Global.away_team_name:
		Global.play_ui_error()
		_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("SAME_TEAM_WARN", "Aynı iki takım karşı karşıya getirilemez!"))
		return
	Global.check_daily_reset()
	if Global.is_offline_match_blocked():
		Global.play_ui_error()
		Global.track_friction_event("offline_gate", "menu_start")
		_show_offline_connection_required_dialog()
		return
	if not Global.has_match_right() or not Global.consume_match_right():
		Global.play_ui_error()
		Global.track_friction_event("out_of_matches", "menu_start")
		_show_insufficient_tokens_dialog()
		return
	Global.record_match_network_usage()
	Global.play_click()
	Global.track_event("match_start", {"source": "menu", "dur_mode": Global.match_duration})

	_update_start_button_display()

	if is_instance_valid(Global.bg_music_player):
		Global.bg_music_player.stop()
	Global.remove_all_banners()
	menu_banner_ad_id = ""
	_set_house_ad_visible(false)
	Global.change_scene_with_loading("res://pitch.tscn")

func _launch_pc_custom_vs(entry: Dictionary, fighters_dir: String) -> void:
	Global.clear_custom_fighters()
	var is_en = (Global.current_lang == "ENG")
	var h_cfg: Dictionary = entry.get("home_custom", {}).duplicate(true)
	var a_cfg: Dictionary = entry.get("away_custom", {}).duplicate(true)
	var h_key = str(h_cfg.get("key", "CUSTOM_HOME"))
	var a_key = str(a_cfg.get("key", "CUSTOM_AWAY"))
	h_cfg["icon_path"] = (fighters_dir.rstrip("/") + "/" + str(h_cfg.get("icon_file", ""))).replace("\\", "/")
	a_cfg["icon_path"] = (fighters_dir.rstrip("/") + "/" + str(a_cfg.get("icon_file", ""))).replace("\\", "/")
	Global.register_custom_fighter(h_key, h_cfg)
	Global.register_custom_fighter(a_key, a_cfg)
	Global.home_team_name = h_key
	Global.away_team_name = a_key
	Global.active_arena_preset = str(entry.get("arena_preset", ""))
	if typeof(entry.get("arena_meta")) == TYPE_DICTIONARY:
		Global.active_arena_meta = entry.get("arena_meta").duplicate(true)
	if typeof(entry.get("goal_callout")) == TYPE_DICTIONARY:
		Global.custom_goal_callout = entry.get("goal_callout").duplicate(true)
	var h_moves = entry.get("moves_en" if is_en else "moves_tr", [])
	var a_moves = entry.get("away_moves_en" if is_en else "away_moves_tr", [])
	var hd = {}
	for i in range(h_moves.size()):
		hd["p" + str(i + 1)] = str(h_moves[i])
	Global.custom_player_names[h_key] = hd
	var ad = {}
	for i in range(a_moves.size()):
		ad["p" + str(i + 1)] = str(a_moves[i])
	Global.custom_player_names[a_key] = ad
	Global.match_duration = int(entry.get("duration_mode", 0))
	if is_instance_valid(Global.bg_music_player):
		Global.bg_music_player.stop()
	Global.remove_all_banners()
	Global.change_scene_with_loading("res://pitch.tscn")

func _launch_pc_historic_match(entry: Dictionary) -> void:
	Global.clear_custom_fighters()
	var h_key = str(entry.get("home_key", "AC MILANO"))
	var a_key = str(entry.get("away_key", "LIVERPOOL SC"))
	Global.home_team_name = h_key
	Global.away_team_name = a_key
	Global.active_arena_preset = "retro_vintage"
	Global.active_arena_meta = {"year_label": str(entry.get("year_label", "2005")), "hide_bottom_crowd": false}
	var h_stars = entry.get("home_stars", [])
	var a_stars = entry.get("away_stars", [])
	var hd = {}
	for i in range(h_stars.size()):
		hd["p" + str(i + 1)] = str(h_stars[i])
	Global.custom_player_names[h_key] = hd
	var ad = {}
	for i in range(a_stars.size()):
		ad["p" + str(i + 1)] = str(a_stars[i])
	Global.custom_player_names[a_key] = ad
	Global.match_duration = 1
	if is_instance_valid(Global.bg_music_player):
		Global.bg_music_player.stop()
	Global.remove_all_banners()
	Global.change_scene_with_loading("res://pitch.tscn")

func _show_pc_special_clashes_modal() -> void:
	Global.play_click()
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.86)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 95
	add_child(overlay)

	var panel = PanelContainer.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.custom_minimum_size = Vector2(460, 660)
	panel.offset_left = -230
	panel.offset_right = 230
	panel.offset_top = -330
	panel.offset_bottom = 330
	var pstyle = StyleBoxFlat.new()
	pstyle.bg_color = active_theme.bg_bottom.darkened(0.22)
	pstyle.border_color = active_theme.accent
	pstyle.set_border_width_all(3)
	pstyle.set_corner_radius_all(18)
	pstyle.set_content_margin_all(18)
	panel.add_theme_stylebox_override("panel", pstyle)
	overlay.add_child(panel)

	var root_v = VBoxContainer.new()
	root_v.add_theme_constant_override("separation", 12)
	panel.add_child(root_v)

	var hdr = HBoxContainer.new()
	var title_lbl = Label.new()
	title_lbl.text = "ÖZEL KARŞILAŞMALAR & TARİHİ MAÇLAR" if Global.current_lang == "TR" else "SPECIAL CLASHES & HISTORIC"
	title_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 28)
	hdr.add_child(title_lbl)
	var close_btn = Button.new()
	close_btn.text = "X"
	close_btn.custom_minimum_size = Vector2(48, 48)
	close_btn.pressed.connect(func(): Global.play_click(); overlay.queue_free())
	hdr.add_child(close_btn)
	root_v.add_child(hdr)

	var sc = ScrollContainer.new()
	sc.size_flags_vertical = Control.SIZE_EXPAND_FILL
	sc.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	sc.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root_v.add_child(sc)

	var list_v = VBoxContainer.new()
	list_v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_v.add_theme_constant_override("separation", 8)
	sc.add_child(list_v)

	var auto_root = "c:/Users/egebatir/Documents/futbol_automation"
	var cvs_path = auto_root + "/config/custom_vs_catalog.json"
	if FileAccess.file_exists(cvs_path):
		var f = FileAccess.open(cvs_path, FileAccess.READ)
		var parsed = JSON.parse_string(f.get_as_text())
		f.close()
		if typeof(parsed) == TYPE_DICTIONARY and typeof(parsed.get("matchups")) == TYPE_DICTIONARY:
			var fdir = auto_root + "/" + str(parsed.get("fighters_dir", "assets/custom_fighters"))
			var sec1 = Label.new()
			sec1.text = "ÖZEL TOP & ARENA KAPIŞMALARI" if Global.current_lang == "TR" else "CUSTOM BALL & ARENA BATTLES"
			sec1.add_theme_font_override("font", custom_font)
			sec1.add_theme_font_size_override("font_size", 22)
			sec1.add_theme_color_override("font_color", active_theme.accent)
			list_v.add_child(sec1)
			for mid in parsed["matchups"].keys():
				var e: Dictionary = parsed["matchups"][mid]
				var hc = e.get("home_custom", {})
				var ac = e.get("away_custom", {})
				var lk = "ENG" if Global.current_lang == "ENG" else "TR"
				var hn = str(hc.get("display_name", {}).get(lk, mid))
				var an = str(ac.get("display_name", {}).get(lk, ""))
				var btn = Button.new()
				btn.text = hn + " vs " + an + "  [" + str(e.get("arena_preset", "")) + "]"
				btn.custom_minimum_size = Vector2(0, 50)
				btn.add_theme_font_override("font", custom_font)
				btn.add_theme_font_size_override("font_size", 22)
				btn.pressed.connect(func(): overlay.queue_free(); _launch_pc_custom_vs(e, fdir))
				list_v.add_child(btn)

	var hist_path = auto_root + "/config/historic_matches_catalog.json"
	if FileAccess.file_exists(hist_path):
		var hf = FileAccess.open(hist_path, FileAccess.READ)
		var hparsed = JSON.parse_string(hf.get_as_text())
		hf.close()
		if typeof(hparsed) == TYPE_DICTIONARY and typeof(hparsed.get("matches")) == TYPE_DICTIONARY:
			var sec2 = Label.new()
			sec2.text = "TARİHİ EFSANE MAÇLAR (RETRO)" if Global.current_lang == "TR" else "HISTORIC CLASSICS (RETRO)"
			sec2.add_theme_font_override("font", custom_font)
			sec2.add_theme_font_size_override("font_size", 22)
			sec2.add_theme_color_override("font_color", active_theme.accent)
			list_v.add_child(sec2)
			for hid in hparsed["matches"].keys():
				var he: Dictionary = hparsed["matches"][hid]
				var lk2 = "en" if Global.current_lang == "ENG" else "tr"
				var hbtn = Button.new()
				hbtn.text = str(he.get("year_label", "")) + " | " + str(he.get("home_name_" + lk2, "")) + " vs " + str(he.get("away_name_" + lk2, ""))
				hbtn.custom_minimum_size = Vector2(0, 50)
				hbtn.add_theme_font_override("font", custom_font)
				hbtn.add_theme_font_size_override("font_size", 22)
				hbtn.pressed.connect(func(): overlay.queue_free(); _launch_pc_historic_match(he))
				list_v.add_child(hbtn)

func _show_insufficient_tokens_dialog():
	Global.play_click()
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.add_child(center)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.25)
	p_style.corner_radius_top_left = 24; p_style.corner_radius_top_right = 24
	p_style.corner_radius_bottom_left = 24; p_style.corner_radius_bottom_right = 24
	p_style.border_width_left = 2; p_style.border_width_right = 2
	p_style.border_width_top = 2; p_style.border_width_bottom = 5
	p_style.border_color = active_theme.accent
	p_style.shadow_color = Color8(0, 0, 0, 200)
	p_style.shadow_size = 35
	p_style.content_margin_left = 32; p_style.content_margin_right = 32
	p_style.content_margin_top = 28; p_style.content_margin_bottom = 26
	panel.add_theme_stylebox_override("panel", p_style)
	panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.90, 480), 0)
	center.add_child(panel)
	
	panel.pivot_offset = Vector2(min(get_viewport_rect().size.x * 0.90, 480) / 2.0, 180)
	panel.scale = Vector2(0.85, 0.85)
	panel.modulate.a = 0.0
	var pop_tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT).set_parallel()
	pop_tw.tween_property(panel, "scale", Vector2.ONE, 0.25)
	pop_tw.tween_property(panel, "modulate:a", 1.0, 0.20)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)
	
	var coin_icon = TextureRect.new()
	coin_icon.texture = preload("res://jeton_icon.svg")
	coin_icon.custom_minimum_size = Vector2(64, 64)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(coin_icon)
	
	var title_lbl = Label.new()
	var t_txt = "DAHA FAZLA MAÇ OYNA!"
	if Global.current_lang == "ENG": t_txt = "PLAY MORE MATCHES!"
	elif Global.current_lang == "ESP": t_txt = "¡JUGAR MÁS PARTIDOS!"
	elif Global.current_lang == "POR": t_txt = "JOGAR MAIS PARTIDAS!"
	elif Global.current_lang == "ITA": t_txt = "GIOCA ALTRE PARTITE!"
	elif Global.current_lang == "RUS": t_txt = "ИГРАЙ БОЛЬШЕ МАТЧЕЙ!"
	elif Global.current_lang == "UZB": t_txt = "KO'PROQ O'YIN O'YNA!"
	elif Global.current_lang == "DEU": t_txt = "MEHR SPIELE SPIELEN!"
	elif Global.current_lang == "FRA": t_txt = "JOUE PLUS DE MATCHS !"
	title_lbl.text = t_txt
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 38)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	title_lbl.add_theme_constant_override("shadow_offset_y", 2)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)
	
	var desc_lbl = Label.new()
	var lim = Global.DAILY_FREE_MATCH_LIMIT
	var d_txt = "Günlük %d ücretsiz maç hakkın doldu. Yeni maça başlamak için 50 jeton gerekiyor.\nReklam izleyerek veya şans çarkından hemen jeton kazanabilirsin!" % lim
	if Global.current_lang == "ENG":
		d_txt = "You've used your %d free matches for today. 50 coins are required to play.\nWatch a video or spin the Lucky Wheel to earn coins instantly!" % lim
	elif Global.current_lang == "ESP":
		d_txt = "¡Has usado tus %d partidos gratis de hoy! Se necesitan 50 monedas para jugar.\n¡Mira un video o gira la Ruleta para ganar monedas al instante!" % lim
	elif Global.current_lang == "POR":
		d_txt = "Usaste as tuas %d partidas grátis de hoje! São necessárias 50 moedas para jogar.\nAssiste a um vídeo ou gira a Roleta para ganhar moedas instantaneamente!" % lim
	elif Global.current_lang == "ITA":
		d_txt = "Hai usato le tue %d partite gratuite per oggi! Servono 50 monete per giocare.\nGuarda un video o gira la Ruota per guadagnare subito monete!" % lim
	elif Global.current_lang == "RUS":
		d_txt = "Ты использовал %d бесплатных матчей на сегодня! Для игры нужно 50 монет.\nПосмотри видео или покрути Колесо удачи, чтобы получить монеты сразу!" % lim
	elif Global.current_lang == "UZB":
		d_txt = "Bugungi %d ta bepul o'yiningiz tugadi! Yangi o'yin uchun 50 tanga kerak.\nVideo ko'ring yoki Omad charxini aylantirib darhol tanga oling!" % lim
	elif Global.current_lang == "DEU":
		d_txt = "Deine %d Gratis-Spiele für heute sind aufgebraucht! Für ein Match werden 50 Münzen benötigt.\nSieh ein Video oder dreh das Glücksrad für sofortige Münzen!" % lim
	elif Global.current_lang == "FRA":
		d_txt = "Tu as utilisé tes %d matchs gratuits aujourd'hui ! Il faut 50 pièces pour jouer.\nRegarde une vidéo ou tourne la Roue pour gagner des pièces tout de suite !" % lim
	desc_lbl.text = d_txt
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	desc_lbl.add_theme_font_override("font", custom_font)
	desc_lbl.add_theme_font_size_override("font_size", 21)
	desc_lbl.add_theme_color_override("font_color", Color.WHITE)
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(desc_lbl)
	
	var bal_panel = PanelContainer.new()
	var bal_sb = StyleBoxFlat.new()
	bal_sb.bg_color = active_theme.bg_top.darkened(0.4)
	bal_sb.corner_radius_top_left = 12; bal_sb.corner_radius_top_right = 12
	bal_sb.corner_radius_bottom_left = 12; bal_sb.corner_radius_bottom_right = 12
	bal_sb.content_margin_left = 16; bal_sb.content_margin_right = 16
	bal_sb.content_margin_top = 4; bal_sb.content_margin_bottom = 4
	bal_panel.add_theme_stylebox_override("panel", bal_sb)
	bal_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var bal_lbl = Label.new()
	var bal_word = "Güncel Bakiye: %d Jeton" % Global.ad_credits
	if Global.current_lang == "ENG": bal_word = "Current Balance: %d Coins" % Global.ad_credits
	elif Global.current_lang == "ESP": bal_word = "Saldo Actual: %d Monedas" % Global.ad_credits
	elif Global.current_lang == "POR": bal_word = "Saldo Atual: %d Moedas" % Global.ad_credits
	elif Global.current_lang == "ITA": bal_word = "Saldo Attuale: %d Monete" % Global.ad_credits
	elif Global.current_lang == "RUS": bal_word = "Текущий баланс: %d Монет" % Global.ad_credits
	elif Global.current_lang == "UZB": bal_word = "Joriy balans: %d Tanga" % Global.ad_credits
	elif Global.current_lang == "DEU": bal_word = "Aktuelles Guthaben: %d Münzen" % Global.ad_credits
	elif Global.current_lang == "FRA": bal_word = "Solde actuel : %d Pièces" % Global.ad_credits
	bal_lbl.text = bal_word
	bal_lbl.add_theme_font_override("font", custom_font)
	bal_lbl.add_theme_font_size_override("font_size", 22)
	bal_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
	bal_panel.add_child(bal_lbl)
	vbox.add_child(bal_panel)
	
	var btn_vbox = VBoxContainer.new()
	btn_vbox.add_theme_constant_override("separation", 10)
	btn_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(btn_vbox)
	
	var ad_btn = Button.new()
	var lang_dict_ins = LANG.get(Global.current_lang, LANG["ENG"])
	if Global.is_rewarded_ads_enabled():
		ad_btn.text = _get_shop_watch_ad_label().to_upper()
		if ResourceLoader.exists("res://video.svg"):
			ad_btn.icon = TEX_VIDEO
			ad_btn.expand_icon = true
			ad_btn.add_theme_constant_override("icon_max_width", 26)
			ad_btn.add_theme_constant_override("h_separation", 10)
	else:
		ad_btn.text = lang_dict_ins.get("SHOP_FREE_GIFT", "HEDİYE AL (+50 Jeton)").to_upper()
		if ResourceLoader.exists("res://jeton_icon.svg"):
			ad_btn.icon = TEX_JETON
			ad_btn.expand_icon = true
			ad_btn.add_theme_constant_override("icon_max_width", 26)
			ad_btn.add_theme_constant_override("h_separation", 10)
	ad_btn.custom_minimum_size = Vector2(0, 56)
	ad_btn.add_theme_font_override("font", custom_font)
	ad_btn.add_theme_font_size_override("font_size", 28)
	ad_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(ad_btn, Color8(34, 197, 94), Color8(20, 130, 60), 14, 4)
	ad_btn.pressed.connect(func():
		overlay.queue_free()
		_on_shop_reward_btn_pressed()
	)
	btn_vbox.add_child(ad_btn)
	
	var wheel_btn = Button.new()
	var wheel_txt = "ŞANS ÇARKI"
	if Global.current_lang == "ENG": wheel_txt = "LUCKY WHEEL"
	elif Global.current_lang == "ESP": wheel_txt = "RULETA DE LA SUERTE"
	elif Global.current_lang == "POR": wheel_txt = "ROLETA DA SORTE"
	elif Global.current_lang == "ITA": wheel_txt = "RUOTA DELLA FORTUNA"
	elif Global.current_lang == "RUS": wheel_txt = "КОЛЕСО УДАЧИ"
	elif Global.current_lang == "UZB": wheel_txt = "OMAD CHARXI"
	elif Global.current_lang == "DEU": wheel_txt = "GLÜCKSRAD"
	elif Global.current_lang == "FRA": wheel_txt = "ROUE DE LA CHANCE"
	wheel_btn.text = wheel_txt
	if ResourceLoader.exists("res://wheel_icon.svg"):
		wheel_btn.icon = TEX_WHEEL
		wheel_btn.expand_icon = true
		wheel_btn.add_theme_constant_override("icon_max_width", 24)
		wheel_btn.add_theme_constant_override("h_separation", 10)
	wheel_btn.custom_minimum_size = Vector2(0, 52)
	wheel_btn.add_theme_font_override("font", custom_font)
	wheel_btn.add_theme_font_size_override("font_size", 26)
	wheel_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(wheel_btn, active_theme.accent.darkened(0.2), active_theme.accent.darkened(0.5), 14, 3.5)
	wheel_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
		_open_lucky_wheel()
	)
	btn_vbox.add_child(wheel_btn)
	
	var shop_btn = Button.new()
	var shop_txt = "MAĞAZAYA GİT"
	if Global.current_lang == "ENG": shop_txt = "VISIT SHOP"
	elif Global.current_lang == "ESP": shop_txt = "IR A LA TIENDA"
	elif Global.current_lang == "POR": shop_txt = "IR PARA A LOJA"
	elif Global.current_lang == "ITA": shop_txt = "VAI AL NEGOZIO"
	elif Global.current_lang == "RUS": shop_txt = "В МАГАЗИН"
	elif Global.current_lang == "UZB": shop_txt = "DO'KONGA O'TISH"
	elif Global.current_lang == "DEU": shop_txt = "ZUM SHOP"
	elif Global.current_lang == "FRA": shop_txt = "ALLER À LA BOUTIQUE"
	shop_btn.text = shop_txt
	if ResourceLoader.exists("res://shoppingcarticon.svg"):
		shop_btn.icon = TEX_SHOPPING_CART
		shop_btn.expand_icon = true
		shop_btn.add_theme_constant_override("icon_max_width", 22)
		shop_btn.add_theme_constant_override("h_separation", 10)
	shop_btn.custom_minimum_size = Vector2(0, 50)
	shop_btn.add_theme_font_override("font", custom_font)
	shop_btn.add_theme_font_size_override("font_size", 24)
	shop_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(shop_btn, active_theme.bg_bottom.darkened(0.2), active_theme.bg_bottom.darkened(0.45), 14, 3.5)
	shop_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
		_switch_tab(2)
	)
	btn_vbox.add_child(shop_btn)
	
	var close_btn = Button.new()
	close_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
	close_btn.custom_minimum_size = Vector2(0, 46)
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(close_btn, Color8(70, 75, 90), Color8(45, 50, 60), 12, 3)
	close_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
	)
	btn_vbox.add_child(close_btn)

func _get_league_dropdown_index_for_id(league_id: String) -> int:
	for i in range(LEAGUE_FILTER_CONFIG.size()):
		if LEAGUE_FILTER_CONFIG[i].get("id", "") == league_id:
			return i
	return -1

func _sync_league_dropdown_to_team(team_key: String, is_home: bool, clear_search: bool = true) -> void:
	if not Global.TEAMS.has(team_key):
		return
	var team_lg = str(Global.TEAMS[team_key].get("league", "TURKEY"))
	var target_idx = _get_league_dropdown_index_for_id(team_lg)
	if target_idx < 0:
		return
	if is_home:
		Global.last_selected_league_home = target_idx
		if is_instance_valid(league_dropdown_home) and target_idx < league_dropdown_home.item_count:
			league_dropdown_home.select(target_idx)
		if clear_search and is_instance_valid(search_bar_home) and search_bar_home.text != "":
			search_bar_home.set_block_signals(true)
			search_bar_home.text = ""
			search_bar_home.set_block_signals(false)
	else:
		Global.last_selected_league_away = target_idx
		if is_instance_valid(league_dropdown_away) and target_idx < league_dropdown_away.item_count:
			league_dropdown_away.select(target_idx)
		if clear_search and is_instance_valid(search_bar_away) and search_bar_away.text != "":
			search_bar_away.set_block_signals(true)
			search_bar_away.text = ""
			search_bar_away.set_block_signals(false)

func _scroll_single_column_to_team(sc: ScrollContainer, list_vbox: VBoxContainer, team_key: String, animate: bool = true) -> void:
	if not is_instance_valid(sc) or not is_instance_valid(list_vbox):
		return
	var idx = -1
	var btn_node: Control = null
	var children = list_vbox.get_children()
	for i in range(children.size()):
		var ch = children[i]
		if ch is Control and str(ch.get_meta("team_key", "")) == team_key:
			idx = i
			btn_node = ch
			break
	if idx < 0 or btn_node == null:
		return
	var btn_h = btn_node.size.y if btn_node.size.y > 0.0 else float(btn_node.custom_minimum_size.y)
	var sep = float(list_vbox.get_theme_constant("separation"))
	var item_y = btn_node.position.y if btn_node.position.y > 0.0 or idx == 0 else float(idx) * (btn_h + sep)
	var view_h = sc.size.y if sc.size.y > 0.0 else float(sc.custom_minimum_size.y)
	var content_h = max(list_vbox.size.y, float(children.size()) * (btn_h + sep) - sep)
	var max_scroll = max(0.0, content_h - view_h)
	var target_v = int(round(clamp(item_y - (view_h - btn_h) * 0.5, 0.0, max_scroll)))
	if animate and is_inside_tree():
		var tw = sc.create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		tw.tween_property(sc, "scroll_vertical", target_v, 0.24)
		btn_node.pivot_offset = btn_node.size * 0.5 if btn_node.size.x > 0.0 else btn_node.custom_minimum_size * 0.5
		var pulse = btn_node.create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		pulse.tween_property(btn_node, "scale", Vector2(1.035, 1.035), 0.12)
		pulse.tween_property(btn_node, "scale", Vector2.ONE, 0.14)
	else:
		sc.scroll_vertical = target_v

func _scroll_team_lists_to_selected(do_home: bool = true, do_away: bool = true, animate: bool = true) -> void:
	if not is_inside_tree():
		return
	await get_tree().process_frame
	if not is_inside_tree():
		return
	if do_home:
		_scroll_single_column_to_team(home_scroll, home_list, Global.home_team_name, animate)
	if do_away:
		_scroll_single_column_to_team(away_scroll, away_list, Global.away_team_name, animate)

func _on_single_random_pressed():
	Global.play_click()
	var teams = Global.TEAMS.keys()
	if teams.is_empty(): return
	# Pick random home team
	Global.home_team_name = teams[randi() % teams.size()]
	home_selected = true
	Global.home_selected = true
	# Pick different random away team if possible
	var away_candidates = teams.duplicate()
	if away_candidates.size() > 1:
		away_candidates.erase(Global.home_team_name)
	Global.away_team_name = away_candidates[randi() % away_candidates.size()]
	away_selected = true
	Global.away_selected = true
	_sync_league_dropdown_to_team(Global.home_team_name, true, true)
	_sync_league_dropdown_to_team(Global.away_team_name, false, true)
	Global.save_progression()
	populate_teams()
	call_deferred("_scroll_team_lists_to_selected", true, true, true)

func _on_random_team_pressed(is_home: bool):
	Global.play_click()
	var teams = Global.TEAMS.keys()
	if teams.is_empty(): return
	if teams.size() > 1:
		var other = Global.away_team_name if is_home else Global.home_team_name
		teams.erase(other)
	var rand_team = teams[randi() % teams.size()]
	if is_home:
		Global.home_team_name = rand_team
		home_selected = true
		Global.home_selected = true
		_sync_league_dropdown_to_team(rand_team, true, true)
	else:
		Global.away_team_name = rand_team
		away_selected = true
		Global.away_selected = true
		_sync_league_dropdown_to_team(rand_team, false, true)
	Global.save_progression()
	populate_teams()
	call_deferred("_scroll_team_lists_to_selected", is_home, not is_home, true)

# ======================================================
# GHOST SCREEN (SKELETON LOADER) & TAB NAVIGATION HELPERS
# ======================================================

func _create_skeleton_loader(tab_type: String = "stats") -> Control:
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	var skeleton = MarginContainer.new()
	skeleton.custom_minimum_size = Vector2(sw, sh)
	skeleton.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	skeleton.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skeleton.add_theme_constant_override("margin_top", 145)
	skeleton.add_theme_constant_override("margin_bottom", 95)
	skeleton.add_theme_constant_override("margin_left", 20)
	skeleton.add_theme_constant_override("margin_right", 20)
	
	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 14)
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	skeleton.add_child(vbox)
	
	var cur_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	var box_color = cur_theme.bg_bottom.lightened(0.12)
	box_color.a = 0.55
	var border_col = cur_theme.accent.darkened(0.3)
	border_col.a = 0.35
	
	var make_skel_box = func(w: float, h: float, radius: int = 14) -> Panel:
		var p = Panel.new()
		var st = StyleBoxFlat.new()
		st.bg_color = box_color
		st.corner_radius_top_left = radius; st.corner_radius_top_right = radius
		st.corner_radius_bottom_left = radius; st.corner_radius_bottom_right = radius
		st.border_width_left = 1; st.border_width_top = 1
		st.border_width_right = 1; st.border_width_bottom = 1
		st.border_color = border_col
		p.add_theme_stylebox_override("panel", st)
		p.custom_minimum_size = Vector2(w, h)
		if w <= 0:
			p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		return p
	
	# Header title skeleton pill
	var header_center = CenterContainer.new()
	header_center.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	header_center.add_child(make_skel_box.call(260, 48, 14))
	vbox.add_child(header_center)
	
	if tab_type == "stats":
		# Hero / Career Card skeleton
		vbox.add_child(make_skel_box.call(0, 140, 18))
		# 2 Grid stats cards
		var grid_hbox = HBoxContainer.new()
		grid_hbox.add_theme_constant_override("separation", 12)
		grid_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c1 = make_skel_box.call(0, 80, 14); c1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var c2 = make_skel_box.call(0, 80, 14); c2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid_hbox.add_child(c1); grid_hbox.add_child(c2)
		vbox.add_child(grid_hbox)
		# 2 Recent matches row skeletons
		for i in range(2):
			vbox.add_child(make_skel_box.call(0, 68, 14))
	else:
		# Shop Banner skeleton
		vbox.add_child(make_skel_box.call(0, 120, 18))
		# Cosmetics rows skeletons
		for i in range(3):
			var row = HBoxContainer.new()
			row.add_theme_constant_override("separation", 12)
			row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			row.add_child(make_skel_box.call(64, 64, 16))
			var lines_vbox = VBoxContainer.new()
			lines_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			lines_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
			lines_vbox.add_theme_constant_override("separation", 8)
			lines_vbox.add_child(make_skel_box.call(0, 20, 6))
			lines_vbox.add_child(make_skel_box.call(120, 16, 6))
			row.add_child(lines_vbox)
			vbox.add_child(row)
		
	# Subtle shimmer pulse animation
	var tw = skeleton.create_tween()
	tw.set_loops()
	tw.tween_property(skeleton, "modulate:a", 0.40, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	tw.tween_property(skeleton, "modulate:a", 0.95, 0.7).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	
	return skeleton

func _init_tab_sizes():
	# Set each page's minimum width and height to screen dimensions
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	tabs_hbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	for child in tabs_hbox.get_children():
		child.custom_minimum_size = Vector2(sw, sh)
		child.size_flags_vertical = Control.SIZE_EXPAND_FILL

func _switch_tab(idx: int, instant: bool = false):
	if is_instance_valid(tutorial_overlay) and tutorial_overlay.visible and idx != 1:
		return
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	
	# Lazy Load check
	if tabs_hbox and tabs_hbox.get_child_count() > idx:
		var target_node = tabs_hbox.get_child(idx)
		if target_node.name.ends_with("_Placeholder"):
			var real_page: Control = null
			if idx == 0:
				real_page = _build_stats_tab()
			elif idx == 2:
				real_page = _build_shop_tab()
			
			if real_page:
				real_page.custom_minimum_size = Vector2(sw, sh)
				real_page.size_flags_vertical = Control.SIZE_EXPAND_FILL
				tabs_hbox.remove_child(target_node)
				target_node.queue_free()
				tabs_hbox.add_child(real_page)
				tabs_hbox.move_child(real_page, idx)
				_connect_all_buttons(real_page)
				update_theme_visuals()
				real_page.modulate.a = 0.0
				var fade_tw = create_tween()
				fade_tw.tween_property(real_page, "modulate:a", 1.0, 0.15)
		elif idx == 0:
			_refresh_stats_tab()
		elif idx == 1:
			_update_start_button_display()
		elif idx == 2:
			if billing and (Global.premium_price_formatted == "" or premium_purchase_option_id == "" or Global.ad_free_price_formatted == "" or ad_free_purchase_option_id == ""):
				if billing.is_ready():
					billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
				else:
					billing.start_connection()

	var tab_changed = (idx != current_tab)
	current_tab = idx
	if tab_changed:
		var tab_names = ["stats", "home", "shop"]
		if idx >= 0 and idx < tab_names.size():
			Global.track_screen_view(tab_names[idx])
	var target_x = -idx * sw
	if is_instance_valid(tabs_hbox):
		if instant:
			tabs_hbox.position.x = target_x
		else:
			if tab_changed:
				Global.play_tab_whoosh()
			var tw = create_tween()
			tw.set_ease(Tween.EASE_OUT)
			tw.set_trans(Tween.TRANS_CUBIC)
			tw.tween_property(tabs_hbox, "position:x", target_x, 0.28)
	# Update nav button visuals
	for i in range(nav_bar_btns.size()):
		var btn_data = nav_bar_btns[i]
		var is_active = (i == idx)
		var btn: Button = btn_data["btn"]
		var indicator: Control = btn_data["indicator"]
		if is_active:
			btn.modulate = Color.WHITE
			indicator.visible = true
		else:
			btn.modulate = Color(1, 1, 1, 0.45)
			indicator.visible = false

func _build_bottom_nav():
	var sw = get_viewport_rect().size.x
	nav_bar_panel = PanelContainer.new()
	var nb_style = StyleBoxFlat.new()
	nb_style.bg_color = active_theme.bg_top
	nb_style.bg_color.a = 0.97
	nb_style.corner_radius_top_left = 22; nb_style.corner_radius_top_right = 22
	nb_style.shadow_color = Color8(0, 0, 0, 120)
	nb_style.shadow_size = 18
	nb_style.shadow_offset = Vector2(0, -4)
	nb_style.border_width_top = 2
	nb_style.border_color = active_theme.accent.darkened(0.4)
	nb_style.content_margin_left = 0
	nb_style.content_margin_right = 0
	nb_style.content_margin_top = 15
	nb_style.content_margin_bottom = 20
	nav_bar_panel.add_theme_stylebox_override("panel", nb_style)
	nav_bar_panel.custom_minimum_size = Vector2(sw, 90)
	nav_bar_panel.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	nav_bar_panel.grow_vertical = Control.GROW_DIRECTION_BEGIN
	add_child(nav_bar_panel)

	var nav_hbox = HBoxContainer.new()
	nav_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	nav_hbox.add_theme_constant_override("separation", 0)
	nav_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	nav_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	nav_bar_panel.add_child(nav_hbox)

	var icons = [
		preload("res://statsicon.svg"),
		preload("res://homeicon.svg"),
		preload("res://shoppingcarticon.svg")
	]

	var sep_style = StyleBoxFlat.new()
	sep_style.bg_color = active_theme.accent.darkened(0.55)

	for i in range(3):
		# Thin separator before 2nd and 3rd buttons
		if i > 0:
			var sep = VSeparator.new()
			sep.add_theme_stylebox_override("separator", sep_style)
			sep.custom_minimum_size = Vector2(2, 50)
			sep.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			nav_hbox.add_child(sep)

		# Container per button for indicator line
		var btn_vbox = VBoxContainer.new()
		btn_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_vbox.add_theme_constant_override("separation", 2)
		btn_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		btn_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		nav_hbox.add_child(btn_vbox)

		# The button itself
		var n_btn = Button.new()
		n_btn.icon = icons[i]
		n_btn.expand_icon = true
		n_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		n_btn.custom_minimum_size = Vector2(0, 56)
		n_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL

		# 3D look: gradient shadow stylebox
		var n_style_normal = StyleBoxFlat.new()
		n_style_normal.bg_color = Color(0, 0, 0, 0)
		n_style_normal.shadow_color = Color8(0, 0, 0, 60)
		n_style_normal.shadow_size = 4
		n_style_normal.shadow_offset = Vector2(0, 2)
		n_btn.add_theme_stylebox_override("normal", n_style_normal)
		n_btn.add_theme_stylebox_override("hover", n_style_normal)
		n_btn.add_theme_stylebox_override("focus", n_style_normal)

		var n_style_pressed = StyleBoxFlat.new()
		n_style_pressed.bg_color = active_theme.accent.darkened(0.6)
		n_style_pressed.bg_color.a = 0.25
		n_style_pressed.corner_radius_top_left = 10; n_style_pressed.corner_radius_top_right = 10
		n_style_pressed.corner_radius_bottom_left = 10; n_style_pressed.corner_radius_bottom_right = 10
		n_btn.add_theme_stylebox_override("pressed", n_style_pressed)

		n_btn.add_theme_constant_override("icon_max_width", 40)
		btn_vbox.add_child(n_btn)
		
		if i == 2:
			shop_notification_dot = Panel.new()
			var dot_style = StyleBoxFlat.new()
			dot_style.bg_color = Color8(245, 60, 60)
			dot_style.corner_radius_top_left = 12
			dot_style.corner_radius_top_right = 12
			dot_style.corner_radius_bottom_left = 12
			dot_style.corner_radius_bottom_right = 12
			dot_style.border_width_left = 2; dot_style.border_width_top = 2; dot_style.border_width_right = 2; dot_style.border_width_bottom = 2
			dot_style.border_color = Color8(10, 15, 25)
			shop_notification_dot.add_theme_stylebox_override("panel", dot_style)
			shop_notification_dot.custom_minimum_size = Vector2(14, 14)
			shop_notification_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
			shop_notification_dot.anchor_left = 0.5
			shop_notification_dot.anchor_right = 0.5
			shop_notification_dot.anchor_top = 0.5
			shop_notification_dot.anchor_bottom = 0.5
			shop_notification_dot.offset_left = 8
			shop_notification_dot.offset_top = -22
			shop_notification_dot.offset_right = 22
			shop_notification_dot.offset_bottom = -8
			n_btn.add_child(shop_notification_dot)

		# Accent indicator line under active button
		var indicator = Control.new()
		indicator.custom_minimum_size = Vector2(40, 3)
		indicator.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var ind_draw_target = indicator
		var accent_col = active_theme.accent
		ind_draw_target.draw.connect(func():
			ind_draw_target.draw_rect(Rect2(Vector2.ZERO, ind_draw_target.size), accent_col, true, -1.0)
		)
		indicator.visible = false
		btn_vbox.add_child(indicator)

		# Connect
		var tab_idx = i
		n_btn.pressed.connect(func(): _switch_tab(tab_idx))

		nav_bar_btns.append({"btn": n_btn, "indicator": indicator})

# ======================================================
# STATS TAB (Rich, Balanced & Highly Legible Sports Dashboard)
# ======================================================
func _build_stats_tab() -> Control:
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	var page = Control.new()
	page.custom_minimum_size = Vector2(sw, sh)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	margin.add_theme_constant_override("margin_left", 20)
	margin.add_theme_constant_override("margin_right", 20)
	margin.add_theme_constant_override("margin_top", 135 if is_tablet else 145)
	margin.add_theme_constant_override("margin_bottom", 90 if is_tablet else 95)
	page.add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	main_vbox.add_theme_constant_override("separation", 8)
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(main_vbox)

	# --- Header Row (Matches Main Menu Top Bar Exactly: 660x60, separation 10) ---
	var top_hbox = HBoxContainer.new()
	top_hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_hbox.custom_minimum_size = Vector2(660, 60)
	top_hbox.add_theme_constant_override("separation", 10)
	main_vbox.add_child(top_hbox)

	var left_box = Control.new()
	left_box.custom_minimum_size = Vector2(125, 60)
	top_hbox.add_child(left_box)

	var sp1 = Control.new(); sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(sp1)

	var title = create_label_node("STATS_TITLE", white, 48 if is_tablet else 55)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 150))
	title.add_theme_constant_override("shadow_offset_y", 4)
	top_hbox.add_child(title)

	var sp2 = Control.new(); sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(sp2)

	var lead_box = HBoxContainer.new()
	lead_box.alignment = BoxContainer.ALIGNMENT_END
	lead_box.custom_minimum_size = Vector2(125, 60)
	top_hbox.add_child(lead_box)
	
	var lead_btn = Button.new()
	lead_btn.icon = preload("res://trophy_icon.svg")
	lead_btn.expand_icon = true
	lead_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lead_btn.add_theme_constant_override("icon_max_width", 32)
	lead_btn.custom_minimum_size = Vector2(60, 56)
	lead_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	var lb_style = StyleBoxFlat.new()
	lb_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	lb_style.corner_radius_top_left = 16; lb_style.corner_radius_top_right = 16
	lb_style.corner_radius_bottom_left = 16; lb_style.corner_radius_bottom_right = 16
	lb_style.border_width_left = 2; lb_style.border_width_right = 2
	lb_style.border_width_top = 2; lb_style.border_width_bottom = 4
	lb_style.border_color = active_theme.accent
	lb_style.shadow_color = Color8(0, 0, 0, 100)
	lb_style.shadow_size = 6
	lb_style.content_margin_left = 10; lb_style.content_margin_right = 10
	lb_style.content_margin_top = 6; lb_style.content_margin_bottom = 6
	
	var lb_hover = lb_style.duplicate()
	lb_hover.bg_color = active_theme.bg_bottom.darkened(0.1)
	lb_hover.border_color = active_theme.accent.lightened(0.2)
	
	var lb_pressed = lb_style.duplicate()
	lb_pressed.border_width_bottom = 2
	lb_pressed.content_margin_top = 8
	
	lead_btn.add_theme_stylebox_override("normal", lb_style)
	lead_btn.add_theme_stylebox_override("hover", lb_hover)
	lead_btn.add_theme_stylebox_override("pressed", lb_pressed)
	lead_btn.add_theme_stylebox_override("focus", lb_style)
	lead_btn.pressed.connect(_open_leaderboard)
	lead_box.add_child(lead_btn)

	# Main Menu Style Horizontal Separator Line (Matches Team Selection Menu Exactly)
	var stats_sep = HSeparator.new()
	var sep_style = StyleBoxLine.new()
	sep_style.color = active_theme.bg_bottom
	sep_style.thickness = 3
	stats_sep.add_theme_stylebox_override("separator", sep_style)
	main_vbox.add_child(stats_sep)
	ui_separators.append(stats_sep)

	# --- Scroll Container for Cards ---
	var avail_h = max(480.0, sh - (305.0 if is_tablet else 320.0))
	var ui_s = clamp(avail_h / 1050.0, 0.84, 1.32)
	var is_compact_h = (avail_h < 880.0)
	var scroll = ScrollContainer.new()
	stats_scroll = scroll
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	main_vbox.add_child(scroll)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_theme_constant_override("separation", int(clamp(round(8.0 * ui_s), 5, 14)))
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	scroll.add_child(vbox)

	var history = Global.match_history
	var lang = Global.current_lang
	var is_buz = (Global.current_theme == "Buz")

	# Helper to create theme-harmonized styled card panels
	var create_card_panel = func() -> PanelContainer:
		var card = PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cs = StyleBoxFlat.new()
		var card_bg = active_theme.bg_bottom.darkened(0.65) if is_buz else active_theme.bg_bottom.darkened(0.18)
		cs.bg_color = Color(card_bg.r, card_bg.g, card_bg.b, 0.95)
		cs.corner_radius_top_left = 16; cs.corner_radius_top_right = 16
		cs.corner_radius_bottom_left = 16; cs.corner_radius_bottom_right = 16
		cs.border_width_left = 2; cs.border_width_right = 2
		cs.border_width_top = 2; cs.border_width_bottom = 3
		cs.border_color = active_theme.accent.darkened(0.25)
		cs.shadow_color = Color8(0, 0, 0, 80)
		cs.shadow_size = 8
		cs.shadow_offset = Vector2(0, 4)
		cs.content_margin_left = 12; cs.content_margin_right = 12
		var card_pad_v = int(clamp(round(8.0 * ui_s), 5, 14))
		cs.content_margin_top = card_pad_v
		cs.content_margin_bottom = card_pad_v
		card.add_theme_stylebox_override("panel", cs)
		return card

	# Helper to create large, readable stat tile
	var tile_lbl_fs = int(clamp(round(16.0 * ui_s), 14, 21))
	var tile_val_fs = int(clamp(round(22.0 * ui_s), 18, 29))
	var tile_val_long_fs = int(clamp(round(18.0 * ui_s), 15, 24))
	var tile_sub_fs = int(clamp(round(14.0 * ui_s), 12, 18))
	var tile_pad_v = int(clamp(round(5.0 * ui_s), 3, 10))
	var create_stat_tile = func(label_key: String, val_str: String, sub_str: String = "", sub_color: Color = Color.WHITE, icon_tex: Texture2D = null) -> PanelContainer:
		var p = PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var ps = StyleBoxFlat.new()
		var cell_bg = active_theme.bg_bottom.darkened(0.75) if is_buz else active_theme.bg_bottom.darkened(0.38)
		ps.bg_color = Color(cell_bg.r, cell_bg.g, cell_bg.b, 0.94)
		ps.corner_radius_top_left = 10; ps.corner_radius_top_right = 10
		ps.corner_radius_bottom_left = 10; ps.corner_radius_bottom_right = 10
		ps.border_width_left = 1; ps.border_width_right = 1
		ps.border_width_top = 1; ps.border_width_bottom = 2
		ps.border_color = active_theme.accent.darkened(0.4)
		ps.content_margin_left = 8; ps.content_margin_right = 8
		ps.content_margin_top = tile_pad_v
		ps.content_margin_bottom = tile_pad_v
		p.add_theme_stylebox_override("panel", ps)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var inner_vb = VBoxContainer.new()
		inner_vb.mouse_filter = Control.MOUSE_FILTER_PASS
		inner_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		inner_vb.add_theme_constant_override("separation", 2 if ui_s >= 1.1 else 0)
		p.add_child(inner_vb)

		var top_hb = HBoxContainer.new()
		top_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		top_hb.add_theme_constant_override("separation", 5)
		inner_vb.add_child(top_hb)

		if icon_tex != null:
			var ic = TextureRect.new()
			ic.texture = icon_tex
			ic.custom_minimum_size = Vector2(16, 16)
			ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			ic.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			top_hb.add_child(ic)

		var l = Label.new()
		l.text = LANG[lang].get(label_key, label_key)
		l.add_theme_font_override("font", custom_font)
		l.add_theme_font_size_override("font_size", tile_lbl_fs)
		l.add_theme_color_override("font_color", Color.WHITE)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.clip_text = true
		l.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		l.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		ui_labels.append({"node": l, "key": label_key, "type": "label"})
		top_hb.add_child(l)

		var v = Label.new()
		v.text = val_str
		v.add_theme_font_override("font", custom_font)
		var v_fs = tile_val_long_fs if val_str.length() > 14 else tile_val_fs
		v.add_theme_font_size_override("font_size", v_fs)
		v.add_theme_color_override("font_color", active_theme.accent)
		v.add_theme_color_override("font_shadow_color", active_theme.accent.darkened(0.55))
		v.add_to_group("ThemeStatValueNodes")
		v.add_theme_constant_override("shadow_offset_y", 1)
		v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		v.clip_text = true
		v.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		inner_vb.add_child(v)

		if sub_str != "":
			var sub_lbl = Label.new()
			sub_lbl.text = sub_str
			sub_lbl.add_theme_font_override("font", custom_font)
			sub_lbl.add_theme_font_size_override("font_size", tile_sub_fs)
			sub_lbl.add_theme_color_override("font_color", sub_color)
			sub_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			sub_lbl.clip_text = true
			sub_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			inner_vb.add_child(sub_lbl)

		return p

	# Helper to create clean vertical win/loss cards (Zero-Overflow Layout)
	var create_win_loss_box = func(title_key: String, score_str: String, opp_str: String, is_win: bool) -> PanelContainer:
		var p = PanelContainer.new()
		p.mouse_filter = Control.MOUSE_FILTER_PASS
		var ps = StyleBoxFlat.new()
		var cell_bg = active_theme.bg_bottom.darkened(0.75) if is_buz else active_theme.bg_bottom.darkened(0.38)
		ps.bg_color = Color(cell_bg.r, cell_bg.g, cell_bg.b, 0.94)
		ps.corner_radius_top_left = 10; ps.corner_radius_top_right = 10
		ps.corner_radius_bottom_left = 10; ps.corner_radius_bottom_right = 10
		ps.border_width_left = 1; ps.border_width_right = 1
		ps.border_width_top = 1; ps.border_width_bottom = 2
		ps.border_color = (Color8(50, 225, 110) if is_win else Color8(255, 85, 95)).darkened(0.3)
		ps.content_margin_left = 8; ps.content_margin_right = 8
		ps.content_margin_top = tile_pad_v
		ps.content_margin_bottom = tile_pad_v
		p.add_theme_stylebox_override("panel", ps)
		p.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		p.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var inner_vbox = VBoxContainer.new()
		inner_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		inner_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		inner_vbox.add_theme_constant_override("separation", 2 if ui_s >= 1.1 else 0)
		p.add_child(inner_vbox)

		var hdr_lbl = Label.new()
		hdr_lbl.text = LANG[lang].get(title_key, title_key)
		hdr_lbl.add_theme_font_override("font", custom_font)
		hdr_lbl.add_theme_font_size_override("font_size", tile_lbl_fs)
		hdr_lbl.add_theme_color_override("font_color", Color.WHITE)
		hdr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ui_labels.append({"node": hdr_lbl, "key": title_key, "type": "label"})
		inner_vbox.add_child(hdr_lbl)

		var val_lbl = Label.new()
		val_lbl.text = score_str
		val_lbl.add_theme_font_override("font", custom_font)
		val_lbl.add_theme_font_size_override("font_size", tile_val_fs)
		if score_str == "-":
			val_lbl.add_theme_color_override("font_color", Color.WHITE)
		elif is_win:
			val_lbl.add_theme_color_override("font_color", Color8(50, 235, 115))
			val_lbl.add_theme_color_override("font_shadow_color", Color8(0, 80, 20, 180))
		else:
			val_lbl.add_theme_color_override("font_color", Color8(255, 95, 105))
			val_lbl.add_theme_color_override("font_shadow_color", Color8(100, 10, 20, 180))
		val_lbl.add_theme_constant_override("shadow_offset_y", 1)
		val_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		inner_vbox.add_child(val_lbl)

		if opp_str != "":
			var opp_lbl = Label.new()
			opp_lbl.text = opp_str
			opp_lbl.add_theme_font_override("font", custom_font)
			opp_lbl.add_theme_font_size_override("font_size", tile_sub_fs)
			opp_lbl.add_theme_color_override("font_color", Color.WHITE)
			opp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			opp_lbl.clip_text = true
			opp_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			inner_vbox.add_child(opp_lbl)

		return p

	# --- 1. FAVORITE TEAM SPOTLIGHT CARD (or Selection Prompt if not set) ---
	if Global.favorite_team != "":
		var f_played = 0; var f_wins = 0; var f_draws = 0; var f_losses = 0
		var f_goals_f = 0; var f_goals_a = 0
		var f_clean_sheets = 0
		var f_yellow = 0; var f_red = 0
		var f_biggest_win_score = "-"
		var f_biggest_win_opp = ""
		var f_biggest_diff = -1
		var f_biggest_loss_score = "-"
		var f_biggest_loss_opp = ""
		var f_biggest_loss_diff = -1
		var fav_recent_results = []

		for i in range(history.size() - 1, -1, -1):
			var m = history[i]
			var m_home = m.get("home", "")
			var m_away = m.get("away", "")
			var m_h_score = int(m.get("home_score", m.get("score_h", 0)))
			var m_a_score = int(m.get("away_score", m.get("score_a", 0)))

			var is_h = Global.is_team_match(m_home, Global.favorite_team)
			var is_a = Global.is_team_match(m_away, Global.favorite_team)

			if is_h or is_a:
				var fav_s = m_h_score if is_h else m_a_score
				var opp_s = m_a_score if is_h else m_h_score
				var opp_name = m_away if is_h else m_home

				f_played += 1
				f_goals_f += fav_s
				f_goals_a += opp_s
				f_yellow += int(m.get("home_yellow" if is_h else "away_yellow", 0))
				f_red += int(m.get("home_red" if is_h else "away_red", 0))
				if opp_s == 0:
					f_clean_sheets += 1

				if fav_s > opp_s:
					f_wins += 1
					var d = fav_s - opp_s
					if d > f_biggest_diff:
						f_biggest_diff = d
						f_biggest_win_score = "%d - %d" % [fav_s, opp_s]
						f_biggest_win_opp = "vs " + Global.get_team_display_name(opp_name)
					if fav_recent_results.size() < 5:
						var c = "W"
						match lang:
							"TR": c = "G"
							"ESP", "POR", "ITA", "FRA": c = "V"
							"RUS": c = "В"
							"UZB": c = "G"
							"DEU": c = "S"
						fav_recent_results.append({"char": c, "col": Color8(34, 160, 75)})
				elif opp_s > fav_s:
					f_losses += 1
					var d = opp_s - fav_s
					if d > f_biggest_loss_diff:
						f_biggest_loss_diff = d
						f_biggest_loss_score = "%d - %d" % [fav_s, opp_s]
						f_biggest_loss_opp = "vs " + Global.get_team_display_name(opp_name)
					if fav_recent_results.size() < 5:
						var c = "L"
						match lang:
							"TR", "UZB": c = "M"
							"ESP", "POR", "FRA": c = "D"
							"ITA": c = "S"
							"RUS": c = "П"
							"DEU": c = "N"
						fav_recent_results.append({"char": c, "col": Color8(200, 45, 50)})
				else:
					f_draws += 1
					if fav_recent_results.size() < 5:
						var c = "D"
						match lang:
							"TR": c = "B"
							"ESP", "POR": c = "E"
							"ITA": c = "P"
							"RUS": c = "Н"
							"UZB": c = "D"
							"DEU": c = "U"
							"FRA": c = "N"
						fav_recent_results.append({"char": c, "col": Color8(210, 150, 20)})

		fav_recent_results.reverse() # Chronological: oldest to newest
		var win_rate = int((float(f_wins) / float(f_played)) * 100.0) if f_played > 0 else 0

		var fav_card = create_card_panel.call()
		fav_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		fav_card.size_flags_stretch_ratio = 1.15
		var fav_vbox = VBoxContainer.new()
		fav_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		fav_vbox.add_theme_constant_override("separation", int(clamp(round(5.0 * ui_s), 4, 10)))
		fav_card.add_child(fav_vbox)

		# Hero Title Header Row with Badge & Form on One Line
		var fav_header_hbox = HBoxContainer.new()
		fav_header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		fav_header_hbox.add_theme_constant_override("separation", 8)
		fav_vbox.add_child(fav_header_hbox)

		var f_title = Label.new()
		var f_template = LANG[lang]["STATS_TEAM"]
		f_title.text = (f_template % Global.get_team_display_name(Global.favorite_team)).to_upper()
		f_title.add_theme_font_override("font", custom_font)
		f_title.add_theme_font_size_override("font_size", int(clamp(round(24.0 * ui_s), 21, 30)))
		f_title.add_theme_color_override("font_color", Color.WHITE)
		f_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		f_title.add_theme_constant_override("shadow_offset_y", 2)
		f_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT if fav_recent_results.size() > 0 else HORIZONTAL_ALIGNMENT_CENTER
		f_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		f_title.clip_text = true
		f_title.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
		ui_labels.append({"node": f_title, "key": "STATS_TEAM", "type": "label_team_stats"})
		fav_header_hbox.add_child(f_title)

		# Form Guide Badges inline with Favorite Team Header
		if fav_recent_results.size() > 0:
			var form_hbox = HBoxContainer.new()
			form_hbox.alignment = BoxContainer.ALIGNMENT_END
			form_hbox.add_theme_constant_override("separation", 5)
			fav_header_hbox.add_child(form_hbox)

			var form_title = Label.new()
			form_title.text = LANG[lang].get("STATS_FORM", "Son 5 Maç") + ":"
			form_title.add_theme_font_override("font", custom_font)
			form_title.add_theme_font_size_override("font_size", int(clamp(round(16.0 * ui_s), 14, 20)))
			form_title.add_theme_color_override("font_color", Color.WHITE)
			form_title.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			ui_labels.append({"node": form_title, "key": "STATS_FORM", "type": "label"})
			form_hbox.add_child(form_title)

			for r in fav_recent_results:
				var fb_panel = PanelContainer.new()
				var fbs = StyleBoxFlat.new()
				fbs.bg_color = r["col"]
				fbs.corner_radius_top_left = 5; fbs.corner_radius_top_right = 5
				fbs.corner_radius_bottom_left = 5; fbs.corner_radius_bottom_right = 5
				fbs.content_margin_left = 4; fbs.content_margin_right = 4
				fbs.content_margin_top = 1; fbs.content_margin_bottom = 1
				fb_panel.add_theme_stylebox_override("panel", fbs)
				var fb_sz = int(clamp(round(22.0 * ui_s), 20, 28))
				fb_panel.custom_minimum_size = Vector2(fb_sz, fb_sz)
				fb_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER

				var fbl = Label.new()
				fbl.text = r["char"]
				fbl.add_theme_font_override("font", custom_font)
				fbl.add_theme_font_size_override("font_size", int(clamp(round(14.0 * ui_s), 13, 18)))
				fbl.add_theme_color_override("font_color", Color.WHITE)
				fbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				fbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
				fb_panel.add_child(fbl)
				form_hbox.add_child(fb_panel)

		# 2-column Grid for stats (Row 1 & Row 2)
		var fav_grid = GridContainer.new()
		fav_grid.columns = 2
		fav_grid.add_theme_constant_override("h_separation", 8)
		fav_grid.add_theme_constant_override("v_separation", int(clamp(round(5.0 * ui_s), 4, 8)))
		fav_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		fav_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		fav_grid.size_flags_stretch_ratio = 2.0
		fav_vbox.add_child(fav_grid)

		# Cell 1: Matches Played & Wins Breakdown
		var wdl_map = {
			"TR": ["G", "B", "M"], "ENG": ["W", "D", "L"], "ESP": ["V", "E", "D"],
			"POR": ["V", "E", "D"], "ITA": ["V", "P", "S"], "RUS": ["В", "Н", "П"],
			"UZB": ["G", "D", "M"], "DEU": ["S", "U", "N"], "FRA": ["V", "N", "D"]
		}
		var wdl = wdl_map.get(lang, ["W", "D", "L"])
		var wins_sub_str = "%d%s • %d%s • %d%s" % [f_wins, wdl[0], f_draws, wdl[1], f_losses, wdl[2]]
		fav_grid.add_child(create_stat_tile.call("FAV_STATS_PLAYED", str(f_played), wins_sub_str))

		# Cell 2: Win Rate with Progress Bar
		var wr_cell = PanelContainer.new()
		var wr_cs = StyleBoxFlat.new()
		var cell_bg = active_theme.bg_bottom.darkened(0.75) if is_buz else active_theme.bg_bottom.darkened(0.38)
		wr_cs.bg_color = Color(cell_bg.r, cell_bg.g, cell_bg.b, 0.94)
		wr_cs.corner_radius_top_left = 10; wr_cs.corner_radius_top_right = 10
		wr_cs.corner_radius_bottom_left = 10; wr_cs.corner_radius_bottom_right = 10
		wr_cs.border_width_left = 1; wr_cs.border_width_right = 1
		wr_cs.border_width_top = 1; wr_cs.border_width_bottom = 2
		wr_cs.border_color = active_theme.accent.darkened(0.4)
		wr_cs.content_margin_left = 8; wr_cs.content_margin_right = 8
		wr_cs.content_margin_top = tile_pad_v; wr_cs.content_margin_bottom = tile_pad_v
		wr_cell.add_theme_stylebox_override("panel", wr_cs)
		wr_cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		wr_cell.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var wr_inner_vb = VBoxContainer.new()
		wr_inner_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		wr_inner_vb.add_theme_constant_override("separation", 2 if ui_s >= 1.1 else 1)
		wr_cell.add_child(wr_inner_vb)

		var wr_lbl = Label.new()
		wr_lbl.text = LANG[lang].get("FAV_STATS_WINRATE", "Galibiyet Oranı")
		wr_lbl.add_theme_font_override("font", custom_font)
		wr_lbl.add_theme_font_size_override("font_size", tile_lbl_fs)
		wr_lbl.add_theme_color_override("font_color", Color.WHITE)
		wr_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ui_labels.append({"node": wr_lbl, "key": "FAV_STATS_WINRATE", "type": "label"})
		wr_inner_vb.add_child(wr_lbl)

		var wr_v = Label.new()
		wr_v.text = "%" + str(win_rate)
		wr_v.add_theme_font_override("font", custom_font)
		wr_v.add_theme_font_size_override("font_size", tile_val_fs)
		wr_v.add_theme_color_override("font_color", active_theme.accent)
		wr_v.add_theme_color_override("font_shadow_color", active_theme.accent.darkened(0.55))
		wr_v.add_to_group("ThemeStatValueNodes")
		wr_v.add_theme_constant_override("shadow_offset_y", 1)
		wr_v.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		wr_inner_vb.add_child(wr_v)

		var mini_prog = Control.new()
		mini_prog.custom_minimum_size = Vector2(int(clamp(round(85.0 * ui_s), 75, 115)), 6)
		mini_prog.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var wr_ratio = clamp(float(win_rate) / 100.0, 0.0, 1.0)
		var bar_acc = active_theme.accent
		mini_prog.draw.connect(func():
			var sz = mini_prog.size
			mini_prog.draw_rect(Rect2(0, 0, sz.x, sz.y), Color8(15, 25, 45, 220), true)
			if wr_ratio > 0.0:
				var fill_col = Color8(34, 197, 94) if wr_ratio >= 0.5 else bar_acc
				mini_prog.draw_rect(Rect2(0, 0, max(sz.x * wr_ratio, 4.0), sz.y), fill_col, true)
		)
		wr_inner_vb.add_child(mini_prog)
		fav_grid.add_child(wr_cell)

		# Cell 3: Goals For / Against (Atılan / Yenilen) with Color-Coded Averaj
		var goal_diff_val = f_goals_f - f_goals_a
		var goal_diff_str = (LANG[lang].get("GOALS_DIFF_LABEL", "Diff: %+d") % goal_diff_val)
		var diff_color = Color8(75, 235, 130) if goal_diff_val > 0 else (Color8(255, 110, 110) if goal_diff_val < 0 else Color.WHITE)
		fav_grid.add_child(create_stat_tile.call("FAV_STATS_GOALS_FOR", "%d / %d" % [int(f_goals_f), int(f_goals_a)], goal_diff_str, diff_color))

		# Cell 4: Yellow & Red Cards & Clean Sheets (Kartlar & Gol Yememe)
		var y_icon = preload("res://yellow_card_icon.svg") if ResourceLoader.exists("res://yellow_card_icon.svg") else null
		var r_icon = preload("res://red_card_icon.svg") if ResourceLoader.exists("res://red_card_icon.svg") else null
		var card_cell = PanelContainer.new()
		var card_cs = StyleBoxFlat.new()
		card_cs.bg_color = Color(cell_bg.r, cell_bg.g, cell_bg.b, 0.94)
		card_cs.corner_radius_top_left = 10; card_cs.corner_radius_top_right = 10
		card_cs.corner_radius_bottom_left = 10; card_cs.corner_radius_bottom_right = 10
		card_cs.border_width_left = 1; card_cs.border_width_right = 1
		card_cs.border_width_top = 1; card_cs.border_width_bottom = 2
		card_cs.border_color = active_theme.accent.darkened(0.4)
		card_cs.content_margin_left = 8; card_cs.content_margin_right = 8
		card_cs.content_margin_top = tile_pad_v
		card_cs.content_margin_bottom = tile_pad_v
		card_cell.add_theme_stylebox_override("panel", card_cs)
		card_cell.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		card_cell.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var card_inner_vb = VBoxContainer.new()
		card_inner_vb.alignment = BoxContainer.ALIGNMENT_CENTER
		card_inner_vb.add_theme_constant_override("separation", 2 if ui_s >= 1.1 else 1)
		card_cell.add_child(card_inner_vb)

		var cards_title_lbl = Label.new()
		cards_title_lbl.text = LANG[lang].get("FAV_STATS_CARDS", "Kartlar")
		cards_title_lbl.add_theme_font_override("font", custom_font)
		cards_title_lbl.add_theme_font_size_override("font_size", tile_lbl_fs)
		cards_title_lbl.add_theme_color_override("font_color", Color.WHITE)
		cards_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ui_labels.append({"node": cards_title_lbl, "key": "FAV_STATS_CARDS", "type": "label"})
		card_inner_vb.add_child(cards_title_lbl)

		var card_chips_hb = HBoxContainer.new()
		card_chips_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		card_chips_hb.add_theme_constant_override("separation", 10)
		card_inner_vb.add_child(card_chips_hb)

		# Yellow chip
		var y_hb = HBoxContainer.new()
		y_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		y_hb.add_theme_constant_override("separation", 4)
		var card_ic_sz = int(clamp(round(16.0 * ui_s), 14, 21))
		if y_icon:
			var yic = TextureRect.new(); yic.texture = y_icon
			yic.custom_minimum_size = Vector2(card_ic_sz, card_ic_sz)
			yic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			yic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			y_hb.add_child(yic)
		var yv = Label.new()
		yv.text = str(int(f_yellow))
		yv.add_theme_font_override("font", custom_font)
		yv.add_theme_font_size_override("font_size", tile_val_fs)
		yv.add_theme_color_override("font_color", Color8(255, 230, 80))
		y_hb.add_child(yv)
		card_chips_hb.add_child(y_hb)

		# Red chip
		var r_hb = HBoxContainer.new()
		r_hb.alignment = BoxContainer.ALIGNMENT_CENTER
		r_hb.add_theme_constant_override("separation", 4)
		if r_icon:
			var ric = TextureRect.new(); ric.texture = r_icon
			ric.custom_minimum_size = Vector2(card_ic_sz, card_ic_sz)
			ric.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ric.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			r_hb.add_child(ric)
		var rv = Label.new()
		rv.text = str(int(f_red))
		rv.add_theme_font_override("font", custom_font)
		rv.add_theme_font_size_override("font_size", tile_val_fs)
		rv.add_theme_color_override("font_color", Color8(255, 90, 90))
		r_hb.add_child(rv)
		card_chips_hb.add_child(r_hb)

		# Clean Sheet Subtitle
		var cs_lbl = Label.new()
		cs_lbl.text = LANG[lang].get("STATS_CLEAN_SHEETS", "%d Maç Gol Yemedi") % f_clean_sheets
		cs_lbl.add_theme_font_override("font", custom_font)
		cs_lbl.add_theme_font_size_override("font_size", tile_sub_fs)
		cs_lbl.add_theme_color_override("font_color", Color.WHITE)
		cs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_inner_vb.add_child(cs_lbl)

		fav_grid.add_child(card_cell)

		# Row 3 (2 columns): Biggest Win & Biggest Defeat (Vertical Layout - Zero Overflow!)
		var win_loss_grid = GridContainer.new()
		win_loss_grid.columns = 2
		win_loss_grid.add_theme_constant_override("h_separation", 8)
		win_loss_grid.add_theme_constant_override("v_separation", 4)
		win_loss_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		win_loss_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		win_loss_grid.size_flags_stretch_ratio = 1.0
		fav_vbox.add_child(win_loss_grid)

		win_loss_grid.add_child(create_win_loss_box.call("FAV_STATS_BIGGEST_WIN", f_biggest_win_score, f_biggest_win_opp, true))
		win_loss_grid.add_child(create_win_loss_box.call("FAV_STATS_BIGGEST_LOSS", f_biggest_loss_score, f_biggest_loss_opp, false))

		vbox.add_child(fav_card)
	else:
		# Call-to-action Card: Prompt player to select a favorite team & link directly to Team Selection!
		var cta_card = create_card_panel.call()
		cta_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cta_card.size_flags_stretch_ratio = 0.90
		cta_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		cta_card.gui_input.connect(func(ev: InputEvent):
			if (ev is InputEventMouseButton and ev.pressed and ev.button_index == MOUSE_BUTTON_LEFT) or (ev is InputEventScreenTouch and ev.pressed):
				_navigate_to_favorite_team_selection()
		)

		var cta_vbox = VBoxContainer.new()
		cta_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		cta_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		cta_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		cta_vbox.add_theme_constant_override("separation", int(clamp(round(12.0 * ui_s), 8, 18)))
		cta_card.add_child(cta_vbox)

		var fav_badge_sz = int(clamp(round(62.0 * ui_s), 52, 78))
		var fav_badge_panel = PanelContainer.new()
		fav_badge_panel.custom_minimum_size = Vector2(fav_badge_sz, fav_badge_sz)
		fav_badge_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		fav_badge_panel.mouse_filter = Control.MOUSE_FILTER_PASS
		var fbp_style = StyleBoxFlat.new()
		var fbp_bg = active_theme.bg_bottom.darkened(0.72) if is_buz else active_theme.bg_bottom.darkened(0.36)
		fbp_style.bg_color = Color(fbp_bg.r, fbp_bg.g, fbp_bg.b, 0.95)
		var fbp_r = int(round(fav_badge_sz * 0.5))
		fbp_style.corner_radius_top_left = fbp_r; fbp_style.corner_radius_top_right = fbp_r
		fbp_style.corner_radius_bottom_left = fbp_r; fbp_style.corner_radius_bottom_right = fbp_r
		fbp_style.border_width_left = 2; fbp_style.border_width_right = 2
		fbp_style.border_width_top = 2; fbp_style.border_width_bottom = 3
		fbp_style.border_color = active_theme.accent
		fav_badge_panel.add_theme_stylebox_override("panel", fbp_style)
		cta_vbox.add_child(fav_badge_panel)

		var fav_badge_center = CenterContainer.new()
		fav_badge_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		fav_badge_center.mouse_filter = Control.MOUSE_FILTER_PASS
		fav_badge_panel.add_child(fav_badge_center)

		var shield_ic = TextureRect.new()
		shield_ic.texture = preload("res://fav_shield_icon.svg") if ResourceLoader.exists("res://fav_shield_icon.svg") else preload("res://star_icon.svg")
		var sh_sz = int(clamp(round(32.0 * ui_s), 26, 42))
		shield_ic.custom_minimum_size = Vector2(sh_sz, sh_sz)
		shield_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shield_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		shield_ic.mouse_filter = Control.MOUSE_FILTER_PASS
		fav_badge_center.add_child(shield_ic)

		var cta_title = Label.new()
		cta_title.text = LANG[lang].get("STATS_FAV_EMPTY_TITLE", "FAVORİ TAKIMINI BELİRLE")
		cta_title.add_theme_font_override("font", custom_font)
		cta_title.add_theme_font_size_override("font_size", int(clamp(round(28.0 * ui_s), 24, 36)))
		cta_title.add_theme_color_override("font_color", Color.WHITE)
		cta_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		cta_title.add_theme_constant_override("shadow_offset_y", 2)
		cta_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cta_title.mouse_filter = Control.MOUSE_FILTER_PASS
		ui_labels.append({"node": cta_title, "key": "STATS_FAV_EMPTY_TITLE", "type": "label"})
		cta_vbox.add_child(cta_title)

		var cta_desc = Label.new()
		cta_desc.text = LANG[lang].get("STATS_SELECT_FAV_PROMPT", "Takımına özel rekorları ve detaylı istatistikleri görmek için favori takımını seç!")
		cta_desc.add_theme_font_override("font", custom_font)
		cta_desc.add_theme_font_size_override("font_size", int(clamp(round(21.0 * ui_s), 18, 27)))
		cta_desc.add_theme_color_override("font_color", Color.WHITE)
		cta_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cta_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
		cta_desc.mouse_filter = Control.MOUSE_FILTER_PASS
		ui_labels.append({"node": cta_desc, "key": "STATS_SELECT_FAV_PROMPT", "type": "label"})
		cta_vbox.add_child(cta_desc)

		var cta_btn = Button.new()
		cta_btn.text = LANG[lang].get("STATS_CHOOSE_FAV_BTN", "FAVORİ TAKIM SEÇ")
		if ResourceLoader.exists("res://star_icon.svg"):
			cta_btn.icon = preload("res://star_icon.svg")
			cta_btn.expand_icon = true
			cta_btn.add_theme_constant_override("icon_max_width", int(clamp(round(20.0 * ui_s), 18, 26)))
			cta_btn.add_theme_constant_override("h_separation", 8)
		cta_btn.add_theme_font_override("font", custom_font)
		cta_btn.add_theme_font_size_override("font_size", int(clamp(round(24.0 * ui_s), 21, 30)))
		cta_btn.add_theme_color_override("font_color", Color.WHITE)
		cta_btn.custom_minimum_size = Vector2(int(clamp(round(245.0 * ui_s), 220, 310)), int(clamp(round(54.0 * ui_s), 48, 68)))
		cta_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		apply_3d_style_to_button(cta_btn, active_theme.accent, active_theme.accent.darkened(0.35), 14, 4, 20, 10)
		cta_btn.pressed.connect(func():
			_navigate_to_favorite_team_selection()
		)
		ui_labels.append({"node": cta_btn, "key": "STATS_CHOOSE_FAV_BTN", "type": "button"})
		cta_vbox.add_child(cta_btn)

		vbox.add_child(cta_card)

	# --- 2. GENERAL STATS & RECENT MATCHES ---
	if history.is_empty():
		var empty_card = create_card_panel.call()
		empty_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_card.size_flags_stretch_ratio = 1.20
		var empty_vbox = VBoxContainer.new()
		empty_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		empty_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		empty_vbox.add_theme_constant_override("separation", int(clamp(round(16.0 * ui_s), 12, 24)))
		empty_card.add_child(empty_vbox)

		var match_badge_sz = int(clamp(round(72.0 * ui_s), 58, 92))
		var match_badge_panel = PanelContainer.new()
		match_badge_panel.custom_minimum_size = Vector2(match_badge_sz, match_badge_sz)
		match_badge_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		var mbp_style = StyleBoxFlat.new()
		var mbp_bg = active_theme.bg_bottom.darkened(0.72) if is_buz else active_theme.bg_bottom.darkened(0.36)
		mbp_style.bg_color = Color(mbp_bg.r, mbp_bg.g, mbp_bg.b, 0.95)
		var mbp_r = int(round(match_badge_sz * 0.5))
		mbp_style.corner_radius_top_left = mbp_r; mbp_style.corner_radius_top_right = mbp_r
		mbp_style.corner_radius_bottom_left = mbp_r; mbp_style.corner_radius_bottom_right = mbp_r
		mbp_style.border_width_left = 2; mbp_style.border_width_right = 2
		mbp_style.border_width_top = 2; mbp_style.border_width_bottom = 3
		mbp_style.border_color = active_theme.accent
		match_badge_panel.add_theme_stylebox_override("panel", mbp_style)
		empty_vbox.add_child(match_badge_panel)

		var match_badge_center = CenterContainer.new()
		match_badge_center.set_anchors_preset(Control.PRESET_FULL_RECT)
		match_badge_panel.add_child(match_badge_center)

		var ball_icon = TextureRect.new()
		if ResourceLoader.exists("res://soccer_ball_icon.svg"):
			ball_icon.texture = preload("res://soccer_ball_icon.svg")
		elif ResourceLoader.exists("res://statsicon.svg"):
			ball_icon.texture = preload("res://statsicon.svg")
		if ball_icon.texture:
			var b_sz = int(clamp(round(38.0 * ui_s), 30, 50))
			ball_icon.custom_minimum_size = Vector2(b_sz, b_sz)
			ball_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			ball_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
			match_badge_center.add_child(ball_icon)

		var no_data_lbl = Label.new()
		no_data_lbl.text = LANG[lang]["STATS_NO_DATA"]
		no_data_lbl.add_theme_font_override("font", custom_font)
		no_data_lbl.add_theme_font_size_override("font_size", int(clamp(round(27.0 * ui_s), 23, 35)))
		no_data_lbl.add_theme_color_override("font_color", Color.WHITE)
		no_data_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		no_data_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		ui_labels.append({"node": no_data_lbl, "key": "STATS_NO_DATA", "type": "label"})
		empty_vbox.add_child(no_data_lbl)

		var start_btn = Button.new()
		start_btn.text = LANG[lang].get("START_MATCH", "MAÇI BAŞLAT")
		if ResourceLoader.exists("res://match_start_arrow.svg"):
			start_btn.icon = preload("res://match_start_arrow.svg")
			start_btn.expand_icon = true
			start_btn.add_theme_constant_override("icon_max_width", int(clamp(round(20.0 * ui_s), 18, 26)))
			start_btn.add_theme_constant_override("h_separation", 8)
		start_btn.add_theme_font_override("font", custom_font)
		start_btn.add_theme_font_size_override("font_size", int(clamp(round(26.0 * ui_s), 22, 32)))
		start_btn.add_theme_color_override("font_color", Color.WHITE)
		start_btn.custom_minimum_size = Vector2(int(clamp(round(245.0 * ui_s), 220, 310)), int(clamp(round(58.0 * ui_s), 52, 74)))
		start_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		apply_3d_style_to_button(start_btn, active_theme.accent, active_theme.accent.darkened(0.35), 14, 4, 24, 12)
		start_btn.pressed.connect(func():
			Global.play_click()
			_switch_tab(1)
		)
		ui_labels.append({"node": start_btn, "key": "START_MATCH", "type": "button"})
		empty_vbox.add_child(start_btn)

		vbox.add_child(empty_card)
	else:
		# Compute General Tournament Stats
		var total = history.size()
		var most_goals_match = history[0]
		var most_diff_match = history[0]
		var most_diff_val = 0
		var home_wins = 0; var away_wins = 0; var draws = 0
		var total_goals_tournament = 0

		for m in history:
			var h_score = int(m.get("home_score", m.get("score_h", 0)))
			var a_score = int(m.get("away_score", m.get("score_a", 0)))
			var goals = h_score + a_score
			total_goals_tournament += goals
			var diff = abs(h_score - a_score)

			var mg_h = int(most_goals_match.get("home_score", most_goals_match.get("score_h", 0)))
			var mg_a = int(most_goals_match.get("away_score", most_goals_match.get("score_a", 0)))
			if goals > (mg_h + mg_a):
				most_goals_match = m

			if diff > most_diff_val:
				most_diff_val = diff
				most_diff_match = m

			if h_score > a_score: home_wins += 1
			elif a_score > h_score: away_wins += 1
			else: draws += 1

		# General Stats Card
		var gen_card = create_card_panel.call()
		gen_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gen_card.size_flags_stretch_ratio = 1.2
		var gen_vbox = VBoxContainer.new()
		gen_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gen_vbox.add_theme_constant_override("separation", int(clamp(round(6.0 * ui_s), 4, 10)))
		gen_card.add_child(gen_vbox)

		var gen_title = Label.new()
		gen_title.text = LANG[lang]["STATS_GENERAL"].to_upper()
		gen_title.add_theme_font_override("font", custom_font)
		gen_title.add_theme_font_size_override("font_size", int(clamp(round(24.0 * ui_s), 21, 30)))
		gen_title.add_theme_color_override("font_color", Color.WHITE)
		gen_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		gen_title.add_theme_constant_override("shadow_offset_y", 2)
		gen_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		ui_labels.append({"node": gen_title, "key": "STATS_GENERAL", "type": "label_upper"})
		gen_vbox.add_child(gen_title)

		# 4 Mini KPI boxes in 4 columns with Percentage Subtitles
		var kpi_grid = GridContainer.new()
		kpi_grid.columns = 4
		kpi_grid.add_theme_constant_override("h_separation", 6)
		kpi_grid.add_theme_constant_override("v_separation", 4)
		kpi_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		kpi_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gen_vbox.add_child(kpi_grid)

		var add_kpi = func(k_key: String, k_val: String, sub_str: String = ""):
			var kp = PanelContainer.new()
			kp.mouse_filter = Control.MOUSE_FILTER_PASS
			var kps = StyleBoxFlat.new()
			var cell_bg = active_theme.bg_bottom.darkened(0.75) if is_buz else active_theme.bg_bottom.darkened(0.4)
			kps.bg_color = Color(cell_bg.r, cell_bg.g, cell_bg.b, 0.94)
			kps.corner_radius_top_left = 10; kps.corner_radius_top_right = 10
			kps.corner_radius_bottom_left = 10; kps.corner_radius_bottom_right = 10
			kps.border_width_left = 1; kps.border_width_right = 1
			kps.border_width_top = 1; kps.border_width_bottom = 2
			kps.border_color = active_theme.accent.darkened(0.45)
			kps.content_margin_left = 4; kps.content_margin_right = 4
			kps.content_margin_top = tile_pad_v
			kps.content_margin_bottom = tile_pad_v
			kp.add_theme_stylebox_override("panel", kps)
			kp.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			kp.size_flags_vertical = Control.SIZE_EXPAND_FILL

			var kvbox = VBoxContainer.new()
			kvbox.mouse_filter = Control.MOUSE_FILTER_PASS
			kvbox.alignment = BoxContainer.ALIGNMENT_CENTER
			kvbox.add_theme_constant_override("separation", 2 if ui_s >= 1.1 else 0)
			kp.add_child(kvbox)

			var kl = Label.new()
			kl.text = LANG[lang].get(k_key, k_key)
			kl.add_theme_font_override("font", custom_font)
			kl.add_theme_font_size_override("font_size", int(clamp(round(15.0 * ui_s), 13, 19)))
			kl.add_theme_color_override("font_color", Color.WHITE)
			kl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			ui_labels.append({"node": kl, "key": k_key, "type": "label"})
			kvbox.add_child(kl)

			var kv = Label.new()
			kv.text = k_val
			kv.add_theme_font_override("font", custom_font)
			kv.add_theme_font_size_override("font_size", int(clamp(round(23.0 * ui_s), 19, 30)))
			kv.add_theme_color_override("font_color", active_theme.accent)
			kv.add_theme_color_override("font_shadow_color", active_theme.accent.darkened(0.55))
			kv.add_to_group("ThemeStatValueNodes")
			kv.add_theme_constant_override("shadow_offset_y", 1)
			kv.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			kvbox.add_child(kv)

			if sub_str != "":
				var ksub = Label.new()
				ksub.text = sub_str
				ksub.add_theme_font_override("font", custom_font)
				ksub.add_theme_font_size_override("font_size", tile_sub_fs)
				ksub.add_theme_color_override("font_color", Color.WHITE)
				ksub.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
				kvbox.add_child(ksub)

			kpi_grid.add_child(kp)

		var hw_pct = "%d%%" % int((float(home_wins) / float(total)) * 100.0) if total > 0 else "0%"
		var aw_pct = "%d%%" % int((float(away_wins) / float(total)) * 100.0) if total > 0 else "0%"
		var dr_pct = "%d%%" % int((float(draws) / float(total)) * 100.0) if total > 0 else "0%"

		add_kpi.call("STATS_TOTAL", str(total), "")
		add_kpi.call("STATS_HOME_W", str(home_wins), hw_pct)
		add_kpi.call("STATS_AWAY_W", str(away_wins), aw_pct)
		add_kpi.call("STATS_DRAW", str(draws), dr_pct)

		# 2-Column Grid for Tournament Goals & Average Goals per match
		var goals_grid = GridContainer.new()
		goals_grid.columns = 2
		goals_grid.add_theme_constant_override("h_separation", 8)
		goals_grid.add_theme_constant_override("v_separation", 4)
		goals_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		goals_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gen_vbox.add_child(goals_grid)

		var avg_goals_val = (float(total_goals_tournament) / float(total)) if total > 0 else 0.0
		var avg_goals_str = "%.1f" % avg_goals_val

		goals_grid.add_child(create_stat_tile.call("STATS_TOTAL_GOALS", str(total_goals_tournament), LANG[lang].get("GOALS_SUFFIX", "Gol")))
		goals_grid.add_child(create_stat_tile.call("STATS_AVG_GOALS", avg_goals_str, LANG[lang].get("GOALS_SUFFIX", "Gol") + " / " + (LANG[lang].get("STATS_TOTAL", "Maç")).to_lower()))

		# Highlight Record Rows side-by-side in 2 columns to fit cleanly without scrolling
		var records_grid = GridContainer.new()
		records_grid.columns = 2
		records_grid.add_theme_constant_override("h_separation", 8)
		records_grid.add_theme_constant_override("v_separation", 4)
		records_grid.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		records_grid.size_flags_vertical = Control.SIZE_EXPAND_FILL
		gen_vbox.add_child(records_grid)

		var mg = most_goals_match
		var mg_h = int(mg.get("home_score", mg.get("score_h", 0)))
		var mg_a = int(mg.get("away_score", mg.get("score_a", 0)))
		records_grid.add_child(create_stat_tile.call("STATS_MOST_GOALS", "%s %d - %d %s" % [Global.get_team_display_name(mg.get("home", "")), mg_h, mg_a, Global.get_team_display_name(mg.get("away", ""))], LANG[lang].get("STATS_MOST_GOALS", "En Çok Gol")))

		if most_diff_val > 0:
			var md = most_diff_match
			var md_h = int(md.get("home_score", md.get("score_h", 0)))
			var md_a = int(md.get("away_score", md.get("score_a", 0)))
			records_grid.add_child(create_stat_tile.call("STATS_BIGGEST_WIN", "%s %d - %d %s" % [Global.get_team_display_name(md.get("home", "")), md_h, md_a, Global.get_team_display_name(md.get("away", ""))], LANG[lang].get("STATS_BIGGEST_WIN", "En Büyük Fark")))
		else:
			records_grid.add_child(create_stat_tile.call("STATS_BIGGEST_WIN", "-", LANG[lang].get("STATS_BIGGEST_WIN", "En Büyük Fark")))

		vbox.add_child(gen_card)

		# --- 3. RECENT MATCHES CARD ---
		var rec_card = create_card_panel.call()
		rec_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rec_card.size_flags_stretch_ratio = 1.35
		var rec_vbox = VBoxContainer.new()
		rec_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
		rec_vbox.add_theme_constant_override("separation", int(clamp(round(5.0 * ui_s), 3, 9)))
		rec_card.add_child(rec_vbox)

		var recent_title = Label.new()
		recent_title.text = LANG[lang]["STATS_RECENT"].to_upper().replace("I", "I")
		recent_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		recent_title.add_theme_font_override("font", custom_font)
		recent_title.add_theme_font_size_override("font_size", int(clamp(round(24.0 * ui_s), 21, 30)))
		recent_title.add_theme_color_override("font_color", Color.WHITE)
		recent_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		recent_title.add_theme_constant_override("shadow_offset_y", 2)
		ui_labels.append({"node": recent_title, "key": "STATS_RECENT", "type": "label_upper"})
		rec_vbox.add_child(recent_title)

		var shown = min(history.size(), 4 if is_compact_h else 5)
		for i in range(history.size() - 1, history.size() - 1 - shown, -1):
			var m = history[i]
			var m_home = m.get("home", "")
			var m_away = m.get("away", "")
			var m_h_score = int(m.get("home_score", m.get("score_h", 0)))
			var m_a_score = int(m.get("away_score", m.get("score_a", 0)))

			var m_panel = PanelContainer.new()
			m_panel.mouse_filter = Control.MOUSE_FILTER_PASS
			var m_style = StyleBoxFlat.new()
			var match_bg = active_theme.bg_bottom.darkened(0.75) if is_buz else active_theme.bg_bottom.darkened(0.38)
			m_style.bg_color = Color(match_bg.r, match_bg.g, match_bg.b, 0.94)
			m_style.corner_radius_top_left = 10; m_style.corner_radius_top_right = 10
			m_style.corner_radius_bottom_left = 10; m_style.corner_radius_bottom_right = 10
			m_style.border_width_left = 1; m_style.border_width_right = 1
			m_style.border_width_top = 1; m_style.border_width_bottom = 2
			m_style.border_color = active_theme.accent.darkened(0.45)
			m_style.content_margin_left = 10; m_style.content_margin_right = 10
			var m_pad_v = int(clamp(round(4.0 * ui_s), 2, 9))
			m_style.content_margin_top = m_pad_v
			m_style.content_margin_bottom = m_pad_v
			m_panel.add_theme_stylebox_override("panel", m_style)
			m_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			m_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL

			var m_hbox = HBoxContainer.new()
			m_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
			m_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
			m_hbox.add_theme_constant_override("separation", 8)
			m_panel.add_child(m_hbox)

			# Result Badge
			var badge_char = "B"
			var badge_bg_col = Color8(210, 150, 20)
			var fav = Global.favorite_team

			var wdl_b = {
				"TR": ["G", "B", "M"], "ENG": ["W", "D", "L"], "ESP": ["V", "E", "D"],
				"POR": ["V", "E", "D"], "ITA": ["V", "P", "S"], "RUS": ["В", "Н", "П"],
				"UZB": ["G", "D", "M"], "DEU": ["S", "U", "N"], "FRA": ["V", "N", "D"]
			}.get(lang, ["W", "D", "L"])
			if fav != "" and (m_home == fav or m_away == fav):
				var fav_won = (m_home == fav and m_h_score > m_a_score) or (m_away == fav and m_a_score > m_h_score)
				var fav_lost = (m_home == fav and m_h_score < m_a_score) or (m_away == fav and m_a_score < m_h_score)
				if fav_won:
					badge_bg_col = Color8(34, 160, 75)
					badge_char = wdl_b[0]
				elif fav_lost:
					badge_bg_col = Color8(200, 45, 50)
					badge_char = wdl_b[2]
				else:
					badge_bg_col = Color8(210, 150, 20)
					badge_char = wdl_b[1]
			else:
				if m_h_score > m_a_score or m_a_score > m_h_score:
					badge_bg_col = Color8(34, 160, 75)
					badge_char = wdl_b[0]
				else:
					badge_bg_col = Color8(210, 150, 20)
					badge_char = wdl_b[1]

			var badge_p = PanelContainer.new()
			var bps = StyleBoxFlat.new()
			bps.bg_color = badge_bg_col
			bps.corner_radius_top_left = 5; bps.corner_radius_top_right = 5
			bps.corner_radius_bottom_left = 5; bps.corner_radius_bottom_right = 5
			bps.content_margin_left = 4; bps.content_margin_right = 4
			bps.content_margin_top = 1; bps.content_margin_bottom = 1
			badge_p.add_theme_stylebox_override("panel", bps)
			var b_sz = int(clamp(round(23.0 * ui_s), 21, 29))
			badge_p.custom_minimum_size = Vector2(b_sz, b_sz)
			badge_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER

			var bl = Label.new()
			bl.text = badge_char
			bl.add_theme_font_override("font", custom_font)
			bl.add_theme_font_size_override("font_size", int(clamp(round(15.0 * ui_s), 14, 19)))
			bl.add_theme_color_override("font_color", Color.WHITE)
			bl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			bl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			badge_p.add_child(bl)
			m_hbox.add_child(badge_p)

			# Home team (overflow protected + ellipsis)
			var m_team_fs = int(clamp(round(19.0 * ui_s), 16, 24))
			var hl = Label.new()
			hl.text = Global.get_team_display_name(m_home)
			hl.add_theme_font_override("font", custom_font)
			hl.add_theme_font_size_override("font_size", m_team_fs)
			if fav != "" and m_home == fav:
				hl.add_theme_color_override("font_color", active_theme.accent)
			else:
				hl.add_theme_color_override("font_color", Color.WHITE)
			hl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
			hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			hl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			hl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			hl.clip_text = true
			m_hbox.add_child(hl)

			# Score Pill
			var sc_p = PanelContainer.new()
			var sc_s = StyleBoxFlat.new()
			var sc_bg = active_theme.bg_bottom.darkened(0.85) if is_buz else active_theme.bg_bottom.darkened(0.55)
			sc_s.bg_color = Color(sc_bg.r, sc_bg.g, sc_bg.b, 0.95)
			sc_s.corner_radius_top_left = 6; sc_s.corner_radius_top_right = 6
			sc_s.corner_radius_bottom_left = 6; sc_s.corner_radius_bottom_right = 6
			sc_s.border_width_bottom = 2
			sc_s.border_color = active_theme.accent.darkened(0.3)
			sc_s.content_margin_left = 8; sc_s.content_margin_right = 8
			sc_s.content_margin_top = 1; sc_s.content_margin_bottom = 1
			sc_p.add_theme_stylebox_override("panel", sc_s)
			sc_p.custom_minimum_size = Vector2(int(clamp(round(60.0 * ui_s), 54, 78)), int(clamp(round(25.0 * ui_s), 23, 34)))
			sc_p.size_flags_vertical = Control.SIZE_SHRINK_CENTER

			var scl = Label.new()
			scl.text = "%d - %d" % [m_h_score, m_a_score]
			scl.add_theme_font_override("font", custom_font)
			scl.add_theme_font_size_override("font_size", int(clamp(round(20.0 * ui_s), 17, 26)))
			scl.add_theme_color_override("font_color", Color8(255, 220, 70))
			scl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			scl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			sc_p.add_child(scl)
			m_hbox.add_child(sc_p)

			# Away team (overflow protected + ellipsis)
			var al = Label.new()
			al.text = Global.get_team_display_name(m_away)
			al.add_theme_font_override("font", custom_font)
			al.add_theme_font_size_override("font_size", m_team_fs)
			if fav != "" and m_away == fav:
				al.add_theme_color_override("font_color", active_theme.accent)
			else:
				al.add_theme_color_override("font_color", Color.WHITE)
			al.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
			al.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			al.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			al.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
			al.clip_text = true
			m_hbox.add_child(al)

			rec_vbox.add_child(m_panel)

		vbox.add_child(rec_card)

	# Bottom minimal breathing spacer (content fits on screen without vertical scrolling)
	var sp_bot = Control.new()
	sp_bot.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(sp_bot)

	return page

# ======================================================
# SHOP TAB
# ======================================================
func _build_shop_tab() -> Control:
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	var page = Control.new()
	page.custom_minimum_size = Vector2(sw, sh)
	page.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	page.size_flags_vertical = Control.SIZE_EXPAND_FILL

	var margin = MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_top", 135 if is_tablet else 145)
	margin.add_theme_constant_override("margin_bottom", 90 if is_tablet else 95)
	margin.add_theme_constant_override("margin_left", 16)
	margin.add_theme_constant_override("margin_right", 16)
	page.add_child(margin)

	var main_vbox = VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	main_vbox.add_theme_constant_override("separation", 8)
	main_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	main_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	margin.add_child(main_vbox)

	# --- 1. SHOP TITLE & BALANCED CREDITS HEADER (Pinned at Top) ---
	var top_hbox = HBoxContainer.new()
	top_hbox.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	top_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_hbox.custom_minimum_size = Vector2(660, 60)
	top_hbox.add_theme_constant_override("separation", 10)
	main_vbox.add_child(top_hbox)

	# Left: Theme-Interactive Token Button (Matches Leaderboard & Top Button Standard: 130x60 container, 125x56 button)
	var cred_box = HBoxContainer.new()
	cred_box.alignment = BoxContainer.ALIGNMENT_BEGIN
	cred_box.custom_minimum_size = Vector2(130, 60)
	
	var cred_btn = Button.new()
	cred_btn.custom_minimum_size = Vector2(125, 56)
	cred_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	var cp_style = StyleBoxFlat.new()
	cp_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	cp_style.corner_radius_top_left = 16; cp_style.corner_radius_top_right = 16
	cp_style.corner_radius_bottom_left = 16; cp_style.corner_radius_bottom_right = 16
	cp_style.border_width_left = 2; cp_style.border_width_right = 2
	cp_style.border_width_top = 2; cp_style.border_width_bottom = 4
	cp_style.border_color = active_theme.accent
	cp_style.shadow_color = Color8(0, 0, 0, 100)
	cp_style.shadow_size = 6
	cp_style.content_margin_left = 10; cp_style.content_margin_right = 10
	cp_style.content_margin_top = 6; cp_style.content_margin_bottom = 6
	
	var cp_hover = cp_style.duplicate()
	cp_hover.bg_color = active_theme.bg_bottom.darkened(0.1)
	cp_hover.border_color = active_theme.accent.lightened(0.2)
	
	var cp_pressed = cp_style.duplicate()
	cp_pressed.border_width_bottom = 2
	cp_pressed.content_margin_top = 8
	
	cred_btn.add_theme_stylebox_override("normal", cp_style)
	cred_btn.add_theme_stylebox_override("hover", cp_hover)
	cred_btn.add_theme_stylebox_override("pressed", cp_pressed)
	cred_btn.add_theme_stylebox_override("focus", cp_style)
	cred_btn.pressed.connect(func():
		if Global.is_rewarded_ads_enabled():
			_show_admob_rewarded()
		else:
			Global.play_click()
			_open_lucky_wheel()
	)
	
	var cred_margin = MarginContainer.new()
	cred_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	cred_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cred_margin.add_theme_constant_override("margin_left", 8)
	cred_margin.add_theme_constant_override("margin_right", 8)
	cred_btn.add_child(cred_margin)
	
	var cred_inner = HBoxContainer.new()
	cred_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cred_inner.alignment = BoxContainer.ALIGNMENT_CENTER
	cred_inner.add_theme_constant_override("separation", 6)
	cred_margin.add_child(cred_inner)
	
	var coin_icon = TextureRect.new()
	coin_icon.texture = preload("res://jeton_icon.svg")
	coin_icon.custom_minimum_size = Vector2(26, 26)
	coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cred_inner.add_child(coin_icon)
	
	var cred_lbl = Label.new()
	cred_lbl.name = "AdCreditsLabel"
	cred_lbl.text = str(Global.ad_credits)
	cred_lbl.add_theme_font_override("font", custom_font)
	cred_lbl.add_theme_font_size_override("font_size", 28)
	cred_lbl.add_theme_color_override("font_color", Color8(255, 225, 60))
	cred_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	cred_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_apply_text_outline(cred_lbl, 4, Color8(0, 0, 0, 240))
	cred_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	cred_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	cred_lbl.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	cred_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cred_inner.add_child(cred_lbl)
	ui_labels.append({"node": cred_lbl, "key": "CURRENCY_VAL", "type": "currency_val"})
	
	cred_box.add_child(cred_btn)
	top_hbox.add_child(cred_box)

	var sp1 = Control.new(); sp1.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(sp1)

	# Center Title
	var title = create_label_node("SHOP_TITLE", white, 48 if is_tablet else 55)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 150))
	title.add_theme_constant_override("shadow_offset_y", 4)
	top_hbox.add_child(title)

	var sp2 = Control.new(); sp2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_hbox.add_child(sp2)

	# Right dummy balancer matching left box (130px) for pixel-perfect centering
	var right_box = Control.new()
	right_box.custom_minimum_size = Vector2(130, 60)
	top_hbox.add_child(right_box)

	# Main Menu & Stats Style Horizontal Separator Line (Pinned at Top)
	var shop_sep = HSeparator.new()
	var sep_style = StyleBoxLine.new()
	sep_style.color = active_theme.bg_bottom
	sep_style.thickness = 3
	shop_sep.add_theme_stylebox_override("separator", sep_style)
	main_vbox.add_child(shop_sep)
	ui_separators.append(shop_sep)

	# --- SCROLL CONTAINER FOR SHOP CONTENT (Adaptive viewport height, zero vertical dead space) ---
	var avail_h = max(480.0, sh - (305.0 if is_tablet else 320.0))
	var ui_s = clamp(avail_h / 1050.0, 0.84, 1.38)
	var is_compact_h = (avail_h < 880.0)
	var shop_scroll = ScrollContainer.new()
	shop_scroll_node = shop_scroll
	shop_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	shop_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	shop_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	main_vbox.add_child(shop_scroll)

	var vbox = VBoxContainer.new()
	vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	vbox.add_theme_constant_override("separation", int(clamp(round(9.0 * ui_s), 5, 16)))
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	shop_scroll.add_child(vbox)

	# --- 2. QUICK REWARDS ROW (Watch Video + Icon-Only Lucky Wheel) ---
	var reward_btn_h = int(clamp(round(52.0 * ui_s), 46, 72))
	var rewards_hbox = HBoxContainer.new()
	rewards_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	rewards_hbox.add_theme_constant_override("separation", 10)
	rewards_hbox.custom_minimum_size = Vector2(0, reward_btn_h)
	rewards_hbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(rewards_hbox)

	var ad_btn = Button.new()
	var shop_lang_dict = LANG.get(Global.current_lang, LANG["ENG"])
	var rewarded_active = Global.is_rewarded_ads_enabled()
	ad_btn.text = _get_shop_watch_ad_label() if rewarded_active else shop_lang_dict.get("SHOP_FREE_GIFT", "HEDİYE AL (+50 Jeton)")
	ad_btn.icon = TEX_VIDEO if rewarded_active else TEX_JETON
	ad_btn.expand_icon = true
	ad_btn.add_theme_constant_override("icon_max_width", int(clamp(round(26.0 * ui_s), 22, 34)))
	ad_btn.add_theme_constant_override("h_separation", 8)
	ad_btn.add_theme_font_override("font", custom_font)
	ad_btn.add_theme_font_size_override("font_size", int(clamp(round(22.0 * ui_s), 19, 28)))
	ad_btn.add_theme_color_override("font_color", Color.WHITE)
	ad_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	ad_btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	ad_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 190))
	ad_btn.add_theme_constant_override("shadow_offset_y", 2)
	_apply_text_outline(ad_btn, 3, Color8(0, 0, 0, 235))
	apply_3d_style_to_button(ad_btn, active_theme.accent.darkened(0.14), active_theme.accent.darkened(0.46), 12, 3, 14, 6)
	var ad_norm_sb = ad_btn.get_theme_stylebox("normal")
	if ad_norm_sb is StyleBoxFlat:
		ad_norm_sb.border_width_left = 2; ad_norm_sb.border_width_right = 2
		ad_norm_sb.border_width_top = 2; ad_norm_sb.border_width_bottom = 3
		ad_norm_sb.border_color = active_theme.accent.lightened(0.28)
	ad_btn.custom_minimum_size = Vector2(200, reward_btn_h)
	ad_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ad_btn.pressed.connect(_on_shop_reward_btn_pressed)

	var hourglass_tex = TEX_HOURGLASS
	var video_tex = TEX_VIDEO
	var gift_coin_tex = TEX_JETON
	var update_btn_display = func():
		if not is_instance_valid(ad_btn): return
		var cur_lang_dict = LANG.get(Global.current_lang, LANG["ENG"])
		if Global.is_rewarded_ads_enabled():
			if not Global.is_rewarded_ad_ready():
				var cd = int(ceil(Global.get_rewarded_ad_cooldown_left()))
				var mins = cd / 60
				var secs = cd % 60
				ad_btn.icon = hourglass_tex
				ad_btn.text = "%02d:%02d" % [mins, secs]
				ad_btn.modulate = Color(0.88, 0.88, 0.88, 0.92)
			else:
				ad_btn.icon = video_tex
				ad_btn.text = _get_shop_watch_ad_label()
				ad_btn.modulate = Color.WHITE
		else:
			if not Global.is_free_gift_ready():
				var cd = int(ceil(Global.get_free_gift_cooldown_left()))
				var mins = cd / 60
				var secs = cd % 60
				ad_btn.icon = hourglass_tex
				ad_btn.text = "%02d:%02d" % [mins, secs]
				ad_btn.modulate = Color(0.88, 0.88, 0.88, 0.92)
			else:
				ad_btn.icon = gift_coin_tex
				ad_btn.text = cur_lang_dict.get("SHOP_FREE_GIFT", "HEDİYE AL (+50 Jeton)")
				ad_btn.modulate = Color.WHITE

	var update_ad_btn_timer = Timer.new()
	update_ad_btn_timer.wait_time = 1.0
	update_ad_btn_timer.autostart = true
	update_ad_btn_timer.timeout.connect(update_btn_display)
	ad_btn.add_child(update_ad_btn_timer)
	current_shop_reward_btn_refresh = update_btn_display
	ad_btn.tree_exiting.connect(func():
		current_shop_reward_btn_refresh = Callable()
	)
	update_btn_display.call()

	rewards_hbox.add_child(ad_btn)

	var wheel_btn = Button.new()
	wheel_btn.text = ""
	wheel_btn.tooltip_text = LANG[Global.current_lang].get("LUCKY_WHEEL_BTN", "Şans Çarkı")
	apply_3d_style_to_button(wheel_btn, active_theme.bg_bottom.darkened(0.22), active_theme.bg_bottom.darkened(0.48), 12, 3, 8, 5)
	var wh_norm_sb = wheel_btn.get_theme_stylebox("normal")
	if wh_norm_sb is StyleBoxFlat:
		wh_norm_sb.border_width_left = 2; wh_norm_sb.border_width_right = 2
		wh_norm_sb.border_width_top = 2; wh_norm_sb.border_width_bottom = 3
		wh_norm_sb.border_color = active_theme.accent.lightened(0.18)
	wheel_btn.custom_minimum_size = Vector2(int(clamp(round(58.0 * ui_s), 52, 76)), reward_btn_h)
	wheel_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var wheel_ic_center = CenterContainer.new()
	wheel_ic_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	wheel_ic_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wheel_btn.add_child(wheel_ic_center)
	var wheel_ic_rect = TextureRect.new()
	wheel_ic_rect.texture = preload("res://wheel_icon.svg")
	var wh_ic_sz = int(clamp(round(32.0 * ui_s), 26, 42))
	wheel_ic_rect.custom_minimum_size = Vector2(wh_ic_sz, wh_ic_sz)
	wheel_ic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	wheel_ic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	wheel_ic_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	wheel_ic_center.add_child(wheel_ic_rect)
	wheel_btn.pressed.connect(_open_lucky_wheel)
	rewards_hbox.add_child(wheel_btn)

	# --- 3. ELİT KULÜP SHOWCASE BANNER (Clean Crest, Muted Perks & Modern Mobile Game Integrated Price CTA) ---
	var prem_panel = PanelContainer.new()
	prem_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prem_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prem_panel.size_flags_stretch_ratio = 0.80
	var prem_style = StyleBoxFlat.new()
	var prem_bg = active_theme.bg_bottom.darkened(0.28)
	prem_style.bg_color = Color(prem_bg.r, prem_bg.g, prem_bg.b, 0.96)
	prem_style.corner_radius_top_left = 16; prem_style.corner_radius_top_right = 16
	prem_style.corner_radius_bottom_left = 16; prem_style.corner_radius_bottom_right = 16
	prem_style.border_width_top = 2; prem_style.border_width_bottom = 4
	prem_style.border_width_left = 2; prem_style.border_width_right = 2
	prem_style.border_color = active_theme.accent.lightened(0.18)
	prem_style.shadow_color = Color8(0, 0, 0, 145)
	prem_style.shadow_size = 10
	prem_style.content_margin_left = 16; prem_style.content_margin_right = 14
	var prem_pad_v = int(clamp(round(10.0 * ui_s), 7, 15))
	prem_style.content_margin_top = prem_pad_v
	prem_style.content_margin_bottom = prem_pad_v
	prem_panel.add_theme_stylebox_override("panel", prem_style)
	vbox.add_child(prem_panel)

	var prem_hbox = HBoxContainer.new()
	prem_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	prem_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	prem_hbox.add_theme_constant_override("separation", 14)
	prem_panel.add_child(prem_hbox)

	var prem_left_vb = VBoxContainer.new()
	prem_left_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	prem_left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	prem_left_vb.add_theme_constant_override("separation", int(clamp(round(4.0 * ui_s), 3, 7)))
	prem_hbox.add_child(prem_left_vb)

	var prem_title_hb = HBoxContainer.new()
	prem_title_hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	prem_title_hb.add_theme_constant_override("separation", 9)
	prem_left_vb.add_child(prem_title_hb)

	# Bare icon right in place without any background container box
	var crown_icon = TextureRect.new()
	crown_icon.texture = preload("res://crownicon.svg")
	var ci_sz = int(clamp(round(29.0 * ui_s), 25, 36))
	crown_icon.custom_minimum_size = Vector2(ci_sz, ci_sz)
	crown_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	crown_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	crown_icon.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	crown_icon.modulate = active_theme.accent.lightened(0.32)
	prem_title_hb.add_child(crown_icon)

	var prem_icon_lbl = Label.new()
	prem_icon_lbl.text = LANG[Global.current_lang].get("PRO_PASS_TITLE", "ELİT KULÜP")
	prem_icon_lbl.add_theme_font_override("font", custom_font)
	prem_icon_lbl.add_theme_font_size_override("font_size", int(clamp(round(27.0 * ui_s), 23, 35)))
	prem_icon_lbl.add_theme_color_override("font_color", Color.WHITE)
	prem_icon_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 190))
	prem_icon_lbl.add_theme_constant_override("shadow_offset_y", 2)
	_apply_text_outline(prem_icon_lbl, 3, Color8(0, 0, 0, 230))
	prem_icon_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	ui_labels.append({"node": prem_icon_lbl, "key": "PRO_PASS_TITLE", "type": "label"})
	prem_title_hb.add_child(prem_icon_lbl)

	var prem_desc = Label.new()
	prem_desc.text = LANG[Global.current_lang]["SHOP_PRO_DESC"]
	prem_desc.add_theme_font_override("font", custom_font)
	prem_desc.add_theme_font_size_override("font_size", int(clamp(round(16.0 * ui_s), 14, 21)))
	prem_desc.add_theme_color_override("font_color", Color(0.95, 0.98, 1.0, 0.94))
	_apply_text_outline(prem_desc, 2, Color8(0, 0, 0, 210))
	prem_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	ui_labels.append({"node": prem_desc, "key": "SHOP_PRO_DESC", "type": "label"})
	prem_left_vb.add_child(prem_desc)

	# Subtle muted summary line below description (no boxy chips)
	var perks_muted_lbl = Label.new()
	perks_muted_lbl.name = "ElitePerksMutedLabel"
	perks_muted_lbl.text = _get_elite_club_muted_perks_line()
	perks_muted_lbl.add_theme_font_override("font", custom_font)
	perks_muted_lbl.add_theme_font_size_override("font_size", int(clamp(round(14.5 * ui_s), 13, 18)))
	var muted_col = Color(0.84, 0.90, 0.96, 0.62).lerp(Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.62), 0.22)
	perks_muted_lbl.add_theme_color_override("font_color", muted_col)
	perks_muted_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	ui_labels.append({"node": perks_muted_lbl, "key": "PRO_PERKS_MUTED", "type": "label_premium_muted_perks"})
	prem_left_vb.add_child(perks_muted_lbl)

	var prem_right_vb = VBoxContainer.new()
	prem_right_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	prem_right_vb.add_theme_constant_override("separation", int(clamp(round(6.0 * ui_s), 4, 8)))
	prem_hbox.add_child(prem_right_vb)

	var p_btn_w = int(clamp(round(196.0 * ui_s), 182, 238))

	var buy_btn = Button.new()
	buy_btn.name = "EliteBuyButton"
	if Global.is_premium:
		if OS.is_debug_build():
			buy_btn.text = " " + LANG[Global.current_lang].get("PRO_OFF", "ELİT KAPAT")
			buy_btn.pressed.connect(_on_toggle_premium_off)
		else:
			buy_btn.text = " " + LANG[Global.current_lang].get("PRO_ACTIVE", "ELİT AKTİF")
			buy_btn.pressed.connect(_show_elite_perks_popup)
		if ResourceLoader.exists("res://checkmark_icon.svg"):
			buy_btn.icon = TEX_CHECKMARK
			buy_btn.expand_icon = true
			buy_btn.add_theme_constant_override("icon_max_width", 18)
			buy_btn.add_theme_constant_override("h_separation", 6)
		buy_btn.disabled = false
		apply_3d_style_to_button(buy_btn, Color8(34, 140, 60, 230), Color8(18, 75, 30), 13, 3.5, 12, 6)
		buy_btn.add_theme_font_override("font", custom_font)
		buy_btn.add_theme_font_size_override("font_size", int(clamp(round(20.0 * ui_s), 17, 25)))
		buy_btn.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(buy_btn, 3, Color8(0, 0, 0, 235))
		buy_btn.custom_minimum_size = Vector2(p_btn_w, int(clamp(round(52.0 * ui_s), 48, 60)))
		ui_labels.append({"node": buy_btn, "key": "SHOP_BUY", "type": "button_buy_premium"})
	else:
		# Modern mobile game store pattern (Brawl Stars / Clash Royale / FC Mobile):
		# A single cohesive 3D tactile CTA button harmonized with active_theme.accent,
		# stacking the bold action verb over the authoritative Play Store regional price.
		buy_btn.text = ""
		ui_labels.append({"node": buy_btn, "key": "SHOP_BUY", "type": "button_buy_premium"})
		var btn_h = int(clamp(round(62.0 * ui_s), 56, 74))
		buy_btn.custom_minimum_size = Vector2(p_btn_w, btn_h)
		apply_3d_style_to_button(buy_btn, active_theme.accent.darkened(0.10), active_theme.accent.darkened(0.46), 14, 4, 10, 5)
		for st_name in ["normal", "hover", "focus"]:
			var st_sb = buy_btn.get_theme_stylebox(st_name)
			if st_sb is StyleBoxFlat:
				st_sb.border_width_left = 2; st_sb.border_width_right = 2
				st_sb.border_width_top = 2
				st_sb.border_color = active_theme.accent.lightened(0.32) if st_name != "hover" else active_theme.accent.lightened(0.44)
				st_sb.shadow_color = Color8(0, 0, 0, 110)
				st_sb.shadow_size = 6
				st_sb.shadow_offset = Vector2(0, 2)
		buy_btn.pressed.connect(_on_buy_premium_pressed)

		var btn_inner = VBoxContainer.new()
		btn_inner.set_anchors_preset(Control.PRESET_FULL_RECT)
		btn_inner.alignment = BoxContainer.ALIGNMENT_CENTER
		btn_inner.mouse_filter = Control.MOUSE_FILTER_IGNORE
		btn_inner.add_theme_constant_override("separation", -3)
		buy_btn.add_child(btn_inner)

		var cta_verb_lbl = Label.new()
		cta_verb_lbl.name = "EliteCtaVerbLabel"
		cta_verb_lbl.text = _get_premium_cta_verb()
		cta_verb_lbl.add_theme_font_override("font", custom_font)
		cta_verb_lbl.add_theme_font_size_override("font_size", int(clamp(round(22.0 * ui_s), 19, 27)))
		cta_verb_lbl.add_theme_color_override("font_color", Color.WHITE)
		cta_verb_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 190))
		cta_verb_lbl.add_theme_constant_override("shadow_offset_y", 2)
		_apply_text_outline(cta_verb_lbl, 3, Color8(0, 0, 0, 235))
		cta_verb_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cta_verb_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cta_verb_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_labels.append({"node": cta_verb_lbl, "key": "SHOP_BUY_VERB", "type": "label_premium_cta_verb"})
		btn_inner.add_child(cta_verb_lbl)

		# Clean direct price row matching Ad-Free button typography (no dark shaded inner box)
		var price_row = HBoxContainer.new()
		price_row.alignment = BoxContainer.ALIGNMENT_CENTER
		price_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
		price_row.add_theme_constant_override("separation", 5)
		btn_inner.add_child(price_row)

		var p_formatted = Global.get_formatted_premium_price()
		var p_cc = Global.get_premium_currency_code()

		var prem_price_lbl = Label.new()
		prem_price_lbl.name = "ElitePriceAmountLabel"
		prem_price_lbl.text = p_formatted
		prem_price_lbl.add_theme_font_override("font", custom_font)
		prem_price_lbl.add_theme_font_size_override("font_size", int(clamp(round(18.0 * ui_s), 16, 22)))
		prem_price_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(prem_price_lbl, 2, Color8(0, 0, 0, 230))
		prem_price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		prem_price_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		prem_price_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_labels.append({"node": prem_price_lbl, "key": "PRO_PRICE_BADGE", "type": "label_premium_price_badge"})
		price_row.add_child(prem_price_lbl)

		var cur_code_lbl = Label.new()
		cur_code_lbl.name = "EliteCurrencyCodeLabel"
		cur_code_lbl.text = p_cc
		cur_code_lbl.visible = (p_cc != "" and not (p_cc in p_formatted))
		cur_code_lbl.add_theme_font_override("font", custom_font)
		cur_code_lbl.add_theme_font_size_override("font_size", int(clamp(round(13.5 * ui_s), 12, 17)))
		cur_code_lbl.add_theme_color_override("font_color", Color(1.0, 1.0, 1.0, 0.78))
		_apply_text_outline(cur_code_lbl, 2, Color8(0, 0, 0, 210))
		cur_code_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		cur_code_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		cur_code_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		ui_labels.append({"node": cur_code_lbl, "key": "PRO_CURRENCY_CODE", "type": "label_premium_currency_code"})
		price_row.add_child(cur_code_lbl)

	prem_right_vb.add_child(buy_btn)

	var rest_shop_btn = Button.new()
	rest_shop_btn.text = LANG[Global.current_lang].get("RESTORE_PURCHASES", "Satın Alımları Geri Yükle")
	rest_shop_btn.add_theme_font_override("font", custom_font)
	rest_shop_btn.add_theme_font_size_override("font_size", int(clamp(round(14.0 * ui_s), 13, 18)))
	rest_shop_btn.add_theme_color_override("font_color", Color(0.88, 0.93, 0.98, 0.72))
	rest_shop_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	_apply_text_outline(rest_shop_btn, 2, Color8(0, 0, 0, 200))
	ui_labels.append({"node": rest_shop_btn, "key": "RESTORE_PURCHASES", "type": "button"})
	rest_shop_btn.custom_minimum_size = Vector2(p_btn_w, int(clamp(round(24.0 * ui_s), 22, 30)))
	var rest_shop_style = StyleBoxFlat.new()
	rest_shop_style.bg_color = Color(0, 0, 0, 0)
	rest_shop_btn.add_theme_stylebox_override("normal", rest_shop_style)
	rest_shop_btn.add_theme_stylebox_override("hover", rest_shop_style)
	rest_shop_btn.add_theme_stylebox_override("pressed", rest_shop_style)
	rest_shop_btn.add_theme_stylebox_override("focus", rest_shop_style)
	rest_shop_btn.pressed.connect(_on_restore_purchases_pressed)
	prem_right_vb.add_child(rest_shop_btn)

	# --- 3B. COMPACT AD-FREE GAME STRIP (10,000 Coins OR Regional ~80% IAP, fits scroll-free) ---
	var af_card = PanelContainer.new()
	af_card.name = "AdFreeStripCard"
	var af_style = StyleBoxFlat.new()
	var af_bg = active_theme.bg_bottom.darkened(0.24)
	af_style.bg_color = Color(af_bg.r, af_bg.g, af_bg.b, 0.94)
	af_style.corner_radius_top_left = 14; af_style.corner_radius_top_right = 14
	af_style.corner_radius_bottom_left = 14; af_style.corner_radius_bottom_right = 14
	af_style.border_width_left = 2; af_style.border_width_right = 2
	af_style.border_width_top = 2; af_style.border_width_bottom = 3
	af_style.border_color = active_theme.accent.darkened(0.18)
	af_style.content_margin_left = 12; af_style.content_margin_right = 12
	af_style.content_margin_top = int(clamp(round(6.0 * ui_s), 5, 9))
	af_style.content_margin_bottom = int(clamp(round(6.0 * ui_s), 5, 9))
	af_card.add_theme_stylebox_override("panel", af_style)
	af_card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vbox.add_child(af_card)

	var af_hb = HBoxContainer.new()
	af_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	af_hb.add_theme_constant_override("separation", 10)
	af_card.add_child(af_hb)

	var af_left_vb = VBoxContainer.new()
	af_left_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	af_left_vb.alignment = BoxContainer.ALIGNMENT_CENTER
	af_left_vb.add_theme_constant_override("separation", 1)
	af_hb.add_child(af_left_vb)

	var af_title_lbl = Label.new()
	af_title_lbl.text = LANG[Global.current_lang].get("AD_FREE_TITLE", "REKLAMSIZ OYUN")
	af_title_lbl.add_theme_font_override("font", custom_font)
	af_title_lbl.add_theme_font_size_override("font_size", int(clamp(round(20.0 * ui_s), 17, 25)))
	af_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(af_title_lbl, 2, Color8(0, 0, 0, 225))
	ui_labels.append({"node": af_title_lbl, "key": "AD_FREE_TITLE", "type": "label"})
	af_left_vb.add_child(af_title_lbl)

	var af_desc_lbl = Label.new()
	af_desc_lbl.text = LANG[Global.current_lang].get("AD_FREE_DESC", "Banner ve geçiş reklamlarını kalıcı kaldır")
	af_desc_lbl.add_theme_font_override("font", custom_font)
	af_desc_lbl.add_theme_font_size_override("font_size", int(clamp(round(13.5 * ui_s), 12, 17)))
	af_desc_lbl.add_theme_color_override("font_color", Color(0.90, 0.95, 1.0, 0.80))
	af_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	ui_labels.append({"node": af_desc_lbl, "key": "AD_FREE_DESC", "type": "label"})
	af_left_vb.add_child(af_desc_lbl)

	var af_btn_h = int(clamp(round(48.0 * ui_s), 48, 54))
	if Global.has_no_ads():
		var af_active_btn = Button.new()
		af_active_btn.name = "AdFreeActiveBadge"
		af_active_btn.text = " " + LANG[Global.current_lang].get("AD_FREE_ACTIVE", "REKLAMSIZ AKTİF")
		if ResourceLoader.exists("res://checkmark_icon.svg"):
			af_active_btn.icon = TEX_CHECKMARK
			af_active_btn.expand_icon = true
			af_active_btn.add_theme_constant_override("icon_max_width", 16)
		af_active_btn.disabled = true
		apply_3d_style_to_button(af_active_btn, Color8(34, 140, 60, 230), Color8(18, 75, 30), 12, 3, 12, 6)
		af_active_btn.add_theme_font_override("font", custom_font)
		af_active_btn.add_theme_font_size_override("font_size", int(clamp(round(17.0 * ui_s), 15, 21)))
		af_active_btn.add_theme_color_override("font_color", Color.WHITE)
		af_active_btn.add_theme_color_override("font_disabled_color", Color.WHITE)
		_apply_text_outline(af_active_btn, 2, Color8(0, 0, 0, 220))
		af_active_btn.custom_minimum_size = Vector2(int(clamp(round(160.0 * ui_s), 146, 196)), af_btn_h)
		af_hb.add_child(af_active_btn)
	else:
		var af_btns_hb = HBoxContainer.new()
		af_btns_hb.alignment = BoxContainer.ALIGNMENT_END
		af_btns_hb.add_theme_constant_override("separation", 8)
		af_hb.add_child(af_btns_hb)

		var af_coin_btn = Button.new()
		af_coin_btn.name = "AdFreeCoinBuyButton"
		af_coin_btn.text = " 10.000"
		if ResourceLoader.exists("res://jeton_icon.svg"):
			af_coin_btn.icon = load("res://jeton_icon.svg")
			af_coin_btn.expand_icon = true
			af_coin_btn.add_theme_constant_override("icon_max_width", 18)
			af_coin_btn.add_theme_constant_override("h_separation", 4)
		apply_3d_style_to_button(af_coin_btn, active_theme.accent.darkened(0.10), active_theme.accent.darkened(0.45), 12, 3, 10, 6)
		af_coin_btn.add_theme_font_override("font", custom_font)
		af_coin_btn.add_theme_font_size_override("font_size", int(clamp(round(18.0 * ui_s), 16, 22)))
		af_coin_btn.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(af_coin_btn, 2, Color8(0, 0, 0, 230))
		af_coin_btn.custom_minimum_size = Vector2(int(clamp(round(108.0 * ui_s), 96, 128)), af_btn_h)
		af_coin_btn.pressed.connect(_on_buy_ad_free_coins_pressed)
		af_btns_hb.add_child(af_coin_btn)

		var af_iap_btn = Button.new()
		af_iap_btn.name = "AdFreeIapBuyButton"
		af_iap_btn.text = Global.get_formatted_ad_free_price()
		apply_3d_style_to_button(af_iap_btn, active_theme.accent.darkened(0.10), active_theme.accent.darkened(0.45), 12, 3, 10, 6)
		af_iap_btn.add_theme_font_override("font", custom_font)
		af_iap_btn.add_theme_font_size_override("font_size", int(clamp(round(18.0 * ui_s), 16, 22)))
		af_iap_btn.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(af_iap_btn, 2, Color8(0, 0, 0, 230))
		af_iap_btn.custom_minimum_size = Vector2(int(clamp(round(108.0 * ui_s), 96, 128)), af_btn_h)
		af_iap_btn.pressed.connect(_on_buy_ad_free_iap_pressed)
		af_btns_hb.add_child(af_iap_btn)

	# --- 4. SECTION A: BALL SKINS CAROUSEL (10% narrower cards so next card peeks into view) ---
	var card_w = int(clamp(round(133.0 * ui_s), 122, 160))
	var card_h = int(clamp(round(154.0 * ui_s), 132, 212))
	var prev_sz = int(clamp(round(62.0 * ui_s), 48, 86))
	var card_name_fs = int(clamp(round(19.0 * ui_s), 16, 24))
	var card_btn_fs = int(clamp(round(18.0 * ui_s), 16, 22))
	var card_btn_h = int(clamp(round(40.0 * ui_s), 35, 50))
	var sec_pad_v = int(clamp(round(8.0 * ui_s), 6, 14))
	var sec_title_fs = int(clamp(round(22.0 * ui_s), 19, 28))

	var balls_panel = PanelContainer.new()
	var balls_p_style = StyleBoxFlat.new()
	var balls_bg = active_theme.bg_bottom.darkened(0.18)
	balls_p_style.bg_color = Color(balls_bg.r, balls_bg.g, balls_bg.b, 0.95)
	balls_p_style.corner_radius_top_left = 16; balls_p_style.corner_radius_top_right = 16
	balls_p_style.corner_radius_bottom_left = 16; balls_p_style.corner_radius_bottom_right = 16
	balls_p_style.border_width_left = 2; balls_p_style.border_width_right = 2
	balls_p_style.border_width_top = 2; balls_p_style.border_width_bottom = 4
	balls_p_style.border_color = active_theme.accent.darkened(0.25)
	balls_p_style.content_margin_left = 10; balls_p_style.content_margin_right = 10
	balls_p_style.content_margin_top = sec_pad_v
	balls_p_style.content_margin_bottom = sec_pad_v
	balls_panel.add_theme_stylebox_override("panel", balls_p_style)
	balls_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balls_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	balls_panel.size_flags_stretch_ratio = 1.25
	vbox.add_child(balls_panel)

	var balls_vbox = VBoxContainer.new()
	balls_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	balls_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	balls_vbox.add_theme_constant_override("separation", int(clamp(round(6.0 * ui_s), 3, 10)))
	balls_panel.add_child(balls_vbox)

	balls_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	balls_vbox.mouse_filter = Control.MOUSE_FILTER_PASS

	var balls_header_hb = HBoxContainer.new()
	balls_header_hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	balls_header_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balls_vbox.add_child(balls_header_hb)

	var balls_title = Label.new()
	balls_title.text = LANG[Global.current_lang]["SHOP_BALL_SKINS"]
	balls_title.add_theme_font_override("font", custom_font)
	balls_title.add_theme_font_size_override("font_size", sec_title_fs)
	balls_title.add_theme_color_override("font_color", Color.WHITE)
	balls_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 160))
	balls_title.add_theme_constant_override("shadow_offset_y", 2)
	_apply_text_outline(balls_title, 3, Color8(0, 0, 0, 225))
	balls_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_labels.append({"node": balls_title, "key": "SHOP_BALL_SKINS", "type": "label"})
	balls_header_hb.add_child(balls_title)

	var balls_scroll = ScrollContainer.new()
	balls_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	balls_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	balls_scroll.custom_minimum_size = Vector2(0, card_h + 6)
	balls_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	balls_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	balls_vbox.add_child(balls_scroll)
	shop_balls_scroll = balls_scroll

	var balls_hbox = HBoxContainer.new()
	balls_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	balls_hbox.add_theme_constant_override("separation", 10)
	balls_scroll.add_child(balls_hbox)

	var ball_skin_names = [
		{"id": "default", "name_key": "SKIN_CLASSIC", "price": 0, "color": Color.WHITE},
		{"id": "gold", "name_key": "SKIN_GOLD", "price": 200, "color": Color8(255,190,0)},
		{"id": "neon", "name_key": "SKIN_NEON", "price": 400, "color": Color8(90,255,50)},
		{"id": "chrome", "name_key": "SKIN_CHROME", "price": 500, "color": Color8(255,255,255)},
		{"id": "lava", "name_key": "SKIN_LAVA", "price": 600, "color": Color8(255,80,20)},
		{"id": "ice", "name_key": "SKIN_ICE", "price": 600, "color": Color8(100,230,255)},
		{"id": "obsidian", "name_key": "SKIN_OBSIDIAN", "price": 700, "color": Color8(140, 60, 220)}
	]
	var active_skins: Array = []
	if Global.dynamic_skins_catalog.size() > 0:
		for raw_s in Global.dynamic_skins_catalog:
			var s_entry = raw_s.duplicate(true)
			var col_val = s_entry.get("border_color", "#FFFFFF")
			s_entry["color"] = col_val if col_val is Color else Color(str(col_val))
			active_skins.append(s_entry)
	else:
		active_skins = ball_skin_names

	for skin_data in active_skins:
		var s_id = skin_data["id"]
		var s_name_key = str(skin_data.get("name_key", ""))
		var s_display_name = Global.get_localized_catalog_text(skin_data, "name", "")
		if s_display_name == "" and s_name_key != "":
			s_display_name = LANG[Global.current_lang].get(s_name_key, s_id.capitalize())
		elif s_display_name == "":
			s_display_name = s_id.capitalize()
		var price = int(skin_data.get("price", 0))
		var bcolor: Color = skin_data.get("color", Color.WHITE)

		var card = PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		var card_style = StyleBoxFlat.new()
		card_style.bg_color = active_theme.bg_bottom.darkened(0.35)
		card_style.corner_radius_top_left = 12; card_style.corner_radius_top_right = 12
		card_style.corner_radius_bottom_left = 12; card_style.corner_radius_bottom_right = 12
		card_style.border_width_bottom = 3
		card_style.border_width_top = 2; card_style.border_width_left = 2; card_style.border_width_right = 2
		var bcolor_dark = bcolor.darkened(0.2) if s_id != "chrome" else Color8(180, 190, 210)
		card_style.border_color = bcolor_dark
		card_style.content_margin_top = 6; card_style.content_margin_bottom = 6
		card_style.content_margin_left = 6; card_style.content_margin_right = 6
		card.add_theme_stylebox_override("panel", card_style)
		card.custom_minimum_size = Vector2(card_w, card_h)
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var card_vbox = VBoxContainer.new()
		card_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card_vbox.add_theme_constant_override("separation", int(clamp(round(4.0 * ui_s), 3, 8)))
		card.add_child(card_vbox)

		var ball_preview = Control.new()
		ball_preview.mouse_filter = Control.MOUSE_FILTER_PASS
		ball_preview.custom_minimum_size = Vector2(prev_sz, prev_sz)
		ball_preview.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		ball_preview.draw.connect(func():
			var c = ball_preview.size / 2.0
			var r = float(prev_sz) * 0.43
			ball_preview.draw_circle(c, r, Color.WHITE)
			Global.draw_ball_skin(ball_preview, c, r, s_id)
		)
		card_vbox.add_child(ball_preview)

		var name_lbl: Label
		if s_name_key != "" and LANG[Global.current_lang].has(s_name_key):
			name_lbl = create_label_node(s_name_key, Color.WHITE, card_name_fs)
			ui_labels[ui_labels.size() - 1]["on_bg"] = false
		else:
			name_lbl = Label.new()
			name_lbl.text = s_display_name
			name_lbl.add_theme_font_override("font", custom_font)
			name_lbl.add_theme_font_size_override("font_size", card_name_fs)
			name_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(name_lbl, 3, Color8(0, 0, 0, 230))
		name_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_vbox.add_child(name_lbl)

		var action_btn = Button.new()
		action_btn.add_theme_font_override("font", custom_font)
		action_btn.add_theme_font_size_override("font_size", card_btn_fs)
		action_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 220))
		action_btn.add_theme_constant_override("shadow_offset_y", 2)
		_apply_text_outline(action_btn, 4, Color8(0, 0, 0, 240))
		action_btn.custom_minimum_size = Vector2(card_w - 16, card_btn_h)
		action_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

		if Global.is_skin_unlocked(s_id):
			if Global.equipped_ball_skin == s_id:
				action_btn.text = LANG[Global.current_lang]["SHOP_EQUIPPED"]
				ui_labels.append({"node": action_btn, "key": "SHOP_EQUIPPED", "type": "button"})
				action_btn.add_theme_color_override("font_color", Color8(100, 255, 120))
				apply_3d_style_to_button(action_btn, Color8(30, 80, 40, 220), Color8(15, 50, 25), 10, 2.5, 8, 4)
			else:
				action_btn.text = LANG[Global.current_lang]["SHOP_EQUIP"]
				ui_labels.append({"node": action_btn, "key": "SHOP_EQUIP", "type": "button"})
				action_btn.add_theme_color_override("font_color", Color.WHITE)
				apply_3d_style_to_button(action_btn, active_theme.bg_top.lightened(0.15), active_theme.bg_bottom.darkened(0.25), 10, 2.5, 8, 4)
				action_btn.pressed.connect(func():
					Global.equipped_ball_skin = s_id
					Global.save_progression()
					_refresh_shop_tab()
				)
		else:
			action_btn.text = " " + str(price)
			if ResourceLoader.exists("res://jeton_icon.svg"):
				action_btn.icon = TEX_JETON
				action_btn.expand_icon = true
				action_btn.add_theme_constant_override("icon_max_width", 20)
				action_btn.add_theme_constant_override("h_separation", 6)
			action_btn.add_theme_color_override("font_color", Color.WHITE)
			apply_3d_style_to_button(action_btn, active_theme.accent, active_theme.accent.darkened(0.35), 10, 3.0, 8, 4)
			action_btn.set_meta("custom_sfx", true)
			action_btn.pressed.connect(func():
				if Global.ad_credits >= price:
					Global.ad_credits -= price
					Global.unlocked_ball_skins.append(s_id)
					Global.equipped_ball_skin = s_id
					Global.save_progression()
					Global.play_shop_buy()
					if Global.unlocked_ball_skins.size() >= 3:
						Global.unlock_achievement("COLLECTOR")
					_refresh_shop_tab()
					_show_toast(s_display_name + " " + LANG[Global.current_lang]["SHOP_EQUIPPED"] + "!")
				else:
					Global.play_ui_error()
					_show_toast(LANG[Global.current_lang].get("NEED_MORE_COINS", "Yetersiz Jeton!"))
			)
		card_vbox.add_child(action_btn)
		balls_hbox.add_child(card)

	# --- 5. SECTION B: CROWNS & ACCESSORIES CAROUSEL ---
	var hats_panel = PanelContainer.new()
	var hats_p_style = StyleBoxFlat.new()
	var hats_bg = active_theme.bg_bottom.darkened(0.18)
	hats_p_style.bg_color = Color(hats_bg.r, hats_bg.g, hats_bg.b, 0.95)
	hats_p_style.corner_radius_top_left = 16; hats_p_style.corner_radius_top_right = 16
	hats_p_style.corner_radius_bottom_left = 16; hats_p_style.corner_radius_bottom_right = 16
	hats_p_style.border_width_left = 2; hats_p_style.border_width_right = 2
	hats_p_style.border_width_top = 2; hats_p_style.border_width_bottom = 4
	hats_p_style.border_color = active_theme.accent.darkened(0.25)
	hats_p_style.content_margin_left = 10; hats_p_style.content_margin_right = 10
	hats_p_style.content_margin_top = sec_pad_v
	hats_p_style.content_margin_bottom = sec_pad_v
	hats_panel.add_theme_stylebox_override("panel", hats_p_style)
	hats_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hats_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hats_panel.size_flags_stretch_ratio = 1.25
	vbox.add_child(hats_panel)

	var hats_vbox = VBoxContainer.new()
	hats_vbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	hats_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hats_vbox.add_theme_constant_override("separation", int(clamp(round(6.0 * ui_s), 3, 10)))
	hats_panel.add_child(hats_vbox)

	hats_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	hats_vbox.mouse_filter = Control.MOUSE_FILTER_PASS

	var hats_header_hb = HBoxContainer.new()
	hats_header_hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	hats_header_hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hats_vbox.add_child(hats_header_hb)

	var hats_title = Label.new()
	hats_title.text = LANG[Global.current_lang]["SHOP_HATS"]
	hats_title.add_theme_font_override("font", custom_font)
	hats_title.add_theme_font_size_override("font_size", sec_title_fs)
	hats_title.add_theme_color_override("font_color", Color.WHITE)
	hats_title.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 160))
	hats_title.add_theme_constant_override("shadow_offset_y", 2)
	_apply_text_outline(hats_title, 3, Color8(0, 0, 0, 225))
	hats_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	ui_labels.append({"node": hats_title, "key": "SHOP_HATS", "type": "label"})
	hats_header_hb.add_child(hats_title)

	var hats_scroll = ScrollContainer.new()
	hats_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	hats_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	hats_scroll.custom_minimum_size = Vector2(0, card_h + 6)
	hats_scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hats_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL

	hats_vbox.add_child(hats_scroll)
	shop_hats_scroll = hats_scroll

	var hats_hbox = HBoxContainer.new()
	hats_hbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hats_hbox.add_theme_constant_override("separation", 10)
	hats_scroll.add_child(hats_hbox)

	var hat_list = [
		{"id": "none", "name_key": "HAT_NONE", "price": 0, "icon": null},
		{"id": "kings_crown", "name_key": "HAT_KINGS_CROWN", "price": 700, "icon": preload("res://hat_kings_crown.png")},
		{"id": "queens_crown", "name_key": "HAT_QUEENS_CROWN", "price": 500, "icon": preload("res://hat_queens_crown.png")},
		{"id": "player_mask", "name_key": "HAT_PLAYER_MASK", "price": 1200, "icon": preload("res://hat_player_mask.png")},
		{"id": "viking_helmet", "name_key": "HAT_VIKING", "price": 1250, "icon": preload("res://hat_viking.png")},
		{"id": "magic_hat", "name_key": "HAT_MAGIC", "price": 1000, "icon": preload("res://hat_magic.png")}
	]
	var builtin_hat_icons: Dictionary = {}
	for bh in hat_list:
		builtin_hat_icons[bh["id"]] = bh["icon"]
	var active_hats: Array = Global.dynamic_hats_catalog if Global.dynamic_hats_catalog.size() > 0 else hat_list

	for h_data in active_hats:
		var h_id = str(h_data["id"])
		var h_name_key = str(h_data.get("name_key", ""))
		var h_display_name = Global.get_localized_catalog_text(h_data, "name", "")
		if h_display_name == "" and h_name_key != "":
			h_display_name = LANG[Global.current_lang].get(h_name_key, h_id.capitalize())
		elif h_display_name == "":
			h_display_name = h_id.capitalize()
		var h_price = int(h_data.get("price", 0))
		var h_icon: Texture2D = builtin_hat_icons.get(h_id, null)
		if h_icon == null and h_id != "none":
			h_icon = Global.get_hat_texture(h_id)

		var card = PanelContainer.new()
		card.mouse_filter = Control.MOUSE_FILTER_PASS
		var card_style = StyleBoxFlat.new()
		card_style.bg_color = active_theme.bg_bottom.darkened(0.35)
		card_style.corner_radius_top_left = 12; card_style.corner_radius_top_right = 12
		card_style.corner_radius_bottom_left = 12; card_style.corner_radius_bottom_right = 12
		card_style.border_width_bottom = 3
		card_style.border_width_top = 2; card_style.border_width_left = 2; card_style.border_width_right = 2
		card_style.border_color = active_theme.accent.darkened(0.15) if h_id != "none" else active_theme.bg_top.lightened(0.1)
		card_style.content_margin_top = 6; card_style.content_margin_bottom = 6
		card_style.content_margin_left = 6; card_style.content_margin_right = 6
		card.add_theme_stylebox_override("panel", card_style)
		card.custom_minimum_size = Vector2(card_w, card_h)
		card.size_flags_vertical = Control.SIZE_EXPAND_FILL

		var card_vbox = VBoxContainer.new()
		card_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		card_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
		card_vbox.add_theme_constant_override("separation", int(clamp(round(4.0 * ui_s), 3, 8)))
		card.add_child(card_vbox)

		var preview_box = Control.new()
		preview_box.mouse_filter = Control.MOUSE_FILTER_PASS
		preview_box.custom_minimum_size = Vector2(prev_sz, prev_sz)
		preview_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		var h_cfg_ref = h_data
		preview_box.draw.connect(func():
			var sc = float(prev_sz) / 76.0
			var c = Vector2(preview_box.size.x / 2.0, preview_box.size.y / 2.0 + 5.0 * sc)
			var r = 25.0 * sc
			preview_box.draw_circle(c, r, Color.WHITE)
			preview_box.draw_arc(c, r, 0, TAU, 32, active_theme.accent, 2.0, true)
			var live_icon = h_icon if h_icon != null else (Global.get_hat_texture(h_id) if h_id != "none" else null)
			if live_icon != null:
				var def_w = 52.0 if h_id == "viking_helmet" else (45.0 if h_id == "player_mask" else 42.0)
				var def_h = 36.0 if h_id == "viking_helmet" else (32.0 if h_id == "player_mask" else 30.0)
				var def_ov = 17.0 if h_id == "player_mask" else 6.0
				var cr_w = float(h_cfg_ref.get("preview_w", def_w)) * sc
				var cr_h = float(h_cfg_ref.get("preview_h", def_h)) * sc
				var y_ov = float(h_cfg_ref.get("preview_y_overlap", def_ov)) * sc
				var cr_rect = Rect2(c.x - cr_w / 2.0, c.y - r - cr_h + y_ov, cr_w, cr_h)
				preview_box.draw_texture_rect(live_icon, cr_rect, false)
			elif h_id == "none":
				var x_d = 9.0 * sc
				preview_box.draw_line(Vector2(c.x - x_d, c.y - x_d), Vector2(c.x + x_d, c.y + x_d), Color8(220, 50, 50), 2.5)
		)
		card_vbox.add_child(preview_box)

		var name_lbl: Label
		if h_name_key != "" and LANG[Global.current_lang].has(h_name_key):
			name_lbl = create_label_node(h_name_key, Color.WHITE, card_name_fs)
			ui_labels[ui_labels.size() - 1]["on_bg"] = false
		else:
			name_lbl = Label.new()
			name_lbl.text = h_display_name
			name_lbl.add_theme_font_override("font", custom_font)
			name_lbl.add_theme_font_size_override("font_size", card_name_fs)
			name_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(name_lbl, 3, Color8(0, 0, 0, 230))
		name_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		card_vbox.add_child(name_lbl)

		var action_btn = Button.new()
		action_btn.add_theme_font_override("font", custom_font)
		action_btn.add_theme_font_size_override("font_size", card_btn_fs)
		action_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 220))
		action_btn.add_theme_constant_override("shadow_offset_y", 2)
		_apply_text_outline(action_btn, 4, Color8(0, 0, 0, 240))
		action_btn.custom_minimum_size = Vector2(card_w - 16, card_btn_h)
		action_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER

		if Global.is_hat_unlocked(h_id):
			if Global.equipped_hat == h_id:
				action_btn.text = LANG[Global.current_lang]["SHOP_EQUIPPED"]
				ui_labels.append({"node": action_btn, "key": "SHOP_EQUIPPED", "type": "button"})
				action_btn.add_theme_color_override("font_color", Color8(100, 255, 120))
				apply_3d_style_to_button(action_btn, Color8(30, 80, 40, 220), Color8(15, 50, 25), 10, 2.5, 8, 4)
			else:
				action_btn.text = LANG[Global.current_lang]["SHOP_EQUIP"] if h_id != "none" else LANG[Global.current_lang]["SHOP_UNEQUIP"]
				action_btn.add_theme_color_override("font_color", Color.WHITE)
				apply_3d_style_to_button(action_btn, active_theme.bg_top.lightened(0.15), active_theme.bg_bottom.darkened(0.25), 10, 2.5, 8, 4)
				action_btn.pressed.connect(func():
					Global.equipped_hat = h_id
					Global.save_progression()
					if h_id != "none":
						Global.unlock_achievement("ROYALTY")
					_refresh_shop_tab()
				)
		else:
			action_btn.text = " " + str(h_price)
			if ResourceLoader.exists("res://jeton_icon.svg"):
				action_btn.icon = TEX_JETON
				action_btn.expand_icon = true
				action_btn.add_theme_constant_override("icon_max_width", 20)
				action_btn.add_theme_constant_override("h_separation", 6)
			action_btn.add_theme_color_override("font_color", Color.WHITE)
			apply_3d_style_to_button(action_btn, active_theme.accent, active_theme.accent.darkened(0.35), 10, 3.0, 8, 4)
			action_btn.set_meta("custom_sfx", true)
			action_btn.pressed.connect(func():
				if Global.ad_credits >= h_price:
					Global.ad_credits -= h_price
					Global.unlocked_hats.append(h_id)
					Global.equipped_hat = h_id
					Global.save_progression()
					Global.play_shop_buy()
					Global.unlock_achievement("ROYALTY")
					_refresh_shop_tab()
					_show_toast(h_display_name + " " + LANG[Global.current_lang]["SHOP_EQUIPPED"] + "!")
				else:
					Global.play_ui_error()
					_show_toast(LANG[Global.current_lang].get("NEED_MORE_COINS", "Yetersiz Jeton!"))
			)
		card_vbox.add_child(action_btn)
		hats_hbox.add_child(card)

	# --- 5. EXPOSED DAILY QUESTS SECTION (Header Opens Modal; Quest Cards Navigate to Team Select) ---
	var quests_panel = PanelContainer.new()
	quests_panel.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quests_panel.size_flags_vertical = Control.SIZE_EXPAND_FILL
	quests_panel.size_flags_stretch_ratio = 1.55
	quests_panel.mouse_filter = Control.MOUSE_FILTER_PASS
	var qp_style = StyleBoxFlat.new()
	qp_style.bg_color = active_theme.bg_bottom.darkened(0.22)
	qp_style.corner_radius_top_left = 16; qp_style.corner_radius_top_right = 16
	qp_style.corner_radius_bottom_left = 16; qp_style.corner_radius_bottom_right = 16
	qp_style.border_width_left = 2; qp_style.border_width_right = 2
	qp_style.border_width_top = 2; qp_style.border_width_bottom = 3
	qp_style.border_color = active_theme.accent.lightened(0.15)
	qp_style.shadow_color = Color8(0, 0, 0, 140)
	qp_style.shadow_size = 12
	qp_style.content_margin_left = 14; qp_style.content_margin_right = 14
	var qp_pad_v = int(clamp(round(10.0 * ui_s), 7, 16))
	qp_style.content_margin_top = qp_pad_v
	qp_style.content_margin_bottom = qp_pad_v
	quests_panel.add_theme_stylebox_override("panel", qp_style)
	vbox.add_child(quests_panel)

	var qp_vbox = VBoxContainer.new()
	qp_vbox.size_flags_vertical = Control.SIZE_EXPAND_FILL
	qp_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
	qp_vbox.add_theme_constant_override("separation", int(clamp(round(8.0 * ui_s), 5, 13)))
	quests_panel.add_child(qp_vbox)

	# Quests Section Header
	var q_header_hbox = HBoxContainer.new()
	q_header_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
	q_header_hbox.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	q_header_hbox.alignment = BoxContainer.ALIGNMENT_BEGIN
	q_header_hbox.add_theme_constant_override("separation", 8)
	_connect_tap_handler(q_header_hbox, func():
		Global.play_click()
		_open_daily_quests()
	)
	qp_vbox.add_child(q_header_hbox)

	if ResourceLoader.exists("res://quest_icon.svg"):
		var q_ic = TextureRect.new()
		q_ic.texture = TEX_QUEST
		var q_ic_sz = int(clamp(round(24.0 * ui_s), 20, 32))
		q_ic.custom_minimum_size = Vector2(q_ic_sz, q_ic_sz)
		q_ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		q_ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		q_ic.mouse_filter = Control.MOUSE_FILTER_PASS
		q_ic.modulate = active_theme.accent
		q_header_hbox.add_child(q_ic)

	var q_title_lbl = Label.new()
	q_title_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("DAILY_QUESTS_TITLE", "GÜNLÜK GÖREVLER")
	q_title_lbl.add_theme_font_override("font", custom_font)
	q_title_lbl.add_theme_font_size_override("font_size", int(clamp(round(23.0 * ui_s), 20, 30)))
	q_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(q_title_lbl, 3, Color8(0, 0, 0, 225))
	q_title_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	q_header_hbox.add_child(q_title_lbl)

	var q_spacer = Control.new()
	q_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	q_spacer.mouse_filter = Control.MOUSE_FILTER_PASS
	q_header_hbox.add_child(q_spacer)

	var q_date_lbl = Label.new()
	q_date_lbl.text = _format_daily_date_ddmmyy(Global.daily_date)
	q_date_lbl.add_theme_font_override("font", custom_font)
	q_date_lbl.add_theme_font_size_override("font_size", int(clamp(round(17.0 * ui_s), 15, 22)))
	q_date_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(q_date_lbl, 2, Color8(0, 0, 0, 215))
	q_date_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q_date_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	q_header_hbox.add_child(q_date_lbl)

	var q_chev_lbl = Label.new()
	q_chev_lbl.text = "›"
	q_chev_lbl.add_theme_font_override("font", custom_font)
	q_chev_lbl.add_theme_font_size_override("font_size", int(clamp(round(24.0 * ui_s), 20, 30)))
	q_chev_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(q_chev_lbl, 2, Color8(0, 0, 0, 215))
	q_chev_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	q_chev_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
	q_header_hbox.add_child(q_chev_lbl)

	# Quests Cards List
	for q in Global.daily_quests:
		var q_card = PanelContainer.new()
		q_card.size_flags_vertical = Control.SIZE_EXPAND_FILL
		q_card.mouse_filter = Control.MOUSE_FILTER_PASS
		q_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_connect_tap_handler(q_card, func():
			Global.play_click()
			_switch_tab(1)
		)
		var qc_style = StyleBoxFlat.new()
		qc_style.bg_color = active_theme.bg_top.darkened(0.15)
		qc_style.corner_radius_top_left = 10; qc_style.corner_radius_top_right = 10
		qc_style.corner_radius_bottom_left = 10; qc_style.corner_radius_bottom_right = 10
		qc_style.border_width_bottom = 2; qc_style.border_color = active_theme.bg_bottom.darkened(0.35)
		qc_style.content_margin_left = 12; qc_style.content_margin_right = 12
		var qc_pad_v = int(clamp(round(7.0 * ui_s), 4, 13))
		qc_style.content_margin_top = qc_pad_v
		qc_style.content_margin_bottom = qc_pad_v
		q_card.add_theme_stylebox_override("panel", qc_style)
		qp_vbox.add_child(q_card)

		var q_row = HBoxContainer.new()
		q_row.mouse_filter = Control.MOUSE_FILTER_PASS
		q_row.alignment = BoxContainer.ALIGNMENT_CENTER
		q_row.add_theme_constant_override("separation", 10)
		q_card.add_child(q_row)

		var text_col = VBoxContainer.new()
		text_col.mouse_filter = Control.MOUSE_FILTER_PASS
		text_col.alignment = BoxContainer.ALIGNMENT_CENTER
		text_col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_col.add_theme_constant_override("separation", int(clamp(round(3.0 * ui_s), 2, 6)))
		q_row.add_child(text_col)

		var desc_lbl = Label.new()
		var desc_dict = q.get("desc", {})
		desc_lbl.text = desc_dict.get(Global.current_lang, desc_dict.get("ENG", "Görev"))
		desc_lbl.add_theme_font_override("font", custom_font)
		desc_lbl.add_theme_font_size_override("font_size", int(clamp(round(18.0 * ui_s), 16, 23)))
		desc_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(desc_lbl, 2, Color8(0, 0, 0, 210))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		desc_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		text_col.add_child(desc_lbl)

		# Progress bar and details
		var cur_p = int(q.get("progress", 0))
		var tgt_p = max(1, int(q.get("target", 1)))
		var r_amount = int(q.get("reward", 40))
		var is_claimed = bool(q.get("claimed", false))
		var is_ready = cur_p >= tgt_p

		var prog_hbox = HBoxContainer.new()
		prog_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
		prog_hbox.add_theme_constant_override("separation", 8)
		text_col.add_child(prog_hbox)

		var pbar = ProgressBar.new()
		pbar.mouse_filter = Control.MOUSE_FILTER_PASS
		pbar.custom_minimum_size = Vector2(int(clamp(round(145.0 * ui_s), 120, 200)), int(clamp(round(13.0 * ui_s), 11, 16)))
		pbar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		pbar.min_value = 0
		pbar.max_value = tgt_p
		pbar.value = cur_p
		pbar.show_percentage = false
		var pb_bg = StyleBoxFlat.new()
		pb_bg.bg_color = Color8(20, 25, 35, 200)
		pb_bg.corner_radius_top_left = 6; pb_bg.corner_radius_top_right = 6
		pb_bg.corner_radius_bottom_left = 6; pb_bg.corner_radius_bottom_right = 6
		pbar.add_theme_stylebox_override("background", pb_bg)
		var pb_fill = StyleBoxFlat.new()
		pb_fill.bg_color = Color8(34, 197, 94) if is_ready else active_theme.accent
		pb_fill.corner_radius_top_left = 6; pb_fill.corner_radius_top_right = 6
		pb_fill.corner_radius_bottom_left = 6; pb_fill.corner_radius_bottom_right = 6
		pbar.add_theme_stylebox_override("fill", pb_fill)
		prog_hbox.add_child(pbar)

		var p_txt_lbl = Label.new()
		p_txt_lbl.text = str(cur_p) + "/" + str(tgt_p) + "  •  +" + str(r_amount) + " " + LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
		p_txt_lbl.add_theme_font_override("font", custom_font)
		p_txt_lbl.add_theme_font_size_override("font_size", int(clamp(round(15.0 * ui_s), 13, 19)))
		p_txt_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(p_txt_lbl, 2, Color8(0, 0, 0, 220))
		p_txt_lbl.mouse_filter = Control.MOUSE_FILTER_PASS
		prog_hbox.add_child(p_txt_lbl)

		# Action / Claim button
		var claim_btn = Button.new()
		claim_btn.add_theme_font_override("font", custom_font)
		claim_btn.add_theme_font_size_override("font_size", int(clamp(round(18.0 * ui_s), 15, 22)))
		_apply_text_outline(claim_btn, 3, Color8(0, 0, 0, 230))
		claim_btn.custom_minimum_size = Vector2(int(clamp(round(138.0 * ui_s), 124, 168)), int(clamp(round(41.0 * ui_s), 36, 52)))
		claim_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER

		if is_claimed:
			claim_btn.text = " " + LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_CLAIMED", "ALINDI")
			if ResourceLoader.exists("res://checkmark_icon.svg"):
				claim_btn.icon = TEX_CHECKMARK
				claim_btn.expand_icon = true
				claim_btn.add_theme_constant_override("icon_max_width", 16)
				claim_btn.add_theme_constant_override("h_separation", 6)
			claim_btn.disabled = true
			claim_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			apply_3d_style_to_button(claim_btn, Color8(30, 80, 40, 200), Color8(15, 50, 25), 10, 2)
			claim_btn.add_theme_color_override("font_disabled_color", Color.WHITE)
		elif is_ready:
			claim_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_CLAIM", "ÖDÜLÜ AL")
			apply_3d_style_to_button(claim_btn, active_theme.accent, active_theme.accent.darkened(0.35), 10, 3)
			claim_btn.add_theme_color_override("font_color", Color.WHITE)
			var q_id = q["id"]
			claim_btn.set_meta("custom_sfx", true)
			claim_btn.pressed.connect(func():
				var earned = Global.claim_quest_reward(q_id)
				if earned > 0:
					Global.play_reward_collect()
					var rew_fmt = LANG.get(Global.current_lang, LANG["ENG"]).get("EARNED_REWARD", "+%s %s")
					_show_toast(rew_fmt % [str(earned), LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")])
					_refresh_shop_tab()
			)
		else:
			claim_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_IN_PROGRESS", "DEVAM EDİYOR")
			claim_btn.disabled = true
			claim_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			apply_3d_style_to_button(claim_btn, Color8(45, 55, 75, 180), Color8(25, 30, 45), 10, 2)
			claim_btn.add_theme_color_override("font_disabled_color", Color.WHITE)

		q_row.add_child(claim_btn)

	# Minimal bottom breathing spacer (content fits on screen without vertical scrolling)
	var sp_bottom = Control.new()
	sp_bottom.custom_minimum_size = Vector2(0, 4)
	vbox.add_child(sp_bottom)

	return page

func _format_daily_date_ddmmyy(d_str: String) -> String:
	var parts = d_str.split("-")
	if parts.size() == 3:
		var yy = parts[0].substr(parts[0].length() - 2, 2) if parts[0].length() >= 2 else parts[0]
		return "%s/%s/%s" % [parts[2], parts[1], yy]
	return d_str

func _activate_ad_free_entitlement(show_feedback: bool = true, from_iap: bool = false, force_feedback: bool = false):
	var was_ad_free = Global.has_no_ads()
	Global.set_ad_free(true, from_iap)
	Global.remove_all_banners()
	menu_banner_ad_id = ""
	_set_house_ad_visible(false)
	_refresh_shop_tab()
	if show_feedback and (force_feedback or not was_ad_free):
		Global.play_prize_win()
		_show_toast(LANG[Global.current_lang].get("AD_FREE_UNLOCKED_TOAST", "Reklamsız Oyun kalıcı olarak açıldı!"))

func _on_buy_ad_free_coins_pressed():
	Global.play_click()
	if Global.has_no_ads():
		return
	if Global.ad_credits < Global.AD_FREE_COIN_COST:
		Global.play_ui_error()
		_show_toast(LANG[Global.current_lang].get("AD_FREE_NOT_ENOUGH_COINS", "Yetersiz Jeton! (10.000 Jeton gerekli)"))
		return
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.72)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.z_index = 140
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = active_theme.bg_bottom.darkened(0.22)
	sb.corner_radius_top_left = 18; sb.corner_radius_top_right = 18
	sb.corner_radius_bottom_left = 18; sb.corner_radius_bottom_right = 18
	sb.border_width_left = 2; sb.border_width_right = 2
	sb.border_width_top = 2; sb.border_width_bottom = 4
	sb.border_color = active_theme.accent
	sb.content_margin_left = 22; sb.content_margin_right = 22
	sb.content_margin_top = 20; sb.content_margin_bottom = 20
	panel.add_theme_stylebox_override("panel", sb)
	panel.custom_minimum_size = Vector2(360, 0)
	center.add_child(panel)

	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	panel.add_child(vb)

	var title_lbl = Label.new()
	title_lbl.text = LANG[Global.current_lang].get("AD_FREE_TITLE", "REKLAMSIZ OYUN")
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 28)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title_lbl)

	var msg_lbl = Label.new()
	msg_lbl.text = LANG[Global.current_lang].get("AD_FREE_CONFIRM_COINS", "10.000 Jeton karşılığında reklamları kalıcı olarak kaldırmak istiyor musun?")
	msg_lbl.add_theme_font_override("font", custom_font)
	msg_lbl.add_theme_font_size_override("font_size", 20)
	msg_lbl.add_theme_color_override("font_color", Color.WHITE)
	msg_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(msg_lbl)

	var hb = HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 14)
	vb.add_child(hb)

	var cancel_btn = Button.new()
	cancel_btn.text = LANG[Global.current_lang].get("CANCEL", "İPTAL")
	apply_3d_style_to_button(cancel_btn, Color8(70, 78, 92), Color8(40, 46, 56), 12, 3, 18, 10)
	cancel_btn.add_theme_font_override("font", custom_font)
	cancel_btn.add_theme_font_size_override("font_size", 20)
	cancel_btn.add_theme_color_override("font_color", Color.WHITE)
	cancel_btn.custom_minimum_size = Vector2(130, 50)
	cancel_btn.pressed.connect(func(): Global.play_click(); overlay.queue_free())
	hb.add_child(cancel_btn)

	var ok_btn = Button.new()
	ok_btn.text = "10.000"
	if ResourceLoader.exists("res://jeton_icon.svg"):
		ok_btn.icon = load("res://jeton_icon.svg")
		ok_btn.expand_icon = true
		ok_btn.add_theme_constant_override("icon_max_width", 18)
	apply_3d_style_to_button(ok_btn, Color8(38, 155, 72), Color8(20, 90, 40), 12, 3, 18, 10)
	ok_btn.add_theme_font_override("font", custom_font)
	ok_btn.add_theme_font_size_override("font_size", 20)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.custom_minimum_size = Vector2(140, 50)
	ok_btn.pressed.connect(func():
		overlay.queue_free()
		if Global.buy_ad_free_with_coins():
			Global.track_economy_event("buy_ad_free_coins", "ad_free", Global.AD_FREE_COIN_COST)
			_activate_ad_free_entitlement(true, false, true)
	)
	hb.add_child(ok_btn)

func _on_buy_ad_free_iap_pressed():
	Global.play_click()
	if Global.has_no_ads():
		return
	Global.track_economy_event("iap_click", Global.AD_FREE_PRODUCT_ID, 0)
	if billing:
		if not billing.is_ready():
			_show_toast(LANG[Global.current_lang].get("AD_PREPARING", "Lütfen birkaç saniye sonra tekrar deneyin..."))
			billing.start_connection()
			return
		if ad_free_purchase_option_id == "":
			billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
		var response = billing.purchase(Global.AD_FREE_PRODUCT_ID, _safe_billing_str(ad_free_purchase_option_id), _safe_billing_str(ad_free_offer_id))
		var r_code = response.get("response_code", -1)
		if r_code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED:
			_activate_ad_free_entitlement(true, true)
			billing.query_purchases(BillingClient.ProductType.INAPP)
		elif r_code != BillingClient.BillingResponseCode.OK and r_code != -1:
			_show_toast(_get_billing_error_message(r_code))
			billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
	else:
		if OS.is_debug_build():
			_activate_ad_free_entitlement(true, true)
		else:
			Global.play_ui_error()
			_show_toast(Global.get_text("BILLING_ERR_UNAVAILABLE"))

func _on_buy_premium_pressed():
	var bg_overlay = ColorRect.new()
	bg_overlay.color = Color(0, 0, 0, 0.75)
	bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(bg_overlay)

	var dlg = PanelContainer.new()
	var dlg_style = StyleBoxFlat.new()
	dlg_style.bg_color = active_theme.bg_bottom.darkened(0.22)
	dlg_style.corner_radius_top_left = 22; dlg_style.corner_radius_top_right = 22
	dlg_style.corner_radius_bottom_left = 22; dlg_style.corner_radius_bottom_right = 22
	dlg_style.border_width_top = 3; dlg_style.border_width_bottom = 5
	dlg_style.border_width_left = 3; dlg_style.border_width_right = 3
	dlg_style.border_color = active_theme.accent
	dlg_style.shadow_color = Color8(0, 0, 0, 180)
	dlg_style.shadow_size = 30
	dlg_style.content_margin_left = 36; dlg_style.content_margin_right = 36
	dlg_style.content_margin_top = 30; dlg_style.content_margin_bottom = 30
	dlg.add_theme_stylebox_override("panel", dlg_style)
	dlg.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.92, 580), 0)

	var dlg_center = CenterContainer.new()
	dlg_center.set_anchors_preset(Control.PRESET_FULL_RECT)
	dlg_center.add_child(dlg)
	bg_overlay.add_child(dlg_center)

	var dlg_vbox = VBoxContainer.new()
	dlg_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_vbox.add_theme_constant_override("separation", 22)
	dlg.add_child(dlg_vbox)

	var lang = Global.current_lang
	
	var titles = {
		"TR": "ELİT KULÜP'E KATIL",
		"ENG": "JOIN ELITE CLUB",
		"ESP": "ÚNETE AL CLUB ÉLITE",
		"POR": "ENTRE NO CLUBE ELITE",
		"ITA": "UNISCITI AL CLUB ÉLITE",
		"RUS": "ВСТУПИТЬ В ЭЛИТ КЛУБ",
		"UZB": "ELIT KLUBGA QO'SHILING",
		"DEU": "ELITE CLUB BEITRETEN",
		"FRA": "REJOINDRE LE CLUB ÉLITE"
	}
	
	var dlg_fp = Global.get_formatted_premium_price()
	var dlg_cc_str = Global.get_premium_currency_code()
	var p_price = _format_premium_currency_badge_text()
	var desc_dict = {
		"TR": "%s karşılığında Elit Kulüp üyeliğiyle reklamsız ve çevrimdışı deneyime, tüm özel kozmetiklere ve sınırsız maç hakkına kalıcı erişim elde et. Bu satın alım Google Play üzerinden gerçekleşir." % p_price,
		"ENG": "Get permanent access to Elite Club perks (ad-free & offline play, all custom cosmetics, and unlimited matches) for %s via Google Play." % p_price,
		"ESP": "Obtén acceso permanente al Club Élite (juego sin anuncios ni conexión, todos los cosméticos y partidos ilimitados) por %s a través de Google Play." % p_price,
		"POR": "Obtenha acesso permanente ao Clube Elite (sem anúncios, jogo offline, todos os cosméticos e partidas ilimitadas) por %s através do Google Play." % p_price,
		"ITA": "Ottieni l'accesso permanente al Club Élite (senza pubblicità, gioco offline, tutti i cosmetici e partite illimitate) per %s tramite Google Play." % p_price,
		"RUS": "Получи постоянный доступ к Элит Клубу (без рекламы, игра офлайн, вся косметика и безлимит матчей) за %s через Google Play." % p_price,
		"UZB": "%s evaziga Elit Klub a'zoligi bilan reklamasiz va oflayn o'yin, barcha bezaklar va cheksiz o'yinlarga doimiy ega bo'ling (Google Play orqali)." % p_price,
		"DEU": "Erhalte dauerhaften Zugang zum Elite Club (werbefrei & offline spielen, alle Kosmetikartikel und unbegrenzte Spiele) für %s über Google Play." % p_price,
		"FRA": "Accède à vie au Club Élite (sans pub, jeu hors ligne, tous les cosmétiques et matchs illimités) pour %s via Google Play." % p_price
	}

	var dlg_title = Label.new()
	dlg_title.text = titles.get(lang, titles["TR"])
	dlg_title.add_theme_font_override("font", custom_font)
	dlg_title.add_theme_font_size_override("font_size", 40)
	dlg_title.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(dlg_title, 3, Color8(0, 0, 0, 235))
	dlg_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_vbox.add_child(dlg_title)

	var dlg_price_pill = PanelContainer.new()
	dlg_price_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var dpp_style = StyleBoxFlat.new()
	var dpp_bg = active_theme.bg_bottom.darkened(0.32)
	dpp_style.bg_color = Color(dpp_bg.r, dpp_bg.g, dpp_bg.b, 0.96)
	dpp_style.corner_radius_top_left = 14; dpp_style.corner_radius_top_right = 14
	dpp_style.corner_radius_bottom_left = 14; dpp_style.corner_radius_bottom_right = 14
	dpp_style.border_width_left = 2; dpp_style.border_width_right = 2
	dpp_style.border_width_top = 2; dpp_style.border_width_bottom = 3
	dpp_style.border_color = active_theme.accent.lightened(0.24)
	dpp_style.content_margin_left = 20; dpp_style.content_margin_right = 20
	dpp_style.content_margin_top = 6; dpp_style.content_margin_bottom = 6
	dlg_price_pill.add_theme_stylebox_override("panel", dpp_style)
	dlg_vbox.add_child(dlg_price_pill)

	var dlg_price_row = HBoxContainer.new()
	dlg_price_row.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_price_row.add_theme_constant_override("separation", 8)
	dlg_price_pill.add_child(dlg_price_row)

	premium_dialog_price_lbl = Label.new()
	premium_dialog_price_lbl.text = dlg_fp
	premium_dialog_price_lbl.add_theme_font_override("font", custom_font)
	premium_dialog_price_lbl.add_theme_font_size_override("font_size", 32)
	premium_dialog_price_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(premium_dialog_price_lbl, 2, Color8(0, 0, 0, 235))
	premium_dialog_price_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	premium_dialog_price_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dlg_price_row.add_child(premium_dialog_price_lbl)

	var dlg_cc_chip = PanelContainer.new()
	dlg_cc_chip.visible = (dlg_cc_str != "" and not (dlg_cc_str in dlg_fp))
	dlg_cc_chip.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var dcc_style = StyleBoxFlat.new()
	var dcc_bg = active_theme.accent.darkened(0.32)
	dcc_style.bg_color = Color(dcc_bg.r, dcc_bg.g, dcc_bg.b, 0.88)
	dcc_style.corner_radius_top_left = 7; dcc_style.corner_radius_top_right = 7
	dcc_style.corner_radius_bottom_left = 7; dcc_style.corner_radius_bottom_right = 7
	dcc_style.border_width_left = 1; dcc_style.border_width_right = 1
	dcc_style.border_width_top = 1; dcc_style.border_width_bottom = 1
	dcc_style.border_color = active_theme.accent.lightened(0.22)
	dcc_style.content_margin_left = 9; dcc_style.content_margin_right = 9
	dcc_style.content_margin_top = 2; dcc_style.content_margin_bottom = 2
	dlg_cc_chip.add_theme_stylebox_override("panel", dcc_style)
	dlg_price_row.add_child(dlg_cc_chip)

	premium_dialog_currency_lbl = Label.new()
	premium_dialog_currency_lbl.text = dlg_cc_str
	premium_dialog_currency_lbl.add_theme_font_override("font", custom_font)
	premium_dialog_currency_lbl.add_theme_font_size_override("font_size", 18)
	premium_dialog_currency_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(premium_dialog_currency_lbl, 2, Color8(0, 0, 0, 215))
	premium_dialog_currency_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	premium_dialog_currency_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	dlg_cc_chip.add_child(premium_dialog_currency_lbl)

	var dlg_onetime_lbl = Label.new()
	dlg_onetime_lbl.text = _get_elite_club_onetime_note()
	dlg_onetime_lbl.add_theme_font_override("font", custom_font)
	dlg_onetime_lbl.add_theme_font_size_override("font_size", 18)
	dlg_onetime_lbl.add_theme_color_override("font_color", Color(0.88, 0.93, 0.98, 0.72))
	_apply_text_outline(dlg_onetime_lbl, 2, Color8(0, 0, 0, 205))
	dlg_onetime_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_vbox.add_child(dlg_onetime_lbl)

	var dlg_desc = Label.new()
	dlg_desc.text = desc_dict.get(lang, desc_dict["TR"])
	dlg_desc.add_theme_font_override("font", custom_font)
	dlg_desc.add_theme_font_size_override("font_size", 26)
	dlg_desc.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(dlg_desc, 2, Color8(0, 0, 0, 215))
	dlg_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	dlg_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	dlg_vbox.add_child(dlg_desc)

	var dlg_hbox = HBoxContainer.new()
	dlg_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	dlg_hbox.add_theme_constant_override("separation", 20)
	dlg_vbox.add_child(dlg_hbox)

	var cancel_btn = Button.new()
	cancel_btn.text = LANG[Global.current_lang].get("SHOP_CANCEL", "VAZGEÇ")
	cancel_btn.add_theme_font_override("font", custom_font)
	cancel_btn.add_theme_font_size_override("font_size", 26)
	cancel_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(cancel_btn, 3, Color8(0, 0, 0, 230))
	cancel_btn.custom_minimum_size = Vector2(190, 58)
	apply_3d_style_to_button(cancel_btn, active_theme.bg_top.lightened(0.15), active_theme.bg_bottom.darkened(0.3), 14, 4)
	cancel_btn.pressed.connect(func():
		Global.play_click()
		bg_overlay.queue_free()
	)
	dlg_hbox.add_child(cancel_btn)

	var confirm_btn = Button.new()
	confirm_btn.text = LANG[Global.current_lang].get("CONFIRM_YES", "ONAYLA")
	confirm_btn.add_theme_font_override("font", custom_font)
	confirm_btn.add_theme_font_size_override("font_size", 26)
	confirm_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(confirm_btn, 3, Color8(0, 0, 0, 235))
	confirm_btn.custom_minimum_size = Vector2(190, 58)
	apply_3d_style_to_button(confirm_btn, active_theme.accent.darkened(0.14), active_theme.accent.darkened(0.46), 14, 4)
	confirm_btn.pressed.connect(func():
		Global.play_click()
		bg_overlay.queue_free()
		if billing:
			if not billing.is_ready():
				_show_toast(LANG[Global.current_lang].get("AD_PREPARING", "Lütfen birkaç saniye sonra tekrar deneyin..."))
				billing.start_connection()
				return
			
			if premium_purchase_option_id == "":
				billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
			var response = billing.purchase("premium_unlock", _safe_billing_str(premium_purchase_option_id), _safe_billing_str(premium_offer_id))
			print("Billing purchase started: ", response)
			var r_code = response.get("response_code", -1)
			if r_code == BillingClient.BillingResponseCode.ITEM_ALREADY_OWNED:
				_activate_premium_entitlement(true)
				billing.query_purchases(BillingClient.ProductType.INAPP)
			elif r_code == BillingClient.BillingResponseCode.OK:
				# Purchase flow started on Google Play overlay
				pass
			elif r_code != -1:
				print("Billing error response code: ", r_code, " debug: ", response.get("debug_message", ""))
				_show_toast(_get_billing_error_message(r_code))
				billing.query_product_details(PackedStringArray(["premium_unlock", Global.AD_FREE_PRODUCT_ID]), BillingClient.ProductType.INAPP)
		else:
			if OS.is_debug_build():
				print("Mocking successful premium purchase in debug build")
				_activate_premium_entitlement(true)
			else:
				Global.play_ui_error()
				_show_toast(Global.get_text("BILLING_ERR_UNAVAILABLE"))
	)
	dlg_hbox.add_child(confirm_btn)

	if OS.is_debug_build():
		var test_btn = Button.new()
		test_btn.text = "TEST: ELİT MODU AÇ / KAPAT"
		test_btn.add_theme_font_override("font", custom_font)
		test_btn.add_theme_font_size_override("font_size", 16)
		test_btn.add_theme_color_override("font_color", Color.WHITE)
		test_btn.custom_minimum_size = Vector2(220, 34)
		test_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		apply_3d_style_to_button(test_btn, active_theme.bg_bottom.darkened(0.35), active_theme.bg_bottom.darkened(0.5), 10, 2, 10, 4)
		test_btn.pressed.connect(func():
			Global.play_click()
			Global.is_premium = not Global.is_premium
			Global.save_progression()
			bg_overlay.queue_free()
			_refresh_shop_tab()
			_show_toast("TEST: PRO = " + str(Global.is_premium))
		)
		dlg_vbox.add_child(test_btn)

func _on_toggle_premium_off():
	Global.play_click()
	Global.set_premium(false)
	if is_instance_valid(vip_top_bar):
		vip_top_bar.visible = false
	_ensure_house_ad_bar()
	_ensure_menu_top_banner()
	_update_start_button_display()
	_refresh_shop_tab()
	_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("PRO_OFF_TOAST", "PRO KAPATILDI"))

# ======================================================
# SWIPE INPUT
# ======================================================
func _is_pos_in_shop_carousels(pos: Vector2) -> bool:
	if current_tab != 2:
		return false
	if is_instance_valid(shop_balls_scroll) and shop_balls_scroll.is_visible_in_tree():
		if shop_balls_scroll.get_global_rect().has_point(pos):
			return true
	if is_instance_valid(shop_hats_scroll) and shop_hats_scroll.is_visible_in_tree():
		if shop_hats_scroll.get_global_rect().has_point(pos):
			return true
	return false

func _input(event: InputEvent):
	if is_instance_valid(tutorial_overlay) and tutorial_overlay.visible:
		swipe_active = false
		gesture_direction = "none"
		return
	if settings_overlay != null and settings_overlay.visible:
		return
	if event is InputEventKey and event.pressed:
		if event.keycode == KEY_RIGHT and current_tab < 2:
			_switch_tab(current_tab + 1)
		elif event.keycode == KEY_LEFT and current_tab > 0:
			_switch_tab(current_tab - 1)
	if event is InputEventMouseButton:
		if event.button_index == MOUSE_BUTTON_LEFT:
			if event.pressed:
				swipe_start = event.position
				swipe_active = true
				gesture_direction = "none"
			else:
				swipe_active = false
				gesture_direction = "none"
	elif event is InputEventScreenTouch:
		if event.pressed:
			swipe_start = event.position
			swipe_active = true
			gesture_direction = "none"
		else:
			swipe_active = false
			gesture_direction = "none"
	elif swipe_active and (event is InputEventMouseMotion or event is InputEventScreenDrag):
		var pos = event.position
		var delta_x = pos.x - swipe_start.x
		var delta_y = pos.y - swipe_start.y
		var abs_dx = abs(delta_x)
		var abs_dy = abs(delta_y)
		
		# Deadzone evaluation for directional gesture locking
		if gesture_direction == "none":
			if abs_dx > 14.0 or abs_dy > 14.0:
				if abs_dx > abs_dy * 1.35 and not _is_pos_in_shop_carousels(swipe_start):
					gesture_direction = "horizontal"
				else:
					# Vertical scrolling motion detected - lock out tab switching for this gesture
					gesture_direction = "vertical"
					
		if gesture_direction == "horizontal" and swipe_active:
			if abs_dx > swipe_threshold:
				swipe_active = false
				gesture_direction = "locked"
				if delta_x < 0 and current_tab < 2:
					_switch_tab(current_tab + 1)
				elif delta_x > 0 and current_tab > 0:
					_switch_tab(current_tab - 1)
		elif gesture_direction == "vertical" and swipe_active:
			var rel_y = event.relative.y
			if current_tab == 0 and is_instance_valid(stats_scroll):
				stats_scroll.scroll_vertical -= int(rel_y)
			elif current_tab == 2 and is_instance_valid(shop_scroll_node):
				if not _is_pos_in_shop_carousels(swipe_start):
					shop_scroll_node.scroll_vertical -= int(rel_y)

# ======================================================
# ADMOB & SHOP LOGIC
# ======================================================
func _update_shop_notification():
	if not is_instance_valid(shop_notification_dot): return
	var has_notif = false
	Global.check_daily_reset()
	for q in Global.daily_quests:
		if not q.get("claimed", false) and int(q.get("progress", 0)) >= int(q.get("target", 1)):
			has_notif = true
			break
	if Global.lucky_wheel_free_spins_used < 1: has_notif = true
	if Global.lucky_wheel_pending_ad_spins > 0: has_notif = true
	if Global.is_rewarded_ads_enabled():
		if Global.lucky_wheel_ad_spins_used < 3: has_notif = true
	else:
		if (Global.lucky_wheel_ad_spins_used < 3 and Global.is_wheel_extra_spin_ready()) or Global.is_free_gift_ready():
			has_notif = true
	shop_notification_dot.visible = has_notif

func _apply_coin_label_value(lbl: Label, suffix: String = "", prev_override: int = -1):
	if not is_instance_valid(lbl):
		return
	var target_val: int = Global.ad_credits
	var start_val: int = prev_override if prev_override >= 0 else (_last_displayed_credits if _last_displayed_credits >= 0 else target_val)
	if start_val == target_val or not is_inside_tree():
		lbl.text = str(target_val) + suffix
		return
	var delta: int = target_val - start_val
	# 1. Smooth roll-up number interpolation (no snapping)
	var tw = lbl.create_tween()
	tw.tween_method(func(v: float):
		if is_instance_valid(lbl):
			lbl.text = str(int(round(v))) + suffix
	, float(start_val), float(target_val), 0.42).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	# 2. Gentle squash-and-stretch spring + white highlight flash (zero extra SFX spam)
	var pill_target: Control = lbl
	if lbl.get_parent() and lbl.get_parent().get_parent() and lbl.get_parent().get_parent().get_parent() is Button:
		pill_target = lbl.get_parent().get_parent().get_parent() as Control
	pill_target.pivot_offset = pill_target.size * 0.5
	var pop_tw = pill_target.create_tween()
	if delta > 0:
		pop_tw.tween_property(pill_target, "scale", Vector2(1.14, 0.88), 0.08).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		pop_tw.tween_property(pill_target, "scale", Vector2(0.95, 1.06), 0.10).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN_OUT)
		pop_tw.tween_property(pill_target, "scale", Vector2.ONE, 0.14).set_trans(Tween.TRANS_SPRING).set_ease(Tween.EASE_OUT)
		lbl.self_modulate = Color(1.45, 1.45, 1.35, 1.0)
		var flash_tw = lbl.create_tween()
		flash_tw.tween_property(lbl, "self_modulate", Color.WHITE, 0.30).set_ease(Tween.EASE_OUT)
	else:
		pop_tw.tween_property(pill_target, "scale", Vector2(0.94, 1.05), 0.09).set_ease(Tween.EASE_OUT)
		pop_tw.tween_property(pill_target, "scale", Vector2.ONE, 0.14).set_ease(Tween.EASE_OUT)
	# 3. Compact floating delta badge (+N / -N)
	var delta_lbl = Label.new()
	delta_lbl.text = ("+" if delta > 0 else "") + str(delta)
	delta_lbl.add_theme_font_override("font", custom_font)
	delta_lbl.add_theme_font_size_override("font_size", 22)
	delta_lbl.add_theme_color_override("font_color", Color8(130, 255, 165) if delta > 0 else Color8(255, 145, 130))
	_apply_text_outline(delta_lbl, 3, Color8(0, 0, 0, 235))
	delta_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	delta_lbl.z_index = 90
	pill_target.add_child(delta_lbl)
	delta_lbl.position = Vector2(pill_target.size.x * 0.5 - 24.0, -6.0)
	var d_tw = delta_lbl.create_tween().set_parallel(true)
	d_tw.tween_property(delta_lbl, "position:y", -36.0, 0.65).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
	d_tw.tween_property(delta_lbl, "modulate:a", 0.0, 0.65).set_delay(0.18).set_ease(Tween.EASE_IN)
	d_tw.chain().tween_callback(func():
		if is_instance_valid(delta_lbl):
			delta_lbl.queue_free()
	)

func _refresh_shop_tab():
	_update_shop_notification()
	var prev_credits: int = _last_displayed_credits if _last_displayed_credits >= 0 else Global.ad_credits
	# 1. Update all currency labels across all UI elements
	for item in ui_labels:
		if is_instance_valid(item.get("node")):
			var t = item.get("type")
			if t == "currency_val" and item.node is Label:
				_apply_coin_label_value(item.node, "", prev_credits)
			elif t == "currency" and item.node is Label:
				_apply_coin_label_value(item.node, " " + LANG[Global.current_lang]["CURRENCY"], prev_credits)
				
	# 2. If shop tab is currently built at index 2, cleanly rebuild it without displacing tab containers
	if tabs_hbox and tabs_hbox.get_child_count() > 2:
		var current_shop = tabs_hbox.get_child(2)
		if current_shop and current_shop.name != "Shop_Placeholder":
			ui_labels = ui_labels.filter(func(e): return is_instance_valid(e.get("node")) and not current_shop.is_ancestor_of(e["node"]))
			var sw = get_viewport_rect().size.x
			tabs_hbox.remove_child(current_shop)
			current_shop.queue_free()
			var sh = get_viewport_rect().size.y
			var new_shop = _build_shop_tab()
			new_shop.custom_minimum_size = Vector2(sw, sh)
			new_shop.size_flags_vertical = Control.SIZE_EXPAND_FILL
			tabs_hbox.add_child(new_shop)
			tabs_hbox.move_child(new_shop, 2)
			_connect_all_buttons(new_shop)
			if prev_credits != Global.ad_credits:
				var rebuilt_lbl = new_shop.find_child("AdCreditsLabel", true, false) as Label
				if rebuilt_lbl:
					_apply_coin_label_value(rebuilt_lbl, "", prev_credits)
			# Lock position firmly to current tab
			tabs_hbox.position.x = -current_tab * sw
	_last_displayed_credits = Global.ad_credits

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		if billing != null and is_instance_valid(billing):
			if billing.has_method("is_ready") and billing.is_ready():
				billing.query_purchases(BillingClient.ProductType.INAPP)
			elif billing.has_method("get_connection_state") and billing.get_connection_state() == BillingClient.ConnectionState.DISCONNECTED:
				billing.start_connection()
		var dl_res = Global.apply_pending_deep_link()
		if bool(dl_res.get("applied", false)):
			_sync_league_dropdown_to_team(Global.home_team_name, true, false)
			_sync_league_dropdown_to_team(Global.away_team_name, false, false)
			populate_teams()
			call_deferred("_scroll_team_lists_to_selected", true, true, false)
		return
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		if is_instance_valid(daily_login_overlay):
			daily_login_overlay.queue_free()
			daily_login_overlay = null
			return
		if is_instance_valid(our_games_overlay):
			our_games_overlay.queue_free()
			our_games_overlay = null
			return
		if is_instance_valid(settings_overlay) and settings_overlay.visible:
			settings_overlay.visible = false
			return
		if is_instance_valid(player_list_overlay) and player_list_overlay.visible:
			player_list_overlay.visible = false
			return
		_show_exit_confirmation()

func _show_exit_confirmation():
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var p = PanelContainer.new()
	var p_s = StyleBoxFlat.new()
	p_s.bg_color = active_theme.bg_bottom.darkened(0.15)
	p_s.corner_radius_top_left = 22; p_s.corner_radius_top_right = 22
	p_s.corner_radius_bottom_left = 22; p_s.corner_radius_bottom_right = 22
	p_s.border_width_left = 3; p_s.border_width_right = 3
	p_s.border_width_top = 3; p_s.border_width_bottom = 5
	p_s.border_color = active_theme.accent
	p_s.shadow_color = Color8(0, 0, 0, 180)
	p_s.shadow_size = 25
	p_s.content_margin_left = 32; p_s.content_margin_right = 32
	p_s.content_margin_top = 26; p_s.content_margin_bottom = 26
	p.add_theme_stylebox_override("panel", p_s)
	p.custom_minimum_size = Vector2(500, 0)
	center.add_child(p)
	
	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 25)
	p.add_child(vb)
	
	var lbl = Label.new()
	lbl.text = LANG[Global.current_lang].get("EXIT_CONFIRM", "Oyundan çıkmak istiyor musunuz?")
	lbl.add_theme_font_override("font", custom_font)
	lbl.add_theme_font_size_override("font_size", 30)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(lbl)
	
	var hb = HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 24)
	vb.add_child(hb)
	
	var no_b = Button.new()
	no_b.text = LANG[Global.current_lang]["CLOSE"]
	no_b.add_theme_font_override("font", custom_font)
	no_b.add_theme_font_size_override("font_size", 26)
	no_b.custom_minimum_size = Vector2(160, 55)
	apply_3d_style_to_button(no_b, active_theme.bg_top.lightened(0.15), active_theme.bg_bottom.darkened(0.3), 12, 3)
	no_b.pressed.connect(func(): Global.play_click(); overlay.queue_free())
	hb.add_child(no_b)
	
	var yes_b = Button.new()
	yes_b.text = LANG[Global.current_lang]["CONFIRM_YES"]
	yes_b.add_theme_font_override("font", custom_font)
	yes_b.add_theme_font_size_override("font_size", 26)
	yes_b.add_theme_color_override("font_color", Color.WHITE)
	yes_b.custom_minimum_size = Vector2(160, 55)
	apply_3d_style_to_button(yes_b, active_theme.accent, active_theme.accent.darkened(0.35), 12, 4)
	yes_b.pressed.connect(func():
		Global.play_click()
		get_tree().quit()
	)
	hb.add_child(yes_b)

func _open_privacy_policy_modal():
	Global.play_click()
	var lang = Global.current_lang
	
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.75)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var p_panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.15)
	p_style.corner_radius_top_left = 24; p_style.corner_radius_top_right = 24
	p_style.corner_radius_bottom_left = 24; p_style.corner_radius_bottom_right = 24
	p_style.border_width_left = 3; p_style.border_width_right = 3
	p_style.border_width_top = 3; p_style.border_width_bottom = 5
	p_style.border_color = active_theme.accent
	p_style.shadow_color = Color8(0, 0, 0, 180)
	p_style.shadow_size = 25
	p_style.content_margin_left = 30; p_style.content_margin_right = 30
	p_style.content_margin_top = 30; p_style.content_margin_bottom = 30
	p_panel.add_theme_stylebox_override("panel", p_style)
	p_panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.9, 650), 0)
	center.add_child(p_panel)
	
	var pvbox = VBoxContainer.new()
	pvbox.alignment = BoxContainer.ALIGNMENT_CENTER
	pvbox.add_theme_constant_override("separation", 18)
	p_panel.add_child(pvbox)
	
	var p_title = Label.new()
	p_title.text = LANG[lang].get("PRIVACY_TITLE", "GİZLİLİK POLİTİKASI")
	p_title.add_theme_font_override("font", custom_font)
	p_title.add_theme_font_size_override("font_size", 34)
	p_title.add_theme_color_override("font_color", active_theme.accent)
	p_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pvbox.add_child(p_title)
	
	var policy_texts = {
		"TR": "Bol Gol Futbol, kullanıcı gizliliğine tam saygı duyar. Uygulamamız kişisel veri toplamaz veya satmaz. Oyun içi reklamlar (Google AdMob), uygulama içi satın alımlar (Google Play Billing) ve oturum (Play Games) Google'ın standart güvenli altyapısıyla çalışır.",
		"ENG": "Bol Gol Futbol respects your privacy. We do not collect or sell personal data. In-game ads (Google AdMob), purchases (Google Play Billing), and sign-in (Play Games) operate under Google's standard secure privacy framework.",
		"ESP": "Bol Gol Futbol respeta su privacidad. No recopilamos ni vendemos datos personales. Los anuncios (AdMob), compras (Google Play Billing) e inicio de sesión funcionan bajo los estándares de privacidad de Google.",
		"POR": "Bol Gol Futbol respeita a sua privacidade. Não coletamos nem vendemos dados pessoais. Anúncios (AdMob), compras (Google Play Billing) e login funcionam sob os padrões de privacidade da Google.",
		"ITA": "Bol Gol Futbol rispetta la tua privacy. Non raccogliamo né vendiamo dati personali. Annunci (AdMob), acquisti (Google Play Billing) e accesso (Play Games) operano secondo gli standard di sicurezza di Google.",
		"RUS": "Bol Gol Futbol уважает вашу конфиденциальность. Мы не собираем и не продаем личные данные. Реклама (Google AdMob), покупки (Google Play Billing) и вход (Play Games) работают по стандартам безопасности Google.",
		"UZB": "Bol Gol Futbol maxfiyligingizni hurmat qiladi. Biz shaxsiy ma'lumotlarni yig'maymiz va sotmaymiz. Reklamalar (Google AdMob), xaridlar (Google Play Billing) va kirish (Play Games) Google xavfsizlik standartlari asosida ishlaydi.",
		"DEU": "Bol Gol Futbol respektiert deine Privatsphäre. Wir sammeln oder verkaufen keine persönlichen Daten. Werbung (Google AdMob), Käufe (Google Play Billing) und Anmeldung (Play Games) laufen über Googles sichere Datenschutzstandards.",
		"FRA": "Bol Gol Futbol respecte votre vie privée. Nous ne collectons ni ne vendons de données personnelles. Les annonces (Google AdMob), achats (Google Play Billing) et connexions (Play Games) respectent les normes de sécurité de Google."
	}
	
	var p_body = Label.new()
	p_body.text = policy_texts.get(lang, policy_texts["ENG"])
	p_body.add_theme_font_override("font", custom_font)
	p_body.add_theme_font_size_override("font_size", 22)
	p_body.add_theme_color_override("font_color", Color.WHITE)
	p_body.autowrap_mode = TextServer.AUTOWRAP_WORD
	p_body.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pvbox.add_child(p_body)
	
	var close_btn = Button.new()
	close_btn.text = LANG[lang]["CLOSE"]
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.custom_minimum_size = Vector2(180, 55)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(close_btn, active_theme.accent, active_theme.accent.darkened(0.35), 12, 3)
	close_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
	)
	pvbox.add_child(close_btn)

func _navigate_to_favorite_team_selection():
	Global.play_click()
	_switch_tab(1)
	get_tree().create_timer(0.26).timeout.connect(func():
		if not is_inside_tree():
			return
		for btn in [fav_h_btn, fav_a_btn]:
			if is_instance_valid(btn):
				btn.pivot_offset = btn.size * 0.5
				var tw = create_tween().set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
				tw.tween_property(btn, "scale", Vector2(1.10, 1.10), 0.16)
				tw.tween_property(btn, "scale", Vector2.ONE, 0.14)
				tw.tween_property(btn, "scale", Vector2(1.08, 1.08), 0.15)
				tw.tween_property(btn, "scale", Vector2.ONE, 0.14)
	)

func _on_restore_purchases_pressed():
	Global.play_click()
	var lang = Global.current_lang
	if billing:
		_pending_manual_restore = true
		_restore_timeout_token += 1
		var expected_tok = _restore_timeout_token
		_show_toast(LANG.get(lang, LANG["ENG"]).get("RESTORE_CHECK", "Satın alımlar kontrol ediliyor..."))
		if billing.is_ready():
			billing.query_purchases(BillingClient.ProductType.INAPP)
		else:
			billing.start_connection()
		get_tree().create_timer(8.0).timeout.connect(func():
			if is_inside_tree() and _pending_manual_restore and _restore_timeout_token == expected_tok:
				_pending_manual_restore = false
				Global.play_ui_error()
				_show_toast(LANG.get(Global.current_lang, LANG["ENG"]).get("RESTORE_UNAVAILABLE", "Google Play Mağaza bağlantısı kurulamadı."))
		)
	else:
		if Global.has_no_ads():
			Global.play_reward_collect()
			_show_toast(LANG.get(lang, LANG["ENG"]).get("RESTORE_SUCCESS", "Satın alımlar geri yüklendi!"))
		else:
			Global.play_ui_error()
			_show_toast(LANG.get(lang, LANG["ENG"]).get("RESTORE_NONE", "Bu hesapta aktif satın alım bulunamadı."))

func _open_switch_account_modal():
	var lang = Global.current_lang
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.78)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var p = PanelContainer.new()
	var p_s = StyleBoxFlat.new()
	p_s.bg_color = active_theme.bg_bottom.darkened(0.18)
	p_s.corner_radius_top_left = 22; p_s.corner_radius_top_right = 22
	p_s.corner_radius_bottom_left = 22; p_s.corner_radius_bottom_right = 22
	p_s.border_width_left = 3; p_s.border_width_right = 3
	p_s.border_width_top = 3; p_s.border_width_bottom = 5
	p_s.border_color = active_theme.accent
	p_s.content_margin_left = 28; p_s.content_margin_right = 28
	p_s.content_margin_top = 24; p_s.content_margin_bottom = 24
	p.add_theme_stylebox_override("panel", p_s)
	p.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.90, 560), 0)
	center.add_child(p)

	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 16)
	p.add_child(vb)

	var title_lbl = Label.new()
	title_lbl.text = LANG.get(lang, LANG["ENG"]).get("SWITCH_ACCOUNT_BTN", "Switch Account").to_upper()
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 34)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vb.add_child(title_lbl)

	var desc_map = {
		"TR": "Android Google Play Games üzerinden başka bir Gmail hesabı seçip oyuna dönebilir veya giriş ekranına geçebilirsin. İstatistiklerin hesabına kaydedilir.",
		"ENG": "Choose another Gmail account in Google Play Games and return to the game, or log out to the welcome screen. Your stats stay synced to your account.",
		"ESP": "Elige otra cuenta de Gmail en Google Play Games y vuelve al juego, o regresa a la pantalla de inicio. Tus estadísticas se guardan en tu cuenta.",
		"POR": "Escolha outra conta Gmail no Google Play Games e volte ao jogo, ou saia para a tela inicial. As suas estatísticas ficam salvas na conta.",
		"ITA": "Scegli un altro account Gmail su Google Play Games e torna al gioco, oppure esci alla schermata iniziale. Le tue statistiche restano salvate.",
		"RUS": "Выберите другой аккаунт Gmail в Google Play Games и вернитесь в игру или выйдите на экран входа. Ваша статистика сохранится в аккаунте.",
		"UZB": "Google Play Games orqali boshqa Gmail hisobini tanlab o'yinga qayting yoki kirish ekraniga chiqing. Statistikangiz hisobingizda saqlanadi.",
		"DEU": "Wähle ein anderes Gmail-Konto in Google Play Games und kehre zurück, oder melde dich ab. Deine Statistiken bleiben gespeichert.",
		"FRA": "Choisis un autre compte Gmail dans Google Play Games et reviens en jeu, ou déconnecte-toi. Tes statistiques restent sauvegardées."
	}
	var desc_lbl = Label.new()
	desc_lbl.text = desc_map.get(lang, desc_map["ENG"])
	desc_lbl.add_theme_font_override("font", custom_font)
	desc_lbl.add_theme_font_size_override("font_size", 21)
	desc_lbl.add_theme_color_override("font_color", Color.WHITE)
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	vb.add_child(desc_lbl)

	var pg_btn = Button.new()
	var pg_texts = {"TR": "Google Play Games'i Aç & Değiştir", "ENG": "Open Google Play Games & Switch", "ESP": "Abrir Google Play Games", "POR": "Abrir Google Play Games", "ITA": "Apri Google Play Games", "RUS": "Открыть Google Play Games", "UZB": "Google Play Games'ni ochish", "DEU": "Google Play Games öffnen", "FRA": "Ouvrir Google Play Games"}
	pg_btn.text = pg_texts.get(lang, pg_texts["ENG"])
	pg_btn.add_theme_font_override("font", custom_font)
	pg_btn.add_theme_font_size_override("font_size", 22)
	pg_btn.add_theme_color_override("font_color", Color.WHITE)
	pg_btn.custom_minimum_size = Vector2(360, 52)
	apply_3d_style_to_button(pg_btn, Color8(15, 110, 60), Color8(10, 68, 36), 12, 3)
	pg_btn.pressed.connect(func():
		Global.play_click()
		Global.switch_local_account_session(false)
		OS.shell_open("https://play.google.com/store/apps/details?id=com.google.android.play.games")
		overlay.queue_free()
		get_tree().change_scene_to_file("res://welcome_screen.tscn")
	)
	vb.add_child(pg_btn)

	var out_btn = Button.new()
	var out_texts = {"TR": "Çıkış Yap (Giriş Ekranı)", "ENG": "Sign Out (Welcome Screen)", "ESP": "Cerrar Sesión", "POR": "Terminar Sessão", "ITA": "Esci (Schermata Iniziale)", "RUS": "Выйти (Экран входа)", "UZB": "Chiqish (Kirish ekrani)", "DEU": "Abmelden (Startbildschirm)", "FRA": "Déconnexion (Accueil)"}
	out_btn.text = out_texts.get(lang, out_texts["ENG"])
	out_btn.add_theme_font_override("font", custom_font)
	out_btn.add_theme_font_size_override("font_size", 22)
	out_btn.add_theme_color_override("font_color", Color.WHITE)
	out_btn.custom_minimum_size = Vector2(360, 52)
	apply_3d_style_to_button(out_btn, active_theme.accent.darkened(0.12), active_theme.accent.darkened(0.45), 12, 3)
	out_btn.pressed.connect(func():
		Global.play_click()
		Global.switch_local_account_session(false)
		overlay.queue_free()
		get_tree().change_scene_to_file("res://welcome_screen.tscn")
	)
	vb.add_child(out_btn)

	var cancel_b = Button.new()
	cancel_b.text = LANG.get(lang, LANG["ENG"]).get("SHOP_CANCEL", "CANCEL")
	cancel_b.add_theme_font_override("font", custom_font)
	cancel_b.add_theme_font_size_override("font_size", 22)
	cancel_b.add_theme_color_override("font_color", Color.WHITE)
	cancel_b.custom_minimum_size = Vector2(220, 48)
	apply_3d_style_to_button(cancel_b, active_theme.bg_top.lightened(0.14), active_theme.bg_bottom.darkened(0.3), 12, 3)
	cancel_b.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
	)
	vb.add_child(cancel_b)

func _on_update_available_detected(version_name: String, store_url: String):
	if Global.update_notice_dismissed_this_session:
		return
	_show_update_notice_banner(version_name, store_url)

func _show_update_notice_banner(version_name: String, store_url: String):
	if not is_inside_tree() or Global.update_notice_dismissed_this_session:
		return
	if is_instance_valid(update_notice_banner):
		update_notice_banner.queue_free()

	var holder = MarginContainer.new()
	holder.name = "UpdateNoticeBanner"
	holder.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	holder.grow_vertical = Control.GROW_DIRECTION_BEGIN
	holder.add_theme_constant_override("margin_left", 18)
	holder.add_theme_constant_override("margin_right", 18)
	holder.add_theme_constant_override("margin_bottom", 104)
	holder.mouse_filter = Control.MOUSE_FILTER_PASS
	holder.z_index = 120
	add_child(holder)
	update_notice_banner = holder

	var card = PanelContainer.new()
	card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var cs = StyleBoxFlat.new()
	cs.bg_color = active_theme.bg_bottom.darkened(0.22)
	cs.bg_color.a = 0.97
	cs.corner_radius_top_left = 18; cs.corner_radius_top_right = 18
	cs.corner_radius_bottom_left = 18; cs.corner_radius_bottom_right = 18
	cs.border_width_left = 2; cs.border_width_right = 2
	cs.border_width_top = 2; cs.border_width_bottom = 4
	cs.border_color = active_theme.accent
	cs.shadow_color = Color8(0, 0, 0, 175)
	cs.shadow_size = 16
	cs.shadow_offset = Vector2(0, 4)
	cs.content_margin_left = 16; cs.content_margin_right = 12
	cs.content_margin_top = 10; cs.content_margin_bottom = 10
	card.add_theme_stylebox_override("panel", cs)
	holder.add_child(card)

	var hb = HBoxContainer.new()
	hb.alignment = BoxContainer.ALIGNMENT_CENTER
	hb.add_theme_constant_override("separation", 10)
	card.add_child(hb)

	var msg_lbl = Label.new()
	var fmt = LANG.get(Global.current_lang, LANG["ENG"]).get("UPDATE_BANNER_FMT", "New update (v%s) is live!")
	msg_lbl.text = fmt % [version_name.lstrip("vV")]
	msg_lbl.add_theme_font_override("font", custom_font)
	msg_lbl.add_theme_font_size_override("font_size", 20)
	msg_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(msg_lbl, 2, Color8(0, 0, 0, 220))
	msg_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	msg_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	msg_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hb.add_child(msg_lbl)

	var upd_btn = Button.new()
	upd_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("UPDATE_BTN", "UPDATE")
	upd_btn.add_theme_font_override("font", custom_font)
	upd_btn.add_theme_font_size_override("font_size", 20)
	upd_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(upd_btn, 2, Color8(0, 0, 0, 230))
	upd_btn.custom_minimum_size = Vector2(124, 48)
	apply_3d_style_to_button(upd_btn, active_theme.accent.darkened(0.15), active_theme.accent.darkened(0.45), 12, 3, 14, 6)
	upd_btn.pressed.connect(func():
		Global.play_click()
		OS.shell_open(store_url)
	)
	hb.add_child(upd_btn)

	var close_b = Button.new()
	close_b.text = "×"
	close_b.add_theme_font_override("font", custom_font)
	close_b.add_theme_font_size_override("font_size", 24)
	close_b.add_theme_color_override("font_color", Color.WHITE)
	close_b.custom_minimum_size = Vector2(48, 48)
	apply_3d_style_to_button(close_b, active_theme.bg_bottom.darkened(0.4), active_theme.bg_bottom.darkened(0.6), 12, 2, 8, 4)
	close_b.pressed.connect(func():
		Global.play_click()
		Global.update_notice_dismissed_this_session = true
		if is_instance_valid(holder):
			var tw = create_tween()
			tw.tween_property(holder, "modulate:a", 0.0, 0.18)
			tw.tween_callback(holder.queue_free)
	)
	hb.add_child(close_b)

	holder.modulate.a = 0.0
	var in_tw = create_tween()
	in_tw.tween_property(holder, "modulate:a", 1.0, 0.25).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _show_toast(msg: String):
	var toast = PanelContainer.new()
	var t_style = StyleBoxFlat.new()
	t_style.bg_color = active_theme.bg_bottom.darkened(0.12)
	t_style.corner_radius_top_left = 22; t_style.corner_radius_top_right = 22
	t_style.corner_radius_bottom_left = 22; t_style.corner_radius_bottom_right = 22
	t_style.border_width_left = 2; t_style.border_width_right = 2
	t_style.border_width_top = 2; t_style.border_width_bottom = 3
	t_style.border_color = active_theme.accent
	t_style.shadow_color = Color8(0, 0, 0, 180)
	t_style.shadow_size = 20
	t_style.shadow_offset = Vector2(0, 6)
	t_style.content_margin_left = 28; t_style.content_margin_right = 28
	t_style.content_margin_top = 14; t_style.content_margin_bottom = 14
	toast.add_theme_stylebox_override("panel", t_style)
	toast.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.88, 540), 0)
	
	var lbl = Label.new()
	lbl.text = msg
	lbl.add_theme_font_override("font", custom_font)
	lbl.add_theme_font_size_override("font_size", 26)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	lbl.add_theme_constant_override("shadow_offset_y", 2)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast.add_child(lbl)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_TOP_WIDE)
	center.position.y = 150.0
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	toast.mouse_filter = Control.MOUSE_FILTER_IGNORE
	center.add_child(toast)
	add_child(center)
	
	toast.modulate.a = 0.0
	toast.scale = Vector2(0.9, 0.9)
	toast.pivot_offset = toast.size / 2.0
	
	var tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(toast, "modulate:a", 1.0, 0.35)
	tween.tween_property(toast, "scale", Vector2(1.0, 1.0), 0.35)
	tween.tween_property(center, "position:y", 160.0, 0.35).from(130.0)
	
	var fade_tween = create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_IN)
	fade_tween.tween_interval(2.5)
	fade_tween.tween_property(toast, "modulate:a", 0.0, 0.3)
	fade_tween.tween_callback(center.queue_free)

func _get_menu_banner_id() -> String:
	var admob_node = Global.admob_instance if (Global.admob_instance and is_instance_valid(Global.admob_instance)) else Global.get_node_or_null("Admob")
	if admob_node:
		if not admob_node.is_real:
			if OS.has_feature("ios"):
				if admob_node.ios_debug_banner_id != "":
					return admob_node.ios_debug_banner_id
				return "ca-app-pub-3940256099942544/2934735716"
			else:
				if admob_node.android_debug_banner_id != "":
					return admob_node.android_debug_banner_id
				return "ca-app-pub-3940256099942544/2014213617"
		else:
			if admob_node.android_real_banner_id != "":
				return admob_node.android_real_banner_id
	return MENU_BANNER_ID

func _ensure_menu_top_banner():
	if Global.has_no_ads():
		_set_house_ad_visible(false)
		Global.remove_all_banners()
		menu_banner_ad_id = ""
		if Global.is_premium:
			_ensure_vip_top_bar()
		elif is_instance_valid(vip_top_bar):
			vip_top_bar.visible = false
		return
	
	if is_instance_valid(vip_top_bar):
		vip_top_bar.visible = false
	
	_ensure_house_ad_bar()

	if not Global.is_banner_ads_enabled():
		_set_house_ad_visible(true)
		return

	var admob_node = Global.get_admob()
	if not admob_node:
		_set_house_ad_visible(true)
		return

	# If already loaded and active for menu, ensure it is shown and keep house button hidden to prevent accidental ad clicks
	if menu_banner_ad_id != "":
		_set_house_ad_visible(false)
		if admob_node.has_method("show_banner_ad"):
			admob_node.show_banner_ad(menu_banner_ad_id)
		return
	
	# Keep clickable house ad hidden while real banner is loading so a banner never pops in over a button tap
	_set_house_ad_visible(false)
	
	if is_banner_loading:
		return
	
	var is_inited = admob_node.get("is_initialization_completed") == true
	if not is_inited:
		if not admob_node.is_connected("initialization_completed", Callable(self, "_on_admob_initialized")):
			admob_node.connect("initialization_completed", Callable(self, "_on_admob_initialized"), CONNECT_ONE_SHOT)
		return

	is_banner_loading = true
	await get_tree().process_frame
	if not is_inside_tree() or Global.has_no_ads() or menu_banner_ad_id != "":
		is_banner_loading = false
		return

	var target_ad_unit = _get_menu_banner_id()
	if target_ad_unit == "":
		is_banner_loading = false
		return
	
	if admob_node.has_method("set_banner_position"):
		admob_node.set_banner_position(LoadAdRequest.AdPosition.TOP)
	if admob_node.has_method("set_banner_size"):
		admob_node.set_banner_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
	if admob_node.has_method("set_banner_collapsible_position"):
		admob_node.set_banner_collapsible_position(LoadAdRequest.CollapsiblePosition.DISABLED)
	if admob_node.has_method("set_banner_anchor_to_safe_area"):
		admob_node.set_banner_anchor_to_safe_area(false)
	
	if admob_node.has_method("create_banner_ad_request") and admob_node.has_method("load_banner_ad"):
		get_tree().create_timer(12.0).timeout.connect(func():
			if is_banner_loading and menu_banner_ad_id == "":
				is_banner_loading = false
		)
		var req = admob_node.create_banner_ad_request()
		req.set_ad_unit_id(target_ad_unit)
		req.set_ad_position(LoadAdRequest.AdPosition.TOP)
		req.set_ad_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
		if req.has_method("set_collapsible_position"):
			req.set_collapsible_position(LoadAdRequest.CollapsiblePosition.DISABLED)
		if req.has_method("set_anchor_to_safe_area"):
			req.set_anchor_to_safe_area(false)
		admob_node.load_banner_ad(req)
	elif admob_node.has_method("show_banner_ad"):
		is_banner_loading = false
		admob_node.show_banner_ad()

func _style_top_badge_button(btn: Button):
	if not is_instance_valid(btn):
		return
	if active_theme.is_empty():
		active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	var b_style = StyleBoxFlat.new()
	b_style.bg_color = active_theme.bg_bottom.darkened(0.30)
	b_style.bg_color.a = 0.96
	b_style.corner_radius_top_left = 0; b_style.corner_radius_top_right = 0
	b_style.corner_radius_bottom_left = 0; b_style.corner_radius_bottom_right = 0
	b_style.border_width_left = 0; b_style.border_width_right = 0
	b_style.border_width_top = 2; b_style.border_width_bottom = 3
	b_style.border_color = active_theme.accent.lightened(0.18)
	b_style.shadow_color = Color8(0, 0, 0, 130)
	b_style.shadow_size = 10
	b_style.shadow_offset = Vector2(0, 3)
	btn.add_theme_stylebox_override("normal", b_style)

	var b_hover = b_style.duplicate()
	b_hover.bg_color = active_theme.bg_bottom.darkened(0.18)
	b_hover.border_color = active_theme.accent.lightened(0.32)
	btn.add_theme_stylebox_override("hover", b_hover)

	var b_press = b_style.duplicate()
	b_press.border_width_bottom = 2
	btn.add_theme_stylebox_override("pressed", b_press)
	btn.add_theme_stylebox_override("focus", b_style)

	var icon_bg = btn.find_child("BadgeIconBox", true, false) as PanelContainer
	if icon_bg:
		var ib_s = StyleBoxFlat.new()
		ib_s.bg_color = active_theme.accent.darkened(0.52)
		ib_s.corner_radius_top_left = 10; ib_s.corner_radius_top_right = 10
		ib_s.corner_radius_bottom_left = 10; ib_s.corner_radius_bottom_right = 10
		ib_s.border_width_left = 1; ib_s.border_width_right = 1
		ib_s.border_width_top = 1; ib_s.border_width_bottom = 1
		ib_s.border_color = active_theme.accent.lightened(0.22)
		icon_bg.add_theme_stylebox_override("panel", ib_s)

func _refresh_top_bars_theme():
	if is_instance_valid(vip_top_bar):
		var vip_btn = vip_top_bar.get_node_or_null("VIP_Btn") as Button
		if vip_btn:
			_style_top_badge_button(vip_btn)
		_update_vip_top_bar_content()
	if is_instance_valid(house_ad_bar):
		var ad_btn = house_ad_bar.get_node_or_null("House_Ad_Btn") as Button
		if ad_btn:
			_style_top_badge_button(ad_btn)
		_update_house_ad_content()

func _update_vip_top_bar_content():
	if not is_instance_valid(vip_title_lbl) or not is_instance_valid(vip_desc_lbl):
		return
	var lang_data = LANG.get(Global.current_lang, LANG["ENG"])
	vip_title_lbl.text = lang_data.get("VIP_TITLE", "ELİT KULÜP ÜYESİ")
	vip_desc_lbl.text = lang_data.get("VIP_DESC", "Reklamsız Deneyim • Tüm Özel Kozmetikler & Sınırsız Maç Aktif")

func _show_elite_perks_popup():
	var bg_overlay = ColorRect.new()
	bg_overlay.color = Color(0, 0, 0, 0.72)
	bg_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	bg_overlay.gui_input.connect(func(event):
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			bg_overlay.queue_free()
	)
	add_child(bg_overlay)

	var dlg = PanelContainer.new()
	var dlg_style = StyleBoxFlat.new()
	dlg_style.bg_color = active_theme.bg_bottom.darkened(0.22)
	dlg_style.corner_radius_top_left = 22; dlg_style.corner_radius_top_right = 22
	dlg_style.corner_radius_bottom_left = 22; dlg_style.corner_radius_bottom_right = 22
	dlg_style.border_width_top = 2; dlg_style.border_width_bottom = 4
	dlg_style.border_width_left = 2; dlg_style.border_width_right = 2
	dlg_style.border_color = active_theme.accent.lightened(0.18)
	dlg_style.shadow_color = Color8(0, 0, 0, 190)
	dlg_style.shadow_size = 28
	dlg_style.content_margin_left = 28; dlg_style.content_margin_right = 28
	dlg_style.content_margin_top = 24; dlg_style.content_margin_bottom = 24
	dlg.add_theme_stylebox_override("panel", dlg_style)
	dlg.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.90, 540), 0)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.add_child(dlg)
	bg_overlay.add_child(center)

	var vb = VBoxContainer.new()
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", 14)
	dlg.add_child(vb)

	var header_hb = HBoxContainer.new()
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hb.add_theme_constant_override("separation", 10)
	vb.add_child(header_hb)

	var ic = TextureRect.new()
	ic.texture = preload("res://crownicon.svg")
	ic.custom_minimum_size = Vector2(34, 34)
	ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	header_hb.add_child(ic)

	var lang_data = LANG.get(Global.current_lang, LANG["ENG"])
	var t_lbl = Label.new()
	t_lbl.text = lang_data.get("VIP_TITLE", "ELİT KULÜP ÜYESİ")
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 34)
	t_lbl.add_theme_color_override("font_color", Color.WHITE)
	header_hb.add_child(t_lbl)

	var d_lbl = Label.new()
	d_lbl.text = lang_data.get("SHOP_PRO_DESC", "")
	d_lbl.add_theme_font_override("font", custom_font)
	d_lbl.add_theme_font_size_override("font_size", 22)
	d_lbl.add_theme_color_override("font_color", Color.WHITE)
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(d_lbl)

	var ok_btn = Button.new()
	ok_btn.text = lang_data.get("SHOP_TITLE", "MAĞAZA")
	ok_btn.add_theme_font_override("font", custom_font)
	ok_btn.add_theme_font_size_override("font_size", 24)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	ok_btn.custom_minimum_size = Vector2(200, 52)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(ok_btn, active_theme.accent.darkened(0.15), active_theme.accent.darkened(0.45), 14, 4, 18, 8)
	ok_btn.pressed.connect(func():
		Global.play_click()
		bg_overlay.queue_free()
		_switch_tab(2)
	)
	vb.add_child(ok_btn)

func _position_top_bar(bar: Control):
	if not is_instance_valid(bar) or not bar.is_inside_tree():
		return
	if is_instance_valid(tab_container):
		var target_idx = tab_container.get_index() + 1
		move_child(bar, target_idx)

func _get_top_bar_margin_top() -> int:
	var vp_h = max(get_viewport_rect().size.y, 1.0)
	var scr_h = max(float(DisplayServer.screen_get_size().y), 1.0)
	var safe_top_px = DisplayServer.get_display_safe_area().position.y
	var safe_vp = int(ceil(float(safe_top_px) * (vp_h / scr_h)))
	return clampi(max(26, safe_vp + 6), 26, 48)

func _create_top_badge_shell(margin_name: String, btn_name: String) -> Dictionary:
	if active_theme.is_empty():
		active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	var top_margin = MarginContainer.new()
	top_margin.name = margin_name
	top_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_margin.add_theme_constant_override("margin_top", _get_top_bar_margin_top())
	top_margin.add_theme_constant_override("margin_left", 0)
	top_margin.add_theme_constant_override("margin_right", 0)
	top_margin.mouse_filter = Control.MOUSE_FILTER_PASS
	add_child(top_margin)
	_position_top_bar(top_margin)

	var badge_btn = Button.new()
	badge_btn.name = btn_name
	badge_btn.custom_minimum_size = Vector2(0, 62)
	badge_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	badge_btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
	top_margin.add_child(badge_btn)

	var inner_pad = MarginContainer.new()
	inner_pad.set_anchors_preset(Control.PRESET_FULL_RECT)
	inner_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	inner_pad.add_theme_constant_override("margin_left", 22)
	inner_pad.add_theme_constant_override("margin_right", 22)
	inner_pad.add_theme_constant_override("margin_top", 5)
	inner_pad.add_theme_constant_override("margin_bottom", 6)
	badge_btn.add_child(inner_pad)

	var hb = HBoxContainer.new()
	hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	hb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	hb.size_flags_vertical = Control.SIZE_EXPAND_FILL
	hb.add_theme_constant_override("separation", 14)
	inner_pad.add_child(hb)

	var icon_box = PanelContainer.new()
	icon_box.name = "BadgeIconBox"
	icon_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.custom_minimum_size = Vector2(38, 38)
	icon_box.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(icon_box)

	var icon_center = CenterContainer.new()
	icon_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_box.add_child(icon_center)

	var icon_rect = TextureRect.new()
	icon_rect.texture = preload("res://crownicon.svg")
	icon_rect.custom_minimum_size = Vector2(22, 22)
	icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	icon_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	icon_center.add_child(icon_rect)

	var vb = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.alignment = BoxContainer.ALIGNMENT_CENTER
	vb.add_theme_constant_override("separation", -5)
	vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	hb.add_child(vb)

	var title_lbl = Label.new()
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 19)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	title_lbl.add_theme_constant_override("shadow_offset_y", 1)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	title_lbl.clip_text = true
	title_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vb.add_child(title_lbl)

	var desc_lbl = Label.new()
	desc_lbl.add_theme_font_override("font", custom_font)
	desc_lbl.add_theme_font_size_override("font_size", 15)
	desc_lbl.add_theme_color_override("font_color", Color.WHITE)
	desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	desc_lbl.clip_text = true
	desc_lbl.text_overrun_behavior = TextServer.OVERRUN_TRIM_ELLIPSIS
	vb.add_child(desc_lbl)

	_style_top_badge_button(badge_btn)
	return {
		"margin": top_margin,
		"btn": badge_btn,
		"icon_rect": icon_rect,
		"title_lbl": title_lbl,
		"desc_lbl": desc_lbl
	}

func _ensure_vip_top_bar():
	if not Global.is_premium:
		if is_instance_valid(vip_top_bar):
			vip_top_bar.visible = false
		return

	if is_instance_valid(vip_top_bar):
		vip_top_bar.visible = true
		vip_top_bar.add_theme_constant_override("margin_top", _get_top_bar_margin_top())
		_position_top_bar(vip_top_bar)
		_refresh_top_bars_theme()
		return

	var shell = _create_top_badge_shell("VIP_Top_Bar", "VIP_Btn")
	vip_top_bar = shell["margin"]
	vip_title_lbl = shell["title_lbl"]
	vip_desc_lbl = shell["desc_lbl"]
	var vip_btn = shell["btn"] as Button
	vip_btn.pressed.connect(func():
		Global.play_click()
		_show_elite_perks_popup()
	)
	_update_vip_top_bar_content()

func _ensure_house_ad_bar():
	if Global.has_no_ads():
		if is_instance_valid(house_ad_bar):
			house_ad_bar.visible = false
		return
	
	if is_instance_valid(house_ad_bar):
		house_ad_bar.visible = true
		house_ad_bar.add_theme_constant_override("margin_top", _get_top_bar_margin_top())
		_position_top_bar(house_ad_bar)
		_refresh_top_bars_theme()
		return
	
	var shell = _create_top_badge_shell("House_Ad_Top_Bar", "House_Ad_Btn")
	house_ad_bar = shell["margin"]
	house_ad_icon_rect = shell["icon_rect"]
	house_ad_title_lbl = shell["title_lbl"]
	house_ad_desc_lbl = shell["desc_lbl"]
	var ad_btn = shell["btn"] as Button
	ad_btn.pressed.connect(_on_house_ad_clicked)
	_update_house_ad_content()
	
	if not house_ad_timer:
		house_ad_timer = Timer.new()
		house_ad_timer.wait_time = 12.0
		house_ad_timer.one_shot = false
		house_ad_timer.timeout.connect(_on_house_ad_timer_timeout)
		add_child(house_ad_timer)
		house_ad_timer.start()

func _update_house_ad_content():
	if not is_instance_valid(house_ad_title_lbl) or not is_instance_valid(house_ad_desc_lbl):
		return
	var lang_data = LANG.get(Global.current_lang, LANG["ENG"])
	var icon_path = "res://crownicon.svg"
	match house_ad_idx:
		0:
			icon_path = "res://crownicon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_PRO_TITLE", "ELİT KULÜP AYRICALIKLARI")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_PRO_DESC", "Reklamsız deneyim, tüm özel toplar, taçlar ve sınırsız maç hakkı!")
		1:
			icon_path = "res://wheel_icon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_WHEEL_TITLE", "ŞANS ÇARKI")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_WHEEL_DESC", "Günün ücretsiz çevirmesini kullan, jetonları kap!")
		2:
			icon_path = "res://quest_icon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_QUEST_TITLE", "GÜNLÜK GÖREVLER")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_QUEST_DESC", "Günün görevlerini tamamla, ekstra jeton ödüllerini topla!")
		3:
			icon_path = "res://squad_icon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_TIP2_TITLE", "KADRO KURUCU & KAPTAN")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_TIP2_DESC", "Takımının ilk 11'ini ve kaptanını belirle, sahaya kendi kadronla çık!")
		4:
			icon_path = "res://trophy_icon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_FAV_TITLE", "FAVORİ TAKIM & KARİYER")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_FAV_DESC", "Takımını seç, kupa ve gol istatistiklerini takip et!")
		5:
			icon_path = "res://crownicon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_PRO_TITLE", "ELİT KULÜP AYRICALIKLARI")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_PRO_DESC", "Reklamsız deneyim, tüm özel toplar, taçlar ve sınırsız maç hakkı!")
		6:
			icon_path = "res://languageicon.svg"
			house_ad_title_lbl.text = lang_data.get("HOUSE_AD_WEB_TITLE", "CANLI SIRALAMA: EBSTUDYO.COM")
			house_ad_desc_lbl.text = lang_data.get("HOUSE_AD_WEB_DESC", "Küresel liderlik tablosunu ve turnuva rekorlarını webden takip et!")
	if is_instance_valid(house_ad_icon_rect) and ResourceLoader.exists(icon_path):
		house_ad_icon_rect.texture = load(icon_path)

func _on_house_ad_timer_timeout():
	if not is_instance_valid(house_ad_bar) or not house_ad_bar.visible:
		return
	house_ad_idx = (house_ad_idx + 1) % 7
	_update_house_ad_content()

func _on_house_ad_clicked():
	Global.play_click()
	match house_ad_idx:
		0:
			_on_buy_premium_pressed()
		1:
			_open_lucky_wheel()
		2:
			_open_daily_quests()
		3:
			_open_player_list()
		4:
			_switch_tab(0)
		5:
			_switch_tab(2)
		6:
			OS.shell_open("https://ebstudyo.com")

func _set_house_ad_visible(is_vis: bool = true):
	if is_instance_valid(house_ad_bar):
		house_ad_bar.visible = is_vis and (not Global.has_no_ads())

func _get_shop_watch_ad_label() -> String:
	var amt = Global.rewarded_coin_amount
	match Global.current_lang:
		"ENG": return "WATCH VIDEO (+%d Coins)" % amt
		"ESP": return "VER VIDEO (+%d Monedas)" % amt
		"POR": return "VER VÍDEO (+%d Moedas)" % amt
		"ITA": return "GUARDA VIDEO (+%d Monete)" % amt
		"RUS": return "СМОТРЕТЬ ВИДЕО (+%d Монет)" % amt
		"UZB": return "VIDEO KO'RISH (+%d Tanga)" % amt
		"DEU": return "VIDEO ANSEHEN (+%d Münzen)" % amt
		"FRA": return "VOIR VIDÉO (+%d Pièces)" % amt
		_: return "VİDEO İZLE (+%d Jeton)" % amt

func _request_rewarded_ad():
	if not Global.is_rewarded_ads_enabled():
		return
	if is_rewarded_loading: return
	var admob_node = Global.get_admob()
	if admob_node and admob_node.has_method("load_rewarded_ad"):
		if admob_node.get("is_initialization_completed") != true:
			return
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			return
		is_rewarded_loading = true
		admob_node.load_rewarded_ad()

var active_reward_purpose: String = "none"
var reward_session_token: int = 0
var reward_earned_for_session: int = -1
var wheel_on_reward_callback: Callable = Callable()
var current_wheel_status_callback: Callable = Callable()
var current_shop_reward_btn_refresh: Callable = Callable()

func _on_shop_reward_btn_pressed():
	if Global.is_rewarded_ads_enabled():
		_show_admob_rewarded()
	else:
		_claim_free_gift_reward()

func _claim_free_gift_reward():
	Global.play_click()
	if not Global.is_free_gift_ready():
		var cd = int(ceil(Global.get_free_gift_cooldown_left()))
		var mins = cd / 60
		var secs = cd % 60
		var fmt = LANG.get(Global.current_lang, LANG["ENG"]).get("AD_COOLDOWN_WAIT", "Lütfen bekle: %02d:%02d")
		_show_toast(fmt % [mins, secs])
		return

	var earned = Global.claim_free_gift_coins()
	if earned <= 0:
		return

	_refresh_shop_tab()
	_update_start_button_display()

	var lang_dict = LANG.get(Global.current_lang, LANG["ENG"])
	var title_txt = lang_dict.get("FREE_GIFT_TITLE", "HEDİYE JETON!")
	var bal_prefix = "Güncel Bakiye: "
	if Global.current_lang == "ENG":
		bal_prefix = "Current Balance: "
	elif Global.current_lang == "ESP":
		bal_prefix = "Saldo Actual: "
	elif Global.current_lang == "POR":
		bal_prefix = "Saldo Atual: "
	elif Global.current_lang == "ITA":
		bal_prefix = "Saldo Attuale: "
	elif Global.current_lang == "RUS":
		bal_prefix = "Текущий баланс: "
	elif Global.current_lang == "UZB":
		bal_prefix = "Joriy balans: "
	elif Global.current_lang == "DEU":
		bal_prefix = "Aktuelles Guthaben: "
	elif Global.current_lang == "FRA":
		bal_prefix = "Solde actuel : "

	var curr_name = lang_dict.get("CURRENCY", "Jeton")
	_show_prize_dialog(title_txt, "+" + str(earned) + " " + curr_name, bal_prefix + str(Global.ad_credits) + " " + curr_name)

func _show_admob_rewarded():
	if not Global.is_rewarded_ads_enabled():
		_claim_free_gift_reward()
		return
	Global.play_click()

	if not Global.is_rewarded_ad_ready():
		var cd = int(Global.get_rewarded_ad_cooldown_left())
		var mins = cd / 60
		var secs = cd % 60
		var fmt = LANG.get(Global.current_lang, LANG["ENG"]).get("AD_COOLDOWN_WAIT", "Lütfen bekle: %02d:%02d")
		_show_toast(fmt % [mins, secs])
		return

	if OS.get_name() == "Android" and not Global.has_device_internet_now():
		Global.trigger_network_recovery_now()
		_show_toast(_get_offline_or_loading_ad_toast())
		return

	var admob_node = Global.get_admob()
	if admob_node and admob_node.has_method("show_rewarded_ad"):
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			reward_session_token += 1
			active_reward_purpose = "general"
			wheel_on_reward_callback = Callable()
			admob_node.show_rewarded_ad()
		else:
			Global.trigger_network_recovery_now()
			_show_toast(_get_offline_or_loading_ad_toast())
			_request_rewarded_ad()
	elif OS.is_debug_build() and not (OS.get_name() in ["Android", "iOS"]):
		# Fallback strictly for desktop PC editor testing without mobile AdMob SDK
		print("AdMob plugin not loaded on desktop debug. Mocking reward.")
		reward_session_token += 1
		active_reward_purpose = "general"
		wheel_on_reward_callback = Callable()
		_on_rewarded_video_earned(null, null)
	else:
		Global.trigger_network_recovery_now()
		_show_toast(_get_offline_or_loading_ad_toast())

func _get_offline_or_loading_ad_toast() -> String:
	if not Global._is_network_verified:
		match Global.current_lang:
			"ENG": return "Internet connection required to watch ads and earn rewards."
			"ESP": return "Se requiere conexión a internet para ver anuncios y ganar recompensas."
			"POR": return "É necessária ligação à internet para ver anúncios e ganhar prémios."
			"ITA": return "Connessione internet richiesta per guardare annunci e ottenere premi."
			"RUS": return "Для просмотра рекламы и получения наград нужен интернет."
			"UZB": return "Reklama ko'rish va mukofot olish uchun internet kerak."
			"DEU": return "Internetverbindung erforderlich, um Werbung anzusehen und Belohnungen zu erhalten."
			"FRA": return "Connexion internet requise pour regarder une pub et gagner des récompenses."
			_: return "Bu ödülü kazanmak için internet bağlantısı gerekiyor."
	return LANG.get(Global.current_lang, LANG["ENG"]).get("AD_PREPARING", "Reklam hazırlanıyor, lütfen birkaç saniye sonra tekrar deneyin...")

func _show_offline_connection_required_dialog():
	var existing = get_node_or_null("OfflineRequiredOverlay")
	if is_instance_valid(existing):
		existing.queue_free()
	var lang = Global.current_lang
	var title_txt = "İNTERNET BAĞLANTISI GEREKLİ"
	var desc_txt = "Çevrimdışı ücretsiz maç limitine (%d maç) ulaştın. Devam etmek için interneti aç veya Reklamsız Oyun ile her yerde çevrimdışı oyna!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
	var retry_txt = "TEKRAR DENE"
	var shop_txt = "REKLAMSIZ OYUN"
	var checking_txt = "Bağlantı kontrol ediliyor..."
	var still_off_txt = "Hâlâ internet bağlantısı yok. Lütfen Wi-Fi veya mobil veriyi aç."
	if lang == "ENG":
		title_txt = "INTERNET CONNECTION REQUIRED"
		desc_txt = "You've reached the offline free match limit (%d matches). Turn on internet to continue or unlock Ad-Free Game to play offline anytime!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "TRY AGAIN"
		shop_txt = "AD-FREE GAME"
		checking_txt = "Checking connection..."
		still_off_txt = "Still offline. Please enable Wi-Fi or mobile data."
	elif lang == "ESP":
		title_txt = "CONEXIÓN A INTERNET REQUERIDA"
		desc_txt = "Alcanzaste el límite de partidos sin conexión (%d). Activa internet para seguir o desbloquea Juego Sin Anuncios." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "REINTENTAR"
		shop_txt = "SIN ANUNCIOS"
		checking_txt = "Comprobando conexión..."
		still_off_txt = "Sin conexión. Activa Wi-Fi o datos móviles."
	elif lang == "POR":
		title_txt = "LIGAÇÃO À INTERNET NECESSÁRIA"
		desc_txt = "Atingiste o limite de jogos offline (%d). Liga a internet para continuar ou desbloqueia o Jogo Sem Anúncios." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "TENTAR NOVAMENTE"
		shop_txt = "SEM ANÚNCIOS"
		checking_txt = "A verificar ligação..."
		still_off_txt = "Ainda sem internet. Ativa o Wi-Fi ou dados móveis."
	elif lang == "ITA":
		title_txt = "CONNESSIONE INTERNET RICHIESTA"
		desc_txt = "Hai raggiunto il limite di partite offline (%d). Attiva internet per continuare o sblocca Gioco Senza Pubblicità." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "RIPROVA"
		shop_txt = "SENZA PUBBLICITÀ"
		checking_txt = "Controllo connessione..."
		still_off_txt = "Ancora offline. Attiva Wi-Fi o dati mobili."
	elif lang == "RUS":
		title_txt = "ТРЕБУЕТСЯ ИНТЕРНЕТ"
		desc_txt = "Достигнут лимит офлайн-матчей (%d). Включи интернет для продолжения или открой Игру без рекламы для офлайн-режима!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "ПОВТОРИТЬ"
		shop_txt = "БЕЗ РЕКЛАМЫ"
		checking_txt = "Проверка связи..."
		still_off_txt = "Нет интернета. Включи Wi-Fi или мобильные данные."
	elif lang == "UZB":
		title_txt = "INTERNET ULANISHI KERAK"
		desc_txt = "Oflayn bepul o'yinlar chegarasiga (%d ta o'yin) yetdingiz. Davom etish uchun internetni yoqing yoki Reklamasiz O'yinni oching!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "QAYTA URINISH"
		shop_txt = "REKLAMASIZ O'YIN"
		checking_txt = "Ulanish tekshirilmoqda..."
		still_off_txt = "Hali ham internet yo'q. Wi-Fi yoki mobil internetni yoqing."
	elif lang == "DEU":
		title_txt = "INTERNETVERBINDUNG ERFORDERLICH"
		desc_txt = "Offline-Gratislimit (%d Spiele) erreicht. Aktiviere das Internet oder schalte Werbefreies Spiel für Offline-Spiele frei!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "ERNEUT VERSUCHEN"
		shop_txt = "WERBEFREIES SPIEL"
		checking_txt = "Verbindung wird geprüft..."
		still_off_txt = "Weiterhin offline. Bitte aktiviere WLAN oder mobile Daten."
	elif lang == "FRA":
		title_txt = "CONNEXION INTERNET REQUISE"
		desc_txt = "Limite de matchs hors ligne atteinte (%d). Active internet pour continuer ou débloque Jeu Sans Pub pour jouer hors ligne !" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "RÉESSAYER"
		shop_txt = "JEU SANS PUB"
		checking_txt = "Vérification..."
		still_off_txt = "Toujours hors ligne. Active le Wi-Fi ou les données mobiles."

	var overlay = ColorRect.new()
	overlay.name = "OfflineRequiredOverlay"
	overlay.color = Color(0, 0, 0, 0.84)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 140
	add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x * 0.94, 400.0, 565.0), 0)
	var p_sb = StyleBoxFlat.new()
	p_sb.bg_color = active_theme.bg_bottom.darkened(0.24)
	p_sb.bg_color.a = 0.98
	p_sb.corner_radius_top_left = 26; p_sb.corner_radius_top_right = 26
	p_sb.corner_radius_bottom_left = 26; p_sb.corner_radius_bottom_right = 26
	p_sb.border_width_left = 2; p_sb.border_width_right = 2
	p_sb.border_width_top = 2; p_sb.border_width_bottom = 6
	p_sb.border_color = active_theme.accent
	p_sb.content_margin_left = 30; p_sb.content_margin_right = 30
	p_sb.content_margin_top = 28; p_sb.content_margin_bottom = 28
	panel.add_theme_stylebox_override("panel", p_sb)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)

	var t_lbl = Label.new()
	t_lbl.text = title_txt
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 36)
	t_lbl.add_theme_color_override("font_color", Color8(255, 220, 80))
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(t_lbl)

	var d_lbl = Label.new()
	d_lbl.text = desc_txt
	d_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	d_lbl.add_theme_font_override("font", custom_font)
	d_lbl.add_theme_font_size_override("font_size", 26)
	d_lbl.add_theme_color_override("font_color", Color.WHITE)
	d_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(d_lbl)

	var retry_btn = Button.new()
	retry_btn.text = retry_txt
	retry_btn.custom_minimum_size = Vector2(312, 68)
	retry_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retry_btn.add_theme_font_override("font", custom_font)
	retry_btn.add_theme_font_size_override("font_size", 30)
	retry_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(retry_btn, Color8(34, 175, 85), Color8(18, 110, 50), 16, 4.5, 24, 10)
	retry_btn.pressed.connect(func():
		Global.play_click()
		retry_btn.disabled = true
		retry_btn.text = checking_txt
		Global.fetch_remote_ad_config(true, func(is_ok: bool):
			if not is_instance_valid(self):
				return
			if is_ok:
				if is_instance_valid(overlay):
					overlay.queue_free()
				_on_network_restored()
			else:
				if is_instance_valid(retry_btn):
					retry_btn.disabled = false
					retry_btn.text = retry_txt
				_show_toast(still_off_txt)
		)
	)
	vbox.add_child(retry_btn)

	var shop_btn = Button.new()
	shop_btn.text = shop_txt
	shop_btn.custom_minimum_size = Vector2(288, 58)
	shop_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	shop_btn.add_theme_font_override("font", custom_font)
	shop_btn.add_theme_font_size_override("font_size", 26)
	shop_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(shop_btn, active_theme.accent.darkened(0.18), active_theme.accent.darkened(0.45), 14, 3.5, 20, 8)
	shop_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(overlay):
			overlay.queue_free()
		_switch_tab(2)
	)
	vbox.add_child(shop_btn)

	var close_btn = Button.new()
	close_btn.text = LANG.get(lang, LANG["ENG"]).get("CLOSE", "KAPAT")
	close_btn.custom_minimum_size = Vector2(216, 54)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
	apply_3d_style_to_button(close_btn, active_theme.bg_top.darkened(0.32), active_theme.bg_top.darkened(0.55), 12, 2.5, 16, 6)
	close_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(overlay):
			overlay.queue_free()
	)
	vbox.add_child(close_btn)

func _show_prize_dialog(title_txt: String, amount_txt: String, sub_txt: String = ""):
	Global.play_reward_collect()
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.88)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.25)
	p_style.corner_radius_top_left = 26; p_style.corner_radius_top_right = 26
	p_style.corner_radius_bottom_left = 26; p_style.corner_radius_bottom_right = 26
	p_style.border_width_left = 2; p_style.border_width_right = 2
	p_style.border_width_top = 3; p_style.border_width_bottom = 6
	p_style.border_color = Color8(255, 215, 0, 230) # Gold specular border
	p_style.shadow_color = Color8(0, 0, 0, 220)
	p_style.shadow_size = 45
	p_style.content_margin_left = 38; p_style.content_margin_right = 38
	p_style.content_margin_top = 32; p_style.content_margin_bottom = 30
	panel.add_theme_stylebox_override("panel", p_style)
	panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.92, 500), 0)
	panel.pivot_offset = Vector2(min(get_viewport_rect().size.x * 0.92, 500) / 2.0, 200)
	center.add_child(panel)
	
	# Pop-in scale bounce animation
	panel.scale = Vector2(0.8, 0.8)
	panel.modulate.a = 0.0
	var pop_tw = overlay.create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	pop_tw.tween_property(panel, "scale", Vector2.ONE, 0.45)
	pop_tw.tween_property(panel, "modulate:a", 1.0, 0.35)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)
	
	var t_lbl = Label.new()
	t_lbl.text = title_txt
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 44)
	t_lbl.add_theme_color_override("font_color", Color.WHITE)
	t_lbl.add_theme_color_override("font_shadow_color", Color8(180, 100, 0, 200))
	t_lbl.add_theme_constant_override("shadow_offset_y", 3)
	_apply_text_outline(t_lbl, 4, Color8(0, 0, 0, 235))
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(t_lbl)
	
	# Coin Showcase Container with Glowing Aura Backdrop
	var coin_box = CenterContainer.new()
	coin_box.custom_minimum_size = Vector2(130, 130)
	vbox.add_child(coin_box)
	
	var aura = Control.new()
	aura.custom_minimum_size = Vector2(130, 130)
	aura.draw.connect(func():
		var c = aura.size / 2.0
		# Multi-layered golden sunburst glow
		aura.draw_circle(c, 58.0, Color8(255, 215, 0, 45))
		aura.draw_circle(c, 44.0, Color8(255, 255, 200, 60))
		# Radiating sparkle glints
		var num_rays = 8
		for k in range(num_rays):
			var a = k * (TAU / float(num_rays))
			var r_end = c + Vector2(cos(a), sin(a)) * 62.0
			aura.draw_line(c, r_end, Color8(255, 235, 100, 80), 2.0)
	)
	coin_box.add_child(aura)
	
	var coin_img = TextureRect.new()
	coin_img.texture = preload("res://jeton_icon.svg")
	coin_img.custom_minimum_size = Vector2(96, 96)
	coin_img.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	coin_img.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	coin_img.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	coin_img.pivot_offset = Vector2(48, 48)
	coin_box.add_child(coin_img)
	
	# Gentle living coin pulse
	var c_tw = overlay.create_tween().set_loops().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	c_tw.bind_node(coin_img)
	c_tw.tween_property(coin_img, "scale", Vector2(1.06, 1.06), 1.2)
	c_tw.tween_property(coin_img, "scale", Vector2(0.96, 0.96), 1.2)
	
	var amt_lbl = Label.new()
	amt_lbl.text = amount_txt
	amt_lbl.add_theme_font_override("font", custom_font)
	amt_lbl.add_theme_font_size_override("font_size", 58)
	amt_lbl.add_theme_color_override("font_color", Color8(255, 225, 40))
	amt_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 220))
	amt_lbl.add_theme_constant_override("shadow_offset_y", 4)
	_apply_text_outline(amt_lbl, 5, Color8(0, 0, 0, 240))
	amt_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(amt_lbl)
	
	if sub_txt != "":
		var sub_panel = PanelContainer.new()
		var sp_style = StyleBoxFlat.new()
		sp_style.bg_color = active_theme.bg_bottom.darkened(0.4)
		sp_style.corner_radius_top_left = 14; sp_style.corner_radius_top_right = 14
		sp_style.corner_radius_bottom_left = 14; sp_style.corner_radius_bottom_right = 14
		sp_style.border_width_left = 1; sp_style.border_width_right = 1
		sp_style.border_width_top = 1; sp_style.border_width_bottom = 1
		sp_style.border_color = Color8(255, 215, 0, 100)
		sp_style.content_margin_left = 16; sp_style.content_margin_right = 16
		sp_style.content_margin_top = 6; sp_style.content_margin_bottom = 6
		sub_panel.add_theme_stylebox_override("panel", sp_style)
		sub_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		vbox.add_child(sub_panel)
		
		var s_lbl = Label.new()
		s_lbl.text = sub_txt
		s_lbl.add_theme_font_override("font", custom_font)
		s_lbl.add_theme_font_size_override("font_size", 24)
		s_lbl.add_theme_color_override("font_color", Color.WHITE)
		s_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		sub_panel.add_child(s_lbl)
		
	var ok_btn = Button.new()
	var ok_txt = "HARİKA!"
	if Global.current_lang == "ENG": ok_txt = "AWESOME!"
	elif Global.current_lang == "ESP": ok_txt = "¡GENIAL!"
	elif Global.current_lang == "POR": ok_txt = "ÓTIMO!"
	elif Global.current_lang == "ITA": ok_txt = "FANTASTICO!"
	elif Global.current_lang == "RUS": ok_txt = "ОТЛИЧНО!"
	elif Global.current_lang == "UZB": ok_txt = "AJOYIB!"
	elif Global.current_lang == "DEU": ok_txt = "SUPER!"
	elif Global.current_lang == "FRA": ok_txt = "GÉNIAL !"
	ok_btn.text = ok_txt
	ok_btn.add_theme_font_override("font", custom_font)
	ok_btn.add_theme_font_size_override("font_size", 30)
	ok_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(ok_btn, 3, Color8(0, 0, 0, 235))
	apply_3d_style_to_button(ok_btn, Color8(40, 155, 75), Color8(20, 90, 40), 16, 4.5, 36, 12)
	ok_btn.custom_minimum_size = Vector2(230, 62)
	ok_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	ok_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(c_tw):
			c_tw.kill()
		if is_instance_valid(pop_tw):
			pop_tw.kill()
		overlay.queue_free()
	)
	overlay.tree_exiting.connect(func():
		if is_instance_valid(c_tw):
			c_tw.kill()
		if is_instance_valid(pop_tw):
			pop_tw.kill()
	)
	vbox.add_child(ok_btn)

func _on_rewarded_video_earned(_ad_info = null, _reward_data = null):
	is_rewarded_loading = false
	# Guard against duplicate AdMob reward signals or unrequested invocations
	if active_reward_purpose == "none" or reward_session_token == reward_earned_for_session:
		return
	reward_earned_for_session = reward_session_token
	var purpose = active_reward_purpose
	active_reward_purpose = "none"

	if purpose == "wheel":
		Global.mark_rewarded_ad_completed(false)
		Global.track_ad_event("rewarded", "earned", "lucky_wheel")
		if wheel_on_reward_callback.is_valid():
			var cb = wheel_on_reward_callback
			wheel_on_reward_callback = Callable()
			cb.call()
		else:
			Global.lucky_wheel_pending_ad_spins = 1
			Global.lucky_wheel_ad_spins_used += 1
			Global.save_progression()
			if current_wheel_status_callback.is_valid():
				current_wheel_status_callback.call()
		_request_rewarded_ad()
		return

	if purpose != "general":
		return
	
	var earned_amt = Global.rewarded_coin_amount
	Global.ad_credits += earned_amt
	Global.mark_rewarded_ad_completed(true)
	Global.track_ad_event("rewarded", "earned", "shop_watch")
	Global.save_progression()
	_refresh_shop_tab()
	_update_start_button_display()
	
	var title_txt = "TEBRİKLER!"
	var bal_prefix = "Güncel Bakiye: "
	if Global.current_lang == "ENG":
		title_txt = "CONGRATULATIONS!"
		bal_prefix = "Current Balance: "
	elif Global.current_lang == "ESP":
		title_txt = "¡FELICITACIONES!"
		bal_prefix = "Saldo Actual: "
	elif Global.current_lang == "POR":
		title_txt = "PARABÉNS!"
		bal_prefix = "Saldo Atual: "
	elif Global.current_lang == "ITA":
		title_txt = "CONGRATULAZIONI!"
		bal_prefix = "Saldo Attuale: "
	elif Global.current_lang == "RUS":
		title_txt = "ПОЗДРАВЛЯЕМ!"
		bal_prefix = "Текущий баланс: "
	elif Global.current_lang == "UZB":
		title_txt = "TABRIKLAYMIZ!"
		bal_prefix = "Joriy balans: "
	elif Global.current_lang == "DEU":
		title_txt = "GLÜCKWUNSCH!"
		bal_prefix = "Aktuelles Guthaben: "
	elif Global.current_lang == "FRA":
		title_txt = "FÉLICITATIONS !"
		bal_prefix = "Solde actuel : "
		
	var curr_name = LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
	_show_prize_dialog(title_txt, "+" + str(earned_amt) + " " + curr_name, bal_prefix + str(Global.ad_credits) + " " + curr_name)
	_request_rewarded_ad()

func _setup_admob():
	if not Global.is_ads_enabled():
		return
	var admob_node = Global.get_admob()
	if not admob_node: return
	
	var is_inited = admob_node.get("is_initialization_completed") == true
	if not is_inited:
		if not admob_node.is_connected("initialization_completed", Callable(self, "_on_admob_initialized")):
			admob_node.connect("initialization_completed", Callable(self, "_on_admob_initialized"), CONNECT_ONE_SHOT)
		return

	_connect_admob_signals(admob_node)
	_request_rewarded_ad()
	Global.maybe_preload_interstitial_if_due()
	
	if Global.is_banner_ads_enabled():
		_ensure_menu_top_banner()

func _on_admob_initialized(_status = null):
	if not Global.is_ads_enabled():
		return
	var admob_node = Global.admob_instance if (Global.admob_instance and is_instance_valid(Global.admob_instance)) else Global.get_node_or_null("Admob")
	if admob_node:
		_connect_admob_signals(admob_node)
		_request_rewarded_ad()
		Global.maybe_preload_interstitial_if_due()
		if Global.is_banner_ads_enabled():
			_ensure_menu_top_banner()
	_update_shop_notification()

func _on_ad_config_updated(_ads_active: bool, _promo_active: bool):
	if not is_inside_tree():
		return
	if Global.is_ads_enabled():
		_setup_admob()
		if not Global.is_banner_ads_enabled():
			Global.remove_all_banners()
			menu_banner_ad_id = ""
			is_banner_loading = false
			_ensure_menu_top_banner()
	else:
		Global.remove_all_banners()
		menu_banner_ad_id = ""
		is_banner_loading = false
		is_rewarded_loading = false
		_ensure_menu_top_banner()
	_update_start_button_display()
	_update_shop_notification()
	if current_tab == 2:
		_refresh_shop_tab()
	elif current_shop_reward_btn_refresh.is_valid():
		current_shop_reward_btn_refresh.call()

func _on_network_restored():
	if not is_inside_tree():
		return
	menu_banner_retry_count = 0
	rewarded_retry_count = 0
	is_banner_loading = false
	is_rewarded_loading = false
	if Global.is_ads_enabled():
		_setup_admob()
		if Global.is_banner_ads_enabled():
			_ensure_menu_top_banner()
		if Global.is_rewarded_ads_enabled():
			_request_rewarded_ad()
	_update_start_button_display()
	_update_shop_notification()
	if current_tab == 2:
		_refresh_shop_tab()
	elif current_shop_reward_btn_refresh.is_valid():
		current_shop_reward_btn_refresh.call()
	if current_shop_reward_btn_refresh.is_valid():
		current_shop_reward_btn_refresh.call()
	if current_wheel_status_callback.is_valid():
		current_wheel_status_callback.call()
	if current_tab == 2:
		call_deferred("_refresh_shop_tab")

func _connect_admob_signals(admob_node: Node):
	if not admob_node: return
	if not admob_node.is_connected("rewarded_ad_loaded", Callable(self, "_on_rewarded_ad_loaded")):
		admob_node.connect("rewarded_ad_loaded", Callable(self, "_on_rewarded_ad_loaded"))
	if not admob_node.is_connected("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_rewarded_dismissed")):
		admob_node.connect("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_rewarded_dismissed"))
	if not admob_node.is_connected("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_rewarded_failed_to_show")):
		admob_node.connect("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_rewarded_failed_to_show"))
	if not admob_node.is_connected("rewarded_ad_failed_to_load", Callable(self, "_on_rewarded_failed_to_load")):
		admob_node.connect("rewarded_ad_failed_to_load", Callable(self, "_on_rewarded_failed_to_load"))
	if not admob_node.is_connected("rewarded_ad_user_earned_reward", Callable(self, "_on_rewarded_video_earned")):
		admob_node.connect("rewarded_ad_user_earned_reward", Callable(self, "_on_rewarded_video_earned"))
	if not admob_node.is_connected("banner_ad_loaded", Callable(self, "_on_banner_loaded")):
		admob_node.connect("banner_ad_loaded", Callable(self, "_on_banner_loaded"))
	if not admob_node.is_connected("banner_ad_failed_to_load", Callable(self, "_on_banner_failed_to_load")):
		admob_node.connect("banner_ad_failed_to_load", Callable(self, "_on_banner_failed_to_load"))

func _on_remote_cosmetics_updated():
	if current_tab == 2:
		call_deferred("_refresh_shop_tab")
	if is_instance_valid(settings_overlay) and settings_overlay.visible:
		settings_overlay.queue_free()
		call_deferred("setup_settings_overlay")
	if is_instance_valid(home_preview):
		home_preview.queue_redraw()
	if is_instance_valid(away_preview):
		away_preview.queue_redraw()

func _on_remote_games_updated():
	if is_instance_valid(our_games_overlay):
		call_deferred("_open_our_games")

func _on_remote_asset_downloaded(asset_key: String):
	if asset_key.begins_with("hats/") or asset_key.begins_with("crests/"):
		if current_tab == 2:
			call_deferred("_refresh_shop_tab")
		if is_instance_valid(home_preview):
			home_preview.queue_redraw()
		if is_instance_valid(away_preview):
			away_preview.queue_redraw()
	elif asset_key.begins_with("games/") and is_instance_valid(our_games_overlay):
		call_deferred("_open_our_games")

func _open_our_games():
	if is_instance_valid(our_games_overlay):
		our_games_overlay.queue_free()
		our_games_overlay = null

	Global.fetch_remote_games(false)
	var lang_dict = LANG.get(Global.current_lang, LANG["ENG"])
	var body_font = preload("res://Teko-SemiBold.ttf")
	var vp = get_viewport_rect().size
	var modal_w = clamp(vp.x * 0.92, 360.0, 560.0)
	var modal_h = clamp(vp.y * 0.72, 430.0, 720.0)

	our_games_overlay = Control.new()
	our_games_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	our_games_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	our_games_overlay.z_index = 120
	add_child(our_games_overlay)

	var dim = ColorRect.new()
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.color = Color(0, 0, 0, 0.72)
	dim.mouse_filter = Control.MOUSE_FILTER_STOP
	dim.gui_input.connect(func(ev):
		if ev is InputEventMouseButton and ev.pressed:
			Global.play_click()
			if is_instance_valid(our_games_overlay):
				our_games_overlay.queue_free()
				our_games_overlay = null
	)
	our_games_overlay.add_child(dim)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	our_games_overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(modal_w, modal_h)
	panel.mouse_filter = Control.MOUSE_FILTER_STOP
	var ps = StyleBoxFlat.new()
	var bg_col = active_theme.bg_bottom.darkened(0.24)
	ps.bg_color = Color(bg_col.r, bg_col.g, bg_col.b, 0.98)
	ps.corner_radius_top_left = 24; ps.corner_radius_top_right = 24
	ps.corner_radius_bottom_left = 24; ps.corner_radius_bottom_right = 24
	ps.border_width_left = 2; ps.border_width_right = 2
	ps.border_width_top = 2; ps.border_width_bottom = 4
	ps.border_color = active_theme.accent
	ps.shadow_color = Color8(0, 0, 0, 200)
	ps.shadow_size = 28
	ps.content_margin_left = 20; ps.content_margin_right = 20
	ps.content_margin_top = 18; ps.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", ps)
	center.add_child(panel)

	var root_vb = VBoxContainer.new()
	root_vb.add_theme_constant_override("separation", 14)
	panel.add_child(root_vb)

	# --- HEADER ---
	var header_hb = HBoxContainer.new()
	header_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	header_hb.add_theme_constant_override("separation", 12)
	root_vb.add_child(header_hb)

	var hdr_badge = PanelContainer.new()
	hdr_badge.custom_minimum_size = Vector2(48, 48)
	var hbs = StyleBoxFlat.new()
	hbs.bg_color = active_theme.accent.darkened(0.18)
	hbs.corner_radius_top_left = 14; hbs.corner_radius_top_right = 14
	hbs.corner_radius_bottom_left = 14; hbs.corner_radius_bottom_right = 14
	hbs.border_width_bottom = 3
	hbs.border_color = active_theme.accent.darkened(0.45)
	hbs.content_margin_left = 10; hbs.content_margin_right = 10
	hbs.content_margin_top = 10; hbs.content_margin_bottom = 10
	hdr_badge.add_theme_stylebox_override("panel", hbs)
	var hdr_icon = TextureRect.new()
	if ResourceLoader.exists("res://our_games_icon.svg"):
		hdr_icon.texture = load("res://our_games_icon.svg")
	hdr_icon.custom_minimum_size = Vector2(28, 28)
	hdr_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hdr_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr_badge.add_child(hdr_icon)
	header_hb.add_child(hdr_badge)

	var title_vb = VBoxContainer.new()
	title_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	title_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	title_vb.add_theme_constant_override("separation", -2)
	header_hb.add_child(title_vb)

	var title_lbl = Label.new()
	title_lbl.text = lang_dict.get("OUR_GAMES_TITLE", "OUR GAMES")
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 32)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(title_lbl, 2, Color8(0, 0, 0, 220))
	title_vb.add_child(title_lbl)

	var sub_lbl = Label.new()
	sub_lbl.text = lang_dict.get("OUR_GAMES_SUBTITLE", "EB Stüdyo game catalog")
	sub_lbl.add_theme_font_override("font", body_font)
	sub_lbl.add_theme_font_size_override("font_size", 18)
	sub_lbl.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96, 0.85))
	sub_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	title_vb.add_child(sub_lbl)

	var close_btn = Button.new()
	close_btn.text = "✕"
	close_btn.custom_minimum_size = Vector2(48, 48)
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	apply_3d_style_to_button(close_btn, active_theme.bg_bottom.darkened(0.36), active_theme.bg_bottom.darkened(0.54), 14, 3.0, 6, 4)
	close_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(our_games_overlay):
			our_games_overlay.queue_free()
			our_games_overlay = null
	)
	header_hb.add_child(close_btn)

	var top_div = ColorRect.new()
	top_div.custom_minimum_size = Vector2(0, 2)
	top_div.color = Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.35)
	root_vb.add_child(top_div)

	# --- SCROLLABLE GAMES CATALOG ---
	var scroll = ScrollContainer.new()
	scroll.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	root_vb.add_child(scroll)

	var list_vb = VBoxContainer.new()
	list_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	list_vb.add_theme_constant_override("separation", 14)
	scroll.add_child(list_vb)

	var raw_catalog: Array = Global.remote_games_catalog if Global.remote_games_catalog.size() > 0 else Global._default_games_catalog()
	var game_entries: Array = []
	var studio_portal_url: String = Global.remote_studio_url if Global.remote_studio_url != "" else "https://www.ebstudyo.com/"
	for item in raw_catalog:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		if str(item.get("id", "")) == "eb_studyo_portal":
			var p_web = str(item.get("web_url", "")).strip_edges()
			if p_web.begins_with("https://"):
				studio_portal_url = p_web
			continue
		game_entries.append(item)

	var gp_icon_tex: Texture2D = load("res://google_play_logo.svg") if ResourceLoader.exists("res://google_play_logo.svg") else null
	var web_icon_tex: Texture2D = load("res://web_portal_icon.svg") if ResourceLoader.exists("res://web_portal_icon.svg") else null
	var soon_icon_tex: Texture2D = load("res://hourglass_icon.svg") if ResourceLoader.exists("res://hourglass_icon.svg") else null

	for g in game_entries:
		var g_id = str(g.get("id", "game"))
		var g_pkg = str(g.get("package_name", "")).strip_edges()
		var is_current_game = (g_id == "bol_gol_futbol" or g_pkg == "com.ebstudyo.bolgol")
		var g_title = Global.get_localized_catalog_text(g, "title", g_id.capitalize())
		if g_id == "dashdog":
			g_title = "DashDog"
		elif is_current_game:
			g_title = "Bol Gol Futbol"
		var g_sub = Global.get_localized_catalog_text(g, "subtitle", "")
		var g_badge = Global.get_localized_catalog_text(g, "badge", "")
		var g_status = str(g.get("status", "live"))
		var g_store = str(g.get("store_url", "")).strip_edges()
		var g_web = str(g.get("web_url", "")).strip_edges()
		var g_accent = active_theme.accent if is_current_game else Color(str(g.get("accent_color", "#10B981")))

		var card = PanelContainer.new()
		card.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var cs = StyleBoxFlat.new()
		cs.bg_color = active_theme.bg_bottom.darkened(0.32)
		cs.corner_radius_top_left = 18; cs.corner_radius_top_right = 18
		cs.corner_radius_bottom_left = 18; cs.corner_radius_bottom_right = 18
		cs.border_width_left = 2; cs.border_width_right = 2
		cs.border_width_top = 2; cs.border_width_bottom = 4
		cs.border_color = g_accent.darkened(0.12)
		cs.content_margin_left = 16; cs.content_margin_right = 16
		cs.content_margin_top = 14; cs.content_margin_bottom = 14
		card.add_theme_stylebox_override("panel", cs)
		list_vb.add_child(card)

		var card_vb = VBoxContainer.new()
		card_vb.add_theme_constant_override("separation", 12)
		card.add_child(card_vb)

		var top_hb = HBoxContainer.new()
		top_hb.add_theme_constant_override("separation", 14)
		card_vb.add_child(top_hb)

		# Rounded App Icon Frame
		var icon_frame = PanelContainer.new()
		icon_frame.custom_minimum_size = Vector2(76, 76)
		icon_frame.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
		var ifs = StyleBoxFlat.new()
		ifs.bg_color = active_theme.bg_bottom.darkened(0.46)
		ifs.corner_radius_top_left = 16; ifs.corner_radius_top_right = 16
		ifs.corner_radius_bottom_left = 16; ifs.corner_radius_bottom_right = 16
		ifs.border_width_left = 2; ifs.border_width_right = 2
		ifs.border_width_top = 2; ifs.border_width_bottom = 2
		ifs.border_color = g_accent
		ifs.content_margin_left = 4; ifs.content_margin_right = 4
		ifs.content_margin_top = 4; ifs.content_margin_bottom = 4
		icon_frame.add_theme_stylebox_override("panel", ifs)
		top_hb.add_child(icon_frame)

		var icon_rect = TextureRect.new()
		icon_rect.custom_minimum_size = Vector2(68, 68)
		icon_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		icon_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var icon_tex: Texture2D = null
		if is_current_game and ResourceLoader.exists("res://icon.png"):
			icon_tex = load("res://icon.png")
		elif g_id == "dashdog" and ResourceLoader.exists("res://dashdog_icon.png"):
			icon_tex = load("res://dashdog_icon.png")
		else:
			var i_url = str(g.get("icon_url", "")).strip_edges()
			if i_url.begins_with("https://"):
				icon_tex = Global.get_remote_image_texture("games", g_id, i_url)
			if icon_tex == null:
				var i_res = str(g.get("icon_res", ""))
				if i_res != "" and ResourceLoader.exists(i_res):
					var loaded = load(i_res)
					if loaded is Texture2D:
						icon_tex = loaded
			if icon_tex == null and ResourceLoader.exists("res://our_games_icon.svg"):
				icon_tex = load("res://our_games_icon.svg")
		if icon_tex:
			icon_rect.texture = icon_tex
		icon_frame.add_child(icon_rect)

		var info_vb = VBoxContainer.new()
		info_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		info_vb.add_theme_constant_override("separation", 4)
		top_hb.add_child(info_vb)

		var name_hb = HBoxContainer.new()
		name_hb.add_theme_constant_override("separation", 8)
		info_vb.add_child(name_hb)

		var name_lbl = Label.new()
		name_lbl.text = g_title
		name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_lbl.add_theme_font_override("font", custom_font)
		name_lbl.add_theme_font_size_override("font_size", 28)
		name_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(name_lbl, 2, Color8(0, 0, 0, 220))
		name_hb.add_child(name_lbl)

		if g_badge != "":
			var badge_panel = PanelContainer.new()
			badge_panel.size_flags_vertical = Control.SIZE_SHRINK_CENTER
			var bs = StyleBoxFlat.new()
			bs.bg_color = g_accent.darkened(0.32)
			bs.corner_radius_top_left = 8; bs.corner_radius_top_right = 8
			bs.corner_radius_bottom_left = 8; bs.corner_radius_bottom_right = 8
			bs.border_width_left = 1; bs.border_width_right = 1
			bs.border_width_top = 1; bs.border_width_bottom = 1
			bs.border_color = g_accent.lightened(0.12)
			bs.content_margin_left = 9; bs.content_margin_right = 9
			bs.content_margin_top = 2; bs.content_margin_bottom = 2
			badge_panel.add_theme_stylebox_override("panel", bs)
			var blbl = Label.new()
			blbl.text = g_badge
			blbl.add_theme_font_override("font", body_font)
			blbl.add_theme_font_size_override("font_size", 16)
			blbl.add_theme_color_override("font_color", Color.WHITE)
			badge_panel.add_child(blbl)
			name_hb.add_child(badge_panel)

		var desc_lbl = Label.new()
		desc_lbl.text = g_sub
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		desc_lbl.add_theme_font_override("font", body_font)
		desc_lbl.add_theme_font_size_override("font_size", 19)
		desc_lbl.add_theme_color_override("font_color", Color(0.87, 0.92, 0.97, 0.92))
		info_vb.add_child(desc_lbl)

		# Action Buttons Row (48-52px height, crisp vector icons, zero raw arrows)
		var btn_hb = HBoxContainer.new()
		btn_hb.add_theme_constant_override("separation", 10)
		card_vb.add_child(btn_hb)

		if g_status == "coming_soon":
			var soon_btn = Button.new()
			soon_btn.text = " " + lang_dict.get("OUR_GAMES_COMING_SOON", "COMING SOON")
			if soon_icon_tex:
				soon_btn.icon = soon_icon_tex
				soon_btn.expand_icon = true
				soon_btn.add_theme_constant_override("icon_max_width", 20)
			soon_btn.disabled = true
			soon_btn.custom_minimum_size = Vector2(180, 50)
			soon_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
			soon_btn.add_theme_font_override("font", custom_font)
			soon_btn.add_theme_font_size_override("font_size", 22)
			apply_3d_style_to_button(soon_btn, active_theme.bg_bottom.darkened(0.42), active_theme.bg_bottom.darkened(0.52), 14, 2.0, 12, 4)
			btn_hb.add_child(soon_btn)
		else:
			if g_store.begins_with("https://"):
				var gp_btn = Button.new()
				gp_btn.text = " " + (lang_dict.get("OUR_GAMES_RATE", "RATE APP") if is_current_game else lang_dict.get("OUR_GAMES_PLAY_STORE", "GOOGLE PLAY"))
				if gp_icon_tex:
					gp_btn.icon = gp_icon_tex
					gp_btn.expand_icon = true
					gp_btn.add_theme_constant_override("icon_max_width", 22)
					gp_btn.add_theme_constant_override("h_separation", 8)
				gp_btn.custom_minimum_size = Vector2(150, 52)
				gp_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				gp_btn.add_theme_font_override("font", custom_font)
				gp_btn.add_theme_font_size_override("font_size", 22)
				gp_btn.add_theme_color_override("font_color", Color.WHITE)
				_apply_text_outline(gp_btn, 2, Color8(0, 0, 0, 220))
				apply_3d_style_to_button(gp_btn, g_accent.darkened(0.08), g_accent.darkened(0.38), 14, 3.0, 14, 6)
				gp_btn.pressed.connect(func():
					Global.play_click()
					OS.shell_open(g_store)
				)
				btn_hb.add_child(gp_btn)
			if g_web.begins_with("https://"):
				var web_btn = Button.new()
				web_btn.text = " " + lang_dict.get("OUR_GAMES_OPEN_WEB", "WEBSITE")
				if web_icon_tex:
					web_btn.icon = web_icon_tex
					web_btn.expand_icon = true
					web_btn.add_theme_constant_override("icon_max_width", 20)
					web_btn.add_theme_constant_override("h_separation", 8)
				web_btn.custom_minimum_size = Vector2(140, 52)
				web_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
				web_btn.add_theme_font_override("font", custom_font)
				web_btn.add_theme_font_size_override("font_size", 22)
				web_btn.add_theme_color_override("font_color", Color.WHITE)
				_apply_text_outline(web_btn, 2, Color8(0, 0, 0, 220))
				apply_3d_style_to_button(web_btn, active_theme.bg_top.lightened(0.10), active_theme.bg_bottom.darkened(0.30), 14, 3.0, 14, 6)
				web_btn.pressed.connect(func():
					Global.play_click()
					OS.shell_open(g_web)
				)
				btn_hb.add_child(web_btn)

	if game_entries.size() <= 1:
		var more_lbl = Label.new()
		more_lbl.text = lang_dict.get("OUR_GAMES_MORE_SOON", "More EB Stüdyo games will appear here soon.")
		more_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		more_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		more_lbl.add_theme_font_override("font", body_font)
		more_lbl.add_theme_font_size_override("font_size", 18)
		more_lbl.add_theme_color_override("font_color", Color(0.80, 0.87, 0.95, 0.72))
		list_vb.add_child(more_lbl)

	var bottom_scroll_pad = Control.new()
	bottom_scroll_pad.custom_minimum_size = Vector2(0, 72)
	bottom_scroll_pad.mouse_filter = Control.MOUSE_FILTER_IGNORE
	list_vb.add_child(bottom_scroll_pad)

	# --- STUDIO PORTAL FOOTER BAR (ebstudyo.com) ---
	var foot_div = ColorRect.new()
	foot_div.custom_minimum_size = Vector2(0, 2)
	foot_div.color = Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.30)
	root_vb.add_child(foot_div)

	var studio_bar = PanelContainer.new()
	studio_bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	var sbs = StyleBoxFlat.new()
	sbs.bg_color = active_theme.bg_bottom.darkened(0.38)
	sbs.corner_radius_top_left = 16; sbs.corner_radius_top_right = 16
	sbs.corner_radius_bottom_left = 16; sbs.corner_radius_bottom_right = 16
	sbs.border_width_left = 1; sbs.border_width_right = 1
	sbs.border_width_top = 1; sbs.border_width_bottom = 2
	sbs.border_color = Color(active_theme.accent.r, active_theme.accent.g, active_theme.accent.b, 0.50)
	sbs.content_margin_left = 14; sbs.content_margin_right = 14
	sbs.content_margin_top = 10; sbs.content_margin_bottom = 10
	studio_bar.add_theme_stylebox_override("panel", sbs)
	root_vb.add_child(studio_bar)

	var st_hb = HBoxContainer.new()
	st_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	st_hb.add_theme_constant_override("separation", 12)
	studio_bar.add_child(st_hb)

	var st_logo = TextureRect.new()
	if ResourceLoader.exists("res://eb studio 2.png"):
		st_logo.texture = load("res://eb studio 2.png")
	st_logo.custom_minimum_size = Vector2(40, 40)
	st_logo.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	st_logo.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	st_hb.add_child(st_logo)

	var st_vb = VBoxContainer.new()
	st_vb.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	st_vb.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	st_vb.add_theme_constant_override("separation", -3)
	st_hb.add_child(st_vb)

	var st_title = Label.new()
	st_title.text = "EB Stüdyo"
	st_title.add_theme_font_override("font", custom_font)
	st_title.add_theme_font_size_override("font_size", 24)
	st_title.add_theme_color_override("font_color", Color.WHITE)
	st_vb.add_child(st_title)

	var st_url = Label.new()
	st_url.text = "ebstudyo.com"
	st_url.add_theme_font_override("font", body_font)
	st_url.add_theme_font_size_override("font_size", 17)
	st_url.add_theme_color_override("font_color", active_theme.accent.lightened(0.25))
	st_vb.add_child(st_url)

	var st_btn = Button.new()
	st_btn.text = " " + lang_dict.get("OUR_GAMES_STUDIO_BTN", "VISIT")
	if web_icon_tex:
		st_btn.icon = web_icon_tex
		st_btn.expand_icon = true
		st_btn.add_theme_constant_override("icon_max_width", 18)
		st_btn.add_theme_constant_override("h_separation", 6)
	st_btn.custom_minimum_size = Vector2(132, 48)
	st_btn.add_theme_font_override("font", custom_font)
	st_btn.add_theme_font_size_override("font_size", 21)
	st_btn.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(st_btn, 2, Color8(0, 0, 0, 220))
	apply_3d_style_to_button(st_btn, active_theme.accent.darkened(0.10), active_theme.accent.darkened(0.38), 12, 3.0, 12, 6)
	st_btn.pressed.connect(func():
		Global.play_click()
		OS.shell_open(studio_portal_url)
	)
	st_hb.add_child(st_btn)

	# Smooth modal entrance
	panel.modulate.a = 0.0
	var tw = create_tween()
	tw.tween_property(panel, "modulate:a", 1.0, 0.16).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)

func _exit_tree():
	if Global.update_available_detected.is_connected(_on_update_available_detected):
		Global.update_available_detected.disconnect(_on_update_available_detected)
	if Global.remote_cosmetics_updated.is_connected(_on_remote_cosmetics_updated):
		Global.remote_cosmetics_updated.disconnect(_on_remote_cosmetics_updated)
	if Global.remote_games_updated.is_connected(_on_remote_games_updated):
		Global.remote_games_updated.disconnect(_on_remote_games_updated)
	if Global.remote_asset_downloaded.is_connected(_on_remote_asset_downloaded):
		Global.remote_asset_downloaded.disconnect(_on_remote_asset_downloaded)
	if Global.ad_config_updated.is_connected(_on_ad_config_updated):
		Global.ad_config_updated.disconnect(_on_ad_config_updated)
	if Global.network_restored.is_connected(_on_network_restored):
		Global.network_restored.disconnect(_on_network_restored)
	var admob_node = Global.admob_instance if (Global.admob_instance and is_instance_valid(Global.admob_instance)) else Global.get_node_or_null("Admob")
	if admob_node:
		if admob_node.is_connected("banner_ad_loaded", Callable(self, "_on_banner_loaded")):
			admob_node.disconnect("banner_ad_loaded", Callable(self, "_on_banner_loaded"))
		if admob_node.is_connected("banner_ad_failed_to_load", Callable(self, "_on_banner_failed_to_load")):
			admob_node.disconnect("banner_ad_failed_to_load", Callable(self, "_on_banner_failed_to_load"))
		if admob_node.is_connected("rewarded_ad_loaded", Callable(self, "_on_rewarded_ad_loaded")):
			admob_node.disconnect("rewarded_ad_loaded", Callable(self, "_on_rewarded_ad_loaded"))
		if admob_node.is_connected("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_rewarded_dismissed")):
			admob_node.disconnect("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_rewarded_dismissed"))
		if admob_node.is_connected("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_rewarded_failed_to_show")):
			admob_node.disconnect("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_rewarded_failed_to_show"))
		if admob_node.is_connected("rewarded_ad_failed_to_load", Callable(self, "_on_rewarded_failed_to_load")):
			admob_node.disconnect("rewarded_ad_failed_to_load", Callable(self, "_on_rewarded_failed_to_load"))
		if admob_node.is_connected("rewarded_ad_user_earned_reward", Callable(self, "_on_rewarded_video_earned")):
			admob_node.disconnect("rewarded_ad_user_earned_reward", Callable(self, "_on_rewarded_video_earned"))

func _on_rewarded_ad_loaded(_ad_info = null, _response_info = null):
	is_rewarded_loading = false
	rewarded_retry_count = 0
	print("[AdMob] Rewarded ad loaded and ready.")

func _on_rewarded_dismissed(_ad_info = null):
	is_rewarded_loading = false
	var dismissed_token = reward_session_token
	# Brief grace delay handles adapters where dismissed arrives right before earned_reward
	get_tree().create_timer(0.4).timeout.connect(func():
		if not is_instance_valid(self): return
		if reward_session_token == dismissed_token and reward_earned_for_session != dismissed_token:
			active_reward_purpose = "none"
			wheel_on_reward_callback = Callable()
			if current_wheel_status_callback.is_valid():
				current_wheel_status_callback.call()
	)
	_request_rewarded_ad()

func _on_rewarded_failed_to_show(_ad_info = null, _error_data = null):
	is_rewarded_loading = false
	print("[AdMob] Rewarded ad failed to show.")
	active_reward_purpose = "none"
	wheel_on_reward_callback = Callable()
	if current_wheel_status_callback.is_valid():
		current_wheel_status_callback.call()
	_request_rewarded_ad()

func _on_banner_loaded(ad_info, _response_info = null):
	is_banner_loading = false
	menu_banner_retry_count = 0
	if not is_inside_tree() or not Global.is_banner_ads_enabled():
		Global.remove_all_banners()
		menu_banner_ad_id = ""
		return
	if get_tree().current_scene != self: return
	
	var ad_id = ad_info.get_ad_id() if ad_info else ""
	var admob_node = Global.get_admob()
	
	# Guard: If banner is BOTTOM (leaked from match), reject and remove it immediately
	var is_bottom = false
	if ad_info:
		if ad_info.has_method("get_load_ad_request"):
			var lreq = ad_info.get_load_ad_request()
			if lreq and lreq.has_method("get_ad_position"):
				if lreq.get_ad_position() == LoadAdRequest.AdPosition.BOTTOM:
					is_bottom = true
		if not is_bottom and "_data" in ad_info:
			var raw_req = ad_info._data.get("load_ad_request", {})
			if raw_req is Dictionary and str(raw_req.get("ad_position", "")).to_upper() == "BOTTOM":
				is_bottom = true
				
	if is_bottom:
		print("[AdMob] Rejected lingering BOTTOM banner on Main Menu.")
		if admob_node:
			if ad_id != "" and admob_node.has_method("remove_banner_ad"):
				admob_node.remove_banner_ad(ad_id)
			elif admob_node.has_method("hide_banner_ad"):
				admob_node.hide_banner_ad(ad_id)
			Global.remove_all_banners()
		_ensure_menu_top_banner()
		return
			
	menu_banner_ad_id = ad_id
	Global.mark_network_online()
	print("[AdMob] Unified Menu Banner loaded. (ad_id: ", ad_id, ")")
	_set_house_ad_visible(false)
	
	if admob_node and admob_node.has_method("show_banner_ad"):
		if ad_id != "":
			admob_node.show_banner_ad(ad_id)
		else:
			admob_node.show_banner_ad()
	Global.track_ad_event("banner", "shown", "menu_top")

func _on_banner_failed_to_load(ad_info, error_data):
	is_banner_loading = false
	var err_code = error_data.get_code() if error_data and error_data.has_method("get_code") else -1
	var err_msg = error_data.get_message() if error_data and error_data.has_method("get_message") else ""
	print("[AdMob] Unified Menu Banner failed to load. Code: ", err_code, " Message: ", err_msg)
	if not is_inside_tree() or not Global.is_banner_ads_enabled(): return
	
	if menu_banner_retry_count >= MAX_MENU_AD_RETRIES:
		print("[AdMob] Menu banner retry cap reached (%d). Falling back to House Ad." % MAX_MENU_AD_RETRIES)
		_set_house_ad_visible(true)
		return

	menu_banner_retry_count += 1
	var delay = 30.0 * pow(2.0, menu_banner_retry_count - 1) # 30s -> 60s -> 120s
	print("[AdMob] Scheduling menu banner retry #", menu_banner_retry_count, " in ", delay, " seconds...")
	await get_tree().create_timer(delay).timeout
	if is_inside_tree() and Global.is_banner_ads_enabled() and menu_banner_ad_id == "":
		print("[AdMob] Retrying Unified Menu Banner now...")
		_ensure_menu_top_banner()

func _on_rewarded_failed_to_load(ad_info, error_data):
	is_rewarded_loading = false
	var err_code = error_data.get_code() if error_data and error_data.has_method("get_code") else -1
	var err_msg = error_data.get_message() if error_data and error_data.has_method("get_message") else ""
	print("[AdMob] Rewarded ad failed to load. Code: ", err_code, " Message: ", err_msg)
	if rewarded_retry_count >= MAX_MENU_AD_RETRIES:
		print("[AdMob] Rewarded ad retry cap reached (%d). Stopping automatic retries." % MAX_MENU_AD_RETRIES)
		return
	rewarded_retry_count += 1
	var delay = 30.0 * pow(2.0, rewarded_retry_count - 1) # 30s -> 60s -> 120s
	await get_tree().create_timer(delay).timeout
	if is_inside_tree() and Global.is_rewarded_ads_enabled():
		_request_rewarded_ad()

# ======================================================
# DAILY QUESTS MODAL
# ======================================================
func _open_daily_quests():
	Global.play_click()
	Global.check_daily_reset()
	
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.15)
	p_style.corner_radius_top_left = 22; p_style.corner_radius_top_right = 22
	p_style.corner_radius_bottom_left = 22; p_style.corner_radius_bottom_right = 22
	p_style.border_width_left = 3; p_style.border_width_right = 3
	p_style.border_width_top = 3; p_style.border_width_bottom = 5
	p_style.border_color = active_theme.accent
	p_style.shadow_color = Color8(0, 0, 0, 180)
	p_style.shadow_size = 30
	p_style.content_margin_left = 26; p_style.content_margin_right = 26
	p_style.content_margin_top = 24; p_style.content_margin_bottom = 24
	panel.add_theme_stylebox_override("panel", p_style)
	panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.94, 650), 0)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 16)
	panel.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("DAILY_QUESTS_TITLE", "GÜNLÜK GÖREVLER")
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 38)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	_apply_text_outline(title_lbl, 3, Color8(0, 0, 0, 235))
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)
	
	var date_lbl = Label.new()
	date_lbl.text = _format_daily_date_ddmmyy(Global.daily_date)
	date_lbl.add_theme_font_override("font", custom_font)
	date_lbl.add_theme_font_size_override("font_size", 20)
	date_lbl.add_theme_color_override("font_color", Color.WHITE)
	date_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(date_lbl)
	
	var scroll = ScrollContainer.new()
	scroll.custom_minimum_size = Vector2(0, 320)
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER
	vbox.add_child(scroll)
	
	var quests_vbox = VBoxContainer.new()
	quests_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	quests_vbox.add_theme_constant_override("separation", 14)
	scroll.add_child(quests_vbox)
	
	for q in Global.daily_quests:
		var q_card = PanelContainer.new()
		q_card.mouse_filter = Control.MOUSE_FILTER_PASS
		q_card.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		_connect_tap_handler(q_card, func():
			Global.play_click()
			if is_instance_valid(overlay):
				overlay.queue_free()
			_switch_tab(1)
		)
		var qc_style = StyleBoxFlat.new()
		qc_style.bg_color = active_theme.bg_top.darkened(0.12)
		qc_style.corner_radius_top_left = 14; qc_style.corner_radius_top_right = 14
		qc_style.corner_radius_bottom_left = 14; qc_style.corner_radius_bottom_right = 14
		qc_style.border_width_bottom = 3; qc_style.border_color = active_theme.bg_bottom.darkened(0.3)
		qc_style.content_margin_left = 16; qc_style.content_margin_right = 16
		qc_style.content_margin_top = 12; qc_style.content_margin_bottom = 12
		q_card.add_theme_stylebox_override("panel", qc_style)
		quests_vbox.add_child(q_card)
		
		var q_hbox = HBoxContainer.new()
		q_hbox.mouse_filter = Control.MOUSE_FILTER_PASS
		q_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
		q_hbox.add_theme_constant_override("separation", 12)
		q_card.add_child(q_hbox)
		
		var text_vbox = VBoxContainer.new()
		text_vbox.mouse_filter = Control.MOUSE_FILTER_PASS
		text_vbox.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		text_vbox.add_theme_constant_override("separation", 4)
		q_hbox.add_child(text_vbox)
		
		var desc_lbl = Label.new()
		var desc_dict = q.get("desc", {})
		desc_lbl.text = desc_dict.get(Global.current_lang, desc_dict.get("ENG", "Görev"))
		desc_lbl.add_theme_font_override("font", custom_font)
		desc_lbl.add_theme_font_size_override("font_size", 22)
		desc_lbl.add_theme_color_override("font_color", Color.WHITE)
		_apply_text_outline(desc_lbl, 2, Color8(0, 0, 0, 215))
		desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
		text_vbox.add_child(desc_lbl)
		
		var prog_lbl = Label.new()
		var p_label_str = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_PROGRESS", "İlerleme")
		var r_label_str = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_REWARD", "Ödül")
		prog_lbl.text = p_label_str + ": " + str(int(q.get("progress", 0))) + " / " + str(int(q.get("target", 1))) + "  •  " + r_label_str + ": +" + str(int(q.get("reward", 40))) + " " + LANG.get(Global.current_lang, LANG["ENG"])["CURRENCY"]
		prog_lbl.add_theme_font_override("font", custom_font)
		prog_lbl.add_theme_font_size_override("font_size", 18)
		prog_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
		_apply_text_outline(prog_lbl, 3, Color8(0, 0, 0, 230))
		text_vbox.add_child(prog_lbl)
		
		var claim_btn = Button.new()
		claim_btn.add_theme_font_override("font", custom_font)
		claim_btn.add_theme_font_size_override("font_size", 20)
		_apply_text_outline(claim_btn, 3, Color8(0, 0, 0, 230))
		claim_btn.custom_minimum_size = Vector2(130, 48)
		claim_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		
		var is_claimed = bool(q.get("claimed", false))
		var is_ready = int(q.get("progress", 0)) >= int(q.get("target", 1))
		
		if is_claimed:
			claim_btn.text = " " + LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_CLAIMED", "ALINDI")
			if ResourceLoader.exists("res://checkmark_icon.svg"):
				claim_btn.icon = TEX_CHECKMARK
				claim_btn.expand_icon = true
				claim_btn.add_theme_constant_override("icon_max_width", 18)
				claim_btn.add_theme_constant_override("h_separation", 6)
			claim_btn.disabled = true
			claim_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			apply_3d_style_to_button(claim_btn, Color8(30, 80, 40, 200), Color8(15, 50, 25), 10, 2)
			claim_btn.add_theme_color_override("font_disabled_color", Color.WHITE)
		elif is_ready:
			claim_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_CLAIM", "ÖDÜLÜ AL")
			apply_3d_style_to_button(claim_btn, active_theme.accent, active_theme.accent.darkened(0.35), 10, 3)
			claim_btn.add_theme_color_override("font_color", Color.WHITE)
			var q_id = q["id"]
			claim_btn.set_meta("custom_sfx", true)
			claim_btn.pressed.connect(func():
				var earned = Global.claim_quest_reward(q_id)
				if earned > 0:
					Global.play_reward_collect()
					var rew_fmt = LANG.get(Global.current_lang, LANG["ENG"]).get("EARNED_REWARD", "+%s %s")
					var curr_str = LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
					_show_toast(rew_fmt % [str(earned), curr_str])
					overlay.queue_free()
					_refresh_shop_tab()
					_open_daily_quests()
			)
		else:
			claim_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("QUEST_IN_PROGRESS", "Devam Ediyor")
			claim_btn.disabled = true
			claim_btn.mouse_filter = Control.MOUSE_FILTER_PASS
			apply_3d_style_to_button(claim_btn, active_theme.bg_top.lightened(0.1), active_theme.bg_bottom.darkened(0.3), 10, 2)
			claim_btn.add_theme_color_override("font_disabled_color", Color.WHITE)
			
		q_hbox.add_child(claim_btn)
	
	var close_btn = Button.new()
	close_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.custom_minimum_size = Vector2(160, 52)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(close_btn, active_theme.accent, active_theme.accent.darkened(0.35), 12, 4)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	close_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
	)
	vbox.add_child(close_btn)

# ======================================================
# LUCKY WHEEL MODAL
# ======================================================
func _open_lucky_wheel():
	Global.play_click()
	Global.check_daily_reset()
	
	var coin_tex = preload("res://jeton_icon.svg")
	
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.15)
	p_style.corner_radius_top_left = 24; p_style.corner_radius_top_right = 24
	p_style.corner_radius_bottom_left = 24; p_style.corner_radius_bottom_right = 24
	p_style.border_width_left = 3; p_style.border_width_right = 3
	p_style.border_width_top = 3; p_style.border_width_bottom = 5
	p_style.border_color = active_theme.accent
	p_style.shadow_color = Color8(0, 0, 0, 180)
	p_style.shadow_size = 30
	p_style.content_margin_left = 20; p_style.content_margin_right = 20
	p_style.content_margin_top = 18; p_style.content_margin_bottom = 18
	panel.add_theme_stylebox_override("panel", p_style)
	panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.96, 720), 0)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 10)
	panel.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LUCKY_WHEEL_TITLE", "ŞANS ÇARKI")
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 44)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)
	
	var status_lbl = Label.new()
	status_lbl.add_theme_font_override("font", custom_font)
	status_lbl.add_theme_font_size_override("font_size", 25)
	status_lbl.add_theme_color_override("font_color", active_theme.accent)
	status_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(status_lbl)
	
	var timer_lbl = Label.new()
	timer_lbl.add_theme_font_override("font", custom_font)
	timer_lbl.add_theme_font_size_override("font_size", 20)
	timer_lbl.add_theme_color_override("font_color", Color.WHITE)
	timer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(timer_lbl)
	
	# ENLARGED WHEEL CONTAINER WITH POINTER
	var wheel_box = CenterContainer.new()
	wheel_box.custom_minimum_size = Vector2(430, 430)
	vbox.add_child(wheel_box)
	
	var wheel_view = Control.new()
	wheel_view.custom_minimum_size = Vector2(410, 410)
	wheel_box.add_child(wheel_view)
	
	var cur_rotation = {"angle": 0.0}
	
	wheel_view.draw.connect(func():
		var c = wheel_view.size / 2.0
		var r = 182.0
		var num_segs = Global.WHEEL_SEGMENTS.size()
		var seg_angle = TAU / float(num_segs)
		
		# Outer Bezel Glow & Metallic Rings
		wheel_view.draw_arc(c, r + 13.0, 0, TAU, 64, Color8(255, 215, 0, 55), 10.0, true)
		wheel_view.draw_arc(c, r + 7.0, 0, TAU, 64, Color8(255, 215, 0), 6.0, true)
		wheel_view.draw_arc(c, r + 2.0, 0, TAU, 64, Color8(15, 25, 45), 4.0, true)
		
		# Embedded lights around the bezel ring
		var num_lights = 18
		for k in range(num_lights):
			var l_a = k * (TAU / float(num_lights))
			var l_pos = c + Vector2(cos(l_a), sin(l_a)) * (r + 7.0)
			var l_col = Color8(255, 255, 255, 240) if k % 2 == 0 else Color8(255, 215, 0, 240)
			wheel_view.draw_circle(l_pos, 3.5, l_col)

		# Draw wedges
		for i in range(num_segs):
			var seg_col = Global.WHEEL_SEGMENTS[i]["color"]
			var a_start = cur_rotation["angle"] + i * seg_angle
			var a_end = a_start + seg_angle
			
			var pts = PackedVector2Array([c])
			var steps = 18
			for s in range(steps + 1):
				var a = a_start + (a_end - a_start) * (float(s) / float(steps))
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			wheel_view.draw_colored_polygon(pts, seg_col)
			
			# Segment line separator (Crisp white/gold)
			wheel_view.draw_line(c, c + Vector2(cos(a_start), sin(a_start)) * r, Color8(255, 255, 255, 190), 2.0)
			
			# Draw number + coin icon for supreme visual appeal
			var mid_a = (a_start + a_end) / 2.0
			var coins_str = str(int(Global.WHEEL_SEGMENTS[i]["coins"]))
			var str_sz = custom_font.get_string_size(coins_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 28)
			var coin_sz = 24.0
			var total_w = str_sz.x + 4.0 + coin_sz
			
			var item_pos = c + Vector2(cos(mid_a), sin(mid_a)) * (r * 0.68)
			var text_pos = item_pos - Vector2(total_w / 2.0, -str_sz.y / 3.0)
			var icon_pos = item_pos + Vector2(total_w / 2.0 - coin_sz, -coin_sz / 2.0)
			
			# Shadow for text
			wheel_view.draw_string(custom_font, text_pos + Vector2(1.5, 2.0), coins_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color8(0, 0, 0, 220))
			# Text
			wheel_view.draw_string(custom_font, text_pos, coins_str, HORIZONTAL_ALIGNMENT_LEFT, -1, 28, Color.WHITE)
			
			# Coin icon shadow & texture
			if coin_tex:
				wheel_view.draw_texture_rect(coin_tex, Rect2(icon_pos + Vector2(1.5, 2.0), Vector2(coin_sz, coin_sz)), false, Color8(0, 0, 0, 180))
				wheel_view.draw_texture_rect(coin_tex, Rect2(icon_pos, Vector2(coin_sz, coin_sz)), false)
			else:
				var coin_c = icon_pos + Vector2(coin_sz, coin_sz) / 2.0
				wheel_view.draw_circle(coin_c + Vector2(1, 1), coin_sz / 2.0, Color8(0, 0, 0, 150))
				wheel_view.draw_circle(coin_c, coin_sz / 2.0, Color8(255, 215, 0))
				wheel_view.draw_arc(coin_c, coin_sz / 2.0 - 1.5, 0, TAU, 16, Color8(255, 255, 200), 1.0)
			
		# Inner Rim
		wheel_view.draw_arc(c, r, 0, TAU, 64, Color8(255, 255, 255, 140), 2.0, true)

		# Center Metallic Disc Hub
		wheel_view.draw_circle(c, 36.0, Color8(10, 18, 32, 250))
		wheel_view.draw_arc(c, 36.0, 0, TAU, 48, Color8(255, 215, 0), 4.0, true)
		wheel_view.draw_circle(c, 25.0, active_theme.accent)
		wheel_view.draw_arc(c, 25.0, 0, TAU, 36, Color8(255, 255, 255, 170), 2.0, true)
		wheel_view.draw_circle(c, 7.0, Color.WHITE)
		
		# Modern Downward Pointer at Top
		var p_top_y = c.y - r - 4.0
		var p_shadow_pts = PackedVector2Array([
			Vector2(c.x - 17, p_top_y - 17),
			Vector2(c.x + 17, p_top_y - 17),
			Vector2(c.x, p_top_y + 17)
		])
		wheel_view.draw_colored_polygon(p_shadow_pts, Color8(0, 0, 0, 120))

		var p_pts = PackedVector2Array([
			Vector2(c.x - 16, p_top_y - 19),
			Vector2(c.x + 16, p_top_y - 19),
			Vector2(c.x, p_top_y + 15)
		])
		wheel_view.draw_colored_polygon(p_pts, Color8(255, 215, 0))
		wheel_view.draw_polyline(p_pts, Color8(20, 15, 5), 2.5)
		# Pointer top pivot pin
		wheel_view.draw_circle(Vector2(c.x, p_top_y - 16), 5.5, Color.WHITE)
	)
	
	var spin_btn = Button.new()
	spin_btn.add_theme_font_override("font", custom_font)
	spin_btn.add_theme_font_size_override("font_size", 30)
	_apply_text_outline(spin_btn, 3, Color8(0, 0, 0, 235))
	spin_btn.custom_minimum_size = Vector2(380, 66)
	spin_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	vbox.add_child(spin_btn)
	
	var spin_state = {"is_spinning": false}
	var close_btn = Button.new()
	
	var update_wheel_status = func():
		if spin_state["is_spinning"]:
			spin_btn.disabled = true
			close_btn.disabled = true
			return
		close_btn.disabled = false
		
		var free_avail = (Global.lucky_wheel_free_spins_used < 1)
		var pending_ad = (Global.lucky_wheel_pending_ad_spins > 0)
		var ad_avail = (Global.lucky_wheel_ad_spins_used < 3)
		
		var now_dict = Time.get_datetime_dict_from_system()
		var cur_secs = now_dict["hour"] * 3600 + now_dict["minute"] * 60 + now_dict["second"]
		var secs_left = 86400 - cur_secs
		var h = int(secs_left / 3600)
		var m = int((secs_left % 3600) / 60)
		var s = int(secs_left % 60)
		var time_str = "%02d:%02d:%02d" % [h, m, s]
		
		var next_spin_prefix = "Sonraki Ücretsiz Çevirme: "
		if Global.current_lang == "ENG": next_spin_prefix = "Next Free Spin in: "
		elif Global.current_lang == "ESP": next_spin_prefix = "Próximo giro gratis en: "
		elif Global.current_lang == "POR": next_spin_prefix = "Próxima rodada grátis em: "
		elif Global.current_lang == "ITA": next_spin_prefix = "Prossimo giro gratis tra: "
		elif Global.current_lang == "RUS": next_spin_prefix = "Следующий спин через: "
		elif Global.current_lang == "UZB": next_spin_prefix = "Keyingi bepul aylantirish: "
		elif Global.current_lang == "DEU": next_spin_prefix = "Nächster Gratis-Dreh in: "
		elif Global.current_lang == "FRA": next_spin_prefix = "Prochain tour gratuit dans : "

		if free_avail:
			var ready_txt = "Ücretsiz çevirme hakkınız hazır!"
			if Global.current_lang == "ENG": ready_txt = "Free spin is available!"
			elif Global.current_lang == "ESP": ready_txt = "¡Giro gratis disponible!"
			elif Global.current_lang == "POR": ready_txt = "Rodada grátis disponível!"
			elif Global.current_lang == "ITA": ready_txt = "Giro gratis disponibile!"
			elif Global.current_lang == "RUS": ready_txt = "Бесплатный спин доступен!"
			elif Global.current_lang == "UZB": ready_txt = "Bepul aylantirish tayyor!"
			elif Global.current_lang == "DEU": ready_txt = "Gratis-Dreh verfügbar!"
			elif Global.current_lang == "FRA": ready_txt = "Tour gratuit disponible !"
			status_lbl.text = ready_txt
			status_lbl.add_theme_color_override("font_color", Color8(100, 255, 120))
			timer_lbl.text = ready_txt
			timer_lbl.add_theme_color_override("font_color", Color8(120, 255, 140))
			
			spin_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LUCKY_WHEEL_FREE", "ÜCRETSİZ ÇEVİR")
			spin_btn.disabled = false
			apply_3d_style_to_button(spin_btn, Color8(40, 155, 75), Color8(20, 90, 40), 16, 4.5, 30, 10)
			spin_btn.add_theme_color_override("font_color", Color.WHITE)
		elif pending_ad:
			var spin_now_txt = "ŞİMDİ ÇEVİR!"
			if Global.current_lang == "ENG": spin_now_txt = "SPIN NOW!"
			elif Global.current_lang == "ESP": spin_now_txt = "¡GIRAR AHORA!"
			elif Global.current_lang == "POR": spin_now_txt = "RODAR AGORA!"
			elif Global.current_lang == "ITA": spin_now_txt = "GIRA ORA!"
			elif Global.current_lang == "RUS": spin_now_txt = "КРУТИТЬ СЕЙЧАС!"
			elif Global.current_lang == "UZB": spin_now_txt = "HOZIR AYLANTIR!"
			elif Global.current_lang == "DEU": spin_now_txt = "JETZT DREHEN!"
			elif Global.current_lang == "FRA": spin_now_txt = "TOURNER MAINTENANT !"
			status_lbl.text = "1 " + LANG.get(Global.current_lang, LANG["ENG"]).get("LUCKY_WHEEL_FREE", "ÜCRETSİZ ÇEVİR")
			status_lbl.add_theme_color_override("font_color", Color8(100, 255, 120))
			timer_lbl.text = next_spin_prefix + time_str
			timer_lbl.add_theme_color_override("font_color", Color.WHITE)
			spin_btn.text = spin_now_txt
			spin_btn.disabled = false
			apply_3d_style_to_button(spin_btn, Color8(40, 155, 75), Color8(20, 90, 40), 16, 4.5, 30, 10)
			spin_btn.add_theme_color_override("font_color", Color.WHITE)
		elif ad_avail:
			var left_ads = 3 - Global.lucky_wheel_ad_spins_used
			var wheel_lang = LANG.get(Global.current_lang, LANG["ENG"])
			if Global.is_rewarded_ads_enabled():
				var ad_spins_lbl = wheel_lang.get("REMAINING_AD_SPINS", "Kalan Reklamlı Çevirme")
				status_lbl.text = ad_spins_lbl + ": " + str(left_ads) + " / 3"
				status_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
				timer_lbl.text = next_spin_prefix + time_str
				timer_lbl.add_theme_color_override("font_color", Color.WHITE)
				
				spin_btn.text = wheel_lang.get("LUCKY_WHEEL_AD", "REKLAM İZLE & ÇEVİR")
				spin_btn.disabled = false
				apply_3d_style_to_button(spin_btn, active_theme.accent, active_theme.accent.darkened(0.35), 16, 4.5, 30, 10)
				spin_btn.add_theme_color_override("font_color", Color.WHITE)
			else:
				var extra_lbl = wheel_lang.get("WHEEL_EXTRA_REMAINING", "Kalan Ekstra Hak")
				status_lbl.text = extra_lbl + ": " + str(left_ads) + " / 3"
				status_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))

				if Global.is_wheel_extra_spin_ready():
					timer_lbl.text = wheel_lang.get("WHEEL_EXTRA_READY", "Ekstra ücretsiz çevirme hazır!")
					timer_lbl.add_theme_color_override("font_color", Color8(120, 255, 140))

					spin_btn.text = wheel_lang.get("LUCKY_WHEEL_FREE", "ÜCRETSİZ ÇEVİR")
					spin_btn.disabled = false
					apply_3d_style_to_button(spin_btn, Color8(40, 155, 75), Color8(20, 90, 40), 16, 4.5, 30, 10)
					spin_btn.add_theme_color_override("font_color", Color.WHITE)
				else:
					var cd_sec = int(ceil(Global.get_wheel_extra_cooldown_left()))
					var cd_m = cd_sec / 60
					var cd_s = cd_sec % 60
					var cd_str = "%02d:%02d" % [cd_m, cd_s]
					var next_extra_prefix = wheel_lang.get("WHEEL_NEXT_SPIN_PREFIX", "Sonraki Çevirme: ")
					timer_lbl.text = next_extra_prefix + cd_str
					timer_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))

					spin_btn.text = cd_str
					spin_btn.disabled = true
					apply_3d_style_to_button(spin_btn, active_theme.bg_top.lightened(0.05), active_theme.bg_bottom.darkened(0.35), 16, 4.5, 30, 10)
					spin_btn.add_theme_color_override("font_color", Color8(210, 220, 230))
		else:
			status_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LUCKY_WHEEL_NO_SPINS", "Bugünkü hakların bitti! Yarın tekrar gel.")
			status_lbl.add_theme_color_override("font_color", Color.WHITE)
			timer_lbl.text = next_spin_prefix + time_str
			timer_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
			
			spin_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
			spin_btn.disabled = false
			apply_3d_style_to_button(spin_btn, active_theme.bg_top.lightened(0.1), active_theme.bg_bottom.darkened(0.3), 16, 4.5, 30, 10)
			spin_btn.add_theme_color_override("font_color", Color.WHITE)
	
	update_wheel_status.call()
	current_wheel_status_callback = update_wheel_status
	overlay.tree_exiting.connect(func():
		current_wheel_status_callback = Callable()
	)
	
	var live_clock_timer = Timer.new()
	live_clock_timer.wait_time = 1.0
	live_clock_timer.autostart = true
	overlay.add_child(live_clock_timer)
	live_clock_timer.timeout.connect(func():
		if not is_instance_valid(overlay): return
		Global.check_daily_reset()
		if not spin_state["is_spinning"]:
			update_wheel_status.call()
	)
	
	var perform_spin = func(is_ad: bool):
		if spin_state["is_spinning"]: return
		spin_state["is_spinning"] = true
		spin_btn.disabled = true
		close_btn.disabled = true
		
		var spinning_txt = "ÇARK DÖNÜYOR..."
		if Global.current_lang == "ENG": spinning_txt = "SPINNING..."
		elif Global.current_lang == "ESP": spinning_txt = "GIRANDO..."
		elif Global.current_lang == "POR": spinning_txt = "RODANDO..."
		elif Global.current_lang == "ITA": spinning_txt = "GIRANDO..."
		elif Global.current_lang == "RUS": spinning_txt = "ВРАЩЕНИЕ..."
		elif Global.current_lang == "UZB": spinning_txt = "AYLANMOQDA..."
		elif Global.current_lang == "DEU": spinning_txt = "DREHT SICH..."
		elif Global.current_lang == "FRA": spinning_txt = "EN COURS..."
		spin_btn.text = spinning_txt
		status_lbl.text = spinning_txt
		status_lbl.add_theme_color_override("font_color", active_theme.accent)
		
		if not is_ad:
			Global.lucky_wheel_free_spins_used = 1
		elif Global.lucky_wheel_pending_ad_spins > 0:
			Global.lucky_wheel_pending_ad_spins = 0
		else:
			Global.lucky_wheel_ad_spins_used += 1
		Global.lucky_wheel_last_spin_time = Time.get_unix_time_from_system()
		Global.save_progression()
			
		var res = Global.spin_lucky_wheel()
		var chosen_idx = int(res.get("index", 0))
		var coins_won = int(res.get("coins", 10))
		
		# Wheel geometry: Pointer points at top (angle -PI/2).
		var num_segs = Global.WHEEL_SEGMENTS.size()
		var seg_w = TAU / float(num_segs)
		var target_seg_mid = chosen_idx * seg_w + seg_w / 2.0
		# Align target_seg_mid to -PI/2 (top)
		var desired_final_angle = -PI/2.0 - target_seg_mid
		
		var start_rot = cur_rotation["angle"]
		var full_rotations = TAU * 5.0
		var final_rot = start_rot + full_rotations + fposmod(desired_final_angle - start_rot, TAU)
		var tick_state = {
			"wedge": int(floor((start_rot + PI / 2.0) / seg_w)),
			"last_ms": 0
		}
		var total_rot = maxf(final_rot - start_rot, 0.01)
		
		var tw = create_tween()
		tw.set_trans(Tween.TRANS_CUBIC)
		tw.set_ease(Tween.EASE_OUT)
		tw.tween_method(func(val):
			if not is_instance_valid(wheel_view): return
			cur_rotation["angle"] = val
			var cur_wedge = int(floor((val + PI / 2.0) / seg_w))
			if cur_wedge != tick_state["wedge"]:
				tick_state["wedge"] = cur_wedge
				var now_ms = Time.get_ticks_msec()
				if now_ms - int(tick_state["last_ms"]) >= 42:
					tick_state["last_ms"] = now_ms
					var speed_ratio = clampf((final_rot - val) / total_rot, 0.0, 1.0)
					Global.play_wheel_tick(speed_ratio)
			wheel_view.queue_redraw()
		, start_rot, final_rot, 3.5)
		
		tw.finished.connect(func():
			if not is_instance_valid(overlay): return
			spin_state["is_spinning"] = false
			close_btn.disabled = false
			var title_txt = "ŞANS ÇARKI ÖDÜLÜ"
			var bal_prefix = "Güncel Bakiye: "
			if Global.current_lang == "ENG":
				title_txt = "LUCKY WHEEL PRIZE"
				bal_prefix = "Current Balance: "
			elif Global.current_lang == "ESP":
				title_txt = "PREMIO DE LA RULETA"
				bal_prefix = "Saldo Actual: "
			elif Global.current_lang == "POR":
				title_txt = "PRÉMIO DA RODA"
				bal_prefix = "Saldo Atual: "
			elif Global.current_lang == "ITA":
				title_txt = "PREMIO DELLA RUOTA"
				bal_prefix = "Saldo Attuale: "
			elif Global.current_lang == "RUS":
				title_txt = "ПРИЗ КОЛЕСА УДАЧИ"
				bal_prefix = "Текущий баланс: "
			elif Global.current_lang == "UZB":
				title_txt = "OMAD CHARXI MUKOFOTI"
				bal_prefix = "Joriy balans: "
			elif Global.current_lang == "DEU":
				title_txt = "GLÜCKSRAD-GEWINN"
				bal_prefix = "Aktuelles Guthaben: "
			elif Global.current_lang == "FRA":
				title_txt = "GAIN DE LA ROUE"
				bal_prefix = "Solde actuel : "
			var curr_name = LANG.get(Global.current_lang, LANG["ENG"]).get("CURRENCY", "Jeton")
			_show_prize_dialog(title_txt, "+" + str(coins_won) + " " + curr_name, bal_prefix + str(Global.ad_credits) + " " + curr_name)
			update_wheel_status.call()
			_refresh_shop_tab()
		)
	
	spin_btn.pressed.connect(func():
		Global.play_click()
		if spin_state["is_spinning"]: return
		
		var free_avail = (Global.lucky_wheel_free_spins_used < 1)
		var pending_ad = (Global.lucky_wheel_pending_ad_spins > 0)
		var ad_avail = (Global.lucky_wheel_ad_spins_used < 3)
		
		if free_avail:
			perform_spin.call(false)
		elif pending_ad:
			perform_spin.call(true)
		elif ad_avail:
			if not Global.is_rewarded_ads_enabled():
				if Global.is_wheel_extra_spin_ready():
					perform_spin.call(true)
				else:
					update_wheel_status.call()
			else:
				var started = _show_admob_rewarded_for_wheel(func():
					if not is_instance_valid(overlay): return
					Global.lucky_wheel_pending_ad_spins = 1
					Global.lucky_wheel_ad_spins_used += 1
					Global.save_progression()
					spin_btn.disabled = false
					close_btn.disabled = false
					update_wheel_status.call()
					var earned_txt = "Tebrikler! 1 Çevirme Hakkı Kazandın!"
					if Global.current_lang == "ENG": earned_txt = "Congratulations! You earned 1 Spin Ticket!"
					elif Global.current_lang == "ESP": earned_txt = "¡Enhorabuena! ¡Ganaste 1 Tirada!"
					elif Global.current_lang == "POR": earned_txt = "Parabéns! Ganhaste 1 Rodada!"
					elif Global.current_lang == "ITA": earned_txt = "Congratulazioni! Hai vinto 1 Giro!"
					elif Global.current_lang == "RUS": earned_txt = "Поздравляем! Получен 1 спин!"
					elif Global.current_lang == "UZB": earned_txt = "Tabriklaymiz! 1 ta aylantirish yutdingiz!"
					elif Global.current_lang == "DEU": earned_txt = "Glückwunsch! Du hast 1 Dreh erhalten!"
					elif Global.current_lang == "FRA": earned_txt = "Félicitations ! Tu as gagné 1 tour !"
					_show_toast(earned_txt)
				)
				if started:
					spin_btn.disabled = true
					close_btn.disabled = true
				else:
					update_wheel_status.call()
		else:
			overlay.queue_free()
	)
	
	close_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 22)
	close_btn.custom_minimum_size = Vector2(160, 48)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var cl_s = StyleBoxFlat.new()
	cl_s.bg_color = Color(0, 0, 0, 0)
	close_btn.add_theme_stylebox_override("normal", cl_s)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	close_btn.pressed.connect(func():
		Global.play_click()
		if spin_state["is_spinning"]: return
		overlay.queue_free()
	)
	vbox.add_child(close_btn)

func _show_admob_rewarded_for_wheel(on_reward_callback: Callable) -> bool:
	if OS.get_name() == "Android" and not Global.has_device_internet_now():
		Global.trigger_network_recovery_now()
		_show_toast(_get_offline_or_loading_ad_toast())
		return false
	var admob_node = Global.get_admob()
	if admob_node and admob_node.has_method("show_rewarded_ad"):
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			reward_session_token += 1
			active_reward_purpose = "wheel"
			wheel_on_reward_callback = on_reward_callback
			admob_node.show_rewarded_ad()
			return true
		else:
			Global.trigger_network_recovery_now()
			_show_toast(_get_offline_or_loading_ad_toast())
			_request_rewarded_ad()
			return false
	elif OS.is_debug_build() and not (OS.get_name() in ["Android", "iOS"]):
		# Fallback strictly for desktop PC editor testing without mobile AdMob SDK
		print("[AdMob] Rewarded ad fallback for Lucky Wheel (desktop debug only)...")
		reward_session_token += 1
		active_reward_purpose = "wheel"
		wheel_on_reward_callback = on_reward_callback
		_on_rewarded_video_earned()
		return true
	else:
		Global.trigger_network_recovery_now()
		_show_toast(_get_offline_or_loading_ad_toast())
		return false

# ======================================================
# LEADERBOARD MODAL
# ======================================================
func _open_leaderboard():
	Global.play_click()
	
	var overlay = ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.85)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(overlay)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)
	
	var panel = PanelContainer.new()
	var p_style = StyleBoxFlat.new()
	p_style.bg_color = active_theme.bg_bottom.darkened(0.15)
	p_style.corner_radius_top_left = 22; p_style.corner_radius_top_right = 22
	p_style.corner_radius_bottom_left = 22; p_style.corner_radius_bottom_right = 22
	p_style.border_width_left = 3; p_style.border_width_right = 3
	p_style.border_width_top = 3; p_style.border_width_bottom = 5
	p_style.border_color = active_theme.accent
	p_style.shadow_color = Color8(0, 0, 0, 180)
	p_style.shadow_size = 30
	p_style.content_margin_left = 24; p_style.content_margin_right = 24
	p_style.content_margin_top = 22; p_style.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", p_style)
	panel.custom_minimum_size = Vector2(min(get_viewport_rect().size.x * 0.94, 620), 0)
	center.add_child(panel)
	
	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 18)
	panel.add_child(vbox)
	
	var title_lbl = Label.new()
	title_lbl.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LEADERBOARD_TITLE", "LİDERLİK TABLOSU")
	title_lbl.add_theme_font_override("font", custom_font)
	title_lbl.add_theme_font_size_override("font_size", 38)
	title_lbl.add_theme_color_override("font_color", Color.WHITE)
	title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vbox.add_child(title_lbl)
	
	var p_name = Global.get_active_custom_player_name()
	var fav_t = Global.favorite_team if Global.favorite_team != "" else Global.home_team_name
	
	# Current Player Local Card (Theme Harmonized & Legible)
	var my_card = PanelContainer.new()
	var mc_style = StyleBoxFlat.new()
	mc_style.bg_color = active_theme.bg_bottom.darkened(0.28)
	mc_style.corner_radius_top_left = 14; mc_style.corner_radius_top_right = 14
	mc_style.corner_radius_bottom_left = 14; mc_style.corner_radius_bottom_right = 14
	mc_style.border_width_left = 2; mc_style.border_width_right = 2
	mc_style.border_width_top = 2; mc_style.border_width_bottom = 4
	mc_style.border_color = active_theme.accent
	mc_style.content_margin_left = 18; mc_style.content_margin_right = 18
	mc_style.content_margin_top = 14; mc_style.content_margin_bottom = 14
	my_card.add_theme_stylebox_override("panel", mc_style)
	vbox.add_child(my_card)
	
	var my_vbox = VBoxContainer.new()
	my_vbox.add_theme_constant_override("separation", 6)
	my_card.add_child(my_vbox)
	
	var my_title_hdr = Label.new()
	my_title_hdr.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LEADERBOARD_LOCAL_TITLE", "Kişisel Skor Kartın")
	my_title_hdr.add_theme_font_override("font", custom_font)
	my_title_hdr.add_theme_font_size_override("font_size", 20)
	my_title_hdr.add_theme_color_override("font_color", active_theme.accent)
	my_vbox.add_child(my_title_hdr)
	
	var my_hbox = HBoxContainer.new()
	my_vbox.add_child(my_hbox)
	
	var my_name_lbl = Label.new()
	my_name_lbl.text = p_name + " - " + Global.get_team_display_name(fav_t)
	my_name_lbl.add_theme_font_override("font", custom_font)
	my_name_lbl.add_theme_font_size_override("font_size", 26)
	my_name_lbl.add_theme_color_override("font_color", Color.WHITE)
	my_name_lbl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	my_hbox.add_child(my_name_lbl)
	
	var goals_suffix_str = LANG.get(Global.current_lang, LANG["ENG"]).get("GOALS_SUFFIX", "Gol")
	var my_score_lbl = Label.new()
	my_score_lbl.text = str(int(Global.favorite_team_goals_scored)) + " " + goals_suffix_str
	my_score_lbl.add_theme_font_override("font", custom_font)
	my_score_lbl.add_theme_font_size_override("font_size", 26)
	my_score_lbl.add_theme_color_override("font_color", Color8(255, 215, 0))
	my_hbox.add_child(my_score_lbl)
	
	# Global Leaderboard info card
	var global_card = PanelContainer.new()
	var gc_style = StyleBoxFlat.new()
	gc_style.bg_color = active_theme.bg_bottom.darkened(0.35)
	gc_style.corner_radius_top_left = 16; gc_style.corner_radius_top_right = 16
	gc_style.corner_radius_bottom_left = 16; gc_style.corner_radius_bottom_right = 16
	gc_style.border_width_left = 2; gc_style.border_width_right = 2
	gc_style.border_width_top = 2; gc_style.border_width_bottom = 4
	gc_style.border_color = active_theme.accent.darkened(0.35)
	gc_style.content_margin_left = 20; gc_style.content_margin_right = 20
	gc_style.content_margin_top = 18; gc_style.content_margin_bottom = 18
	global_card.add_theme_stylebox_override("panel", gc_style)
	vbox.add_child(global_card)
	
	var global_vbox = VBoxContainer.new()
	global_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	global_vbox.add_theme_constant_override("separation", 14)
	global_card.add_child(global_vbox)
	
	var g_title = Label.new()
	g_title.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LEADERBOARD_GLOBAL_TITLE", "Google Play Games Küresel Sıralama")
	g_title.add_theme_font_override("font", custom_font)
	g_title.add_theme_font_size_override("font_size", 24)
	g_title.add_theme_color_override("font_color", active_theme.accent)
	g_title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	global_vbox.add_child(g_title)
	
	var g_desc = Label.new()
	g_desc.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LEADERBOARD_HINT", "Google Play Games ile küresel sıralamada yerini al ve diğer oyuncularla yarış!")
	g_desc.add_theme_font_override("font", custom_font)
	g_desc.add_theme_font_size_override("font_size", 20)
	g_desc.add_theme_color_override("font_color", Color.WHITE)
	g_desc.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	g_desc.autowrap_mode = TextServer.AUTOWRAP_WORD
	global_vbox.add_child(g_desc)
	
	var sync_btn = Button.new()
	sync_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("LEADERBOARD_SYNC", "SKORU SENKRONİZE ET")
	sync_btn.add_theme_font_override("font", custom_font)
	sync_btn.add_theme_font_size_override("font_size", 22)
	sync_btn.custom_minimum_size = Vector2(320, 52)
	sync_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(sync_btn, active_theme.accent, active_theme.accent.darkened(0.4), 14, 4.5, 20, 10)
	sync_btn.add_theme_color_override("font_color", Color8(20, 15, 0) if active_theme.accent.get_luminance() > 0.5 else Color.WHITE)
	sync_btn.pressed.connect(func():
		Global.play_click()
		Global.recalculate_favorite_team_goals()
		var sync_team = Global.favorite_team
		if sync_team == "":
			var warn_txt = "Skorunu senkronize etmek için önce bir favori takım seçmelisin!"
			if Global.current_lang == "ENG": warn_txt = "Please select a favorite team before synchronizing!"
			elif Global.current_lang == "ESP": warn_txt = "¡Selecciona un equipo favorito antes de sincronizar!"
			elif Global.current_lang == "POR": warn_txt = "Selecione uma equipa favorita antes de sincronizar!"
			elif Global.current_lang == "ITA": warn_txt = "Seleziona una squadra preferita prima di sincronizzare!"
			elif Global.current_lang == "RUS": warn_txt = "Сначала выберите любимую команду перед синхронизацией!"
			elif Global.current_lang == "UZB": warn_txt = "Sinxronlashdan oldin sevimli jamoangizni tanlang!"
			elif Global.current_lang == "DEU": warn_txt = "Bitte wähle zuerst ein Lieblingsteam vor dem Synchronisieren!"
			elif Global.current_lang == "FRA": warn_txt = "Choisis d'abord une équipe favorite avant de synchroniser !"
			_show_toast(warn_txt)
			return

		var sync_player_name = Global.player_name.strip_edges()
		if sync_player_name == "":
			sync_player_name = Global.get_active_custom_player_name().strip_edges()
		if sync_player_name == "" or sync_player_name == "Kaptan":
			sync_player_name = sync_team + " Yıldızı"

		var goals_count = int(Global.favorite_team_goals_scored)
		Global.submit_score(goals_count)
		_sync_score_to_web(sync_player_name, sync_team, goals_count)
	)
	global_vbox.add_child(sync_btn)
	
	var open_lead_btn = Button.new()
	var lead_btn_text = "KÜRESEL LİDERLİK TABLOSU ↗"
	if Global.current_lang == "ENG": lead_btn_text = "GLOBAL LEADERBOARD ↗"
	elif Global.current_lang == "ESP": lead_btn_text = "CLASIFICACIÓN GLOBAL ↗"
	elif Global.current_lang == "POR": lead_btn_text = "TABELA GLOBAL ↗"
	elif Global.current_lang == "ITA": lead_btn_text = "CLASSIFICA GLOBALE ↗"
	elif Global.current_lang == "RUS": lead_btn_text = "МИРОВОЙ РЕЙТИНГ ↗"
	elif Global.current_lang == "UZB": lead_btn_text = "JAHON REYTINGI ↗"
	elif Global.current_lang == "DEU": lead_btn_text = "WELTRANGLISTE ↗"
	elif Global.current_lang == "FRA": lead_btn_text = "CLASSEMENT MONDIAL ↗"
	open_lead_btn.text = lead_btn_text
	open_lead_btn.add_theme_font_override("font", custom_font)
	open_lead_btn.add_theme_font_size_override("font_size", 22)
	open_lead_btn.custom_minimum_size = Vector2(340, 54)
	open_lead_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(open_lead_btn, active_theme.accent, active_theme.accent.darkened(0.45), 14, 4.5, 20, 10)
	open_lead_btn.add_theme_color_override("font_color", Color8(20, 15, 0) if active_theme.accent.get_luminance() > 0.5 else Color.WHITE)
	open_lead_btn.pressed.connect(func():
		Global.play_click()
		OS.shell_open("https://www.ebstudyo.com/liderlik-tablosu/")
	)
	global_vbox.add_child(open_lead_btn)
		
	var close_btn = Button.new()
	close_btn.text = LANG.get(Global.current_lang, LANG["ENG"])["CLOSE"]
	close_btn.add_theme_font_override("font", custom_font)
	close_btn.add_theme_font_size_override("font_size", 24)
	close_btn.custom_minimum_size = Vector2(180, 52)
	close_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	apply_3d_style_to_button(close_btn, Color8(200, 45, 45), Color8(130, 25, 25), 14, 4.5, 24, 10)
	close_btn.add_theme_color_override("font_color", Color.WHITE)
	close_btn.pressed.connect(func():
		Global.play_click()
		overlay.queue_free()
	)
	vbox.add_child(close_btn)

func _sync_score_to_web(p_name: String, _team: String, _goals: int):
	Global.sync_web_leaderboard(p_name, func(ok: bool, goals: int):
		if ok:
			var succ_txt = "Skorun başarıyla eşitlendi! (%d Gol)"
			if Global.current_lang == "ENG": succ_txt = "Score successfully synchronized! (%d Goals)"
			elif Global.current_lang == "ESP": succ_txt = "¡Puntuación sincronizada con éxito! (%d Goles)"
			elif Global.current_lang == "POR": succ_txt = "Pontuação sincronizada com sucesso! (%d Golos)"
			elif Global.current_lang == "ITA": succ_txt = "Punteggio sincronizzato con successo! (%d Gol)"
			elif Global.current_lang == "RUS": succ_txt = "Счет успешно синхронизирован! (%d голов)"
			elif Global.current_lang == "UZB": succ_txt = "Hisob muvaffaqiyatli sinxronlandi! (%d Gol)"
			elif Global.current_lang == "DEU": succ_txt = "Punkte erfolgreich synchronisiert! (%d Tore)"
			elif Global.current_lang == "FRA": succ_txt = "Score synchronisé avec succès ! (%d buts)"
			_show_toast(succ_txt % goals)
		else:
			var err_txt = "Skor eşitlenemedi. Lütfen internet bağlantınızı kontrol edin."
			if Global.current_lang == "ENG": err_txt = "Could not synchronize score. Please check your internet connection."
			elif Global.current_lang == "ESP": err_txt = "No se pudo sincronizar. Por favor verifica tu conexión a internet."
			elif Global.current_lang == "POR": err_txt = "Não foi possível sincronizar. Verifique a sua ligação à internet."
			elif Global.current_lang == "ITA": err_txt = "Impossibile sincronizzare. Controlla la tua connessione internet."
			elif Global.current_lang == "RUS": err_txt = "Не удалось синхронизировать. Проверьте подключение к интернету."
			elif Global.current_lang == "UZB": err_txt = "Sinxronlab bo'lmadi. Internet aloqasini tekshiring."
			elif Global.current_lang == "DEU": err_txt = "Synchronisierung fehlgeschlagen. Bitte prüfe deine Internetverbindung."
			elif Global.current_lang == "FRA": err_txt = "Synchronisation impossible. Vérifie ta connexion internet."
			_show_toast(err_txt)
	)


# ======================================================
# ONBOARDING TUTORIAL & WALKTHROUGH SYSTEM
# ======================================================

func _check_and_start_tutorial():
	# Mandatory first-install tutorial is disabled to avoid early churn.
	# Players can open the walkthrough anytime from the burger menu (_open_tutorial_from_menu).
	pass

func _start_tutorial(start_step: int = 1):
	if is_instance_valid(burger_menu_overlay):
		burger_menu_overlay.queue_free()
		burger_menu_overlay = null
	if is_instance_valid(tutorial_overlay):
		tutorial_overlay.queue_free()
		tutorial_overlay = null
	
	tutorial_step = start_step
	_switch_tab(1, true)
	
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	
	tutorial_overlay = Control.new()
	tutorial_overlay.name = "TutorialOverlay"
	tutorial_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	tutorial_overlay.z_index = 150
	
	var scrim = ColorRect.new()
	scrim.name = "TutorialScrim"
	scrim.color = Color(0.02, 0.05, 0.08, 0.62)
	scrim.set_anchors_preset(Control.PRESET_FULL_RECT)
	scrim.mouse_filter = Control.MOUSE_FILTER_STOP
	scrim.gui_input.connect(func(event):
		if (event is InputEventMouseButton and event.pressed) or (event is InputEventScreenTouch and event.pressed):
			_next_tutorial_step()
	)
	tutorial_overlay.add_child(scrim)
	
	tutorial_canvas = Control.new()
	tutorial_canvas.name = "TutorialCanvas"
	tutorial_canvas.set_anchors_preset(Control.PRESET_FULL_RECT)
	tutorial_canvas.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tutorial_canvas.draw.connect(func(): _draw_tutorial_sketches(tutorial_canvas))
	tutorial_overlay.add_child(tutorial_canvas)
	
	# Sol üstte 3 şık gösterge çubuğu (dikdörtgen/kapsül) ve sağda zarif ATLA butonu
	# Pro olmayan oyuncularda üstteki adaptif AdMob banner'ı (120-145px) altında kalmaması için
	# margin_top güvenli bölgeye (banner altı) dinamik olarak yerleştirilir.
	var top_bar = MarginContainer.new()
	top_bar.name = "TutorialTopBar"
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_bar.add_theme_constant_override("margin_left", 24)
	top_bar.add_theme_constant_override("margin_right", 24)
	var safe_top_margin = 32 if Global.has_no_ads() else (140 if is_tablet else 150)
	top_bar.add_theme_constant_override("margin_top", safe_top_margin)
	tutorial_overlay.add_child(top_bar)
	
	var top_hb = HBoxContainer.new()
	top_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.alignment = BoxContainer.ALIGNMENT_BEGIN
	top_bar.add_child(top_hb)
	
	var bars_hb = HBoxContainer.new()
	bars_hb.name = "StepBars"
	bars_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bars_hb.add_theme_constant_override("separation", 8)
	top_hb.add_child(bars_hb)
	
	tutorial_step_bars.clear()
	for i in range(3):
		var bar = Panel.new()
		bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.custom_minimum_size = Vector2(34, 7)
		bars_hb.add_child(bar)
		tutorial_step_bars.append(bar)
	
	var top_spacer = Control.new()
	top_spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_spacer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	top_hb.add_child(top_spacer)
	
	var skip_btn = Button.new()
	skip_btn.text = LANG.get(Global.current_lang, LANG["ENG"]).get("TUTORIAL_BTN_SKIP", "ATLA")
	skip_btn.add_theme_font_override("font", custom_font)
	skip_btn.add_theme_font_size_override("font_size", 20)
	skip_btn.add_theme_color_override("font_color", Color.WHITE)
	skip_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	skip_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	skip_btn.add_theme_constant_override("shadow_offset_y", 1)
	var skip_empty = StyleBoxEmpty.new()
	skip_btn.add_theme_stylebox_override("normal", skip_empty)
	skip_btn.add_theme_stylebox_override("hover", skip_empty)
	skip_btn.add_theme_stylebox_override("pressed", skip_empty)
	skip_btn.add_theme_stylebox_override("focus", skip_empty)
	skip_btn.pressed.connect(_finish_tutorial)
	top_hb.add_child(skip_btn)
	
	# Yüzen metin ve buton alanı (kapalı blok arkaplanı yok, derin gölge ve outline ile ferah görünüm)
	tutorial_card = PanelContainer.new()
	tutorial_card.name = "TutorialCard"
	tutorial_card.mouse_filter = Control.MOUSE_FILTER_PASS
	tutorial_card.add_theme_stylebox_override("panel", StyleBoxEmpty.new())
	tutorial_overlay.add_child(tutorial_card)
	
	var vb = VBoxContainer.new()
	vb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_theme_constant_override("separation", 16)
	tutorial_card.add_child(vb)
	
	# Cihaza duyarlı dinamik tipografi boyutları
	var title_fsize = 36 if is_tablet else 32
	var desc_fsize = 26 if is_tablet else 24
	
	tutorial_title_lbl = Label.new()
	tutorial_title_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_title_lbl.add_theme_font_override("font", custom_font)
	tutorial_title_lbl.add_theme_font_size_override("font_size", title_fsize)
	tutorial_title_lbl.add_theme_color_override("font_color", Color.WHITE)
	tutorial_title_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 245))
	tutorial_title_lbl.add_theme_constant_override("outline_size", 8)
	tutorial_title_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 255))
	tutorial_title_lbl.add_theme_constant_override("shadow_offset_x", 0)
	tutorial_title_lbl.add_theme_constant_override("shadow_offset_y", 3)
	vb.add_child(tutorial_title_lbl)
	
	tutorial_desc_lbl = Label.new()
	tutorial_desc_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_desc_lbl.add_theme_font_override("font", custom_font)
	tutorial_desc_lbl.add_theme_font_size_override("font_size", desc_fsize)
	tutorial_desc_lbl.add_theme_color_override("font_color", Color.WHITE)
	tutorial_desc_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 235))
	tutorial_desc_lbl.add_theme_constant_override("outline_size", 6)
	tutorial_desc_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 255))
	tutorial_desc_lbl.add_theme_constant_override("shadow_offset_x", 0)
	tutorial_desc_lbl.add_theme_constant_override("shadow_offset_y", 2)
	tutorial_desc_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	vb.add_child(tutorial_desc_lbl)
	
	# 1 & 2. Aşama İleri Butonu (3. Aşamada buton gösterilmez, tüm ekran tıklanabilir olur)
	var btn_center = CenterContainer.new()
	btn_center.mouse_filter = Control.MOUSE_FILTER_IGNORE
	vb.add_child(btn_center)
	
	tutorial_next_btn = Button.new()
	tutorial_next_btn.text_overrun_behavior = TextServer.OVERRUN_NO_TRIMMING
	tutorial_next_btn.clip_text = false
	tutorial_next_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	tutorial_next_btn.add_theme_font_override("font", custom_font)
	tutorial_next_btn.add_theme_font_size_override("font_size", 26 if is_tablet else 24)
	tutorial_next_btn.add_theme_color_override("font_color", Color.WHITE)
	tutorial_next_btn.add_theme_color_override("font_hover_color", Color.WHITE)
	tutorial_next_btn.add_theme_color_override("font_pressed_color", Color.WHITE)
	tutorial_next_btn.add_theme_color_override("font_focus_color", Color.WHITE)
	tutorial_next_btn.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 200))
	tutorial_next_btn.add_theme_constant_override("shadow_offset_y", 2)
	apply_3d_style_to_button(tutorial_next_btn, Color8(0, 160, 142), Color8(0, 95, 85), 16, 5, 28, 12)
	tutorial_next_btn.pressed.connect(_next_tutorial_step)
	btn_center.add_child(tutorial_next_btn)
	
	add_child(tutorial_overlay)
	_update_tutorial_display()

func _update_tutorial_display():
	if not is_instance_valid(tutorial_overlay) or not is_instance_valid(tutorial_card):
		return
		
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	var lang_dict = LANG.get(Global.current_lang, LANG["ENG"])
	
	var title_key = "TUTORIAL_TITLE_%d" % tutorial_step
	var desc_key = "TUTORIAL_DESC_%d" % tutorial_step
	
	tutorial_title_lbl.text = lang_dict.get(title_key, "")
	tutorial_desc_lbl.text = lang_dict.get(desc_key, "")
	
	# Boyutlandırma ve Buton Konfigürasyonu
	if tutorial_step >= 3:
		# Son aşama: Buton gizlenir, tüm ekrana dokunulduğunda rehber tamamlanır
		tutorial_card.mouse_filter = Control.MOUSE_FILTER_IGNORE
		if is_instance_valid(tutorial_next_btn):
			tutorial_next_btn.visible = false
	else:
		# 1 & 2. Aşamalar: İleri butonu aktif ve belirgin
		tutorial_card.mouse_filter = Control.MOUSE_FILTER_PASS
		if is_instance_valid(tutorial_next_btn):
			tutorial_next_btn.visible = true
			tutorial_next_btn.text = lang_dict.get("TUTORIAL_BTN_NEXT", "İLERİ ➔")
			var btn_w = 210.0 if is_tablet else 190.0
			var btn_h = 56.0 if is_tablet else 52.0
			tutorial_next_btn.custom_minimum_size = Vector2(btn_w, btn_h)
			apply_3d_style_to_button(tutorial_next_btn, Color8(0, 160, 142), Color8(0, 95, 85), 16, 5, 28, 12)
		
	# Sol üstte 3 tane şık gösterge dikdörtgeni (kapsül)
	for i in range(tutorial_step_bars.size()):
		var bar = tutorial_step_bars[i]
		if is_instance_valid(bar):
			var sb = StyleBoxFlat.new()
			sb.corner_radius_top_left = 3
			sb.corner_radius_top_right = 3
			sb.corner_radius_bottom_left = 3
			sb.corner_radius_bottom_right = 3
			if i == (tutorial_step - 1):
				sb.bg_color = SKETCH_ACCENT_COL
				bar.custom_minimum_size = Vector2(50, 7)
			elif i < (tutorial_step - 1):
				sb.bg_color = Color8(0, 180, 160, 180)
				bar.custom_minimum_size = Vector2(34, 7)
			else:
				sb.bg_color = Color(1.0, 1.0, 1.0, 0.28)
				bar.custom_minimum_size = Vector2(34, 7)
			bar.add_theme_stylebox_override("panel", sb)
	
	# Ekran genişliği ve oranına tam uyumlu duyarlı kart genişliği
	var card_w = clampf(sw * 0.90, 310.0, 620.0)
	var card_x = (sw - card_w) * 0.5
	var card_y = sh * 0.46
	
	if tutorial_step == 1:
		if is_instance_valid(team_matchup_panel):
			var mr = team_matchup_panel.get_global_rect()
			if mr.size.y > 40:
				card_y = clampf(mr.position.y + mr.size.y + 24.0, 180.0, sh - 320.0)
		else:
			card_y = sh * 0.44
	elif tutorial_step == 2:
		card_y = clampf(sh * 0.27, 110.0, sh * 0.36)
	elif tutorial_step == 3:
		var nav_y = sh - 75.0
		if is_instance_valid(nav_bar_panel):
			nav_y = nav_bar_panel.get_global_rect().position.y
		card_y = clampf(nav_y - 250.0, 120.0, sh * 0.46)
		
	tutorial_card.position = Vector2(card_x, card_y)
	tutorial_card.custom_minimum_size = Vector2(card_w, 0)
	tutorial_card.size = Vector2(card_w, 0)
	tutorial_card.reset_size()
	
	if is_instance_valid(tutorial_canvas):
		tutorial_canvas.queue_redraw()

func _next_tutorial_step():
	if not is_instance_valid(tutorial_overlay):
		return
	Global.play_click()
	tutorial_step += 1
	if tutorial_step > 3:
		_finish_tutorial()
	else:
		_update_tutorial_display()

func _finish_tutorial():
	if not is_instance_valid(tutorial_overlay):
		return
	var overlay_ref = tutorial_overlay
	tutorial_overlay = null
	overlay_ref.mouse_filter = Control.MOUSE_FILTER_IGNORE
	Global.play_click()
	Global.last_tutorial_version = Global.CURRENT_GAME_VERSION
	Global.tutorial_completed = true
	Global.save_progression()
	var tw = create_tween()
	tw.tween_property(overlay_ref, "modulate:a", 0.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_callback(func():
		if is_instance_valid(overlay_ref):
			overlay_ref.queue_free()
	)

func _draw_sketch_line(canvas: CanvasItem, p1: Vector2, p2: Vector2, col: Color, base_width: float = 2.4, passes: int = 2) -> void:
	var diff = p2 - p1
	var length = diff.length()
	if length < 2.0:
		return
	var dir = diff.normalized()
	var normal = Vector2(-dir.y, dir.x)
	var seg_count = clampi(int(length / 16.0), 4, 18)
	
	for p_idx in range(passes):
		var pts = PackedVector2Array()
		var p_seed = float(p_idx) * 1.73
		for s in range(seg_count + 1):
			var t = float(s) / float(seg_count)
			var base_pt = p1.lerp(p2, t)
			var wobble = (sin(t * 8.5 + p_seed) * 1.6 + cos(t * 14.2 + p_seed * 0.7) * 0.9)
			if s == 0 or s == seg_count:
				wobble *= 0.25
			pts.append(base_pt + normal * wobble)
		var w = max(1.2, base_width - float(p_idx) * 0.4)
		var stroke_col = col
		stroke_col.a = clampf(col.a * (1.0 - float(p_idx) * 0.18), 0.2, 1.0)
		canvas.draw_polyline(pts, stroke_col, w, true)

func _draw_sketch_rect(canvas: CanvasItem, rect: Rect2, col: Color, base_width: float = 2.4) -> void:
	var tl = rect.position
	var tr = Vector2(rect.position.x + rect.size.x, rect.position.y)
	var br = rect.position + rect.size
	var bl = Vector2(rect.position.x, rect.position.y + rect.size.y)
	var ov = 8.0
	_draw_sketch_line(canvas, tl + Vector2(-ov, 0), tr + Vector2(ov, 0), col, base_width)
	_draw_sketch_line(canvas, tr + Vector2(0, -ov), br + Vector2(0, ov), col, base_width)
	_draw_sketch_line(canvas, br + Vector2(ov, 0), bl + Vector2(-ov, 0), col, base_width)
	_draw_sketch_line(canvas, bl + Vector2(0, ov), tl + Vector2(0, -ov), col, base_width)

func _draw_sketch_oval(canvas: CanvasItem, center: Vector2, rx: float, ry: float, col: Color, base_width: float = 2.4) -> void:
	if rx <= 1.0 or ry <= 1.0:
		return
	var segs = 36
	for pass_idx in range(2):
		var pts = PackedVector2Array()
		var start_a = -0.15 + float(pass_idx) * 0.25
		var end_a = TAU + 0.35 + float(pass_idx) * 0.2
		var angle_span = end_a - start_a
		for s in range(segs + 1):
			var t = float(s) / float(segs)
			var a = start_a + t * angle_span
			var wobble = 1.0 + sin(a * 4.0 + float(pass_idx) * 2.1) * 0.045 + cos(a * 7.0) * 0.02
			var pt = center + Vector2(cos(a) * rx * wobble, sin(a) * ry * wobble)
			pts.append(pt)
		var stroke_col = col
		stroke_col.a = clampf(col.a * (1.0 - float(pass_idx) * 0.22), 0.2, 1.0)
		canvas.draw_polyline(pts, stroke_col, base_width - float(pass_idx) * 0.4, true)

func _draw_sketch_arrow(canvas: CanvasItem, from_pt: Vector2, to_pt: Vector2, ctrl_pt: Vector2, col: Color, base_width: float = 2.4) -> void:
	if from_pt.distance_squared_to(to_pt) < 4.0:
		return
	var segs = 20
	for pass_idx in range(2):
		var pts = PackedVector2Array()
		for s in range(segs + 1):
			var t = float(s) / float(segs)
			var pt = (1.0 - t) * (1.0 - t) * from_pt + 2.0 * (1.0 - t) * t * ctrl_pt + t * t * to_pt
			var wobble = (sin(t * 9.2 + float(pass_idx) * 2.5) * 1.8) * (1.0 - abs(t - 0.5) * 1.5)
			pts.append(pt + Vector2(-wobble * 0.4, wobble))
		canvas.draw_polyline(pts, col, base_width, true)
	
	var tangent = (to_pt - ctrl_pt).normalized()
	if tangent.length() < 0.1:
		tangent = (to_pt - from_pt).normalized()
	var normal = Vector2(-tangent.y, tangent.x)
	var head_len = 18.0
	var head_w = 11.0
	var wing1 = to_pt - tangent * head_len + normal * head_w
	var wing2 = to_pt - tangent * head_len - normal * head_w
	_draw_sketch_line(canvas, to_pt, wing1, col, base_width, 2)
	_draw_sketch_line(canvas, to_pt, wing2, col, base_width, 2)

func _draw_sketch_star(canvas: CanvasItem, center: Vector2, size: float, col: Color) -> void:
	var r = size * 0.5
	_draw_sketch_line(canvas, center + Vector2(0, -r), center + Vector2(0, r), col, 2.0, 1)
	_draw_sketch_line(canvas, center + Vector2(-r, 0), center + Vector2(r, 0), col, 2.0, 1)
	_draw_sketch_line(canvas, center + Vector2(-r * 0.7, -r * 0.7), center + Vector2(r * 0.7, r * 0.7), col, 1.8, 1)
	_draw_sketch_line(canvas, center + Vector2(r * 0.7, -r * 0.7), center + Vector2(-r * 0.7, r * 0.7), col, 1.8, 1)

func _draw_sketch_coin(canvas: CanvasItem, center: Vector2, radius: float, col: Color) -> void:
	_draw_sketch_oval(canvas, center, radius, radius, col, 2.4)
	_draw_sketch_oval(canvas, center, radius * 0.72, radius * 0.72, col, 1.8)
	_draw_sketch_star(canvas, center + Vector2(-radius * 0.2, -radius * 0.2), radius * 0.5, SKETCH_ACCENT_COL)

func _draw_tutorial_sketches(canvas: CanvasItem) -> void:
	var sw = get_viewport_rect().size.x
	var sh = get_viewport_rect().size.y
	var col = SKETCH_COL
	var accent_col = SKETCH_ACCENT_COL
	
	if tutorial_step == 1:
		var target_rect = Rect2(Vector2(sw * 0.05, sh * 0.16), Vector2(sw * 0.90, sh * 0.28))
		if is_instance_valid(team_matchup_panel):
			var r = team_matchup_panel.get_global_rect()
			if r.size.x > 50 and r.size.y > 50:
				target_rect = r.grow(14.0)
		
		_draw_sketch_rect(canvas, target_rect, col, 2.6)
		
		var center_y = target_rect.position.y + target_rect.size.y * 0.5
		_draw_sketch_star(canvas, Vector2(target_rect.position.x + 35, center_y - 25), 18.0, accent_col)
		_draw_sketch_star(canvas, Vector2(target_rect.position.x + target_rect.size.x - 35, center_y - 25), 18.0, accent_col)
		
		var card_top = sh * 0.52
		if is_instance_valid(tutorial_card):
			card_top = tutorial_card.position.y
		var arrow_start = Vector2(sw * 0.5, card_top - 10)
		var arrow_end = Vector2(sw * 0.5, target_rect.position.y + target_rect.size.y + 6)
		var ctrl = Vector2(sw * 0.44, (arrow_start.y + arrow_end.y) * 0.5)
		_draw_sketch_arrow(canvas, arrow_start, arrow_end, ctrl, col, 2.5)

	elif tutorial_step == 2:
		var lang_rect = Rect2(Vector2(20, 20), Vector2(70, 50))
		if is_instance_valid(lang_btn):
			var r = lang_btn.get_global_rect()
			if r.size.x > 20: lang_rect = r
		
		var burger_rect = Rect2(Vector2(sw - 90, 20), Vector2(70, 50))
		if is_instance_valid(burger_btn):
			var r = burger_btn.get_global_rect()
			if r.size.x > 20: burger_rect = r
			
		_draw_sketch_oval(canvas, lang_rect.get_center(), lang_rect.size.x * 0.62, lang_rect.size.y * 0.62, col, 2.4)
		_draw_sketch_oval(canvas, burger_rect.get_center(), burger_rect.size.x * 0.62, burger_rect.size.y * 0.62, col, 2.4)
		
		var card_top = sh * 0.36
		if is_instance_valid(tutorial_card):
			card_top = tutorial_card.position.y
		
		var arrow1_start = Vector2(sw * 0.32, card_top + 10)
		var arrow1_end = lang_rect.get_center() + Vector2(10, lang_rect.size.y * 0.5 + 8)
		var ctrl1 = Vector2(sw * 0.22, (arrow1_start.y + arrow1_end.y) * 0.5 - 15)
		_draw_sketch_arrow(canvas, arrow1_start, arrow1_end, ctrl1, col, 2.4)
		
		var arrow2_start = Vector2(sw * 0.68, card_top + 10)
		var arrow2_end = burger_rect.get_center() + Vector2(-10, burger_rect.size.y * 0.5 + 8)
		var ctrl2 = Vector2(sw * 0.78, (arrow2_start.y + arrow2_end.y) * 0.5 - 15)
		_draw_sketch_arrow(canvas, arrow2_start, arrow2_end, ctrl2, col, 2.4)
		
		_draw_sketch_star(canvas, burger_rect.get_center() + Vector2(-burger_rect.size.x * 0.65, 0), 16.0, accent_col)

	elif tutorial_step == 3:
		var nav_y = sh - 68.0
		if is_instance_valid(nav_bar_panel):
			var r = nav_bar_panel.get_global_rect()
			if r.size.y > 20: nav_y = r.position.y
		
		var stats_pos = Vector2(sw * 0.20, nav_y)
		var shop_pos = Vector2(sw * 0.80, nav_y)
		
		var card_bottom = sh * 0.68
		if is_instance_valid(tutorial_card):
			var card_h = tutorial_card.size.y
			if card_h < 80.0:
				card_h = tutorial_card.get_minimum_size().y
			if card_h < 80.0:
				card_h = 240.0
			card_bottom = tutorial_card.position.y + card_h
			
		var arrow_s_start = Vector2(sw * 0.28, card_bottom + 10)
		var arrow_s_end = stats_pos + Vector2(0, -8)
		_draw_sketch_arrow(canvas, arrow_s_start, arrow_s_end, Vector2(sw * 0.25, (arrow_s_start.y + arrow_s_end.y) * 0.5), col, 2.4)
		
		var arrow_m_start = Vector2(sw * 0.72, card_bottom + 10)
		var arrow_m_end = shop_pos + Vector2(0, -8)
		_draw_sketch_arrow(canvas, arrow_m_start, arrow_m_end, Vector2(sw * 0.75, (arrow_m_start.y + arrow_m_end.y) * 0.5), col, 2.4)
		
		var bracket_y = nav_y - 12.0
		_draw_sketch_line(canvas, Vector2(sw * 0.08, bracket_y), Vector2(sw * 0.92, bracket_y), col, 2.0, 1)
		
		var coin_center = Vector2(sw * 0.5, (tutorial_card.position.y - 35.0) if is_instance_valid(tutorial_card) else (sh * 0.22))
		_draw_sketch_coin(canvas, coin_center, 24.0, accent_col)
		_draw_sketch_star(canvas, coin_center + Vector2(-36, -10), 16.0, accent_col)
		_draw_sketch_star(canvas, coin_center + Vector2(36, 10), 16.0, accent_col)
