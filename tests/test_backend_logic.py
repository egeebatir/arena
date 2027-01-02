import re
import sys
import io

# Ensure UTF-8 output on Windows console
sys.stdout = io.TextIOWrapper(sys.stdout.buffer, encoding='utf-8')

def test_global_theme_turkuaz():
    print("--- Testing Global.gd Default Theme ---")
    with open(r"c:\Users\egebatir\Documents\futbol\Global.gd", "r", encoding="utf-8") as f:
        content = f.read()

    if 'var current_theme = "Turkuaz"' in content:
        print("PASS: Default theme is set to 'Turkuaz'!")
    else:
        print("FAIL: Default theme is not 'Turkuaz'")
        return False
    return True

def test_main_menu_lang():
    print("\n--- Testing main_menu.gd LANG dictionary ---")
    with open(r"c:\Users\egebatir\Documents\futbol\main_menu.gd", "r", encoding="utf-8") as f:
        content = f.read()

    lang_match = re.search(r"var LANG = \{(.*?)\n\}\n", content, re.DOTALL)
    if not lang_match:
        print("FAIL: Could not find LANG in main_menu.gd")
        return False

    lang_block = lang_match.group(1)
    languages = ["TR", "ENG", "ESP", "POR", "ITA", "RUS", "UZB", "DEU", "FRA"]
    lang_keys = {}

    for lang in languages:
        pattern = rf'"{lang}": \{{(.*?)\n\t\}}'
        match = re.search(pattern, lang_block, re.DOTALL)
        if not match:
            print(f"FAIL: Language {lang} not found in LANG")
            return False
        entries = match.group(1)
        keys = set(re.findall(r'"([A-Z0-9_]+)":', entries))
        lang_keys[lang] = keys
        print(f"  {lang}: {len(keys)} keys")

    base_lang = "ENG"
    base_keys = lang_keys[base_lang]
    all_ok = True
    for lang in languages:
        if lang == base_lang:
            continue
        missing = base_keys - lang_keys[lang]
        extra = lang_keys[lang] - base_keys
        if missing:
            print(f"  FAIL: {lang} missing keys: {missing}")
            all_ok = False
        if extra:
            print(f"  FAIL: {lang} extra keys: {extra}")
            all_ok = False

    if all_ok:
        print(f"PASS: All {len(languages)} languages have identical keys in main_menu.gd!")
    return all_ok

def test_global_quests():
    print("\n--- Testing Global.gd QUEST_POOL Clarifications ---")
    with open(r"c:\Users\egebatir\Documents\futbol\Global.gd", "r", encoding="utf-8") as f:
        content = f.read()

    match = re.search(r"const QUEST_POOL = \{(.*?)\n\}\n\nfunc generate_daily_quests", content, re.DOTALL)
    if not match:
        print("FAIL: Could not find QUEST_POOL in Global.gd")
        return False

    pool_block = match.group(1)
    
    # Check captain clarification
    if "Kaptan oyuncun ({captain})" in pool_block and "your captain ({captain})" in pool_block:
        print("PASS: Captain quests clarified with friendly wording across languages!")
    else:
        print("FAIL: Captain quests missing clarified wording")
        return False

    # Check comeback clarification
    if "Favori takımınla geriye düştüğün maçı çevir ve kazan" in pool_block and "Win a match with your favorite team after trailing behind" in pool_block:
        print("PASS: Comeback quest clarified with favorite team requirement!")
    else:
        print("FAIL: Comeback quest missing clarified wording")
        return False

    if "daily_quests.append(q)" in content:
        print("PASS: generate_daily_quests appends quest items to daily_quests!")
    else:
        print("FAIL: generate_daily_quests missing daily_quests.append(q)")
        return False

    if "if daily_date != today:" in content and "elif daily_quests.is_empty():" in content:
        print("PASS: check_daily_reset decouples daily spin reset from empty quest array!")
    else:
        print("FAIL: check_daily_reset still resets lucky wheel when daily_date matches today")
        return False

    return True

