extends Control

# Captures 6 fresh v1.2.5 in-app screenshots matching the exact webfutbol gallery formula:
# 1. 05_match_fb_gs_obsidian.png (Green pitch derby: FEN vs GAL)
# 2. 07_match_psg_rma_lava.png   (European Night: PSG vs RMA, lava ball)
# 3. 01_home_match_setup.png     (Team Selection TR: GAL vs FEN)
# 4. 02_stats_career.png         (Career & Stats TR)
# 5. 06_match_bjk_ts_ice.png     (Dark Arena: BJK vs TRA, ice ball)
# 6. 04_lucky_wheel.png          (Lucky Wheel TR)

var out_dir: String = "c:/Users/egebatir/Documents/futbol/store_assets/screenshots/tr-TR"
var mode: String = "menu" # "menu" or "match"
var match_cfg: Dictionary = {}

var menu_scene := preload("res://main_menu.tscn")
var pitch_scene := preload("res://pitch.tscn")
var sub_vp: SubViewport = null
var pitch_inst: Node = null
var elapsed: float = 0.0
var target_capture_sec: float = 16.0
var captured: bool = false

func _ready():
	sub_vp = SubViewport.new()
	sub_vp.size = Vector2i(1080, 1920)
	sub_vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	sub_vp.transparent_bg = false
	add_child(sub_vp)

	for arg in OS.get_cmdline_user_args():
		if arg.begins_with("--mode="):
			mode = arg.substr("--mode=".length())
		elif arg.begins_with("--out="):
			out_dir = arg.substr("--out=".length())
		elif arg.begins_with("--cfg="):
			var cfg_path = arg.substr("--cfg=".length())
			if FileAccess.file_exists(cfg_path):
				var f = FileAccess.open(cfg_path, FileAccess.READ)
				var j = JSON.new()
				if j.parse(f.get_as_text()) == OK and typeof(j.data) == TYPE_DICTIONARY:
					match_cfg = j.data
				f.close()

	Global.is_automation_mode = true
	Global.set_premium(true)
	Global.remove_all_banners()
	Global.clear_custom_fighters()
	Global.current_lang = "TR"
	Global.tutorial_completed = true
	Global.last_tutorial_version = Global.CURRENT_GAME_VERSION
	Global.update_notice_dismissed_this_session = true
	Global.came_from_completed_match = false
	Global.vol_settings["menu_music"] = 0.0
	Global.vol_settings["music"] = 0.0
	Global.vol_settings["stadium"] = 0.0
	if is_instance_valid(Global.bg_music_player):
		Global.bg_music_player.stop()

	if mode == "menu":
		_run_menu_captures()
	else:
		_run_match_capture()

func _save_shot(filename: String) -> void:
	await RenderingServer.frame_post_draw
	var img: Image = sub_vp.get_texture().get_image()
	var full_path: String = out_dir.rstrip("/") + "/" + filename
	var err = img.save_png(full_path)
	print("[WebShot] Saved ", full_path, " err=", err, " size=", img.get_width(), "x", img.get_height())

func _hide_dev_buttons(node: Node) -> void:
	for child in node.get_children():
		if child is Button:
			var up = child.text.to_upper()
			if "SPECIAL CLASHES" in up or "ÖZEL KAPIŞMA" in up or "ÖZEL KARŞILAŞMA" in up or "(PC)" in up:
				child.visible = false
		_hide_dev_buttons(child)

