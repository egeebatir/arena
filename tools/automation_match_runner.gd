extends Control

var config_path = "res://tools/automation_config.json"
var pitch_scene = preload("res://pitch.tscn")
var pitch_inst = null
var match_mode = "regular"
var max_seconds = 45.0
var elapsed_time = 0.0
var is_quitting = false
var tracked_goal_events: Array = []
var last_goal_count: int = 0

func _ready():
	print("==================================================")
	print("[Bol Gol Automation] Starting Match Runner...")
	print("==================================================")
	
	# Rule 1: STRICTLY NO ADS - Enable Premium Mode & Automation Flag
	Global.is_automation_mode = true
	Global.set_premium(true)
	Global.remove_all_banners()

	# MUTE MENU MUSIC: Ensure main_menu.mp3 never plays during recording
	if is_instance_valid(Global.bg_music_player):
		Global.bg_music_player.stop()
		Global.bg_music_player.volume_db = -80.0
	Global.vol_settings["menu_music"] = 0.0
	# Enhanced Audio Dynamics for High-CTR Shorts
	Global.vol_settings["collision"] = 0.05
	Global.vol_settings["music"] = 1.0       # Max goal celebration & music
	Global.vol_settings["stadium"] = 0.65     # Enhanced stadium crowd roar
	
	# Load automation configuration
	var home_team = "GALATA FK"
	var away_team = "FENER FK"
	var home_stars = ["Victor Osimhen", "Mauro Icardi", "Lucas Torreira"]
	var away_stars = ["Edin Dzeko", "Dusan Tadic", "Fred"]
	var target_lang = "TR"
	
	if FileAccess.file_exists(config_path):
		var file = FileAccess.open(config_path, FileAccess.READ)
		var json_str = file.get_as_text()
		file.close()
		var json = JSON.new()
		var parse_err = json.parse(json_str)
		if parse_err == OK and typeof(json.data) == TYPE_DICTIONARY:
			var d = json.data
			home_team = d.get("home_team", home_team)
			away_team = d.get("away_team", away_team)
			home_stars = d.get("home_stars", home_stars)
			away_stars = d.get("away_stars", away_stars)
			match_mode = d.get("mode", "regular")
			max_seconds = float(d.get("max_seconds", 45.0))
			target_lang = d.get("lang", "TR")
			print("[Bol Gol Automation] Config loaded successfully:")
			print("  Home: ", home_team, " Stars: ", home_stars)
			print("  Away: ", away_team, " Stars: ", away_stars)
			print("  Mode: ", match_mode, " Lang: ", target_lang)

	# Rule: Set Language (TR, ENG, ESP)
	Global.current_lang = target_lang

	# Rule 2: Configure 3 Star Players for Scorer Announcements
	Global.home_team_name = home_team
	Global.away_team_name = away_team
	
	var home_dict = {}
	for i in range(home_stars.size()):
		home_dict["p" + str(i + 1)] = home_stars[i]
	Global.custom_player_names[home_team] = home_dict
	
	var away_dict = {}
	for i in range(away_stars.size()):
		away_dict["p" + str(i + 1)] = away_stars[i]
	Global.custom_player_names[away_team] = away_dict

	# Rule 3: Normal match duration (1 = 36s normal duration)
	Global.match_duration = 1
	
	# Rule 4: Visual Variety - Random Theme & Random Ball Skins
	Global.equipped_hat = "none"
	var available_themes = Global.THEMES.keys()
	if available_themes.size() > 0:
		Global.current_theme = available_themes[randi() % available_themes.size()]
	
	# Instance the pitch
	pitch_inst = pitch_scene.instantiate()
	add_child(pitch_inst)

	# Dynamic realistic added time (governed by match excitement & simulation events)
	
	var available_skins = ["default", "gold", "neon", "chrome", "lava", "ice"]
	if pitch_inst.get("ball1"):
		pitch_inst.ball1.ball_skin = available_skins[randi() % available_skins.size()]
	if pitch_inst.get("ball2"):
		pitch_inst.ball2.ball_skin = available_skins[randi() % available_skins.size()]

	# Rule: Exact mobile phone proportions (1.0x native scale)
	if pitch_inst.get("game_camera"):
		pitch_inst.game_camera.zoom = Vector2(1.0, 1.0)

	print("[Bol Gol Automation] Pitch instantiated! Safe top margin, theme: ", Global.current_theme)

