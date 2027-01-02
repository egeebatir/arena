extends Node

var custom_font = preload("res://Teko-Bold.ttf")
var custom_semibold_font = preload("res://Teko-SemiBold.ttf")
var _cyrillic_fallback_bold: FontFile = null
var _cyrillic_fallback_semibold: FontFile = null
var bg_music_player: AudioStreamPlayer
var click_player: AudioStreamPlayer
var goal_music_player: AudioStreamPlayer
var wheel_tick_players: Array[AudioStreamPlayer] = []
var wheel_tick_idx: int = 0
var coin_tick_players: Array[AudioStreamPlayer] = []
var coin_tick_idx: int = 0
var prize_win_player: AudioStreamPlayer
var reward_collect_player: AudioStreamPlayer
var shop_buy_player: AudioStreamPlayer
var ui_error_player: AudioStreamPlayer
var tab_whoosh_player: AudioStreamPlayer
var whistle_kickoff_player: AudioStreamPlayer
var whistle_fulltime_player: AudioStreamPlayer
var post_hit_player: AudioStreamPlayer
var card_whistle_player: AudioStreamPlayer

var current_lang = "TR"
var home_team_name = "GALATA FK"
var away_team_name = "FENER FK"
var LANG = {
	"TR": {
		"GOAL": "GOL!", "HT": "IY", "FT": "MS",
		"BILLING_ERR_CONN": "Google Play Bağlantı Hatası (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Ürün Play Store'da henüz aktif değil veya test hesabı değil.",
		"BILLING_ERR_UNAVAILABLE": "Google Play Faturalandırma hizmeti kullanılamıyor.",
		"BILLING_ERR_DEV": "Play Console ürün yapılandırması bekleniyor.",
		"BILLING_PENDING": "Ödemeniz Google Play onayı bekliyor."
	},
	"ENG": {
		"GOAL": "GOAL!", "HT": "HT", "FT": "FT",
		"BILLING_ERR_CONN": "Google Play Connection Error (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Product is not active on Play Store yet or account is not eligible.",
		"BILLING_ERR_UNAVAILABLE": "Google Play Billing service is unavailable.",
		"BILLING_ERR_DEV": "Waiting for Play Console product configuration.",
		"BILLING_PENDING": "Payment is pending Google Play confirmation."
	},
	"ESP": {
		"GOAL": "¡GOL!", "HT": "MT", "FT": "FINAL",
		"BILLING_ERR_CONN": "Error de conexión de Google Play (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "El producto aún no está activo en Play Store o la cuenta no es elegible.",
		"BILLING_ERR_UNAVAILABLE": "El servicio de facturación de Google Play no está disponible.",
		"BILLING_ERR_DEV": "Esperando configuración del producto en Play Console.",
		"BILLING_PENDING": "Tu pago está pendiente de confirmación en Google Play."
	},
	"POR": {
		"GOAL": "GOLO!", "HT": "INT", "FT": "FIM",
		"BILLING_ERR_CONN": "Erro de ligação do Google Play (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "O produto ainda não está ativo na Play Store ou a conta não é elegível.",
		"BILLING_ERR_UNAVAILABLE": "O serviço de faturação do Google Play não está disponível.",
		"BILLING_ERR_DEV": "A aguardar configuração do produto na Play Console.",
		"BILLING_PENDING": "O seu pagamento aguarda confirmação do Google Play."
	},
	"ITA": {
		"GOAL": "GOL!", "HT": "PT", "FT": "FINALE",
		"BILLING_ERR_CONN": "Errore di connessione Google Play (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Il prodotto non è ancora attivo sul Play Store o l'account non è idoneo.",
		"BILLING_ERR_UNAVAILABLE": "Il servizio di fatturazione Google Play non è disponibile.",
		"BILLING_ERR_DEV": "In attesa della configurazione del prodotto su Play Console.",
		"BILLING_PENDING": "Il pagamento è in attesa di conferma da Google Play."
	},
	"RUS": {
		"GOAL": "ГОЛ!", "HT": "1Т", "FT": "ИТОГ",
		"BILLING_ERR_CONN": "Ошибка подключения Google Play (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Товар пока недоступен в Play Store или аккаунт не подходит.",
		"BILLING_ERR_UNAVAILABLE": "Сервис оплаты Google Play недоступен.",
		"BILLING_ERR_DEV": "Ожидание настройки товара в Play Console.",
		"BILLING_PENDING": "Платеж ожидает подтверждения Google Play."
	},
	"UZB": {
		"GOAL": "GOL!", "HT": "1-B", "FT": "YAKUN",
		"BILLING_ERR_CONN": "Google Play ulanish xatosi (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Mahsulot Play Store'da hali faol emas yoki hisob mos kelmaydi.",
		"BILLING_ERR_UNAVAILABLE": "Google Play to'lov xizmati mavjud emas.",
		"BILLING_ERR_DEV": "Play Console mahsulot sozlamasi kutilmoqda.",
		"BILLING_PENDING": "To'lov Google Play tasdig'ini kutmoqda."
	},
	"DEU": {
		"GOAL": "TOR!", "HT": "HZ", "FT": "ENDE",
		"BILLING_ERR_CONN": "Google Play Verbindungsfehler (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Das Produkt ist im Play Store noch nicht aktiv oder das Konto ist nicht berechtigt.",
		"BILLING_ERR_UNAVAILABLE": "Google Play Abrechnungsdienst nicht verfügbar.",
		"BILLING_ERR_DEV": "Warte auf Play Console Produktkonfiguration.",
		"BILLING_PENDING": "Zahlung wartet auf Google Play Bestätigung."
	},
	"FRA": {
		"GOAL": "BUT !", "HT": "MT", "FT": "FIN",
		"BILLING_ERR_CONN": "Erreur de connexion Google Play (%d)",
		"BILLING_ERR_ITEM_UNAVAILABLE": "Le produit n'est pas encore actif sur le Play Store ou le compte n'est pas éligible.",
		"BILLING_ERR_UNAVAILABLE": "Le service de facturation Google Play est indisponible.",
		"BILLING_ERR_DEV": "En attente de la configuration du produit dans Play Console.",
		"BILLING_PENDING": "Le paiement est en attente de confirmation par Google Play."
	}
}

func get_text(key: String, fallback: String = "") -> String:
	var lang_dict: Dictionary = LANG.get(current_lang, LANG.get("ENG", {}))
	if lang_dict.has(key):
		return str(lang_dict[key])
	var eng_dict: Dictionary = LANG.get("ENG", {})
	if eng_dict.has(key):
		return str(eng_dict[key])
	return fallback if fallback != "" else key

const MENU_MUSIC_GAIN = 0.78
const TAB_WHOOSH_SCALE = 0.4675
const POST_HIT_SCALE = 0.828
var menu_music_tween: Tween = null

# --- NEW SETTINGS & THEMES ---
var master_vol = 1.0
var vol_settings = {
	"stadium": 0.55,
	"menu_music": 0.20,
	"music": 0.85,
	"sfx": 0.75,
	"collision": 0.02,
	"whistle": 0.4
}

var current_theme = "Turkuaz"
var shake_enabled = true
var vibration_enabled = true
var match_duration = 1 # 0 = Kısa (24s), 1 = Normal (36s), 2 = Uzun (48s)
var match_history: Array = [] # [{home, away, home_score, away_score}]
var is_automation_mode = false

# --- FEATURE FLAGS (DYNAMIC REMOTE AD-RECOVERY & LAUNCH PROMO) ---
const DEFAULT_ADS_ENABLED: bool = true
const DEFAULT_UNLIMITED_MATCHES_PROMO: bool = false
const AD_CONFIG_RESUMED_REFRESH_SEC: float = 900.0
const AD_CONFIG_MIN_VALID_UNIX: int = 1700000000
const MATCH_BANNER_AD_UNIT_ID: String = "ca-app-pub-7323450546679743/9404452927"

var ads_enabled: bool = DEFAULT_ADS_ENABLED
var unlimited_matches_promo: bool = DEFAULT_UNLIMITED_MATCHES_PROMO
var ad_banner_enabled: bool = true
var ad_interstitial_enabled: bool = true
var ad_rewarded_enabled: bool = true
var ad_app_open_enabled: bool = true
var ad_auto_enable_after_unix: int = 0
var promo_end_unix: int = 0
var min_version_code_for_ads: int = 0
var _ad_config_fetch_started: bool = false
var _ad_config_fetch_in_flight: bool = false
var _ad_config_last_fetch_unix: float = 0.0
var _ad_config_last_success_unix: float = 0.0
var _ad_config_last_ads_state: bool = DEFAULT_ADS_ENABLED
var _ad_config_last_promo_state: bool = DEFAULT_UNLIMITED_MATCHES_PROMO
var _is_network_verified: bool = false
var _network_recovery_timer: Timer = null
const OFFLINE_FREE_MATCH_ALLOWANCE: int = 2
var offline_matches_since_last_online: int = 0

# --- HYBRID INTERSTITIAL PACING & REWARDED OPTIMIZATION (REMOTE-TUNABLE) ---
const DEFAULT_INTERSTITIAL_GRACE_MATCHES: int = 3
const DEFAULT_INTERSTITIAL_EVERY_N_MATCHES: int = 3
const DEFAULT_INTERSTITIAL_MIN_INTERVAL_SEC: float = 120.0
const DEFAULT_INTERSTITIAL_REWARDED_SHIELD_SEC: float = 90.0
const DEFAULT_REWARDED_COIN_AMOUNT: int = 100
const DEFAULT_POST_MATCH_REWARD_MULTIPLIER: int = 3
const DEFAULT_APP_OPEN_MIN_BG_SEC: float = 45.0
const DEFAULT_APP_OPEN_MIN_INTERVAL_SEC: float = 120.0
const DEFAULT_APP_OPEN_FULLSCREEN_SHIELD_SEC: float = 90.0
const DEFAULT_APP_OPEN_GRACE_MATCHES: int = 2
const DEFAULT_APP_OPEN_MAX_PER_SESSION: int = 3
const APP_OPEN_AD_EXPIRY_SEC: float = 14100.0 # 3h55m (Google expires App Open ads at 4h)

var interstitial_grace_matches: int = DEFAULT_INTERSTITIAL_GRACE_MATCHES
var interstitial_every_n_matches: int = DEFAULT_INTERSTITIAL_EVERY_N_MATCHES
var interstitial_min_interval_sec: float = DEFAULT_INTERSTITIAL_MIN_INTERVAL_SEC
var interstitial_rewarded_shield_sec: float = DEFAULT_INTERSTITIAL_REWARDED_SHIELD_SEC
var app_open_min_bg_sec: float = DEFAULT_APP_OPEN_MIN_BG_SEC
var app_open_min_interval_sec: float = DEFAULT_APP_OPEN_MIN_INTERVAL_SEC
var app_open_fullscreen_shield_sec: float = DEFAULT_APP_OPEN_FULLSCREEN_SHIELD_SEC
var app_open_grace_matches: int = DEFAULT_APP_OPEN_GRACE_MATCHES
var app_open_max_per_session: int = DEFAULT_APP_OPEN_MAX_PER_SESSION
var rewarded_coin_amount: int = DEFAULT_REWARDED_COIN_AMOUNT
var post_match_reward_multiplier: int = DEFAULT_POST_MATCH_REWARD_MULTIPLIER
var post_match_2x_enabled: bool = true
var daily_login_2x_enabled: bool = true
var ad_max_content_rating: String = "T"
var last_interstitial_shown_time: float = 0.0
var last_rewarded_completed_time: float = 0.0
var last_app_open_shown_time: float = 0.0
var session_interstitials_shown: int = 0
var session_app_open_shown: int = 0

# --- LIGHTWEIGHT PRIVACY-COMPLIANT GAMEPLAY ANALYTICS (BATCHED, EPHEMERAL SID, ZERO PII) ---
var analytics_enabled: bool = true
var notifications_enabled: bool = true
var notification_permission_asked: bool = false
const FIXTURES_API_URL: String = "https://www.ebstudyo.com/api/fixtures.php?scope=upcoming&limit=120"
const NOTIF_FIXTURES_REFRESH_SEC: float = 21600.0 # 6 hours
var _notif_fixtures_cache: Array = []
var _notif_fixtures_last_fetch_unix: float = 0.0
var _notif_fixtures_fetch_in_flight: bool = false
var _notif_last_scheduled_signature: String = ""
const MAX_ANALYTICS_QUEUE: int = 40
const ANALYTICS_FLUSH_BATCH_SIZE: int = 12
const ANALYTICS_FLUSH_INTERVAL_SEC: float = 90.0
var _analytics_session_id: String = ""
var _analytics_session_start_unix: float = 0.0
var _analytics_session_matches: int = 0
var _analytics_session_rewarded: int = 0
var _analytics_queue: Array = []
var _analytics_flush_in_flight: bool = false
var _analytics_flush_timer: Timer = null

# --- PROGRESSION & ADS ---
var ad_credits: int = 0
var last_rewarded_ad_time: float = 0.0
const REWARDED_AD_COOLDOWN_SEC: float = 120.0
var rewarded_ad_cooldown_sec: float = REWARDED_AD_COOLDOWN_SEC
var last_free_gift_time: float = 0.0
const FREE_GIFT_COOLDOWN_SEC: float = 300.0 # 5 minutes cooldown for ad-free +50 coin gift (no daily cap)
var free_gift_cooldown_sec: float = FREE_GIFT_COOLDOWN_SEC
const FREE_GIFT_COIN_AMOUNT: int = 50
const WHEEL_EXTRA_COOLDOWN_SEC: float = 1800.0 # 30 minutes cooldown between the 3 extra free wheel spins
var wheel_extra_cooldown_sec: float = WHEEL_EXTRA_COOLDOWN_SEC
var lucky_wheel_last_spin_time: float = 0.0

func _parse_iso_utc_to_unix(iso_str: String) -> int:
	var clean = iso_str.strip_edges()
	if clean == "":
		return 0
	if clean.ends_with("Z") or clean.ends_with("z"):
		clean = clean.substr(0, clean.length() - 1)
	var unix_ts = int(Time.get_unix_time_from_datetime_string(clean))
	if unix_ts <= AD_CONFIG_MIN_VALID_UNIX:
		return 0
	return unix_ts

func is_ads_enabled() -> bool:
	if OS.get_name() == "Web" or is_automation_mode:
		return false
	if min_version_code_for_ads > 0 and CURRENT_VERSION_CODE < min_version_code_for_ads:
		return false
	if ads_enabled:
		return true
	if ad_auto_enable_after_unix > AD_CONFIG_MIN_VALID_UNIX and int(Time.get_unix_time_from_system()) >= ad_auto_enable_after_unix:
		return true
	return false

func is_banner_ads_enabled() -> bool:
	return is_ads_enabled() and ad_banner_enabled and not is_premium and not is_ad_free

func is_interstitial_ads_enabled() -> bool:
	return is_ads_enabled() and ad_interstitial_enabled and not is_premium and not is_ad_free

func is_rewarded_ads_enabled() -> bool:
	return is_ads_enabled() and ad_rewarded_enabled

func is_app_open_ads_enabled() -> bool:
	return is_ads_enabled() and ad_app_open_enabled and not is_premium and not is_ad_free

func is_unlimited_matches_promo_active() -> bool:
	if is_ads_enabled():
		return false
	if not unlimited_matches_promo:
		return false
	if promo_end_unix > AD_CONFIG_MIN_VALID_UNIX and int(Time.get_unix_time_from_system()) >= promo_end_unix:
		return false
	return true

func get_rewarded_ad_cooldown_left() -> float:
	var now = Time.get_unix_time_from_system()
	var elapsed = now - last_rewarded_ad_time
	if elapsed < rewarded_ad_cooldown_sec:
		return max(0.0, rewarded_ad_cooldown_sec - elapsed)
	return 0.0

func is_rewarded_ad_ready() -> bool:
	return get_rewarded_ad_cooldown_left() <= 0.0

func mark_rewarded_ad_completed(apply_shop_cooldown: bool = false) -> void:
	var now = Time.get_unix_time_from_system()
	last_rewarded_completed_time = now
	if apply_shop_cooldown:
		last_rewarded_ad_time = now

func get_free_gift_cooldown_left() -> float:
	var now = Time.get_unix_time_from_system()
	var elapsed = now - last_free_gift_time
	if elapsed < free_gift_cooldown_sec:
		return max(0.0, free_gift_cooldown_sec - elapsed)
	return 0.0

func is_free_gift_ready() -> bool:
	return get_free_gift_cooldown_left() <= 0.0

func claim_free_gift_coins() -> int:
	if not is_free_gift_ready():
		return 0
	ad_credits += FREE_GIFT_COIN_AMOUNT
	last_free_gift_time = Time.get_unix_time_from_system()
	save_progression()
	return FREE_GIFT_COIN_AMOUNT

func get_wheel_extra_cooldown_left() -> float:
	if lucky_wheel_last_spin_time <= 0.0:
		return 0.0
	var now = Time.get_unix_time_from_system()
	var elapsed = now - lucky_wheel_last_spin_time
	if elapsed < wheel_extra_cooldown_sec:
		return max(0.0, wheel_extra_cooldown_sec - elapsed)
	return 0.0

func is_wheel_extra_spin_ready() -> bool:
	return get_wheel_extra_cooldown_left() <= 0.0

func award_post_match_coins(home_score: int, away_score: int) -> Dictionary:
	var base_coins: int = 5
	var total_goals: int = max(0, home_score + away_score)
	var goal_coins: int = total_goals * 5
	var fav_won: bool = false
	if favorite_team != "":
		if (is_team_match(home_team_name, favorite_team) and home_score > away_score) or (is_team_match(away_team_name, favorite_team) and away_score > home_score):
			fav_won = true
	var fav_coins: int = 10 if fav_won else 0
	var total_earned: int = base_coins + goal_coins + fav_coins
	ad_credits += total_earned
	save_progression()
	return {
		"base": base_coins,
		"goals_count": total_goals,
		"goals_coins": goal_coins,
		"fav_win": fav_won,
		"fav_coins": fav_coins,
		"total": total_earned
	}

const BALL_SKINS: Array = ["default", "gold", "neon", "chrome", "lava", "ice", "obsidian"]
var unlocked_ball_skins: Array = ["default"]
var equipped_ball_skin: String = "default"
var unlocked_hats: Array = []
var equipped_hat: String = "none" # "none", "kings_crown", "queens_crown"
var favorite_team: String = ""
var player_name: String = ""
var play_games_player_id: String = ""
var login_method: String = ""
var matches_played_since_prompt: int = 0
var lifetime_matches_played: int = 0
var interstitial_return_counter: int = 0
var came_from_completed_match: bool = false
var is_premium: bool = false
var is_ad_free: bool = false
var is_ad_free_iap_owned: bool = false
const AD_FREE_COIN_COST: int = 10000
const AD_FREE_PRODUCT_ID: String = "ad_free_unlock"
var premium_price_formatted: String = ""
var premium_price_currency_code: String = ""
var premium_price_amount_micros: int = 0
var premium_price_source_region: String = ""
var ad_free_price_formatted: String = ""
var ad_free_price_currency_code: String = ""
var ad_free_price_amount_micros: int = 0
var ad_free_price_source_region: String = ""
var home_selected: bool = true
var away_selected: bool = true
var last_selected_league_home: int = 1
var last_selected_league_away: int = 1
var custom_player_names: Dictionary = {}
var unlocked_achievements: Array = []
var favorite_team_goals_scored: int = 0
const CURRENT_GAME_VERSION: String = "1.2.6"
const CURRENT_VERSION_CODE: int = 47
const VERSION_CHECK_URL: String = "https://www.ebstudyo.com/api/version.json"
const COSMETICS_CATALOG_URL: String = "https://www.ebstudyo.com/api/cosmetics.json"
const GAMES_CATALOG_URL: String = "https://www.ebstudyo.com/api/games.json"
const AD_CONFIG_URL: String = "https://www.ebstudyo.com/api/ad_config.json"
const TELEMETRY_URL: String = "https://www.ebstudyo.com/api/telemetry.php"
const REMOTE_CACHE_DIR: String = "user://remote_cache"
const PLAY_STORE_URL: String = "https://play.google.com/store/apps/details?id=com.ebstudyo.bolgol"
var last_tutorial_version: String = ""
var tutorial_completed: bool = false

const SHARE_REWARD_COINS: int = 500
const SHARE_REWARD_COOLDOWN_SEC: float = 432000.0 # 5 days (5 * 86400s)
var last_share_reward_time: float = 0.0

const AUTO_LEADERBOARD_SYNC_INTERVAL_SEC: float = 600.0 # 10 min throttle
const AUTO_LEADERBOARD_SYNC_EVERY_N_MATCHES: int = 3
var last_synced_fav_goals: int = -1
var last_synced_fav_team: String = ""
var last_auto_leaderboard_sync_ts: float = 0.0
var _matches_since_leaderboard_sync: int = 0
var _leaderboard_sync_in_flight: bool = false

signal update_available_detected(version_name: String, store_url: String)
signal remote_cosmetics_updated()
signal remote_games_updated()
signal remote_asset_downloaded(asset_key: String)
signal ad_config_updated(ads_active: bool, promo_active: bool)
signal network_restored()

var update_check_started: bool = false
var update_available: bool = false
var latest_remote_version_name: String = ""
var latest_remote_version_code: int = 0
var latest_store_url: String = PLAY_STORE_URL
var update_notice_dismissed_this_session: bool = false

var _remote_cosmetics_fetch_started: bool = false
var _remote_games_fetch_started: bool = false
var remote_cosmetics_loaded: bool = false
var remote_games_loaded: bool = false
var first_install_ping_sent: bool = false
var _startup_telemetry_sent: bool = false
var dynamic_skins_catalog: Array = []
var dynamic_hats_catalog: Array = []
var dynamic_hats_map: Dictionary = {}
var remote_theme_names: Dictionary = {}
var remote_team_badge_urls: Dictionary = {}
var remote_games_catalog: Array = []
var remote_studio_url: String = "https://www.ebstudyo.com/"
var _remote_texture_cache: Dictionary = {}
var _remote_downloads_in_flight: Dictionary = {}
static var remote_skin_styles: Dictionary = {}

# --- DAILY QUESTS, LUCKY WHEEL, RETENTION STREAKS & MATCH ECONOMY ---
var daily_date: String = ""
var lucky_wheel_free_spins_used: int = 0
var lucky_wheel_ad_spins_used: int = 0
var lucky_wheel_pending_ad_spins: int = 0
var daily_quests: Array = []
var daily_free_matches_used: int = 0
const DAILY_FREE_MATCH_LIMIT: int = 5
const MATCH_TOKEN_COST: int = 50

# --- MATCH PREDICTION STREAK & 7-DAY DAILY CHECK-IN ---
var current_prediction: String = "" # "", "home", "draw", "away"
var prediction_streak: int = 0
var best_prediction_streak: int = 0
var total_predictions_won: int = 0
var login_streak: int = 0
var last_login_reward_date: String = ""
const DAILY_LOGIN_REWARDS: Array = [50, 75, 100, 150, 200, 300, 500]
var rating_completed: bool = false
var rating_prompt_count: int = 0
var last_rating_prompt_date: String = ""
var last_match_total_goals: int = 0
var last_match_was_win: bool = false
var rating_feedback_log: Array = []
var _progression_loaded: bool = false
const HOT_DERBIES: Array = [
	["GALATA FK", "FENER FK"],
	["R. MADRID", "BARSELONA SC"],
	["LIVERPOOL SC", "MANCHESTER C."],
	["BEŞIKTAŞ FK", "TRABZON FK"],
	["MÜNIH B.", "DORTMUND BV"],
	["MILAN SC", "INTER M."],
	["ARSENAL SC", "CHELSEA FC"],
	["MANCHESTER U.", "LIVERPOOL SC"],
	["PARIS SC", "R. MADRID"],
	["GALATA FK", "BEŞIKTAŞ FK"],
	["FENER FK", "TRABZON FK"],
	["A. MADRID", "R. MADRID"],
	["JUVE SC", "INTER M."],
	["TÜRKİYE", "ALMANYA"],
	["BREZİLYA", "ARJANTİN"],
	["FRANSA", "İNGİLTERE"],
	["İSPANYA", "PORTEKİZ"],
	["INTER MIAMI", "NASSR SC"],
	["BARSELONA SC", "MÜNIH B."],
	["GALATA FK", "LIVERPOOL SC"]
]

func evaluate_match_prediction(home_score: int, away_score: int) -> Dictionary:
	var picked = current_prediction
	current_prediction = ""
	if picked == "":
		return {"picked": false, "won": false, "streak": prediction_streak, "best_streak": best_prediction_streak, "bonus_coins": 0}
	var actual = "draw"
	if home_score > away_score:
		actual = "home"
	elif away_score > home_score:
		actual = "away"
	var won = (picked == actual)
	var bonus = 0
	if won:
		prediction_streak += 1
		total_predictions_won += 1
		if prediction_streak > best_prediction_streak:
			best_prediction_streak = prediction_streak
		bonus = 25 + min(prediction_streak - 1, 5) * 15
		ad_credits += bonus
	else:
		prediction_streak = 0
	save_progression()
	return {
		"picked": true,
		"pick": picked,
		"won": won,
		"streak": prediction_streak,
		"best_streak": best_prediction_streak,
		"bonus_coins": bonus
	}

func _get_yesterday_date_string() -> String:
	var yesterday_unix = int(Time.get_unix_time_from_system()) - 86400
	var dt = Time.get_datetime_dict_from_unix_time(yesterday_unix)
	return "%04d-%02d-%02d" % [int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1))]

func can_claim_daily_login_reward() -> bool:
	if is_automation_mode:
		return false
	var today = Time.get_date_string_from_system()
	return last_login_reward_date != today

func get_next_login_streak_day() -> int:
	var today = Time.get_date_string_from_system()
	if last_login_reward_date == today:
		return clampi(login_streak, 1, DAILY_LOGIN_REWARDS.size())
	if last_login_reward_date == _get_yesterday_date_string():
		return (login_streak % DAILY_LOGIN_REWARDS.size()) + 1
	return 1

func claim_daily_login_reward(multiplier: int = 1) -> Dictionary:
	if not can_claim_daily_login_reward():
		return {"claimed": false, "day": clampi(login_streak, 1, DAILY_LOGIN_REWARDS.size()), "coins": 0}
	var next_day = get_next_login_streak_day()
	var safe_mult = clampi(multiplier, 1, 2)
	var reward_coins = int(DAILY_LOGIN_REWARDS[next_day - 1]) * safe_mult
	login_streak = next_day
	last_login_reward_date = Time.get_date_string_from_system()
	ad_credits += reward_coins
	save_progression()
	return {"claimed": true, "day": next_day, "coins": reward_coins, "multiplier": safe_mult}

func pick_next_hot_derby() -> Dictionary:
	var valid_pairs: Array = []
	for pair in HOT_DERBIES:
		var h = str(pair[0])
		var a = str(pair[1])
		if TEAMS.has(h) and TEAMS.has(a):
			if not ((h == home_team_name and a == away_team_name) or (h == away_team_name and a == home_team_name)):
				valid_pairs.append([h, a])
	if valid_pairs.is_empty():
		var keys = TEAMS.keys()
		if keys.size() >= 2:
			var idx1 = randi() % keys.size()
			var idx2 = (idx1 + 1 + (randi() % (keys.size() - 1))) % keys.size()
			return {"home": str(keys[idx1]), "away": str(keys[idx2])}
		return {"home": home_team_name, "away": away_team_name}
	var chosen = valid_pairs[randi() % valid_pairs.size()]
	return {"home": str(chosen[0]), "away": str(chosen[1])}

func has_match_right() -> bool:
	if is_premium or is_unlimited_matches_promo_active():
		return true
	check_daily_reset()
	if daily_free_matches_used < DAILY_FREE_MATCH_LIMIT:
		return true
	return ad_credits >= MATCH_TOKEN_COST

func get_remaining_free_matches() -> int:
	if is_premium or is_unlimited_matches_promo_active():
		return 999
	check_daily_reset()
	return max(0, DAILY_FREE_MATCH_LIMIT - daily_free_matches_used)

func consume_match_right() -> bool:
	if is_premium or is_unlimited_matches_promo_active():
		return true
	check_daily_reset()
	if daily_free_matches_used < DAILY_FREE_MATCH_LIMIT:
		daily_free_matches_used += 1
		save_progression()
		return true
	elif ad_credits >= MATCH_TOKEN_COST:
		ad_credits -= MATCH_TOKEN_COST
		save_progression()
		return true
	return false

const EUROZONE_REGIONS := [
	"AD", "AT", "BE", "CY", "DE", "EE", "ES", "FI", "FR", "GR",
	"HR", "IE", "IT", "LT", "LU", "LV", "MC", "MT", "NL", "PT",
	"SI", "SK", "SM", "VA"
]

# Live Google Play Console regional pricing table for 'premium_unlock' (buy-elite-club, 174 regions).
# Authoritative source when Google Play Billing is offline or on PC/Web; overridden on Android as soon
# as BillingClient.query_product_details_response returns the user's live Google Play Store account price.
const REGION_FALLBACK_PRICES := {
	"AE": {"formatted": "3.79 AED", "currency": "AED", "micros": 3790000},
	"AG": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"AL": {"formatted": "$1.19", "currency": "USD", "micros": 1190000},
	"AM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"AO": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"AR": {"formatted": "1,100 ARS", "currency": "ARS", "micros": 1100000000},
	"AT": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"AU": {"formatted": "A$1.59", "currency": "AUD", "micros": 1590000},
	"AW": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"AZ": {"formatted": "1.69 AZN", "currency": "AZN", "micros": 1690000},
	"BA": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"BD": {"formatted": "150 BDT", "currency": "BDT", "micros": 150000000},
	"BE": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"BF": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"BG": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"BH": {"formatted": "$1.09", "currency": "USD", "micros": 1090000},
	"BJ": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"BM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"BO": {"formatted": "11.99 BOB", "currency": "BOB", "micros": 11990000},
	"BR": {"formatted": "R$ 5,49", "currency": "BRL", "micros": 5490000},
	"BS": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"BW": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"BY": {"formatted": "$1.19", "currency": "USD", "micros": 1190000},
	"BZ": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"CA": {"formatted": "CA$1.39", "currency": "CAD", "micros": 1390000},
	"CD": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"CF": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"CG": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"CH": {"formatted": "0.80 CHF", "currency": "CHF", "micros": 800000},
	"CI": {"formatted": "700.00 XOF", "currency": "XOF", "micros": 700000000},
	"CL": {"formatted": "1,200 CLP", "currency": "CLP", "micros": 1200000000},
	"CM": {"formatted": "700.00 XAF", "currency": "XAF", "micros": 700000000},
	"CO": {"formatted": "3,500 COP", "currency": "COP", "micros": 3500000000},
	"CR": {"formatted": "440.00 CRC", "currency": "CRC", "micros": 440000000},
	"CV": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"CY": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"CZ": {"formatted": "26,99 Kč", "currency": "CZK", "micros": 26990000},
	"DE": {"formatted": "€0,99", "currency": "EUR", "micros": 990000},
	"DJ": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"DK": {"formatted": "8,00 kr", "currency": "DKK", "micros": 8000000},
	"DM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"DO": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"DZ": {"formatted": "125.00 DZD", "currency": "DZD", "micros": 125000000},
	"EC": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"EE": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"EG": {"formatted": "59.99 EGP", "currency": "EGP", "micros": 59990000},
	"ER": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"ES": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"ET": {"formatted": "150.00 ETB", "currency": "ETB", "micros": 150000000},
	"FI": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"FJ": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"FM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"FR": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"GA": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"GB": {"formatted": "£0.89", "currency": "GBP", "micros": 890000},
	"GD": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"GE": {"formatted": "3.00 GEL", "currency": "GEL", "micros": 3000000},
	"GH": {"formatted": "15.00 GHS", "currency": "GHS", "micros": 15000000},
	"GI": {"formatted": "£0.79", "currency": "GBP", "micros": 790000},
	"GM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"GN": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"GR": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"GT": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"GW": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"HK": {"formatted": "HK$8.00", "currency": "HKD", "micros": 8000000},
	"HN": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"HR": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"HT": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"HU": {"formatted": "419 Ft", "currency": "HUF", "micros": 419000000},
	"ID": {"formatted": "18,000 IDR", "currency": "IDR", "micros": 18000000000},
	"IE": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"IL": {"formatted": "3.20 ILS", "currency": "ILS", "micros": 3200000},
	"IN": {"formatted": "₹110.00", "currency": "INR", "micros": 110000000},
	"IQ": {"formatted": "1500.00 IQD", "currency": "IQD", "micros": 1500000000},
	"IS": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"IT": {"formatted": "€0,99", "currency": "EUR", "micros": 990000},
	"JM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"JO": {"formatted": "0.70 JOD", "currency": "JOD", "micros": 700000},
	"JP": {"formatted": "¥170", "currency": "JPY", "micros": 170000000},
	"KE": {"formatted": "100.00 KES", "currency": "KES", "micros": 100000000},
	"KG": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KH": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KN": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KR": {"formatted": "1,500 KRW", "currency": "KRW", "micros": 1500000000},
	"KW": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KY": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"KZ": {"formatted": "490 KZT", "currency": "KZT", "micros": 490000000},
	"LA": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"LB": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"LC": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"LI": {"formatted": "0.90 CHF", "currency": "CHF", "micros": 900000},
	"LK": {"formatted": "325.00 LKR", "currency": "LKR", "micros": 325000000},
	"LR": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"LT": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"LU": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"LV": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"LY": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"MA": {"formatted": "11.99 MAD", "currency": "MAD", "micros": 11990000},
	"MC": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"MD": {"formatted": "$1.19", "currency": "USD", "micros": 1190000},
	"MK": {"formatted": "$1.19", "currency": "USD", "micros": 1190000},
	"ML": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"MM": {"formatted": "2000.00 MMK", "currency": "MMK", "micros": 2000000000},
	"MN": {"formatted": "3570.00 MNT", "currency": "MNT", "micros": 3570000000},
	"MO": {"formatted": "7.99 MOP", "currency": "MOP", "micros": 7990000},
	"MT": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"MU": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"MV": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"MX": {"formatted": "MX$21.00", "currency": "MXN", "micros": 21000000},
	"MY": {"formatted": "4.49 MYR", "currency": "MYR", "micros": 4490000},
	"MZ": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"NA": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"NE": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"NG": {"formatted": "1,430 NGN", "currency": "NGN", "micros": 1430000000},
	"NI": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"NL": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"NO": {"formatted": "12,00 kr", "currency": "NOK", "micros": 12000000},
	"NP": {"formatted": "$1.09", "currency": "USD", "micros": 1090000},
	"NZ": {"formatted": "NZ$2.09", "currency": "NZD", "micros": 2090000},
	"OM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"PA": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"PE": {"formatted": "3.39 PEN", "currency": "PEN", "micros": 3390000},
	"PG": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"PH": {"formatted": "71.00 PHP", "currency": "PHP", "micros": 71000000},
	"PK": {"formatted": "270 PKR", "currency": "PKR", "micros": 270000000},
	"PL": {"formatted": "4,89 zł", "currency": "PLN", "micros": 4890000},
	"PT": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"PY": {"formatted": "5000.00 PYG", "currency": "PYG", "micros": 5000000000},
	"QA": {"formatted": "3.50 QAR", "currency": "QAR", "micros": 3500000},
	"RO": {"formatted": "5,99 lei", "currency": "RON", "micros": 5990000},
	"RS": {"formatted": "149.00 RSD", "currency": "RSD", "micros": 149000000},
	"RU": {"formatted": "85,00 RUB", "currency": "RUB", "micros": 85000000},
	"RW": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SA": {"formatted": "4.29 SAR", "currency": "SAR", "micros": 4290000},
	"SB": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SC": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SE": {"formatted": "12,00 kr", "currency": "SEK", "micros": 12000000},
	"SG": {"formatted": "S$1.48", "currency": "SGD", "micros": 1480000},
	"SI": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"SK": {"formatted": "€1,09", "currency": "EUR", "micros": 1090000},
	"SL": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SM": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"SN": {"formatted": "700.00 XOF", "currency": "XOF", "micros": 700000000},
	"SO": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SR": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"SV": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TC": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TD": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TG": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"TH": {"formatted": "36.00 THB", "currency": "THB", "micros": 36000000},
	"TJ": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TN": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TO": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TR": {"formatted": "₺49,99", "currency": "TRY", "micros": 49990000},
	"TT": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"TW": {"formatted": "NT$35", "currency": "TWD", "micros": 35000000},
	"TZ": {"formatted": "2600.00 TZS", "currency": "TZS", "micros": 2600000000},
	"UA": {"formatted": "54,99 UAH", "currency": "UAH", "micros": 54990000},
	"UG": {"formatted": "$1.19", "currency": "USD", "micros": 1190000},
	"US": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"UY": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"UZ": {"formatted": "13330.00 UZS", "currency": "UZS", "micros": 13330000000},
	"VA": {"formatted": "€0,89", "currency": "EUR", "micros": 890000},
	"VE": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"VG": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"VN": {"formatted": "25,000 VND", "currency": "VND", "micros": 25000000000},
	"VU": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"WS": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"YE": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"ZA": {"formatted": "R 18.99", "currency": "ZAR", "micros": 18990000},
	"ZM": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
	"ZW": {"formatted": "$0.99", "currency": "USD", "micros": 990000},
}

# Teko-Bold.ttf & Teko-SemiBold.ttf now carry proper metrics for ₺, $, €, £, ¥, ₹, zł, Kč, kr, Ft.
# Only strip currency glyphs that are genuinely absent from Teko's cmap and fall back to ISO code.
const UNSUPPORTED_FONT_CURRENCY_CHARS := "฿₦₩₪₫₱₴₽лв"

func _resolve_region_from_timezone(tz_name: String) -> String:
	var tz_l = tz_name.to_lower()
	if tz_l == "":
		return ""
	if "turkey" in tz_l or "istanbul" in tz_l or "trt" == tz_l:
		return "TR"
	if "tashkent" in tz_l or "samarkand" in tz_l or "uzbek" in tz_l:
		return "UZ"
	if "moscow" in tz_l or "yekaterinburg" in tz_l or "novosibirsk" in tz_l or "vladivostok" in tz_l or "kaliningrad" in tz_l or "samara" in tz_l or "krasnoyarsk" in tz_l or "irkutsk" in tz_l or "omsk" in tz_l or "russian" in tz_l:
		return "RU"
	if "almaty" in tz_l or "qyzylorda" in tz_l or "aqtobe" in tz_l or "astana" in tz_l:
		return "KZ"
	if "minsk" in tz_l:
		return "BY"
	if "bishkek" in tz_l:
		return "KG"
	if "berlin" in tz_l or "busingen" in tz_l:
		return "DE"
	if "vienna" in tz_l:
		return "AT"
	if "zurich" in tz_l:
		return "CH"
	if "paris" in tz_l:
		return "FR"
	if "brussels" in tz_l:
		return "BE"
	if "rome" in tz_l:
		return "IT"
	if "madrid" in tz_l:
		return "ES"
	if "mexico_city" in tz_l or "buenos_aires" in tz_l or "bogota" in tz_l or "santiago" in tz_l or "lima" in tz_l:
		return "ES"
	if "lisbon" in tz_l:
		return "PT"
	if "sao_paulo" in tz_l or "brasilia" in tz_l:
		return "BR"
	if "london" in tz_l:
		return "GB"
	if "tokyo" in tz_l:
		return "JP"
	if "seoul" in tz_l:
		return "KR"
	return ""

func resolve_region_from_locale(locale_str: String, tz_name: String = "") -> String:
	var norm = locale_str.strip_edges().replace("-", "_")
	var parts = norm.split("_", false)
	for i in range(1, parts.size()):
		var tok = parts[i].strip_edges().to_upper()
		if tok.length() == 2 and tok >= "AA" and tok <= "ZZ":
			# Validate strictly A-Z letters
			var is_alpha = true
			for ci in range(2):
				var u = tok.unicode_at(ci)
				if u < 65 or u > 90:
					is_alpha = false
					break
			if is_alpha:
				return tok
	var lang_part = parts[0].to_lower() if parts.size() > 0 else ""
	var tz_rc = _resolve_region_from_timezone(tz_name)
	if tz_rc != "":
		return tz_rc
	match lang_part:
		"tr": return "TR"
		"uz": return "UZ"
		"ru": return "RU"
		"be": return "BY"
		"kk": return "KZ"
		"ky": return "KG"
		"it": return "IT"
		"pt": return "PT"
		"es": return "ES"
		"de": return "DE"
		"fr": return "FR"
		"nl": return "NL"
		"pl": return "PL"
		"ja": return "JP"
		"ko": return "KR"
	return "US"

func get_player_region_code() -> String:
	var tz_info = Time.get_time_zone_from_system()
	var tz_name = str(tz_info.get("name", "")) if tz_info is Dictionary else ""
	var tz_bias = int(tz_info.get("bias", 0)) if tz_info is Dictionary else 0
	var rc = resolve_region_from_locale(OS.get_locale(), tz_name)
	# Windows Turkey Standard Time often reports localized/non-IANA tz names with UTC+3 (bias 180) and en_US OS UI
	if rc == "US" and tz_bias == 180 and current_lang == "TR":
		return "TR"
	return rc

func detect_initial_language(locale_str: String = "", tz_name: String = "") -> String:
	var raw_locale = locale_str.strip_edges()
	var caller_supplied_locale = (raw_locale != "")
	if not caller_supplied_locale:
		raw_locale = OS.get_locale()
	var raw_tz = tz_name.strip_edges()
	if raw_tz == "" and not caller_supplied_locale:
		var tz_info = Time.get_time_zone_from_system()
		if tz_info is Dictionary:
			raw_tz = str(tz_info.get("name", ""))
	var norm = raw_locale.replace("-", "_")
	var parts = norm.split("_", false)
	var lang_part = parts[0].to_lower() if parts.size() > 0 else ""
	match lang_part:
		"tr", "az": return "TR"
		"uz": return "UZB"
		"ru", "be": return "RUS"
		"de", "lb": return "DEU"
		"fr": return "FRA"
		"es": return "ESP"
		"pt": return "POR"
		"it": return "ITA"
	var tz_rc = _resolve_region_from_timezone(raw_tz)
	var rc = tz_rc if tz_rc != "" else resolve_region_from_locale(raw_locale, raw_tz)
	if lang_part == "en" and rc in ["US", "GB", "CA", "AU", "NZ", "IE", "ZA", "SG", "IN", "PH", "NG", "KE", "GH", "PK", "MY", "JM", "TT", "ZW"]:
		return "ENG"
	if rc in ["TR", "AZ", "CY"]:
		return "TR"
	if rc in ["UZ"]:
		return "UZB"
	if rc in ["RU", "BY", "KZ", "KG", "TJ", "TM", "MD"]:
		return "RUS"
	if rc in ["DE", "AT", "CH", "LI"]:
		return "DEU"
	if rc in ["FR", "BE", "MC", "LU", "SN", "CI", "CM", "ML", "BF", "NE", "TD", "GN", "BJ", "TG", "GA", "CG", "CD", "MG", "HT", "MA", "DZ", "TN", "RE", "GP", "MQ", "GF", "PF", "NC"]:
		return "FRA"
	if rc in ["ES", "MX", "AR", "CO", "CL", "PE", "VE", "EC", "GT", "CU", "BO", "DO", "HN", "PY", "SV", "NI", "CR", "PA", "UY", "PR", "GQ"]:
		return "ESP"
	if rc in ["PT", "BR", "AO", "MZ", "CV", "GW", "ST", "TL"]:
		return "POR"
	if rc in ["IT", "SM", "VA"]:
		return "ITA"
	return "ENG"

func get_region_fallback_price_info(region_code: String) -> Dictionary:
	var rc = region_code.strip_edges().to_upper()
	if REGION_FALLBACK_PRICES.has(rc):
		return REGION_FALLBACK_PRICES[rc]
	if rc in EUROZONE_REGIONS:
		return {"formatted": "€0,99", "currency": "EUR", "micros": 990000}
	return {"formatted": "$0.99", "currency": "USD", "micros": 990000}

func set_play_billing_price(formatted_price: String, currency_code: String = "", amount_micros: int = 0, persist: bool = true) -> void:
	var fp = formatted_price.strip_edges()
	var cc = currency_code.strip_edges().to_upper()
	if fp == "" and amount_micros <= 0:
		return
	if fp == "" and cc != "" and amount_micros > 0:
		var whole_val = float(amount_micros) / 1000000.0
		fp = "%.2f %s" % [whole_val, cc]
	premium_price_formatted = fp
	premium_price_currency_code = cc
	premium_price_amount_micros = amount_micros
	premium_price_source_region = get_player_region_code()
	if persist and Engine.has_singleton("GodotGooglePlayBilling"):
		save_progression(false)

func _sanitize_price_for_font(raw_price: String, currency_code: String) -> String:
	var s = raw_price.strip_edges()
	if s == "":
		return ""
	# Normalize non-breaking / narrow spaces from Google Play ICU price formatting into standard spaces
	s = s.replace("\u00A0", " ").replace("\u202F", " ").replace("\u2009", " ").replace("\u2007", " ")
	# Strip bidi isolate/directional marks that ICU may inject around currency symbols
	for mark in ["\u200E", "\u200F", "\u202A", "\u202B", "\u202C", "\u2066", "\u2067", "\u2068", "\u2069"]:
		s = s.replace(mark, "")
	var has_unsupported = false
	var cleaned = ""
	for i in range(s.length()):
		var ch = s.substr(i, 1)
		if UNSUPPORTED_FONT_CURRENCY_CHARS.find(ch) != -1:
			has_unsupported = true
		else:
			cleaned += ch
	cleaned = cleaned.strip_edges()
	while "  " in cleaned:
		cleaned = cleaned.replace("  ", " ")
	var cc = currency_code.strip_edges().to_upper()
	if has_unsupported and cc != "":
		if not cleaned.ends_with(cc) and not cleaned.begins_with(cc):
			return (cleaned + " " + cc).strip_edges()
		return cleaned
	return cleaned

func get_premium_price_amount_only() -> String:
	var fp = get_formatted_premium_price()
	var cc = get_premium_currency_code().strip_edges().to_upper()
	if cc == "":
		return fp
	var amt = fp.strip_edges()
	if amt.ends_with(" " + cc):
		amt = amt.substr(0, amt.length() - cc.length() - 1).strip_edges()
	elif amt.begins_with(cc + " "):
		amt = amt.substr(cc.length() + 1).strip_edges()
	return amt if amt != "" else fp

func get_premium_currency_code() -> String:
	if premium_price_currency_code != "":
		return premium_price_currency_code
	var info = get_region_fallback_price_info(get_player_region_code())
	return str(info.get("currency", "USD"))

func get_formatted_premium_price() -> String:
	# Strictly region-bound (Google Play Billing product details first, then Play Console 174-region table).
	if premium_price_formatted != "":
		return _sanitize_price_for_font(premium_price_formatted, get_premium_currency_code())
	var info = get_region_fallback_price_info(get_player_region_code())
	var fb_price = str(info.get("formatted", "$0.99"))
	var fb_cc = str(info.get("currency", "USD"))
	return _sanitize_price_for_font(fb_price, fb_cc)

func is_skin_unlocked(skin_id: String) -> bool:
	return is_premium or (skin_id in unlocked_ball_skins)

func is_hat_unlocked(hat_id: String) -> bool:
	return is_premium or (hat_id in unlocked_hats)

func set_premium(val: bool):
	is_premium = val
	save_progression()

func has_no_ads() -> bool:
	return is_premium or is_ad_free

func set_ad_free(val: bool, from_iap: bool = false):
	is_ad_free = val
	if from_iap:
		is_ad_free_iap_owned = val
	if val:
		remove_all_banners()
	save_progression()

func buy_ad_free_with_coins() -> bool:
	if has_no_ads():
		return false
	if ad_credits < AD_FREE_COIN_COST:
		return false
	ad_credits -= AD_FREE_COIN_COST
	is_ad_free = true
	is_ad_free_iap_owned = false
	remove_all_banners()
	save_progression(true)
	return true

func _round_ad_free_psych_price(raw_val: float, elite_val: float, is_integer_currency: bool) -> float:
	if is_integer_currency:
		var cand: float = 0.0
		if raw_val >= 1000.0:
			cand = max(99.0, floor((raw_val + 50.0) / 100.0) * 100.0 - 1.0)
		elif raw_val >= 100.0:
			cand = max(9.0, floor((raw_val + 5.0) / 10.0) * 10.0 - 1.0)
		else:
			cand = max(1.0, round(raw_val))
		if cand >= elite_val and elite_val > 10.0:
			cand = max(1.0, floor(raw_val))
		return cand
	var rounded: float = 0.0
	if raw_val >= 25.0:
		# Round to nearest x9.99 (e.g. 49.99 * 0.8 = 39.992 -> 39.99)
		var base_ten = floor(raw_val / 10.0) * 10.0
		var opt_low = max(9.99, base_ten - 0.01)
		var opt_mid = base_ten + 9.99
		rounded = opt_low if abs(raw_val - opt_low) <= abs(raw_val - opt_mid) else opt_mid
		if rounded >= elite_val:
			rounded = opt_low
	elif raw_val >= 10.0:
		rounded = floor(raw_val) + 0.99
		if rounded >= elite_val:
			rounded = max(0.99, floor(raw_val) - 0.01)
	else:
		rounded = max(0.49, floor((raw_val - 0.09) * 10.0 + 0.5) / 10.0 + 0.09)
		if rounded >= elite_val:
			rounded = max(0.49, snappedf(elite_val - 0.10, 0.01))
	return rounded

func _format_price_like_template(amount: float, template_formatted: String, currency_code: String) -> String:
	var tmpl = template_formatted.strip_edges()
	var uses_comma_dec = ("," in tmpl) and not ("." in tmpl)
	# Detect whether template has decimal digits (e.g. .99 or ,99) vs integer currency (1,100 ARS)
	var has_decimals = false
	var dec_idx = max(tmpl.rfind("."), tmpl.rfind(","))
	if dec_idx != -1:
		var tail = ""
		for i in range(dec_idx + 1, tmpl.length()):
			var ch = tmpl.substr(i, 1)
			if ch >= "0" and ch <= "9":
				tail += ch
			else:
				break
		if tail.length() == 2:
			has_decimals = true
	var num_str = ""
	if has_decimals:
		num_str = "%.2f" % amount
		if uses_comma_dec:
			num_str = num_str.replace(".", ",")
	else:
		num_str = str(int(round(amount)))
	# Extract prefix & suffix around the first..last digit in template
	var first_d = -1
	var last_d = -1
	for i in range(tmpl.length()):
		var ch = tmpl.substr(i, 1)
		if ch >= "0" and ch <= "9":
			if first_d == -1:
				first_d = i
			last_d = i
	if first_d != -1 and last_d >= first_d:
		var pref = tmpl.substr(0, first_d)
		var suff = tmpl.substr(last_d + 1)
		return (pref + num_str + suff).strip_edges()
	return ("%s %s" % [num_str, currency_code]).strip_edges()

func get_ad_free_region_fallback_price_info(region_code: String) -> Dictionary:
	var rc = region_code.strip_edges().to_upper()
	if rc == "TR":
		return {"formatted": "₺39,99", "currency": "TRY", "micros": 39990000}
	var elite_info = get_region_fallback_price_info(rc)
	var cc = str(elite_info.get("currency", "USD"))
	var elite_micros = int(elite_info.get("micros", 990000))
	var elite_val = float(elite_micros) / 1000000.0
	var raw_val = elite_val * 0.80
	var tmpl = str(elite_info.get("formatted", "$0.99"))
	var is_int_curr = not (("." in tmpl and tmpl.length() - tmpl.rfind(".") <= 4) or ("," in tmpl and tmpl.length() - tmpl.rfind(",") <= 4 and elite_val < 100.0))
	if cc in ["JPY", "KRW", "CLP", "COP", "IDR", "VND", "HUF", "TWD", "ISK", "KZT", "IQD", "ARS", "BDT", "PKR", "LKR", "NGN", "TZS", "UGX", "RWF", "MMK", "KHR", "LAK"]:
		is_int_curr = true
	var psych_val = _round_ad_free_psych_price(raw_val, elite_val, is_int_curr)
	var formatted = _format_price_like_template(psych_val, tmpl, cc)
	return {"formatted": formatted, "currency": cc, "micros": int(round(psych_val * 1000000.0))}

func set_ad_free_play_billing_price(formatted_price: String, currency_code: String = "", amount_micros: int = 0, persist: bool = true) -> void:
	var fp = formatted_price.strip_edges()
	var cc = currency_code.strip_edges().to_upper()
	if fp == "" and amount_micros <= 0:
		return
	if fp == "" and cc != "" and amount_micros > 0:
		fp = "%.2f %s" % [float(amount_micros) / 1000000.0, cc]
	ad_free_price_formatted = fp
	ad_free_price_currency_code = cc
	ad_free_price_amount_micros = amount_micros
	ad_free_price_source_region = get_player_region_code()
	if persist and Engine.has_singleton("GodotGooglePlayBilling"):
		save_progression(false)

func get_ad_free_currency_code() -> String:
	if ad_free_price_currency_code != "":
		return ad_free_price_currency_code
	var info = get_ad_free_region_fallback_price_info(get_player_region_code())
	return str(info.get("currency", "USD"))

func get_formatted_ad_free_price() -> String:
	if ad_free_price_formatted != "":
		return _sanitize_price_for_font(ad_free_price_formatted, get_ad_free_currency_code())
	var info = get_ad_free_region_fallback_price_info(get_player_region_code())
	return _sanitize_price_for_font(str(info.get("formatted", "$0.79")), str(info.get("currency", "USD")))

# --- GOOGLE PLAY GAMES & ACHIEVEMENTS ---
var play_games_sign_in_client: Node = null
var play_games_achievements_client: Node = null
var play_games_leaderboards_client: Node = null
var play_games_players_client: Node = null
var play_games_snapshots_client: Node = null

const CLOUD_SNAPSHOT_NAME: String = "bolgol_account_save_v1"
signal cloud_save_restored
signal account_identity_changed
var _last_cloud_sync_msec: int = 0
var _last_auth_trigger_msec: int = 0
var _cloud_load_pending_overwrite: bool = false
var _pending_account_link_restore: bool = false
var _cloud_initial_check_done: bool = false

const ACHIEVEMENTS = {
	"FIRST_WIN": {
		"id": "CgkI2eP165kXEAIQAQ",
		"title": {"TR": "İlk Galibiyet", "ENG": "First Victory", "ESP": "Primera Victoria", "POR": "Primeira Vitória", "ITA": "Prima Vittoria", "RUS": "Первая победа", "UZB": "Birinchi g'alaba", "DEU": "Erster Sieg", "FRA": "Première victoire"},
		"desc": {"TR": "İlk maçını kazan", "ENG": "Win your first match", "ESP": "Gana tu primer partido", "POR": "Vença sua primeira partida", "ITA": "Vinci la tua prima partita", "RUS": "Выиграй свой первый матч", "UZB": "Birinchi o'yiningda g'alaba qozon", "DEU": "Gewinne dein erstes Spiel", "FRA": "Remporte ton premier match"}
	},
	"CLEAN_SHEET": {
		"id": "CgkI2eP165kXEAIQAg",
		"title": {"TR": "Gol Yemeden", "ENG": "Clean Sheet", "ESP": "Valla Invicta", "POR": "Sem Sofrer Golos", "ITA": "Porta Inviolata", "RUS": "Сухая победа", "UZB": "Quruq o'yin", "DEU": "Zu Null", "FRA": "Cage inviolée"},
		"desc": {"TR": "Gol yemeden maç kazan", "ENG": "Win without conceding", "ESP": "Gana sin recibir goles", "POR": "Vença sem sofrer golos", "ITA": "Vinci una partita senza subire gol", "RUS": "Выиграй матч, не пропустив гол", "UZB": "Gol o'tkazmasdan g'alaba qozon", "DEU": "Gewinne ein Spiel ohne Gegentor", "FRA": "Gagne un match sans encaisser de but"}
	},
	"FIVE_GOALS": {
		"id": "CgkI2eP165kXEAIQAw",
		"title": {"TR": "Gol Yağmuru", "ENG": "Goal Rain", "ESP": "Lluvia de Goles", "POR": "Chuva de Golos", "ITA": "Pioggia di Gol", "RUS": "Град голов", "UZB": "Gol yomg'iri", "DEU": "Torregen", "FRA": "Pluie de buts"},
		"desc": {"TR": "Bir maçta 5 veya daha fazla gol at", "ENG": "Score 5+ goals in a match", "ESP": "Anota 5+ goles en un partido", "POR": "Marque 5+ golos numa partida", "ITA": "Segna 5 o più gol in una partita", "RUS": "Забей 5 и более голов за один матч", "UZB": "Bir o'yinda 5 yoki undan ko'p gol ur", "DEU": "Erziele 5+ Tore in einem Spiel", "FRA": "Marque 5 buts ou plus en un match"}
	},
	"HAT_TRICK": {
		"id": "CgkI2eP165kXEAIQBA",
		"title": {"TR": "Hat-Trick", "ENG": "Hat-Trick", "ESP": "Hat-Trick", "POR": "Hat-Trick", "ITA": "Tripletta", "RUS": "Хет-трик", "UZB": "Xet-trik", "DEU": "Hattrick", "FRA": "Triplé"},
		"desc": {"TR": "Aynı oyuncuyla bir maçta 3 gol at", "ENG": "Score 3 goals with the same player", "ESP": "Anota 3 goles con el mismo jugador", "POR": "Marque 3 golos com o mesmo jogador", "ITA": "Segna 3 gol con lo stesso giocatore", "RUS": "Забей 3 гола одним игроком за матч", "UZB": "Bir o'yinda bitta o'yinchi bilan 3 gol ur", "DEU": "Erziele 3 Tore mit demselben Spieler", "FRA": "Marque 3 buts avec le même joueur"}
	},
	"COMEBACK_KING": {
		"id": "CgkI2eP165kXEAIQBQ",
		"title": {"TR": "Geri Dönüş Kralı", "ENG": "Comeback King", "ESP": "Rey de la Remontada", "POR": "Rei da Reviravolta", "ITA": "Re della Rimonta", "RUS": "Король камбэка", "UZB": "Kambek qiroli", "DEU": "Comeback-König", "FRA": "Roi de la remontada"},
		"desc": {"TR": "Geriye düştüğün maçı kazan", "ENG": "Win after trailing behind", "ESP": "Gana tras ir perdiendo", "POR": "Vença após estar a perder", "ITA": "Vinci una partita dopo essere andato sotto", "RUS": "Выиграй матч, уступая по ходу игры", "UZB": "Hisobda ortda qolgan o'yinni yut", "DEU": "Gewinne nach Rückstand", "FRA": "Gagne un match après avoir été mené"}
	},
	"ROYALTY": {
		"id": "CgkI2eP165kXEAIQBg",
		"title": {"TR": "Kraliyet Tacı", "ENG": "Royalty", "ESP": "Realeza", "POR": "Realeza", "ITA": "Corona Reale", "RUS": "Королевский статус", "UZB": "Qirollik toji", "DEU": "Königskrone", "FRA": "Royauté"},
		"desc": {"TR": "Favori takımına bir taç kuşandır", "ENG": "Equip a crown on your favorite team", "ESP": "Equipa una corona a tu equipo", "POR": "Equipe uma coroa na sua equipa", "ITA": "Equipaggia una corona alla tua squadra", "RUS": "Надень корону на любимую команду", "UZB": "Sevimli jamoangga toj kiydir", "DEU": "Rüste dein Lieblingsteam mit einer Krone aus", "FRA": "Équipe ton équipe favorite d'une couronne"}
	},
	"COLLECTOR": {
		"id": "CgkI2eP165kXEAIQBw",
		"title": {"TR": "Koleksiyoncu", "ENG": "Collector", "ESP": "Coleccionista", "POR": "Colecionador", "ITA": "Collezionista", "RUS": "Коллекционер", "UZB": "Kolleksioner", "DEU": "Sammler", "FRA": "Collectionneur"},
		"desc": {"TR": "3 farklı top görünümü aç", "ENG": "Unlock 3 ball skins", "ESP": "Desbloquea 3 balones", "POR": "Desbloqueie 3 bolas", "ITA": "Sblocca 3 aspetti pallone differenti", "RUS": "Открой 3 разных скина мяча", "UZB": "3 xil to'p ko'rinishini och", "DEU": "Schalte 3 Ball-Skins frei", "FRA": "Débloque 3 skins de ballon"}
	},
	"TEN_MATCHES": {
		"id": "CgkI2eP165kXEAIQCA",
		"title": {"TR": "Sadık Futbolcu", "ENG": "Dedicated Player", "ESP": "Jugador Dedicado", "POR": "Jogador Dedicado", "ITA": "Giocatore Fedele", "RUS": "Преданный игрок", "UZB": "Sodiq futbolchi", "DEU": "Treuer Spieler", "FRA": "Joueur fidèle"},
		"desc": {"TR": "10 maç tamamla", "ENG": "Complete 10 matches", "ESP": "Completa 10 partidos", "POR": "Complete 10 partidas", "ITA": "Completa 10 partite", "RUS": "Сыграй 10 матчей", "UZB": "10 ta o'yinni yakunla", "DEU": "Absolviere 10 Spiele", "FRA": "Termine 10 matchs"}
	},
	"FAVORITE_CHAMPION": {
		"id": "CgkI2eP165kXEAIQCQ",
		"title": {"TR": "Sadık Taraftar", "ENG": "True Supporter", "ESP": "Verdadero Hincha", "POR": "Verdadeiro Adepto", "ITA": "Tifoso Autentico", "RUS": "Верный фанат", "UZB": "Sodiq muxlis", "DEU": "Echter Fan", "FRA": "Vrai supporter"},
		"desc": {"TR": "Favori takımınla maç kazan", "ENG": "Win a match with your favorite team", "ESP": "Gana con tu equipo favorito", "POR": "Vença com a sua equipa favorita", "ITA": "Vinci una partita con la tua squadra preferita", "RUS": "Выиграй матч за любимую команду", "UZB": "Sevimli jamoang bilan o'yinda g'alaba qozon", "DEU": "Gewinne ein Spiel mit deinem Lieblingsteam", "FRA": "Gagne un match avec ton équipe favorite"}
	}
}

func init_google_play_services():
	if Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		var gps_autoload = get_node_or_null("/root/GodotPlayGameServices")
		if is_instance_valid(gps_autoload) and gps_autoload.has_method("initialize"):
			gps_autoload.initialize()
		elif gps and gps.has_method("initialize"):
			gps.initialize()
		
		if not play_games_sign_in_client and ResourceLoader.exists("res://addons/GodotPlayGameServices/scripts/sign_in/sign_in_client.gd"):
			var sign_in_script = load("res://addons/GodotPlayGameServices/scripts/sign_in/sign_in_client.gd")
			if sign_in_script:
				play_games_sign_in_client = sign_in_script.new()
				add_child(play_games_sign_in_client)
		if play_games_sign_in_client and not play_games_sign_in_client.user_authenticated.is_connected(_on_global_play_games_authenticated):
			play_games_sign_in_client.user_authenticated.connect(_on_global_play_games_authenticated)
		
		if not play_games_achievements_client and ResourceLoader.exists("res://addons/GodotPlayGameServices/scripts/achievements/achievements_client.gd"):
			var ach_script = load("res://addons/GodotPlayGameServices/scripts/achievements/achievements_client.gd")
			if ach_script:
				play_games_achievements_client = ach_script.new()
				add_child(play_games_achievements_client)
				print("[Global] Google Play Achievements client initialized successfully.")
		
		if not play_games_leaderboards_client and ResourceLoader.exists("res://addons/GodotPlayGameServices/scripts/leaderboards/leaderboards_client.gd"):
			var lead_script = load("res://addons/GodotPlayGameServices/scripts/leaderboards/leaderboards_client.gd")
			if lead_script:
				play_games_leaderboards_client = lead_script.new()
				add_child(play_games_leaderboards_client)
				print("[Global] Google Play Leaderboards client initialized successfully.")

		if not play_games_players_client and ResourceLoader.exists("res://addons/GodotPlayGameServices/scripts/players/players_client.gd"):
			var pl_script = load("res://addons/GodotPlayGameServices/scripts/players/players_client.gd")
			if pl_script:
				play_games_players_client = pl_script.new()
				add_child(play_games_players_client)
				play_games_players_client.current_player_loaded.connect(_on_play_games_current_player_loaded)
				print("[Global] Google Play Players client initialized successfully.")

		if not play_games_snapshots_client and ResourceLoader.exists("res://addons/GodotPlayGameServices/scripts/snapshots/snapshots_client.gd"):
			var snap_script = load("res://addons/GodotPlayGameServices/scripts/snapshots/snapshots_client.gd")
			if snap_script:
				play_games_snapshots_client = snap_script.new()
				add_child(play_games_snapshots_client)
				play_games_snapshots_client.game_loaded.connect(_on_cloud_game_loaded)
				play_games_snapshots_client.game_saved.connect(_on_cloud_game_saved)
				play_games_snapshots_client.conflict_emitted.connect(_on_cloud_conflict)
				print("[Global] Google Play Snapshots client initialized successfully.")

func sign_in_google_play() -> void:
	init_google_play_services()
	if play_games_sign_in_client and play_games_sign_in_client.has_method("sign_in"):
		play_games_sign_in_client.sign_in()
	elif Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		if gps and gps.has_method("signIn"):
			gps.signIn()

func _on_global_play_games_authenticated(is_auth: bool):
	if not is_auth:
		return
	var now_ms = Time.get_ticks_msec()
	if _last_auth_trigger_msec > 0 and (now_ms - _last_auth_trigger_msec) < 1500:
		return
	_last_auth_trigger_msec = now_ms
	if login_method != "google" or play_games_player_id == "":
		_pending_account_link_restore = true
		_cloud_initial_check_done = false
	login_method = "google"
	save_progression(false)
	if play_games_players_client and play_games_players_client.has_method("load_current_player"):
		play_games_players_client.load_current_player(true)
	else:
		load_cloud_save()
	# Safety fallback: if Snapshots API does not respond within 6s (e.g. offline), unlock future cloud saves
	var tree_ref = get_tree()
	if tree_ref:
		tree_ref.create_timer(6.0).timeout.connect(func():
			if login_method == "google" and not _cloud_initial_check_done:
				_cloud_initial_check_done = true
		)

func _on_play_games_current_player_loaded(current_player):
	if current_player == null:
		load_cloud_save()
		return
	var new_id = str(current_player.player_id).strip_edges()
	var new_name = str(current_player.display_name).strip_edges()
	if new_id != "" and play_games_player_id != "" and new_id != play_games_player_id:
		print("[Global] Play Games account switched: ", play_games_player_id, " -> ", new_id)
		_reset_account_bound_state()
		_cloud_load_pending_overwrite = true
		_pending_account_link_restore = true
		_cloud_initial_check_done = false
		play_games_player_id = new_id
		player_name = new_name
		login_method = "google"
		save_stats(false)
		save_progression(false)
		account_identity_changed.emit()
	else:
		if play_games_player_id == "" and new_id != "":
			_pending_account_link_restore = true
		if new_id != "":
			play_games_player_id = new_id
		if new_name != "":
			player_name = new_name
		save_progression(false)
		account_identity_changed.emit()
	load_cloud_save()

func _reset_account_bound_state():
	is_premium = false
	is_ad_free = false
	is_ad_free_iap_owned = false
	match_history = []
	lifetime_matches_played = 0
	matches_played_since_prompt = 0
	favorite_team = ""
	favorite_team_goals_scored = 0
	ad_credits = 0
	unlocked_ball_skins = ["default"]
	equipped_ball_skin = "default"
	unlocked_hats = []
	equipped_hat = "none"
	custom_player_names = {}
	unlocked_achievements = []

func switch_local_account_session(keep_guest: bool = false):
	_reset_account_bound_state()
	play_games_player_id = ""
	player_name = ""
	login_method = "guest" if keep_guest else ""
	_cloud_load_pending_overwrite = true
	_pending_account_link_restore = false
	_cloud_initial_check_done = false
	save_stats(false)
	save_progression(false)
	account_identity_changed.emit()

func _extract_snapshot_bytes(snapshot) -> PackedByteArray:
	if snapshot == null:
		return PackedByteArray()
	var raw_val = null
	if snapshot is Dictionary:
		raw_val = snapshot.get("content", null)
	elif "content" in snapshot:
		raw_val = snapshot.content
	if raw_val == null:
		return PackedByteArray()
	if raw_val is PackedByteArray:
		return raw_val
	if raw_val is Array:
		var out := PackedByteArray()
		out.resize(raw_val.size())
		for i in range(raw_val.size()):
			out[i] = int(raw_val[i]) & 0xFF
		return out
	if raw_val is String:
		return (raw_val as String).to_utf8_buffer()
	return PackedByteArray()

func build_cloud_save_payload() -> Dictionary:
	return {
		"schema": 1,
		"player_id": play_games_player_id,
		"player_name": player_name,
		"match_history": match_history,
		"lifetime_matches_played": lifetime_matches_played,
		"favorite_team": favorite_team,
		"favorite_team_goals_scored": favorite_team_goals_scored,
		"ad_credits": ad_credits,
		"unlocked_ball_skins": unlocked_ball_skins,
		"equipped_ball_skin": equipped_ball_skin,
		"unlocked_hats": unlocked_hats,
		"equipped_hat": equipped_hat,
		"custom_player_names": custom_player_names,
		"unlocked_achievements": unlocked_achievements,
		"is_ad_free": is_ad_free,
		"last_share_reward_time": last_share_reward_time,
		"tutorial_completed": tutorial_completed,
		"prediction_streak": prediction_streak,
		"best_prediction_streak": best_prediction_streak,
		"total_predictions_won": total_predictions_won,
		"login_streak": login_streak,
		"last_login_reward_date": last_login_reward_date,
		"updated_at": int(Time.get_unix_time_from_system())
	}

func _match_entry_signature(m: Variant) -> String:
	if not (m is Dictionary):
		return str(m)
	return "%s|%s|%d|%d|%s" % [
		str(m.get("home", "")),
		str(m.get("away", "")),
		int(m.get("home_score", m.get("score_h", 0))),
		int(m.get("away_score", m.get("score_a", 0))),
		str(m.get("timestamp", m.get("date", "")))
	]

func apply_cloud_save_payload(data: Dictionary, force_overwrite: bool = false) -> bool:
	if not (data is Dictionary) or data.is_empty():
		return false
	var cloud_id = str(data.get("player_id", "")).strip_edges()
	if play_games_player_id != "" and cloud_id != "" and cloud_id != play_games_player_id:
		return false

	var cloud_hist: Array = data.get("match_history", []) if (data.get("match_history") is Array) else []
	var cloud_lifetime: int = max(int(data.get("lifetime_matches_played", 0)), cloud_hist.size())
	var cloud_fav: String = str(data.get("favorite_team", "")).strip_edges()
	var cloud_credits: int = max(0, int(data.get("ad_credits", 0)))
	var cloud_skins: Array = data.get("unlocked_ball_skins", []) if (data.get("unlocked_ball_skins") is Array) else []
	var cloud_hats: Array = data.get("unlocked_hats", []) if (data.get("unlocked_hats") is Array) else []
	var cloud_names: Dictionary = data.get("custom_player_names", {}) if (data.get("custom_player_names") is Dictionary) else {}
	var cloud_ach: Array = data.get("unlocked_achievements", []) if (data.get("unlocked_achievements") is Array) else []

	if force_overwrite:
		match_history = cloud_hist.duplicate(true)
		if match_history.size() > 100:
			match_history = match_history.slice(match_history.size() - 100)
		lifetime_matches_played = max(cloud_lifetime, match_history.size())
		favorite_team = cloud_fav
		ad_credits = cloud_credits
		unlocked_ball_skins = cloud_skins.duplicate()
		if not ("default" in unlocked_ball_skins):
			unlocked_ball_skins.append("default")
		equipped_ball_skin = str(data.get("equipped_ball_skin", "default"))
		unlocked_hats = cloud_hats.duplicate()
		equipped_hat = str(data.get("equipped_hat", "none"))
		custom_player_names = cloud_names.duplicate(true)
		unlocked_achievements = cloud_ach.duplicate()
		if str(data.get("player_name", "")).strip_edges() != "" and player_name == "":
			player_name = str(data["player_name"]).strip_edges()
		favorite_team_goals_scored = max(int(data.get("favorite_team_goals_scored", 0)), recalculate_favorite_team_goals())
		_pending_account_link_restore = false
		save_stats(false)
		save_progression(false)
		cloud_save_restored.emit()
		return true

	var local_empty = match_history.is_empty() and lifetime_matches_played == 0
	var cloud_newer = cloud_lifetime > lifetime_matches_played or cloud_hist.size() > match_history.size()
	var has_cloud_progress = (
		not cloud_hist.is_empty()
		or cloud_lifetime > 0
		or cloud_fav != ""
		or cloud_skins.size() > 1
		or not cloud_hats.is_empty()
		or cloud_credits > ad_credits
		or not cloud_names.is_empty()
		or not cloud_ach.is_empty()
	)
	var missing_cosmetics_or_fav = (
		(favorite_team == "" and cloud_fav != "")
		or cloud_credits > ad_credits
	)
	for sk in cloud_skins:
		if not (sk in unlocked_ball_skins):
			missing_cosmetics_or_fav = true
			break
	for ht in cloud_hats:
		if not (ht in unlocked_hats):
			missing_cosmetics_or_fav = true
			break

	if not local_empty and not cloud_newer and not (_pending_account_link_restore and has_cloud_progress) and not missing_cosmetics_or_fav:
		_pending_account_link_restore = false
		return false

	# Restore or merge match history so connecting Google Play always brings back historical stats
	if local_empty or match_history.is_empty():
		match_history = cloud_hist.duplicate(true)
	elif not cloud_hist.is_empty():
		if _pending_account_link_restore:
			var merged: Array = cloud_hist.duplicate(true)
			var seen_sigs := {}
			for cm in merged:
				seen_sigs[_match_entry_signature(cm)] = true
			var added_guest := 0
			for lm in match_history:
				var sig = _match_entry_signature(lm)
				if not seen_sigs.has(sig):
					merged.append(lm)
					seen_sigs[sig] = true
					added_guest += 1
			if merged.size() > 100:
				merged = merged.slice(merged.size() - 100)
			match_history = merged
			lifetime_matches_played = max(lifetime_matches_played, cloud_lifetime + added_guest)
		elif cloud_hist.size() > match_history.size():
			match_history = cloud_hist.duplicate(true)

	if match_history.size() > 100:
		match_history = match_history.slice(match_history.size() - 100)
	lifetime_matches_played = max(max(lifetime_matches_played, cloud_lifetime), match_history.size())
	if lifetime_matches_played > 0:
		tutorial_completed = true

	if cloud_fav != "" and (favorite_team == "" or cloud_newer or _pending_account_link_restore):
		favorite_team = cloud_fav

	ad_credits = max(ad_credits, cloud_credits)

	for sk in cloud_skins:
		var sk_s = str(sk)
		if sk_s != "" and not (sk_s in unlocked_ball_skins):
			unlocked_ball_skins.append(sk_s)
	if not ("default" in unlocked_ball_skins):
		unlocked_ball_skins.append("default")
	var cloud_eq_skin = str(data.get("equipped_ball_skin", "default"))
	if equipped_ball_skin == "default" and cloud_eq_skin != "default" and (cloud_eq_skin in unlocked_ball_skins or is_premium):
		equipped_ball_skin = cloud_eq_skin

	for ht in cloud_hats:
		var ht_s = str(ht)
		if ht_s != "" and not (ht_s in unlocked_hats):
			unlocked_hats.append(ht_s)
	var cloud_eq_hat = str(data.get("equipped_hat", "none"))
	if equipped_hat == "none" and cloud_eq_hat != "none" and (cloud_eq_hat in unlocked_hats or is_premium):
		equipped_hat = cloud_eq_hat

	for team_k in cloud_names.keys():
		if not custom_player_names.has(team_k) or _pending_account_link_restore:
			custom_player_names[team_k] = cloud_names[team_k]

	for ach in cloud_ach:
		var ach_s = str(ach)
		if ach_s != "" and not (ach_s in unlocked_achievements):
			unlocked_achievements.append(ach_s)

	if str(data.get("player_name", "")).strip_edges() != "" and player_name == "":
		player_name = str(data["player_name"]).strip_edges()

	favorite_team_goals_scored = max(int(data.get("favorite_team_goals_scored", 0)), recalculate_favorite_team_goals())
	last_share_reward_time = max(last_share_reward_time, float(data.get("last_share_reward_time", 0.0)))
	if bool(data.get("is_ad_free", false)):
		is_ad_free = true
	if bool(data.get("tutorial_completed", false)):
		tutorial_completed = true
	prediction_streak = max(prediction_streak, int(data.get("prediction_streak", 0)))
	best_prediction_streak = max(best_prediction_streak, int(data.get("best_prediction_streak", 0)))
	total_predictions_won = max(total_predictions_won, int(data.get("total_predictions_won", 0)))
	login_streak = max(login_streak, int(data.get("login_streak", 0)))
	if str(data.get("last_login_reward_date", "")) > last_login_reward_date:
		last_login_reward_date = str(data.get("last_login_reward_date", ""))
	_pending_account_link_restore = false

	save_stats(false)
	save_progression(false)
	cloud_save_restored.emit()
	return true

func sync_cloud_save(force_now: bool = false):
	if login_method != "google":
		return
	if not _cloud_initial_check_done:
		return
	if not play_games_snapshots_client or not play_games_snapshots_client.has_method("save_game"):
		return
	var now_msec = Time.get_ticks_msec()
	if not force_now and _last_cloud_sync_msec > 0 and (now_msec - _last_cloud_sync_msec) < 5000:
		return
	_last_cloud_sync_msec = now_msec
	var payload_json = JSON.stringify(build_cloud_save_payload())
	var bytes = payload_json.to_utf8_buffer()
	var desc = "Bol Gol Futbol (%d matches)" % max(lifetime_matches_played, match_history.size())
	play_games_snapshots_client.save_game(CLOUD_SNAPSHOT_NAME, desc, bytes, lifetime_matches_played * 36000, lifetime_matches_played)

func load_cloud_save():
	if login_method != "google":
		return
	if play_games_snapshots_client and play_games_snapshots_client.has_method("load_game"):
		play_games_snapshots_client.load_game(CLOUD_SNAPSHOT_NAME, false)
	else:
		_cloud_initial_check_done = true

func _on_cloud_game_saved(is_saved: bool, save_data_name: String, _desc: String):
	print("[CloudSave] save_game(", save_data_name, ") -> ", is_saved)

func _on_cloud_game_loaded(snapshot):
	_cloud_initial_check_done = true
	if snapshot == null:
		_cloud_load_pending_overwrite = false
		_pending_account_link_restore = false
		if not match_history.is_empty() or lifetime_matches_played > 0 or favorite_team != "":
			sync_cloud_save(true)
		return
	var content_bytes: PackedByteArray = _extract_snapshot_bytes(snapshot)
	if content_bytes.is_empty():
		_cloud_load_pending_overwrite = false
		_pending_account_link_restore = false
		if not match_history.is_empty() or lifetime_matches_played > 0 or favorite_team != "":
			sync_cloud_save(true)
		return
	var parsed = JSON.parse_string(content_bytes.get_string_from_utf8())
	var force_ow = _cloud_load_pending_overwrite
	_cloud_load_pending_overwrite = false
	if typeof(parsed) == TYPE_DICTIONARY:
		var prev_cloud_lt = int(parsed.get("lifetime_matches_played", 0))
		var applied = apply_cloud_save_payload(parsed, force_ow)
		print("[CloudSave] Loaded snapshot applied=", applied, " matches=", match_history.size())
		if lifetime_matches_played > prev_cloud_lt:
			sync_cloud_save(true)
	else:
		_pending_account_link_restore = false

func _on_cloud_conflict(conflict):
	_cloud_initial_check_done = true
	if conflict == null:
		return
	var s_server = conflict.server_snapshot if "server_snapshot" in conflict else (conflict.snapshot if "snapshot" in conflict else null)
	var s_local = conflict.conflicting_snapshot if "conflicting_snapshot" in conflict else null
	var b1 = _extract_snapshot_bytes(s_server)
	var b2 = _extract_snapshot_bytes(s_local)
	var d1 = JSON.parse_string(b1.get_string_from_utf8()) if not b1.is_empty() else {}
	var d2 = JSON.parse_string(b2.get_string_from_utf8()) if not b2.is_empty() else {}
	var best = d1 if (typeof(d1) == TYPE_DICTIONARY and (typeof(d2) != TYPE_DICTIONARY or int(d1.get("lifetime_matches_played", 0)) >= int(d2.get("lifetime_matches_played", 0)))) else d2
	if typeof(best) == TYPE_DICTIONARY and not best.is_empty():
		apply_cloud_save_payload(best, false)
		sync_cloud_save(true)

func unlock_achievement(achievement_key: String):
	if not ACHIEVEMENTS.has(achievement_key):
		return
	if not unlocked_achievements.has(achievement_key):
		unlocked_achievements.append(achievement_key)
		save_progression()
	
	var ach_id = ACHIEVEMENTS[achievement_key]["id"]
	if play_games_achievements_client and play_games_achievements_client.has_method("unlock_achievement"):
		play_games_achievements_client.unlock_achievement(ach_id)
		print("[Global] Unlocked Google Play Achievement: ", achievement_key, " (", ach_id, ")")
	elif Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		if gps.has_method("unlockAchievement"):
			gps.unlockAchievement(ach_id)

func show_achievements():
	if not play_games_achievements_client and not Engine.has_singleton("GodotPlayGameServices"):
		init_google_play_services()
	if play_games_achievements_client and play_games_achievements_client.has_method("show_achievements"):
		if login_method != "google" and play_games_sign_in_client and play_games_sign_in_client.has_method("sign_in"):
			play_games_sign_in_client.sign_in()
		play_games_achievements_client.show_achievements()
	elif Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		if gps.has_method("showAchievements"):
			gps.showAchievements()
	else:
		print("[Global] Play Games Achievements not available on this platform.")

func show_leaderboards():
	if not play_games_leaderboards_client and not Engine.has_singleton("GodotPlayGameServices"):
		init_google_play_services()
	if play_games_leaderboards_client and play_games_leaderboards_client.has_method("show_all_leaderboards"):
		if login_method != "google" and play_games_sign_in_client and play_games_sign_in_client.has_method("sign_in"):
			play_games_sign_in_client.sign_in()
		play_games_leaderboards_client.show_all_leaderboards()
	elif Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		if gps.has_method("showAllLeaderboards"):
			gps.showAllLeaderboards()
	else:
		print("[Global] Play Games Leaderboards not available on this platform.")

func submit_score(score: int):
	# Leaderboard score submission
	var leaderboard_id = "CgkI2eP165kXEAIQCg"
	if play_games_leaderboards_client and play_games_leaderboards_client.has_method("submit_score"):
		play_games_leaderboards_client.submit_score(leaderboard_id, score)
		print("[Global] Score submitted to Google Play Leaderboard: ", score)
	elif Engine.has_singleton("GodotPlayGameServices"):
		var gps = Engine.get_singleton("GodotPlayGameServices")
		if gps.has_method("submitScore"):
			gps.submitScore(leaderboard_id, score)

# --- ADMOB & INTERSTITIAL ADS ---
var admob_instance: Node = null
var _admob_ump_started: bool = false
var _admob_init_started: bool = false
var _interstitial_retry_count: int = 0
const MAX_INTERSTITIAL_LOAD_RETRIES: int = 3
var _global_interstitial_loading: bool = false
var _global_interstitial_load_started_unix: float = 0.0
var _global_rewarded_loading: bool = false
var _global_rewarded_load_started_unix: float = 0.0
var _global_rewarded_retry_count: int = 0
var _global_rewarded_session_token: int = 0
var _global_rewarded_earned_token: int = -1
var _global_rewarded_on_earned: Callable = Callable()
var _global_rewarded_on_closed: Callable = Callable()
var _global_rewarded_on_unavailable: Callable = Callable()
var _pending_rewarded_autoshow_active: bool = false
var _pending_rewarded_autoshow_token: int = 0
const AD_LOAD_STALE_TIMEOUT_SEC: float = 20.0
const REWARDED_ON_DEMAND_WAIT_SEC: float = 4.5
const FULLSCREEN_AD_STUCK_TIMEOUT_SEC: float = 65.0
var _global_app_open_loading: bool = false
var _global_app_open_load_started_unix: float = 0.0
var _app_open_loaded_unix: float = 0.0
var _app_paused_at_unix: float = 0.0
var _is_fullscreen_ad_showing: bool = false
var _fullscreen_ad_started_unix: float = 0.0
var _suppress_next_app_open: bool = false
var _app_open_music_was_playing: bool = false
var _ump_manual_privacy_cb: Callable = Callable()

func suppress_next_app_open_once() -> void:
	_suppress_next_app_open = true

func _mark_fullscreen_ad_showing(showing: bool) -> void:
	_is_fullscreen_ad_showing = showing
	_fullscreen_ad_started_unix = Time.get_unix_time_from_system() if showing else 0.0

func _is_any_fullscreen_ad_showing_now() -> bool:
	if not _is_fullscreen_ad_showing:
		return false
	if _fullscreen_ad_started_unix > 0.0 and (Time.get_unix_time_from_system() - _fullscreen_ad_started_unix) >= FULLSCREEN_AD_STUCK_TIMEOUT_SEC:
		_is_fullscreen_ad_showing = false
		_fullscreen_ad_started_unix = 0.0
		return false
	return true

func _apply_admob_content_rating(admob_node: Node) -> void:
	if not is_instance_valid(admob_node):
		return
	var rating_str = ad_max_content_rating.strip_edges().to_upper()
	var rating_val = AdmobConfig.ContentRating.T
	if rating_str == "G":
		rating_val = AdmobConfig.ContentRating.G
	elif rating_str == "PG":
		rating_val = AdmobConfig.ContentRating.PG
	elif rating_str == "T":
		rating_val = AdmobConfig.ContentRating.T
	if admob_node.has_method("set_max_ad_content_rating"):
		admob_node.set_max_ad_content_rating(rating_val)
	if admob_node.get("is_initialization_completed") == true and admob_node.has_method("set_request_configuration"):
		admob_node.set_request_configuration()

func get_admob() -> Node:
	if not is_ads_enabled():
		return null
	if not admob_instance or not is_instance_valid(admob_instance):
		return init_admob()
	return admob_instance

func init_admob() -> Node:
	if not is_ads_enabled():
		return null
	if not Engine.has_singleton("PoingGodotAdMob") and not Engine.has_singleton("AdmobPlugin") and not (OS.get_name() in ["Android", "iOS"]):
		return null
	if admob_instance and is_instance_valid(admob_instance):
		return admob_instance
	if has_node("Admob"):
		admob_instance = get_node("Admob")
		return admob_instance
	var admob_scene = load("res://admob.tscn")
	if admob_scene:
		admob_instance = admob_scene.instantiate()
		admob_instance.name = "Admob"
		if admob_instance.has_method("set_max_interstitial_ad_cache"):
			admob_instance.set_max_interstitial_ad_cache(1)
		if admob_instance.has_method("set_max_rewarded_ad_cache"):
			admob_instance.set_max_rewarded_ad_cache(1)
		if admob_instance.has_method("set_auto_show_on_resume"):
			admob_instance.set_auto_show_on_resume(false)
		if OS.is_debug_build():
			admob_instance.is_real = false
			print("[Global] DEBUG BUILD detected: AdMob is_real zorla FALSE yapildi (Gecersiz Trafik ve Ban Korumasi Aktif).")
		_apply_admob_content_rating(admob_instance)
		add_child(admob_instance)
		admob_instance.initialization_completed.connect(_on_admob_initialized)
		_start_ump_consent_then_initialize(admob_instance)
		print("[Global] AdMob node instanced as child of Global")
	return admob_instance

func _start_ump_consent_then_initialize(admob_node: Node) -> void:
	if not is_instance_valid(admob_node) or _admob_init_started:
		return
	if _admob_ump_started:
		return
	if not admob_node.has_method("update_consent_info"):
		_finalize_admob_initialize(admob_node)
		return
	_admob_ump_started = true
	if admob_node.has_signal("consent_info_updated") and not admob_node.is_connected("consent_info_updated", Callable(self, "_on_ump_consent_info_updated")):
		admob_node.connect("consent_info_updated", Callable(self, "_on_ump_consent_info_updated"))
	if admob_node.has_signal("consent_info_update_failed") and not admob_node.is_connected("consent_info_update_failed", Callable(self, "_on_ump_consent_info_update_failed")):
		admob_node.connect("consent_info_update_failed", Callable(self, "_on_ump_consent_info_update_failed"))
	if admob_node.has_signal("consent_form_loaded") and not admob_node.is_connected("consent_form_loaded", Callable(self, "_on_ump_consent_form_loaded")):
		admob_node.connect("consent_form_loaded", Callable(self, "_on_ump_consent_form_loaded"))
	if admob_node.has_signal("consent_form_dismissed") and not admob_node.is_connected("consent_form_dismissed", Callable(self, "_on_ump_consent_form_dismissed")):
		admob_node.connect("consent_form_dismissed", Callable(self, "_on_ump_consent_form_dismissed"))
	if admob_node.has_signal("consent_form_failed_to_load") and not admob_node.is_connected("consent_form_failed_to_load", Callable(self, "_on_ump_consent_form_failed_to_load")):
		admob_node.connect("consent_form_failed_to_load", Callable(self, "_on_ump_consent_form_failed_to_load"))
	print("[Global] Starting Google UMP consent check (GDPR/EEA/UK compliance)...")
	admob_node.update_consent_info()
	get_tree().create_timer(8.0, true, false, true).timeout.connect(func():
		if not _admob_init_started and is_instance_valid(admob_node):
			print("[Global] UMP consent timeout fallback -> initializing AdMob.")
			_finalize_admob_initialize(admob_node)
	)

func _on_ump_consent_info_updated() -> void:
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if not admob_node:
		return
	var consent_status = admob_node.get_consent_status() if admob_node.has_method("get_consent_status") else null
	var needs_form = consent_status != null and consent_status.status == UserConsent.Status.REQUIRED
	if needs_form and admob_node.has_method("is_consent_form_available") and admob_node.is_consent_form_available():
		print("[Global] UMP consent form required & available -> loading form.")
		admob_node.load_consent_form()
	else:
		_finalize_admob_initialize(admob_node)

func _on_ump_consent_info_update_failed(error_data = null) -> void:
	var err_msg = error_data.get_message() if (error_data != null and error_data.has_method("get_message")) else str(error_data)
	print("[Global] UMP consent info update failed (continuing safely): ", err_msg)
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if admob_node:
		_finalize_admob_initialize(admob_node)

func _on_ump_consent_form_loaded() -> void:
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if admob_node and admob_node.has_method("show_consent_form"):
		admob_node.show_consent_form()
	elif admob_node:
		_finalize_admob_initialize(admob_node)

func _on_ump_consent_form_dismissed(_error_data = null) -> void:
	if _ump_manual_privacy_cb.is_valid():
		var cb = _ump_manual_privacy_cb
		_ump_manual_privacy_cb = Callable()
		cb.call(true)
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if admob_node:
		_finalize_admob_initialize(admob_node)

func _on_ump_consent_form_failed_to_load(error_data = null) -> void:
	var err_msg = error_data.get_message() if (error_data != null and error_data.has_method("get_message")) else str(error_data)
	print("[Global] UMP consent form failed to load: ", err_msg)
	if _ump_manual_privacy_cb.is_valid():
		var cb = _ump_manual_privacy_cb
		_ump_manual_privacy_cb = Callable()
		cb.call(false)
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if admob_node:
		_finalize_admob_initialize(admob_node)

func is_ump_privacy_options_available() -> bool:
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if not admob_node:
		return false
	if admob_node.has_method("is_consent_form_available"):
		return admob_node.is_consent_form_available()
	return false

func show_ump_privacy_options(on_done: Callable = Callable()) -> bool:
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if not admob_node or not admob_node.has_method("load_consent_form"):
		if on_done.is_valid():
			on_done.call(false)
		return false
	_ump_manual_privacy_cb = on_done
	suppress_next_app_open_once()
	admob_node.load_consent_form()
	return true

func _finalize_admob_initialize(admob_node: Node) -> void:
	if _admob_init_started or not is_instance_valid(admob_node):
		return
	if not is_ads_enabled():
		return
	_admob_init_started = true
	_apply_admob_content_rating(admob_node)
	admob_node.initialize()

func _on_admob_initialized(_status):
	print("[Global] AdMob initialized globally! Status: ", _status)
	var admob_node = get_admob()
	if admob_node:
		_apply_admob_content_rating(admob_node)
		if not admob_node.is_connected("interstitial_ad_dismissed_full_screen_content", Callable(self, "_on_interstitial_dismissed")):
			admob_node.connect("interstitial_ad_dismissed_full_screen_content", Callable(self, "_on_interstitial_dismissed"))
		if not admob_node.is_connected("interstitial_ad_failed_to_show_full_screen_content", Callable(self, "_on_interstitial_failed_to_show")):
			admob_node.connect("interstitial_ad_failed_to_show_full_screen_content", Callable(self, "_on_interstitial_failed_to_show"))
		if not admob_node.is_connected("interstitial_ad_loaded", Callable(self, "_on_interstitial_loaded")):
			admob_node.connect("interstitial_ad_loaded", Callable(self, "_on_interstitial_loaded"))
		if not admob_node.is_connected("interstitial_ad_failed_to_load", Callable(self, "_on_interstitial_failed_to_load")):
			admob_node.connect("interstitial_ad_failed_to_load", Callable(self, "_on_interstitial_failed_to_load"))
		if not admob_node.is_connected("rewarded_ad_loaded", Callable(self, "_on_global_rewarded_loaded")):
			admob_node.connect("rewarded_ad_loaded", Callable(self, "_on_global_rewarded_loaded"))
		if not admob_node.is_connected("rewarded_ad_failed_to_load", Callable(self, "_on_global_rewarded_failed_to_load")):
			admob_node.connect("rewarded_ad_failed_to_load", Callable(self, "_on_global_rewarded_failed_to_load"))
		if not admob_node.is_connected("rewarded_ad_user_earned_reward", Callable(self, "_on_global_rewarded_earned")):
			admob_node.connect("rewarded_ad_user_earned_reward", Callable(self, "_on_global_rewarded_earned"))
		if not admob_node.is_connected("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_global_rewarded_dismissed")):
			admob_node.connect("rewarded_ad_dismissed_full_screen_content", Callable(self, "_on_global_rewarded_dismissed"))
		if not admob_node.is_connected("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_global_rewarded_failed_to_show")):
			admob_node.connect("rewarded_ad_failed_to_show_full_screen_content", Callable(self, "_on_global_rewarded_failed_to_show"))
		if admob_node.has_signal("interstitial_ad_showed_full_screen_content") and not admob_node.is_connected("interstitial_ad_showed_full_screen_content", Callable(self, "_on_interstitial_showed")):
			admob_node.connect("interstitial_ad_showed_full_screen_content", Callable(self, "_on_interstitial_showed"))
		if admob_node.has_signal("rewarded_ad_showed_full_screen_content") and not admob_node.is_connected("rewarded_ad_showed_full_screen_content", Callable(self, "_on_global_rewarded_showed")):
			admob_node.connect("rewarded_ad_showed_full_screen_content", Callable(self, "_on_global_rewarded_showed"))
		if admob_node.has_signal("app_open_ad_loaded") and not admob_node.is_connected("app_open_ad_loaded", Callable(self, "_on_app_open_ad_loaded")):
			admob_node.connect("app_open_ad_loaded", Callable(self, "_on_app_open_ad_loaded"))
		if admob_node.has_signal("app_open_ad_failed_to_load") and not admob_node.is_connected("app_open_ad_failed_to_load", Callable(self, "_on_app_open_ad_failed_to_load")):
			admob_node.connect("app_open_ad_failed_to_load", Callable(self, "_on_app_open_ad_failed_to_load"))
		if admob_node.has_signal("app_open_ad_showed_full_screen_content") and not admob_node.is_connected("app_open_ad_showed_full_screen_content", Callable(self, "_on_app_open_ad_showed")):
			admob_node.connect("app_open_ad_showed_full_screen_content", Callable(self, "_on_app_open_ad_showed"))
		if admob_node.has_signal("app_open_ad_dismissed_full_screen_content") and not admob_node.is_connected("app_open_ad_dismissed_full_screen_content", Callable(self, "_on_app_open_ad_dismissed")):
			admob_node.connect("app_open_ad_dismissed_full_screen_content", Callable(self, "_on_app_open_ad_dismissed"))
		if admob_node.has_signal("app_open_ad_failed_to_show_full_screen_content") and not admob_node.is_connected("app_open_ad_failed_to_show_full_screen_content", Callable(self, "_on_app_open_ad_failed_to_show")):
			admob_node.connect("app_open_ad_failed_to_show_full_screen_content", Callable(self, "_on_app_open_ad_failed_to_show"))

func is_interstitial_due_soon() -> bool:
	if not is_interstitial_ads_enabled():
		return false
	if lifetime_matches_played < max(0, interstitial_grace_matches):
		return false
	var cadence = max(1, interstitial_every_n_matches)
	if (interstitial_return_counter + 1) < cadence:
		return false
	var now = Time.get_unix_time_from_system()
	if last_interstitial_shown_time > 0.0 and (now - last_interstitial_shown_time) < maxf(0.0, interstitial_min_interval_sec - 15.0):
		return false
	if last_rewarded_completed_time > 0.0 and (now - last_rewarded_completed_time) < maxf(0.0, interstitial_rewarded_shield_sec - 15.0):
		return false
	return true

func maybe_preload_interstitial_if_due() -> void:
	if is_interstitial_due_soon():
		preload_interstitial_ad()

func preload_interstitial_ad():
	if not is_interstitial_ads_enabled(): return
	var now_unix = Time.get_unix_time_from_system()
	if _global_interstitial_loading and (now_unix - _global_interstitial_load_started_unix) < AD_LOAD_STALE_TIMEOUT_SEC:
		return
	var admob_node = get_admob()
	if admob_node and admob_node.has_method("load_interstitial_ad"):
		if admob_node.get("is_initialization_completed") != true:
			return
		if admob_node.has_method("is_interstitial_ad_loaded") and admob_node.is_interstitial_ad_loaded():
			return
		_global_interstitial_loading = true
		_global_interstitial_load_started_unix = now_unix
		print("[Global] Preloading Interstitial ad...")
		admob_node.load_interstitial_ad()

func _on_interstitial_loaded(_ad_info = null, _response_info = null):
	_global_interstitial_loading = false
	_interstitial_retry_count = 0
	mark_network_online()
	print("[Global] Interstitial ad successfully loaded into cache!")

func _on_interstitial_failed_to_load(_ad_info = null, error_data = null):
	_global_interstitial_loading = false
	var err_msg = error_data.get_message() if (error_data != null and error_data.has_method("get_message")) else str(error_data)
	print("[Global] Interstitial ad failed to load: ", err_msg)

func _on_interstitial_showed(_ad_info = null):
	_mark_fullscreen_ad_showing(true)

func _on_interstitial_dismissed(_ad_info = null):
	_global_interstitial_loading = false
	_mark_fullscreen_ad_showing(false)
	print("[Global] Interstitial ad dismissed.")

func _on_interstitial_failed_to_show(_ad_info = null, _error_data = null):
	_global_interstitial_loading = false
	_mark_fullscreen_ad_showing(false)
	print("[Global] Interstitial ad failed to show.")

func show_interstitial_ad(on_complete: Callable = Callable()):
	if not is_interstitial_ads_enabled():
		if on_complete.is_valid():
			on_complete.call()
		return

	if lifetime_matches_played <= interstitial_grace_matches:
		print("[Global] Skipping Interstitial ad (first %d matches grace period: %d/%d)." % [interstitial_grace_matches, lifetime_matches_played, interstitial_grace_matches])
		if on_complete.is_valid():
			on_complete.call()
		return

	interstitial_return_counter += 1
	save_progression()
	var cadence = max(1, interstitial_every_n_matches)
	if interstitial_return_counter < cadence:
		print("[Global] Skipping Interstitial ad (%d-match cadence: %d/%d)." % [cadence, interstitial_return_counter, cadence])
		if on_complete.is_valid():
			on_complete.call()
		return

	var now = Time.get_unix_time_from_system()
	if last_interstitial_shown_time > 0.0 and (now - last_interstitial_shown_time) < interstitial_min_interval_sec:
		var left_sec = int(ceil(interstitial_min_interval_sec - (now - last_interstitial_shown_time)))
		print("[Global] Skipping Interstitial ad (min cooldown active: %ds left)." % left_sec)
		track_ad_event("interstitial", "skipped_cooldown", "match_transition")
		if on_complete.is_valid():
			on_complete.call()
		return

	if last_rewarded_completed_time > 0.0 and (now - last_rewarded_completed_time) < interstitial_rewarded_shield_sec:
		var shield_left = int(ceil(interstitial_rewarded_shield_sec - (now - last_rewarded_completed_time)))
		print("[Global] Skipping Interstitial ad (rewarded video shield active: %ds left)." % shield_left)
		track_ad_event("interstitial", "skipped_shield", "match_transition")
		if on_complete.is_valid():
			on_complete.call()
		return

	var admob_node = get_admob()
	if admob_node and admob_node.has_method("is_interstitial_ad_loaded") and admob_node.is_interstitial_ad_loaded():
		var handled = false
		var ad_did_open = false
		var cleanup_and_callback = func():
			if handled: return
			handled = true
			if on_complete.is_valid():
				on_complete.call()

		var show_callable = func(_ad_info = null):
			ad_did_open = true
			last_interstitial_shown_time = Time.get_unix_time_from_system()
			interstitial_return_counter = 0
			session_interstitials_shown += 1
			track_ad_event("interstitial", "shown", "match_transition")
			save_progression()

		var dis_callable = func(_ad_info = null): cleanup_and_callback.call()
		var fail_callable = func(_ad_info = null, _err = null):
			track_ad_event("interstitial", "failed", "match_transition")
			cleanup_and_callback.call()

		if admob_node.has_signal("interstitial_ad_showed_full_screen_content"):
			admob_node.connect("interstitial_ad_showed_full_screen_content", show_callable, CONNECT_ONE_SHOT)
		admob_node.connect("interstitial_ad_dismissed_full_screen_content", dis_callable, CONNECT_ONE_SHOT)
		admob_node.connect("interstitial_ad_failed_to_show_full_screen_content", fail_callable, CONNECT_ONE_SHOT)

		# Only fall back if the ad failed to open within 3s; never cut off a live full-screen ad
		get_tree().create_timer(3.0, true, false, true).timeout.connect(func():
			if not ad_did_open:
				cleanup_and_callback.call()
		)
		# Ultimate soft-lock safety cap if the platform drops the dismiss callback
		get_tree().create_timer(65.0, true, false, true).timeout.connect(cleanup_and_callback)

		print("[Global] Showing Interstitial ad...")
		_mark_fullscreen_ad_showing(true)
		admob_node.show_interstitial_ad()
	else:
		print("[Global] Interstitial ad not ready or platform not supported.")
		if on_complete.is_valid():
			on_complete.call()

func preload_rewarded_ad() -> void:
	if not is_rewarded_ads_enabled():
		return
	var now_unix = Time.get_unix_time_from_system()
	if _global_rewarded_loading and (now_unix - _global_rewarded_load_started_unix) < AD_LOAD_STALE_TIMEOUT_SEC:
		return
	var admob_node = get_admob()
	if admob_node and admob_node.has_method("load_rewarded_ad"):
		if admob_node.get("is_initialization_completed") != true:
			return
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			return
		_global_rewarded_loading = true
		_global_rewarded_load_started_unix = now_unix
		admob_node.load_rewarded_ad()

func cancel_pending_rewarded_autoshow() -> void:
	if not _pending_rewarded_autoshow_active:
		return
	_pending_rewarded_autoshow_active = false
	_pending_rewarded_autoshow_token += 1
	_global_rewarded_session_token += 1
	_global_rewarded_on_earned = Callable()
	_global_rewarded_on_closed = Callable()
	_global_rewarded_on_unavailable = Callable()

func is_rewarded_ad_loaded_now() -> bool:
	if not is_rewarded_ads_enabled():
		return false
	var admob_node = get_admob()
	if admob_node and admob_node.has_method("is_rewarded_ad_loaded"):
		return admob_node.is_rewarded_ad_loaded()
	return false

func show_rewarded_ad_for_reward(on_earned: Callable, on_closed_without_reward: Callable = Callable(), on_unavailable: Callable = Callable()) -> bool:
	if not is_rewarded_ads_enabled():
		if on_unavailable.is_valid():
			on_unavailable.call()
		return false
	if OS.get_name() == "Android" and not has_device_internet_now():
		trigger_network_recovery_now()
		if on_unavailable.is_valid():
			on_unavailable.call()
		return false
	var admob_node = get_admob()
	if admob_node and admob_node.has_method("show_rewarded_ad"):
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			_pending_rewarded_autoshow_active = false
			_pending_rewarded_autoshow_token += 1
			_global_rewarded_on_unavailable = Callable()
			_global_rewarded_session_token += 1
			_global_rewarded_on_earned = on_earned
			_global_rewarded_on_closed = on_closed_without_reward
			_mark_fullscreen_ad_showing(true)
			admob_node.show_rewarded_ad()
			return true
		_pending_rewarded_autoshow_token += 1
		_global_rewarded_session_token += 1
		var wait_tok = _pending_rewarded_autoshow_token
		_pending_rewarded_autoshow_active = true
		_global_rewarded_on_earned = on_earned
		_global_rewarded_on_closed = on_closed_without_reward
		_global_rewarded_on_unavailable = on_unavailable
		preload_rewarded_ad()
		get_tree().create_timer(REWARDED_ON_DEMAND_WAIT_SEC, true, false, true).timeout.connect(func():
			if _pending_rewarded_autoshow_active and _pending_rewarded_autoshow_token == wait_tok:
				_pending_rewarded_autoshow_active = false
				var cb_u = _global_rewarded_on_unavailable
				_global_rewarded_on_earned = Callable()
				_global_rewarded_on_closed = Callable()
				_global_rewarded_on_unavailable = Callable()
				if cb_u.is_valid():
					cb_u.call()
		)
		return true
	if OS.is_debug_build() and not (OS.get_name() in ["Android", "iOS"]):
		mark_rewarded_ad_completed(false)
		if on_earned.is_valid():
			on_earned.call()
		return true
	if on_unavailable.is_valid():
		on_unavailable.call()
	return false

func _on_global_rewarded_loaded(_ad_info = null, _response_info = null) -> void:
	_global_rewarded_loading = false
	_global_rewarded_retry_count = 0
	mark_network_online()
	if _pending_rewarded_autoshow_active:
		_pending_rewarded_autoshow_active = false
		_pending_rewarded_autoshow_token += 1
		var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
		if is_rewarded_ads_enabled() and admob_node and admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded() and admob_node.has_method("show_rewarded_ad"):
			_global_rewarded_session_token += 1
			_global_rewarded_on_unavailable = Callable()
			_mark_fullscreen_ad_showing(true)
			admob_node.show_rewarded_ad()
		else:
			var cb_u = _global_rewarded_on_unavailable
			_global_rewarded_on_earned = Callable()
			_global_rewarded_on_closed = Callable()
			_global_rewarded_on_unavailable = Callable()
			if cb_u.is_valid():
				cb_u.call()

func _on_global_rewarded_failed_to_load(_ad_info = null, _error_data = null) -> void:
	_global_rewarded_loading = false
	if _pending_rewarded_autoshow_active:
		_pending_rewarded_autoshow_active = false
		_pending_rewarded_autoshow_token += 1
		var cb_u = _global_rewarded_on_unavailable
		_global_rewarded_on_earned = Callable()
		_global_rewarded_on_closed = Callable()
		_global_rewarded_on_unavailable = Callable()
		if cb_u.is_valid():
			cb_u.call()

func _on_global_rewarded_earned(_ad_info = null, _reward_data = null) -> void:
	_global_rewarded_loading = false
	if _pending_rewarded_autoshow_active:
		return
	mark_rewarded_ad_completed(false)
	if not _global_rewarded_on_earned.is_valid():
		return
	if _global_rewarded_session_token == _global_rewarded_earned_token:
		return
	_global_rewarded_earned_token = _global_rewarded_session_token
	var cb = _global_rewarded_on_earned
	_global_rewarded_on_earned = Callable()
	_global_rewarded_on_closed = Callable()
	_global_rewarded_on_unavailable = Callable()
	cb.call()

func _on_global_rewarded_showed(_ad_info = null) -> void:
	_mark_fullscreen_ad_showing(true)

func _on_global_rewarded_dismissed(_ad_info = null) -> void:
	_global_rewarded_loading = false
	_mark_fullscreen_ad_showing(false)
	var dismissed_tok = _global_rewarded_session_token
	get_tree().create_timer(0.45, true, false, true).timeout.connect(func():
		if _global_rewarded_session_token == dismissed_tok and _global_rewarded_earned_token != dismissed_tok:
			var cb = _global_rewarded_on_closed
			_global_rewarded_on_earned = Callable()
			_global_rewarded_on_closed = Callable()
			_global_rewarded_on_unavailable = Callable()
			if cb.is_valid():
				cb.call()
	)

func _on_global_rewarded_failed_to_show(_ad_info = null, _error_data = null) -> void:
	_global_rewarded_loading = false
	_mark_fullscreen_ad_showing(false)
	if _pending_rewarded_autoshow_active:
		return
	var cb = _global_rewarded_on_closed
	_global_rewarded_on_earned = Callable()
	_global_rewarded_on_closed = Callable()
	_global_rewarded_on_unavailable = Callable()
	if cb.is_valid():
		cb.call()

func _is_app_open_cache_fresh(now_unix: float) -> bool:
	return _app_open_loaded_unix > 0.0 and (now_unix - _app_open_loaded_unix) < APP_OPEN_AD_EXPIRY_SEC

func can_preload_app_open_ad() -> bool:
	if not is_app_open_ads_enabled():
		return false
	if lifetime_matches_played < max(0, app_open_grace_matches):
		return false
	if session_app_open_shown >= max(1, app_open_max_per_session):
		return false
	return true

func maybe_preload_app_open_ad() -> void:
	if not can_preload_app_open_ad():
		return
	var now_unix = Time.get_unix_time_from_system()
	if _global_app_open_loading and (now_unix - _global_app_open_load_started_unix) < AD_LOAD_STALE_TIMEOUT_SEC:
		return
	var admob_node = get_admob()
	if not admob_node or not admob_node.has_method("load_app_open_ad"):
		return
	if admob_node.get("is_initialization_completed") != true:
		return
	if admob_node.is_real and str(admob_node.get("android_real_app_open_id")) == "" and OS.get_name() == "Android":
		return
	if admob_node.has_method("is_app_open_ad_available") and admob_node.is_app_open_ad_available() and _is_app_open_cache_fresh(now_unix):
		return
	_global_app_open_loading = true
	_global_app_open_load_started_unix = now_unix
	if admob_node.has_method("set_auto_show_on_resume"):
		admob_node.set_auto_show_on_resume(false)
	print("[Global] Preloading App Open ad (eligible return user)...")
	admob_node.load_app_open_ad()

func _should_show_app_open_on_resume(now_unix: float) -> bool:
	if not can_preload_app_open_ad():
		return false
	if _app_paused_at_unix <= 0.0:
		return false
	if (now_unix - _app_paused_at_unix) < app_open_min_bg_sec:
		return false
	if _suppress_next_app_open:
		return false
	if _is_any_fullscreen_ad_showing_now():
		return false
	if is_on_match_pitch():
		return false
	if last_app_open_shown_time > 0.0 and (now_unix - last_app_open_shown_time) < app_open_min_interval_sec:
		return false
	var last_other_fs = maxf(last_interstitial_shown_time, last_rewarded_completed_time)
	if last_other_fs > 0.0 and (now_unix - last_other_fs) < app_open_fullscreen_shield_sec:
		return false
	if not _is_app_open_cache_fresh(now_unix):
		return false
	return true

func try_show_app_open_ad_on_resume() -> bool:
	var now_unix = Time.get_unix_time_from_system()
	var was_suppressed = _suppress_next_app_open
	_suppress_next_app_open = false
	if was_suppressed:
		_app_paused_at_unix = 0.0
		return false
	if not _should_show_app_open_on_resume(now_unix):
		_app_paused_at_unix = 0.0
		return false
	_app_paused_at_unix = 0.0
	var admob_node = get_admob()
	if admob_node and admob_node.has_method("is_app_open_ad_available") and admob_node.is_app_open_ad_available() and admob_node.has_method("show_app_open_ad"):
		_mark_fullscreen_ad_showing(true)
		_app_open_loaded_unix = 0.0
		print("[Global] Showing App Open ad on foreground resume...")
		admob_node.show_app_open_ad()
		return true
	return false

func _on_app_open_ad_loaded(_ad_info = null, _response_info = null) -> void:
	_global_app_open_loading = false
	_app_open_loaded_unix = Time.get_unix_time_from_system()
	mark_network_online()
	print("[Global] App Open ad loaded and cached.")

func _on_app_open_ad_failed_to_load(_ad_info = null, error_data = null) -> void:
	_global_app_open_loading = false
	var err_msg = error_data.get_message() if (error_data != null and error_data.has_method("get_message")) else str(error_data)
	print("[Global] App Open ad failed to load: ", err_msg)

func _on_app_open_ad_showed(_ad_info = null) -> void:
	_mark_fullscreen_ad_showing(true)
	last_app_open_shown_time = Time.get_unix_time_from_system()
	session_app_open_shown += 1
	_app_open_loaded_unix = 0.0
	if is_instance_valid(bg_music_player) and bg_music_player.playing and not bg_music_player.stream_paused:
		_app_open_music_was_playing = true
		bg_music_player.stream_paused = true
	track_ad_event("app_open", "shown", "foreground_resume")
	print("[Global] App Open ad showed (%d/%d this session)." % [session_app_open_shown, app_open_max_per_session])

func _on_app_open_ad_dismissed(_ad_info = null) -> void:
	_global_app_open_loading = false
	_mark_fullscreen_ad_showing(false)
	if _app_open_music_was_playing and is_instance_valid(bg_music_player):
		bg_music_player.stream_paused = false
	_app_open_music_was_playing = false
	print("[Global] App Open ad dismissed.")

func _on_app_open_ad_failed_to_show(_ad_info = null, _error_data = null) -> void:
	_global_app_open_loading = false
	_mark_fullscreen_ad_showing(false)
	if _app_open_music_was_playing and is_instance_valid(bg_music_player):
		bg_music_player.stream_paused = false
	_app_open_music_was_playing = false
	track_ad_event("app_open", "failed", "foreground_resume")
	print("[Global] App Open ad failed to show.")

func remove_all_banners():
	var admob_node: Node = null
	if admob_instance and is_instance_valid(admob_instance):
		admob_node = admob_instance
	elif has_node("Admob"):
		admob_node = get_node("Admob")
	if admob_node:
		if admob_node.has_method("remove_banner_ad"):
			var active_dict = admob_node.get("_active_banner_ads")
			if active_dict != null and active_dict.has_method("all_keys"):
				var keys = active_dict.all_keys()
				for k in keys:
					admob_node.remove_banner_ad(k)
			elif admob_node.has_method("is_banner_ad_loaded") and admob_node.is_banner_ad_loaded():
				admob_node.remove_banner_ad()
		elif admob_node.has_method("hide_banner_ad"):
			admob_node.hide_banner_ad()


const HATS = {
	"player_mask": {
		"id": "player_mask",
		"price": 1200,
		"texture_path": "res://hat_player_mask.png",
		"name": {
			"TR": "Futbolcu Maskesi",
			"ENG": "Player Mask",
			"ESP": "Máscara de Jugador",
			"POR": "Máscara de Jogador",
			"ITA": "Maschera da Giocatore",
			"RUS": "Маска игрока",
			"UZB": "Futbolchi niqobi",
			"DEU": "Spielermaske",
			"FRA": "Masque de joueur"
		}
	},
	"viking_helmet": {
		"id": "viking_helmet",
		"price": 1250,
		"texture_path": "res://hat_viking.png",
		"name": {
			"TR": "Viking Miğferi",
			"ENG": "Viking Helmet",
			"ESP": "Casco Vikingo",
			"POR": "Capacete Viking",
			"ITA": "Elmo Vichingo",
			"RUS": "Шлем викинга",
			"UZB": "Viking dubulg'asi",
			"DEU": "Wikingerhelm",
			"FRA": "Casque viking"
		}
	},
	"magic_hat": {
		"id": "magic_hat",
		"price": 1000,
		"texture_path": "res://hat_magic.png",
		"name": {
			"TR": "Büyücü Şapkası",
			"ENG": "Magic Hat",
			"ESP": "Sombrero Mágico",
			"POR": "Chapéu Mágico",
			"ITA": "Cappello Magico",
			"RUS": "Шляпа мага",
			"UZB": "Sehrgar shlyapasi",
			"DEU": "Zauberhut",
			"FRA": "Chapeau magique"
		}
	},
	"kings_crown": {
		"id": "kings_crown",
		"price": 700,
		"texture_path": "res://hat_kings_crown.png",
		"name": {
			"TR": "Kral Tacı",
			"ENG": "King's Crown",
			"ESP": "Corona de Rey",
			"POR": "Coroa de Rei",
			"ITA": "Corona del Re",
			"RUS": "Корона короля",
			"UZB": "Qirol toji",
			"DEU": "Königskrone",
			"FRA": "Couronne du roi"
		}
	},
	"queens_crown": {
		"id": "queens_crown",
		"price": 500,
		"texture_path": "res://hat_queens_crown.png",
		"name": {
			"TR": "Kraliçe Tacı",
			"ENG": "Queen's Crown",
			"ESP": "Corona de Reina",
			"POR": "Coroa de Rainha",
			"ITA": "Corona della Regina",
			"RUS": "Корона королевы",
			"UZB": "Qirolicha toji",
			"DEU": "Königinnenkrone",
			"FRA": "Couronne de la reine"
		}
	}
}

func increment_matches_played():
	lifetime_matches_played += 1
	if login_method == "guest":
		matches_played_since_prompt += 1
	save_progression()


var THEMES = {
	"Pembe": {
		"bg_top": Color8(255, 180, 200), "bg_bottom": Color8(60, 10, 30),
		"pitch_1": Color8(90, 20, 50), "pitch_2": Color8(120, 30, 70),
		"panel": Color8(30, 5, 15, 230), "accent": Color8(255, 0, 150)
	},
	"Turkuaz": {
		"bg_top": Color8(150, 230, 230), "bg_bottom": Color8(0, 50, 50),
		"pitch_1": Color8(0, 80, 80), "pitch_2": Color8(0, 110, 110),
		"panel": Color8(5, 25, 25, 230), "accent": Color8(0, 255, 200)
	},
	"Yeşil": {
		"bg_top": Color8(160, 200, 160), "bg_bottom": Color8(10, 40, 15),
		"pitch_1": Color8(15, 60, 20), "pitch_2": Color8(25, 80, 30),
		"panel": Color8(5, 20, 10, 230), "accent": Color8(0, 250, 154)
	},
	"Mavi": {
		"bg_top": Color8(150, 170, 200), "bg_bottom": Color8(0, 18, 40),
		"pitch_1": Color8(0, 18, 40), "pitch_2": Color8(0, 35, 75),
		"panel": Color8(5, 10, 20, 230), "accent": Color8(255, 100, 0)
	},
	"Mor": {
		"bg_top": Color8(180, 150, 220), "bg_bottom": Color8(30, 10, 50),
		"pitch_1": Color8(45, 15, 80), "pitch_2": Color8(60, 25, 110),
		"panel": Color8(20, 5, 30, 230), "accent": Color8(0, 255, 255)
	},
	"Siyah": {
		"bg_top": Color8(100, 100, 100), "bg_bottom": Color8(10, 10, 10),
		"pitch_1": Color8(20, 20, 20), "pitch_2": Color8(40, 40, 40),
		"panel": Color8(15, 15, 15, 230), "accent": Color8(0, 255, 255)
	}
}

# --- RUNTIME-ONLY CUSTOM VS FIGHTERS & PROCEDURAL ARENA PRESETS (ZERO APK BLOAT) ---
var custom_fighters: Dictionary = {}
var active_arena_preset: String = ""
var active_arena_meta: Dictionary = {}
var custom_goal_callout: Dictionary = {}
var _custom_texture_cache: Dictionary = {}

const ARENA_THEMES = {
	"north_pole_ice": {
		"bg_top": Color8(12, 42, 78), "bg_bottom": Color8(6, 20, 42),
		"pitch_1": Color8(192, 234, 248), "pitch_2": Color8(216, 246, 255),
		"panel": Color8(10, 28, 52, 238), "accent": Color8(239, 68, 68),
		"line_color": Color8(255, 255, 255), "rim_color": Color8(220, 38, 38),
		"net_color": Color8(224, 247, 255), "post_color": Color8(248, 250, 252)
	},
	"volcano_lava": {
		"bg_top": Color8(48, 18, 14), "bg_bottom": Color8(18, 8, 8),
		"pitch_1": Color8(36, 24, 26), "pitch_2": Color8(48, 30, 30),
		"panel": Color8(28, 12, 12, 238), "accent": Color8(255, 122, 0),
		"line_color": Color8(255, 148, 42), "rim_color": Color8(255, 94, 0),
		"net_color": Color8(255, 204, 150), "post_color": Color8(255, 224, 130)
	},
	"volcano_glacier_split": {
		"bg_top": Color8(22, 34, 58), "bg_bottom": Color8(24, 12, 16),
		"pitch_1": Color8(42, 34, 42), "pitch_2": Color8(190, 234, 250),
		"panel": Color8(16, 20, 34, 238), "accent": Color8(56, 189, 248),
		"line_color": Color8(248, 250, 252), "rim_color": Color8(255, 122, 0),
		"net_color": Color8(226, 242, 255), "post_color": Color8(255, 255, 255)
	},
	"cyber_neon": {
		"bg_top": Color8(18, 12, 48), "bg_bottom": Color8(6, 5, 20),
		"pitch_1": Color8(14, 18, 46), "pitch_2": Color8(20, 26, 62),
		"panel": Color8(12, 10, 32, 240), "accent": Color8(0, 240, 255),
		"line_color": Color8(0, 240, 255), "rim_color": Color8(255, 42, 133),
		"net_color": Color8(165, 243, 252), "post_color": Color8(255, 90, 175)
	},
	"retro_vintage": {
		"bg_top": Color8(36, 32, 22), "bg_bottom": Color8(14, 26, 18),
		"pitch_1": Color8(36, 92, 44), "pitch_2": Color8(48, 112, 56),
		"panel": Color8(24, 22, 16, 238), "accent": Color8(242, 206, 120),
		"line_color": Color8(246, 236, 210), "rim_color": Color8(242, 230, 201),
		"net_color": Color8(236, 228, 210), "post_color": Color8(246, 236, 210)
	},
	"new_year_2027": {
		"bg_top": Color8(14, 22, 62), "bg_bottom": Color8(6, 10, 28),
		"pitch_1": Color8(14, 24, 58), "pitch_2": Color8(22, 36, 80),
		"panel": Color8(10, 16, 42, 240), "accent": Color8(245, 197, 66),
		"line_color": Color8(245, 197, 66), "rim_color": Color8(255, 228, 130),
		"net_color": Color8(255, 240, 190), "post_color": Color8(245, 197, 66)
	},
	"boxing_ring": {
		"bg_top": Color8(38, 18, 24), "bg_bottom": Color8(16, 10, 14),
		"pitch_1": Color8(34, 42, 58), "pitch_2": Color8(42, 50, 68),
		"panel": Color8(24, 14, 18, 240), "accent": Color8(245, 183, 0),
		"line_color": Color8(245, 183, 0), "rim_color": Color8(217, 30, 54),
		"net_color": Color8(240, 240, 245), "post_color": Color8(245, 183, 0)
	}
}

func clear_custom_fighters() -> void:
	custom_fighters.clear()
	_custom_texture_cache.clear()
	active_arena_preset = ""
	active_arena_meta.clear()
	custom_goal_callout.clear()

func has_custom_fighters() -> bool:
	return not custom_fighters.is_empty()

func _parse_color_item(val, fallback: Color) -> Color:
	if val is Color:
		return val
	if val is String and val.strip_edges() != "":
		var s = val.strip_edges()
		if Color.html_is_valid(s):
			return Color.html(s)
	return fallback

func register_custom_fighter(fighter_key: String, cfg: Dictionary) -> void:
	if fighter_key.strip_edges() == "":
		return
	var raw_cols = cfg.get("colors", ["#FFFFFF", "#1E293B"])
	var c1 = Color.WHITE
	var c2 = Color8(30, 41, 59)
	if raw_cols is Array and raw_cols.size() >= 1:
		c1 = _parse_color_item(raw_cols[0], c1)
	if raw_cols is Array and raw_cols.size() >= 2:
		c2 = _parse_color_item(raw_cols[1], c2)
	var icon_p = str(cfg.get("icon_path", "")).replace("\\", "/").strip_edges()
	var hat_p = str(cfg.get("hat_path", "")).replace("\\", "/").strip_edges()
	var disp = cfg.get("display_name", fighter_key)
	custom_fighters[fighter_key] = {
		"colors": [c1, c2],
		"short": str(cfg.get("short", fighter_key.left(4).to_upper())),
		"display_name": disp,
		"icon_path": icon_p,
		"portrait_mode": str(cfg.get("portrait_mode", "full_circle")),
		"ball_skin": str(cfg.get("ball_skin", "default")),
		"hat_id": str(cfg.get("hat_id", "none")),
		"hat_path": hat_p,
		"type": "custom"
	}

func get_team_data(team_name: String) -> Dictionary:
	if custom_fighters.has(team_name):
		return custom_fighters[team_name]
	return TEAMS.get(team_name, {})

func load_external_texture(file_path: String, circle_clip: bool = false) -> Texture2D:
	var norm_path = file_path.replace("\\", "/").strip_edges()
	if norm_path == "":
		return null
	var cache_key = norm_path + ("#circ" if circle_clip else "")
	if _custom_texture_cache.has(cache_key):
		return _custom_texture_cache[cache_key]
	if not FileAccess.file_exists(norm_path):
		print("[CustomVS] External image missing: ", norm_path)
		return null
	var img = Image.load_from_file(norm_path)
	if img == null or img.is_empty():
		print("[CustomVS] Failed to decode image: ", norm_path)
		return null
	if img.get_format() != Image.FORMAT_RGBA8:
		img.convert(Image.FORMAT_RGBA8)
	if circle_clip:
		var w = img.get_width()
		var h = img.get_height()
		var cx = (w - 1) * 0.5
		var cy = (h - 1) * 0.5
		var max_r = min(w, h) * 0.495
		for y in range(h):
			for x in range(w):
				var dx = x - cx
				var dy = y - cy
				var dist = sqrt(dx * dx + dy * dy)
				if dist > max_r:
					var col = img.get_pixel(x, y)
					col.a = 0.0
					img.set_pixel(x, y, col)
				elif dist > max_r - 2.5:
					var edge_a = clamp((max_r - dist) / 2.5, 0.0, 1.0)
					var col = img.get_pixel(x, y)
					col.a *= edge_a
					img.set_pixel(x, y, col)
	var tex = ImageTexture.create_from_image(img)
	_custom_texture_cache[cache_key] = tex
	return tex

const LEAGUES = {
	"NATIONAL": {
		"id": "NATIONAL",
		"name": {"TR": "Milli Takımlar", "ENG": "National Teams", "ESP": "Selecciones", "POR": "Seleções", "ITA": "Nazionali", "RUS": "Сборные", "UZB": "Terma jamoalar", "DEU": "Nationalteams", "FRA": "Sélections"}
	},
	"TURKEY": {
		"id": "TURKEY",
		"name": {"TR": "Türkiye Ligi", "ENG": "Turkish League", "ESP": "Liga Turca", "POR": "Liga Turca", "ITA": "Campionato Turco", "RUS": "Лига Турции", "UZB": "Turkiya ligasi", "DEU": "Türkische Liga", "FRA": "Ligue turque"}
	},
	"ENGLAND": {
		"id": "ENGLAND",
		"name": {"TR": "İngiltere Ligi", "ENG": "English League", "ESP": "Liga Inglesa", "POR": "Liga Inglesa", "ITA": "Campionato Inglese", "RUS": "Лига Англии", "UZB": "Angliya ligasi", "DEU": "Englische Liga", "FRA": "Ligue anglaise"}
	},
	"SPAIN": {
		"id": "SPAIN",
		"name": {"TR": "İspanya Ligi", "ENG": "Spanish League", "ESP": "Liga Española", "POR": "Liga Espanhola", "ITA": "Campionato Spagnolo", "RUS": "Лига Испании", "UZB": "Ispaniya ligasi", "DEU": "Spanische Liga", "FRA": "Ligue espagnole"}
	},
	"GERMANY": {
		"id": "GERMANY",
		"name": {"TR": "Almanya Ligi", "ENG": "German League", "ESP": "Liga Alemana", "POR": "Liga Alemã", "ITA": "Campionato Tedesco", "RUS": "Лига Германии", "UZB": "Germaniya ligasi", "DEU": "Deutsche Liga", "FRA": "Ligue allemande"}
	},
	"ITALY": {
		"id": "ITALY",
		"name": {"TR": "İtalya Ligi", "ENG": "Italian League", "ESP": "Liga Italiana", "POR": "Liga Italiana", "ITA": "Campionato Italiano", "RUS": "Лига Италии", "UZB": "Italiya ligasi", "DEU": "Italienische Liga", "FRA": "Ligue italienne"}
	},
	"FRANCE": {
		"id": "FRANCE",
		"name": {"TR": "Fransa Ligi", "ENG": "French League", "ESP": "Liga Francesa", "POR": "Liga Francesa", "ITA": "Campionato Francese", "RUS": "Лига Франции", "UZB": "Fransiya ligasi", "DEU": "Französische Liga", "FRA": "Ligue française"}
	},
	"USA": {
		"id": "USA",
		"name": {"TR": "Amerika Ligi", "ENG": "American League", "ESP": "Liga Americana", "POR": "Liga Americana", "ITA": "Campionato Americano", "RUS": "Лига США", "UZB": "AQSh ligasi", "DEU": "US-Liga", "FRA": "Ligue américaine"}
	},
	"SAUDI": {
		"id": "SAUDI",
		"name": {"TR": "Suudi Ligi", "ENG": "Saudi League", "ESP": "Liga Saudí", "POR": "Liga Saudita", "ITA": "Campionato Saudita", "RUS": "Лига Саудии", "UZB": "Saudiya ligasi", "DEU": "Saudi-Liga", "FRA": "Ligue saoudienne"}
	},
	"WORLD": {
		"id": "WORLD",
		"name": {"TR": "Dünya Kulüpleri", "ENG": "World Clubs", "ESP": "Clubes del Mundo", "POR": "Clubes do Mundo", "ITA": "Club Mondiali", "RUS": "Клубы мира", "UZB": "Jahon klublari", "DEU": "Weltklubs", "FRA": "Clubs du monde"}
	}
}

var TEAM_LOGOS = {}
var TEAM_BADGES = {}

# Strictly separate club crests from national flags so short-code collisions (e.g. POR/PORTO, BRA/BRANN) never leak flags onto clubs.
const CLUB_BADGE_MAP = {
	"FB":  "res://fb1.png",
	"FEN": "res://fb1.png",
	"TS":  "res://ts1.png",
	"TRA": "res://ts1.png",
	"GS":  "res://gs1.png",
	"GAL": "res://gs1.png",
	"BJK": "res://bjk1.png",
	"BAR": "res://bar1.png",
	"RMA": "res://rma1.png",
	"ATM": "res://atm1.png",
	"JUV": "res://juv1.png",
	"INT": "res://int1.png",
	"MIL": "res://mil1.png",
	"NAP": "res://nap1.png",
	"TOR": "res://tor1.png",
	"MC":  "res://mc1.png",
	"MCI": "res://mc1.png",
	"MUN": "res://mun1.png",
	"CHE": "res://che1.png",
	"ARS": "res://ars1.png",
	"LIV": "res://liv1.png",
	"PSG": "res://psg1.png",
	"BAY": "res://bay1.png",
	"BVB": "res://bvb1.png",
	"MIA": "res://mia1.png",
	"AMD": "res://amd1.png",
	"BFK": "res://bfk1.png",
	"KAS": "res://kas1.png",
	"ANT": "res://ant1.png",
	"RIZ": "res://riz1.png",
	"KON": "res://kon1.png",
	"GÖZ": "res://goz1.png",
	"SAM": "res://sam1.png",
	"AVL": "res://avl1.png",
	"TOT": "res://tot1.png",
	"CRY": "res://cry1.png",
	"WOL": "res://wol1.png",
	"B04": "res://b041.png",
	"RBL": "res://rbl1.png",
	"ATA": "res://ata1.png",
	"ROM": "res://rom1.png",
	"LAZ": "res://laz1.png",
	"SEV": "res://sev1.png",
	"CEL": "res://cel1.png",
	"SLB": "res://slb1.png",
	"POR": "res://fcp1.png",
	"AJX": "res://ajx1.png",
	"OLY": "res://oly1.png",
	"QFK": "res://qfk1.png",
	"MAR": "res://om1.png",
	"LIL": "res://lil1.png",
	"ASM": "res://asm1.png",
	"NIC": "res://nic1.png",
	"RCL": "res://rcl1.png",
	"LAF": "res://laf1.png",
	"LAG": "res://lag1.png",
	"NYC": "res://nyc1.png",
	"NYR": "res://nyr1.png",
	"HIL": "res://hil1.png",
	"NAS": "res://nas1.png",
	"AHL": "res://ahl1.png",
	"ITT": "res://itt1.png"
}

const NATIONAL_FLAG_MAP = {
	"TUR": "res://tur1.png", "ARG": "res://arg1.png", "POR": "res://por1.png", "ENG": "res://eng1.png",
	"USA": "res://usa1.png", "ITA": "res://ita1.png", "FRA": "res://fra1.png", "ESP": "res://esp1.png",
	"GER": "res://ger1.png", "BEL": "res://bel1.png", "NED": "res://ned1.png", "CRO": "res://cro1.png",
	"DEN": "res://den1.png", "SUI": "res://sui1.png", "AUT": "res://aut1.png", "POL": "res://pol1.png",
	"SRB": "res://srb1.png", "CZE": "res://cze1.png", "SCO": "res://sco1.png", "NOR": "res://nor1.png",
	"BRA": "res://bra1.png", "URU": "res://uru1.png", "COL": "res://col1.png", "CHI": "res://chi1.png",
	"PAR": "res://par1.png", "ECU": "res://ecu1.png", "NGA": "res://nga1.png", "MAR": "res://mar1.png",
	"EGY": "res://egy1.png", "SEN": "res://sen1.png", "ALG": "res://alg1.png", "CMR": "res://cmr1.png",
	"GHA": "res://gha1.png", "JPN": "res://jpn1.png", "KOR": "res://kor1.png", "KSA": "res://ksa1.png",
	"IRN": "res://irn1.png", "AUS": "res://aus1.png", "QAT": "res://qat1.png", "MEX": "res://mex1.png",
	"CAN": "res://can1.png", "GEO": "res://geo1.png", "SWE": "res://swe1.png", "GRE": "res://gre1.png",
	"ROU": "res://rou1.png", "WAL": "res://wal1.png", "CUB": "res://cub1.png"
}

var TEAMS = {
	# --- MİLLİ TAKIMLAR ---
	"TÜRKİYE":        {"colors": [Color8(227, 10, 23), Color8(255, 255, 255)], "short": "TUR", "league": "NATIONAL", "type": "national"},
	"ARJANTİN":       {"colors": [Color8(116, 172, 223), Color8(255, 255, 255)], "short": "ARG", "league": "NATIONAL", "type": "national"},
	"PORTEKİZ":       {"colors": [Color8(255, 0, 0), Color8(0, 102, 0)], "short": "POR", "league": "NATIONAL", "type": "national"},
	"İNGİLTERE":      {"colors": [Color8(250, 250, 250), Color8(12, 35, 75)],   "short": "ENG", "league": "NATIONAL", "type": "national"},
	"ABD":            {"colors": [Color8(10, 30, 80), Color8(218, 41, 28)],     "short": "USA", "league": "NATIONAL", "type": "national"},
	"İTALYA":         {"colors": [Color8(0, 85, 175), Color8(255, 255, 255)],   "short": "ITA", "league": "NATIONAL", "type": "national"},
	# Avrupa Devleri & UEFA Uluslar Ligi
	"FRANSA":         {"colors": [Color8(0, 35, 149), Color8(255, 255, 255)],   "short": "FRA", "league": "NATIONAL", "type": "national"},
	"İSPANYA":        {"colors": [Color8(198, 11, 30), Color8(255, 196, 0)],    "short": "ESP", "league": "NATIONAL", "type": "national"},
	"ALMANYA":        {"colors": [Color8(255, 255, 255), Color8(0, 0, 0)],      "short": "GER", "league": "NATIONAL", "type": "national"},
	"BELÇİKA":        {"colors": [Color8(237, 27, 46), Color8(0, 0, 0)],        "short": "BEL", "league": "NATIONAL", "type": "national"},
	"HOLLANDA":       {"colors": [Color8(243, 111, 33), Color8(255, 255, 255)], "short": "NED", "league": "NATIONAL", "type": "national"},
	"HIRVATİSTAN":    {"colors": [Color8(255, 255, 255), Color8(255, 0, 0)],    "short": "CRO", "league": "NATIONAL", "type": "national"},
	"DANİMARKA":      {"colors": [Color8(200, 16, 46), Color8(255, 255, 255)],  "short": "DEN", "league": "NATIONAL", "type": "national"},
	"İSVİÇRE":        {"colors": [Color8(218, 41, 28), Color8(255, 255, 255)],  "short": "SUI", "league": "NATIONAL", "type": "national"},
	"AVUSTURYA":      {"colors": [Color8(237, 41, 57), Color8(255, 255, 255)],  "short": "AUT", "league": "NATIONAL", "type": "national"},
	"POLONYA":        {"colors": [Color8(255, 255, 255), Color8(220, 20, 60)],  "short": "POL", "league": "NATIONAL", "type": "national"},
	"SIRBİSTAN":      {"colors": [Color8(198, 54, 60), Color8(12, 64, 118)],    "short": "SRB", "league": "NATIONAL", "type": "national"},
	"ÇEKYA":          {"colors": [Color8(215, 20, 26), Color8(17, 69, 126)],    "short": "CZE", "league": "NATIONAL", "type": "national"},
	"İSKOÇYA":        {"colors": [Color8(0, 43, 92), Color8(255, 255, 255)],    "short": "SCO", "league": "NATIONAL", "type": "national"},
	"NORVEÇ":         {"colors": [Color8(186, 12, 47), Color8(0, 32, 91)],      "short": "NOR", "league": "NATIONAL", "type": "national"},
	# Güney Amerika & CONMEBOL Elitleri
	"BREZİLYA":       {"colors": [Color8(254, 223, 0), Color8(0, 151, 57)],     "short": "BRA", "league": "NATIONAL", "type": "national"},
	"URUGUAY":        {"colors": [Color8(85, 165, 225), Color8(0, 0, 0)],       "short": "URU", "league": "NATIONAL", "type": "national"},
	"KOLOMBİYA":      {"colors": [Color8(255, 205, 0), Color8(0, 48, 135)],     "short": "COL", "league": "NATIONAL", "type": "national"},
	"ŞİLİ":           {"colors": [Color8(213, 43, 30), Color8(0, 57, 166)],     "short": "CHI", "league": "NATIONAL", "type": "national"},
	"PARAGUAY":       {"colors": [Color8(213, 43, 30), Color8(255, 255, 255)],  "short": "PAR", "league": "NATIONAL", "type": "national"},
	"EKVADOR":        {"colors": [Color8(255, 215, 0), Color8(0, 51, 153)],     "short": "ECU", "league": "NATIONAL", "type": "national"},
	# Afrika & AFCON Yıldızları
	"NİJERYA":        {"colors": [Color8(0, 135, 81), Color8(255, 255, 255)],   "short": "NGA", "league": "NATIONAL", "type": "national"},
	"FAS":            {"colors": [Color8(193, 39, 45), Color8(0, 98, 51)],      "short": "MAR", "league": "NATIONAL", "type": "national"},
	"MISIR":          {"colors": [Color8(206, 17, 38), Color8(0, 0, 0)],        "short": "EGY", "league": "NATIONAL", "type": "national"},
	"SENEGAL":        {"colors": [Color8(0, 133, 63), Color8(253, 239, 66)],    "short": "SEN", "league": "NATIONAL", "type": "national"},
	"CEZAYİR":        {"colors": [Color8(0, 102, 51), Color8(255, 255, 255)],   "short": "ALG", "league": "NATIONAL", "type": "national"},
	"KAMERUN":        {"colors": [Color8(0, 122, 61), Color8(206, 17, 38)],     "short": "CMR", "league": "NATIONAL", "type": "national"},
	"GANA":           {"colors": [Color8(255, 255, 255), Color8(0, 0, 0)],      "short": "GHA", "league": "NATIONAL", "type": "national"},
	# Asya & Orta Doğu Devleri
	"JAPONYA":        {"colors": [Color8(0, 32, 96), Color8(255, 255, 255)],    "short": "JPN", "league": "NATIONAL", "type": "national"},
	"GÜNEY KORE":     {"colors": [Color8(235, 15, 41), Color8(10, 20, 110)],    "short": "KOR", "league": "NATIONAL", "type": "national"},
	"SUUDİ ARABİSTAN":{"colors": [Color8(0, 108, 53), Color8(255, 255, 255)],   "short": "KSA", "league": "NATIONAL", "type": "national"},
	"İRAN":           {"colors": [Color8(255, 255, 255), Color8(218, 0, 0)],    "short": "IRN", "league": "NATIONAL", "type": "national"},
	"AVUSTRALYA":     {"colors": [Color8(255, 205, 0), Color8(0, 132, 61)],     "short": "AUS", "league": "NATIONAL", "type": "national"},
	"KATAR":          {"colors": [Color8(141, 21, 58), Color8(255, 255, 255)],  "short": "QAT", "league": "NATIONAL", "type": "national"},
	# Kuzey/Orta Amerika & Avrupa Kült Ekipleri
	"MEKSİKA":        {"colors": [Color8(0, 104, 71), Color8(255, 255, 255)],   "short": "MEX", "league": "NATIONAL", "type": "national"},
	"KANADA":         {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],    "short": "CAN", "league": "NATIONAL", "type": "national"},
	"KÜBA":           {"colors": [Color8(0, 42, 143), Color8(207, 20, 43)],     "short": "CUB", "league": "NATIONAL", "type": "national"},
	"GÜRCİSTAN":      {"colors": [Color8(255, 255, 255), Color8(255, 0, 0)],    "short": "GEO", "league": "NATIONAL", "type": "national"},
	"İSVEÇ":          {"colors": [Color8(254, 204, 0), Color8(0, 106, 167)],    "short": "SWE", "league": "NATIONAL", "type": "national"},
	"YUNANİSTAN":     {"colors": [Color8(13, 94, 175), Color8(255, 255, 255)],  "short": "GRE", "league": "NATIONAL", "type": "national"},
	"ROMANYA":        {"colors": [Color8(252, 209, 22), Color8(0, 43, 127)],    "short": "ROU", "league": "NATIONAL", "type": "national"},
	"GALLER":         {"colors": [Color8(211, 17, 34), Color8(255, 255, 255)],  "short": "WAL", "league": "NATIONAL", "type": "national"},
	# --- TÜRKİYE LİGİ ---
	"GALATA FK":      {"colors": [Color8(169, 4, 50), Color8(253, 185, 18)], "short": "GAL", "league": "TURKEY", "type": "club"},
	"FENER FK":       {"colors": [Color8(255, 255, 0), Color8(0, 0, 128)],   "short": "FEN", "league": "TURKEY", "type": "club"},
	"BEŞIKTAŞ FK":    {"colors": [Color8(255, 255, 255), Color8(10, 10, 10)],"short": "BJK", "league": "TURKEY", "type": "club"},
	"TRABZON FK":     {"colors": [Color8(128, 0, 0), Color8(0, 191, 255)],   "short": "TRA", "league": "TURKEY", "type": "club"},
	"BAŞAKŞEHIR FK":  {"colors": [Color8(255, 102, 0), Color8(0, 0, 102)],   "short": "BFK", "league": "TURKEY", "type": "club"},
	"KASIMPAŞA SK":   {"colors": [Color8(255, 255, 255), Color8(0, 0, 128)], "short": "KAS", "league": "TURKEY", "type": "club"},
	"SIVAS FK":       {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)], "short": "SVS", "league": "TURKEY", "type": "club"},
	"ALANYA FK":      {"colors": [Color8(255, 165, 0), Color8(0, 128, 0)],   "short": "ALN", "league": "TURKEY", "type": "club"},
	"RIZE FK":        {"colors": [Color8(0, 128, 0), Color8(0, 0, 255)],     "short": "RIZ", "league": "TURKEY", "type": "club"},
	"ANTALYA FK":     {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)], "short": "ANT", "league": "TURKEY", "type": "club"},
	"ANTEP SC":       {"colors": [Color8(200, 16, 46), Color8(10, 10, 10)],  "short": "GFK", "league": "TURKEY", "type": "club"},
	"KONYA FK":       {"colors": [Color8(0, 128, 0), Color8(255, 255, 255)], "short": "KON", "league": "TURKEY", "type": "club"},
	"KAYSERI FK":     {"colors": [Color8(255, 204, 0), Color8(255, 0, 0)],   "short": "KAY", "league": "TURKEY", "type": "club"},
	"BODRUM SC":      {"colors": [Color8(0, 128, 0), Color8(255, 255, 255)], "short": "BOD", "league": "TURKEY", "type": "club"},
	"EYÜP FK":        {"colors": [Color8(230, 230, 250), Color8(255, 215, 0)],"short": "EYP", "league": "TURKEY", "type": "club"},
	"GÖZTEPE FC":     {"colors": [Color8(255, 215, 0), Color8(255, 0, 0)],   "short": "GÖZ", "league": "TURKEY", "type": "club"},
	"SAMSUN FK":      {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)], "short": "SAM", "league": "TURKEY", "type": "club"},
	"KOCAELI FK":     {"colors": [Color8(0, 128, 0), Color8(10, 10, 10)],    "short": "KOC", "league": "TURKEY", "type": "club"},
	"KARAGÜMRÜK SC":  {"colors": [Color8(255, 0, 0), Color8(10, 10, 10)],    "short": "FKG", "league": "TURKEY", "type": "club"},
	"GENÇLER FK":     {"colors": [Color8(200, 16, 46), Color8(10, 10, 10)],  "short": "GEN", "league": "TURKEY", "type": "club"},
	"HATAY FK":       {"colors": [Color8(128, 0, 0), Color8(255, 255, 255)], "short": "HAT", "league": "TURKEY", "type": "club"},
	"ADANA D. FC":    {"colors": [Color8(0, 0, 255), Color8(173, 216, 230)], "short": "ADS", "league": "TURKEY", "type": "club"},
	"AMED FK":        {"colors": [Color8(0, 132, 61), Color8(215, 25, 32)],   "short": "AMD", "league": "TURKEY", "type": "club"},

	# --- İNGİLTERE LİGİ ---
	"N. FOREST":      {"colors": [Color8(229, 30, 42), Color8(255, 255, 255)],"short": "NFO", "league": "ENGLAND", "type": "club"},
	"MANCHESTER C.":  {"colors": [Color8(108, 171, 221), Color8(255, 255, 255)],"short": "MCI", "league": "ENGLAND", "type": "club"},
	"LIVERPOOL SC":   {"colors": [Color8(200, 16, 46), Color8(255, 255, 255)],  "short": "LIV", "league": "ENGLAND", "type": "club"},
	"ARSENAL SC":     {"colors": [Color8(239, 1, 7), Color8(255, 255, 255)],    "short": "ARS", "league": "ENGLAND", "type": "club"},
	"ASTON V.":       {"colors": [Color8(103, 14, 54), Color8(149, 191, 229)],  "short": "AVL", "league": "ENGLAND", "type": "club"},
	"TOTTENHAM L.":   {"colors": [Color8(255, 255, 255), Color8(19, 34, 87)],   "short": "TOT", "league": "ENGLAND", "type": "club"},
	"MANCHESTER U.":  {"colors": [Color8(218, 41, 28), Color8(255, 255, 255)],  "short": "MUN", "league": "ENGLAND", "type": "club"},
	"CHELSEA SC":     {"colors": [Color8(3, 70, 148), Color8(255, 255, 255)],   "short": "CHE", "league": "ENGLAND", "type": "club"},
	"NEWCASTLE U.":   {"colors": [Color8(0, 0, 0), Color8(255, 255, 255)],    "short": "NEW", "league": "ENGLAND", "type": "club"},
	"BOURNEMOUTH SC": {"colors": [Color8(200, 16, 46), Color8(0, 0, 0)],        "short": "BOU", "league": "ENGLAND", "type": "club"},
	"BRENTFORD SC":   {"colors": [Color8(227, 6, 19), Color8(255, 255, 255)],   "short": "BRE", "league": "ENGLAND", "type": "club"},
	"BRIGHTON C.":    {"colors": [Color8(0, 87, 184), Color8(255, 255, 255)],   "short": "BHA", "league": "ENGLAND", "type": "club"},
	"BURNLEY SC":     {"colors": [Color8(108, 29, 69), Color8(153, 214, 234)],  "short": "BUR", "league": "ENGLAND", "type": "club"},
	"EVERTON SC":     {"colors": [Color8(0, 51, 153), Color8(255, 255, 255)],   "short": "EVE", "league": "ENGLAND", "type": "club"},
	"FULHAM SC":      {"colors": [Color8(255, 255, 255), Color8(0, 0, 0)],      "short": "FUL", "league": "ENGLAND", "type": "club"},
	"LEEDS U.":       {"colors": [Color8(255, 255, 255), Color8(29, 66, 138)],  "short": "LEE", "league": "ENGLAND", "type": "club"},
	"C. PALACE":      {"colors": [Color8(27, 69, 143), Color8(196, 18, 46)],    "short": "CRY", "league": "ENGLAND", "type": "club"},
	"SUNDERLAND SC":  {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],    "short": "SUN", "league": "ENGLAND", "type": "club"},
	"WEST HAM L.":    {"colors": [Color8(122, 38, 58), Color8(27, 177, 231)],   "short": "WHU", "league": "ENGLAND", "type": "club"},
	"WOLVES SC":      {"colors": [Color8(253, 185, 19), Color8(0, 0, 0)],       "short": "WOL", "league": "ENGLAND", "type": "club"},

	# --- İSPANYA LİGİ ---
	"R. MADRID":      {"colors": [Color8(255, 255, 255), Color8(255, 215, 0)],"short": "RMA", "league": "SPAIN", "type": "club"},
	"BARSELONA SC":   {"colors": [Color8(0, 77, 152), Color8(165, 0, 68)],    "short": "BAR", "league": "SPAIN", "type": "club"},
	"A. MADRID":      {"colors": [Color8(203, 53, 36), Color8(255, 255, 255)],"short": "ATM", "league": "SPAIN", "type": "club"},
	"GIRONA SC":      {"colors": [Color8(200, 16, 46), Color8(255, 255, 255)],"short": "GIR", "league": "SPAIN", "type": "club"},
	"C. VIGO":        {"colors": [Color8(138, 195, 238), Color8(255, 255, 255)],"short": "CEL", "league": "SPAIN", "type": "club"},
	"BILBAO CF":      {"colors": [Color8(237, 28, 36), Color8(255, 255, 255)], "short": "ATH", "league": "SPAIN", "type": "club"},
	"R. SOCIEDAD":    {"colors": [Color8(0, 103, 177), Color8(255, 255, 255)], "short": "RSO", "league": "SPAIN", "type": "club"},
	"VILLARREAL SC":  {"colors": [Color8(255, 230, 0), Color8(0, 0, 102)],     "short": "VIL", "league": "SPAIN", "type": "club"},
	"VALENCIA SC":    {"colors": [Color8(255, 255, 255), Color8(0, 0, 0)],     "short": "VAL", "league": "SPAIN", "type": "club"},
	"SEVILLA SC":     {"colors": [Color8(255, 255, 255), Color8(218, 41, 28)], "short": "SEV", "league": "SPAIN", "type": "club"},
	"R. BETIS":       {"colors": [Color8(0, 148, 72), Color8(255, 255, 255)],  "short": "BET", "league": "SPAIN", "type": "club"},
	"OSASUNA SC":     {"colors": [Color8(193, 29, 39), Color8(0, 27, 73)],     "short": "OSA", "league": "SPAIN", "type": "club"},
	"MALLORCA SC":    {"colors": [Color8(226, 0, 26), Color8(0, 0, 0)],        "short": "MLL", "league": "SPAIN", "type": "club"},
	"ALAVES SC":      {"colors": [Color8(0, 68, 148), Color8(255, 255, 255)],  "short": "ALA", "league": "SPAIN", "type": "club"},
	"R. VALLECANO":   {"colors": [Color8(255, 255, 255), Color8(227, 6, 19)],  "short": "RAY", "league": "SPAIN", "type": "club"},
	"GETAFE SC":      {"colors": [Color8(0, 75, 151), Color8(255, 255, 255)],  "short": "GET", "league": "SPAIN", "type": "club"},
	"ESPANYOL BC":    {"colors": [Color8(0, 122, 195), Color8(255, 255, 255)], "short": "ESP", "league": "SPAIN", "type": "club"},
	"ELCHE SC":       {"colors": [Color8(0, 100, 0), Color8(255, 255, 255)],   "short": "ELC", "league": "SPAIN", "type": "club"},
	"OVIEDO SC":      {"colors": [Color8(0, 51, 160), Color8(255, 255, 255)],  "short": "OVI", "league": "SPAIN", "type": "club"},
	"LEVANTE SC":     {"colors": [Color8(0, 51, 102), Color8(153, 0, 51)],     "short": "LEV", "league": "SPAIN", "type": "club"},

	# --- ALMANYA LİGİ ---
	"MÜNIH B.":       {"colors": [Color8(220, 5, 45), Color8(255, 255, 255)], "short": "BAY", "league": "GERMANY", "type": "club"},
	"DORTMUND SC":    {"colors": [Color8(253, 225, 0), Color8(10, 10, 10)],   "short": "BVB", "league": "GERMANY", "type": "club"},
	"LEVERKUSEN SC":  {"colors": [Color8(10, 10, 10), Color8(227, 34, 25)],   "short": "B04", "league": "GERMANY", "type": "club"},
	"LEIPZIG SC":     {"colors": [Color8(255, 255, 255), Color8(221, 5, 43)], "short": "RBL", "league": "GERMANY", "type": "club"},
	"STUTTGART SC":   {"colors": [Color8(255, 255, 255), Color8(227, 34, 25)],"short": "VFB", "league": "GERMANY", "type": "club"},
	"AUGSBURG SC":    {"colors": [Color8(255, 255, 255), Color8(186, 32, 38)], "short": "AUG", "league": "GERMANY", "type": "club"},
	"FRANKFURT SC":   {"colors": [Color8(0, 0, 0), Color8(227, 34, 25)],       "short": "FRA", "league": "GERMANY", "type": "club"},
	"FREIBURG SC":    {"colors": [Color8(218, 41, 28), Color8(255, 255, 255)], "short": "FRE", "league": "GERMANY", "type": "club"},
	"HAMBURG C.":     {"colors": [Color8(0, 85, 164), Color8(255, 255, 255)],  "short": "HSV", "league": "GERMANY", "type": "club"},
	"HEIDENHEIM SC":  {"colors": [Color8(227, 34, 25), Color8(0, 51, 160)],    "short": "HEI", "league": "GERMANY", "type": "club"},
	"HOFFENHEIM SC":  {"colors": [Color8(0, 92, 169), Color8(255, 255, 255)],  "short": "HOF", "league": "GERMANY", "type": "club"},
	"KÖLN SC":        {"colors": [Color8(227, 34, 25), Color8(255, 255, 255)], "short": "KÖL", "league": "GERMANY", "type": "club"},
	"MAINZ SC":       {"colors": [Color8(237, 28, 36), Color8(255, 255, 255)], "short": "MAI", "league": "GERMANY", "type": "club"},
	"M. GLADBACH":    {"colors": [Color8(0, 0, 0), Color8(255, 255, 255)],     "short": "BMG", "league": "GERMANY", "type": "club"},
	"ST. PAULI SC":   {"colors": [Color8(105, 57, 4), Color8(255, 255, 255)],  "short": "STP", "league": "GERMANY", "type": "club"},
	"U. BERLIN":      {"colors": [Color8(218, 41, 28), Color8(255, 255, 255)], "short": "UNB", "league": "GERMANY", "type": "club"},
	"W. BREMEN":      {"colors": [Color8(29, 162, 83), Color8(255, 255, 255)], "short": "WER", "league": "GERMANY", "type": "club"},
	"WOLFSBURG SC":   {"colors": [Color8(98, 179, 48), Color8(255, 255, 255)], "short": "WOB", "league": "GERMANY", "type": "club"},

	# --- İTALYA LİGİ ---
	"INTER M.":       {"colors": [Color8(0, 102, 187), Color8(10, 10, 10)],   "short": "INT", "league": "ITALY", "type": "club"},
	"AC MILANO":      {"colors": [Color8(251, 9, 11), Color8(10, 10, 10)],    "short": "MIL", "league": "ITALY", "type": "club"},
	"JUVE SC":        {"colors": [Color8(255, 255, 255), Color8(10, 10, 10)], "short": "JUV", "league": "ITALY", "type": "club"},
	"ATALANTA B.":    {"colors": [Color8(30, 113, 184), Color8(10, 10, 10)],  "short": "ATA", "league": "ITALY", "type": "club"},
	"ROMA SC":        {"colors": [Color8(134, 38, 51), Color8(240, 188, 66)], "short": "ROM", "league": "ITALY", "type": "club"},
	"LAZIO SC":       {"colors": [Color8(135, 206, 235), Color8(255, 255, 255)],"short": "LAZ", "league": "ITALY", "type": "club"},
	"BOLOGNA SC":     {"colors": [Color8(158, 27, 50), Color8(26, 35, 66)],   "short": "BOL", "league": "ITALY", "type": "club"},
	"CAGLIARI SC":    {"colors": [Color8(163, 19, 51), Color8(0, 35, 80)],     "short": "CAG", "league": "ITALY", "type": "club"},
	"COMO SC":        {"colors": [Color8(0, 71, 169), Color8(255, 255, 255)],  "short": "COM", "league": "ITALY", "type": "club"},
	"CREMONESE SC":   {"colors": [Color8(130, 130, 130), Color8(227, 34, 25)], "short": "CRE", "league": "ITALY", "type": "club"},
	"FIRENZE SC":     {"colors": [Color8(72, 46, 146), Color8(255, 255, 255)], "short": "FIO", "league": "ITALY", "type": "club"},
	"GENOA SC":       {"colors": [Color8(166, 28, 49), Color8(0, 36, 81)],     "short": "GNO", "league": "ITALY", "type": "club"},
	"LECCE SC":       {"colors": [Color8(255, 217, 0), Color8(227, 34, 25)],   "short": "LEC", "league": "ITALY", "type": "club"},
	"NAPOLI SC":      {"colors": [Color8(18, 160, 215), Color8(255, 255, 255)],"short": "NAP", "league": "ITALY", "type": "club"},
	"PARMA SC":       {"colors": [Color8(255, 204, 0), Color8(0, 51, 153)],    "short": "PAR", "league": "ITALY", "type": "club"},
	"PISA SC":        {"colors": [Color8(0, 0, 0), Color8(0, 84, 166)],       "short": "PIS", "league": "ITALY", "type": "club"},
	"SASSUOLO SC":    {"colors": [Color8(0, 160, 90), Color8(0, 0, 0)],        "short": "SAS", "league": "ITALY", "type": "club"},
	"TORINO SC":      {"colors": [Color8(138, 30, 50), Color8(255, 255, 255)], "short": "TOR", "league": "ITALY", "type": "club"},
	"UDINESE C.":     {"colors": [Color8(0, 0, 0), Color8(255, 255, 255)],     "short": "UDI", "league": "ITALY", "type": "club"},
	"VERONA SC":      {"colors": [Color8(0, 51, 102), Color8(255, 204, 0)],    "short": "VER", "league": "ITALY", "type": "club"},

	# --- FRANSA LİGİ ---
	"PARIS SC":       {"colors": [Color8(0, 65, 112), Color8(218, 41, 28)],   "short": "PSG", "league": "FRANCE", "type": "club"},
	"LILLE SC":       {"colors": [Color8(238, 36, 54), Color8(0, 51, 102)],   "short": "LIL", "league": "FRANCE", "type": "club"},
	"MONACO SC":      {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],  "short": "ASM", "league": "FRANCE", "type": "club"},
	"MARSILYA SC":    {"colors": [Color8(255, 255, 255), Color8(0, 150, 214)], "short": "MAR", "league": "FRANCE", "type": "club"},
	"LYON SC":        {"colors": [Color8(255, 255, 255), Color8(218, 41, 28)], "short": "LYO", "league": "FRANCE", "type": "club"},
	"LENS SC":        {"colors": [Color8(237, 28, 36), Color8(255, 215, 0)],   "short": "RCL", "league": "FRANCE", "type": "club"},
	"NICE SC":        {"colors": [Color8(218, 41, 28), Color8(0, 0, 0)],       "short": "NIC", "league": "FRANCE", "type": "club"},
	"RENNES SC":      {"colors": [Color8(227, 34, 25), Color8(0, 0, 0)],       "short": "REN", "league": "FRANCE", "type": "club"},
	"STRASBOURG SC":  {"colors": [Color8(0, 82, 159), Color8(255, 255, 255)],  "short": "STR", "league": "FRANCE", "type": "club"},
	"REIMS SC":       {"colors": [Color8(226, 0, 26), Color8(255, 255, 255)],  "short": "SDR", "league": "FRANCE", "type": "club"},
	"TOULOUSE SC":    {"colors": [Color8(92, 45, 145), Color8(255, 255, 255)], "short": "TFC", "league": "FRANCE", "type": "club"},
	"NANTES SC":      {"colors": [Color8(253, 233, 34), Color8(0, 100, 50)],   "short": "FCN", "league": "FRANCE", "type": "club"},
	"MONTPELLIER SC": {"colors": [Color8(0, 35, 96), Color8(243, 108, 33)],    "short": "MHS", "league": "FRANCE", "type": "club"},
	"ANGERS SC":      {"colors": [Color8(0, 0, 0), Color8(255, 255, 255)],     "short": "SCO", "league": "FRANCE", "type": "club"},
	"BREST SC":       {"colors": [Color8(226, 0, 26), Color8(255, 255, 255)],  "short": "SB2", "league": "FRANCE", "type": "club"},
	"LE HAVRE C.":    {"colors": [Color8(111, 172, 222), Color8(0, 31, 73)],   "short": "HAC", "league": "FRANCE", "type": "club"},
	"AUXERRE SC":     {"colors": [Color8(255, 255, 255), Color8(0, 68, 148)],  "short": "AJA", "league": "FRANCE", "type": "club"},
	"ST. ETIENNE C.": {"colors": [Color8(0, 102, 51), Color8(255, 255, 255)],  "short": "ASE", "league": "FRANCE", "type": "club"},

	# --- AMERİKA LİGİ ---
	"MIAMI INTER":    {"colors": [Color8(244, 181, 205), Color8(0, 0, 0)],     "short": "MIA", "league": "USA", "type": "club"},
	"LA SC":          {"colors": [Color8(0, 0, 0), Color8(195, 158, 109)],     "short": "LAF", "league": "USA", "type": "club"},
	"LA GALAKSI":     {"colors": [Color8(0, 36, 93), Color8(255, 210, 0)],     "short": "LAG", "league": "USA", "type": "club"},
	"COLUMBUS C.":    {"colors": [Color8(255, 223, 0), Color8(0, 0, 0)],       "short": "CCW", "league": "USA", "type": "club"},
	"CINCINNATI C.":  {"colors": [Color8(240, 83, 35), Color8(38, 59, 128)],   "short": "CIN", "league": "USA", "type": "club"},
	"SEATTLE S.":     {"colors": [Color8(93, 151, 50), Color8(0, 85, 149)],    "short": "SEA", "league": "USA", "type": "club"},
	"NY CITY":        {"colors": [Color8(108, 172, 228), Color8(4, 30, 66)],   "short": "NYC", "league": "USA", "type": "club"},
	"NY BULLS":       {"colors": [Color8(226, 24, 54), Color8(255, 255, 255)], "short": "NYR", "league": "USA", "type": "club"},
	"ATLANTA U.":     {"colors": [Color8(128, 0, 0), Color8(0, 0, 0)],         "short": "ATL", "league": "USA", "type": "club"},
	"PORTLAND T.":    {"colors": [Color8(0, 72, 39), Color8(234, 170, 0)],     "short": "PTL", "league": "USA", "type": "club"},
	"ORLANDO C.":     {"colors": [Color8(99, 52, 146), Color8(255, 255, 255)], "short": "ORL", "league": "USA", "type": "club"},
	"HOUSTON D.":     {"colors": [Color8(255, 107, 0), Color8(0, 0, 0)],       "short": "HOU", "league": "USA", "type": "club"},
	"R. SALT LAKE":   {"colors": [Color8(179, 11, 34), Color8(1, 31, 91)],     "short": "RSL", "league": "USA", "type": "club"},
	"PHILA U.":       {"colors": [Color8(0, 45, 85), Color8(179, 163, 105)],   "short": "PHI", "league": "USA", "type": "club"},
	"KANSAS CITY S.": {"colors": [Color8(145, 176, 213), Color8(0, 42, 92)],   "short": "SKC", "league": "USA", "type": "club"},
	"NEW ENGLAND R.": {"colors": [Color8(226, 24, 54), Color8(0, 43, 92)],     "short": "NER", "league": "USA", "type": "club"},
	"NASHVILLE C.":   {"colors": [Color8(236, 232, 58), Color8(31, 22, 70)],   "short": "NSC", "league": "USA", "type": "club"},
	"DALLAS SC":      {"colors": [Color8(226, 24, 54), Color8(0, 62, 126)],    "short": "DAL", "league": "USA", "type": "club"},
	"VANCOUVER C.":   {"colors": [Color8(0, 36, 94), Color8(255, 255, 255)],   "short": "VAN", "league": "USA", "type": "club"},
	"MINNESOTA U.":   {"colors": [Color8(135, 142, 144), Color8(122, 184, 237)],"short": "MIN", "league": "USA", "type": "club"},
	"COLORADO R.":    {"colors": [Color8(134, 38, 51), Color8(139, 171, 204)], "short": "COL", "league": "USA", "type": "club"},
	"CHARLOTTE SC":   {"colors": [Color8(0, 133, 202), Color8(0, 0, 0)],       "short": "CHR", "league": "USA", "type": "club"},
	"SAN JOSE E.":    {"colors": [Color8(0, 0, 0), Color8(0, 81, 186)],        "short": "SJE", "league": "USA", "type": "club"},
	"AUSTIN SC":      {"colors": [Color8(0, 180, 81), Color8(0, 0, 0)],        "short": "AUS", "league": "USA", "type": "club"},
	"CHICAGO F.":     {"colors": [Color8(255, 0, 0), Color8(0, 42, 92)],       "short": "CHI", "league": "USA", "type": "club"},
	"WASHINGTON DC":  {"colors": [Color8(0, 0, 0), Color8(239, 62, 66)],       "short": "DCU", "league": "USA", "type": "club"},
	"MONTREAL SC":    {"colors": [Color8(0, 51, 160), Color8(0, 0, 0)],        "short": "MTL", "league": "USA", "type": "club"},
	"ST. LOUIS C.":   {"colors": [Color8(226, 24, 54), Color8(0, 43, 92)],     "short": "STL", "league": "USA", "type": "club"},
	"TORONTO SC":     {"colors": [Color8(227, 38, 54), Color8(32, 42, 68)],    "short": "TFC", "league": "USA", "type": "club"},
	"SAN DIEGO SC":   {"colors": [Color8(0, 193, 213), Color8(0, 0, 0)],       "short": "SDF", "league": "USA", "type": "club"},

	# --- SUUDİ LİGİ ---
	"HILAL SC":       {"colors": [Color8(0, 94, 184), Color8(255, 255, 255)],  "short": "HIL", "league": "SAUDI", "type": "club"},
	"NASSR SC":       {"colors": [Color8(254, 209, 65), Color8(0, 52, 120)],   "short": "NAS", "league": "SAUDI", "type": "club"},
	"AHLI SC":        {"colors": [Color8(0, 166, 81), Color8(255, 255, 255)],  "short": "AHL", "league": "SAUDI", "type": "club"},
	"ITTIHAD SC":     {"colors": [Color8(255, 215, 0), Color8(0, 0, 0)],       "short": "ITT", "league": "SAUDI", "type": "club"},
	"SHABAB SC":      {"colors": [Color8(255, 255, 255), Color8(0, 0, 0)],     "short": "SHA", "league": "SAUDI", "type": "club"},
	"TAAWOUN SC":     {"colors": [Color8(255, 215, 0), Color8(0, 51, 153)],    "short": "TAA", "league": "SAUDI", "type": "club"},
	"ETTIFAQ SC":     {"colors": [Color8(0, 128, 64), Color8(255, 255, 255)],  "short": "ETT", "league": "SAUDI", "type": "club"},
	"DAMAC SC":       {"colors": [Color8(255, 0, 0), Color8(255, 215, 0)],     "short": "DAM", "league": "SAUDI", "type": "club"},
	"FAYHA SC":       {"colors": [Color8(255, 165, 0), Color8(0, 0, 255)],     "short": "FAY", "league": "SAUDI", "type": "club"},
	"FATEH SC":       {"colors": [Color8(0, 100, 0), Color8(255, 255, 255)],   "short": "FAT", "league": "SAUDI", "type": "club"},
	"RIYADH SC":      {"colors": [Color8(255, 0, 0), Color8(0, 0, 0)],         "short": "RIY", "league": "SAUDI", "type": "club"},
	"WEHDA SC":       {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],   "short": "WEH", "league": "SAUDI", "type": "club"},
	"KHALEEJ SC":     {"colors": [Color8(255, 255, 0), Color8(0, 128, 0)],     "short": "KHA", "league": "SAUDI", "type": "club"},
	"RAED SC":        {"colors": [Color8(255, 0, 0), Color8(0, 0, 0)],         "short": "RAE", "league": "SAUDI", "type": "club"},
	"QADSIAH SC":     {"colors": [Color8(255, 0, 0), Color8(255, 255, 0)],     "short": "QAD", "league": "SAUDI", "type": "club"},
	"OKHDOOD SC":     {"colors": [Color8(0, 191, 255), Color8(255, 255, 255)], "short": "OKH", "league": "SAUDI", "type": "club"},
	"NEOM SC":        {"colors": [Color8(0, 0, 139), Color8(255, 215, 0)],     "short": "NEO", "league": "SAUDI", "type": "club"},
	"KHOLOOD SC":     {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],   "short": "KHO", "league": "SAUDI", "type": "club"},

	# --- DÜNYA KULÜPLERİ ---
	"BRUGGE SC":      {"colors": [Color8(0, 0, 0), Color8(0, 116, 217)],       "short": "CLB", "league": "WORLD", "type": "club"},
	"KARABAĞ SC":     {"colors": [Color8(0, 0, 128), Color8(227, 141, 26)],    "short": "QFK", "league": "WORLD", "type": "club"},
	"OLYMPIAKOS SC":  {"colors": [Color8(255, 255, 255), Color8(221, 0, 0)],   "short": "OLY", "league": "WORLD", "type": "club"},
	"BODO SC":        {"colors": [Color8(255, 220, 0), Color8(0, 0, 0)],       "short": "BOD", "league": "WORLD", "type": "club"},
	"BENFICA SC":     {"colors": [Color8(232, 48, 48), Color8(255, 255, 255)], "short": "SLB", "league": "WORLD", "type": "club"},
	"SPORTING L.":    {"colors": [Color8(0, 128, 0), Color8(255, 255, 255)],   "short": "SCP", "league": "WORLD", "type": "club"},
	"PORTO SC":       {"colors": [Color8(0, 0, 255), Color8(255, 255, 255)],   "short": "POR", "league": "WORLD", "type": "club"},
	"AJAX A.":        {"colors": [Color8(255, 255, 255), Color8(210, 18, 46)], "short": "AJX", "league": "WORLD", "type": "club"},
	"PSV E.":         {"colors": [Color8(255, 0, 0), Color8(255, 255, 255)],   "short": "PSV", "league": "WORLD", "type": "club"},
	"ROTTERDAM SC":   {"colors": [Color8(255, 255, 255), Color8(255, 0, 0)],   "short": "FEY", "league": "WORLD", "type": "club"},
	"ATINA Y.":       {"colors": [Color8(0, 123, 58), Color8(255, 255, 255)],  "short": "PAO", "league": "WORLD", "type": "club"},
	"V. PLZEN":       {"colors": [Color8(237, 27, 36), Color8(0, 77, 152)],    "short": "PLZ", "league": "WORLD", "type": "club"},
	"D. ZAGREB":      {"colors": [Color8(0, 51, 153), Color8(255, 255, 255)],  "short": "DZG", "league": "WORLD", "type": "club"},
	"GENK SC":        {"colors": [Color8(0, 71, 156), Color8(255, 255, 255)],  "short": "GNK", "league": "WORLD", "type": "club"},
	"BRANN SC":       {"colors": [Color8(226, 0, 26), Color8(255, 255, 255)],  "short": "BRA", "league": "WORLD", "type": "club"},
	"PAOK SC":        {"colors": [Color8(0, 0, 0), Color8(255, 255, 255)],     "short": "PAOK", "league": "WORLD", "type": "club"},
	"LUDOGORETS SC":  {"colors": [Color8(13, 104, 56), Color8(255, 255, 255)], "short": "LUD", "league": "WORLD", "type": "club"},
	"FERENCVAROS SC": {"colors": [Color8(28, 127, 55), Color8(255, 255, 255)], "short": "FER", "league": "WORLD", "type": "club"},
	"KIZILYILDIZ":    {"colors": [Color8(208, 16, 35), Color8(255, 255, 255)], "short": "CZV", "league": "WORLD", "type": "club"},
	"CELTIC SC":      {"colors": [Color8(0, 128, 0), Color8(255, 255, 255)],   "short": "CLT", "league": "WORLD", "type": "club"}
}

# Localized display names for the 47 national teams only (clubs stay canonical across all languages).
const NATIONAL_NAMES = {
	"TÜRKİYE":         {"TR": "TÜRKİYE",         "ENG": "TURKEY",         "ESP": "TURQUÍA",        "POR": "TURQUIA",        "ITA": "TURCHIA",       "RUS": "ТУРЦИЯ",           "UZB": "TURKIYA",          "DEU": "TÜRKEI",        "FRA": "TURQUIE"},
	"ARJANTİN":        {"TR": "ARJANTİN",        "ENG": "ARGENTINA",      "ESP": "ARGENTINA",      "POR": "ARGENTINA",      "ITA": "ARGENTINA",     "RUS": "АРГЕНТИНА",        "UZB": "ARGENTINA",        "DEU": "ARGENTINIEN",   "FRA": "ARGENTINE"},
	"PORTEKİZ":        {"TR": "PORTEKİZ",        "ENG": "PORTUGAL",       "ESP": "PORTUGAL",       "POR": "PORTUGAL",       "ITA": "PORTOGALLO",    "RUS": "ПОРТУГАЛИЯ",       "UZB": "PORTUGALIYA",      "DEU": "PORTUGAL",      "FRA": "PORTUGAL"},
	"İNGİLTERE":       {"TR": "İNGİLTERE",       "ENG": "ENGLAND",        "ESP": "INGLATERRA",     "POR": "INGLATERRA",     "ITA": "INGHILTERRA",   "RUS": "АНГЛИЯ",           "UZB": "ANGLIYA",          "DEU": "ENGLAND",       "FRA": "ANGLETERRE"},
	"ABD":             {"TR": "ABD",             "ENG": "USA",            "ESP": "ESTADOS UNIDOS", "POR": "ESTADOS UNIDOS", "ITA": "USA",           "RUS": "США",              "UZB": "AQSH",             "DEU": "USA",           "FRA": "ÉTATS-UNIS"},
	"İTALYA":          {"TR": "İTALYA",          "ENG": "ITALY",          "ESP": "ITALIA",         "POR": "ITÁLIA",         "ITA": "ITALIA",        "RUS": "ИТАЛИЯ",           "UZB": "ITALIYA",          "DEU": "ITALIEN",       "FRA": "ITALIE"},
	"FRANSA":          {"TR": "FRANSA",          "ENG": "FRANCE",         "ESP": "FRANCIA",        "POR": "FRANÇA",         "ITA": "FRANCIA",       "RUS": "ФРАНЦИЯ",          "UZB": "FRANSIYA",         "DEU": "FRANKREICH",    "FRA": "FRANCE"},
	"İSPANYA":         {"TR": "İSPANYA",         "ENG": "SPAIN",          "ESP": "ESPAÑA",         "POR": "ESPANHA",        "ITA": "SPAGNA",        "RUS": "ИСПАНИЯ",          "UZB": "ISPANIYA",         "DEU": "SPANIEN",       "FRA": "ESPAGNE"},
	"ALMANYA":         {"TR": "ALMANYA",         "ENG": "GERMANY",        "ESP": "ALEMANIA",       "POR": "ALEMANHA",       "ITA": "GERMANIA",      "RUS": "ГЕРМАНИЯ",         "UZB": "GERMANIYA",        "DEU": "DEUTSCHLAND",   "FRA": "ALLEMAGNE"},
	"BELÇİKA":         {"TR": "BELÇİKA",         "ENG": "BELGIUM",        "ESP": "BÉLGICA",        "POR": "BÉLGICA",        "ITA": "BELGIO",        "RUS": "БЕЛЬГИЯ",          "UZB": "BELGIYA",          "DEU": "BELGIEN",       "FRA": "BELGIQUE"},
	"HOLLANDA":        {"TR": "HOLLANDA",        "ENG": "NETHERLANDS",    "ESP": "PAÍSES BAJOS",   "POR": "PAÍSES BAIXOS",  "ITA": "PAESI BASSI",   "RUS": "НИДЕРЛАНДЫ",       "UZB": "NIDERLANDIYA",     "DEU": "NIEDERLANDE",   "FRA": "PAYS-BAS"},
	"HIRVATİSTAN":     {"TR": "HIRVATİSTAN",     "ENG": "CROATIA",        "ESP": "CROACIA",        "POR": "CROÁCIA",        "ITA": "CROAZIA",       "RUS": "ХОРВАТИЯ",         "UZB": "XORVATIYA",        "DEU": "KROATIEN",      "FRA": "CROATIE"},
	"DANİMARKA":       {"TR": "DANİMARKA",       "ENG": "DENMARK",        "ESP": "DINAMARCA",      "POR": "DINAMARCA",      "ITA": "DANIMARCA",     "RUS": "ДАНИЯ",            "UZB": "DANIYA",           "DEU": "DÄNEMARK",      "FRA": "DANEMARK"},
	"İSVİÇRE":         {"TR": "İSVİÇRE",         "ENG": "SWITZERLAND",    "ESP": "SUIZA",          "POR": "SUÍÇA",          "ITA": "SVIZZERA",      "RUS": "ШВЕЙЦАРИЯ",        "UZB": "SHVEYTSARIYA",     "DEU": "SCHWEIZ",       "FRA": "SUISSE"},
	"AVUSTURYA":       {"TR": "AVUSTURYA",       "ENG": "AUSTRIA",        "ESP": "AUSTRIA",        "POR": "ÁUSTRIA",        "ITA": "AUSTRIA",       "RUS": "АВСТРИЯ",          "UZB": "AVSTRIYA",         "DEU": "ÖSTERREICH",    "FRA": "AUTRICHE"},
	"POLONYA":         {"TR": "POLONYA",         "ENG": "POLAND",         "ESP": "POLONIA",        "POR": "POLÓNIA",        "ITA": "POLONIA",       "RUS": "ПОЛЬША",           "UZB": "POLSHA",           "DEU": "POLEN",         "FRA": "POLOGNE"},
	"SIRBİSTAN":       {"TR": "SIRBİSTAN",       "ENG": "SERBIA",         "ESP": "SERBIA",         "POR": "SÉRVIA",         "ITA": "SERBIA",        "RUS": "СЕРБИЯ",           "UZB": "SERBIYA",          "DEU": "SERBIEN",       "FRA": "SERBIE"},
	"ÇEKYA":           {"TR": "ÇEKYA",           "ENG": "CZECHIA",        "ESP": "CHEQUIA",        "POR": "CHÉQUIA",        "ITA": "CECHIA",        "RUS": "ЧЕХИЯ",            "UZB": "CHEXIYA",          "DEU": "TSCHECHIEN",    "FRA": "TCHÉQUIE"},
	"İSKOÇYA":         {"TR": "İSKOÇYA",         "ENG": "SCOTLAND",       "ESP": "ESCOCIA",        "POR": "ESCÓCIA",        "ITA": "SCOZIA",        "RUS": "ШОТЛАНДИЯ",        "UZB": "SHOTLANDIYA",      "DEU": "SCHOTTLAND",    "FRA": "ÉCOSSE"},
	"NORVEÇ":          {"TR": "NORVEÇ",          "ENG": "NORWAY",         "ESP": "NORUEGA",        "POR": "NORUEGA",        "ITA": "NORVEGIA",      "RUS": "НОРВЕГИЯ",         "UZB": "NORVEGIYA",        "DEU": "NORWEGEN",      "FRA": "NORVÈGE"},
	"BREZİLYA":        {"TR": "BREZİLYA",        "ENG": "BRAZIL",         "ESP": "BRASIL",         "POR": "BRASIL",         "ITA": "BRASILE",       "RUS": "БРАЗИЛИЯ",         "UZB": "BRAZILIYA",        "DEU": "BRASILIEN",     "FRA": "BRÉSIL"},
	"URUGUAY":         {"TR": "URUGUAY",         "ENG": "URUGUAY",        "ESP": "URUGUAY",        "POR": "URUGUAI",        "ITA": "URUGUAY",       "RUS": "УРУГВАЙ",          "UZB": "URUGVAY",          "DEU": "URUGUAY",       "FRA": "URUGUAY"},
	"KOLOMBİYA":       {"TR": "KOLOMBİYA",       "ENG": "COLOMBIA",       "ESP": "COLOMBIA",       "POR": "COLÔMBIA",       "ITA": "COLOMBIA",      "RUS": "КОЛУМБИЯ",         "UZB": "KOLUMBIYA",        "DEU": "KOLUMBIEN",     "FRA": "COLOMBIE"},
	"ŞİLİ":            {"TR": "ŞİLİ",            "ENG": "CHILE",          "ESP": "CHILE",          "POR": "CHILE",          "ITA": "CILE",          "RUS": "ЧИЛИ",             "UZB": "CHILI",            "DEU": "CHILE",         "FRA": "CHILI"},
	"PARAGUAY":        {"TR": "PARAGUAY",        "ENG": "PARAGUAY",       "ESP": "PARAGUAY",       "POR": "PARAGUAI",       "ITA": "PARAGUAY",      "RUS": "ПАРАГВАЙ",         "UZB": "PARAGVAY",         "DEU": "PARAGUAY",      "FRA": "PARAGUAY"},
	"EKVADOR":         {"TR": "EKVADOR",         "ENG": "ECUADOR",        "ESP": "ECUADOR",        "POR": "EQUADOR",        "ITA": "ECUADOR",       "RUS": "ЭКВАДОР",          "UZB": "EKVADOR",          "DEU": "ECUADOR",       "FRA": "ÉQUATEUR"},
	"NİJERYA":         {"TR": "NİJERYA",         "ENG": "NIGERIA",        "ESP": "NIGERIA",        "POR": "NIGÉRIA",        "ITA": "NIGERIA",       "RUS": "НИГЕРИЯ",          "UZB": "NIGERIYA",         "DEU": "NIGERIA",       "FRA": "NIGERIA"},
	"FAS":             {"TR": "FAS",             "ENG": "MOROCCO",        "ESP": "MARRUECOS",      "POR": "MARROCOS",       "ITA": "MAROCCO",       "RUS": "МАРОККО",          "UZB": "MAROKASH",         "DEU": "MAROKKO",       "FRA": "MAROC"},
	"MISIR":           {"TR": "MISIR",           "ENG": "EGYPT",          "ESP": "EGIPTO",         "POR": "EGITO",          "ITA": "EGITTO",        "RUS": "ЕГИПЕТ",           "UZB": "MISR",             "DEU": "ÄGYPTEN",       "FRA": "ÉGYPTE"},
	"SENEGAL":         {"TR": "SENEGAL",         "ENG": "SENEGAL",        "ESP": "SENEGAL",        "POR": "SENEGAL",        "ITA": "SENEGAL",       "RUS": "СЕНЕГАЛ",          "UZB": "SENEGAL",          "DEU": "SENEGAL",       "FRA": "SÉNÉGAL"},
	"CEZAYİR":         {"TR": "CEZAYİR",         "ENG": "ALGERIA",        "ESP": "ARGELIA",        "POR": "ARGÉLIA",        "ITA": "ALGERIA",       "RUS": "АЛЖИР",            "UZB": "JAZOIR",           "DEU": "ALGERIEN",      "FRA": "ALGÉRIE"},
	"KAMERUN":         {"TR": "KAMERUN",         "ENG": "CAMEROON",       "ESP": "CAMERÚN",        "POR": "CAMARÕES",       "ITA": "CAMERUN",       "RUS": "КАМЕРУН",          "UZB": "KAMERUN",          "DEU": "KAMERUN",       "FRA": "CAMEROUN"},
	"GANA":            {"TR": "GANA",            "ENG": "GHANA",          "ESP": "GHANA",          "POR": "GANA",           "ITA": "GHANA",         "RUS": "ГАНА",             "UZB": "GANA",             "DEU": "GHANA",         "FRA": "GHANA"},
	"JAPONYA":         {"TR": "JAPONYA",         "ENG": "JAPAN",          "ESP": "JAPÓN",          "POR": "JAPÃO",          "ITA": "GIAPPONE",      "RUS": "ЯПОНИЯ",           "UZB": "YAPONIYA",         "DEU": "JAPAN",         "FRA": "JAPON"},
	"GÜNEY KORE":      {"TR": "GÜNEY KORE",      "ENG": "SOUTH KOREA",    "ESP": "COREA DEL SUR",  "POR": "COREIA DO SUL",  "ITA": "COREA DEL SUD", "RUS": "ЮЖНАЯ КОРЕЯ",      "UZB": "JANUBIY KOREYA",   "DEU": "SÜDKOREA",      "FRA": "CORÉE DU SUD"},
	"SUUDİ ARABİSTAN": {"TR": "SUUDİ ARABİSTAN", "ENG": "SAUDI ARABIA",   "ESP": "ARABIA SAUDITA", "POR": "ARÁBIA SAUDITA", "ITA": "ARABIA SAUDITA","RUS": "САУДОВСКАЯ АРАВИЯ","UZB": "SAUDIYA ARABIYASI","DEU": "SAUDI-ARABIEN", "FRA": "ARABIE SAOUDITE"},
	"İRAN":            {"TR": "İRAN",            "ENG": "IRAN",           "ESP": "IRÁN",           "POR": "IRÃO",           "ITA": "IRAN",          "RUS": "ИРАН",             "UZB": "ERON",             "DEU": "IRAN",          "FRA": "IRAN"},
	"AVUSTRALYA":      {"TR": "AVUSTRALYA",      "ENG": "AUSTRALIA",      "ESP": "AUSTRALIA",      "POR": "AUSTRÁLIA",      "ITA": "AUSTRALIA",     "RUS": "АВСТРАЛИЯ",        "UZB": "AVSTRALIYA",       "DEU": "AUSTRALIEN",    "FRA": "AUSTRALIE"},
	"KATAR":           {"TR": "KATAR",           "ENG": "QATAR",          "ESP": "CATAR",          "POR": "CATAR",          "ITA": "QATAR",         "RUS": "КАТАР",            "UZB": "QATAR",            "DEU": "KATAR",         "FRA": "QATAR"},
	"MEKSİKA":         {"TR": "MEKSİKA",         "ENG": "MEXICO",         "ESP": "MÉXICO",         "POR": "MÉXICO",         "ITA": "MESSICO",       "RUS": "МЕКСИКА",          "UZB": "MEKSIKA",          "DEU": "MEXIKO",        "FRA": "MEXIQUE"},
	"KANADA":          {"TR": "KANADA",          "ENG": "CANADA",         "ESP": "CANADÁ",         "POR": "CANADÁ",         "ITA": "CANADA",        "RUS": "КАНАДА",           "UZB": "KANADA",           "DEU": "KANADA",        "FRA": "CANADA"},
	"KÜBA":            {"TR": "KÜBA",            "ENG": "CUBA",           "ESP": "CUBA",           "POR": "CUBA",           "ITA": "CUBA",          "RUS": "КУБА",             "UZB": "KUBA",             "DEU": "KUBA",          "FRA": "CUBA"},
	"GÜRCİSTAN":       {"TR": "GÜRCİSTAN",       "ENG": "GEORGIA",        "ESP": "GEORGIA",        "POR": "GEÓRGIA",        "ITA": "GEORGIA",       "RUS": "ГРУЗИЯ",           "UZB": "GRUZIYA",          "DEU": "GEORGIEN",      "FRA": "GÉORGIE"},
	"İSVEÇ":           {"TR": "İSVEÇ",           "ENG": "SWEDEN",         "ESP": "SUECIA",         "POR": "SUÉCIA",         "ITA": "SVEZIA",        "RUS": "ШВЕЦИЯ",           "UZB": "SHVETSIYA",        "DEU": "SCHWEDEN",      "FRA": "SUÈDE"},
	"YUNANİSTAN":      {"TR": "YUNANİSTAN",      "ENG": "GREECE",         "ESP": "GRECIA",         "POR": "GRÉCIA",         "ITA": "GRECIA",        "RUS": "ГРЕЦИЯ",           "UZB": "GRETSIYA",         "DEU": "GRIECHENLAND",  "FRA": "GRÈCE"},
	"ROMANYA":         {"TR": "ROMANYA",         "ENG": "ROMANIA",        "ESP": "RUMANIA",        "POR": "ROMÉNIA",        "ITA": "ROMANIA",       "RUS": "РУМЫНИЯ",          "UZB": "RUMINIYA",         "DEU": "RUMÄNIEN",      "FRA": "ROUMANIE"},
	"GALLER":          {"TR": "GALLER",          "ENG": "WALES",          "ESP": "GALES",          "POR": "PAÍS DE GALES",  "ITA": "GALLES",        "RUS": "УЭЛЬС",            "UZB": "UELS",             "DEU": "WALES",         "FRA": "PAYS DE GALLES"}
}

func get_team_display_name(team_key: String, lang: String = "") -> String:
	if team_key == "":
		return ""
	var target_lang = lang if lang != "" else current_lang
	if custom_fighters.has(team_key):
		var cf = custom_fighters[team_key]
		var disp = cf.get("display_name", team_key)
		if typeof(disp) == TYPE_DICTIONARY:
			return str(disp.get(target_lang, disp.get("ENG", disp.get("TR", team_key))))
		return str(disp)
	if NATIONAL_NAMES.has(team_key):
		var names_dict: Dictionary = NATIONAL_NAMES[team_key]
		return String(names_dict.get(target_lang, names_dict.get("ENG", team_key)))
	return team_key

func get_team_badge_texture(team_name: String) -> Texture2D:
	if custom_fighters.has(team_name):
		var cf = custom_fighters[team_name]
		var ip = str(cf.get("icon_path", ""))
		if ip != "":
			var clip_circle = str(cf.get("portrait_mode", "full_circle")) == "full_circle"
			return load_external_texture(ip, clip_circle)
		return null
	if TEAM_BADGES.has(team_name):
		return TEAM_BADGES[team_name]
	if not TEAMS.has(team_name):
		TEAM_BADGES[team_name] = null
		return null
	var team_data = TEAMS[team_name]
	var is_national = (team_data.get("type", "") == "national")
	var short_upper = str(team_data.get("short", "")).to_upper()
	var path = ""
	if is_national:
		if NATIONAL_FLAG_MAP.has(short_upper):
			path = NATIONAL_FLAG_MAP[short_upper]
		else:
			path = "res://" + short_upper.to_lower() + "1.png"
	else:
		if CLUB_BADGE_MAP.has(short_upper):
			path = CLUB_BADGE_MAP[short_upper]
	if path != "" and ResourceLoader.exists(path):
		var tex = load(path)
		TEAM_BADGES[team_name] = tex
		return tex
	if remote_team_badge_urls.has(team_name):
		var r_url = str(remote_team_badge_urls[team_name])
		var r_tex = get_remote_image_texture("crests", short_upper.to_lower(), r_url)
		if r_tex != null:
			TEAM_BADGES[team_name] = r_tex
			return r_tex
		return null
	TEAM_BADGES[team_name] = null
	return null

func get_team_logo(team_name: String) -> Texture2D:
	if custom_fighters.has(team_name):
		return null
	if TEAM_LOGOS.has(team_name):
		return TEAM_LOGOS[team_name]
	if not TEAMS.has(team_name):
		TEAM_LOGOS[team_name] = null
		return null
	var team_data = TEAMS[team_name]
	var is_national = (team_data.get("type", "") == "national")
	var short_name = str(team_data.get("short", ""))
	var short_upper = short_name.to_upper()
	var generic_fallback = "res://generic_logo.png"
	var mapped_path = "res://assets/generic_" + short_name.to_lower() + ".png"
	var tex: Texture2D = null
	if ResourceLoader.exists(mapped_path):
		tex = load(mapped_path)
	elif ResourceLoader.exists("res://assets/" + short_name.to_lower() + ".png"):
		tex = load("res://assets/" + short_name.to_lower() + ".png")
	elif is_national and ResourceLoader.exists("res://" + short_name.to_lower() + "1.png"):
		tex = load("res://" + short_name.to_lower() + "1.png")
	elif not is_national and CLUB_BADGE_MAP.has(short_upper) and ResourceLoader.exists(CLUB_BADGE_MAP[short_upper]):
		tex = load(CLUB_BADGE_MAP[short_upper])
	elif ResourceLoader.exists(generic_fallback):
		tex = load(generic_fallback)
	TEAM_LOGOS[team_name] = tex
	return tex

const BIG4_OPTICAL_SCALE = {
	"BJK": 1.08,
	"TS": 1.03,
	"GS": 1.00,
	"FB": 0.93,
}

func get_centered_badge_rect(tex: Texture2D, center: Vector2, target_box: float, team_name: String = "") -> Rect2:
	var scale_mult: float = 1.0
	if team_name != "" and TEAMS.has(team_name):
		var short_u = str(TEAMS[team_name].get("short", "")).to_upper()
		scale_mult = float(BIG4_OPTICAL_SCALE.get(short_u, 1.0))
	var box_dim = target_box * scale_mult
	var w = box_dim
	var h = box_dim
	if tex != null:
		var tsz = tex.get_size()
		if tsz.x > 0.0 and tsz.y > 0.0:
			var aspect = tsz.x / tsz.y
			if aspect >= 1.0:
				w = box_dim
				h = box_dim / aspect
			else:
				h = box_dim
				w = box_dim * aspect
	return Rect2(center - Vector2(w, h) * 0.5, Vector2(w, h))

func _setup_font_fallbacks() -> void:
	if ResourceLoader.exists("res://CyrillicFallback-Bold.ttf"):
		var fb_bold = load("res://CyrillicFallback-Bold.ttf")
		if fb_bold is FontFile:
			_cyrillic_fallback_bold = fb_bold
			if custom_font is FontFile:
				var fbs: Array[Font] = custom_font.fallbacks.duplicate()
				if not fbs.has(fb_bold):
					fbs.append(fb_bold)
					custom_font.fallbacks = fbs
	if ResourceLoader.exists("res://CyrillicFallback-SemiBold.ttf"):
		var fb_semi = load("res://CyrillicFallback-SemiBold.ttf")
		if fb_semi is FontFile:
			_cyrillic_fallback_semibold = fb_semi
			if custom_semibold_font is FontFile:
				var fbs2: Array[Font] = custom_semibold_font.fallbacks.duplicate()
				if not fbs2.has(fb_semi):
					fbs2.append(fb_semi)
					custom_semibold_font.fallbacks = fbs2

func _ready():
	_setup_font_fallbacks()
	# Strictly enforce portrait orientation on handheld and mobile devices (tablets and phones)
	if OS.has_feature("mobile") or OS.get_name() in ["Android", "iOS"]:
		DisplayServer.screen_set_orientation(DisplayServer.SCREEN_PORTRAIT)
	
	# Load persisted audio & progression settings BEFORE initializing or playing audio
	load_progression()
	init_remote_catalogs()
	_init_analytics_engine()
	_check_opened_from_notification()
	call_deferred("send_startup_telemetry")
	call_deferred("refresh_matchday_notifications", false)
	
	bg_music_player = AudioStreamPlayer.new()
	bg_music_player.stream = preload("res://main_menu.mp3")
	if bg_music_player.stream is AudioStreamMP3:
		bg_music_player.stream.loop = true
	bg_music_player.volume_db = -80.0
	bg_music_player.finished.connect(func():
		if is_instance_valid(bg_music_player) and not is_on_match_pitch():
			play_menu_music(false)
	)
	add_child(bg_music_player)
	_update_bg_music_volume()
	
	click_player = AudioStreamPlayer.new()
	click_player.stream = preload("res://click.ogg")
	add_child(click_player)
	
	goal_music_player = AudioStreamPlayer.new()
	var g_stream = null
	for path in ["res://goal1.ogg", "res://goal1.wav", "res://goal1.mp3", "res://goal1.m4a"]:
		if ResourceLoader.exists(path):
			g_stream = load(path)
			if g_stream != null:
				break
	if g_stream:
		goal_music_player.stream = g_stream
	add_child(goal_music_player)
	_update_goal_music_volume()

	# UI, Shop & Lucky Wheel SFX Players (isolated pools to prevent overlap/cutting)
	for _i in range(3):
		var wt = AudioStreamPlayer.new()
		wt.stream = preload("res://wheel_tick.ogg")
		add_child(wt)
		wheel_tick_players.append(wt)

	var coin_stream = _build_coin_tick_stream()
	for _i in range(4):
		var ct = AudioStreamPlayer.new()
		ct.stream = coin_stream
		add_child(ct)
		coin_tick_players.append(ct)

	prize_win_player = AudioStreamPlayer.new()
	prize_win_player.stream = preload("res://prize_win.ogg")
	add_child(prize_win_player)

	reward_collect_player = AudioStreamPlayer.new()
	reward_collect_player.stream = preload("res://reward_collect.ogg")
	add_child(reward_collect_player)

	shop_buy_player = AudioStreamPlayer.new()
	shop_buy_player.stream = preload("res://shop_buy.ogg")
	add_child(shop_buy_player)

	ui_error_player = AudioStreamPlayer.new()
	ui_error_player.stream = preload("res://ui_error.ogg")
	add_child(ui_error_player)

	tab_whoosh_player = AudioStreamPlayer.new()
	tab_whoosh_player.stream = preload("res://tab_whoosh.ogg")
	add_child(tab_whoosh_player)

	whistle_kickoff_player = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://whistle_kickoff.ogg"):
		whistle_kickoff_player.stream = load("res://whistle_kickoff.ogg")
	add_child(whistle_kickoff_player)

	whistle_fulltime_player = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://whistle_fulltime.ogg"):
		whistle_fulltime_player.stream = load("res://whistle_fulltime.ogg")
	add_child(whistle_fulltime_player)

	post_hit_player = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://post_hit.ogg"):
		post_hit_player.stream = load("res://post_hit.ogg")
	add_child(post_hit_player)

	card_whistle_player = AudioStreamPlayer.new()
	if ResourceLoader.exists("res://card_whistle.ogg"):
		card_whistle_player.stream = load("res://card_whistle.ogg")
	add_child(card_whistle_player)

	_update_sfx_volumes()
	
	# Initial delay before starting menu music with smooth fade-in
	get_tree().create_timer(0.5).timeout.connect(func():
		play_menu_music(true)
	)
	
	load_stats()
	init_google_play_services()
	init_admob()
	fetch_remote_ad_config(false)

func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_RESUMED:
		has_device_internet_now()
		_evaluate_ad_config_transition(true)
		_check_opened_from_notification()
		_poll_notification_permission_result()
		var now_u = Time.get_unix_time_from_system()
		if not _is_network_verified or _ad_config_last_success_unix <= 0.0 or (now_u - _ad_config_last_success_unix) >= AD_CONFIG_RESUMED_REFRESH_SEC:
			fetch_remote_ad_config(true)
		try_show_app_open_ad_on_resume()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_WM_CLOSE_REQUEST:
		if what == NOTIFICATION_APPLICATION_PAUSED and not _is_any_fullscreen_ad_showing_now():
			_app_paused_at_unix = Time.get_unix_time_from_system()
			if not is_on_match_pitch():
				maybe_preload_app_open_ad()
		flush_analytics_queue(true)
		refresh_matchday_notifications(false)


func is_on_match_pitch() -> bool:
	var cur = get_tree().current_scene if get_tree() else null
	if cur == null:
		return false
	return cur.name == "Pitch" or (cur.scene_file_path != "" and cur.scene_file_path.ends_with("pitch.tscn"))

func get_menu_music_linear_volume(m_vol: float, menu_vol: float) -> float:
	return clamp(m_vol * menu_vol * MENU_MUSIC_GAIN, 0.0, 1.0)

func play_menu_music(fade_in: bool = true):
	if not is_instance_valid(bg_music_player) or is_on_match_pitch():
		return
	var target_vol = get_menu_music_linear_volume(master_vol, vol_settings.get("menu_music", 0.20))
	if target_vol <= 0.01:
		bg_music_player.volume_db = -80.0
		return
	var target_db = linear_to_db(target_vol)
	if not bg_music_player.playing:
		if is_instance_valid(menu_music_tween):
			menu_music_tween.kill()
		if fade_in:
			bg_music_player.volume_db = min(-42.0, target_db - 18.0)
			bg_music_player.play()
			menu_music_tween = create_tween()
			menu_music_tween.tween_property(bg_music_player, "volume_db", target_db, 0.9)
		else:
			bg_music_player.volume_db = target_db
			bg_music_player.play()
	else:
		if not is_instance_valid(menu_music_tween) or not menu_music_tween.is_running():
			bg_music_player.volume_db = target_db

func play_click():
	if is_instance_valid(click_player):
		var sfx_factor = vol_settings.get("sfx", 0.75) / 0.75
		var target_vol = master_vol * sfx_factor * vol_settings.get("collision", 0.4) * 8.64 # Boost volume by 8x + 8%
		if target_vol <= 0.01:
			click_player.volume_db = -80.0
			return
		click_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
		click_player.play()

func get_sfx_linear_volume(m_vol: float, sfx_vol: float, scale: float = 1.0) -> float:
	return clamp(m_vol * sfx_vol * 0.55 * scale, 0.0, 1.0)

func _apply_player_linear_vol(player: AudioStreamPlayer, linear_v: float):
	if not is_instance_valid(player):
		return
	if linear_v <= 0.01:
		player.volume_db = -80.0
	else:
		player.volume_db = linear_to_db(clamp(linear_v, 0.0001, 1.0))

func _update_sfx_volumes():
	var sfx_v = vol_settings.get("sfx", 0.75)
	for wt in wheel_tick_players:
		_apply_player_linear_vol(wt, get_sfx_linear_volume(master_vol, sfx_v, 0.75))
	for ct in coin_tick_players:
		_apply_player_linear_vol(ct, get_sfx_linear_volume(master_vol, sfx_v, 0.85))
	_apply_player_linear_vol(prize_win_player, get_sfx_linear_volume(master_vol, sfx_v, 0.90))
	_apply_player_linear_vol(reward_collect_player, get_sfx_linear_volume(master_vol, sfx_v, 0.92))
	_apply_player_linear_vol(shop_buy_player, get_sfx_linear_volume(master_vol, sfx_v, 0.85))
	_apply_player_linear_vol(ui_error_player, get_sfx_linear_volume(master_vol, sfx_v, 0.80))
	_apply_player_linear_vol(tab_whoosh_player, get_sfx_linear_volume(master_vol, sfx_v, TAB_WHOOSH_SCALE))
	var whistle_v = clampf(vol_settings.get("whistle", 0.4) * 1.4, 0.0, 1.0)
	_apply_player_linear_vol(whistle_kickoff_player, get_sfx_linear_volume(master_vol, whistle_v, 0.95))
	_apply_player_linear_vol(whistle_fulltime_player, get_sfx_linear_volume(master_vol, whistle_v, 0.98))
	_apply_player_linear_vol(post_hit_player, get_sfx_linear_volume(master_vol, sfx_v, POST_HIT_SCALE))
	_apply_player_linear_vol(card_whistle_player, get_sfx_linear_volume(master_vol, whistle_v, 0.90))

func _build_coin_tick_stream() -> AudioStreamWAV:
	var sample_rate: int = 22050
	var duration: float = 0.085
	var num_samples: int = int(sample_rate * duration)
	var data := PackedByteArray()
	data.resize(num_samples * 2)
	for i in range(num_samples):
		var t = float(i) / float(sample_rate)
		var env = exp(-t * 36.0)
		var attack = minf(1.0, t / 0.004)
		var tone = sin(TAU * 1568.0 * t) * 0.55 + sin(TAU * 2349.3 * t) * 0.32 + sin(TAU * 3136.0 * t) * 0.13
		var sample_val = int(clampf(tone * env * attack * 0.72, -1.0, 1.0) * 32767.0)
		data[i * 2] = sample_val & 0xFF
		data[i * 2 + 1] = (sample_val >> 8) & 0xFF
	var wav = AudioStreamWAV.new()
	wav.format = AudioStreamWAV.FORMAT_16_BITS
	wav.mix_rate = sample_rate
	wav.stereo = false
	wav.data = data
	return wav

func play_coin_tick(step_index: int = 0):
	if coin_tick_players.is_empty():
		return
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.85)
	if target_vol <= 0.01:
		return
	var ct = coin_tick_players[coin_tick_idx]
	coin_tick_idx = (coin_tick_idx + 1) % coin_tick_players.size()
	if is_instance_valid(ct):
		ct.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
		ct.pitch_scale = clampf(1.0 + float(step_index) * 0.065, 0.95, 1.48)
		ct.play()

func play_wheel_tick(speed_ratio: float = 0.5):
	if wheel_tick_players.is_empty():
		return
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.75)
	if target_vol <= 0.01:
		return
	var wt = wheel_tick_players[wheel_tick_idx]
	wheel_tick_idx = (wheel_tick_idx + 1) % wheel_tick_players.size()
	if is_instance_valid(wt):
		wt.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
		wt.pitch_scale = lerp(0.95, 1.07, clamp(speed_ratio, 0.0, 1.0))
		wt.play()

func play_prize_win():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.90)
	if target_vol <= 0.01 or not is_instance_valid(prize_win_player):
		return
	prize_win_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if prize_win_player.playing:
		prize_win_player.stop()
	prize_win_player.play()

func play_reward_collect():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.92)
	if target_vol <= 0.01 or not is_instance_valid(reward_collect_player):
		return
	reward_collect_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if reward_collect_player.playing:
		reward_collect_player.stop()
	reward_collect_player.play()

func play_shop_buy():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.85)
	if target_vol <= 0.01 or not is_instance_valid(shop_buy_player):
		return
	shop_buy_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if shop_buy_player.playing:
		shop_buy_player.stop()
	shop_buy_player.play()

func play_ui_error():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), 0.80)
	if target_vol <= 0.01 or not is_instance_valid(ui_error_player):
		return
	ui_error_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if ui_error_player.playing:
		ui_error_player.stop()
	ui_error_player.play()

func play_tab_whoosh():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), TAB_WHOOSH_SCALE)
	if target_vol <= 0.01 or not is_instance_valid(tab_whoosh_player):
		return
	tab_whoosh_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if tab_whoosh_player.playing:
		tab_whoosh_player.stop()
	tab_whoosh_player.play()

func play_whistle_kickoff():
	var whistle_v = clampf(vol_settings.get("whistle", 0.4) * 1.4, 0.0, 1.0)
	var target_vol = get_sfx_linear_volume(master_vol, whistle_v, 0.95)
	if target_vol <= 0.01 or not is_instance_valid(whistle_kickoff_player) or whistle_kickoff_player.stream == null:
		return
	whistle_kickoff_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if whistle_kickoff_player.playing:
		whistle_kickoff_player.stop()
	whistle_kickoff_player.play()

func play_whistle_fulltime():
	var whistle_v = clampf(vol_settings.get("whistle", 0.4) * 1.4, 0.0, 1.0)
	var target_vol = get_sfx_linear_volume(master_vol, whistle_v, 0.98)
	if target_vol <= 0.01 or not is_instance_valid(whistle_fulltime_player) or whistle_fulltime_player.stream == null:
		return
	whistle_fulltime_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if whistle_fulltime_player.playing:
		whistle_fulltime_player.stop()
	whistle_fulltime_player.play()

func play_post_hit():
	var target_vol = get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), POST_HIT_SCALE)
	if target_vol <= 0.01 or not is_instance_valid(post_hit_player) or post_hit_player.stream == null:
		return
	post_hit_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	post_hit_player.pitch_scale = randf_range(0.96, 1.06)
	if post_hit_player.playing:
		post_hit_player.stop()
	post_hit_player.play()

func play_card_whistle():
	var whistle_v = clampf(vol_settings.get("whistle", 0.4) * 1.4, 0.0, 1.0)
	var target_vol = get_sfx_linear_volume(master_vol, whistle_v, 0.90)
	if target_vol <= 0.01 or not is_instance_valid(card_whistle_player) or card_whistle_player.stream == null:
		return
	card_whistle_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))
	if card_whistle_player.playing:
		card_whistle_player.stop()
	card_whistle_player.play()

func _get_today_date_str() -> String:
	var dt = Time.get_date_dict_from_system()
	return "%04d-%02d-%02d" % [int(dt.get("year", 2026)), int(dt.get("month", 1)), int(dt.get("day", 1))]

func _days_since_date_str(date_str: String) -> int:
	if date_str.strip_edges() == "":
		return 9999
	var prev_ts = Time.get_unix_time_from_datetime_string(date_str)
	var today_ts = Time.get_unix_time_from_datetime_string(_get_today_date_str())
	if prev_ts <= 0 or today_ts <= 0:
		return 0
	return int(floor(float(today_ts - prev_ts) / 86400.0))

func should_show_rating_prompt(came_from_match: bool = true) -> bool:
	if is_automation_mode or not came_from_match or rating_completed or rating_prompt_count >= 3:
		return false
	var matches_done = max(lifetime_matches_played, match_history.size())
	if matches_done < 3:
		return false
	var is_positive_moment = last_match_was_win or last_match_total_goals >= 3
	if not is_positive_moment:
		return false
	if rating_prompt_count == 0:
		return true
	return _days_since_date_str(last_rating_prompt_date) >= 14

func request_native_in_app_review() -> bool:
	if is_automation_mode or OS.get_name() != "Android":
		return false
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return false
	var launched = bool(godot_app.requestInAppReview())
	if launched:
		suppress_next_app_open_once()
		mark_rating_prompt_shown()
	return launched

func mark_rating_prompt_shown():
	rating_prompt_count += 1
	last_rating_prompt_date = _get_today_date_str()
	save_progression()

func complete_in_app_rating(stars: int, feedback_text: String = ""):
	rating_completed = true
	last_rating_prompt_date = _get_today_date_str()
	var clean_fb = feedback_text.strip_edges().substr(0, 320)
	rating_feedback_log.append({
		"stars": clampi(stars, 1, 5),
		"comment": clean_fb,
		"date": last_rating_prompt_date,
		"version": CURRENT_GAME_VERSION
	})
	if rating_feedback_log.size() > 5:
		rating_feedback_log = rating_feedback_log.slice(rating_feedback_log.size() - 5)
	save_progression()

func stop_goal_music():
	if is_instance_valid(goal_music_player) and goal_music_player.playing:
		goal_music_player.stop()

func _update_bg_music_volume():
	if is_instance_valid(bg_music_player):
		if is_instance_valid(menu_music_tween):
			menu_music_tween.kill()
		var target_vol = get_menu_music_linear_volume(master_vol, vol_settings.get("menu_music", 0.20))
		if target_vol <= 0.01:
			bg_music_player.volume_db = -80.0
		else:
			bg_music_player.volume_db = linear_to_db(target_vol)

func _update_goal_music_volume():
	if is_instance_valid(goal_music_player):
		var target_vol = master_vol * vol_settings.get("music", 0.6) * 1.10
		if target_vol <= 0.01:
			goal_music_player.volume_db = -80.0
		else:
			goal_music_player.volume_db = linear_to_db(clamp(target_vol, 0.0001, 1.0))

func play_goal_music():
	if is_instance_valid(goal_music_player) and goal_music_player.stream != null:
		_update_goal_music_volume()
		if goal_music_player.playing:
			goal_music_player.stop()
		goal_music_player.play()

func trigger_vibration(duration_ms: int = 500):
	if vibration_enabled:
		var gentle_ms = int(clamp(round(float(duration_ms) * 0.42), 24.0, 130.0))
		Input.vibrate_handheld(gentle_ms, 0.42)

# ======================================================
# IN-GAME VERSION UPDATE CHECK
# ======================================================
func compare_semver(remote_v: String, local_v: String) -> int:
	var r_parts = remote_v.strip_edges().lstrip("vV").split(".")
	var l_parts = local_v.strip_edges().lstrip("vV").split(".")
	var max_len = max(r_parts.size(), l_parts.size())
	for i in range(max_len):
		var rv = int(r_parts[i]) if i < r_parts.size() and r_parts[i].is_valid_int() else 0
		var lv = int(l_parts[i]) if i < l_parts.size() and l_parts[i].is_valid_int() else 0
		if rv > lv:
			return 1
		elif rv < lv:
			return -1
	return 0

func trigger_native_in_app_update() -> bool:
	if is_automation_mode or OS.get_name() != "Android":
		return false
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return false
	return bool(godot_app.checkForInAppUpdate())

func _normalize_team_slug(raw: String) -> String:
	var s = raw.strip_edges().to_lower()
	var repl = {
		"ğ": "g", "ü": "u", "ş": "s", "ı": "i", "ö": "o", "ç": "c",
		"á": "a", "é": "e", "í": "i", "ó": "o", "ú": "u", "ñ": "n",
		"ä": "a", "ë": "e", "ï": "i", "ß": "ss", "ã": "a", "õ": "o",
		"â": "a", "ê": "e", "ô": "o", "à": "a", "è": "e", "ì": "i"
	}
	for k in repl.keys():
		s = s.replace(k, repl[k])
	var out = ""
	for i in range(s.length()):
		var c = s.unicode_at(i)
		if (c >= 97 and c <= 122) or (c >= 48 and c <= 57):
			out += s.substr(i, 1)
	return out

func _resolve_team_by_slug(slug: String) -> String:
	var target = _normalize_team_slug(slug)
	if target == "":
		return ""
	var aliases = {
		"galatasaray": "GALATA FK", "gs": "GALATA FK", "cimbom": "GALATA FK",
		"fenerbahce": "FENER FK", "fb": "FENER FK", "fener": "FENER FK",
		"besiktas": "BEŞIKTAŞ FK", "bjk": "BEŞIKTAŞ FK",
		"trabzonspor": "TRABZON FK", "ts": "TRABZON FK",
		"realmadrid": "R. MADRID", "rma": "R. MADRID",
		"atleticomadrid": "A. MADRID", "atletico": "A. MADRID", "atm": "A. MADRID",
		"barcelona": "BARSELONA SC", "barca": "BARSELONA SC", "bar": "BARSELONA SC",
		"manchestercity": "MANCHESTER C.", "mancity": "MANCHESTER C.", "mci": "MANCHESTER C.",
		"manchesterunited": "MANCHESTER U.", "manutd": "MANCHESTER U.",
		"liverpool": "LIVERPOOL SC", "liv": "LIVERPOOL SC",
		"arsenal": "ARSENAL SC", "chelsea": "CHELSEA SC",
		"bayernmunich": "MÜNIH B.", "bayern": "MÜNIH B.", "bay": "MÜNIH B.",
		"dortmund": "DORTMUND SC", "borussiadortmund": "DORTMUND SC", "bvb": "DORTMUND SC",
		"psg": "PARIS SC", "parissaintgermain": "PARIS SC",
		"intermilan": "INTER M.", "inter": "INTER M.", "acmilan": "AC MILANO", "milan": "AC MILANO",
		"juventus": "JUVE SC", "napoli": "NAPOLI SC", "roma": "ROMA SC",
		"intermiami": "MIAMI INTER", "turkiye": "TÜRKİYE", "turkey": "TÜRKİYE",
		"brazil": "BREZİLYA", "brezilya": "BREZİLYA", "argentina": "ARJANTİN", "arjantin": "ARJANTİN",
		"france": "FRANSA", "spain": "İSPANYA", "germany": "ALMANYA",
		"england": "İNGİLTERE", "italy": "İTALYA", "portugal": "PORTEKİZ"
	}
	if aliases.has(target) and TEAMS.has(aliases[target]):
		return aliases[target]
	for team_key in TEAMS.keys():
		var norm_k = _normalize_team_slug(str(team_key))
		if norm_k == target:
			return str(team_key)
		var short_val = _normalize_team_slug(str(TEAMS[team_key].get("short", "")))
		if short_val != "" and short_val == target:
			return str(team_key)
	for team_key in TEAMS.keys():
		var norm_k = _normalize_team_slug(str(team_key))
		if norm_k.begins_with(target) or (target.length() >= 4 and norm_k.contains(target)):
			return str(team_key)
	return ""

func apply_pending_deep_link() -> Dictionary:
	var result := {"applied": false, "url": "", "home": "", "away": ""}
	if is_automation_mode or OS.get_name() != "Android":
		return result
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return result
	var raw_url := str(godot_app.consumePendingDeepLink()).strip_edges()
	if raw_url == "":
		return result
	result["url"] = raw_url
	var home_cand := ""
	var away_cand := ""
	var q_idx := raw_url.find("?")
	if q_idx != -1:
		var query_str := raw_url.substr(q_idx + 1)
		for pair in query_str.split("&"):
			var kv := pair.split("=", true, 1)
			if kv.size() == 2:
				var k := kv[0].to_lower().strip_edges()
				var v := kv[1].uri_decode().strip_edges()
				if k == "home" or k == "t1":
					home_cand = v
				elif k == "away" or k == "t2":
					away_cand = v
	var sim_idx := raw_url.to_lower().find("/simulasyon/")
	if home_cand == "" and away_cand == "" and sim_idx != -1:
		var path_part := raw_url.substr(sim_idx + "/simulasyon/".length())
		if path_part.find("?") != -1:
			path_part = path_part.split("?")[0]
		path_part = path_part.strip_edges().trim_prefix("/").trim_suffix("/")
		var segs := path_part.split("/")
		if segs.size() > 0 and segs[0].contains("-"):
			var parts := segs[0].split("-")
			for split_i in range(1, parts.size()):
				var left_slug := "-".join(parts.slice(0, split_i))
				var right_slug := "-".join(parts.slice(split_i, parts.size()))
				var h_try := _resolve_team_by_slug(left_slug)
				var a_try := _resolve_team_by_slug(right_slug)
				if h_try != "" and a_try != "" and h_try != a_try:
					home_cand = h_try
					away_cand = a_try
					break
	var resolved_h := home_cand if TEAMS.has(home_cand) else _resolve_team_by_slug(home_cand)
	var resolved_a := away_cand if TEAMS.has(away_cand) else _resolve_team_by_slug(away_cand)
	if resolved_h != "" and resolved_a != "" and resolved_h != resolved_a:
		home_team_name = resolved_h
		away_team_name = resolved_a
		result["applied"] = true
		result["home"] = resolved_h
		result["away"] = resolved_a
		print("[Global] Deep link applied matchup: ", resolved_h, " vs ", resolved_a)
	return result

func check_for_app_update():
	if update_check_started or OS.get_name() == "Web":
		return
	update_check_started = true
	if OS.get_name() == "Android":
		trigger_native_in_app_update()
	var http = HTTPRequest.new()
	http.timeout = 4.5
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_process_update_check_response(result, response_code, body)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(VERSION_CHECK_URL, PackedStringArray(["Accept: application/json", "User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION]))
	if err != OK:
		if is_instance_valid(http):
			http.queue_free()

func _process_update_check_response(result: int, response_code: int, body: PackedByteArray) -> bool:
	if result != HTTPRequest.RESULT_SUCCESS or response_code != 200:
		return false
	var text = body.get_string_from_utf8()
	var parsed = JSON.parse_string(text)
	if typeof(parsed) != TYPE_DICTIONARY:
		return false
	var remote_code = int(parsed.get("version_code", 0))
	var remote_name = str(parsed.get("version_name", "")).strip_edges()
	var store_url = str(parsed.get("store_url", PLAY_STORE_URL)).strip_edges()
	if store_url == "":
		store_url = PLAY_STORE_URL

	var is_newer = false
	if remote_code > CURRENT_VERSION_CODE:
		is_newer = true
	elif remote_code == 0 and remote_name != "" and compare_semver(remote_name, CURRENT_GAME_VERSION) > 0:
		is_newer = true

	if is_newer:
		update_available = true
		latest_remote_version_code = remote_code
		latest_remote_version_name = remote_name if remote_name != "" else str(remote_code)
		latest_store_url = store_url
		update_available_detected.emit(latest_remote_version_name, latest_store_url)
		return true
	return false

# ======================================================
# REMOTE COSMETICS & STUDIO GAMES CATALOG (ebstudyo.com/api/)
# ======================================================
func _sanitize_cache_id(raw_id: String) -> String:
	var out = ""
	for i in range(raw_id.length()):
		var ch = raw_id.substr(i, 1)
		var code = ch.unicode_at(0)
		if (code >= 48 and code <= 57) or (code >= 65 and code <= 90) or (code >= 97 and code <= 122) or ch == "_" or ch == "-":
			out += ch.to_lower()
	return out if out != "" else "item"

func _ensure_remote_cache_subdir(subdir: String) -> String:
	var dir_path = REMOTE_CACHE_DIR + ("/" + subdir if subdir != "" else "")
	DirAccess.make_dir_recursive_absolute(dir_path)
	return dir_path

func _default_skins_catalog() -> Array:
	return [
		{"id": "default", "name_key": "SKIN_CLASSIC", "price": 0, "border_color": "#FFFFFF"},
		{"id": "gold", "name_key": "SKIN_GOLD", "price": 200, "border_color": "#FFBE00"},
		{"id": "neon", "name_key": "SKIN_NEON", "price": 400, "border_color": "#5AFF32"},
		{"id": "chrome", "name_key": "SKIN_CHROME", "price": 500, "border_color": "#FFFFFF"},
		{"id": "lava", "name_key": "SKIN_LAVA", "price": 600, "border_color": "#FF5014"},
		{"id": "ice", "name_key": "SKIN_ICE", "price": 600, "border_color": "#64E6FF"},
		{"id": "obsidian", "name_key": "SKIN_OBSIDIAN", "price": 700, "border_color": "#8C3CDC"}
	]

func _default_hats_catalog() -> Array:
	return [
		{"id": "none", "name_key": "HAT_NONE", "price": 0, "texture_path": ""},
		{"id": "kings_crown", "name_key": "HAT_KINGS_CROWN", "price": 700, "texture_path": "res://hat_kings_crown.png", "name": HATS["kings_crown"]["name"]},
		{"id": "queens_crown", "name_key": "HAT_QUEENS_CROWN", "price": 500, "texture_path": "res://hat_queens_crown.png", "name": HATS["queens_crown"]["name"]},
		{"id": "player_mask", "name_key": "HAT_PLAYER_MASK", "price": 1200, "texture_path": "res://hat_player_mask.png", "preview_w": 45.0, "preview_h": 32.0, "preview_y_overlap": 17.0, "ball_w": 62.0, "ball_h": 44.0, "ball_y_overlap": 20.0, "menu_w_scale": 1.10, "menu_h_scale": 0.78, "menu_y_overlap": 0.44, "name": HATS["player_mask"]["name"]},
		{"id": "viking_helmet", "name_key": "HAT_VIKING", "price": 1250, "texture_path": "res://hat_viking.png", "preview_w": 52.0, "preview_h": 36.0, "preview_y_overlap": 6.0, "ball_w": 78.0, "ball_h": 52.0, "ball_y_overlap": 15.0, "menu_w_scale": 1.55, "menu_h_scale": 1.02, "menu_y_overlap": 0.34, "name": HATS["viking_helmet"]["name"]},
		{"id": "magic_hat", "name_key": "HAT_MAGIC", "price": 1000, "texture_path": "res://hat_magic.png", "preview_w": 42.0, "preview_h": 30.0, "preview_y_overlap": 6.0, "ball_w": 50.0, "ball_h": 42.0, "ball_y_overlap": 12.0, "menu_w_scale": 1.08, "menu_h_scale": 0.75, "menu_y_overlap": 0.26, "name": HATS["magic_hat"]["name"]}
	]

func _default_games_catalog() -> Array:
	return [
		{
			"id": "bol_gol_futbol",
			"package_name": "com.ebstudyo.bolgol",
			"status": "live",
			"accent_color": "#10B981",
			"icon_res": "res://icon.png",
			"icon_url": "https://www.ebstudyo.com/assets/favicon-192.png",
			"store_url": PLAY_STORE_URL,
			"web_url": "https://www.ebstudyo.com/bol-gol-futbol/",
			"title": {"TR": "Bol Gol Futbol", "ENG": "Bol Gol Futbol", "ESP": "Bol Gol Futbol", "POR": "Bol Gol Futbol", "ITA": "Bol Gol Futbol", "RUS": "Bol Gol Futbol", "UZB": "Bol Gol Futbol", "DEU": "Bol Gol Futbol", "FRA": "Bol Gol Futbol"},
			"subtitle": {
				"TR": "232 kulüp, 46 milli takım ve 2D elastik fizik motoruyla hızlı arcade futbol.",
				"ENG": "Fast 2D elastic-physics arcade football with 232 clubs and 46 national teams.",
				"ESP": "Fútbol arcade rápido con física elástica 2D, 232 clubes y 46 selecciones.",
				"POR": "Futebol arcade rápido com física elástica 2D, 232 clubes e 46 seleções.",
				"ITA": "Calcio arcade veloce con fisica elastica 2D, 232 club e 46 nazionali.",
				"RUS": "Быстрый аркадный 2D-футбол с физикой: 232 клуба и 46 сборных.",
				"UZB": "232 klub, 46 terma jamoa va 2D elastik fizika bilan tezkor arkada futbol.",
				"DEU": "Schneller 2D-Arcade-Fußball mit elastischer Physik, 232 Klubs und 46 Nationalteams.",
				"FRA": "Football arcade 2D rapide à physique élastique avec 232 clubs et 46 sélections."
			},
			"badge": {"TR": "OYNUYORSUN", "ENG": "PLAYING NOW", "ESP": "JUGANDO", "POR": "JOGANDO", "ITA": "IN GIOCO", "RUS": "ИГРАЕШЬ", "UZB": "O'YNAMOQDASIZ", "DEU": "AKTIV", "FRA": "EN COURS"}
		},
		{
			"id": "dashdog",
			"package_name": "com.ebstudyo.dashdog",
			"status": "upcoming_release",
			"accent_color": "#D97706",
			"icon_res": "res://dashdog_icon.png",
			"icon_url": "https://www.ebstudyo.com/dashdog/dashdog-icon.png?v=20261220",
			"store_url": "",
			"web_url": "https://www.ebstudyo.com/dashdog/",
			"title": {"TR": "DashDog", "ENG": "DashDog", "ESP": "DashDog", "POR": "DashDog", "ITA": "DashDog", "RUS": "DashDog", "UZB": "DashDog", "DEU": "DashDog", "FRA": "DashDog"},
			"subtitle": {
				"TR": "ETS2, ATS, Assetto Corsa, F1 ve Forza için 60Hz Android gösterge paneli ve Windows PC Bridge.",
				"ENG": "Real-time 60Hz Android sim-racing & trucking dashboard with Windows PC Bridge for ETS2, ATS, Assetto Corsa, F1 and Forza.",
				"ESP": "Panel de telemetría Android a 60Hz y puente PC Windows para ETS2, ATS, Assetto Corsa, F1 y Forza.",
				"POR": "Painel de telemetria Android 60Hz com PC Bridge Windows para ETS2, ATS, Assetto Corsa, F1 e Forza.",
				"ITA": "Cruscotto telemetria Android 60Hz con Windows PC Bridge per ETS2, ATS, Assetto Corsa, F1 e Forza.",
				"RUS": "Панель телеметрии 60 Гц для Android и Windows PC Bridge: ETS2, ATS, Assetto Corsa, F1 и Forza.",
				"UZB": "ETS2, ATS, Assetto Corsa, F1 va Forza uchun 60Hz Android asboblar paneli va Windows PC Bridge.",
				"DEU": "60Hz Android Sim-Racing-Dashboard mit Windows PC Bridge für ETS2, ATS, Assetto Corsa, F1 und Forza.",
				"FRA": "Tableau de bord télémétrie Android 60Hz avec pont PC Windows pour ETS2, ATS, Assetto Corsa, F1 et Forza."
			},
			"badge": {"TR": "PC + ANDROID", "ENG": "PC + ANDROID", "ESP": "PC + ANDROID", "POR": "PC + ANDROID", "ITA": "PC + ANDROID", "RUS": "ПК + ANDROID", "UZB": "PC + ANDROID", "DEU": "PC + ANDROID", "FRA": "PC + ANDROID"}
		},
		{
			"id": "app_3_upcoming",
			"package_name": "",
			"status": "in_development",
			"accent_color": "#2563EB",
			"icon_res": "res://eb studio 2.png",
			"icon_url": "https://www.ebstudyo.com/assets/eb-studyo-monogram-512.png",
			"store_url": "",
			"web_url": "https://www.ebstudyo.com/oyunlar/",
			"title": {"TR": "Proje #3 (Geliştirme Aşamasında)", "ENG": "Project #3 (In Development)", "ESP": "Proyecto #3 (En Desarrollo)", "POR": "Projeto #3 (Em Desenvolvimento)", "ITA": "Progetto #3 (In Sviluppo)", "RUS": "Проект #3 (В разработке)", "UZB": "Loyiha #3 (Ishlab chiqilmoqda)", "DEU": "Projekt #3 (In Entwicklung)", "FRA": "Projet #3 (En développement)"},
			"subtitle": {
				"TR": "EB Stüdyo'nun üçüncü Google Play uygulaması. Hedef yayın dönemi: 2027 1. Çeyrek.",
				"ENG": "EB Stüdyo's third Google Play release currently in active development. Target window: Q1 2027.",
				"ESP": "La tercera aplicación de EB Stüdyo para Google Play, actualmente en desarrollo. Objetivo: Q1 2027.",
				"POR": "O terceiro aplicativo da EB Stüdyo para Google Play em desenvolvimento ativo. Meta: Q1 2027.",
				"ITA": "La terza app di EB Stüdyo per Google Play in fase di sviluppo. Obiettivo: Q1 2027.",
				"RUS": "Третье приложение EB Stüdyo для Google Play в активной разработке. Цель: 1 кв. 2027.",
				"UZB": "EB Stüdyo'ning Google Play uchun uchinchi ilovasi ishlab chiqilmoqda. Maqsad: 2027 Q1.",
				"DEU": "Die dritte Google Play App von EB Stüdyo befindet sich in Entwicklung. Ziel: Q1 2027.",
				"FRA": "La troisième application Google Play d'EB Stüdyo en développement actif. Objectif : T1 2027."
			},
			"badge": {"TR": "Q1 2027", "ENG": "Q1 2027", "ESP": "Q1 2027", "POR": "Q1 2027", "ITA": "Q1 2027", "RUS": "Q1 2027", "UZB": "Q1 2027", "DEU": "Q1 2027", "FRA": "T1 2027"}
		},
		{
			"id": "eb_studyo_portal",
			"package_name": "",
			"status": "web",
			"accent_color": "#BCE2FF",
			"icon_res": "res://eb studio 2.png",
			"icon_url": "https://www.ebstudyo.com/assets/logo-512.png",
			"store_url": "",
			"web_url": "https://www.ebstudyo.com/",
			"title": {"TR": "EB Stüdyo Web & Canlı Arena", "ENG": "EB Stüdyo Web & Live Arena", "ESP": "EB Stüdyo Web y Arena en Vivo", "POR": "EB Stüdyo Web e Arena ao Vivo", "ITA": "EB Stüdyo Web e Arena Live", "RUS": "EB Stüdyo Веб и Live Арена", "UZB": "EB Stüdyo Veb va Jonli Arena", "DEU": "EB Stüdyo Web & Live Arena", "FRA": "EB Stüdyo Web & Arène Live"},
			"subtitle": {
				"TR": "Küresel liderlik tablosu, derbi simülatörü, canlı yayın kuyruğu ve yeni oyun duyuruları.",
				"ENG": "Global leaderboard, derby simulator, live stream match queue and upcoming game drops.",
				"ESP": "Clasificación global, simulador de derbis, cola en vivo y próximos lanzamientos.",
				"POR": "Ranking global, simulador de clássicos, fila ao vivo e próximos lançamentos.",
				"ITA": "Classifica globale, simulatore derby, coda live e prossimi giochi in arrivo.",
				"RUS": "Мировой рейтинг, симулятор дерби, очередь прямых эфиров и анонсы новых игр.",
				"UZB": "Global reyting, derbi simulyatori, jonli efir navbati va yangi o'yin e'lonlari.",
				"DEU": "Globale Rangliste, Derby-Simulator, Livestream-Warteschlange und neue Spiel-Ankündigungen.",
				"FRA": "Classement mondial, simulateur de derby, file d'attente live et annonces de jeux."
			},
			"badge": {"TR": "EBSTUDYO.COM", "ENG": "EBSTUDYO.COM", "ESP": "EBSTUDYO.COM", "POR": "EBSTUDYO.COM", "ITA": "EBSTUDYO.COM", "RUS": "EBSTUDYO.COM", "UZB": "EBSTUDYO.COM", "DEU": "EBSTUDYO.COM", "FRA": "EBSTUDYO.COM"}
		}
	]

func init_remote_catalogs():
	dynamic_skins_catalog = _default_skins_catalog()
	dynamic_hats_catalog = _default_hats_catalog()
	_rebuild_dynamic_hats_map()
	remote_games_catalog = _default_games_catalog()

	# Load cached catalogs synchronously for instant offline availability
	var cosm_cache = REMOTE_CACHE_DIR + "/cosmetics.json"
	if FileAccess.file_exists(cosm_cache):
		var f = FileAccess.open(cosm_cache, FileAccess.READ)
		if f:
			var parsed = JSON.parse_string(f.get_as_text())
			f.close()
			if typeof(parsed) == TYPE_DICTIONARY:
				_apply_remote_cosmetics_payload(parsed, false)

	var games_cache = REMOTE_CACHE_DIR + "/games.json"
	if FileAccess.file_exists(games_cache):
		var gf = FileAccess.open(games_cache, FileAccess.READ)
		if gf:
			var gparsed = JSON.parse_string(gf.get_as_text())
			gf.close()
			if typeof(gparsed) == TYPE_DICTIONARY:
				_apply_remote_games_payload(gparsed, false)

	var ad_cfg_cache = REMOTE_CACHE_DIR + "/ad_config.json"
	if FileAccess.file_exists(ad_cfg_cache):
		var af = FileAccess.open(ad_cfg_cache, FileAccess.READ)
		if af:
			var aparsed = JSON.parse_string(af.get_as_text())
			af.close()
			if typeof(aparsed) == TYPE_DICTIONARY and int(aparsed.get("schema_version", 0)) >= 1:
				var is_stale_v1_off = (int(aparsed.get("schema_version", 0)) < 2 and not bool(aparsed.get("ads_enabled", true)))
				if not is_stale_v1_off:
					_apply_remote_ad_config(aparsed, false)
	_ad_config_last_ads_state = is_ads_enabled()
	_ad_config_last_promo_state = is_unlimited_matches_promo_active()

func _rebuild_dynamic_hats_map():
	dynamic_hats_map.clear()
	for k in HATS.keys():
		dynamic_hats_map[k] = HATS[k].duplicate(true)
	for entry in dynamic_hats_catalog:
		if typeof(entry) == TYPE_DICTIONARY:
			var hid = str(entry.get("id", ""))
			if hid != "" and hid != "none":
				dynamic_hats_map[hid] = entry

func get_hat_config(hat_id: String) -> Dictionary:
	if dynamic_hats_map.has(hat_id):
		return dynamic_hats_map[hat_id]
	if HATS.has(hat_id):
		return HATS[hat_id]
	return {}

func get_localized_catalog_text(entry: Dictionary, field: String, fallback: String = "") -> String:
	var val = entry.get(field, null)
	if typeof(val) == TYPE_DICTIONARY:
		if val.has(current_lang) and str(val[current_lang]).strip_edges() != "":
			return str(val[current_lang])
		if val.has("ENG") and str(val["ENG"]).strip_edges() != "":
			return str(val["ENG"])
		if val.has("TR") and str(val["TR"]).strip_edges() != "":
			return str(val["TR"])
	elif typeof(val) == TYPE_STRING and val.strip_edges() != "":
		return val
	return fallback

func get_hat_texture(hat_id: String) -> Texture2D:
	if hat_id == "" or hat_id == "none":
		return null
	var cfg = get_hat_config(hat_id)
	if cfg.is_empty():
		return null
	var local_path = str(cfg.get("texture_path", ""))
	if local_path != "" and local_path.begins_with("res://") and ResourceLoader.exists(local_path):
		if _remote_texture_cache.has(local_path):
			return _remote_texture_cache[local_path]
		var res = load(local_path)
		if res is Texture2D:
			_remote_texture_cache[local_path] = res
			return res
	var url = str(cfg.get("texture_url", "")).strip_edges()
	if url.begins_with("https://"):
		return get_remote_image_texture("hats", hat_id, url)
	return null

func get_remote_image_texture(cache_subdir: String, item_id: String, url: String) -> Texture2D:
	var safe_id = _sanitize_cache_id(item_id)
	var cache_key = cache_subdir + "/" + safe_id
	if _remote_texture_cache.has(cache_key) and _remote_texture_cache[cache_key] != null:
		return _remote_texture_cache[cache_key]

	var cache_file = REMOTE_CACHE_DIR + "/" + cache_subdir + "/" + safe_id + ".img"
	if FileAccess.file_exists(cache_file):
		var f = FileAccess.open(cache_file, FileAccess.READ)
		if f:
			var buf = f.get_buffer(f.get_length())
			f.close()
			var tex = _decode_image_buffer(buf)
			if tex:
				_remote_texture_cache[cache_key] = tex
				return tex

	if url.begins_with("https://") and OS.get_name() != "Web":
		_queue_remote_image_download(cache_subdir, safe_id, url)
	return null

func _decode_image_buffer(buf: PackedByteArray) -> Texture2D:
	if buf.size() < 12 or buf.size() > 2 * 1024 * 1024:
		return null
	var img = Image.new()
	var err = ERR_FILE_UNRECOGNIZED
	if buf[0] == 0x89 and buf[1] == 0x50 and buf[2] == 0x4E and buf[3] == 0x47:
		err = img.load_png_from_buffer(buf)
	elif buf[0] == 0xFF and buf[1] == 0xD8:
		err = img.load_jpg_from_buffer(buf)
	elif buf[0] == 0x52 and buf[1] == 0x49 and buf[2] == 0x46 and buf[3] == 0x46:
		err = img.load_webp_from_buffer(buf)
	if err == OK and not img.is_empty():
		return ImageTexture.create_from_image(img)
	return null

func _queue_remote_image_download(cache_subdir: String, safe_id: String, url: String):
	var cache_key = cache_subdir + "/" + safe_id
	if _remote_downloads_in_flight.has(cache_key):
		return
	_remote_downloads_in_flight[cache_key] = true
	var http = HTTPRequest.new()
	http.timeout = 6.0
	http.body_size_limit = 2 * 1024 * 1024
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_remote_downloads_in_flight.erase(cache_key)
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200 and body.size() >= 12:
			var tex = _decode_image_buffer(body)
			if tex:
				_ensure_remote_cache_subdir(cache_subdir)
				var save_path = REMOTE_CACHE_DIR + "/" + cache_subdir + "/" + safe_id + ".img"
				var out_f = FileAccess.open(save_path, FileAccess.WRITE)
				if out_f:
					out_f.store_buffer(body)
					out_f.close()
				_remote_texture_cache[cache_key] = tex
				remote_asset_downloaded.emit(cache_key)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(url, PackedStringArray(["User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION]))
	if err != OK:
		_remote_downloads_in_flight.erase(cache_key)
		if is_instance_valid(http):
			http.queue_free()

func fetch_remote_cosmetics(force: bool = false):
	if (not force and _remote_cosmetics_fetch_started) or OS.get_name() == "Web":
		return
	_remote_cosmetics_fetch_started = true
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	var etag_file = REMOTE_CACHE_DIR + "/cosmetics.etag"
	var req_headers = PackedStringArray(["Accept: application/json", "User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION])
	if not force and FileAccess.file_exists(etag_file):
		var ef = FileAccess.open(etag_file, FileAccess.READ)
		if ef:
			var saved_etag = ef.get_as_text().strip_edges()
			ef.close()
			if saved_etag != "":
				req_headers.append("If-None-Match: " + saved_etag)
	http.request_completed.connect(func(result: int, response_code: int, headers: PackedStringArray, body: PackedByteArray):
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
			var text = body.get_string_from_utf8()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY and int(parsed.get("schema_version", 0)) >= 1:
				_ensure_remote_cache_subdir("")
				var f = FileAccess.open(REMOTE_CACHE_DIR + "/cosmetics.json", FileAccess.WRITE)
				if f:
					f.store_string(text)
					f.close()
				for h in headers:
					if h.to_lower().begins_with("etag:"):
						var new_etag = h.substr(5).strip_edges()
						if new_etag != "":
							var out_e = FileAccess.open(etag_file, FileAccess.WRITE)
							if out_e:
								out_e.store_string(new_etag)
								out_e.close()
						break
				_apply_remote_cosmetics_payload(parsed, true)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(COSMETICS_CATALOG_URL, req_headers)
	if err != OK and is_instance_valid(http):
		http.queue_free()

func _apply_remote_cosmetics_payload(parsed: Dictionary, emit_update: bool):
	var defaults_skins = _default_skins_catalog()
	var default_skin_by_id: Dictionary = {}
	for ds in defaults_skins:
		default_skin_by_id[ds["id"]] = ds

	var incoming_skins = parsed.get("skins", [])
	if typeof(incoming_skins) == TYPE_ARRAY and incoming_skins.size() > 0:
		var merged_skins: Array = []
		var seen_skins: Dictionary = {}
		for raw_s in incoming_skins:
			if typeof(raw_s) != TYPE_DICTIONARY:
				continue
			if bool(raw_s.get("hidden", false)):
				continue
			var sid = str(raw_s.get("id", "")).strip_edges()
			if sid == "" or seen_skins.has(sid):
				continue
			seen_skins[sid] = true
			var base: Dictionary = default_skin_by_id.get(sid, {}).duplicate(true)
			for k in raw_s.keys():
				base[k] = raw_s[k]
			base["id"] = sid
			base["price"] = max(0, int(base.get("price", 500)))
			if not base.has("border_color"):
				base["border_color"] = str(base.get("primary", "#FFFFFF"))
			if base.has("style"):
				remote_skin_styles[sid] = {
					"style": str(base.get("style", "aura")),
					"primary": Color(str(base.get("primary", "#00E676"))),
					"secondary": Color(str(base.get("secondary", "#FFFFFF"))),
					"glow": Color(str(base.get("glow", base.get("primary", "#00E676")))),
					"spark": Color(str(base.get("spark", "#FFFFFF")))
				}
			merged_skins.append(base)
		# Guarantee classic ball is always present
		if not seen_skins.has("default"):
			merged_skins.push_front(defaults_skins[0])
		dynamic_skins_catalog = merged_skins

	var defaults_hats = _default_hats_catalog()
	var default_hat_by_id: Dictionary = {}
	for dh in defaults_hats:
		default_hat_by_id[dh["id"]] = dh

	var incoming_hats = parsed.get("hats", [])
	if typeof(incoming_hats) == TYPE_ARRAY and incoming_hats.size() > 0:
		var merged_hats: Array = [defaults_hats[0]]  # "none" always first
		var seen_hats: Dictionary = {"none": true}
		for raw_h in incoming_hats:
			if typeof(raw_h) != TYPE_DICTIONARY:
				continue
			if bool(raw_h.get("hidden", false)):
				continue
			var hid = str(raw_h.get("id", "")).strip_edges()
			if hid == "" or seen_hats.has(hid):
				continue
			seen_hats[hid] = true
			var base_h: Dictionary = default_hat_by_id.get(hid, {}).duplicate(true)
			for k in raw_h.keys():
				base_h[k] = raw_h[k]
			base_h["id"] = hid
			base_h["price"] = max(0, int(base_h.get("price", 500)))
			merged_hats.append(base_h)
			var t_url = str(base_h.get("texture_url", "")).strip_edges()
			if t_url.begins_with("https://") and OS.get_name() != "Web":
				get_remote_image_texture("hats", hid, t_url)
		dynamic_hats_catalog = merged_hats
		_rebuild_dynamic_hats_map()

	# Remote Themes (zero-APK pure JSON color palettes merged into THEMES)
	var incoming_themes = parsed.get("themes", [])
	if typeof(incoming_themes) == TYPE_ARRAY:
		for raw_t in incoming_themes:
			if typeof(raw_t) != TYPE_DICTIONARY or bool(raw_t.get("hidden", false)):
				continue
			var tid = str(raw_t.get("id", "")).strip_edges()
			if tid == "":
				continue
			THEMES[tid] = {
				"bg_top": Color(str(raw_t.get("bg_top", "#96E6E6"))),
				"bg_bottom": Color(str(raw_t.get("bg_bottom", "#003232"))),
				"pitch_1": Color(str(raw_t.get("pitch_1", "#005050"))),
				"pitch_2": Color(str(raw_t.get("pitch_2", "#006E6E"))),
				"panel": Color(str(raw_t.get("panel", "#051919E6"))),
				"accent": Color(str(raw_t.get("accent", "#00FFC8")))
			}
			if raw_t.has("name") and typeof(raw_t["name"]) == TYPE_DICTIONARY:
				remote_theme_names[tid] = raw_t["name"]

	# Remote Teams (zero-APK teams with strictly lazy on-demand crest downloads)
	var incoming_teams = parsed.get("teams", [])
	if typeof(incoming_teams) == TYPE_ARRAY:
		for raw_tm in incoming_teams:
			if typeof(raw_tm) != TYPE_DICTIONARY or bool(raw_tm.get("hidden", false)):
				continue
			var t_name = str(raw_tm.get("name", "")).strip_edges()
			var t_short = str(raw_tm.get("short", "")).strip_edges().to_upper()
			if t_name == "" or t_short == "":
				continue
			var raw_cols = raw_tm.get("colors", ["#1E3A8A", "#FFFFFF"])
			var c0 = Color(str(raw_cols[0])) if (typeof(raw_cols) == TYPE_ARRAY and raw_cols.size() >= 1) else Color8(30, 58, 138)
			var c1 = Color(str(raw_cols[1])) if (typeof(raw_cols) == TYPE_ARRAY and raw_cols.size() >= 2) else Color.WHITE
			var players_arr: Array = []
			if typeof(raw_tm.get("players", null)) == TYPE_ARRAY:
				for p_item in raw_tm["players"]:
					players_arr.append(str(p_item))
			TEAMS[t_name] = {
				"colors": [c0, c1],
				"short": t_short,
				"league": str(raw_tm.get("league", "SUPER_LIG")).strip_edges(),
				"type": str(raw_tm.get("type", "club")).strip_edges(),
				"players": players_arr
			}
			var b_url = str(raw_tm.get("badge_url", "")).strip_edges()
			if b_url.begins_with("https://"):
				remote_team_badge_urls[t_name] = b_url
				if TEAM_BADGES.has(t_name) and TEAM_BADGES[t_name] == null:
					TEAM_BADGES.erase(t_name)

	remote_cosmetics_loaded = true
	if emit_update:
		remote_cosmetics_updated.emit()

func fetch_remote_games(force: bool = false):
	if (not force and _remote_games_fetch_started) or OS.get_name() == "Web":
		return
	_remote_games_fetch_started = true
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
			var text = body.get_string_from_utf8()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY and int(parsed.get("schema_version", 0)) >= 1:
				_ensure_remote_cache_subdir("")
				var f = FileAccess.open(REMOTE_CACHE_DIR + "/games.json", FileAccess.WRITE)
				if f:
					f.store_string(text)
					f.close()
				_apply_remote_games_payload(parsed, true)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(GAMES_CATALOG_URL, PackedStringArray(["Accept: application/json", "User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION]))
	if err != OK and is_instance_valid(http):
		http.queue_free()

func _apply_remote_games_payload(parsed: Dictionary, emit_update: bool):
	var s_url = str(parsed.get("studio_url", "")).strip_edges()
	if s_url.begins_with("https://"):
		remote_studio_url = s_url
	var incoming_games = parsed.get("games", [])
	if typeof(incoming_games) == TYPE_ARRAY and incoming_games.size() > 0:
		var clean_games: Array = []
		for raw_g in incoming_games:
			if typeof(raw_g) != TYPE_DICTIONARY:
				continue
			if bool(raw_g.get("hidden", false)):
				continue
			var gid = str(raw_g.get("id", "")).strip_edges()
			if gid == "":
				continue
			var gcopy = raw_g.duplicate(true)
			if gid == "bol_gol_futbol" and not gcopy.has("icon_res"):
				gcopy["icon_res"] = "res://icon.png"
			elif gid == "eb_studyo_portal" and not gcopy.has("icon_res"):
				gcopy["icon_res"] = "res://eb studio 2.png"
			clean_games.append(gcopy)
			var i_url = str(gcopy.get("icon_url", "")).strip_edges()
			if i_url.begins_with("https://") and OS.get_name() != "Web":
				get_remote_image_texture("games", gid, i_url)
		if clean_games.size() > 0:
			remote_games_catalog = clean_games
	remote_games_loaded = true
	if emit_update:
		remote_games_updated.emit()

func _ensure_network_recovery_timer() -> void:
	if _is_network_verified or OS.get_name() == "Web" or is_automation_mode:
		return
	if _network_recovery_timer == null or not is_instance_valid(_network_recovery_timer):
		_network_recovery_timer = Timer.new()
		_network_recovery_timer.name = "NetworkRecoveryTimer"
		_network_recovery_timer.wait_time = 12.0
		_network_recovery_timer.one_shot = false
		_network_recovery_timer.timeout.connect(func():
			if _is_network_verified:
				if is_instance_valid(_network_recovery_timer):
					_network_recovery_timer.stop()
				return
			fetch_remote_ad_config(true)
		)
		add_child(_network_recovery_timer)
	if _network_recovery_timer.is_stopped():
		_network_recovery_timer.start()

func mark_network_online() -> void:
	var was_offline = not _is_network_verified
	_is_network_verified = true
	if is_instance_valid(_network_recovery_timer) and not _network_recovery_timer.is_stopped():
		_network_recovery_timer.stop()
	if offline_matches_since_last_online > 0:
		offline_matches_since_last_online = 0
		save_progression(false)
	_interstitial_retry_count = 0
	_global_rewarded_retry_count = 0
	if was_offline:
		if is_ads_enabled():
			var admob_node = get_admob()
			if admob_node:
				if admob_node.get("is_initialization_completed") != true:
					if _admob_init_started:
						admob_node.initialize()
					else:
						_finalize_admob_initialize(admob_node)
		refresh_matchday_notifications(false)
		network_restored.emit()

func trigger_network_recovery_now() -> void:
	if OS.get_name() == "Web" or is_automation_mode:
		return
	fetch_remote_ad_config(true)
	if not _is_network_verified:
		_ensure_network_recovery_timer()

func has_device_internet_now() -> bool:
	if OS.get_name() == "Android":
		var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
		if godot_app != null:
			var connected = bool(godot_app.isNetworkConnected())
			if not connected:
				_is_network_verified = false
				_ensure_network_recovery_timer()
			return connected
	return _is_network_verified

func is_network_or_ads_available() -> bool:
	if OS.get_name() == "Android":
		if not has_device_internet_now():
			return false
		return true
	if _is_network_verified:
		return true
	var admob_node = admob_instance if (admob_instance and is_instance_valid(admob_instance)) else get_node_or_null("Admob")
	if admob_node:
		if admob_node.has_method("is_rewarded_ad_loaded") and admob_node.is_rewarded_ad_loaded():
			return true
		if admob_node.has_method("is_interstitial_ad_loaded") and admob_node.is_interstitial_ad_loaded():
			return true
	return false

func is_offline_match_blocked() -> bool:
	if has_no_ads() or OS.get_name() == "Web" or is_automation_mode:
		return false
	if is_network_or_ads_available():
		return false
	return offline_matches_since_last_online >= OFFLINE_FREE_MATCH_ALLOWANCE

func record_match_network_usage() -> void:
	if has_no_ads() or OS.get_name() == "Web" or is_automation_mode:
		return
	if is_network_or_ads_available():
		if offline_matches_since_last_online != 0:
			offline_matches_since_last_online = 0
			save_progression(false)
	else:
		offline_matches_since_last_online += 1
		save_progression(false)
		_ensure_network_recovery_timer()

func fetch_remote_ad_config(force: bool = false, on_done: Callable = Callable()):
	if OS.get_name() == "Web" or is_automation_mode:
		if on_done.is_valid():
			on_done.call(false)
		return
	var now_u = Time.get_unix_time_from_system()
	if _ad_config_fetch_in_flight:
		return
	if not force and _ad_config_last_success_unix > 0.0 and (now_u - _ad_config_last_success_unix) < AD_CONFIG_RESUMED_REFRESH_SEC:
		if on_done.is_valid():
			on_done.call(true)
		return
	_ad_config_fetch_started = true
	_ad_config_fetch_in_flight = true
	_ad_config_last_fetch_unix = now_u
	var http = HTTPRequest.new()
	http.timeout = 4.5
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_ad_config_fetch_in_flight = false
		var ok_resp = false
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
			var text = body.get_string_from_utf8()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY and int(parsed.get("schema_version", 0)) >= 1:
				ok_resp = true
				_ad_config_last_success_unix = Time.get_unix_time_from_system()
				_ensure_remote_cache_subdir("")
				var f = FileAccess.open(REMOTE_CACHE_DIR + "/ad_config.json", FileAccess.WRITE)
				if f:
					f.store_string(text)
					f.close()
				_apply_remote_ad_config(parsed, true)
				mark_network_online()
		if not ok_resp:
			_ensure_network_recovery_timer()
		if on_done.is_valid():
			on_done.call(ok_resp)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(AD_CONFIG_URL, PackedStringArray([
		"Accept: application/json",
		"Cache-Control: no-cache",
		"User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION
	]))
	if err != OK:
		_ad_config_fetch_in_flight = false
		_ensure_network_recovery_timer()
		if on_done.is_valid():
			on_done.call(false)
		if is_instance_valid(http):
			http.queue_free()

func _apply_remote_ad_config(parsed: Dictionary, emit_update: bool):
	if parsed.has("ads_enabled"):
		ads_enabled = bool(parsed["ads_enabled"])
	if parsed.has("unlimited_matches_promo"):
		unlimited_matches_promo = bool(parsed["unlimited_matches_promo"])
	if parsed.has("banner_enabled"):
		ad_banner_enabled = bool(parsed["banner_enabled"])
	if parsed.has("interstitial_enabled"):
		ad_interstitial_enabled = bool(parsed["interstitial_enabled"])
	if parsed.has("rewarded_enabled"):
		ad_rewarded_enabled = bool(parsed["rewarded_enabled"])
	if parsed.has("app_open_enabled"):
		ad_app_open_enabled = bool(parsed["app_open_enabled"])
	if parsed.has("app_open_min_bg_sec"):
		app_open_min_bg_sec = clampf(float(parsed["app_open_min_bg_sec"]), 15.0, 600.0)
	if parsed.has("app_open_min_interval_sec"):
		app_open_min_interval_sec = clampf(float(parsed["app_open_min_interval_sec"]), 60.0, 900.0)
	if parsed.has("app_open_fullscreen_shield_sec"):
		app_open_fullscreen_shield_sec = clampf(float(parsed["app_open_fullscreen_shield_sec"]), 30.0, 300.0)
	if parsed.has("app_open_grace_matches"):
		app_open_grace_matches = clampi(int(parsed["app_open_grace_matches"]), 0, 20)
	if parsed.has("app_open_max_per_session"):
		app_open_max_per_session = clampi(int(parsed["app_open_max_per_session"]), 1, 10)
	if parsed.has("min_version_code_for_ads"):
		min_version_code_for_ads = max(0, int(parsed["min_version_code_for_ads"]))
	if parsed.has("auto_enable_ads_after_utc"):
		ad_auto_enable_after_unix = _parse_iso_utc_to_unix(str(parsed["auto_enable_ads_after_utc"]))
	if parsed.has("promo_end_utc"):
		promo_end_unix = _parse_iso_utc_to_unix(str(parsed["promo_end_utc"]))
	if parsed.has("free_gift_cooldown_sec"):
		free_gift_cooldown_sec = clampf(float(parsed["free_gift_cooldown_sec"]), 30.0, 3600.0)
	if parsed.has("wheel_extra_cooldown_sec"):
		wheel_extra_cooldown_sec = clampf(float(parsed["wheel_extra_cooldown_sec"]), 60.0, 7200.0)
	if parsed.has("rewarded_ad_cooldown_sec"):
		rewarded_ad_cooldown_sec = clampf(float(parsed["rewarded_ad_cooldown_sec"]), 15.0, 600.0)
	if parsed.has("interstitial_grace_matches"):
		interstitial_grace_matches = clampi(int(parsed["interstitial_grace_matches"]), 0, 20)
	if parsed.has("interstitial_every_n_matches"):
		interstitial_every_n_matches = clampi(int(parsed["interstitial_every_n_matches"]), 1, 10)
	if parsed.has("interstitial_min_interval_sec"):
		interstitial_min_interval_sec = clampf(float(parsed["interstitial_min_interval_sec"]), 30.0, 600.0)
	if parsed.has("interstitial_rewarded_shield_sec"):
		interstitial_rewarded_shield_sec = clampf(float(parsed["interstitial_rewarded_shield_sec"]), 0.0, 300.0)
	if parsed.has("rewarded_coin_amount"):
		rewarded_coin_amount = clampi(int(parsed["rewarded_coin_amount"]), 25, 500)
	if parsed.has("post_match_reward_multiplier"):
		post_match_reward_multiplier = clampi(int(parsed["post_match_reward_multiplier"]), 2, 5)
	if parsed.has("post_match_2x_enabled"):
		post_match_2x_enabled = bool(parsed["post_match_2x_enabled"])
	if parsed.has("daily_login_2x_enabled"):
		daily_login_2x_enabled = bool(parsed["daily_login_2x_enabled"])
	if parsed.has("max_ad_content_rating"):
		var raw_r = str(parsed["max_ad_content_rating"]).strip_edges().to_upper()
		if raw_r in ["G", "PG", "T"]:
			ad_max_content_rating = raw_r
			if admob_instance and is_instance_valid(admob_instance):
				_apply_admob_content_rating(admob_instance)
	_evaluate_ad_config_transition(emit_update)

func _evaluate_ad_config_transition(emit_update: bool):
	var new_ads = is_ads_enabled()
	var new_promo = is_unlimited_matches_promo_active()
	var prev_ads = _ad_config_last_ads_state
	var prev_promo = _ad_config_last_promo_state
	_ad_config_last_ads_state = new_ads
	_ad_config_last_promo_state = new_promo

	if not emit_update:
		return
	if new_ads != prev_ads:
		if new_ads:
			init_admob()
		else:
			remove_all_banners()
	if new_ads != prev_ads or new_promo != prev_promo:
		ad_config_updated.emit(new_ads, new_promo)

# ======================================================
# STATS PERSISTENCE  (user://stats.json)
# ======================================================
func save_stats(sync_cloud: bool = true):
	if match_history.size() > 100:
		match_history = match_history.slice(match_history.size() - 100)
	var final_path = "user://stats.json"
	var file = FileAccess.open(final_path, FileAccess.WRITE)
	if file:
		file.store_string(JSON.stringify(match_history))
		file.close()
	if sync_cloud:
		sync_cloud_save(true)

func load_stats():
	if OS.get_name() == "Web":
		await get_tree().process_frame
	if not FileAccess.file_exists("user://stats.json"):
		return
	var file = FileAccess.open("user://stats.json", FileAccess.READ)
	if file:
		var raw = file.get_as_text()
		file.close()
		var parsed = JSON.parse_string(raw)
		if parsed is Array:
			match_history = parsed
			if match_history.size() > 100:
				match_history = match_history.slice(match_history.size() - 100)
			recalculate_favorite_team_goals()


func get_share_reward_remaining_sec() -> float:
	if last_share_reward_time <= 0.0:
		return 0.0
	var now = Time.get_unix_time_from_system()
	if last_share_reward_time > now + 300.0:
		return SHARE_REWARD_COOLDOWN_SEC
	return max(0.0, (last_share_reward_time + SHARE_REWARD_COOLDOWN_SEC) - now)

func can_claim_share_reward() -> bool:
	return get_share_reward_remaining_sec() <= 0.0

func claim_share_reward() -> int:
	if not can_claim_share_reward():
		return 0
	last_share_reward_time = Time.get_unix_time_from_system()
	ad_credits += SHARE_REWARD_COINS
	save_progression(true)
	return SHARE_REWARD_COINS

func maybe_auto_sync_leaderboard(match_completed: bool = false) -> bool:
	if is_automation_mode or favorite_team == "" or _leaderboard_sync_in_flight:
		return false
	if match_completed:
		_matches_since_leaderboard_sync += 1
	var current_goals = recalculate_favorite_team_goals()
	if current_goals <= 0:
		return false
	var is_dirty = (current_goals != last_synced_fav_goals) or (favorite_team != last_synced_fav_team)
	if not is_dirty:
		return false
	var now = Time.get_unix_time_from_system()
	var due_by_time = (last_auto_leaderboard_sync_ts <= 0.0) or ((now - last_auto_leaderboard_sync_ts) >= AUTO_LEADERBOARD_SYNC_INTERVAL_SEC)
	var due_by_matches = (last_synced_fav_goals < 0) or (_matches_since_leaderboard_sync >= AUTO_LEADERBOARD_SYNC_EVERY_N_MATCHES)
	if not (due_by_time or due_by_matches):
		return false
	sync_web_leaderboard()
	return true

func sync_web_leaderboard(custom_player_name: String = "", on_done: Callable = Callable()):
	if favorite_team == "":
		if on_done.is_valid():
			on_done.call(false, 0)
		return
	if _leaderboard_sync_in_flight:
		if on_done.is_valid():
			on_done.call(false, int(favorite_team_goals_scored))
		return
	_leaderboard_sync_in_flight = true
	recalculate_favorite_team_goals()
	var p_name = custom_player_name.strip_edges()
	if p_name == "":
		p_name = player_name.strip_edges()
	if p_name == "":
		p_name = get_active_custom_player_name().strip_edges()
	if p_name == "" or p_name == "Kaptan":
		p_name = favorite_team + " Yıldızı"
	var dev_id = OS.get_unique_id()
	if dev_id.strip_edges() == "":
		dev_id = "web-" + (p_name + "::" + favorite_team).sha256_text().substr(0, 12)
	var http = HTTPRequest.new()
	add_child(http)
	http.timeout = 10.0
	var goals = int(favorite_team_goals_scored)
	http.request_completed.connect(func(_result, response_code, _headers, _body):
		_leaderboard_sync_in_flight = false
		if is_instance_valid(http):
			http.queue_free()
		var ok = (response_code == 200)
		if ok:
			last_synced_fav_goals = goals
			last_synced_fav_team = favorite_team
			last_auto_leaderboard_sync_ts = Time.get_unix_time_from_system()
			_matches_since_leaderboard_sync = 0
			save_progression(false)
		print("[LeaderboardSync] Status=", response_code, " player=", p_name, " team=", favorite_team, " goals=", goals)
		if on_done.is_valid():
			on_done.call(ok, goals)
	)
	var url = "https://www.ebstudyo.com/api/sync_score.php"
	var headers = [
		"Content-Type: application/json",
		"User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION
	]
	var payload = JSON.stringify({
		"player_name": p_name,
		"team_name": favorite_team,
		"goals": goals,
		"device_id": dev_id
	})
	var err = http.request(url, headers, HTTPClient.METHOD_POST, payload)
	if err != OK:
		_leaderboard_sync_in_flight = false
		if is_instance_valid(http):
			http.queue_free()
		if on_done.is_valid():
			on_done.call(false, goals)

func send_startup_telemetry():
	if is_automation_mode or _startup_telemetry_sent:
		return
	_startup_telemetry_sent = true
	var is_first = not first_install_ping_sent
	var ev_name = "first_install" if is_first else "app_open"
	var dev_id = OS.get_unique_id().strip_edges()
	if dev_id == "":
		dev_id = "anon-" + str(Time.get_unix_time_from_system()) + "-" + str(randi())
	var http = HTTPRequest.new()
	http.timeout = 4.5
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, _body: PackedByteArray):
		if is_instance_valid(http):
			http.queue_free()
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200 and is_first:
			first_install_ping_sent = true
			save_progression(false)
	)
	var payload = JSON.stringify({
		"event": ev_name,
		"device_id": dev_id,
		"app": "bol_gol_futbol",
		"version_code": CURRENT_VERSION_CODE,
		"version_name": CURRENT_GAME_VERSION,
		"platform": OS.get_name().to_lower(),
		"lang": current_lang,
		"region": get_player_region_code()
	})
	var headers = PackedStringArray([
		"Content-Type: application/json",
		"User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION
	])
	var err = http.request(TELEMETRY_URL, headers, HTTPClient.METHOD_POST, payload)
	if err != OK and is_instance_valid(http):
		http.queue_free()

func _init_analytics_engine() -> void:
	if _analytics_session_id == "":
		var rng = RandomNumberGenerator.new()
		rng.randomize()
		_analytics_session_id = "%08x%04x" % [rng.randi(), rng.randi() & 0xffff]
	_analytics_session_start_unix = Time.get_unix_time_from_system()
	if _analytics_flush_timer == null or not is_instance_valid(_analytics_flush_timer):
		_analytics_flush_timer = Timer.new()
		_analytics_flush_timer.name = "AnalyticsFlushTimer"
		_analytics_flush_timer.wait_time = ANALYTICS_FLUSH_INTERVAL_SEC
		_analytics_flush_timer.one_shot = false
		_analytics_flush_timer.autostart = true
		_analytics_flush_timer.timeout.connect(func():
			if _analytics_queue.size() > 0 and not is_on_match_pitch():
				flush_analytics_queue(false)
		)
		add_child(_analytics_flush_timer)

func set_analytics_enabled(val: bool) -> void:
	analytics_enabled = val
	if not val:
		_analytics_queue.clear()
	save_progression(false)

func track_event(event_name: String, props: Dictionary = {}) -> void:
	if is_automation_mode or not analytics_enabled or OS.get_name() == "Web":
		return
	var clean_name = event_name.strip_edges().to_lower()
	if clean_name == "":
		return
	var safe_props: Dictionary = {}
	var key_count = 0
	for k in props.keys():
		if key_count >= 6:
			break
		var ks = str(k).strip_edges().left(24)
		var v = props[k]
		if v is bool or v is int or v is float:
			safe_props[ks] = v
			key_count += 1
		elif v is String:
			safe_props[ks] = v.strip_edges().left(36)
			key_count += 1
	if _analytics_queue.size() >= MAX_ANALYTICS_QUEUE:
		_analytics_queue.pop_front()
	_analytics_queue.append({
		"n": clean_name.left(32),
		"t": int(Time.get_unix_time_from_system()),
		"p": safe_props
	})
	if _analytics_queue.size() >= ANALYTICS_FLUSH_BATCH_SIZE and not is_on_match_pitch():
		flush_analytics_queue(false)

func track_screen_view(screen_name: String) -> void:
	track_event("screen_view", {"screen": screen_name})

func track_ad_event(ad_type: String, action: String, placement: String) -> void:
	if ad_type == "rewarded" and action == "earned":
		_analytics_session_rewarded += 1
	track_event("ad_event", {
		"type": ad_type,
		"action": action,
		"placement": placement
	})

func track_economy_event(action: String, item: String = "", value: int = 0) -> void:
	var p: Dictionary = {"action": action}
	if item != "":
		p["item"] = item
	if value != 0:
		p["val"] = value
	track_event("economy_event", p)

func track_friction_event(friction_type: String, detail: String = "") -> void:
	var p: Dictionary = {"type": friction_type}
	if detail != "":
		p["detail"] = detail
	track_event("friction_event", p)

func flush_analytics_queue(include_session_summary: bool = false) -> void:
	if is_automation_mode or not analytics_enabled or OS.get_name() == "Web":
		_analytics_queue.clear()
		return
	if include_session_summary and _analytics_session_start_unix > 0.0:
		var dur_sec = max(0, int(Time.get_unix_time_from_system() - _analytics_session_start_unix))
		if dur_sec >= 5:
			track_event("session_summary", {
				"dur_s": dur_sec,
				"matches": _analytics_session_matches,
				"interstitials": session_interstitials_shown,
				"rewarded": _analytics_session_rewarded,
				"ad_free": has_no_ads()
			})
	if _analytics_queue.is_empty() or _analytics_flush_in_flight:
		return
	var batch = _analytics_queue.duplicate()
	_analytics_queue.clear()
	_analytics_flush_in_flight = true
	var http = HTTPRequest.new()
	http.timeout = 4.0
	add_child(http)
	http.request_completed.connect(func(_result: int, _response_code: int, _headers: PackedStringArray, _body: PackedByteArray):
		_analytics_flush_in_flight = false
		if is_instance_valid(http):
			http.queue_free()
	)
	var payload = JSON.stringify({
		"event": "behavior_batch",
		"sid": _analytics_session_id,
		"app": "bol_gol_futbol",
		"version_code": CURRENT_VERSION_CODE,
		"version_name": CURRENT_GAME_VERSION,
		"platform": OS.get_name().to_lower(),
		"lang": current_lang,
		"region": get_player_region_code(),
		"events": batch
	})
	var headers = PackedStringArray([
		"Content-Type: application/json",
		"User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION
	])
	var err = http.request(TELEMETRY_URL, headers, HTTPClient.METHOD_POST, payload)
	if err != OK:
		_analytics_flush_in_flight = false
		if is_instance_valid(http):
			http.queue_free()

# ======================================================
# LOCAL MATCHDAY NOTIFICATIONS (ON-DEVICE, ZERO SERVER PUSH)
# ======================================================
func has_native_notification_permission() -> bool:
	if is_automation_mode or OS.get_name() != "Android":
		return false
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return false
	return bool(godot_app.hasNotificationPermission())

func request_native_notification_permission() -> bool:
	notification_permission_asked = true
	save_progression(false)
	if is_automation_mode or OS.get_name() != "Android":
		return false
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return false
	return bool(godot_app.requestNotificationPermission())

func _poll_notification_permission_result() -> void:
	if is_automation_mode or OS.get_name() != "Android":
		return
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return
	var res = int(godot_app.consumeNotificationPermissionResult())
	if res == 1:
		notifications_enabled = true
		save_progression(false)
		track_event("notif_permission", {"granted": true})
		refresh_matchday_notifications(true)
	elif res == 0:
		notifications_enabled = false
		save_progression(false)
		track_event("notif_permission", {"granted": false})
		cancel_all_matchday_notifications()

func _check_opened_from_notification() -> void:
	if is_automation_mode or OS.get_name() != "Android":
		return
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return
	var kind = str(godot_app.consumeOpenedNotificationKind()).strip_edges()
	if kind != "":
		track_event("notif_opened", {"kind": kind})

func set_notifications_enabled(val: bool, request_perm_if_needed: bool = true) -> void:
	notifications_enabled = val
	save_progression(false)
	if not val:
		cancel_all_matchday_notifications()
		return
	if OS.get_name() == "Android":
		if has_native_notification_permission():
			refresh_matchday_notifications(true)
		elif request_perm_if_needed:
			request_native_notification_permission()

func cancel_all_matchday_notifications() -> void:
	_notif_last_scheduled_signature = ""
	if OS.get_name() != "Android":
		return
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app != null:
		godot_app.cancelAllMatchNotifications()

func should_prompt_notification_permission() -> bool:
	if is_automation_mode or OS.get_name() != "Android":
		return false
	if not notifications_enabled or notification_permission_asked:
		return false
	if max(lifetime_matches_played, match_history.size()) < 1:
		return false
	if has_native_notification_permission():
		return false
	return true

func _get_local_tz_offset_sec() -> int:
	var tz = Time.get_time_zone_from_system()
	if typeof(tz) == TYPE_DICTIONARY and tz.has("bias"):
		return int(tz["bias"]) * 60
	return 0

func _unix_to_local_ymd(unix_ts: int, tz_offset_sec: int) -> String:
	var dt = Time.get_datetime_dict_from_unix_time(unix_ts + tz_offset_sec)
	return "%04d-%02d-%02d" % [int(dt["year"]), int(dt["month"]), int(dt["day"])]

func _clamp_trigger_to_quiet_hours(target_unix: int, now_unix: int, tz_offset_sec: int) -> int:
	var local_ts = target_unix + tz_offset_sec
	var dt = Time.get_datetime_dict_from_unix_time(local_ts)
	var mins_of_day = int(dt["hour"]) * 60 + int(dt["minute"])
	var day_start_local = local_ts - (mins_of_day * 60 + int(dt["second"]))
	if mins_of_day < 600: # before 10:00 local -> move to 10:00
		local_ts = day_start_local + 600 * 60
	elif mins_of_day > 1290: # after 21:30 local -> move to 21:15
		local_ts = day_start_local + 1275 * 60
	var clamped = local_ts - tz_offset_sec
	if clamped <= now_unix + 300:
		return 0
	return clamped

func _format_fav_matchday_copy(fav_display: String, opp_display: String, lang: String) -> Dictionary:
	match lang:
		"ENG":
			return {
				"title": "⚽ Matchday: %s!" % fav_display,
				"body": "Kickoff vs %s in 2h. Predict the score now!" % opp_display
			}
		"ESP":
			return {
				"title": "⚽ ¡Día de partido: %s!" % fav_display,
				"body": "En 2h contra %s. ¡Simula el resultado ya!" % opp_display
			}
		"POR":
			return {
				"title": "⚽ Dia de jogo: %s!" % fav_display,
				"body": "Faltam 2h contra %s. Simula o placar agora!" % opp_display
			}
		"ITA":
			return {
				"title": "⚽ Giorno di partita: %s!" % fav_display,
				"body": "Tra 2 ore contro %s. Simula subito il risultato!" % opp_display
			}
		"RUS":
			return {
				"title": "⚽ День матча: %s!" % fav_display,
				"body": "Матч против %s через 2 часа. Угадай счет!" % opp_display
			}
		"UZB":
			return {
				"title": "⚽ O'yin kuni: %s!" % fav_display,
				"body": "%s ga qarshi o'yinga 2 soat qoldi. Hisobni taxmin qil!" % opp_display
			}
		"DEU":
			return {
				"title": "⚽ Spieltag: %s!" % fav_display,
				"body": "Anpfiff gegen %s in 2 Std. Jetzt Ergebnis tippen!" % opp_display
			}
		"FRA":
			return {
				"title": "⚽ Jour de match : %s !" % fav_display,
				"body": "Coup d'envoi contre %s dans 2h. Simule le score !" % opp_display
			}
		_:
			return {
				"title": "⚽ Maç Günü: %s!" % fav_display,
				"body": "%s maçına 2 saat kaldı. Skoru Bol Gol'de tahmin et!" % opp_display
			}

func _format_busy_matchday_copy(home_display: String, away_display: String, other_count: int, lang: String) -> Dictionary:
	var has_others = other_count > 0
	match lang:
		"ENG":
			return {
				"title": "🔥 Big Matchday Today!",
				"body": ("%s vs %s & %d more clashes. Play now!" % [home_display, away_display, other_count]) if has_others else ("%s vs %s today! Predict the score now." % [home_display, away_display])
			}
		"ESP":
			return {
				"title": "🔥 ¡Gran Jornada Hoy!",
				"body": ("%s vs %s y %d partidos más. ¡Juega ya!" % [home_display, away_display, other_count]) if has_others else ("¡%s vs %s hoy! Simula el resultado." % [home_display, away_display])
			}
		"POR":
			return {
				"title": "🔥 Grande Rodada Hoje!",
				"body": ("%s x %s e mais %d jogos. Jogue agora!" % [home_display, away_display, other_count]) if has_others else ("%s x %s hoje! Simula o placar agora." % [home_display, away_display])
			}
		"ITA":
			return {
				"title": "🔥 Grande Giornata di Calcio!",
				"body": ("%s - %s e altre %d sfide. Gioca ora!" % [home_display, away_display, other_count]) if has_others else ("%s - %s oggi! Simula il risultato." % [home_display, away_display])
			}
		"RUS":
			return {
				"title": "🔥 Большой футбольный день!",
				"body": ("%s - %s и еще %d матчей. Играй сейчас!" % [home_display, away_display, other_count]) if has_others else ("%s - %s сегодня! Угадай счет в Bol Gol." % [home_display, away_display])
			}
		"UZB":
			return {
				"title": "🔥 Bugun katta o'yinlar kuni!",
				"body": ("%s - %s va yana %d ta bahs. Hoziroq o'yna!" % [home_display, away_display, other_count]) if has_others else ("%s - %s bugun! Hisobni taxmin qil." % [home_display, away_display])
			}
		"DEU":
			return {
				"title": "🔥 Großer Spieltag heute!",
				"body": ("%s vs %s und %d weitere Spiele. Jetzt spielen!" % [home_display, away_display, other_count]) if has_others else ("%s vs %s heute! Jetzt Ergebnis simulieren." % [home_display, away_display])
			}
		"FRA":
			return {
				"title": "🔥 Grosse journée de matchs !",
				"body": ("%s - %s et %d autres chocs. Joue maintenant !" % [home_display, away_display, other_count]) if has_others else ("%s - %s aujourd'hui ! Simule le score." % [home_display, away_display])
			}
		_:
			return {
				"title": "🔥 Bugün Dev Maçlar Var!",
				"body": ("%s - %s ve %d maç daha! Sahaya çık." % [home_display, away_display, other_count]) if has_others else ("%s - %s maçı bugün! Skoru tahmin et." % [home_display, away_display])
			}

func _fixture_team_display(team_dict: Dictionary) -> String:
	var code = str(team_dict.get("game_code", "")).strip_edges()
	if code != "" and TEAMS.has(code):
		return get_team_display_name(code)
	return str(team_dict.get("name", "")).strip_edges()

func _fixture_matches_favorite(team_dict: Dictionary, fav_team: String) -> bool:
	if fav_team == "":
		return false
	var code = str(team_dict.get("game_code", "")).strip_edges()
	if code != "" and is_team_match(code, fav_team):
		return true
	var nm = str(team_dict.get("name", "")).strip_edges()
	if nm != "" and is_team_match(nm, fav_team):
		return true
	return false

func build_matchday_notification_plan(fixtures: Array, now_unix: int = -1, tz_offset_sec_override: int = -999999) -> Array:
	var now_ts = now_unix if now_unix > 0 else int(Time.get_unix_time_from_system())
	var tz_off = tz_offset_sec_override if tz_offset_sec_override != -999999 else _get_local_tz_offset_sec()
	var horizon_end = now_ts + 14 * 86400
	var upcoming: Array = []
	for item in fixtures:
		if typeof(item) != TYPE_DICTIONARY:
			continue
		var kt = int(item.get("kickoff_ts", 0))
		if kt <= now_ts + 900 or kt > horizon_end:
			continue
		if str(item.get("status", "upcoming")) == "finished":
			continue
		upcoming.append(item)

	upcoming.sort_custom(func(a, b): return int(a.get("kickoff_ts", 0)) < int(b.get("kickoff_ts", 0)))
	var plan: Array = []
	var used_days: Dictionary = {}

	# Case 1: Favorite team is selected -> schedule ONLY on days when favorite team has a real fixture
	if favorite_team != "":
		var fav_disp_base = get_team_display_name(favorite_team)
		for fx in upcoming:
			var home_d = fx.get("home", {})
			var away_d = fx.get("away", {})
			if typeof(home_d) != TYPE_DICTIONARY or typeof(away_d) != TYPE_DICTIONARY:
				continue
			var is_home_fav = _fixture_matches_favorite(home_d, favorite_team)
			var is_away_fav = _fixture_matches_favorite(away_d, favorite_team)
			if not is_home_fav and not is_away_fav:
				continue
			var kt = int(fx.get("kickoff_ts", 0))
			var ymd = _unix_to_local_ymd(kt, tz_off)
			if used_days.has(ymd):
				continue
			var trig = _clamp_trigger_to_quiet_hours(kt - 7200, now_ts, tz_off)
			if trig <= 0:
				continue
			used_days[ymd] = true
			var opp_disp = _fixture_team_display(away_d) if is_home_fav else _fixture_team_display(home_d)
			var fav_disp = _fixture_team_display(home_d) if is_home_fav else _fixture_team_display(away_d)
			if fav_disp == "":
				fav_disp = fav_disp_base
			var copy = _format_fav_matchday_copy(fav_disp, opp_disp, current_lang)
			var hc = str(home_d.get("game_code", "")).strip_edges()
			var ac = str(away_d.get("game_code", "")).strip_edges()
			var dlink = ("bolgol://match?home=%s&away=%s" % [hc.uri_encode(), ac.uri_encode()]) if (hc != "" and ac != "") else "bolgol://open"
			plan.append({
				"id": 7100 + plan.size(),
				"trigger_unix": trig,
				"ymd": ymd,
				"title": copy["title"],
				"body": copy["body"],
				"deep_link": dlink,
				"kind": "favorite_match"
			})
			if plan.size() >= 4:
				break
		if plan.size() > 0:
			return plan

	# Case 2: No favorite team (or favorite team has no upcoming match) -> max 2 busiest matchdays per week
	var by_day: Dictionary = {}
	for fx in upcoming:
		var kt = int(fx.get("kickoff_ts", 0))
		var ymd = _unix_to_local_ymd(kt, tz_off)
		var week_idx = int(floor(float(max(0, kt - now_ts)) / float(7 * 86400)))
		if week_idx > 1:
			continue
		if not by_day.has(ymd):
			by_day[ymd] = {
				"ymd": ymd,
				"week_idx": week_idx,
				"day_ord": int(floor(float(kt + tz_off) / 86400.0)),
				"count": 0,
				"best_fx": fx,
				"best_score": -9999
			}
		var bucket = by_day[ymd]
		bucket["count"] = int(bucket["count"]) + 1
		var prio = int(fx.get("priority", 9))
		var playable_bonus = 50 if bool(fx.get("playable_in_game", false)) else 0
		var score = playable_bonus + (20 - prio * 2)
		if score > int(bucket["best_score"]):
			bucket["best_score"] = score
			bucket["best_fx"] = fx

	for w in [0, 1]:
		var candidates: Array = []
		for ymd in by_day.keys():
			var b = by_day[ymd]
			if int(b["week_idx"]) == w:
				candidates.append(b)
		candidates.sort_custom(func(a, b):
			if int(a["count"]) != int(b["count"]):
				return int(a["count"]) > int(b["count"])
			return int(a["best_score"]) > int(b["best_score"])
		)
		var picked_days: Array = []
		for cand in candidates:
			if picked_days.size() >= 2:
				break
			var too_close = false
			for pd in picked_days:
				if abs(int(cand["day_ord"]) - int(pd["day_ord"])) < 2:
					too_close = true
					break
			if too_close:
				continue
			picked_days.append(cand)
		if picked_days.size() < 2:
			for cand in candidates:
				if picked_days.size() >= 2:
					break
				if not picked_days.has(cand):
					picked_days.append(cand)
		picked_days.sort_custom(func(a, b): return int(a["day_ord"]) < int(b["day_ord"]))
		for b in picked_days:
			var fx = b["best_fx"]
			var home_d = fx.get("home", {})
			var away_d = fx.get("away", {})
			var kt = int(fx.get("kickoff_ts", 0))
			var trig = _clamp_trigger_to_quiet_hours(kt - 7200, now_ts, tz_off)
			if trig <= 0:
				continue
			var h_disp = _fixture_team_display(home_d)
			var a_disp = _fixture_team_display(away_d)
			var others = max(0, int(b["count"]) - 1)
			var copy = _format_busy_matchday_copy(h_disp, a_disp, others, current_lang)
			var hc = str(home_d.get("game_code", "")).strip_edges()
			var ac = str(away_d.get("game_code", "")).strip_edges()
			var dlink = ("bolgol://match?home=%s&away=%s" % [hc.uri_encode(), ac.uri_encode()]) if (hc != "" and ac != "") else "bolgol://open"
			plan.append({
				"id": 7200 + plan.size(),
				"trigger_unix": trig,
				"ymd": str(b["ymd"]),
				"title": copy["title"],
				"body": copy["body"],
				"deep_link": dlink,
				"kind": "busy_matchday"
			})
	return plan

func _apply_matchday_notification_plan(fixtures: Array) -> void:
	if not notifications_enabled or OS.get_name() != "Android" or is_automation_mode:
		return
	if not has_native_notification_permission():
		return
	var plan = build_matchday_notification_plan(fixtures)
	var sig = "%s|%s|%d" % [favorite_team, current_lang, plan.size()]
	for item in plan:
		sig += "|%s:%d" % [str(item.get("ymd", "")), int(item.get("trigger_unix", 0))]
	if sig == _notif_last_scheduled_signature:
		return
	var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
	if godot_app == null:
		return
	godot_app.cancelAllMatchNotifications()
	for item in plan:
		godot_app.scheduleMatchNotification(
			int(item["id"]),
			int(item["trigger_unix"]) * 1000,
			str(item["title"]),
			str(item["body"]),
			str(item["deep_link"]),
			str(item["kind"])
		)
	_notif_last_scheduled_signature = sig

func refresh_matchday_notifications(force_fetch: bool = false) -> void:
	if is_automation_mode or OS.get_name() != "Android":
		return
	if not notifications_enabled:
		cancel_all_matchday_notifications()
		return
	if not has_native_notification_permission():
		return
	var now_u = Time.get_unix_time_from_system()
	if _notif_fixtures_cache.is_empty():
		var cache_file = REMOTE_CACHE_DIR + "/fixtures_upcoming.json"
		if FileAccess.file_exists(cache_file):
			var f = FileAccess.open(cache_file, FileAccess.READ)
			if f:
				var parsed = JSON.parse_string(f.get_as_text())
				f.close()
				if typeof(parsed) == TYPE_DICTIONARY and parsed.get("fixtures") is Array:
					_notif_fixtures_cache = parsed["fixtures"]
	if not _notif_fixtures_cache.is_empty():
		_apply_matchday_notification_plan(_notif_fixtures_cache)
	if _notif_fixtures_fetch_in_flight:
		return
	if not force_fetch and _notif_fixtures_last_fetch_unix > 0.0 and (now_u - _notif_fixtures_last_fetch_unix) < NOTIF_FIXTURES_REFRESH_SEC:
		return
	_notif_fixtures_fetch_in_flight = true
	_notif_fixtures_last_fetch_unix = now_u
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(func(result: int, response_code: int, _headers: PackedStringArray, body: PackedByteArray):
		_notif_fixtures_fetch_in_flight = false
		if result == HTTPRequest.RESULT_SUCCESS and response_code == 200:
			var text = body.get_string_from_utf8()
			var parsed = JSON.parse_string(text)
			if typeof(parsed) == TYPE_DICTIONARY and parsed.get("fixtures") is Array:
				_notif_fixtures_cache = parsed["fixtures"]
				_ensure_remote_cache_subdir("")
				var cf = FileAccess.open(REMOTE_CACHE_DIR + "/fixtures_upcoming.json", FileAccess.WRITE)
				if cf:
					cf.store_string(text)
					cf.close()
				_apply_matchday_notification_plan(_notif_fixtures_cache)
		if is_instance_valid(http):
			http.queue_free()
	)
	var err = http.request(FIXTURES_API_URL, PackedStringArray([
		"Accept: application/json",
		"User-Agent: BolGolFutbol/" + CURRENT_GAME_VERSION
	]))
	if err != OK:
		_notif_fixtures_fetch_in_flight = false
		if is_instance_valid(http):
			http.queue_free()

const SAVE_SALT = "bol_gol_futbol_anti_cheat_salt_2026"
func generate_save_hash(data_str: String) -> String:
	return (data_str + SAVE_SALT).sha256_text()

func save_progression(sync_cloud: bool = true):
	var final_path = "user://progression.json"
	var file = FileAccess.open(final_path, FileAccess.WRITE)
	if file:
		var data = {
			"ad_credits": ad_credits,
			"last_rewarded_ad_time": last_rewarded_ad_time,
			"last_free_gift_time": last_free_gift_time,
			"lucky_wheel_last_spin_time": lucky_wheel_last_spin_time,
			"unlocked_ball_skins": unlocked_ball_skins,
			"equipped_ball_skin": equipped_ball_skin,
			"unlocked_hats": unlocked_hats,
			"equipped_hat": equipped_hat,
			"favorite_team": favorite_team,
			"player_name": player_name,
			"play_games_player_id": play_games_player_id,
			"login_method": login_method,
			"matches_played_since_prompt": matches_played_since_prompt,
			"lifetime_matches_played": lifetime_matches_played,
			"interstitial_return_counter": interstitial_return_counter,
			"is_premium": is_premium,
			"is_ad_free": is_ad_free,
			"is_ad_free_iap_owned": is_ad_free_iap_owned,
			"vibration_enabled": vibration_enabled,
			"home_team_name": home_team_name,
			"away_team_name": away_team_name,
			"home_selected": home_selected,
			"away_selected": away_selected,
			"custom_player_names": custom_player_names,
			"unlocked_achievements": unlocked_achievements,
			"favorite_team_goals_scored": favorite_team_goals_scored,
			"daily_date": daily_date,
			"daily_free_matches_used": daily_free_matches_used,
			"lucky_wheel_free_spins_used": lucky_wheel_free_spins_used,
			"lucky_wheel_ad_spins_used": lucky_wheel_ad_spins_used,
			"lucky_wheel_pending_ad_spins": lucky_wheel_pending_ad_spins,
			"daily_quests": daily_quests,
			"current_lang": current_lang,
			"master_vol": master_vol,
			"vol_settings": vol_settings,
			"current_theme": current_theme,
			"shake_enabled": true,
			"match_duration": match_duration,
			"last_tutorial_version": last_tutorial_version,
			"tutorial_completed": tutorial_completed,
			"prediction_streak": prediction_streak,
			"best_prediction_streak": best_prediction_streak,
			"total_predictions_won": total_predictions_won,
			"login_streak": login_streak,
			"last_login_reward_date": last_login_reward_date,
			"rating_completed": rating_completed,
			"rating_prompt_count": rating_prompt_count,
			"last_rating_prompt_date": last_rating_prompt_date,
			"rating_feedback_log": rating_feedback_log,
			"last_share_reward_time": last_share_reward_time,
			"last_synced_fav_goals": last_synced_fav_goals,
			"last_synced_fav_team": last_synced_fav_team,
			"last_auto_leaderboard_sync_ts": last_auto_leaderboard_sync_ts,
			"premium_price_formatted": premium_price_formatted,
			"premium_price_currency_code": premium_price_currency_code,
			"premium_price_amount_micros": premium_price_amount_micros,
			"premium_price_source_region": premium_price_source_region,
			"ad_free_price_formatted": ad_free_price_formatted,
			"ad_free_price_currency_code": ad_free_price_currency_code,
			"ad_free_price_amount_micros": ad_free_price_amount_micros,
			"ad_free_price_source_region": ad_free_price_source_region,
			"first_install_ping_sent": first_install_ping_sent,
			"analytics_enabled": analytics_enabled,
			"notifications_enabled": notifications_enabled,
			"notification_permission_asked": notification_permission_asked,
			"offline_matches_since_last_online": offline_matches_since_last_online
		}
		var json_str = JSON.stringify(data)
		var hash_val = generate_save_hash(json_str)
		var secure_data = {
			"payload": json_str,
			"signature": hash_val
		}
		file.store_string(JSON.stringify(secure_data))
		file.close()
	if sync_cloud:
		sync_cloud_save(false)

func load_progression(force: bool = false):
	if _progression_loaded and not force:
		return
	_progression_loaded = true
	if not FileAccess.file_exists("user://progression.json"):
		current_lang = detect_initial_language()
		check_daily_reset()
		return
	var file = FileAccess.open("user://progression.json", FileAccess.READ)
	if file:
		var raw = file.get_as_text()
		file.close()
		var parsed = JSON.parse_string(raw)
		if typeof(parsed) != TYPE_DICTIONARY:
			print("[Global] Corrupted progression.json detected.")
			DirAccess.copy_absolute("user://progression.json", "user://progression.json.corrupted")
			current_lang = detect_initial_language()
			check_daily_reset()
			return
		
		var data_to_load = parsed
		if parsed.has("signature") and parsed.has("payload"):
			var expected = generate_save_hash(parsed["payload"])
			if expected != parsed["signature"]:
				print("[Global] SECURITY ERROR: Savegame tampering detected! Resetting ad_credits.")
				var tmp = JSON.parse_string(parsed["payload"])
				if typeof(tmp) == TYPE_DICTIONARY:
					tmp["ad_credits"] = 0
					parsed["payload"] = JSON.stringify(tmp)
			data_to_load = JSON.parse_string(parsed["payload"])
		
		if data_to_load is Dictionary:
			if data_to_load.has("ad_credits"): ad_credits = int(data_to_load["ad_credits"])
			if data_to_load.has("last_rewarded_ad_time"): last_rewarded_ad_time = float(data_to_load["last_rewarded_ad_time"])
			if data_to_load.has("last_free_gift_time"): last_free_gift_time = float(data_to_load["last_free_gift_time"])
			if data_to_load.has("lucky_wheel_last_spin_time"): lucky_wheel_last_spin_time = float(data_to_load["lucky_wheel_last_spin_time"])
			if data_to_load.has("unlocked_ball_skins"): unlocked_ball_skins = data_to_load["unlocked_ball_skins"]
			if data_to_load.has("equipped_ball_skin"): equipped_ball_skin = data_to_load["equipped_ball_skin"]
			if data_to_load.has("unlocked_hats"): unlocked_hats = data_to_load["unlocked_hats"]
			if data_to_load.has("equipped_hat"): equipped_hat = data_to_load["equipped_hat"]
			if data_to_load.has("favorite_team"): favorite_team = data_to_load["favorite_team"]
			if data_to_load.has("player_name"): player_name = str(data_to_load["player_name"])
			if data_to_load.has("play_games_player_id"): play_games_player_id = str(data_to_load["play_games_player_id"])
			if data_to_load.has("login_method"): login_method = data_to_load["login_method"]
			if data_to_load.has("matches_played_since_prompt"): matches_played_since_prompt = int(data_to_load["matches_played_since_prompt"])
			if data_to_load.has("lifetime_matches_played"):
				lifetime_matches_played = int(data_to_load["lifetime_matches_played"])
			elif not match_history.is_empty():
				lifetime_matches_played = match_history.size()
			if data_to_load.has("interstitial_return_counter"): interstitial_return_counter = int(data_to_load["interstitial_return_counter"])
			if data_to_load.has("is_premium"): is_premium = bool(data_to_load["is_premium"])
			if data_to_load.has("is_ad_free"): is_ad_free = bool(data_to_load["is_ad_free"])
			if data_to_load.has("is_ad_free_iap_owned"): is_ad_free_iap_owned = bool(data_to_load["is_ad_free_iap_owned"])
			if data_to_load.has("vibration_enabled"): vibration_enabled = bool(data_to_load["vibration_enabled"])
			if data_to_load.has("analytics_enabled"): analytics_enabled = bool(data_to_load["analytics_enabled"])
			if data_to_load.has("notifications_enabled"): notifications_enabled = bool(data_to_load["notifications_enabled"])
			if data_to_load.has("notification_permission_asked"): notification_permission_asked = bool(data_to_load["notification_permission_asked"])
			if data_to_load.has("offline_matches_since_last_online"): offline_matches_since_last_online = max(0, int(data_to_load["offline_matches_since_last_online"]))
			if data_to_load.has("home_team_name"): home_team_name = data_to_load["home_team_name"]
			if data_to_load.has("away_team_name"): away_team_name = data_to_load["away_team_name"]
			if data_to_load.has("home_selected"): home_selected = bool(data_to_load["home_selected"])
			if data_to_load.has("away_selected"): away_selected = bool(data_to_load["away_selected"])
			if data_to_load.has("custom_player_names"): custom_player_names = data_to_load["custom_player_names"]
			if data_to_load.has("unlocked_achievements"): unlocked_achievements = data_to_load["unlocked_achievements"]
			if data_to_load.has("favorite_team_goals_scored"): favorite_team_goals_scored = int(data_to_load["favorite_team_goals_scored"])
			if data_to_load.has("daily_date"): daily_date = data_to_load["daily_date"]
			if data_to_load.has("daily_free_matches_used"): daily_free_matches_used = int(data_to_load["daily_free_matches_used"])
			if data_to_load.has("lucky_wheel_free_spins_used"): lucky_wheel_free_spins_used = int(data_to_load["lucky_wheel_free_spins_used"])
			if data_to_load.has("lucky_wheel_ad_spins_used"): lucky_wheel_ad_spins_used = int(data_to_load["lucky_wheel_ad_spins_used"])
			if data_to_load.has("lucky_wheel_pending_ad_spins"): lucky_wheel_pending_ad_spins = int(data_to_load["lucky_wheel_pending_ad_spins"])
			if data_to_load.has("daily_quests"): daily_quests = data_to_load["daily_quests"]
			if data_to_load.has("current_lang") and LANG.has(str(data_to_load["current_lang"])):
				current_lang = str(data_to_load["current_lang"])
			else:
				current_lang = detect_initial_language()
			if data_to_load.has("master_vol"): master_vol = float(data_to_load["master_vol"])
			if data_to_load.has("vol_settings"):
				vol_settings = data_to_load["vol_settings"]
				if not vol_settings.has("sfx"): vol_settings["sfx"] = 0.75
				if not vol_settings.has("menu_music"): vol_settings["menu_music"] = 0.20
				if not vol_settings.has("stadium"): vol_settings["stadium"] = 0.55
				if not vol_settings.has("music"): vol_settings["music"] = 0.85
			if data_to_load.has("current_theme"): current_theme = data_to_load["current_theme"]
			shake_enabled = true
			if data_to_load.has("match_duration"): match_duration = int(data_to_load["match_duration"])
			if data_to_load.has("last_tutorial_version"): last_tutorial_version = str(data_to_load["last_tutorial_version"])
			if data_to_load.has("tutorial_completed"):
				tutorial_completed = bool(data_to_load["tutorial_completed"])
			if not tutorial_completed and (last_tutorial_version != "" or lifetime_matches_played > 0):
				tutorial_completed = true
			if data_to_load.has("last_share_reward_time"): last_share_reward_time = float(data_to_load["last_share_reward_time"])
			if data_to_load.has("prediction_streak"): prediction_streak = int(data_to_load["prediction_streak"])
			if data_to_load.has("best_prediction_streak"): best_prediction_streak = int(data_to_load["best_prediction_streak"])
			if data_to_load.has("total_predictions_won"): total_predictions_won = int(data_to_load["total_predictions_won"])
			if data_to_load.has("login_streak"): login_streak = int(data_to_load["login_streak"])
			if data_to_load.has("last_login_reward_date"): last_login_reward_date = str(data_to_load["last_login_reward_date"])
			if data_to_load.has("rating_completed"): rating_completed = bool(data_to_load["rating_completed"])
			if data_to_load.has("rating_prompt_count"): rating_prompt_count = int(data_to_load["rating_prompt_count"])
			if data_to_load.has("last_rating_prompt_date"): last_rating_prompt_date = str(data_to_load["last_rating_prompt_date"])
			if data_to_load.has("rating_feedback_log") and typeof(data_to_load["rating_feedback_log"]) == TYPE_ARRAY: rating_feedback_log = data_to_load["rating_feedback_log"]
			if data_to_load.has("last_synced_fav_goals"): last_synced_fav_goals = int(data_to_load["last_synced_fav_goals"])
			if data_to_load.has("last_synced_fav_team"): last_synced_fav_team = str(data_to_load["last_synced_fav_team"])
			if data_to_load.has("last_auto_leaderboard_sync_ts"): last_auto_leaderboard_sync_ts = float(data_to_load["last_auto_leaderboard_sync_ts"])
			if data_to_load.has("first_install_ping_sent"): first_install_ping_sent = bool(data_to_load["first_install_ping_sent"])
			var saved_price_region = str(data_to_load.get("premium_price_source_region", "")).strip_edges().to_upper()
			var saved_cc = str(data_to_load.get("premium_price_currency_code", "")).strip_edges().to_upper()
			var expected_cc = str(get_region_fallback_price_info(saved_price_region).get("currency", "")).to_upper()
			# Only trust cached Play Billing prices on Android devices where GodotGooglePlayBilling exists
			# and the cached currency aligns with the saved region (rejects any stale PC/test values).
			if Engine.has_singleton("GodotGooglePlayBilling") and saved_price_region != "" and saved_price_region == get_player_region_code() and (expected_cc == "" or saved_cc == expected_cc):
				premium_price_formatted = str(data_to_load.get("premium_price_formatted", ""))
				premium_price_currency_code = saved_cc
				premium_price_amount_micros = int(data_to_load.get("premium_price_amount_micros", 0))
				premium_price_source_region = saved_price_region
			var saved_af_region = str(data_to_load.get("ad_free_price_source_region", "")).strip_edges().to_upper()
			var saved_af_cc = str(data_to_load.get("ad_free_price_currency_code", "")).strip_edges().to_upper()
			var expected_af_cc = str(get_ad_free_region_fallback_price_info(saved_af_region).get("currency", "")).to_upper()
			if Engine.has_singleton("GodotGooglePlayBilling") and saved_af_region != "" and saved_af_region == get_player_region_code() and (expected_af_cc == "" or saved_af_cc == expected_af_cc):
				ad_free_price_formatted = str(data_to_load.get("ad_free_price_formatted", ""))
				ad_free_price_currency_code = saved_af_cc
				ad_free_price_amount_micros = int(data_to_load.get("ad_free_price_amount_micros", 0))
				ad_free_price_source_region = saved_af_region
		check_daily_reset()
		_sync_daily_quests_from_pool()


func check_daily_reset():
	var today = Time.get_date_string_from_system()
	if daily_date != today:
		daily_date = today
		daily_free_matches_used = 0
		lucky_wheel_free_spins_used = 0
		lucky_wheel_ad_spins_used = 0
		lucky_wheel_pending_ad_spins = 0
		lucky_wheel_last_spin_time = 0.0
		generate_daily_quests()
		save_progression()
	elif daily_quests.is_empty():
		generate_daily_quests()
		save_progression()

func _sync_daily_quests_from_pool():
	if daily_quests.is_empty():
		return
	var templates_by_id = {}
	for diff_key in QUEST_POOL:
		for tpl in QUEST_POOL[diff_key]:
			templates_by_id[tpl["id"]] = tpl
	var fav = favorite_team if favorite_team != "" else (home_team_name if home_team_name != "" else "GALATA FK")
	var captain = get_active_custom_player_name()
	var changed = false
	for q in daily_quests:
		var q_id = q.get("id", "")
		if templates_by_id.has(q_id):
			var tpl = templates_by_id[q_id]
			var new_reward = int(tpl.get("reward", 40))
			if not q.get("claimed", false) and int(q.get("reward", 0)) != new_reward:
				q["reward"] = new_reward
				changed = true
			var desc_dict = tpl.get("desc", {})
			var formatted_desc = {}
			for lang_key in desc_dict:
				var s = String(desc_dict[lang_key])
				s = s.replace("{fav}", get_team_display_name(fav, lang_key))
				s = s.replace("{captain}", captain)
				s = s.replace("{target}", str(q.get("target", 1)))
				formatted_desc[lang_key] = s
			if q.get("desc", {}) != formatted_desc:
				q["desc"] = formatted_desc
				changed = true
	if changed:
		save_progression()

func has_custom_captain_configured() -> bool:
	var team = favorite_team if favorite_team != "" else home_team_name
	if team != "" and custom_player_names.has(team):
		var p_data = custom_player_names[team]
		if typeof(p_data) == TYPE_DICTIONARY:
			for key in p_data:
				var p_str = String(p_data[key]).strip_edges()
				if p_str != "" and p_str != "Kaptan":
					return true
		elif p_data is Array and p_data.size() > 0:
			for p in p_data:
				var p_str = String(p).strip_edges()
				if p_str != "" and p_str != "Kaptan":
					return true
	return false

func get_active_custom_player_name() -> String:
	var team = favorite_team if favorite_team != "" else home_team_name
	if custom_player_names.has(team):
		var p_data = custom_player_names[team]
		if typeof(p_data) == TYPE_DICTIONARY:
			for key in p_data:
				var p_str = String(p_data[key]).strip_edges()
				if p_str != "":
					return p_str
		elif p_data is Array and p_data.size() > 0:
			for p in p_data:
				var p_str = String(p).strip_edges()
				if p_str != "":
					return p_str
	return "Kaptan"

const QUEST_POOL = {
	"easy": [
		{
			"id": "easy_play_1",
			"type": "play_matches",
			"target": 1,
			"reward": 35,
			"desc": {
				"TR": "1 maç oyna",
				"ENG": "Play 1 match",
				"ESP": "Juega 1 partido",
				"POR": "Joga 1 partida",
				"ITA": "Gioca 1 partita",
				"RUS": "Сыграй 1 матч",
				"UZB": "1 ta o'yin o'yna",
				"DEU": "Spiele 1 Spiel",
				"FRA": "Joue 1 match"
			}
		},
		{
			"id": "easy_play_2",
			"type": "play_matches",
			"target": 2,
			"reward": 40,
			"desc": {
				"TR": "2 maç oyna",
				"ENG": "Play 2 matches",
				"ESP": "Juega 2 partidos",
				"POR": "Joga 2 partidas",
				"ITA": "Gioca 2 partite",
				"RUS": "Сыграй 2 матча",
				"UZB": "2 ta o'yin o'yna",
				"DEU": "Spiele 2 Spiele",
				"FRA": "Joue 2 matchs"
			}
		},
		{
			"id": "easy_wheel_spin",
			"type": "wheel_spin",
			"target": 1,
			"reward": 35,
			"desc": {
				"TR": "Şans çarkını 1 kez çevir",
				"ENG": "Spin the lucky wheel 1 time",
				"ESP": "Gira la ruleta de la suerte 1 vez",
				"POR": "Gira a roleta da sorte 1 vez",
				"ITA": "Gira la ruota della fortuna 1 volta",
				"RUS": "Крути колесо удачи 1 раз",
				"UZB": "Omad charxini 1 marta aylantir",
				"DEU": "Drehe das Glücksrad 1 Mal",
				"FRA": "Tourne la roue de la chance 1 fois"
			}
		},
		{
			"id": "easy_fav_goal",
			"type": "fav_goals",
			"target": 1,
			"reward": 40,
			"desc": {
				"TR": "{fav} ile 1 gol at",
				"ENG": "Score 1 goal with {fav}",
				"ESP": "Marca 1 gol con {fav}",
				"POR": "Marca 1 golo com {fav}",
				"ITA": "Segna 1 gol con {fav}",
				"RUS": "Забей 1 гол за {fav}",
				"UZB": "{fav} bilan 1 ta gol ur",
				"DEU": "Erziele 1 Tor mit {fav}",
				"FRA": "Marque 1 but avec {fav}"
			}
		},
		{
			"id": "easy_captain_goal",
			"type": "captain_goals",
			"target": 1,
			"reward": 40,
			"desc": {
				"TR": "Kaptan oyuncun ({captain}) ile 1 gol at",
				"ENG": "Score 1 goal with your captain ({captain})",
				"ESP": "Marca 1 gol con tu capitán ({captain})",
				"POR": "Marca 1 golo com o teu capitão ({captain})",
				"ITA": "Segna 1 gol con il tuo capitano ({captain})",
				"RUS": "Забей 1 гол капитаном ({captain})",
				"UZB": "Sardoring ({captain}) bilan 1 ta gol ur",
				"DEU": "Erziele 1 Tor mit deinem Kapitän ({captain})",
				"FRA": "Marque 1 but avec ton capitaine ({captain})"
			}
		},
		{
			"id": "easy_win_1",
			"type": "win_match",
			"target": 1,
			"reward": 45,
			"desc": {
				"TR": "1 maç kazan",
				"ENG": "Win 1 match",
				"ESP": "Gana 1 partido",
				"POR": "Vence 1 partida",
				"ITA": "Vinci 1 partita",
				"RUS": "Выиграй 1 матч",
				"UZB": "1 ta o'yinda g'alaba qozon",
				"DEU": "Gewinne 1 Spiel",
				"FRA": "Gagne 1 match"
			}
		},
		{
			"id": "easy_score_2",
			"type": "total_goals",
			"target": 2,
			"reward": 40,
			"desc": {
				"TR": "Toplam 2 gol at",
				"ENG": "Score 2 total goals",
				"ESP": "Marca 2 goles en total",
				"POR": "Marca 2 golos no total",
				"ITA": "Segna 2 gol in totale",
				"RUS": "Забей всего 2 гола",
				"UZB": "Jami 2 ta gol ur",
				"DEU": "Erziele insgesamt 2 Tore",
				"FRA": "Marque 2 buts au total"
			}
		}
	],
	"medium": [
		{
			"id": "med_fav_win",
			"type": "fav_win",
			"target": 1,
			"reward": 60,
			"desc": {
				"TR": "{fav} ile 1 maç kazan",
				"ENG": "Win 1 match with {fav}",
				"ESP": "Gana 1 partido con {fav}",
				"POR": "Vence 1 partida com {fav}",
				"ITA": "Vinci 1 partita con {fav}",
				"RUS": "Выиграй 1 матч за {fav}",
				"UZB": "{fav} bilan 1 ta o'yinda g'alaba qozon",
				"DEU": "Gewinne 1 Spiel mit {fav}",
				"FRA": "Gagne 1 match avec {fav}"
			}
		},
		{
			"id": "med_captain_goals_2",
			"type": "captain_goals",
			"target": 2,
			"reward": 60,
			"desc": {
				"TR": "Kaptan oyuncun ({captain}) ile 2 gol at",
				"ENG": "Score 2 goals with your captain ({captain})",
				"ESP": "Marca 2 goles con tu capitán ({captain})",
				"POR": "Marca 2 golos com o teu capitão ({captain})",
				"ITA": "Segna 2 gol con il tuo capitano ({captain})",
				"RUS": "Забей 2 гола капитаном ({captain})",
				"UZB": "Sardoring ({captain}) bilan 2 ta gol ur",
				"DEU": "Erziele 2 Tore mit deinem Kapitän ({captain})",
				"FRA": "Marque 2 buts avec ton capitaine ({captain})"
			}
		},
		{
			"id": "med_win_margin_2",
			"type": "win_margin",
			"target": 2,
			"reward": 60,
			"desc": {
				"TR": "En az 2 farkla maç kazan",
				"ENG": "Win a match by at least 2 goals margin",
				"ESP": "Gana un partido por al menos 2 goles de diferencia",
				"POR": "Vence uma partida por pelo menos 2 golos de diferença",
				"ITA": "Vinci una partita con almeno 2 gol di scarto",
				"RUS": "Выиграй матч с разницей минимум в 2 гола",
				"UZB": "Kamida 2 gol farqi bilan g'alaba qozon",
				"DEU": "Gewinne ein Spiel mit mindestens 2 Toren Vorsprung",
				"FRA": "Gagne un match avec au moins 2 buts d'écart"
			}
		},
		{
			"id": "med_goals_in_match_3",
			"type": "goals_in_match",
			"target": 3,
			"reward": 50,
			"desc": {
				"TR": "Bir maçta 3 veya daha fazla gol at",
				"ENG": "Score 3 or more goals in a single match",
				"ESP": "Marca 3 o más goles en un solo partido",
				"POR": "Marca 3 ou mais golos numa única partida",
				"ITA": "Segna 3 o più gol in una singola partita",
				"RUS": "Забей 3 и более голов за один матч",
				"UZB": "Bitta o'yinda 3 yoki undan ko'p gol ur",
				"DEU": "Erziele 3 oder mehr Tore in einem Spiel",
				"FRA": "Marque 3 buts ou plus en un seul match"
			}
		},
		{
			"id": "med_fav_goals_3",
			"type": "fav_goals",
			"target": 3,
			"reward": 60,
			"desc": {
				"TR": "{fav} ile toplam 3 gol at",
				"ENG": "Score 3 total goals with {fav}",
				"ESP": "Marca 3 goles en total con {fav}",
				"POR": "Marca 3 golos no total com {fav}",
				"ITA": "Segna 3 gol in totale con {fav}",
				"RUS": "Забей всего 3 гола за {fav}",
				"UZB": "{fav} bilan jami 3 ta gol ur",
				"DEU": "Erziele insgesamt 3 Tore mit {fav}",
				"FRA": "Marque 3 buts au total avec {fav}"
			}
		},
		{
			"id": "med_clean_sheet",
			"type": "clean_sheet",
			"target": 1,
			"reward": 65,
			"desc": {
				"TR": "Gol yemeden maç kazan (Kalesini Koru)",
				"ENG": "Win a match without conceding (Clean Sheet)",
				"ESP": "Gana un partido sin recibir goles (Valla Invicta)",
				"POR": "Vence uma partida sem sofrer golos (Sem Sofrer Golos)",
				"ITA": "Vinci una partita senza subire gol (Porta Inviolata)",
				"RUS": "Выиграй матч всухую (без пропущенных голов)",
				"UZB": "Gol o'tkazmasdan o'yinda g'alaba qozon",
				"DEU": "Gewinne ein Spiel ohne Gegentor (Zu Null)",
				"FRA": "Gagne un match sans encaisser de but"
			}
		},
		{
			"id": "med_win_2",
			"type": "win_match",
			"target": 2,
			"reward": 65,
			"desc": {
				"TR": "2 maç kazan",
				"ENG": "Win 2 matches",
				"ESP": "Gana 2 partidos",
				"POR": "Vence 2 partidas",
				"ITA": "Vinci 2 partite",
				"RUS": "Выиграй 2 матча",
				"UZB": "2 ta o'yinda g'alaba qozon",
				"DEU": "Gewinne 2 Spiele",
				"FRA": "Gagne 2 matchs"
			}
		}
	],
	"hard": [
		{
			"id": "hard_comeback_win",
			"type": "comeback_win",
			"target": 1,
			"reward": 85,
			"desc": {
				"TR": "Favori takımınla geriye düştüğün maçı çevir ve kazan (Geri Dönüş)",
				"ENG": "Win a match with your favorite team after trailing behind (Comeback)",
				"ESP": "Remonta y gana un partido con tu equipo favorito tras ir perdiendo",
				"POR": "Vira o jogo e vence com a tua equipa favorita após estar a perder",
				"ITA": "Rimonta e vinci una partita con la tua squadra preferita dopo essere andato sotto",
				"RUS": "Одержи волевую победу за любимую команду (Камбэк)",
				"UZB": "Sevimli jamoang bilan ortda qolgan o'yinni yut (Kambek)",
				"DEU": "Gewinne nach Rückstand mit deinem Lieblingsteam (Comeback)",
				"FRA": "Remporte un match après avoir été mené avec ton équipe favorite"
			}
		},
		{
			"id": "hard_goals_in_match_4",
			"type": "goals_in_match",
			"target": 4,
			"reward": 75,
			"desc": {
				"TR": "Bir maçta 4 veya daha fazla gol at",
				"ENG": "Score 4 or more goals in a single match",
				"ESP": "Marca 4 o más goles en un solo partido",
				"POR": "Marca 4 ou mais golos numa única partida",
				"ITA": "Segna 4 o più gol in una singola partita",
				"RUS": "Забей 4 и более голов за один матч",
				"UZB": "Bitta o'yinda 4 yoki undan ko'p gol ur",
				"DEU": "Erziele 4 oder mehr Tore in einem Spiel",
				"FRA": "Marque 4 buts ou plus en un seul match"
			}
		},
		{
			"id": "hard_goals_in_match_5",
			"type": "goals_in_match",
			"target": 5,
			"reward": 95,
			"desc": {
				"TR": "Bir maçta 5 veya daha fazla gol at (Gol Yağmuru)",
				"ENG": "Score 5 or more goals in a single match (Goal Rain)",
				"ESP": "Marca 5 o más goles en un solo partido (Lluvia de Goles)",
				"POR": "Marca 5 ou mais golos numa única partida (Chuva de Golos)",
				"ITA": "Segna 5 o più gol in una singola partita (Pioggia di Gol)",
				"RUS": "Забей 5 и более голов за один матч (Град голов)",
				"UZB": "Bitta o'yinda 5 yoki undan ko'p gol ur (Gol yomg'iri)",
				"DEU": "Erziele 5 oder mehr Tore in einem Spiel (Torregen)",
				"FRA": "Marque 5 buts ou plus en un seul match (Pluie de buts)"
			}
		},
		{
			"id": "hard_captain_hat_trick",
			"type": "captain_goals",
			"target": 3,
			"reward": 90,
			"desc": {
				"TR": "Kaptan oyuncun ({captain}) ile 3 gol at (Hat-Trick)",
				"ENG": "Score a hat-trick (3 goals) with your captain ({captain})",
				"ESP": "Marca un hat-trick (3 goles) con tu capitán ({captain})",
				"POR": "Marca um hat-trick (3 golos) com o teu capitão ({captain})",
				"ITA": "Segna una tripletta (3 gol) con il tuo capitano ({captain})",
				"RUS": "Оформи хет-трик (3 гола) капитаном ({captain})",
				"UZB": "Sardoring ({captain}) bilan xet-trik (3 gol) qil",
				"DEU": "Erziele einen Hattrick (3 Tore) mit deinem Kapitän ({captain})",
				"FRA": "Réalise un triplé (3 buts) avec ton capitaine ({captain})"
			}
		},
		{
			"id": "hard_win_margin_3",
			"type": "win_margin",
			"target": 3,
			"reward": 90,
			"desc": {
				"TR": "En az 3 farkla maç kazan (Ezici Galibiyet)",
				"ENG": "Win a match by at least 3 goals margin (Dominant Win)",
				"ESP": "Gana un partido por al menos 3 goles de diferencia",
				"POR": "Vence uma partida por pelo menos 3 golos de diferença",
				"ITA": "Vinci una partita con almeno 3 gol di scarto",
				"RUS": "Выиграй матч с разницей минимум в 3 гола",
				"UZB": "Kamida 3 gol farqi bilan g'alaba qozon",
				"DEU": "Gewinne ein Spiel mit mindestens 3 Toren Vorsprung",
				"FRA": "Gagne un match avec au moins 3 buts d'écart"
			}
		},
		{
			"id": "hard_clean_sheet_margin_2",
			"type": "clean_sheet_margin",
			"target": 2,
			"reward": 85,
			"desc": {
				"TR": "Gol yemeden en az 2 farkla maç kazan",
				"ENG": "Win by at least 2 goals with a clean sheet",
				"ESP": "Gana por al menos 2 goles y con la valla invicta",
				"POR": "Vence por pelo menos 2 golos sem sofrer golos",
				"ITA": "Vinci con almeno 2 gol di scarto senza subire gol",
				"RUS": "Выиграй всухую с разницей минимум в 2 гола",
				"UZB": "Gol o'tkazmasdan kamida 2 gol farqi bilan yut",
				"DEU": "Gewinne zu Null mit mindestens 2 Toren Vorsprung",
				"FRA": "Gagne sans encaisser de but avec au moins 2 buts d'écart"
			}
		},
		{
			"id": "hard_fav_win_2",
			"type": "fav_win",
			"target": 2,
			"reward": 95,
			"desc": {
				"TR": "{fav} ile 2 maç kazan",
				"ENG": "Win 2 matches with {fav}",
				"ESP": "Gana 2 partidos con {fav}",
				"POR": "Vence 2 partidas com {fav}",
				"ITA": "Vinci 2 partite con {fav}",
				"RUS": "Выиграй 2 матча за {fav}",
				"UZB": "{fav} bilan 2 ta o'yinda g'alaba qozon",
				"DEU": "Gewinne 2 Spiele mit {fav}",
				"FRA": "Gagne 2 matchs avec {fav}"
			}
		}
	]
}

func generate_daily_quests():
	var has_fav = (favorite_team != "")
	var fav = favorite_team if has_fav else (home_team_name if home_team_name != "" else "GALATA FK")
	var has_cap = has_custom_captain_configured()
	var captain = get_active_custom_player_name()

	var filter_pool = func(pool_list: Array) -> Array:
		var valid_items = []
		for item in pool_list:
			var qtype = item.get("type", "")
			# If user hasn't set a favorite team, don't generate favorite team quests
			if (qtype == "fav_win" or qtype == "fav_goals" or qtype == "comeback_win") and not has_fav:
				continue
			# If user hasn't created a custom captain, don't generate captain quests
			if (qtype == "captain_goals" or qtype == "player_goals") and not has_cap:
				continue
			valid_items.append(item)
		if valid_items.is_empty():
			return pool_list
		return valid_items

	var easy_pool = filter_pool.call(QUEST_POOL.get("easy", []))
	var med_pool = filter_pool.call(QUEST_POOL.get("medium", []))
	var hard_pool = filter_pool.call(QUEST_POOL.get("hard", []))

	var selected_easy = easy_pool[randi() % easy_pool.size()] if easy_pool.size() > 0 else {}
	var selected_med = med_pool[randi() % med_pool.size()] if med_pool.size() > 0 else {}
	var selected_hard = hard_pool[randi() % hard_pool.size()] if hard_pool.size() > 0 else {}

	daily_quests = []

	for raw_template in [selected_easy, selected_med, selected_hard]:
		if raw_template.is_empty():
			continue
		var q = raw_template.duplicate(true)
		q["progress"] = 0
		q["claimed"] = false

		# Format dynamic placeholders in all languages
		var formatted_desc = {}
		var desc_dict = q.get("desc", {})
		for lang_key in desc_dict:
			var s = String(desc_dict[lang_key])
			s = s.replace("{fav}", get_team_display_name(fav, lang_key))
			s = s.replace("{captain}", captain)
			s = s.replace("{target}", str(q.get("target", 1)))
			formatted_desc[lang_key] = s
		q["desc"] = formatted_desc
		daily_quests.append(q)

func is_team_match(t1: String, t2: String) -> bool:
	if t1 == "" or t2 == "": return false
	if t1 == t2: return true
	var s1_clean = t1.strip_edges().to_lower()
	var s2_clean = t2.strip_edges().to_lower()
	if s1_clean == s2_clean: return true
	var short1 = TEAMS.get(t1, {}).get("short", "").to_lower()
	var short2 = TEAMS.get(t2, {}).get("short", "").to_lower()
	if short1 != "" and short2 != "" and short1 == short2: return true
	if short1 != "" and short1 == s2_clean: return true
	if short2 != "" and short2 == s1_clean: return true
	return false

func recalculate_favorite_team_goals() -> int:
	if favorite_team == "":
		favorite_team_goals_scored = 0
		return 0
	var total = 0
	for m in match_history:
		var m_home = m.get("home", "")
		var m_away = m.get("away", "")
		var m_h_score = int(m.get("home_score", m.get("score_h", 0)))
		var m_a_score = int(m.get("away_score", m.get("score_a", 0)))
		if is_team_match(m_home, favorite_team):
			total += m_h_score
		elif is_team_match(m_away, favorite_team):
			total += m_a_score
	favorite_team_goals_scored = total
	return total

func record_match_result(home: String, away: String, home_score: int, away_score: int, match_data: Dictionary = {}):
	check_daily_reset()
	var fav = favorite_team
	
	var is_fav_home = is_team_match(home, fav) if fav != "" else false
	var is_fav_away = is_team_match(away, fav) if fav != "" else false
	var fav_played = (is_fav_home or is_fav_away)
	
	var fav_score = 0
	var opp_score = 0
	var fav_won = false
	var is_player_home = true
	
	if is_fav_away and not is_fav_home:
		fav_score = away_score
		opp_score = home_score
		fav_won = (away_score > home_score)
		is_player_home = false
	elif is_fav_home:
		fav_score = home_score
		opp_score = away_score
		fav_won = (home_score > away_score)
		is_player_home = true
	else:
		fav_score = 0
		opp_score = away_score
		fav_won = false
		is_player_home = true
	
	var player_score = fav_score if fav_played else home_score
	var player_opp = opp_score if fav_played else away_score
	var player_won = fav_won if fav_played else (home_score > away_score)
	var goal_margin = player_score - player_opp
	var clean_sheet = (player_won and player_opp == 0)
	
	# Determine Comeback status
	var is_comeback = false
	if match_data.has("is_comeback"):
		is_comeback = bool(match_data["is_comeback"])
	elif match_data.has("team1_trailed") or match_data.has("team2_trailed"):
		var trailed = match_data.get("team1_trailed", false) if is_player_home else match_data.get("team2_trailed", false)
		is_comeback = player_won and bool(trailed)
	
	var has_fav_configured = (fav != "" and fav != "GALATA FK")
	var has_captain_configured = has_custom_captain_configured()

	# Captain goals scored: only valid if a custom captain is configured and team scored
	var captain_goals_scored = 0
	if has_captain_configured:
		captain_goals_scored = int(match_data.get("captain_goals", player_score))
	
	# Update Leaderboard goals
	if fav_played and fav_score > 0 and has_fav_configured:
		favorite_team_goals_scored += fav_score
	
	# Update Daily Quests
	for q in daily_quests:
		if q.get("claimed", false):
			continue
		var q_type = q.get("type", "")
		var cur_p = int(q.get("progress", 0))
		var tgt = int(q.get("target", 1))
		
		match q_type:
			"play_matches":
				q["progress"] = min(tgt, cur_p + 1)
			"win_match":
				if player_won:
					q["progress"] = min(tgt, cur_p + 1)
			"fav_win":
				if fav_played and fav_won and has_fav_configured:
					q["progress"] = min(tgt, cur_p + 1)
			"fav_goals":
				if fav_played and fav_score > 0 and has_fav_configured:
					q["progress"] = min(tgt, cur_p + fav_score)
			"total_goals":
				if player_score > 0:
					q["progress"] = min(tgt, cur_p + player_score)
			"captain_goals", "player_goals":
				if captain_goals_scored > 0 and has_captain_configured:
					q["progress"] = min(tgt, cur_p + captain_goals_scored)
			"clean_sheet":
				if clean_sheet:
					q["progress"] = min(tgt, cur_p + 1)
			"comeback_win":
				if is_comeback and (not has_fav_configured or fav_played):
					q["progress"] = min(tgt, cur_p + 1)
			"goals_in_match":
				if player_score >= tgt:
					q["progress"] = tgt
				else:
					q["progress"] = max(cur_p, player_score)
			"win_margin":
				if player_won and goal_margin >= tgt:
					q["progress"] = tgt
				elif player_won:
					q["progress"] = max(cur_p, goal_margin)
			"clean_sheet_margin":
				if clean_sheet and goal_margin >= tgt:
					q["progress"] = tgt
				elif clean_sheet:
					q["progress"] = max(cur_p, goal_margin)
					
	save_progression()
	save_stats()

func record_quest_wheel_spin():
	for q in daily_quests:
		if q.get("claimed", false):
			continue
		if q.get("type", "") == "wheel_spin":
			var tgt = int(q.get("target", 1))
			q["progress"] = min(tgt, int(q.get("progress", 0)) + 1)
	save_progression()

func claim_quest_reward(quest_id: String) -> int:
	for q in daily_quests:
		if q["id"] == quest_id and not q.get("claimed", false) and int(q.get("progress", 0)) >= int(q.get("target", 1)):
			q["claimed"] = true
			var r = int(q.get("reward", 40))
			ad_credits += r
			save_progression()
			return r
	return 0

const WHEEL_SEGMENTS = [
	{"coins": 10,  "weight": 150, "color": Color8(20, 35, 55)},   # Deep Navy
	{"coins": 20,  "weight": 200, "color": Color8(30, 55, 85)},   # Dark Blue
	{"coins": 30,  "weight": 175, "color": Color8(45, 110, 140)}, # Cyan-ish
	{"coins": 50,  "weight": 200, "color": Color8(34, 160, 75)},  # Solid Green
	{"coins": 100, "weight": 150, "color": Color8(50, 225, 110)}, # Neon Green
	{"coins": 200, "weight": 50,  "color": Color8(255, 145, 0)},  # Neon Orange
	{"coins": 300, "weight": 50,  "color": Color8(255, 65, 80)},  # Neon Red
	{"coins": 500, "weight": 25,  "color": Color8(255, 215, 0)}   # Gold Jackpot
]

func spin_lucky_wheel() -> Dictionary:
	var total_weight = 0
	for seg in WHEEL_SEGMENTS:
		total_weight += int(seg["weight"])
	
	var roll = randi_range(1, total_weight)
	var cumulative = 0
	var chosen_idx = 0
	for i in range(WHEEL_SEGMENTS.size()):
		cumulative += int(WHEEL_SEGMENTS[i]["weight"])
		if roll <= cumulative:
			chosen_idx = i
			break
	
	var result = WHEEL_SEGMENTS[chosen_idx].duplicate()
	result["index"] = chosen_idx
	
	# Reward coins
	ad_credits += int(result["coins"])
	record_quest_wheel_spin()
	save_progression()
	return result

# ======================================================
# PROCEDURAL BALL SKIN RENDERER (ALL 5 SKINS)
# ======================================================
static func draw_ball_skin(canvas: CanvasItem, center: Vector2, radius: float, skin_id: String, time_sec: float = -1.0) -> void:
	if skin_id == "default" or skin_id == "":
		var scale = radius / 47.0
		canvas.draw_arc(center, radius - 1.5 * scale, 0, TAU, 64, Color.WHITE, 1.2 * scale, true)
		canvas.draw_arc(center, radius, 0, TAU, 64, Color.WHITE, 0.8 * scale, true)
		return

	var time = time_sec if time_sec >= 0.0 else (Time.get_ticks_msec() / 1000.0)
	var scale = radius / 47.0
	var c = center
	var r = radius

	match skin_id:
		"neon":
			var pulse = 0.5 + 0.5 * sin(time * 3.6)
			# 1. Multi-tier glowing bloom aura (Exterior)
			canvas.draw_arc(c, r + (6.0 + 3.0 * pulse) * scale, 0, TAU, 48, Color8(50, 255, 80, 35), 5.5 * scale, true)
			canvas.draw_arc(c, r + (3.5 + 2.0 * pulse) * scale, 0, TAU, 48, Color8(80, 255, 90, 70), 4.0 * scale, true)
			canvas.draw_arc(c, r + (1.5 + 1.0 * pulse) * scale, 0, TAU, 56, Color8(120, 255, 100, 110), 3.0 * scale, true)
			# 2. High-intensity laser rim (Edge)
			canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color8(80, 255, 50, 235), 3.8 * scale, true)
			canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color8(235, 255, 230, int(220 + 35 * pulse)), 1.4 * scale, true)
			# 3. 4-point laser lens flare on outer rim
			var fl_pos = c + Vector2(-r * 0.72, -r * 0.72)
			var fl_len = (7.0 + 2.5 * sin(time * 5.0)) * scale
			canvas.draw_circle(fl_pos, 4.0 * scale, Color8(100, 255, 120, 90))
			canvas.draw_line(fl_pos - Vector2(fl_len, 0), fl_pos + Vector2(fl_len, 0), Color8(210, 255, 210, 240), 1.4 * scale, true)
			canvas.draw_line(fl_pos - Vector2(0, fl_len), fl_pos + Vector2(0, fl_len), Color8(210, 255, 210, 240), 1.4 * scale, true)
			canvas.draw_circle(fl_pos, 2.0 * scale, Color.WHITE)

		"gold":
			# 1. Double-beveled 24K gold rim (Edge & Exterior)
			canvas.draw_arc(c, r + 0.6 * scale, 0, TAU, 64, Color8(130, 80, 10, 210), 2.0 * scale, true)
			canvas.draw_arc(c, r - 1.4 * scale, 0, TAU, 64, Color8(255, 195, 20), 4.6 * scale, true)
			canvas.draw_arc(c, r - 3.2 * scale, 0, TAU, 64, Color8(255, 238, 130, 190), 1.6 * scale, true)
			# 2. Outer rim gold shine arc
			var sw_a = int(180.0 * (0.5 + 0.5 * sin(time * 3.0)))
			canvas.draw_arc(c, r - 1.4 * scale, -0.85 * PI, -0.15 * PI, 24, Color8(255, 255, 230, sw_a), 2.2 * scale, true)
			# 3. Diamond sparkle glints on outer rim
			var sp_pos = c + Vector2(-r * 0.72, -r * 0.72)
			var rot = time * 1.2
			var gl_len = (7.5 + 2.0 * sin(time * 4.0)) * scale
			for i in range(2):
				var d1 = Vector2(cos(rot + i * PI * 0.5), sin(rot + i * PI * 0.5))
				canvas.draw_line(sp_pos - d1 * gl_len, sp_pos + d1 * gl_len, Color8(255, 255, 230, 240), 1.5 * scale, true)
				var d2 = Vector2(cos(rot + PI * 0.25 + i * PI * 0.5), sin(rot + PI * 0.25 + i * PI * 0.5))
				canvas.draw_line(sp_pos - d2 * (gl_len * 0.5), sp_pos + d2 * (gl_len * 0.5), Color8(255, 225, 100, 180), 1.0 * scale, true)
			canvas.draw_circle(sp_pos, 2.2 * scale, Color.WHITE)
			var sp2 = c + Vector2(r * 0.72, r * 0.72)
			var a2 = int(150 + 50 * cos(time * 3.0))
			canvas.draw_line(sp2 - Vector2(4.5 * scale, 0), sp2 + Vector2(4.5 * scale, 0), Color8(255, 235, 130, a2), 1.0 * scale, true)
			canvas.draw_line(sp2 - Vector2(0, 4.5 * scale), sp2 + Vector2(0, 4.5 * scale), Color8(255, 235, 130, a2), 1.0 * scale, true)

		"chrome":
			# 1. Mirror platinum rim (Edge & Exterior)
			canvas.draw_arc(c, r + 0.6 * scale, 0, TAU, 64, Color8(55, 65, 78, 220), 2.0 * scale, true)
			canvas.draw_arc(c, r - 1.4 * scale, 0, TAU, 64, Color8(242, 246, 252), 4.2 * scale, true)
			canvas.draw_arc(c, r - 3.2 * scale, 0, TAU, 64, Color8(115, 130, 150, 160), 1.4 * scale, true)
			# 2. Specular rim highlight arc
			canvas.draw_arc(c, r - 1.4 * scale, -0.90 * PI, -0.10 * PI, 32, Color8(255, 255, 255, 240), 2.4 * scale, true)
			canvas.draw_arc(c, r - 1.4 * scale, 0.20 * PI, 0.70 * PI, 24, Color8(180, 210, 240, 140), 1.8 * scale, true)
			# 3. Platinum star glint & flare on outer rim
			var ch_pos = c + Vector2(-r * 0.72, -r * 0.72)
			var ch_rot = time * 0.75
			var ch_len = (8.0 + 2.2 * sin(time * 4.2)) * scale
			for i in range(2):
				var d = Vector2(cos(ch_rot + i * PI * 0.5), sin(ch_rot + i * PI * 0.5))
				canvas.draw_line(ch_pos - d * ch_len, ch_pos + d * ch_len, Color.WHITE, 1.4 * scale, true)
			canvas.draw_line(ch_pos - Vector2(ch_len * 1.8, 0), ch_pos + Vector2(ch_len * 1.8, 0), Color8(190, 225, 255, 180), 1.0 * scale, true)
			canvas.draw_circle(ch_pos, 2.2 * scale, Color.WHITE)

		"lava":
			var heat_p = 0.5 + 0.5 * sin(time * 4.0)
			# 1. Molten heatwave aura & fiery outer rim (Exterior)
			canvas.draw_arc(c, r + (5.0 + 3.0 * heat_p) * scale, 0, TAU, 48, Color8(255, 45, 0, 36), 5.5 * scale, true)
			canvas.draw_arc(c, r + (2.5 + 1.5 * heat_p) * scale, 0, TAU, 48, Color8(255, 110, 0, 70), 4.0 * scale, true)
			canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color8(255, 75, 10), 4.5 * scale, true)
			canvas.draw_arc(c, r - 2.8 * scale, 0, TAU, 64, Color8(255, 210, 45, int(180 + 55 * heat_p)), 1.6 * scale, true)
			# 2. Floating orbiting ember sparks (Exterior Orbit)
			for i in range(5):
				var ea = i * (TAU / 5.0) + time * (1.2 + i * 0.3)
				var ed = r * (1.04 + 0.12 * sin(time * 3.0 + i))
				var ep = c + Vector2(cos(ea), sin(ea)) * ed
				var ea_alpha = int(160 + 95 * sin(time * 4.5 + i * 2.0))
				canvas.draw_circle(ep, 3.4 * scale, Color8(255, 80, 0, int(ea_alpha * 0.4)))
				canvas.draw_circle(ep, 1.8 * scale, Color8(255, 225, 70, ea_alpha))

		"ice":
			var frost_s = 0.5 + 0.5 * sin(time * 3.2)
			# 1. Cryogenic mist halo & frosty rim (Exterior)
			canvas.draw_arc(c, r + (5.0 + 2.5 * frost_s) * scale, 0, TAU, 48, Color8(70, 210, 255, 36), 5.0 * scale, true)
			canvas.draw_arc(c, r + (2.5 + 1.2 * frost_s) * scale, 0, TAU, 48, Color8(130, 235, 255, 70), 3.5 * scale, true)
			canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color8(95, 225, 255), 4.4 * scale, true)
			canvas.draw_arc(c, r - 2.8 * scale, 0, TAU, 64, Color8(220, 250, 255, int(190 + 50 * frost_s)), 1.5 * scale, true)
			# 2. Outward-radiating crystal frost spikes (Exterior Rim)
			for i in range(6):
				var a_sp = i * (TAU / 6.0) + time * 0.2
				var p_base = c + Vector2(cos(a_sp), sin(a_sp)) * (r - 1.0 * scale)
				var p_tip = c + Vector2(cos(a_sp), sin(a_sp)) * (r + (4.5 + 2.0 * sin(time * 3.0 + i)) * scale)
				canvas.draw_line(p_base, p_tip, Color8(210, 245, 255, 220), 1.5 * scale, true)
			# 3. Polar snowflake crystal glint on outer rim
			var ice_pos = c + Vector2(-r * 0.72, -r * 0.72)
			var ice_rot = time * 0.6
			var ice_len = (7.5 + 2.0 * sin(time * 4.0)) * scale
			for i in range(3):
				var d = Vector2(cos(ice_rot + i * PI / 3.0), sin(ice_rot + i * PI / 3.0))
				canvas.draw_line(ice_pos - d * ice_len, ice_pos + d * ice_len, Color8(235, 252, 255, 245), 1.4 * scale, true)
				var perp = Vector2(-d.y, d.x)
				var barb = ice_pos + d * (ice_len * 0.6)
				canvas.draw_line(barb - perp * (2.2 * scale), barb + perp * (2.2 * scale), Color8(200, 245, 255, 200), 1.0 * scale, true)
			canvas.draw_circle(ice_pos, 2.2 * scale, Color.WHITE)

		"obsidian":
			var obs_p = 0.5 + 0.5 * sin(time * 3.5)
			# 1. Deep abyss violet aura (Exterior)
			canvas.draw_arc(c, r + (5.5 + 2.5 * obs_p) * scale, 0, TAU, 48, Color8(110, 45, 175, 45), 5.5 * scale, true)
			canvas.draw_arc(c, r + (2.8 + 1.2 * obs_p) * scale, 0, TAU, 48, Color8(150, 70, 220, 80), 3.5 * scale, true)
			# 2. Pitch black volcanic glass rim with deep purple sheen
			canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color8(22, 12, 34, 255), 4.8 * scale, true)
			canvas.draw_arc(c, r - 2.8 * scale, 0, TAU, 64, Color8(165, 85, 245, int(190 + 55 * obs_p)), 1.8 * scale, true)
			# 3. Prismatic crystalline facet fracture lines around edge
			for i in range(8):
				var fa = i * (TAU / 8.0) + time * 0.15
				var p1 = c + Vector2(cos(fa), sin(fa)) * (r - 4.5 * scale)
				var p2 = c + Vector2(cos(fa + 0.35), sin(fa + 0.35)) * (r - 1.0 * scale)
				canvas.draw_line(p1, p2, Color8(220, 160, 255, 180), 1.2 * scale, true)
			# 4. Prismatic diamond star glint on outer rim
			var ob_pos = c + Vector2(-r * 0.72, -r * 0.72)
			var ob_rot = time * 0.8
			var ob_len = (8.0 + 2.0 * sin(time * 4.2)) * scale
			for i in range(2):
				var d = Vector2(cos(ob_rot + i * PI * 0.5), sin(ob_rot + i * PI * 0.5))
				canvas.draw_line(ob_pos - d * ob_len, ob_pos + d * ob_len, Color8(240, 205, 255, 250), 1.5 * scale, true)
			canvas.draw_circle(ob_pos, 2.5 * scale, Color8(255, 255, 255))
			# 5. Orbiting dark violet obsidian crystal fragments
			for i in range(4):
				var oa = i * (TAU / 4.0) - time * (1.1 + i * 0.2)
				var od = r * (1.05 + 0.08 * sin(time * 2.8 + i))
				var op = c + Vector2(cos(oa), sin(oa)) * od
				canvas.draw_circle(op, 2.2 * scale, Color8(190, 100, 255, 220))

		_:
			if remote_skin_styles.has(skin_id):
				var cfg: Dictionary = remote_skin_styles[skin_id]
				var st_name: String = str(cfg.get("style", "aura"))
				var p_col: Color = cfg.get("primary", Color(0.0, 0.9, 0.5))
				var s_col: Color = cfg.get("secondary", Color.WHITE)
				var g_col: Color = cfg.get("glow", p_col)
				var sp_col: Color = cfg.get("spark", Color.WHITE)
				var pulse = 0.5 + 0.5 * sin(time * 3.6)

				# Base glowing exterior aura + crisp rim
				canvas.draw_arc(c, r + (5.2 + 2.4 * pulse) * scale, 0, TAU, 48, Color(g_col.r, g_col.g, g_col.b, 0.16), 5.0 * scale, true)
				canvas.draw_arc(c, r + (2.6 + 1.2 * pulse) * scale, 0, TAU, 48, Color(g_col.r, g_col.g, g_col.b, 0.32), 3.4 * scale, true)
				canvas.draw_arc(c, r - 1.2 * scale, 0, TAU, 64, Color(p_col.r, p_col.g, p_col.b, 0.95), 4.2 * scale, true)
				canvas.draw_arc(c, r - 2.8 * scale, 0, TAU, 64, Color(s_col.r, s_col.g, s_col.b, 0.72 + 0.22 * pulse), 1.6 * scale, true)

				if st_name == "orbit":
					for i in range(5):
						var ea = i * (TAU / 5.0) + time * (1.2 + i * 0.25)
						var ed = r * (1.05 + 0.10 * sin(time * 3.0 + i))
						var ep = c + Vector2(cos(ea), sin(ea)) * ed
						canvas.draw_circle(ep, 3.2 * scale, Color(g_col.r, g_col.g, g_col.b, 0.38))
						canvas.draw_circle(ep, 1.8 * scale, Color(sp_col.r, sp_col.g, sp_col.b, 0.92))
				elif st_name == "crystal":
					for i in range(6):
						var a_sp = i * (TAU / 6.0) + time * 0.25
						var p_base = c + Vector2(cos(a_sp), sin(a_sp)) * (r - 1.0 * scale)
						var p_tip = c + Vector2(cos(a_sp), sin(a_sp)) * (r + (4.5 + 1.8 * sin(time * 3.0 + i)) * scale)
						canvas.draw_line(p_base, p_tip, Color(s_col.r, s_col.g, s_col.b, 0.85), 1.5 * scale, true)
				else:
					# "aura" / "metallic" specular glint
					var gl_pos = c + Vector2(-r * 0.72, -r * 0.72)
					var gl_rot = time * 0.9
					var gl_len = (7.5 + 2.0 * sin(time * 4.0)) * scale
					for i in range(2):
						var dv = Vector2(cos(gl_rot + i * PI * 0.5), sin(gl_rot + i * PI * 0.5))
						canvas.draw_line(gl_pos - dv * gl_len, gl_pos + dv * gl_len, Color(sp_col.r, sp_col.g, sp_col.b, 0.92), 1.4 * scale, true)
					canvas.draw_circle(gl_pos, 2.2 * scale, sp_col)
			else:
				canvas.draw_arc(c, r - 1.5 * scale, 0, TAU, 64, Color.WHITE, 1.2 * scale, true)

# ======================================================
# GLOBAL SMOOTH TRANSITION & LOADING OVERLAY
# ======================================================
var _loading_canvas: CanvasLayer = null
var _loading_overlay: Control = null
var _loading_spinner: Control = null
var _loading_label: Label = null
var _loading_sublabel: Label = null
var _is_transitioning: bool = false
var _spin_tw: Tween = null
var _spin_angle: float = 0.0:
	set(val):
		_spin_angle = val
		if is_instance_valid(_loading_spinner) and _loading_spinner.is_visible_in_tree():
			_loading_spinner.queue_redraw()

func _ensure_loading_overlay():
	if is_instance_valid(_loading_canvas):
		return
	_loading_canvas = CanvasLayer.new()
	_loading_canvas.layer = 128
	add_child(_loading_canvas)
	
	_loading_overlay = Control.new()
	_loading_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	_loading_overlay.visible = false
	_loading_canvas.add_child(_loading_overlay)
	
	# Dimmed backdrop
	var bg = ColorRect.new()
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.color = Color8(5, 9, 18, 225)
	_loading_overlay.add_child(bg)
	
	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	_loading_overlay.add_child(center)
	
	# Frosted glass card in the center
	var card = PanelContainer.new()
	var card_sb = StyleBoxFlat.new()
	card_sb.bg_color = Color8(12, 20, 36, 240)
	card_sb.corner_radius_top_left = 24
	card_sb.corner_radius_top_right = 24
	card_sb.corner_radius_bottom_left = 24
	card_sb.corner_radius_bottom_right = 24
	card_sb.border_width_left = 2
	card_sb.border_width_right = 2
	card_sb.border_width_top = 2
	card_sb.border_width_bottom = 4
	var theme_accent = THEMES.get(current_theme, THEMES["Turkuaz"]).accent
	card_sb.border_color = theme_accent.lightened(0.15)
	card_sb.shadow_color = Color8(0, 0, 0, 160)
	card_sb.shadow_size = 24
	card_sb.shadow_offset = Vector2(0, 8)
	card_sb.content_margin_left = 38
	card_sb.content_margin_right = 38
	card_sb.content_margin_top = 30
	card_sb.content_margin_bottom = 28
	card.add_theme_stylebox_override("panel", card_sb)
	center.add_child(card)
	
	var box = VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_theme_constant_override("separation", 14)
	card.add_child(box)
	
	# Dedicated centered spinner control
	_loading_spinner = Control.new()
	_loading_spinner.custom_minimum_size = Vector2(84, 84)
	_loading_spinner.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	_loading_spinner.draw.connect(func():
		var c = Vector2(42, 42)
		var acc = THEMES.get(current_theme, THEMES["Turkuaz"]).accent
		
		# 1. Subtle ambient aura
		_loading_spinner.draw_circle(c, 38.0, Color(acc.r, acc.g, acc.b, 0.08))
		
		# 2. Outer track ring
		_loading_spinner.draw_arc(c, 34.0, 0, TAU, 48, Color(1, 1, 1, 0.12), 3.0, true)
		
		# 3. Dynamic dual spinning glowing arcs
		_loading_spinner.draw_arc(c, 34.0, _spin_angle, _spin_angle + PI * 0.85, 32, acc, 4.2, true)
		_loading_spinner.draw_arc(c, 34.0, _spin_angle + PI, _spin_angle + PI * 1.45, 24, acc.lightened(0.35), 3.2, true)
		
		# 4. Inner counter-rotating ring
		_loading_spinner.draw_arc(c, 24.0, -_spin_angle * 1.35, -_spin_angle * 1.35 + PI * 0.65, 20, Color8(255, 255, 255, 220), 2.4, true)
		
		# 5. Centered football core with authentic geometry
		_loading_spinner.draw_circle(c, 14.0, Color8(248, 250, 252))
		_loading_spinner.draw_circle(c, 6.0, Color8(15, 23, 42))
		for p in range(5):
			var a = p * (TAU / 5.0) - PI * 0.5
			var p_inner = c + Vector2(cos(a), sin(a)) * 5.8
			var p_outer = c + Vector2(cos(a), sin(a)) * 13.5
			_loading_spinner.draw_line(p_inner, p_outer, Color8(15, 23, 42), 1.8, true)
		_loading_spinner.draw_arc(c, 14.0, 0, TAU, 32, Color8(15, 23, 42, 180), 1.2, true)
	)
	box.add_child(_loading_spinner)
	
	_loading_label = Label.new()
	_loading_label.text = "YÜKLENİYOR..."
	_loading_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_label.add_theme_font_override("font", custom_font)
	_loading_label.add_theme_font_size_override("font_size", 30)
	_loading_label.add_theme_color_override("font_color", Color.WHITE)
	_loading_label.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	_loading_label.add_theme_constant_override("shadow_offset_y", 2)
	box.add_child(_loading_label)
	
	_loading_sublabel = Label.new()
	_loading_sublabel.text = "●  ●  ●"
	_loading_sublabel.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_loading_sublabel.add_theme_font_override("font", custom_font)
	_loading_sublabel.add_theme_font_size_override("font_size", 18)
	_loading_sublabel.add_theme_color_override("font_color", Color.WHITE)
	box.add_child(_loading_sublabel)

func change_scene_with_loading(target_scene_path: String, custom_message: String = ""):
	if _is_transitioning:
		return
	_is_transitioning = true
	_ensure_loading_overlay()
	
	var txt = "YÜKLENİYOR..."
	if current_lang == "ENG": txt = "LOADING..."
	elif current_lang == "ESP": txt = "CARGANDO..."
	elif current_lang == "POR": txt = "A CARREGAR..."
	elif current_lang == "ITA": txt = "CARICAMENTO..."
	elif current_lang == "RUS": txt = "ЗАГРУЗКА..."
	elif current_lang == "UZB": txt = "YUKLANMOQDA..."
	elif current_lang == "DEU": txt = "LÄDT..."
	elif current_lang == "FRA": txt = "CHARGEMENT..."
	
	_loading_label.text = custom_message if custom_message != "" else txt
	_loading_overlay.visible = true
	_loading_overlay.modulate.a = 0.0
	
	var in_tw = _loading_overlay.create_tween()
	in_tw.tween_property(_loading_overlay, "modulate:a", 1.0, 0.14)
	
	if is_instance_valid(_spin_tw): _spin_tw.kill()
	_spin_tw = create_tween().set_loops()
	_spin_tw.tween_property(self, "_spin_angle", TAU, 0.95).from(0.0)
	
	await in_tw.finished
	await get_tree().process_frame
	
	get_tree().change_scene_to_file(target_scene_path)
	
	await get_tree().process_frame
	await get_tree().process_frame
	
	var out_tw = _loading_overlay.create_tween()
	out_tw.tween_property(_loading_overlay, "modulate:a", 0.0, 0.22)
	await out_tw.finished
	
	if is_instance_valid(_spin_tw): _spin_tw.kill()
	_loading_overlay.visible = false
	_is_transitioning = false