func _run_menu_captures() -> void:
	Global.current_theme = "Turkuaz"
	Global.ad_credits = 1850
	Global.favorite_team = "GALATA FK"
	Global.home_team_name = "GALATA FK"
	Global.away_team_name = "FENER FK"
	Global.home_selected = true
	Global.away_selected = true
	Global.match_history = [
		{"home": "GALATA FK", "away": "TRABZON FK", "home_score": 2, "away_score": 0, "home_yellow": 1, "home_red": 0, "away_yellow": 1, "away_red": 0},
		{"home": "LIVERPOOL SC", "away": "PARIS SC", "home_score": 3, "away_score": 1, "home_yellow": 0, "home_red": 0, "away_yellow": 2, "away_red": 0},
		{"home": "BARSELONA SC", "away": "R. MADRID", "home_score": 2, "away_score": 3, "home_yellow": 1, "home_red": 0, "away_yellow": 1, "away_red": 0},
		{"home": "GALATA FK", "away": "BEŞIKTAŞ FK", "home_score": 4, "away_score": 1, "home_yellow": 0, "home_red": 0, "away_yellow": 2, "away_red": 0},
		{"home": "LIVERPOOL SC", "away": "MANCHESTER C.", "home_score": 2, "away_score": 1, "home_yellow": 1, "home_red": 0, "away_yellow": 1, "away_red": 0}
	]
	Global.lifetime_matches_played = 14

	var menu_inst = menu_scene.instantiate()
	sub_vp.add_child(menu_inst)
	for _i in range(6):
		await get_tree().process_frame
	_hide_dev_buttons(menu_inst)

	# 1. Home / Team Selection (National Teams visible, GAL vs FEN selected)
	var idx_nat = menu_inst._get_league_dropdown_index_for_id("NATIONAL")
	if is_instance_valid(menu_inst.league_dropdown_home) and idx_nat >= 0:
		menu_inst.league_dropdown_home.select(idx_nat)
		Global.last_selected_league_home = idx_nat
	if is_instance_valid(menu_inst.league_dropdown_away) and idx_nat >= 0:
		menu_inst.league_dropdown_away.select(idx_nat)
		Global.last_selected_league_away = idx_nat
	menu_inst.populate_teams()
	for _i in range(6):
		await get_tree().process_frame
	await _save_shot("01_home_match_setup.png")

	# 2. Career & Stats tab (index 0)
	Global.current_theme = "Mavi"
	if menu_inst.has_method("_apply_theme"):
		menu_inst._apply_theme()
	menu_inst._switch_tab(0, true)
	for _i in range(6):
		await get_tree().process_frame
	await _save_shot("02_stats_career.png")

	# 3. Lucky Wheel modal on Shop tab (index 2)
	Global.current_theme = "Pembe"
	if not Global.THEMES.has("Pembe"):
		Global.current_theme = "Mor"
	if menu_inst.has_method("_apply_theme"):
		menu_inst._apply_theme()
	menu_inst._switch_tab(2, true)
	for _i in range(4):
		await get_tree().process_frame
	if menu_inst.has_method("_open_lucky_wheel"):
		menu_inst._open_lucky_wheel()
	for _i in range(8):
		await get_tree().process_frame
	await _save_shot("04_lucky_wheel.png")

	get_tree().quit(0)

func _run_match_capture() -> void:
	Global.home_team_name = str(match_cfg.get("home_team", "FENER FK"))
	Global.away_team_name = str(match_cfg.get("away_team", "GALATA FK"))
	Global.current_theme = str(match_cfg.get("theme", "Yeşil"))
	Global.match_duration = 1
	Global.equipped_hat = "none"
	Global.active_arena_preset = str(match_cfg.get("arena_preset", ""))
	target_capture_sec = float(match_cfg.get("capture_sec", 19.0))
	seed(int(match_cfg.get("seed", 2026)))

	pitch_inst = pitch_scene.instantiate()
	sub_vp.add_child(pitch_inst)
	var bskin = str(match_cfg.get("ball_skin", "obsidian"))
	if pitch_inst.get("ball1"):
		pitch_inst.ball1.ball_skin = bskin
	if pitch_inst.get("ball2"):
		pitch_inst.ball2.ball_skin = bskin
	if pitch_inst.get("game_camera"):
		pitch_inst.game_camera.zoom = Vector2(1.0, 1.0)

func _process(delta: float) -> void:
	if mode != "match" or captured or not is_instance_valid(pitch_inst):
		return
	elapsed += delta
	if elapsed >= target_capture_sec:
		captured = true
		var fname = str(match_cfg.get("filename", "05_match_fb_gs_obsidian.png"))
		await _save_shot(fname)
		get_tree().quit(0)