func _process(delta: float):
	if is_quitting or not pitch_inst:
		return

	elapsed_time += delta

	# Track real-time video timestamps for each goal event as it occurs
	var raw_events = pitch_inst.get("goal_events")
	if typeof(raw_events) == TYPE_ARRAY and raw_events.size() > last_goal_count:
		for idx in range(last_goal_count, raw_events.size()):
			var ev = raw_events[idx]
			if typeof(ev) == TYPE_DICTIONARY:
				var ev_copy = ev.duplicate(true)
				ev_copy["video_sec"] = snapped(elapsed_time, 0.01)
				tracked_goal_events.append(ev_copy)
		last_goal_count = raw_events.size()

	# Ensure bg music stays stopped
	if is_instance_valid(Global.bg_music_player) and Global.bg_music_player.playing:
		Global.bg_music_player.stop()

	# Golden Goal mode: Only allow after at least 18s of excitement so no early cutoff
	if match_mode == "golden-goal" and elapsed_time >= 18.0:
		if pitch_inst.score1 > 0 or pitch_inst.score2 > 0:
			if pitch_inst.state != "FULLTIME":
				print("[Bol Gol Automation] Golden Goal scored! Triggering Full Time...")
				pitch_inst.state = "FULLTIME"
				pitch_inst.end_match_timer = 0

	# Natural Fulltime Check: End immediately right after the final whistle blows
	if pitch_inst.state == "FULLTIME":
		if pitch_inst.end_match_timer >= 0.35 * pitch_inst.FPS_TARGET:
			_finish_match("Match ended immediately at Full Time whistle.")
			return


	# Safety fallback timeout
	if elapsed_time >= max_seconds:
		_finish_match("Safety timeout reached (" + str(max_seconds) + "s).")

func _finish_match(reason: String):
	is_quitting = true
	var final_s1 = pitch_inst.score1 if pitch_inst else 0
	var final_s2 = pitch_inst.score2 if pitch_inst else 0
	print("==================================================")
	print("[Bol Gol Automation] " + reason)
	print("[Bol Gol Automation] Final Score: " + str(final_s1) + " - " + str(final_s2))
	print("==================================================")
	
	# Extract goal events, per-team scorers, and comeback flag from pitch_inst / Global
	var exported_events: Array = []
	if tracked_goal_events.size() > 0:
		exported_events = tracked_goal_events
	elif pitch_inst:
		var pitch_events = pitch_inst.get("goal_events")
		if typeof(pitch_events) == TYPE_ARRAY:
			exported_events = pitch_events

	var scorers_home: Array = []
	var scorers_away: Array = []
	var home_trailed = bool(pitch_inst.get("team1_trailed")) if pitch_inst else false
	var away_trailed = bool(pitch_inst.get("team2_trailed")) if pitch_inst else false

	for ev in exported_events:
		if typeof(ev) != TYPE_DICTIONARY:
			continue
		var tid = int(ev.get("team_id", 0))
		var sname = str(ev.get("scorer", "")).strip_edges()
		if tid == 1 and sname != "":
			scorers_home.append(sname)
		elif tid == 2 and sname != "":
			scorers_away.append(sname)
		var ev_s1 = int(ev.get("score1", 0))
		var ev_s2 = int(ev.get("score2", 0))
		if ev_s1 < ev_s2:
			home_trailed = true
		elif ev_s2 < ev_s1:
			away_trailed = true

	var is_comeback = (final_s1 > final_s2 and home_trailed) or (final_s2 > final_s1 and away_trailed)

	# Save match result to JSON for python pipeline post-match processing
	var result_data = {
		"home_team": Global.home_team_name,
		"away_team": Global.away_team_name,
		"home_score": final_s1,
		"away_score": final_s2,
		"elapsed_time": elapsed_time,
		"goal_events": exported_events,
		"scorers_home": scorers_home,
		"scorers_away": scorers_away,
		"is_comeback": is_comeback
	}
	var res_file = FileAccess.open("res://tools/automation_result.json", FileAccess.WRITE)
	if res_file:
		res_file.store_string(JSON.stringify(result_data))
		res_file.close()
		
	get_tree().quit(0)