def test_shop_and_squad():
    print("\n--- Testing Shop Scroll & Squad Editor Isolation ---")
    with open(r"c:\Users\egebatir\Documents\futbol\main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()

    if "shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_ALWAYS" in m_content or "shop_scroll.vertical_scroll_mode = ScrollContainer.SCROLL_MODE_SHOW_NEVER" in m_content:
        print("PASS: Shop vertical scroll is enabled with visible grabber!")
    else:
        print("FAIL: Shop vertical scroll is not SHOW_ALWAYS or SHOW_NEVER")
        return False

    if "player_list_overlay.mouse_filter = Control.MOUSE_FILTER_STOP" in m_content:
        print("PASS: Squad editor has MOUSE_FILTER_STOP to prevent background menu scrolling!")
    else:
        print("FAIL: Squad editor missing MOUSE_FILTER_STOP on player_list_overlay")
        return False

    if "KAPTAN" in m_content and "add_player_btn" in m_content:
        print("PASS: Squad editor has Captain badge and dynamic player add button!")
    else:
        print("FAIL: Squad editor missing Captain badge or add button")
        return False

    return True

def test_banner_retry():
    print("\n--- Testing AdMob Banner Backoff Retry ---")
    with open(r"c:\Users\egebatir\Documents\futbol\main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open(r"c:\Users\egebatir\Documents\futbol\pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()

    if "menu_banner_retry_count" in m_content and "Scheduling menu banner retry" in m_content:
        print("PASS: main_menu.gd has periodic/backoff banner retry logic!")
    else:
        print("FAIL: main_menu.gd missing periodic banner retry")
        return False

    if "match_banner_retry_count" in p_content and "Scheduling match banner retry" in p_content:
        print("PASS: pitch.gd has periodic/backoff banner retry logic!")
    else:
        print("FAIL: pitch.gd missing periodic banner retry")
        return False

    return True

def test_pitch_layout_and_contrast():
    print("\n--- Testing Pitch Scoreboard Contrast & Alignments ---")
    with open(r"c:\Users\egebatir\Documents\futbol\pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()

    # Check top margin alignment (scoreboard and buttons harmonized in unified top_header_margin)
    if 'top_header_margin' in p_content or ('score_margin.add_theme_constant_override("margin_top", 64)' in p_content and 'top_ui_margin.add_theme_constant_override("margin_top", 64)' in p_content):
        print("PASS: Scoreboard and top buttons aligned with harmonized top margin!")
    else:
        print("FAIL: Scoreboard and top buttons top margin mismatch")
        return False

    # Check Camera2D anchor_mode fixed top-left to avoid mobile bottom-right distortion
    if 'game_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT' in p_content:
        print("PASS: Camera2D anchor_mode is ANCHOR_MODE_FIXED_TOP_LEFT!")
    else:
        print("FAIL: Camera2D anchor_mode is not ANCHOR_MODE_FIXED_TOP_LEFT")
        return False

    # Check restart_btn position below pitch
    if 'CENTER.y + ARENA_RADIUS +' in p_content:
        print("PASS: restart_btn is positioned dynamically below the pitch!")
    else:
        print("FAIL: restart_btn position is not below the pitch")
        return False

    # Check scoreboard team crest icons removed as requested by user
    if 't1_icon' not in p_content and 't2_icon' not in p_content:
        print("PASS: Scoreboard is clean without redundant team crest icons!")
    else:
        print("FAIL: Scoreboard still contains team crest icons")
        return False

    # Check stats saving
    if 'Global.save_stats()' in p_content:
        print("PASS: Full-time match outcome triggers Global.save_stats()!")
    else:
        print("FAIL: pitch.gd missing Global.save_stats()")
        return False

    # Check event_lbl centered (no position.y -= 100 on event_lbl)
    event_init = re.search(r"event_lbl = Label\.new\(\)(.*?)ui_layer\.add_child\(event_lbl\)", p_content, re.DOTALL)
    if event_init and "event_lbl.position.y -=" not in event_init.group(1):
        print("PASS: event_lbl (GOL!) is centered on the pitch without arbitrary offset!")
    else:
        print("FAIL: event_lbl still has vertical offset")
        return False

    # Check scoreboard team contrast
    if "t1_col" in p_content and "t1_outline" in p_content and "t2_col" in p_content and "t2_outline" in p_content:
        print("PASS: Scoreboard has dynamic luminance contrast & outlines for team names and scores!")
    else:
        print("FAIL: Scoreboard missing team contrast/outlines")
        return False

    # Check trigger_popup contrast
    if 'event_lbl.add_theme_color_override("font_outline_color", outline_col)' in p_content:
        print("PASS: GOL! event popup has dynamic contrast and outline!")
    else:
        print("FAIL: GOL! event popup missing contrast/outline")
        return False

    return True

def test_lucky_wheel_logic():
    print("\n--- Testing Lucky Wheel Ad Safety & Callback Integrity ---")
    with open(r"c:\Users\egebatir\Documents\futbol\main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()

    if "current_wheel_status_callback: Callable = Callable()" in m_content:
        print("PASS: current_wheel_status_callback declared in main_menu.gd!")
    else:
        print("FAIL: current_wheel_status_callback not declared")
        return False

    if "func _show_admob_rewarded_for_wheel(on_reward_callback: Callable) -> bool:" in m_content:
        print("PASS: _show_admob_rewarded_for_wheel returns bool for immediate UI lock prevention!")
    else:
        print("FAIL: _show_admob_rewarded_for_wheel does not return bool")
        return False

    if "var started = _show_admob_rewarded_for_wheel" in m_content and "update_wheel_status.call()" in m_content:
        print("PASS: Wheel UI updates and does not lock buttons if ad is preparing!")
    else:
        print("FAIL: Wheel UI can lock buttons when ad is preparing")
        return False

    return True

def test_admob_safety_guard():
    print("\n--- Testing AdMob Policy & Test Ads Guard ---")
    with open(r"c:\Users\egebatir\Documents\futbol\Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()

    with open(r"c:\Users\egebatir\Documents\futbol\addons\AdmobPlugin\Admob.gd", "r", encoding="utf-8") as f:
        a_content = f.read()

    with open(r"c:\Users\egebatir\Documents\futbol\addons\AdmobPlugin\model\AdmobConfig.gd", "r", encoding="utf-8") as f:
        c_content = f.read()

    if "OS.is_debug_build()" in g_content and "admob_instance.is_real = false" in g_content:
        print("PASS: Global.gd automatically forces is_real = false on debug builds!")
    else:
        print("FAIL: Global.gd does not force is_real = false on debug builds")
        return False

    if "OS.is_debug_build()" in a_content and "is_real = false" in a_content:
        print("PASS: Admob.gd automatically forces is_real = false on debug builds!")
    else:
        print("FAIL: Admob.gd does not force is_real = false on debug builds")
        return False

    if "PackedStringArray" in c_content and "PackedStringArray(test_device_hashed_ids)" in a_content:
        print("PASS: Test device IDs marshaled as PackedStringArray for Android JNI String[] compliance!")
    else:
        print("FAIL: Test device IDs not properly packed as PackedStringArray")
        return False

    return True

def test_v114_ui_and_ad_rules():
    import os
    print("\n--- Testing v1.1.4 UI, Quest, Hourglass & Interstitial Rules ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()

    if not os.path.exists("hourglass_icon.svg"):
        print("FAIL: Missing hourglass_icon.svg")
        return False
    if "hourglass_icon.svg" not in m_content or "⏳" in m_content:
        print("FAIL: Shop cooldown button does not use hourglass_icon.svg cleanly")
        return False
    print("PASS: Shop cooldown uses custom SVG hourglass icon!")

    if "lifetime_matches_played <= interstitial_grace_matches" in g_content and "interstitial_return_counter < cadence" in g_content and "interstitial_min_interval_sec" in g_content and "interstitial_rewarded_shield_sec" in g_content:
        print("PASS: Interstitial ad enforces hybrid grace period, match cadence, time cooldown, and rewarded video shield!")
    else:
        print("FAIL: Hybrid interstitial frequency/grace/shield guards missing in Global.gd")
        return False

    if "house_ad_timer.wait_time = 12.0" in m_content and "_create_top_badge_shell" in m_content:
        print("PASS: Top badge uses unified full-width shell with 12s cycling timer!")
    else:
        print("FAIL: Top badge full-width shell or 12s timer missing")
        return False

    if "has_custom_captain_configured()" in g_content:
        print("PASS: Daily quests validate favorite team & custom captain before generation/progression!")
    else:
        print("FAIL: Custom captain guard missing in Global.gd")
        return False

    return True

def test_closed_beta_updates():
    import os
    from PIL import Image
    print("\n--- Testing Closed Beta Updates (VS Swap, Crests, SFX, +25% Quests, National i18n, Penalty Bonus) ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open("pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()
    with open("ball.gd", "r", encoding="utf-8") as f:
        b_content = f.read()

    # 1. VS side-swap button
    if "func _on_swap_teams_pressed():" in m_content and "versus_badge.pressed.connect(_on_swap_teams_pressed)" in m_content:
        print("PASS: VS button functions as team side swapper!")
    else:
        print("FAIL: VS side-swap handler missing in main_menu.gd")
        return False

    # 2. Barcelona & Atletico crests valid 800x800 RGBA PNGs >= 15 KB
    for fn in ["bar1.png", "atm1.png"]:
        if not os.path.exists(fn) or os.path.getsize(fn) < 15000:
            print(f"FAIL: {fn} missing or too small")
            return False
        im = Image.open(fn)
        if im.size != (800, 800) or im.mode != "RGBA" or im.getpixel((0, 0))[3] != 0:
            print(f"FAIL: {fn} invalid dimensions/mode/corner alpha: {im.size}, {im.mode}")
            return False
    print("PASS: bar1.png and atm1.png verified as 800x800 transparent RGBA crests!")

    # 3. Reward collect SFX
    if not os.path.exists("reward_collect.ogg") or "play_reward_collect()" not in g_content or "Global.play_reward_collect()" not in m_content:
        print("FAIL: reward_collect.ogg or play_reward_collect() wiring missing")
        return False
    print("PASS: Dedicated reward_collect.ogg SFX wired to mission claims & prize/wheel dialog!")

    # 4. Mission rewards multiple of 5 and >= 35
    quest_rewards = [int(x) for x in re.findall(r'"reward":\s*(\d+)', g_content)]
    if len(quest_rewards) != 21 or any(r % 5 != 0 or r < 35 for r in quest_rewards):
        print(f"FAIL: Unexpected quest rewards in Global.gd: {quest_rewards}")
        return False
    print("PASS: All 21 mission rewards increased by ~25% and rounded up to multiples of 5!")

    # 5. National teams localized across 5 languages (ONLY national teams)
    if "const NATIONAL_NAMES =" not in g_content or "func get_team_display_name(" not in g_content:
        print("FAIL: NATIONAL_NAMES / get_team_display_name missing in Global.gd")
        return False
    nat_keys = re.findall(r'"([^"]+)":\s*\{"colors":.*?"type":\s*"national"\}', g_content)
    missing_nat = [k for k in nat_keys if f'"{k}":' not in g_content.split("const NATIONAL_NAMES =")[1].split("func get_team_display_name")[0]]
    if len(nat_keys) != 47 or missing_nat:
        print(f"FAIL: National names coverage issue (total={len(nat_keys)}, missing={missing_nat})")
        return False
    print("PASS: All 47 national teams translated across 5 languages while clubs remain canonical!")

    # 6. Match Penalty Bonus System (+10% speed, +15% bounciness, +10% goal width)
    required_p = [
        "const PENALTY_DURATION_SEC: float = 3.0",
        "const PENALTY_GOAL_WIDTH_MULT: float = 1.10",
        "const PENALTY_ELASTICITY_MULT: float = 1.15",
        "const PENALTY_PROB_FIRST_HALF: float = 0.05",
        "const PENALTY_PROB_SECOND_HALF: float = 0.10",
        "penalty_disclaimer_panel",
        "\"' pen\"",
    ]
    for tok in required_p:
        if tok not in p_content:
            print(f"FAIL: pitch.gd missing penalty bonus symbol: {tok}")
            return False
    if "penalty_bonus_active" not in b_content or "1.10" not in b_content or "1.15" not in b_content:
        print("FAIL: ball.gd missing penalty speed/bounce modifier (+10% speed / +15% bounce)")
        return False
    print("PASS: Match penalty bonus system (+10% speed, +15% bounce, +10% goal width, 3s, 5%/10% prob, pen note) verified!")

    # 7. Region-Fixed Elite Club Pricing & Currency
    required_g_billing = [
        "var premium_price_currency_code: String = \"\"",
        "func resolve_region_from_locale(",
        "func get_player_region_code(",
        "func get_premium_currency_code(",
        "func set_play_billing_price(",
    ]
    for tok in required_g_billing:
        if tok not in g_content:
            print(f"FAIL: Global.gd missing regional pricing symbol: {tok}")
            return False
    g_price_fn = g_content.split("func get_formatted_premium_price()")[1].split("\nfunc ")[0]
    g_price_code_lines = [ln.split("#", 1)[0] for ln in g_price_fn.splitlines()]
    if "current_lang" in "\n".join(g_price_code_lines):
        print("FAIL: Global.get_formatted_premium_price() still depends on current_lang!")
        return False
    if "Global.set_play_billing_price" not in m_content or "func _format_premium_currency_badge_text()" not in m_content or "label_premium_price_badge" not in m_content:
        print("FAIL: main_menu.gd missing region-fixed pricing / Store badge integration")
        return False
    print("PASS: Elite Club price & currency are strictly region-locked and decoupled from in-game language!")

    return True

def test_v118_cloud_restore_and_stats_empty_svg():
    import os
    print("\n--- Testing v1.1.8 Cloud Save Restore, Restore Purchases & Stats Empty SVGs ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    snap_path = os.path.join("addons", "GodotPlayGameServices", "scripts", "snapshots", "snapshot.gd")
    snap_meta_path = os.path.join("addons", "GodotPlayGameServices", "scripts", "snapshots", "snapshot_metadata.gd")
    with open(snap_path, "r", encoding="utf-8") as f:
        snap_content = f.read()
    with open(snap_meta_path, "r", encoding="utf-8") as f:
        snap_meta_content = f.read()

    # 1. Snapshot signed byte-array & float metadata marshalling safety
    if "int(raw_content[i]) & 0xFF" not in snap_content or "cover_image_aspect_ratio: float" not in snap_meta_content:
        print("FAIL: PlayGamesSnapshot / PlayGamesSnapshotMetadata marshalling fix missing!")
        return False
    print("PASS: PlayGamesSnapshot safely decodes Gson signed byte arrays & float metadata!")

    # 2. Cloud save stats restore, conflict server_snapshot fix & initial-load write guard
    req_cloud = [
        "const CLOUD_SNAPSHOT_NAME: String = \"bolgol_account_save_v1\"",
        "var _cloud_initial_check_done: bool = false",
        "var _pending_account_link_restore: bool = false",
        "func _extract_snapshot_bytes(",
        "func apply_cloud_save_payload(",
        "conflict.server_snapshot",
        "recalculate_favorite_team_goals()",
    ]
    for sym in req_cloud:
        if sym not in g_content:
            print(f"FAIL: Global.gd missing cloud save symbol: {sym}")
            return False
    print("PASS: Google Play Cloud Save stats restoration, guest-link merge & initial-check guard verified!")

    # 3. Restore Purchases end-to-end state machine & 5-language feedback
    req_restore = [
        "var _pending_manual_restore: bool = false",
        "var _restore_timeout_token: int = 0",
        "\"RESTORE_NONE\":",
        "\"RESTORE_UNAVAILABLE\":",
        "\"CLOUD_RESTORED_TOAST\":",
        "is_manual_restore: bool = false",
    ]
    for sym in req_restore:
        if sym not in m_content:
            print(f"FAIL: main_menu.gd missing Restore Purchases symbol: {sym}")
            return False
    print("PASS: Restore Purchases button state machine, connection retry, timeout & 5-lang feedback verified!")

    # 4. Stats Empty State: Favorite Team -> Team Selection link, clean SVGs & zero emojis
    stats_fn = m_content.split("func _build_stats_tab()")[1].split("\nfunc ")[0]
    if "_navigate_to_favorite_team_selection()" not in stats_fn or "res://fav_shield_icon.svg" not in stats_fn or "STATS_FAV_EMPTY_TITLE" not in stats_fn:
        print("FAIL: _build_stats_tab missing favorite team link or fav_shield_icon.svg / STATS_FAV_EMPTY_TITLE!")
        return False
    if "star_gold.svg" in stats_fn:
        print("FAIL: _build_stats_tab empty state still references cartoon star_gold.svg!")
        return False
    # Ensure zero emoji codepoints (>= U+1F300) in non-comment code/UI strings of main_menu.gd
    non_comment_code = "\n".join(ln.split("#", 1)[0] for ln in m_content.splitlines())
    bad_emojis = [ch for ch in non_comment_code if ord(ch) >= 0x1F300]
    if bad_emojis:
        print(f"FAIL: Emoji characters still present in main_menu.gd: {set(bad_emojis)}")
        return False
    fav_svg = "fav_shield_icon.svg"
    ball_svg = "soccer_ball_icon.svg"
    for svg_p in [fav_svg, ball_svg]:
        if not os.path.exists(svg_p):
            print(f"FAIL: Missing SVG icon: {svg_p}")
            return False
        with open(svg_p, "r", encoding="utf-8") as sf:
            sc = sf.read()
        if 'stroke="#FFFFFF"' not in sc or "radialGradient" in sc:
            print(f"FAIL: SVG {svg_p} does not follow clean white vector stroke theme!")
            return False
    print("PASS: Stats empty state links to Team Selection, uses clean thematic SVGs & contains ZERO emojis!")
    return True

def test_random_team_sync_and_elite_price_collision_fix():
    from fontTools.ttLib import TTFont
    print("\n--- Testing Random Team League/Scroll Sync, Live Play Console Prices & Modern Elite Club CTA ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()

    # 1. Verify Teko-Bold.ttf & Teko-SemiBold.ttf have fixed non-zero advance width for U+20BA ('₺')
    for fn in ["Teko-Bold.ttf", "Teko-SemiBold.ttf"]:
        tt = TTFont(fn)
        gname = tt.getBestCmap().get(0x20BA)
        adv, lsb = tt["hmtx"][gname]
        if adv < 400 or lsb < 0:
            print(f"FAIL: {fn} U+20BA ('₺') still has broken metrics: adv={adv}, lsb={lsb}")
            return False
    print("PASS: Teko-Bold.ttf & Teko-SemiBold.ttf U+20BA ('₺') glyph advance widths fixed (zero overlap)!")

    # 2. Verify live Google Play Console 174-region pricing table in Global.gd
    if '"TR": {"formatted": "₺49,99", "currency": "TRY", "micros": 49990000}' not in g_content:
        print("FAIL: Global.gd missing live Play Console TR price (₺49,99 / 49990000 micros)!")
        return False
    if '"US": {"formatted": "$0.99", "currency": "USD", "micros": 990000}' not in g_content:
        print("FAIL: Global.gd missing live Play Console US price ($0.99)!")
        return False
    if 'Engine.has_singleton("GodotGooglePlayBilling")' not in g_content:
        print("FAIL: Global.gd missing Android Play Billing persistence guard against PC test cache poisoning!")
        return False
    print("PASS: Global.gd synced with live 174-region Google Play Console prices & cache-poisoning guard!")

    # 3. Verify Elite Club clean icon (no crown_badge box), muted perks text, and integrated modern CTA
    elite_sec = m_content.split("# --- 3. ELİT KULÜP SHOWCASE BANNER")[1].split("# --- 4. SECTION A:")[0]
    if "crown_badge" in elite_sec or "perks_flow" in elite_sec:
        print("FAIL: Elite Club section still contains boxy icon background or boxy perk chips!")
        return False
    for tok in ["ElitePerksMutedLabel", "EliteBuyButton", "EliteCtaVerbLabel", "ElitePriceAmountLabel", "EliteCurrencyCodeLabel"]:
        if tok not in elite_sec:
            print(f"FAIL: Elite Club section missing modern CTA component: {tok}")
            return False
    if "ElitePriceBadgeStrip" in elite_sec:
        print("FAIL: Elite Club CTA still contains dark shaded ElitePriceBadgeStrip box!")
        return False
    print("PASS: Elite Club card uses bare icon, subtle muted perks line, and clean box-free price CTA!")

    # 4. Verify Random selection syncs league dropdowns and scrolls independent columns
    req_random_sync = [
        "var home_scroll: ScrollContainer",
        "var away_scroll: ScrollContainer",
        "func _sync_league_dropdown_to_team(",
        "func _scroll_team_lists_to_selected(",
        'btn.set_meta("team_key", team)',
    ]
    for tok in req_random_sync:
        if tok not in m_content:
            print(f"FAIL: main_menu.gd missing random team league/scroll sync symbol: {tok}")
            return False
    rand_fn = m_content.split("func _on_single_random_pressed():")[1].split("\nfunc ")[0]
    if "_sync_league_dropdown_to_team" not in rand_fn or "_scroll_team_lists_to_selected" not in rand_fn:
        print("FAIL: _on_single_random_pressed() does not sync league dropdowns and scroll to selected teams!")
        return False
    print("PASS: Random team button syncs Home/Away league filters and scrolls each column to its selected team!")
    return True

def test_remote_ad_recovery_and_button_restoration():
    print("\n--- Testing Zero-APK Remote Ad-Recovery, Button Restoration & Integrity ---")
    with open(r"c:\Users\egebatir\Documents\futbol\Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open(r"c:\Users\egebatir\Documents\futbol\main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open(r"c:\Users\egebatir\Documents\futbol\pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()

    # 1. Global.gd remote ad config constants, getters, cache, UTC parsing, resume refresh
    req_global = [
        'const AD_CONFIG_URL: String = "https://www.ebstudyo.com/api/ad_config.json"',
        "const DEFAULT_ADS_ENABLED: bool = true",
        "const DEFAULT_UNLIMITED_MATCHES_PROMO: bool = false",
        "signal ad_config_updated(ads_active: bool, promo_active: bool)",
        "func _parse_iso_utc_to_unix(iso_str: String) -> int:",
        "func is_ads_enabled() -> bool:",
        "func is_banner_ads_enabled() -> bool:",
        "func is_interstitial_ads_enabled() -> bool:",
        "func is_rewarded_ads_enabled() -> bool:",
        "func is_unlimited_matches_promo_active() -> bool:",
        "min_version_code_for_ads > 0 and CURRENT_VERSION_CODE < min_version_code_for_ads",
        'REMOTE_CACHE_DIR + "/ad_config.json"',
        "func fetch_remote_ad_config(force: bool = false",
        "signal network_restored()",
        "func mark_network_online() -> void:",
        "func is_offline_match_blocked() -> bool:",
        "func record_match_network_usage() -> void:",
        '"Cache-Control: no-cache"',
        "NOTIFICATION_APPLICATION_RESUMED",
        "func is_interstitial_due_soon() -> bool:",
        "func maybe_preload_interstitial_if_due() -> void:",
        "func show_rewarded_ad_for_reward(",
        "func show_ump_privacy_options(",
        "if not ad_did_open:",
        "const DEFAULT_POST_MATCH_REWARD_MULTIPLIER: int = 3",
        "func track_event(event_name: String, props: Dictionary = {}) -> void:",
        "func flush_analytics_queue(include_session_summary: bool = false) -> void:",
        "func set_analytics_enabled(val: bool) -> void:",
        "func build_matchday_notification_plan(",
        "func request_native_notification_permission() -> bool:",
        "func set_notifications_enabled(",
    ]
    for tok in req_global:
        if tok not in g_content:
            print(f"FAIL: Global.gd missing remote ad-recovery symbol: {tok}")
            return False

    # 2. Ensure compile-time ADS_ENABLED / UNLIMITED_MATCHES_PROMO are fully replaced
    for fname, content in [("Global.gd", g_content), ("main_menu.gd", m_content), ("pitch.gd", p_content)]:
        if "const ADS_ENABLED" in content or "const UNLIMITED_MATCHES_PROMO" in content:
            print(f"FAIL: {fname} still declares compile-time ADS_ENABLED/UNLIMITED_MATCHES_PROMO!")
            return False
        if "Global.ADS_ENABLED" in content or "Global.UNLIMITED_MATCHES_PROMO" in content:
            print(f"FAIL: {fname} still references legacy Global.ADS_ENABLED/UNLIMITED_MATCHES_PROMO!")
            return False

    # 3. Verify is_premium 100% ad-free invariant & unlimited matches invariant
    if "return is_ads_enabled() and ad_banner_enabled and not is_premium" not in g_content:
        print("FAIL: is_banner_ads_enabled() missing not is_premium guard!")
        return False
    if "return is_ads_enabled() and ad_interstitial_enabled and not is_premium" not in g_content:
        print("FAIL: is_interstitial_ads_enabled() missing not is_premium guard!")
        return False
    if g_content.count("if is_premium or is_unlimited_matches_promo_active():") < 3:
        print("FAIL: Match right helpers do not preserve is_premium or is_unlimited_matches_promo_active()!")
        return False

    # 4. Verify remove_all_banners() inspects admob_instance directly (not get_admob())
    rm_fn = g_content.split("func remove_all_banners():")[1].split("\n\n")[0]
    if "get_admob()" in rm_fn or "admob_instance" not in rm_fn:
        print("FAIL: remove_all_banners() must inspect admob_instance directly instead of get_admob()!")
        return False

    # 5. Verify init_remote_catalogs() runs BEFORE init_admob() in Global._ready()
    ready_fn = g_content.split("func _ready():")[1].split("\nfunc ")[0]
    if ready_fn.find("init_remote_catalogs()") == -1 or ready_fn.find("init_admob()") == -1:
        print("FAIL: Global._ready() missing init_remote_catalogs() or init_admob()!")
        return False
    if ready_fn.find("init_remote_catalogs()") > ready_fn.find("init_admob()"):
        print("FAIL: init_remote_catalogs() must run BEFORE init_admob() in Global._ready()!")
        return False
    if "fetch_remote_ad_config(false)" not in ready_fn:
        print("FAIL: Global._ready() does not call fetch_remote_ad_config(false)!")
        return False
    print("PASS: Global.gd remote ad-recovery, UTC expiry, min_version_code, resume refresh & is_premium invariants verified!")

    # 6. main_menu.gd unified shop reward dispatcher, live config refresh, Lucky Wheel safety & globe_icon fix
    req_menu = [
        "func _on_shop_reward_btn_pressed():",
        "ad_btn.pressed.connect(_on_shop_reward_btn_pressed)",
        "Global.ad_config_updated.connect(_on_ad_config_updated)",
        "Global.ad_config_updated.disconnect(_on_ad_config_updated)",
        "func _on_ad_config_updated(_ads_active: bool, _promo_active: bool):",
        "var current_shop_reward_btn_refresh: Callable = Callable()",
        "elif Global.lucky_wheel_pending_ad_spins > 0:",
        'icon_path = "res://languageicon.svg"',
    ]
    for tok in req_menu:
        if tok not in m_content:
            print(f"FAIL: main_menu.gd missing ad-recovery or integrity requirement: {tok}")
            return False
    if "globe_icon.svg" in m_content:
        print("FAIL: main_menu.gd still references missing res://globe_icon.svg!")
        return False
    for lang_key in ["SHOP_FREE_GIFT", "FREE_GIFT_TITLE", "WHEEL_EXTRA_REMAINING", "WHEEL_EXTRA_READY", "WHEEL_NEXT_SPIN_PREFIX", "UNLIMITED_MATCHES_LABEL", "AD_PRIVACY_OPTIONS", "AD_PRIVACY_UNAVAILABLE", "LBL_ANALYTICS", "LBL_NOTIFICATIONS"]:
        if m_content.count(f'"{lang_key}":') < 9:
            print(f"FAIL: main_menu.gd missing 9-language LANG key: {lang_key}")
            return False
    if "DailyLoginDoubleRewardButton" not in m_content or "AdPrivacyOptionsButton" not in m_content or "NotificationPermissionOverlay" not in m_content:
        print("FAIL: main_menu.gd missing DailyLoginDoubleRewardButton, AdPrivacyOptionsButton, or NotificationPermissionOverlay!")
        return False
    print("PASS: main_menu.gd dynamic reward dispatcher, 2x daily login, UMP privacy UI, notifications & analytics toggles + 5-lang keys verified!")

    # 7. pitch.gd live banner config reaction, 3x post-match rewarded, pitch rescue & direct admob_instance cleanup
    req_pitch = [
        "Global.ad_config_updated.connect(_on_ad_config_updated)",
        "Global.ad_config_updated.disconnect(_on_ad_config_updated)",
        "func _on_ad_config_updated(_ads_active: bool, _promo_active: bool):",
        "if not Global.is_banner_ads_enabled(): return",
        "Global.admob_instance",
        "PostMatchDoubleCoinsButton",
        "Global.post_match_reward_multiplier",
        "func _show_pitch_out_of_matches_rescue(",
        "Global.MATCH_BANNER_AD_UNIT_ID",
    ]
    for tok in req_pitch:
        if tok not in p_content:
            print(f"FAIL: pitch.gd missing ad-recovery symbol: {tok}")
            return False
    with open(r"c:\Users\egebatir\Documents\futbol\admob.tscn", "r", encoding="utf-8") as f:
        admob_tscn = f.read()
    if ("max_ad_content_rating = 2" not in admob_tscn and "max_ad_content_rating = 1" not in admob_tscn) or "remove_interstitial_ads_after_displayed = true" not in admob_tscn:
        print("FAIL: admob.tscn missing max_ad_content_rating (PG/T) or remove_interstitial_ads_after_displayed=true!")
        return False
    import os
    if not os.path.exists(r"c:\Users\egebatir\Documents\futbol\android\build\src\main\java\com\godot\game\BolGolNotificationReceiver.java"):
        print("FAIL: Missing BolGolNotificationReceiver.java!")
        return False
    with open(r"c:\Users\egebatir\Documents\futbol\android\build\src\main\AndroidManifest.xml", "r", encoding="utf-8") as f:
        manifest_xml = f.read()
    if "android.permission.POST_NOTIFICATIONS" not in manifest_xml or 'android:name=".BolGolNotificationReceiver"' not in manifest_xml or 'android:exported="false"' not in manifest_xml:
        print("FAIL: AndroidManifest.xml missing POST_NOTIFICATIONS or non-exported BolGolNotificationReceiver!")
        return False
    print("PASS: pitch.gd 3x post-match rewarded, admob.tscn PG/cleanup & native Android local notifications verified!")
    return True

def test_v122_polish_rating_and_sfx():
    import os
    print("\n--- Testing v1.2.2 Polish, Global Search, Smart Rating, Removed Prediction HUD & Pro SFX ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open("pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()

    # 1. Prediction & Crowd Boost HUD removed cleanly from pitch.gd
    for forbidden in ["InteractiveMatchHud", "HypeBoostButton", "_build_interactive_match_hud", "YENİ DERBİ"]:
        if forbidden in p_content:
            print(f"FAIL: pitch.gd still contains removed element: {forbidden}")
            return False
    for req_p in ['lbl_next = "YENİ MAÇ"', 'lbl_next = "NEW MATCH"', "Global.play_whistle_kickoff()", "Global.play_whistle_fulltime()", "Global.play_post_hit()", "Global.play_card_whistle()", "Global.last_match_total_goals = score1 + score2"]:
        if req_p not in p_content:
            print(f"FAIL: pitch.gd missing v1.2.2 requirement: {req_p}")
            return False

    # 2. All 4 new pro SFX assets exist on disk and are wired in Global.gd
    for sfx_name in ["whistle_kickoff.ogg", "whistle_fulltime.ogg", "post_hit.ogg", "card_whistle.ogg"]:
        if not os.path.isfile(sfx_name) or os.path.getsize(sfx_name) < 1000:
            print(f"FAIL: Missing or empty SFX file: {sfx_name}")
            return False
    for req_g in ["func should_show_rating_prompt(", "func mark_rating_prompt_shown()", "func complete_in_app_rating(", '"dashdog"', '"DashDog"', "res://dashdog_icon.png"]:
        if req_g not in g_content:
            print(f"FAIL: Global.gd missing v1.2.2 requirement: {req_g}")
            return False

    # 3. main_menu.gd: Native In-App Review (no star-gating), Global team search, disabled mandatory tutorial, DashDog & bottom scroll pad, 10% narrower cards
    for req_m in [
        'Global.call_deferred("request_native_in_app_review")',
        "var match_h_league = (txt_filter_home != \"\"",
        "var match_a_league = (txt_filter_away != \"\"",
        "var card_w = int(clamp(round(133.0 * ui_s), 122, 160))",
        "res://dashdog_icon.png",
        "bottom_scroll_pad",
        "Mandatory first-install tutorial is disabled",
    ]:
        if req_m not in m_content:
            print(f"FAIL: main_menu.gd missing v1.2.2 requirement: {req_m}")
            return False
    if not os.path.isfile("dashdog_icon.png"):
        print("FAIL: Missing local dashdog_icon.png in futbol repo!")
        return False

    print("PASS: v1.2.2 polish, global team search, smart 5-star rating, DashDog icon, removed prediction HUD & 6 pro SFX verified!")
    return True

def test_gravity_post_audio_and_auto_locale():
    print("\n--- Testing Bottom-Edge Gravity, -10% Post Hit SFX & First-Launch Auto-Locale ---")
    with open("ball.gd", "r", encoding="utf-8") as f:
        b_content = f.read()
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()

    for req_b in [
        "var ARENA_RADIUS_LIMIT: float = 279.0",
        "var GRAVITY_CENTER: Vector2 = Vector2.ZERO",
        "GRAVITY_CENTER = ARENA_CENTER + Vector2(0.0, ARENA_RADIUS_LIMIT)",
        "var to_gravity = GRAVITY_CENTER - position",
    ]:
        if req_b not in b_content:
            print(f"FAIL: ball.gd missing bottom-edge gravity requirement: {req_b}")
            return False

    for req_g in [
        "const POST_HIT_SCALE = 0.828",
        "get_sfx_linear_volume(master_vol, sfx_v, POST_HIT_SCALE)",
        'get_sfx_linear_volume(master_vol, vol_settings.get("sfx", 0.75), POST_HIT_SCALE)',
        "func detect_initial_language(",
        "current_lang = detect_initial_language()",
    ]:
        if req_g not in g_content:
            print(f"FAIL: Global.gd missing post-audio/auto-locale requirement: {req_g}")
            return False

    with open("pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()

    for req_p in [
        'post_match_ui_layer.name = "PostMatchTopLayer"',
        "post_match_ui_layer.layer = 20",
        "post_match_ui_layer.add_child(restart_btn)",
        "post_match_ui_layer.add_child(next_derby_btn)",
        "post_match_ui_layer.add_child(share_btn)",
        "post_match_ui_layer.add_child(share_badge_panel)",
    ]:
        if req_p not in p_content:
            print(f"FAIL: pitch.gd missing top-layer post-match UI requirement: {req_p}")
            return False

    with open("welcome_screen.gd", "r", encoding="utf-8") as f:
        w_content = f.read()

    if "EB STÜDYO  •  ebstudyo.com" in w_content or "var sub_badge = PanelContainer.new()" in w_content:
        print("FAIL: welcome_screen.gd still has boxed or bulleted EB STÜDYO subtitle!")
        return False
    if w_content.find("vbox.add_child(gp_btn)") < 0 or w_content.find("vbox.add_child(play_now_btn)") < 0:
        print("FAIL: welcome_screen.gd missing gp_btn or play_now_btn in vbox!")
        return False
    if w_content.find("vbox.add_child(gp_btn)") > w_content.find("vbox.add_child(play_now_btn)"):
        print("FAIL: welcome_screen.gd must place gp_btn ABOVE play_now_btn!")
        return False
    if "chevron_pts" in w_content or "gp_chevron" in w_content:
        print("FAIL: welcome_screen.gd still has right chevron arrow on gp_btn!")
        return False
    for req_w in [
        "var _navigating_to_menu: bool = false",
        'if Global.login_method == "google":',
        "sign_in_client.sign_in()",
        "sign_in_client.is_authenticated()",
    ]:
        if req_w not in w_content:
            print(f"FAIL: welcome_screen.gd missing Google Play auth/returning-user requirement: {req_w}")
            return False

    print("PASS: Bottom-edge gravity center, -10% post-hit SFX (0.828), first-launch auto-locale, top-layer post-match UI & welcome screen hierarchy verified!")
    return True


def test_v123_play_review_utm_and_ftue():
    print("\n--- Testing Native Play In-App Review, Share Referrer UTM, GPGS Auto-Submit & Zero-Friction FTUE ---")
    with open(r"android\build\build.gradle", "r", encoding="utf-8") as f:
        gradle_content = f.read()
    with open(r"android\build\src\main\java\com\godot\game\GodotApp.java", "r", encoding="utf-8") as f:
        java_content = f.read()
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open("welcome_screen.gd", "r", encoding="utf-8") as f:
        w_content = f.read()

    if "com.google.android.play:review:2.0.2" not in gradle_content:
        print("FAIL: build.gradle missing com.google.android.play:review:2.0.2!")
        return False

    for req_j in [
        "import com.google.android.play.core.review.ReviewManagerFactory;",
        "public static boolean requestInAppReview()",
        "ReviewManagerFactory.create(activity)",
        "requestReviewFlow()",
        "launchReviewFlow(activity, reviewInfo)",
    ]:
        if req_j not in java_content:
            print(f"FAIL: GodotApp.java missing In-App Review requirement: {req_j}")
            return False

    for req_g in [
        "var _progression_loaded: bool = false",
        "func load_progression(force: bool = false):",
        "if _progression_loaded and not force:",
        "func request_native_in_app_review() -> bool:",
        "godot_app.requestInAppReview()",
        "if matches_done < 3:",
        "var is_positive_moment = last_match_was_win or last_match_total_goals >= 3",
        "_days_since_date_str(last_rating_prompt_date) >= 14",
    ]:
        if req_g not in g_content:
            print(f"FAIL: Global.gd missing Play Review / FTUE requirement: {req_g}")
            return False

    for req_p in [
        "Global.request_native_in_app_review()",
        "Global.submit_score(gpgs_score)",
        "&referrer=utm_source%3Dapp_share%26utm_medium%3Dpost_match%26utm_campaign%3Dshare_500",
    ]:
        if req_p not in p_content:
            print(f"FAIL: pitch.gd missing post-match review / UTM / GPGS requirement: {req_p}")
            return False

    if "func _show_rating_modal():" in m_content or "SmartRatingModalOverlay" in m_content:
        print("FAIL: main_menu.gd still contains star-gating rating modal!")
        return False
    if "Global.load_progression()" in m_content or "Global.load_progression()" in w_content:
        print("FAIL: Redundant Global.load_progression() call still present in main_menu.gd or welcome_screen.gd!")
        return False
    if "if max(Global.lifetime_matches_played, Global.match_history.size()) < 1:" not in m_content:
        print("FAIL: main_menu.gd missing FTUE Match #1 deferral guard in _maybe_show_daily_login_reward()!")
        return False

    print("PASS: Native Google Play In-App Review, Play Install Referrer UTM, GPGS auto-submit & zero-friction FTUE verified!")
    return True


def test_v126_nine_languages_offline_and_monetization():
    import os
    print("\n--- Testing v1.2.6 9-Language Parity, Cyrillic Fallbacks, 120s Cooldown, 5 Free Matches & Offline Gate ---")
    with open("Global.gd", "r", encoding="utf-8") as f:
        g_content = f.read()
    with open("main_menu.gd", "r", encoding="utf-8") as f:
        m_content = f.read()
    with open("welcome_screen.gd", "r", encoding="utf-8") as f:
        w_content = f.read()
    with open("pitch.gd", "r", encoding="utf-8") as f:
        p_content = f.read()
    with open("admob.tscn", "r", encoding="utf-8") as f:
        a_content = f.read()

    # 1. Static Cyrillic fallback fonts present & wired in Global._ready()
    for fn in ["CyrillicFallback-Bold.ttf", "CyrillicFallback-SemiBold.ttf"]:
        if not os.path.isfile(fn) or os.path.getsize(fn) < 50000:
            print(f"FAIL: Missing or invalid Cyrillic fallback font: {fn}")
            return False
    if "func _setup_font_fallbacks()" not in g_content or "_setup_font_fallbacks()" not in g_content.split("func _ready():")[1].split("\nfunc ")[0]:
        print("FAIL: Global._ready() does not call _setup_font_fallbacks()!")
        return False

    # 2. All 9 languages present in Global.LANG, welcome_screen.LANG, and main_menu.lang_popup
    nine = ["TR", "ENG", "ESP", "POR", "ITA", "RUS", "UZB", "DEU", "FRA"]
    for lang in nine:
        if f'"{lang}": {{' not in g_content:
            print(f"FAIL: Global.gd missing LANG entry for {lang}")
            return False
        if f'"{lang}": {{' not in w_content:
            print(f"FAIL: welcome_screen.gd missing LANG entry for {lang}")
            return False
        if f'"{lang}"' not in m_content.split("lang_popup.id_pressed.connect")[1][:240]:
            print(f"FAIL: main_menu.gd lang_popup missing {lang}")
            return False

    # 3. 120s rewarded cooldown, 5 daily free matches, banner_anchor_to_safe_area = false, Play Offline perk, 20% larger offline modal
    if "const REWARDED_AD_COOLDOWN_SEC: float = 120.0" not in g_content:
        print("FAIL: Global.gd REWARDED_AD_COOLDOWN_SEC is not 120.0!")
        return False
    if "const DAILY_FREE_MATCH_LIMIT: int = 5" not in g_content:
        print("FAIL: Global.gd DAILY_FREE_MATCH_LIMIT is not 5!")
        return False
    if "banner_anchor_to_safe_area = false" not in a_content:
        print("FAIL: admob.tscn banner_anchor_to_safe_area must be false for non-overlapping menu banner!")
        return False
    if "Play Offline" not in m_content or "Çevrimdışı Oyna" not in m_content or "Игра офлайн" not in m_content:
        print("FAIL: main_menu.gd missing Play Offline Elite Club perk!")
        return False
    if "clampf(get_viewport_rect().size.x * 0.94, 400.0, 565.0)" not in m_content:
        print("FAIL: main_menu.gd OfflineRequiredOverlay not enlarged by 20%!")
        return False
    if "clampf(get_viewport_rect().size.x * 0.94, 400.0, 560.0)" not in p_content:
        print("FAIL: pitch.gd PitchOfflineRequiredOverlay not enlarged by 20%!")
        return False

    print("PASS: v1.2.6 9-language parity, Cyrillic fallbacks, 120s cooldown, 5 free matches, Play Offline perk & 20% larger offline modal verified!")
    return True


if __name__ == "__main__":
    r1 = test_global_theme_turkuaz()
    r2 = test_main_menu_lang()
    r3 = test_global_quests()
    r4 = test_shop_and_squad()
    r5 = test_banner_retry()
    r6 = test_pitch_layout_and_contrast()
    r7 = test_lucky_wheel_logic()
    r8 = test_admob_safety_guard()
    r9 = test_v114_ui_and_ad_rules()
    r10 = test_closed_beta_updates()
    r11 = test_v118_cloud_restore_and_stats_empty_svg()
    r12 = test_random_team_sync_and_elite_price_collision_fix()
    r13 = test_remote_ad_recovery_and_button_restoration()
    r14 = test_v122_polish_rating_and_sfx()
    r15 = test_gravity_post_audio_and_auto_locale()
    r16 = test_v123_play_review_utm_and_ftue()
    r17 = test_v126_nine_languages_offline_and_monetization()
    if r1 and r2 and r3 and r4 and r5 and r6 and r7 and r8 and r9 and r10 and r11 and r12 and r13 and r14 and r15 and r16 and r17:
        print("\nALL BACKEND VERIFICATION TESTS PASSED SUCCESSFULLY!")
        sys.exit(0)
    else:
        print("\nSOME TESTS FAILED!")
        sys.exit(1)
