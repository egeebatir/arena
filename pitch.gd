extends Node2D

const ARENA_RADIUS = 279.0
var CENTER = Vector2.ZERO
const GOAL_WIDTH_RADIANS = 0.505
const POST_RADIUS = 4.8
const GOAL_DEPTH = 74
const INWARD_OFFSET = 30 
const ELASTICITY = 1.01 

var s1_lbl: Label
var s2_lbl: Label
var time_lbl: Label
var event_lbl: Label
var event_timer: float = 0.0
var screen_shake_timer: int = 0
var goal_cooldown_timer: float = 0.0
var intro_overlay: ColorRect
var stadium_player: AudioStreamPlayer
var game_camera: Camera2D

var goal_banner_panel: PanelContainer
var goal_banner_lbl: Label
var goal_banner_timer: float = 0.0

const PENALTY_DURATION_SEC: float = 3.0
const PENALTY_GOAL_WIDTH_MULT: float = 1.10
const PENALTY_ELASTICITY_MULT: float = 1.15
const PENALTY_PROB_FIRST_HALF: float = 0.05
const PENALTY_PROB_SECOND_HALF: float = 0.10

var penalty_bonus_active: bool = false
var penalty_timer: float = 0.0
var penalty_used_this_half: bool = false
var penalty_scheduled_this_half: bool = false
var penalty_trigger_minute: float = -1.0
var penalty_disclaimer_panel: PanelContainer
var penalty_disclaimer_lbl: Label

var abandon_btn: Button
var pause_btn: Button # YENI DURDURMA BUTONU
var is_paused: bool = false # DURUM DEĞIŞKENI

var restart_btn: Button
var next_derby_btn: Button
var share_btn: Button
var share_badge_panel: PanelContainer = null
var share_badge_lbl: Label = null
var share_badge_coin_icon: TextureRect = null
var pending_share_reward: bool = false
var share_left_app: bool = false
var share_leave_ticks_msec: int = 0
var share_toast_panel: PanelContainer = null
var main_ui_layer: CanvasLayer
var post_match_ui_layer: CanvasLayer
var match_banner_ad_id: String = ""
var post_match_reward_panel: PanelContainer = null
var post_match_reward_shown: bool = false
var pending_match_reward: Dictionary = {}
var kickoff_whistle_played: bool = false
var bottom_crowd_rect: TextureRect = null
var bottom_crowd_base_y: float = 0.0
var bottom_crowd_anim_t: float = 0.0

var t1_yellow_box: Control
var t1_red_box: Control
var t2_red_box: Control
var t2_yellow_box: Control

func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_GO_BACK_REQUEST:
		Global.play_click()
		_toggle_pause()
	elif what == NOTIFICATION_APPLICATION_PAUSED or what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		if pending_share_reward:
			share_left_app = true
	elif what == NOTIFICATION_APPLICATION_RESUMED or what == NOTIFICATION_APPLICATION_FOCUS_IN:
		if pending_share_reward and share_left_app:
			_evaluate_pending_share_reward()

const FPS_TARGET = 60
var FRAMES_PER_SIM_MINUTE = 16.0

var state = "INTRO"
var frame_counter = 0
var sim_minute = 0
var score1 = 0
var score2 = 0
var goal_angle = PI / 2.0
var goal_rotating = false
var goal_rot_speed = 0.02

var added_time_1 = 0
var added_time_2 = 0
var display_added_time = false
var halftime_timer = 0
var start_delay_timer = 0
var end_match_timer = 0
var intro_timer = 0

var team1_trailed: bool = false
var team2_trailed: bool = false
var goal_events: Array = []

var active_cards = []
var red_cards_1 = 0
var red_cards_2 = 0
var yellow_cards_1 = 0
var yellow_cards_2 = 0
var red_card_spawned_this_half = false
var yellow_cards_spawned_this_half = 0
var target_yellow_cards = 0

var particles = []
var active_theme: Dictionary

var cream = Color.WHITE
var white = Color.WHITE
var net_color = Color8(200, 200, 200)

class StaticPitch extends Node2D:
	var theme_dict: Dictionary
	var scream: Color
	var swhite: Color
	var arena_radius: float = 264.0
	var arena_preset: String = ""
	var arena_meta: Dictionary = {}

	func _draw_semicircle_poly(radius: float, start_a: float, end_a: float, steps: int = 48) -> PackedVector2Array:
		var pts = PackedVector2Array()
		pts.append(Vector2.ZERO)
		for i in range(steps + 1):
			var a = lerp(start_a, end_a, float(i) / float(steps))
			pts.append(Vector2(cos(a) * radius, sin(a) * radius))
		return pts

	func _draw_cracks(seed_offset: int, c_outer: Color, c_mid: Color, c_core: Color):
		for i in range(10):
			var ang = (TAU * float(i) / 10.0) + sin(float(i + seed_offset) * 1.7) * 0.22
			var pts = PackedVector2Array()
			var r_cur = 66.0
			pts.append(Vector2(cos(ang) * r_cur, sin(ang) * r_cur))
			for s in range(1, 5):
				r_cur += 48.0
				var jitter = sin(float(i * 7 + s * 13 + seed_offset)) * 0.11
				pts.append(Vector2(cos(ang + jitter) * min(arena_radius - 6.0, r_cur), sin(ang + jitter) * min(arena_radius - 6.0, r_cur)))
			draw_polyline(pts, c_outer, 6.0, true)
			draw_polyline(pts, c_mid, 3.0, true)
			draw_polyline(pts, c_core, 1.2, true)

	func _draw_snowflake_center():
		var col = Color(1.0, 1.0, 1.0, 0.72)
		for i in range(6):
			var a = float(i) * PI / 3.0
			var tip = Vector2(cos(a), sin(a)) * 62.0
			draw_line(Vector2.ZERO, tip, col, 3.2, true)
			var branch_base = Vector2(cos(a), sin(a)) * 38.0
			for side in [-1.0, 1.0]:
				var ba = a + side * 0.65
				draw_line(branch_base, branch_base + Vector2(cos(ba), sin(ba)) * 18.0, col, 2.2, true)
		draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color(0.85, 0.96, 1.0, 0.85), 3.5, true)
		draw_arc(Vector2.ZERO, 22, 0, TAU, 32, Color(0.55, 0.85, 1.0, 0.70), 2.5, true)

	func _draw():
		if arena_preset == "north_pole_ice":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			draw_circle(Vector2.ZERO, arena_radius * 0.78, theme_dict.pitch_2)
			draw_circle(Vector2.ZERO, arena_radius * 0.45, Color8(228, 250, 255))
			# Subtle skate arcs & icy rings
			draw_arc(Vector2(-75, -50), 92, 0.3, 2.3, 36, Color(1, 1, 1, 0.48), 2.0, true)
			draw_arc(Vector2(80, 60), 86, 3.3, 5.2, 36, Color(1, 1, 1, 0.48), 2.0, true)
			draw_line(Vector2(-arena_radius + 6, 0), Vector2(arena_radius - 6, 0), Color(0.86, 0.16, 0.16, 0.48), 3.5, true)
			_draw_snowflake_center()
			# Candy-cane 16-segment outer rim
			var segs = 16
			for i in range(segs):
				var a0 = float(i) * TAU / float(segs)
				var a1 = float(i + 1) * TAU / float(segs)
				var rcol = Color8(220, 38, 38) if (i % 2 == 0) else Color8(255, 255, 255)
				draw_arc(Vector2.ZERO, arena_radius, a0, a1, 12, rcol, 7.0, true)
			return

		if arena_preset == "volcano_lava":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			draw_circle(Vector2.ZERO, arena_radius * 0.72, theme_dict.pitch_2)
			_draw_cracks(3, Color8(168, 30, 0, 220), Color8(255, 107, 0, 240), Color8(255, 225, 105, 250))
			draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color8(255, 148, 42, 235), 4.0, true)
			draw_line(Vector2(-arena_radius + 6, 0), Vector2(arena_radius - 6, 0), Color8(255, 118, 22, 180), 3.0, true)
			draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, Color8(255, 94, 0), 7.0, true)
			draw_arc(Vector2.ZERO, arena_radius - 4.0, 0, TAU, 128, Color8(255, 215, 90, 210), 2.0, true)
			return

		if arena_preset == "volcano_glacier_split":
			var left_poly = _draw_semicircle_poly(arena_radius, PI * 0.5, PI * 1.5, 48)
			var right_poly = _draw_semicircle_poly(arena_radius, -PI * 0.5, PI * 0.5, 48)
			draw_colored_polygon(left_poly, Color8(186, 230, 250))
			draw_colored_polygon(right_poly, Color8(38, 22, 26))
			draw_arc(Vector2.ZERO, arena_radius, PI * 0.5, PI * 1.5, 64, Color8(56, 189, 248), 7.0, true)
			draw_arc(Vector2.ZERO, arena_radius, -PI * 0.5, PI * 0.5, 64, Color8(255, 94, 0), 7.0, true)
			draw_line(Vector2(0, -arena_radius + 4), Vector2(0, arena_radius - 4), Color8(255, 255, 255, 235), 5.0, true)
			draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color8(255, 248, 220, 235), 4.0, true)
			return

		if arena_preset == "cyber_neon":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			var step_g = 46.0
			for gx in range(-int(arena_radius), int(arena_radius), int(step_g)):
				var half_h = sqrt(max(0.0, arena_radius * arena_radius - float(gx * gx)))
				draw_line(Vector2(gx, -half_h), Vector2(gx, half_h), Color8(0, 240, 255, 48), 1.6, true)
			for gy in range(-int(arena_radius), int(arena_radius), int(step_g)):
				var half_w = sqrt(max(0.0, arena_radius * arena_radius - float(gy * gy)))
				draw_line(Vector2(-half_w, gy), Vector2(half_w, gy), Color8(255, 42, 133, 44), 1.6, true)
			var hex_pts = PackedVector2Array()
			for i in range(7):
				var ha = float(i) * TAU / 6.0 - PI / 6.0
				hex_pts.append(Vector2(cos(ha), sin(ha)) * 68.0)
			draw_polyline(hex_pts, Color8(0, 240, 255, 235), 4.0, true)
			draw_line(Vector2(-arena_radius + 6, 0), Vector2(arena_radius - 6, 0), Color8(255, 42, 133, 210), 3.2, true)
			draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, Color8(0, 240, 255), 6.5, true)
			draw_arc(Vector2.ZERO, arena_radius - 8.0, 0, TAU, 128, Color8(255, 42, 133, 200), 2.5, true)
			return

		if arena_preset == "retro_vintage":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			for y in range(-int(arena_radius), int(arena_radius)):
				if int(y + arena_radius) % 60 < 30:
					var x = sqrt(max(0.0, arena_radius * arena_radius - float(y * y)))
					draw_line(Vector2(-x, float(y)), Vector2(x, float(y)), theme_dict.pitch_2, 1.0)
			draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, Color8(242, 230, 201), 6.0, true)
			draw_arc(Vector2.ZERO, arena_radius - 10.0, 0, TAU, 128, Color(0.95, 0.90, 0.78, 0.35), 2.0, true)
			var line_len_r = arena_radius - 6.0
			draw_line(Vector2(-line_len_r, 0), Vector2(line_len_r, 0), Color8(246, 236, 210), 3.5, true)
			draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color8(246, 236, 210), 3.5, true)
			draw_circle(Vector2.ZERO, 5.5, Color8(246, 236, 210))
			var year_lbl = str(arena_meta.get("year_label", "")).strip_edges()
			if year_lbl != "":
				var font_r = Global.custom_font
				var sz_r = 92
				var tsize = font_r.get_string_size(year_lbl, HORIZONTAL_ALIGNMENT_CENTER, -1, sz_r)
				draw_string(font_r, Vector2(-tsize.x * 0.5, 168.0), year_lbl, HORIZONTAL_ALIGNMENT_LEFT, -1, sz_r, Color(0.98, 0.92, 0.74, 0.24))
			return

		if arena_preset == "new_year_2027":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			for i in range(12):
				var sa = float(i) * TAU / 12.0
				var ea = sa + TAU / 24.0
				var ray = _draw_semicircle_poly(arena_radius - 3.0, sa, ea, 8)
				draw_colored_polygon(ray, Color(0.96, 0.77, 0.26, 0.08))
			draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, Color8(245, 197, 66), 7.5, true)
			draw_arc(Vector2.ZERO, arena_radius - 8.0, 0, TAU, 128, Color(1.0, 0.94, 0.68, 0.65), 2.2, true)
			draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color8(245, 197, 66), 4.0, true)
			draw_line(Vector2(-arena_radius + 8, 0), Vector2(arena_radius - 8, 0), Color(0.96, 0.77, 0.26, 0.55), 3.0, true)
			var font_ny = Global.custom_font
			var yr_txt = str(arena_meta.get("year_label", "2027")).strip_edges()
			if yr_txt != "":
				var tsize_ny = font_ny.get_string_size(yr_txt, HORIZONTAL_ALIGNMENT_CENTER, -1, 78)
				draw_string(font_ny, Vector2(-tsize_ny.x * 0.5, 165.0), yr_txt, HORIZONTAL_ALIGNMENT_LEFT, -1, 78, Color(0.98, 0.84, 0.38, 0.30))
			return

		if arena_preset == "boxing_ring":
			draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
			draw_circle(Vector2.ZERO, arena_radius * 0.78, theme_dict.pitch_2)
			draw_arc(Vector2.ZERO, 65, 0, TAU, 64, Color8(217, 30, 54), 4.5, true)
			draw_line(Vector2(-arena_radius + 8, 0), Vector2(arena_radius - 8, 0), Color(0.96, 0.72, 0.0, 0.55), 3.0, true)
			# Triple-rope outer ring
			draw_arc(Vector2.ZERO, arena_radius - 6.0, 0, TAU, 128, Color8(245, 245, 250), 3.0, true)
			draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, Color8(217, 30, 54), 5.0, true)
			draw_arc(Vector2.ZERO, arena_radius + 6.0, 0, TAU, 128, Color8(245, 183, 0), 3.0, true)
			for ci in range(4):
				var ca = PI * 0.25 + float(ci) * PI * 0.5
				var cp = Vector2(cos(ca), sin(ca)) * arena_radius
				var pad_c = Color8(217, 30, 54) if (ci == 0 or ci == 3) else Color8(37, 99, 235)
				draw_circle(cp, 14.0, pad_c)
				draw_arc(cp, 14.0, 0, TAU, 24, Color8(245, 183, 0), 2.5, true)
			return

		# Classic default football turf (unchanged for regular play)
		draw_circle(Vector2.ZERO, arena_radius, theme_dict.pitch_1)
		for y in range(-int(arena_radius), int(arena_radius)):
			if int(y + arena_radius) % 60 < 30:
				var x = sqrt(max(0.0, arena_radius * arena_radius - float(y * y)))
				draw_line(Vector2(-x, float(y)), Vector2(x, float(y)), theme_dict.pitch_2, 1.0)
		draw_arc(Vector2.ZERO, arena_radius, 0, TAU, 128, scream, 5.0, true)
		var line_len = arena_radius - 4.0
		draw_line(Vector2(-line_len, 0), Vector2(line_len, 0), swhite, 3.5, true)
		draw_arc(Vector2.ZERO, 65, 0, TAU, 64, swhite, 3.5, true)
		draw_circle(Vector2.ZERO, 5.0, swhite)

class ArenaAmbientFX extends Node2D:
	var preset: String = ""
	var arena_center: Vector2 = Vector2.ZERO
	var arena_radius: float = 279.0
	var screen_size: Vector2 = Vector2(860, 1529)
	var motes: Array = []
	var bursts: Array = []
	var accum_t: float = 0.0
	var redraw_acc: float = 0.0

	func setup(p_preset: String, p_center: Vector2, p_radius: float, p_screen: Vector2):
		preset = p_preset
		arena_center = p_center
		arena_radius = p_radius
		screen_size = p_screen
		motes.clear()
		var count = 34 if preset in ["north_pole_ice", "new_year_2027"] else 26
		for _i in range(count):
			motes.append({
				"x": randf_range(24.0, p_screen.x - 24.0),
				"y": randf_range(90.0, p_screen.y - 60.0),
				"sz": randf_range(2.5, 5.8),
				"spd": randf_range(26.0, 68.0),
				"phase": randf() * TAU,
				"col_idx": randi() % 3
			})
		queue_redraw()

	func trigger_goal_burst(col: Color):
		for _i in range(28):
			var a = randf() * TAU
			var sp = randf_range(120.0, 320.0)
			bursts.append({
				"pos": arena_center,
				"vel": Vector2(cos(a), sin(a)) * sp,
				"life": 1.0,
				"col": col if (randf() < 0.65) else Color8(255, 240, 175)
			})

	func _process(delta: float):
		if preset == "":
			return
		accum_t += delta
		for m in motes:
			if preset == "volcano_lava":
				m["y"] -= m["spd"] * delta
				m["x"] += sin(accum_t * 2.0 + m["phase"]) * 18.0 * delta
				if m["y"] < 90.0:
					m["y"] = screen_size.y - 40.0
			else:
				m["y"] += m["spd"] * delta
				m["x"] += sin(accum_t * 1.6 + m["phase"]) * 22.0 * delta
				if m["y"] > screen_size.y - 40.0:
					m["y"] = 90.0
					m["x"] = randf_range(24.0, screen_size.x - 24.0)
		var alive: Array = []
		for b in bursts:
			b["pos"] += b["vel"] * delta
			b["vel"] *= 0.94
			b["life"] -= delta * 1.4
			if b["life"] > 0.0:
				alive.append(b)
		bursts = alive
		redraw_acc += delta
		if redraw_acc >= 0.033:
			redraw_acc = 0.0
			queue_redraw()

	func _draw():
		if preset == "":
			return
		var confetti_cols = [Color8(245, 197, 66), Color8(255, 255, 255), Color8(56, 189, 248)]
		for m in motes:
			# Keep top QA safe zone (y < 60 logical) strictly transparent
			if m["y"] < 62.0:
				continue
			var edge_fade = clamp((m["y"] - 62.0) / 48.0, 0.0, 1.0)
			if preset == "north_pole_ice":
				draw_circle(Vector2(m["x"], m["y"]), m["sz"], Color(1, 1, 1, 0.65 * edge_fade))
			elif preset == "volcano_lava":
				draw_circle(Vector2(m["x"], m["y"]), m["sz"] * 0.9, Color(1.0, 0.52, 0.12, 0.72 * edge_fade))
			elif preset == "new_year_2027":
				var c = confetti_cols[int(m["col_idx"])]
				c.a = 0.75 * edge_fade
				draw_rect(Rect2(m["x"], m["y"], m["sz"] * 1.7, m["sz"] * 0.9), c)
			elif preset == "cyber_neon":
				var cn = Color8(0, 240, 255) if (int(m["col_idx"]) % 2 == 0) else Color8(255, 42, 133)
				cn.a = 0.45 * edge_fade
				draw_circle(Vector2(m["x"], m["y"]), m["sz"] * 0.75, cn)
			elif preset == "retro_vintage":
				draw_circle(Vector2(m["x"], m["y"]), m["sz"] * 0.55, Color(1.0, 0.94, 0.78, 0.25 * edge_fade))
		for b in bursts:
			if b["pos"].y < 62.0:
				continue
			var bc: Color = b["col"]
			bc.a = clamp(b["life"], 0.0, 1.0)
			draw_circle(b["pos"], 5.5 * bc.a, bc)

class StadiumCrowd extends Node2D:
	var home_primary: Color = Color.RED
	var home_secondary: Color = Color.WHITE
	var away_primary: Color = Color.BLUE
	var away_secondary: Color = Color.WHITE
	var arena_radius: float = 279.0
	var spectators: Array = []
	var anim_time: float = 0.0
	var redraw_timer: float = 0.0
	var cheer_team: int = 0  # 0: none, 1: home, 2: away
	var cheer_timer: float = 0.0

	func setup_crowd(h_col1: Color, h_col2: Color, a_col1: Color, a_col2: Color, radius: float):
		home_primary = h_col1
		home_secondary = h_col2
		away_primary = a_col1
		away_secondary = a_col2
		arena_radius = radius
		spectators.clear()
		
		var skin_tones = [
			Color8(255, 219, 172),
			Color8(241, 194, 125),
			Color8(224, 172, 105),
			Color8(198, 134, 66),
			Color8(141, 85, 36),
			Color8(92, 56, 24)
		]
		
		# Scaled 1.8x, placed safely beyond arena_radius + 38.0 so no pitch intrusion
		var rings = [
			{"count": 28, "base_r": arena_radius + 40.0, "jitter_r": 3.0},
			{"count": 24, "base_r": arena_radius + 68.0, "jitter_r": 4.0}
		]
		
		for r_idx in range(rings.size()):
			var ring = rings[r_idx]
			var count = ring["count"]
			var base_r = ring["base_r"]
			var jitter_r = ring["jitter_r"]
			var angle_step = TAU / float(count)
			var ring_offset = (PI / float(count)) * float(r_idx)
			
			for i in range(count):
				var base_angle = float(i) * angle_step + ring_offset
				var angle_jitter = (randf() - 0.5) * (angle_step * 0.40)
				var final_angle = base_angle + angle_jitter
				var r_dist = base_r + (randf() - 0.5) * jitter_r * 2.0
				
				var cos_a = cos(final_angle)
				var team = 0
				var jersey_col = Color.WHITE
				var secondary_col = Color8(200, 200, 200)
				
				# Stand division: Right = Home (cos_a > 0.08), Left = Away (cos_a < -0.08), Center = Buffer (|cos_a| <= 0.08)
				if cos_a > 0.08:
					team = 1 # Home end
					jersey_col = home_primary if (i % 3 != 0) else home_secondary
					secondary_col = home_secondary if (i % 3 != 0) else home_primary
				elif cos_a < -0.08:
					team = 2 # Away end
					jersey_col = away_primary if (i % 3 != 0) else away_secondary
					secondary_col = away_secondary if (i % 3 != 0) else away_primary
				else:
					team = 0 # Neutral security marshal buffer
					jersey_col = Color8(250, 210, 0) # Hi-vis security yellow vest
					secondary_col = Color8(40, 50, 65) # Dark security trousers
				
				var skin = skin_tones[randi() % skin_tones.size()]
				var sway_phase = randf() * TAU
				var sway_speed = 1.4 + randf() * 0.8
				# 1.8x enlarged spectator proportions
				var body_width = 15.5 + randf() * 2.5
				var body_height = 11.5 + randf() * 2.0
				var head_radius = 6.4 + randf() * 1.0
				
				# Props: Scarf or Waving Flag or Cap
				var prop_roll = randf()
				var has_scarf = (team != 0 and prop_roll < 0.35)
				var has_flag = (team != 0 and not has_scarf and prop_roll < 0.68)
				var has_hat = (team != 0 and randf() < 0.30)
				var flag_tilt = randf_range(-0.4, 0.4)
				
				spectators.append({
					"angle": final_angle,
					"radius": r_dist,
					"team": team,
					"jersey": jersey_col,
					"secondary": secondary_col,
					"skin": skin,
					"sway_phase": sway_phase,
					"sway_speed": sway_speed,
					"w": body_width,
					"h": body_height,
					"head_r": head_radius,
					"has_hat": has_hat,
					"has_scarf": has_scarf,
					"has_flag": has_flag,
					"flag_tilt": flag_tilt
				})
		queue_redraw()

	func _process(delta: float):
		anim_time += delta
		if cheer_timer > 0.0:
			cheer_timer = max(0.0, cheer_timer - delta)
			if cheer_timer <= 0.0:
				cheer_team = 0
			redraw_timer += delta
			# High-frequency celebration animation (~30 FPS)
			if redraw_timer >= 0.033:
				redraw_timer = 0.0
				queue_redraw()
		else:
			redraw_timer += delta
			# Throttled ambient sway animation (~11 FPS) saves over 80% CPU draw calls
			if redraw_timer >= 0.09:
				redraw_timer = 0.0
				queue_redraw()

	func trigger_cheer(team_idx: int):
		cheer_team = team_idx
		cheer_timer = 3.5
		queue_redraw()

	func _draw():
		# 1. DRAW STAND SEPARATION BARRIERS AT 12 O'CLOCK & 6 O'CLOCK
		var barrier_angles = [-PI / 2.0, PI / 2.0]
		var steel_color = Color8(130, 145, 160)
		var steel_dark = Color8(70, 80, 95)
		for b_ang in barrier_angles:
			var r_dir = Vector2(cos(b_ang), sin(b_ang))
			var t_dir = Vector2(-sin(b_ang), cos(b_ang))
			var start_p = r_dir * (arena_radius + 26.0)
			var end_p = r_dir * (arena_radius + 78.0)
			# Steel safety fence posts
			draw_line(start_p - t_dir * 10.0, end_p - t_dir * 10.0, steel_color, 2.5, true)
			draw_line(start_p + t_dir * 10.0, end_p + t_dir * 10.0, steel_color, 2.5, true)
			# Cross-bars
			for step_f in [0.2, 0.45, 0.7, 0.95]:
				var cross_mid = start_p.lerp(end_p, step_f)
				draw_line(cross_mid - t_dir * 12.0, cross_mid + t_dir * 12.0, steel_dark, 2.0, true)

		# 2. DRAW SPECTATORS
		var shadow_col = Color8(0, 0, 0, 75)
		for spec in spectators:
			var ang = spec["angle"]
			var r = spec["radius"]
			var is_cheering = (cheer_team != 0 and cheer_team == spec["team"])
			
			var ambient_sway = sin(anim_time * spec["sway_speed"] + spec["sway_phase"]) * 1.8
			var jump_y = 0.0
			var hand_up = false
			
			if is_cheering:
				var jump_cycle = fmod((anim_time * 6.5 + spec["sway_phase"]), TAU)
				jump_y = -abs(sin(jump_cycle)) * 10.0
				hand_up = true
			elif cheer_team != 0 and spec["team"] != 0 and cheer_team != spec["team"]:
				jump_y = 2.0
			
			var radial_dir = Vector2(cos(ang), sin(ang))
			var tang_dir = Vector2(-sin(ang), cos(ang))
			var base_pos = radial_dir * (r + ambient_sway)
			var pos = base_pos + Vector2(0, jump_y)
			
			# Contact shadow
			draw_circle(base_pos + Vector2(0, 4.0), spec["w"] * 0.60, shadow_col)
			
			# Body / Torso (with team jersey)
			var half_w = spec["w"] * 0.50
			var p_left = pos - tang_dir * half_w
			var p_right = pos + tang_dir * half_w
			draw_line(p_left, p_right, spec["jersey"], spec["h"], true)
			# Jersey vertical stripe accent
			if spec["team"] != 0:
				draw_line(pos - radial_dir * (spec["h"] * 0.4), pos + radial_dir * (spec["h"] * 0.4), spec["secondary"], 3.0, true)
			else:
				# Security marshal reflective stripe
				draw_line(pos - tang_dir * (half_w * 0.7), pos + tang_dir * (half_w * 0.7), Color8(230, 240, 255), 2.2, true)
			
			# Hands & Props
			if hand_up:
				var hand_col = spec["skin"]
				var left_hand = pos - tang_dir * (spec["w"] * 0.7) - radial_dir * 8.0
				var right_hand = pos + tang_dir * (spec["w"] * 0.7) - radial_dir * 8.0
				draw_circle(left_hand, 3.2, hand_col)
				draw_circle(right_hand, 3.2, hand_col)
			
			# SCARF (Atkı) - stretched overhead or held horizontally
			if spec["has_scarf"]:
				var scarf_offset = (radial_dir * -8.0) if (is_cheering or hand_up) else Vector2.ZERO
				var s_left = pos - tang_dir * (spec["w"] * 0.85) + scarf_offset
				var s_right = pos + tang_dir * (spec["w"] * 0.85) + scarf_offset
				# Scarf body in team primary and secondary stripes
				draw_line(s_left, s_right, spec["jersey"], 4.5, true)
				var s_mid1 = s_left.lerp(s_right, 0.3)
				var s_mid2 = s_left.lerp(s_right, 0.7)
				draw_line(s_mid1, s_mid2, spec["secondary"], 3.5, true)
				# Hands holding scarf
				draw_circle(s_left, 2.8, spec["skin"])
				draw_circle(s_right, 2.8, spec["skin"])
			
			# WAVING FLAG (Takım Bayrağı)
			if spec["has_flag"]:
				var pole_hand = pos + tang_dir * (spec["w"] * 0.65)
				var wave_flutter = sin(anim_time * 5.0 + spec["sway_phase"]) * 3.5
				var pole_top = pole_hand - radial_dir * (18.0 + (5.0 if is_cheering else 0.0)) + tang_dir * (spec["flag_tilt"] * 10.0)
				# Flag pole
				draw_line(pole_hand, pole_top, Color8(200, 205, 215), 2.0, true)
				draw_circle(pole_hand, 2.8, spec["skin"])
				# Flag banner cloth (bicolor polygon waving)
				var flag_w = 14.0
				var flag_h = 9.0
				var flag_dir = tang_dir * (1.0 if spec["team"] == 1 else -1.0)
				var f_c1 = pole_top
				var f_c2 = pole_top + flag_dir * flag_w + Vector2(wave_flutter, wave_flutter * 0.5)
				var f_c3 = pole_top + flag_dir * flag_w + radial_dir * flag_h + Vector2(wave_flutter * 0.7, 0)
				var f_c4 = pole_top + radial_dir * flag_h
				var flag_pts = PackedVector2Array([f_c1, f_c2, f_c3, f_c4])
				draw_colored_polygon(flag_pts, spec["jersey"])
				# Secondary color chevron/stripe on flag
				var f_half1 = f_c1.lerp(f_c2, 0.5)
				var f_half2 = f_c4.lerp(f_c3, 0.5)
				var sub_pts = PackedVector2Array([f_half1, f_c2, f_c3, f_half2])
				draw_colored_polygon(sub_pts, spec["secondary"])
			
			# Head
			var head_pos = pos - radial_dir * 2.0
			draw_circle(head_pos, spec["head_r"], spec["skin"])
			
			# Hat / Cap
			if spec["has_hat"]:
				var cap_pos = head_pos - radial_dir * 2.0
				draw_circle(cap_pos, spec["head_r"] * 0.78, spec["jersey"])
				var visor_tip = cap_pos - radial_dir * (spec["head_r"] * 0.9)
				draw_line(cap_pos, visor_tip, spec["secondary"], 2.4, true)

var static_pitch_node: StaticPitch
var stadium_crowd: StadiumCrowd
var arena_ambient_fx: ArenaAmbientFX

@onready var ball1 = $Ball1
@onready var ball2 = $Ball2

var _match_interstitial_preloaded: bool = false
var match_banner_loading: bool = false

func _ready():
	Engine.time_scale = 1.0 # Remove raw time_scale speedup/slowdown 
	_match_interstitial_preloaded = false
	match_banner_loading = false
	if is_instance_valid(Global.bg_music_player) and Global.bg_music_player.playing:
		Global.bg_music_player.stop()
	
	# Determine logical frame count per sim minute (90 min match)
	if Global.match_duration == 0:
		FRAMES_PER_SIM_MINUTE = 720.0 / 45.0 # 24s total = 12s per half. 12s * 60 FPS = 720
	elif Global.match_duration == 1:
		FRAMES_PER_SIM_MINUTE = 1080.0 / 45.0 # 36s total = 18s per half. 18s * 60 FPS = 1080
	else:
		FRAMES_PER_SIM_MINUTE = 1440.0 / 45.0 # 48s total = 24s per half. 24s * 60 FPS = 1440
		
	if Global.active_arena_preset != "" and Global.ARENA_THEMES.has(Global.active_arena_preset):
		active_theme = Global.ARENA_THEMES[Global.active_arena_preset]
		net_color = active_theme.get("net_color", net_color)
		cream = active_theme.get("rim_color", cream)
		white = active_theme.get("line_color", white)
	else:
		active_theme = Global.THEMES.get(Global.current_theme, Global.THEMES["Turkuaz"])
	
	var bg_layer = CanvasLayer.new()
	bg_layer.layer = -1 
	add_child(bg_layer)
	
	var bg_rect = TextureRect.new()
	var grad = Gradient.new()
	grad.set_color(0, active_theme.bg_top) 
	grad.set_color(1, active_theme.bg_bottom)
	
	var grad_tex = GradientTexture2D.new()
	grad_tex.gradient = grad
	grad_tex.fill_from = Vector2(0, 0)
	grad_tex.fill_to = Vector2(0, 1)
	grad_tex.width = 64
	grad_tex.height = 64
	
	bg_rect.texture = grad_tex
	bg_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg_layer.add_child(bg_rect)
	
	var screen_size = get_viewport_rect().size
	var hide_bottom_crowd = bool(Global.active_arena_meta.get("hide_bottom_crowd", false))
	if not hide_bottom_crowd:
		var crowd_canvas = CanvasLayer.new()
		crowd_canvas.name = "BottomCrowdCanvasLayer"
		crowd_canvas.layer = 2
		add_child(crowd_canvas)
		_build_bottom_crowd_backdrop(crowd_canvas, screen_size)
	# Dynamic vertical centering in available playable space:
	# Top safe boundary: bottom of header scoreboard pill + goal banner (~195px)
	# Bottom safe boundary: top of bottom AdMob banner safe zone (screen_size.y - 130px)
	var top_limit = 207.0
	var bottom_limit = screen_size.y - 130.0
	CENTER = Vector2(screen_size.x / 2.0, (top_limit + bottom_limit) / 2.0 - 58.0)

	# Transparent greyish-white stadium watermark over gradient background (underneath everything)
	var bg_watermark = Node2D.new()
	bg_watermark.draw.connect(func(): _draw_match_watermark(bg_watermark, screen_size, CENTER))
	bg_layer.add_child(bg_watermark)
	bg_watermark.queue_redraw()

	# Subtle whitish stadium halo + curved orbital team-colored pennants (underneath pitch turf & UI)
	var arena_backdrop = Node2D.new()
	arena_backdrop.position = CENTER
	arena_backdrop.z_index = -3
	arena_backdrop.draw.connect(func(): _draw_arena_backdrop(arena_backdrop))
	add_child(arena_backdrop)
	arena_backdrop.queue_redraw()
	
	static_pitch_node = StaticPitch.new()
	static_pitch_node.arena_radius = ARENA_RADIUS
	static_pitch_node.theme_dict = active_theme
	static_pitch_node.scream = cream
	static_pitch_node.swhite = white
	static_pitch_node.arena_preset = Global.active_arena_preset
	static_pitch_node.arena_meta = Global.active_arena_meta
	static_pitch_node.position = CENTER
	static_pitch_node.z_index = -1
	add_child(static_pitch_node)
	static_pitch_node.queue_redraw()

	if Global.active_arena_preset != "":
		arena_ambient_fx = ArenaAmbientFX.new()
		arena_ambient_fx.z_index = 1
		add_child(arena_ambient_fx)
		arena_ambient_fx.setup(Global.active_arena_preset, CENTER, ARENA_RADIUS, screen_size)
	
	stadium_crowd = StadiumCrowd.new()
	var h_data = Global.get_team_data(Global.home_team_name)
	var a_data = Global.get_team_data(Global.away_team_name)
	var h_cols = h_data.get("colors", [Color.RED, Color.WHITE])
	var a_cols = a_data.get("colors", [Color.BLUE, Color.WHITE])
	stadium_crowd.setup_crowd(h_cols[0], h_cols[1] if h_cols.size() > 1 else Color.WHITE, a_cols[0], a_cols[1] if a_cols.size() > 1 else Color.WHITE, ARENA_RADIUS)
	stadium_crowd.position = CENTER
	stadium_crowd.z_index = -1
	# Temporarily suspended to eliminate lag and await aesthetic overhaul
	# add_child(stadium_crowd)
	
	added_time_1 = _generate_added_time_1()
	added_time_2 = _generate_added_time_2()
	target_yellow_cards = randi_range(1, 3)
	_roll_half_penalty(1)
	
	intro_timer = int(1.0 * FPS_TARGET)
	
	stadium_player = AudioStreamPlayer.new()
	stadium_player.stream = preload("res://bol gol stadyum ses 2.mp3")
	if stadium_player.stream is AudioStreamMP3:
		stadium_player.stream.loop = true
	add_child(stadium_player)
	
	game_camera = Camera2D.new()
	game_camera.anchor_mode = Camera2D.ANCHOR_MODE_FIXED_TOP_LEFT
	add_child(game_camera)
	
	var target_vol = Global.master_vol * Global.vol_settings.get("stadium", 0.2) * 1.07
	if target_vol <= 0.01:
		stadium_player.volume_db = -80.0
	else:
		stadium_player.volume_db = linear_to_db(target_vol)

	ball1.init_ball(Global.home_team_name, CENTER, ARENA_RADIUS)
	ball2.init_ball(Global.away_team_name, CENTER, ARENA_RADIUS, ball1.position)
	setup_scoreboard()
	
	if not Global.ad_config_updated.is_connected(_on_ad_config_updated):
		Global.ad_config_updated.connect(_on_ad_config_updated)
	if not Global.network_restored.is_connected(_on_network_restored):
		Global.network_restored.connect(_on_network_restored)
	Global.remove_all_banners()
	if Global.is_banner_ads_enabled():
		_request_match_bottom_banner()

var match_banner_retry_count: int = 0

func _get_match_banner_ad_unit(admob_node: Node) -> String:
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
			if Global.MATCH_BANNER_AD_UNIT_ID != "":
				return Global.MATCH_BANNER_AD_UNIT_ID
			if admob_node.android_real_banner_id != "":
				return admob_node.android_real_banner_id
			return "ca-app-pub-7323450546679743/4717442614"
	return Global.MATCH_BANNER_AD_UNIT_ID if Global.MATCH_BANNER_AD_UNIT_ID != "" else "ca-app-pub-7323450546679743/4717442614"

func _request_match_bottom_banner():
	if not Global.is_banner_ads_enabled(): return
	if match_banner_loading or match_banner_ad_id != "": return
	var admob_node = Global.get_admob()
	if not admob_node: return
	
	match_banner_retry_count = 0
	
	# Admob.gd defines is_initialization_completed as a boolean property, not a method
	var is_inited = admob_node.get("is_initialization_completed") == true
	if not is_inited:
		if not admob_node.is_connected("initialization_completed", Callable(self, "_on_admob_ready_for_banner")):
			admob_node.connect("initialization_completed", Callable(self, "_on_admob_ready_for_banner"), CONNECT_ONE_SHOT)
		return

	match_banner_loading = true
	get_tree().create_timer(12.0).timeout.connect(func():
		if is_instance_valid(self) and match_banner_loading and match_banner_ad_id == "":
			match_banner_loading = false
	)
	await get_tree().create_timer(0.3).timeout
	if not is_inside_tree() or not Global.is_banner_ads_enabled() or match_banner_ad_id != "":
		match_banner_loading = false
		return

	if admob_node.has_signal("banner_ad_loaded"):
		for conn in admob_node.get_signal_connection_list("banner_ad_loaded"):
			var target = conn.get("callable", null)
			if target and not is_instance_valid(target.get_object()):
				admob_node.disconnect("banner_ad_loaded", target)
		if not admob_node.is_connected("banner_ad_loaded", Callable(self, "_on_banner_ad_loaded")):
			admob_node.connect("banner_ad_loaded", Callable(self, "_on_banner_ad_loaded"))

	if admob_node.has_signal("banner_ad_failed_to_load"):
		for conn in admob_node.get_signal_connection_list("banner_ad_failed_to_load"):
			var target = conn.get("callable", null)
			if target and not is_instance_valid(target.get_object()):
				admob_node.disconnect("banner_ad_failed_to_load", target)
		if not admob_node.is_connected("banner_ad_failed_to_load", Callable(self, "_on_banner_ad_failed_to_load")):
			admob_node.connect("banner_ad_failed_to_load", Callable(self, "_on_banner_ad_failed_to_load"))

	var ad_unit = _get_match_banner_ad_unit(admob_node)
	if admob_node.has_method("set_banner_position"):
		admob_node.set_banner_position(LoadAdRequest.AdPosition.BOTTOM)
	if admob_node.has_method("set_banner_size"):
		admob_node.set_banner_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
	if admob_node.has_method("set_banner_collapsible_position"):
		admob_node.set_banner_collapsible_position(LoadAdRequest.CollapsiblePosition.DISABLED)
	if admob_node.has_method("set_banner_anchor_to_safe_area"):
		admob_node.set_banner_anchor_to_safe_area(true)
	
	if admob_node.has_method("create_banner_ad_request") and admob_node.has_method("load_banner_ad"):
		var req = admob_node.create_banner_ad_request()
		req.set_ad_unit_id(ad_unit)
		req.set_ad_position(LoadAdRequest.AdPosition.BOTTOM)
		req.set_ad_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
		if req.has_method("set_collapsible_position"):
			req.set_collapsible_position(LoadAdRequest.CollapsiblePosition.DISABLED)
		if req.has_method("set_anchor_to_safe_area"):
			req.set_anchor_to_safe_area(true)
		admob_node.load_banner_ad(req)
	elif admob_node.has_method("show_banner_ad"):
		admob_node.show_banner_ad()

func _on_admob_ready_for_banner(_status = null):
	if is_inside_tree() and Global.is_banner_ads_enabled():
		_request_match_bottom_banner()

func _on_ad_config_updated(_ads_active: bool, _promo_active: bool):
	if not is_inside_tree():
		return
	if Global.is_banner_ads_enabled():
		if match_banner_ad_id == "":
			_request_match_bottom_banner()
	else:
		_clean_match_banner()

func _on_network_restored():
	if not is_inside_tree():
		return
	match_banner_retry_count = 0
	if Global.is_banner_ads_enabled() and match_banner_ad_id == "":
		_request_match_bottom_banner()

func _on_banner_ad_loaded(ad_info, _response_info = null):
	match_banner_loading = false
	var admob_node_raw = Global.admob_instance if (Global.admob_instance and is_instance_valid(Global.admob_instance)) else Global.get_node_or_null("Admob")
	var loaded_ad_id = ad_info.get_ad_id() if ad_info else ""
	if not is_inside_tree() or not Global.is_banner_ads_enabled() or get_tree().current_scene != self:
		if admob_node_raw and loaded_ad_id != "" and admob_node_raw.has_method("remove_banner_ad"):
			admob_node_raw.remove_banner_ad(loaded_ad_id)
		elif admob_node_raw and loaded_ad_id != "" and admob_node_raw.has_method("hide_banner_ad"):
			admob_node_raw.hide_banner_ad(loaded_ad_id)
		return
	var is_top = false
	if ad_info:
		if ad_info.has_method("get_load_ad_request"):
			var lreq = ad_info.get_load_ad_request()
			if lreq and lreq.has_method("get_ad_position"):
				if lreq.get_ad_position() == LoadAdRequest.AdPosition.TOP:
					is_top = true
		if not is_top and "_data" in ad_info:
			var raw_req = ad_info._data.get("load_ad_request", {})
			if raw_req is Dictionary and str(raw_req.get("ad_position", "")).to_upper() == "TOP":
				is_top = true
	if is_top:
		print("[Pitch] Rejected lingering TOP banner inside match.")
		if admob_node_raw and loaded_ad_id != "" and admob_node_raw.has_method("remove_banner_ad"):
			admob_node_raw.remove_banner_ad(loaded_ad_id)
		elif admob_node_raw and loaded_ad_id != "" and admob_node_raw.has_method("hide_banner_ad"):
			admob_node_raw.hide_banner_ad(loaded_ad_id)
		if match_banner_ad_id == "" and not match_banner_loading:
			_request_match_bottom_banner()
		return
	var admob_node = Global.get_admob()
	match_banner_retry_count = 0
	Global.mark_network_online()
	if admob_node and ad_info:
		match_banner_ad_id = loaded_ad_id
		if admob_node.has_method("show_banner_ad"):
			admob_node.show_banner_ad(match_banner_ad_id)
		Global.track_ad_event("banner", "shown", "match_bottom")
		print("[Pitch] Match bottom banner loaded & shown: ", match_banner_ad_id)

func _on_banner_ad_failed_to_load(ad_info, error_data):
	match_banner_loading = false
	var err_code = error_data.get_code() if error_data and error_data.has_method("get_code") else -1
	var err_msg = error_data.get_message() if error_data and error_data.has_method("get_message") else ""
	print("[Pitch] Match bottom banner failed to load. Code: ", err_code, " Msg: ", err_msg)
	if not is_inside_tree() or not Global.is_banner_ads_enabled() or get_tree().current_scene != self: return
	
	if match_banner_retry_count >= 3:
		print("[Pitch] Match banner retry cap reached (3). Stopping automatic retries.")
		return
	match_banner_retry_count += 1
	var delay = 10.0 if match_banner_retry_count == 1 else (30.0 if match_banner_retry_count == 2 else 60.0)
	print("[Pitch] Scheduling match banner retry #", match_banner_retry_count, " in ", delay, " seconds...")
	await get_tree().create_timer(delay).timeout
	if not is_inside_tree() or not Global.is_banner_ads_enabled() or get_tree().current_scene != self or match_banner_ad_id != "": return
	
	var admob_node = Global.get_admob()
	if admob_node and admob_node.has_method("create_banner_ad_request") and admob_node.has_method("load_banner_ad"):
		var ad_unit = _get_match_banner_ad_unit(admob_node)
		var req = admob_node.create_banner_ad_request()
		req.set_ad_unit_id(ad_unit)
		req.set_ad_position(LoadAdRequest.AdPosition.BOTTOM)
		req.set_ad_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
		if req.has_method("set_collapsible_position"):
			req.set_collapsible_position(LoadAdRequest.CollapsiblePosition.DISABLED)
		if req.has_method("set_anchor_to_safe_area"):
			req.set_anchor_to_safe_area(true)
		admob_node.load_banner_ad(req)

func _clean_match_banner():
	match_banner_loading = false
	var admob_node = Global.admob_instance if (Global.admob_instance and is_instance_valid(Global.admob_instance)) else Global.get_node_or_null("Admob")
	if admob_node:
		if admob_node.is_connected("banner_ad_loaded", Callable(self, "_on_banner_ad_loaded")):
			admob_node.disconnect("banner_ad_loaded", Callable(self, "_on_banner_ad_loaded"))
		if admob_node.is_connected("banner_ad_failed_to_load", Callable(self, "_on_banner_ad_failed_to_load")):
			admob_node.disconnect("banner_ad_failed_to_load", Callable(self, "_on_banner_ad_failed_to_load"))
		if match_banner_ad_id != "":
			if admob_node.has_method("remove_banner_ad"):
				admob_node.remove_banner_ad(match_banner_ad_id)
			elif admob_node.has_method("hide_banner_ad"):
				admob_node.hide_banner_ad(match_banner_ad_id)
		Global.remove_all_banners()
		match_banner_ad_id = ""
		if admob_node.has_method("set_banner_position"):
			admob_node.set_banner_position(LoadAdRequest.AdPosition.TOP)
		if admob_node.has_method("set_banner_size"):
			admob_node.set_banner_size(LoadAdRequest.RequestedAdSize.ADAPTIVE)
		if "banner_anchor_to_safe_area" in admob_node:
			admob_node.banner_anchor_to_safe_area = false

func _exit_tree():
	Global.cancel_pending_rewarded_autoshow()
	if Global.ad_config_updated.is_connected(_on_ad_config_updated):
		Global.ad_config_updated.disconnect(_on_ad_config_updated)
	if Global.network_restored.is_connected(_on_network_restored):
		Global.network_restored.disconnect(_on_network_restored)
	_clean_match_banner()

func get_readable_outline(c: Color) -> Color:
	var lum = 0.299 * c.r + 0.587 * c.g + 0.114 * c.b
	return Color.BLACK if lum > 0.5 else Color.WHITE

func setup_scoreboard():
	var custom_font = preload("res://Teko-Bold.ttf")
	var ui_layer = CanvasLayer.new()
	main_ui_layer = ui_layer
	add_child(ui_layer)

	post_match_ui_layer = CanvasLayer.new()
	post_match_ui_layer.name = "PostMatchTopLayer"
	post_match_ui_layer.layer = 20
	add_child(post_match_ui_layer)
	
	var top_header_margin = MarginContainer.new()
	top_header_margin.set_anchors_preset(Control.PRESET_TOP_WIDE)
	var top_m = 115 if Global.is_automation_mode else 70
	top_header_margin.add_theme_constant_override("margin_top", top_m)
	top_header_margin.add_theme_constant_override("margin_left", 16)
	top_header_margin.add_theme_constant_override("margin_right", 16)
	ui_layer.add_child(top_header_margin)
	
	var top_header_hbox = HBoxContainer.new()
	top_header_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	top_header_hbox.add_theme_constant_override("separation", 24)
	top_header_margin.add_child(top_header_hbox)
	
	# --- ÇIKIŞ BUTONU (Tightened to scoreboard, 72x72) ---
	abandon_btn = Button.new()
	abandon_btn.text = "<"
	abandon_btn.add_theme_font_override("font", custom_font)
	abandon_btn.add_theme_font_size_override("font_size", 42)
	abandon_btn.add_theme_color_override("font_color", Color.WHITE)
	var abnd_style = StyleBoxFlat.new()
	abnd_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	abnd_style.corner_radius_top_left = 18; abnd_style.corner_radius_top_right = 18
	abnd_style.corner_radius_bottom_left = 18; abnd_style.corner_radius_bottom_right = 18
	abnd_style.border_width_left = 2.0; abnd_style.border_width_top = 2.0; abnd_style.border_width_right = 2.0
	abnd_style.border_width_bottom = 4.0; abnd_style.border_color = active_theme.accent
	abnd_style.shadow_color = Color8(0, 0, 0, 140)
	abnd_style.shadow_size = 6
	abnd_style.shadow_offset = Vector2(0, 3)
	abnd_style.content_margin_left = 14; abnd_style.content_margin_right = 14
	abnd_style.content_margin_top = 8; abnd_style.content_margin_bottom = 8
	var abnd_hover = abnd_style.duplicate(); abnd_hover.bg_color = active_theme.bg_bottom.lightened(0.1)
	var abnd_pressed = abnd_style.duplicate(); abnd_pressed.border_width_bottom = 2.0; abnd_pressed.content_margin_top = 10
	abandon_btn.add_theme_stylebox_override("normal", abnd_style)
	abandon_btn.add_theme_stylebox_override("hover", abnd_hover)
	abandon_btn.add_theme_stylebox_override("pressed", abnd_pressed)
	abandon_btn.add_theme_stylebox_override("focus", abnd_style)
	abandon_btn.custom_minimum_size = Vector2(72, 72)
	abandon_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	abandon_btn.pressed.connect(func():
		Global.play_click()
		set_physics_process(false)
		set_process(false)
		Engine.time_scale = 1.0
		if is_instance_valid(ball1): ball1.velocity = Vector2.ZERO
		if is_instance_valid(ball2): ball2.velocity = Vector2.ZERO
		if state == "FULLTIME":
			Global.came_from_completed_match = true
		if is_instance_valid(stadium_player):
			stadium_player.stop()
		Global.stop_goal_music()
		if is_instance_valid(Global.bg_music_player) and not Global.bg_music_player.playing:
			Global.play_menu_music(true)
		abandon_btn.disabled = true
		_clean_match_banner()
		if state != "FULLTIME":
			Global.track_event("match_end", {
				"goals": score1 + score2,
				"early_exit": true,
				"coins": 0
			})
		if state == "FIRST_HALF" or state == "INTRO":
			Global.change_scene_with_loading("res://main_menu.tscn")
		else:
			Global.show_interstitial_ad(func():
				Engine.time_scale = 1.0
				Global.change_scene_with_loading("res://main_menu.tscn")
			)
	)
	top_header_hbox.add_child(abandon_btn)
	
	var center_cont = VBoxContainer.new()
	center_cont.alignment = BoxContainer.ALIGNMENT_CENTER
	center_cont.add_theme_constant_override("separation", -2)
	top_header_hbox.add_child(center_cont)
	
	var top_panel = PanelContainer.new()
	top_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var style = StyleBoxFlat.new()
	style.bg_color = active_theme.bg_bottom.darkened(0.28)
	style.bg_color.a = 0.94
	style.corner_radius_top_left = 22; style.corner_radius_top_right = 22
	style.corner_radius_bottom_left = 22; style.corner_radius_bottom_right = 22
	style.border_width_left = 2.0; style.border_width_right = 2.0
	style.border_width_top = 2.0; style.border_width_bottom = 4.0
	style.border_color = active_theme.accent
	style.shadow_color = Color8(0, 0, 0, 160)
	style.shadow_size = 8
	style.shadow_offset = Vector2(0, 3)
	style.content_margin_left = 28; style.content_margin_right = 28
	style.content_margin_top = 6; style.content_margin_bottom = 8
	top_panel.add_theme_stylebox_override("panel", style)
	center_cont.add_child(top_panel)
	
	var main_vbox = VBoxContainer.new()
	main_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	main_vbox.add_theme_constant_override("separation", 2)
	top_panel.add_child(main_vbox)
	
	var score_hbox = HBoxContainer.new()
	score_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	score_hbox.add_theme_constant_override("separation", 18)
	main_vbox.add_child(score_hbox)
	
	t1_yellow_box = Control.new()
	score_hbox.add_child(t1_yellow_box)
	
	var c1 = ball1.team_colors[0]
	var lum1 = c1.get_luminance()
	var t1_col = c1.lightened(0.35) if lum1 < 0.3 else (c1.darkened(0.2) if lum1 > 0.85 else c1)
	var dark_outline = Color8(12, 18, 28, 240)
	var t1_outline = dark_outline
	
	var t1 = Label.new()
	t1.text = ball1.team_short_name
	t1.add_theme_font_override("font", custom_font)
	t1.add_theme_font_size_override("font_size", 38)
	t1.add_theme_color_override("font_color", t1_col)
	t1.add_theme_color_override("font_outline_color", t1_outline)
	t1.add_theme_constant_override("outline_size", 4)
	t1.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	t1.add_theme_constant_override("shadow_offset_y", 2)
	score_hbox.add_child(t1)
	
	t1_red_box = Control.new()
	score_hbox.add_child(t1_red_box)
	
	s1_lbl = Label.new()
	s1_lbl.add_theme_font_override("font", custom_font)
	s1_lbl.add_theme_font_size_override("font_size", 48)
	s1_lbl.add_theme_color_override("font_color", t1_col)
	s1_lbl.add_theme_color_override("font_outline_color", t1_outline)
	s1_lbl.add_theme_constant_override("outline_size", 4)
	s1_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	s1_lbl.add_theme_constant_override("shadow_offset_y", 2)
	score_hbox.add_child(s1_lbl)
	
	var dash = Label.new()
	dash.text = "-"
	dash.add_theme_font_override("font", custom_font)
	dash.add_theme_font_size_override("font_size", 40)
	dash.add_theme_color_override("font_color", Color.WHITE)
	dash.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	dash.add_theme_constant_override("shadow_offset_y", 2)
	score_hbox.add_child(dash)
	
	var c2 = ball2.team_colors[0]
	var lum2 = c2.get_luminance()
	var t2_col = c2.lightened(0.35) if lum2 < 0.3 else (c2.darkened(0.2) if lum2 > 0.85 else c2)
	var t2_outline = dark_outline
	
	s2_lbl = Label.new()
	s2_lbl.add_theme_font_override("font", custom_font)
	s2_lbl.add_theme_font_size_override("font_size", 48)
	s2_lbl.add_theme_color_override("font_color", t2_col)
	s2_lbl.add_theme_color_override("font_outline_color", t2_outline)
	s2_lbl.add_theme_constant_override("outline_size", 4)
	s2_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	s2_lbl.add_theme_constant_override("shadow_offset_y", 2)
	score_hbox.add_child(s2_lbl)
	
	t2_red_box = Control.new()
	score_hbox.add_child(t2_red_box)
	
	var t2 = Label.new()
	t2.text = ball2.team_short_name
	t2.add_theme_font_override("font", custom_font)
	t2.add_theme_font_size_override("font_size", 38)
	t2.add_theme_color_override("font_color", t2_col)
	t2.add_theme_color_override("font_outline_color", t2_outline)
	t2.add_theme_constant_override("outline_size", 4)
	t2.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	t2.add_theme_constant_override("shadow_offset_y", 2)
	score_hbox.add_child(t2)
	
	t2_yellow_box = Control.new()
	score_hbox.add_child(t2_yellow_box)
	
	var time_pill = PanelContainer.new()
	time_pill.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var time_style = StyleBoxFlat.new()
	time_style.bg_color = Color(0, 0, 0, 0.45)
	time_style.corner_radius_top_left = 10; time_style.corner_radius_top_right = 10
	time_style.corner_radius_bottom_left = 10; time_style.corner_radius_bottom_right = 10
	time_style.border_width_left = 1; time_style.border_width_top = 1
	time_style.border_width_right = 1; time_style.border_width_bottom = 1
	time_style.border_color = active_theme.accent.darkened(0.25)
	time_style.content_margin_left = 16; time_style.content_margin_right = 16
	time_style.content_margin_top = 2; time_style.content_margin_bottom = 2
	time_pill.add_theme_stylebox_override("panel", time_style)
	main_vbox.add_child(time_pill)
	
	time_lbl = Label.new()
	time_lbl.add_theme_font_override("font", custom_font)
	time_lbl.add_theme_font_size_override("font_size", 24)
	time_lbl.add_theme_color_override("font_color", Color.WHITE)
	time_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	time_lbl.add_theme_constant_override("shadow_offset_y", 2)
	time_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	time_pill.add_child(time_lbl)
	
	var banner_margin = MarginContainer.new()
	banner_margin.add_theme_constant_override("margin_top", -8)
	
	goal_banner_panel = PanelContainer.new()
	goal_banner_panel.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	var g_style = StyleBoxFlat.new()
	g_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	g_style.corner_radius_bottom_left = 14; g_style.corner_radius_bottom_right = 14
	g_style.border_width_left = 1.5; g_style.border_width_right = 1.5; g_style.border_width_bottom = 2.5
	g_style.border_color = active_theme.accent
	g_style.content_margin_left = 22; g_style.content_margin_right = 22
	g_style.content_margin_top = 5; g_style.content_margin_bottom = 5
	goal_banner_panel.add_theme_stylebox_override("panel", g_style)
	
	goal_banner_lbl = Label.new()
	goal_banner_lbl.add_theme_font_override("font", custom_font)
	goal_banner_lbl.add_theme_font_size_override("font_size", 26)
	goal_banner_lbl.add_theme_color_override("font_color", Color8(255, 230, 100))
	goal_banner_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
	goal_banner_lbl.add_theme_constant_override("shadow_offset_y", 2)
	goal_banner_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	goal_banner_panel.add_child(goal_banner_lbl)
	
	goal_banner_panel.modulate.a = 0.0
	banner_margin.add_child(goal_banner_panel)
	center_cont.add_child(banner_margin)
	
	# --- DURDURMA BUTONU (Tightened to scoreboard, 72x72) ---
	pause_btn = Button.new()
	pause_btn.text = ""
	pause_btn.icon = preload("res://pauseicon.svg")
	pause_btn.expand_icon = true
	pause_btn.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
	pause_btn.add_theme_constant_override("icon_max_width", 38)
	var p_btn_style = StyleBoxFlat.new()
	p_btn_style.bg_color = active_theme.bg_bottom.darkened(0.2)
	p_btn_style.corner_radius_top_left = 18; p_btn_style.corner_radius_top_right = 18
	p_btn_style.corner_radius_bottom_left = 18; p_btn_style.corner_radius_bottom_right = 18
	p_btn_style.border_width_left = 2.0; p_btn_style.border_width_top = 2.0; p_btn_style.border_width_right = 2.0
	p_btn_style.border_width_bottom = 4.0; p_btn_style.border_color = active_theme.accent
	p_btn_style.shadow_color = Color8(0, 0, 0, 140)
	p_btn_style.shadow_size = 6
	p_btn_style.shadow_offset = Vector2(0, 3)
	p_btn_style.content_margin_left = 14; p_btn_style.content_margin_right = 14
	p_btn_style.content_margin_top = 8; p_btn_style.content_margin_bottom = 8
	var p_btn_hover = p_btn_style.duplicate(); p_btn_hover.bg_color = active_theme.bg_bottom.lightened(0.1)
	var p_btn_pressed = p_btn_style.duplicate(); p_btn_pressed.border_width_bottom = 2.0; p_btn_pressed.content_margin_top = 10
	pause_btn.add_theme_stylebox_override("normal", p_btn_style)
	pause_btn.add_theme_stylebox_override("hover", p_btn_hover)
	pause_btn.add_theme_stylebox_override("pressed", p_btn_pressed)
	pause_btn.add_theme_stylebox_override("focus", p_btn_style)
	pause_btn.custom_minimum_size = Vector2(72, 72)
	pause_btn.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pause_btn.pressed.connect(func(): Global.play_click(); _toggle_pause())
	top_header_hbox.add_child(pause_btn)
	
	event_lbl = Label.new()
	event_lbl.add_theme_font_override("font", custom_font)
	event_lbl.add_theme_font_size_override("font_size", 125)
	event_lbl.add_theme_color_override("font_color", Color.WHITE)
	event_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 230))
	event_lbl.add_theme_constant_override("shadow_offset_y", 6)
	event_lbl.add_theme_constant_override("shadow_offset_x", 0)
	event_lbl.add_theme_color_override("font_outline_color", Color.BLACK)
	event_lbl.add_theme_constant_override("outline_size", 8)
	event_lbl.custom_minimum_size = Vector2(600, 160)
	event_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	event_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	event_lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	event_lbl.pivot_offset = Vector2(300, 80)
	event_lbl.position = CENTER - event_lbl.pivot_offset
	event_lbl.modulate.a = 0.0
	ui_layer.add_child(event_lbl)
	
	intro_overlay = ColorRect.new()
	intro_overlay.color = Color8(0, 0, 0, 255)
	intro_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_layer.add_child(intro_overlay)
	
	var intro_vbox = VBoxContainer.new()
	intro_vbox.set_anchors_preset(Control.PRESET_CENTER)
	intro_vbox.grow_horizontal = Control.GROW_DIRECTION_BOTH 
	intro_vbox.grow_vertical = Control.GROW_DIRECTION_BOTH
	intro_vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	intro_overlay.add_child(intro_vbox)
	
	var intro_t1 = Label.new()
	intro_t1.text = Global.get_team_display_name(Global.home_team_name)
	intro_t1.add_theme_font_override("font", custom_font)
	intro_t1.add_theme_font_size_override("font_size", 46)
	intro_t1.add_theme_color_override("font_color", ball1.team_colors[0])
	intro_t1.add_theme_color_override("font_outline_color", Color.WHITE)
	intro_t1.add_theme_constant_override("outline_size", 4)
	intro_t1.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_vbox.add_child(intro_t1)
	
	var intro_vs = Label.new()
	intro_vs.text = "VS"
	intro_vs.add_theme_font_override("font", custom_font)
	intro_vs.add_theme_font_size_override("font_size", 60)
	intro_vs.add_theme_color_override("font_color", Color.WHITE)
	intro_vs.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_vbox.add_child(intro_vs)
	
	var intro_t2 = Label.new()
	intro_t2.text = Global.get_team_display_name(Global.away_team_name)
	intro_t2.add_theme_font_override("font", custom_font)
	intro_t2.add_theme_font_size_override("font_size", 46)
	intro_t2.add_theme_color_override("font_color", ball2.team_colors[0])
	intro_t2.add_theme_color_override("font_outline_color", Color.WHITE)
	intro_t2.add_theme_constant_override("outline_size", 4)
	intro_t2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	intro_vbox.add_child(intro_t2)

	# --- YENIDEN OYNA, YENI MAC & PAYLAS BUTONLARI (3-button zero-friction post-match bar) ---
	var lbl_replay = "TEKRAR"
	var lbl_next = "YENİ MAÇ"
	var lbl_share = "PAYLAŞ"
	if Global.current_lang == "ENG":
		lbl_replay = "REPLAY"; lbl_next = "NEW MATCH"; lbl_share = "SHARE"
	elif Global.current_lang == "ESP":
		lbl_replay = "REPETIR"; lbl_next = "NUEVO PARTIDO"; lbl_share = "COMPARTIR"
	elif Global.current_lang == "POR":
		lbl_replay = "REPETIR"; lbl_next = "NOVO JOGO"; lbl_share = "PARTILHAR"
	elif Global.current_lang == "ITA":
		lbl_replay = "RIGIOCA"; lbl_next = "NUOVA PARTITA"; lbl_share = "CONDIVIDI"
	elif Global.current_lang == "RUS":
		lbl_replay = "ПОВТОР"; lbl_next = "НОВЫЙ МАТЧ"; lbl_share = "ПОДЕЛИТЬСЯ"
	elif Global.current_lang == "UZB":
		lbl_replay = "QAYTA"; lbl_next = "YANGI O'YIN"; lbl_share = "ULASHISH"
	elif Global.current_lang == "DEU":
		lbl_replay = "NOCHMAL"; lbl_next = "NEUES SPIEL"; lbl_share = "TEILEN"
	elif Global.current_lang == "FRA":
		lbl_replay = "REJOUER"; lbl_next = "NOUVEAU"; lbl_share = "PARTAGER"

	restart_btn = Button.new()
	restart_btn.text = " " + lbl_replay
	restart_btn.icon = preload("res://replayicon.svg")
	restart_btn.expand_icon = true
	restart_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	restart_btn.add_theme_constant_override("icon_max_width", 22)
	restart_btn.add_theme_constant_override("h_separation", 6)
	restart_btn.add_theme_font_override("font", custom_font)
	restart_btn.add_theme_font_size_override("font_size", 22)
	restart_btn.add_theme_color_override("font_color", Color.WHITE)
	restart_btn.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	restart_btn.add_theme_constant_override("outline_size", 3)
	
	var rest_style = StyleBoxFlat.new()
	rest_style.bg_color = active_theme.accent
	rest_style.corner_radius_top_left = 18; rest_style.corner_radius_top_right = 18
	rest_style.corner_radius_bottom_left = 18; rest_style.corner_radius_bottom_right = 18
	rest_style.border_width_bottom = 5; rest_style.border_color = active_theme.accent.darkened(0.35)
	rest_style.shadow_color = Color8(0, 0, 0, 175)
	rest_style.shadow_size = 14
	rest_style.shadow_offset = Vector2(0, 5)
	rest_style.content_margin_top = 10; rest_style.content_margin_bottom = 10
	rest_style.content_margin_left = 10; rest_style.content_margin_right = 10
	var rest_hover = rest_style.duplicate(); rest_hover.bg_color = active_theme.accent.lightened(0.12)
	var rest_press = rest_style.duplicate(); rest_press.border_width_bottom = 0; rest_press.content_margin_top = 15
	restart_btn.add_theme_stylebox_override("normal", rest_style)
	restart_btn.add_theme_stylebox_override("hover", rest_hover)
	restart_btn.add_theme_stylebox_override("pressed", rest_press)
	restart_btn.add_theme_stylebox_override("focus", rest_style)
	
	var vp_rect_sz = get_viewport_rect().size
	var screen_w = vp_rect_sz.x
	var screen_h = vp_rect_sz.y
	var action_gap = 10.0
	var action_btn_w = clampf((screen_w - 44.0 - action_gap * 2.0) / 3.0, 118.0, 168.0)
	var action_btn_h = 62.0
	var actions_total_w = action_btn_w * 3.0 + action_gap * 2.0
	var actions_left_x = (screen_w - actions_total_w) / 2.0
	var actions_y = minf(CENTER.y + ARENA_RADIUS + 185.0, screen_h - 178.0)
	restart_btn.custom_minimum_size = Vector2(action_btn_w, action_btn_h)
	restart_btn.size = Vector2(action_btn_w, action_btn_h)
	restart_btn.position = Vector2(actions_left_x, actions_y)
	
	restart_btn.visible = false
	restart_btn.z_index = 100
	restart_btn.pressed.connect(func(): Global.play_click(); _on_restart_pressed())
	post_match_ui_layer.add_child(restart_btn)

	# --- YENI MAC (1-TAP CURATED RANDOM MATCH) BUTONU (Theme-Standardized) ---
	next_derby_btn = Button.new()
	next_derby_btn.name = "NextDerbyButton"
	next_derby_btn.text = lbl_next
	next_derby_btn.add_theme_font_override("font", custom_font)
	next_derby_btn.add_theme_font_size_override("font_size", 20 if lbl_next.length() >= 12 else 22)
	next_derby_btn.add_theme_color_override("font_color", Color.WHITE)
	next_derby_btn.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	next_derby_btn.add_theme_constant_override("outline_size", 3)
	var next_base_col = active_theme.bg_top.lightened(0.14)
	var next_style = rest_style.duplicate()
	next_style.bg_color = next_base_col
	next_style.border_color = active_theme.accent.darkened(0.20)
	next_style.border_width_left = 2; next_style.border_width_right = 2; next_style.border_width_top = 2
	var next_hover = next_style.duplicate(); next_hover.bg_color = next_base_col.lightened(0.10)
	var next_press = next_style.duplicate(); next_press.border_width_bottom = 0; next_press.content_margin_top = 15
	next_derby_btn.add_theme_stylebox_override("normal", next_style)
	next_derby_btn.add_theme_stylebox_override("hover", next_hover)
	next_derby_btn.add_theme_stylebox_override("pressed", next_press)
	next_derby_btn.add_theme_stylebox_override("focus", next_style)
	next_derby_btn.custom_minimum_size = Vector2(action_btn_w, action_btn_h)
	next_derby_btn.size = Vector2(action_btn_w, action_btn_h)
	next_derby_btn.position = Vector2(actions_left_x + action_btn_w + action_gap, actions_y)
	next_derby_btn.visible = false
	next_derby_btn.z_index = 100
	next_derby_btn.pressed.connect(func(): Global.play_click(); _on_next_derby_pressed())
	post_match_ui_layer.add_child(next_derby_btn)

	# --- PAYLAS (NATIVE SYSTEM SHARE SHEET) BUTONU ---
	share_btn = Button.new()
	share_btn.name = "ShareRewardButton"
	share_btn.text = " " + lbl_share
	if ResourceLoader.exists("res://share_icon.svg"):
		share_btn.icon = load("res://share_icon.svg")
	share_btn.expand_icon = true
	share_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
	share_btn.add_theme_constant_override("icon_max_width", 22)
	share_btn.add_theme_constant_override("h_separation", 6)
	share_btn.add_theme_font_override("font", custom_font)
	share_btn.add_theme_font_size_override("font_size", 22)
	share_btn.add_theme_color_override("font_color", Color.WHITE)
	share_btn.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	share_btn.add_theme_constant_override("outline_size", 3)
	var share_base_col = active_theme.bg_top.lightened(0.14)
	var share_style = rest_style.duplicate()
	share_style.bg_color = share_base_col
	share_style.border_color = active_theme.accent.darkened(0.20)
	share_style.border_width_left = 2; share_style.border_width_right = 2; share_style.border_width_top = 2
	var share_hover = share_style.duplicate(); share_hover.bg_color = share_base_col.lightened(0.10)
	var share_press = share_style.duplicate(); share_press.border_width_bottom = 0; share_press.content_margin_top = 15
	share_btn.add_theme_stylebox_override("normal", share_style)
	share_btn.add_theme_stylebox_override("hover", share_hover)
	share_btn.add_theme_stylebox_override("pressed", share_press)
	share_btn.add_theme_stylebox_override("focus", share_style)
	share_btn.custom_minimum_size = Vector2(action_btn_w, action_btn_h)
	share_btn.size = Vector2(action_btn_w, action_btn_h)
	share_btn.position = Vector2(actions_left_x + (action_btn_w + action_gap) * 2.0, actions_y)
	share_btn.visible = false
	share_btn.z_index = 100
	share_btn.pressed.connect(func(): Global.play_click(); _on_share_pressed())
	post_match_ui_layer.add_child(share_btn)

	# Compact non-intrusive reward / cooldown pill centered right beneath share_btn
	share_badge_panel = PanelContainer.new()
	var sb_pill = StyleBoxFlat.new()
	sb_pill.bg_color = active_theme.bg_bottom.darkened(0.45)
	sb_pill.bg_color.a = 0.92
	sb_pill.corner_radius_top_left = 10; sb_pill.corner_radius_top_right = 10
	sb_pill.corner_radius_bottom_left = 10; sb_pill.corner_radius_bottom_right = 10
	sb_pill.border_width_left = 1; sb_pill.border_width_right = 1
	sb_pill.border_width_top = 1; sb_pill.border_width_bottom = 2
	sb_pill.border_color = Color8(255, 208, 65, 230)
	sb_pill.content_margin_left = 8; sb_pill.content_margin_right = 8
	sb_pill.content_margin_top = 2; sb_pill.content_margin_bottom = 2
	share_badge_panel.add_theme_stylebox_override("panel", sb_pill)
	share_badge_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	share_badge_panel.visible = false

	var sb_hb = HBoxContainer.new()
	sb_hb.alignment = BoxContainer.ALIGNMENT_CENTER
	sb_hb.add_theme_constant_override("separation", 4)
	sb_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE
	share_badge_panel.add_child(sb_hb)

	share_badge_coin_icon = TextureRect.new()
	if ResourceLoader.exists("res://jeton_icon.svg"):
		share_badge_coin_icon.texture = load("res://jeton_icon.svg")
	share_badge_coin_icon.custom_minimum_size = Vector2(16, 16)
	share_badge_coin_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	share_badge_coin_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	share_badge_coin_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb_hb.add_child(share_badge_coin_icon)

	share_badge_lbl = Label.new()
	share_badge_lbl.add_theme_font_override("font", custom_font)
	share_badge_lbl.add_theme_font_size_override("font_size", 16)
	share_badge_lbl.add_theme_color_override("font_color", Color.WHITE)
	share_badge_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 230))
	share_badge_lbl.add_theme_constant_override("outline_size", 2)
	share_badge_lbl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sb_hb.add_child(share_badge_lbl)
	share_badge_panel.z_index = 100
	post_match_ui_layer.add_child(share_badge_panel)
	_refresh_share_badge()

	# --- COMPACT PENALTY BONUS DISCLAIMER (Positioned between the two curved team badges around pitch) ---
	penalty_disclaimer_panel = PanelContainer.new()
	var pd_style = StyleBoxFlat.new()
	pd_style.bg_color = active_theme.bg_bottom.darkened(0.35)
	pd_style.bg_color.a = 0.90
	pd_style.corner_radius_top_left = 11; pd_style.corner_radius_top_right = 11
	pd_style.corner_radius_bottom_left = 11; pd_style.corner_radius_bottom_right = 11
	pd_style.border_width_left = 1; pd_style.border_width_right = 1
	pd_style.border_width_top = 1; pd_style.border_width_bottom = 2
	pd_style.border_color = Color8(255, 205, 70, 220)
	pd_style.shadow_color = Color8(0, 0, 0, 120)
	pd_style.shadow_size = 5
	pd_style.content_margin_left = 10; pd_style.content_margin_right = 10
	pd_style.content_margin_top = 2; pd_style.content_margin_bottom = 2
	penalty_disclaimer_panel.add_theme_stylebox_override("panel", pd_style)
	penalty_disclaimer_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	penalty_disclaimer_panel.visible = false
	penalty_disclaimer_panel.modulate.a = 0.0

	var pd_hbox = HBoxContainer.new()
	pd_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	pd_hbox.add_theme_constant_override("separation", 6)
	pd_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	penalty_disclaimer_panel.add_child(pd_hbox)

	var pd_dot = Control.new()
	pd_dot.custom_minimum_size = Vector2(8, 8)
	pd_dot.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	pd_dot.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pd_dot.draw.connect(func(): pd_dot.draw_circle(Vector2(4, 4), 3.5, Color8(255, 210, 65)))
	pd_hbox.add_child(pd_dot)

	penalty_disclaimer_lbl = Label.new()
	var pen_texts = {
		"TR": "PENALTI BONUSU",
		"ENG": "PENALTY BONUS",
		"ESP": "BONO PENALTI",
		"POR": "BÓNUS PENÁLTI",
		"ITA": "BONUS RIGORE",
		"RUS": "БОНУС ПЕНАЛЬТИ",
		"UZB": "PENALTI BONUSI",
		"DEU": "ELFMETER-BONUS",
		"FRA": "BONUS PENALTY"
	}
	penalty_disclaimer_lbl.text = pen_texts.get(Global.current_lang, pen_texts["ENG"])
	penalty_disclaimer_lbl.add_theme_font_override("font", custom_font)
	penalty_disclaimer_lbl.add_theme_font_size_override("font_size", 18)
	penalty_disclaimer_lbl.add_theme_color_override("font_color", Color8(255, 228, 120))
	penalty_disclaimer_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 190))
	penalty_disclaimer_lbl.add_theme_constant_override("shadow_offset_y", 1)
	penalty_disclaimer_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	penalty_disclaimer_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	pd_hbox.add_child(penalty_disclaimer_lbl)

	ui_layer.add_child(penalty_disclaimer_panel)
	ui_layer.move_child(penalty_disclaimer_panel, 0)
	penalty_disclaimer_panel.reset_size()
	var pd_size = penalty_disclaimer_panel.get_combined_minimum_size()
	var gap_scale = clamp((CENTER.y - 210.0) / 395.0, 0.72, 1.0)
	var r_mid_gap = ARENA_RADIUS + (40.0 + 37.0) * gap_scale
	var disc_y = max(218.0, CENTER.y - r_mid_gap * 0.93 - pd_size.y * 0.5)
	penalty_disclaimer_panel.position = Vector2(CENTER.x - pd_size.x * 0.5, disc_y)

func _build_bottom_crowd_backdrop(target_layer: CanvasLayer, screen_size: Vector2):
	# Theme-independent bottom cheering crowd (whole-crowd subtle hop) + 5 GPU-waving large stadium flags
	# Spans 100% width x 1/6 screen height at bottom; lives on CanvasLayer(layer = 2) so it renders above
	# background gradients, faint watermark icons, and pitch while staying strictly below native Android AdMob banners.
	var strip_h = screen_size.y / 6.0
	var root = Control.new()
	root.name = "BottomCrowdBackdrop"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	target_layer.add_child(root)

	# Soft neutral dark vignette at bottom (harmonizes with any theme)
	var vig = TextureRect.new()
	var v_grad = Gradient.new()
	v_grad.set_color(0, Color(0.02, 0.035, 0.06, 0.0))
	v_grad.set_color(1, Color(0.02, 0.035, 0.06, 0.45))
	var v_tex = GradientTexture2D.new()
	v_tex.gradient = v_grad
	v_tex.fill_from = Vector2(0, 0)
	v_tex.fill_to = Vector2(0, 1)
	v_tex.width = 16
	v_tex.height = 64
	vig.texture = v_tex
	vig.position = Vector2(0, screen_size.y - strip_h - 40.0)
	vig.size = Vector2(screen_size.x, strip_h + 40.0)
	vig.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(vig)

	# 1. Five Large Waving Stadium Flags (GPU canvas_item shader: seamless infinite 60 FPS loop)
	var flag_tex: Texture2D = load("res://stadium_flag_single.png") if ResourceLoader.exists("res://stadium_flag_single.png") else null
	if flag_tex:
		var flag_shader = Shader.new()
		flag_shader.code = """
shader_type canvas_item;
uniform float wave_speed = 3.2;
uniform float wave_amp = 0.028;
uniform float phase_offset = 0.0;
uniform float flip_dir = 0.0;
void fragment() {
	float u_from_pole = mix(UV.x, 1.0 - UV.x, flip_dir);
	float cloth_factor = clamp((u_from_pole - 0.16) / 0.84, 0.0, 1.0);
	float dy = sin(TIME * wave_speed - cloth_factor * 4.8 + phase_offset) * wave_amp * cloth_factor;
	vec2 warped_uv = vec2(UV.x, UV.y + dy);
	if (warped_uv.y < 0.0 || warped_uv.y > 1.0) {
		COLOR = vec4(0.0);
	} else {
		COLOR = texture(TEXTURE, warped_uv) * COLOR;
	}
}
"""
		var flag_specs = [
			{"xr": 0.11, "sc": 0.72, "flip": false, "ph": 0.0, "a": 0.78},
			{"xr": 0.28, "sc": 0.64, "flip": true,  "ph": 1.3, "a": 0.72},
			{"xr": 0.50, "sc": 0.76, "flip": false, "ph": 2.6, "a": 0.82},
			{"xr": 0.73, "sc": 0.66, "flip": true,  "ph": 3.9, "a": 0.74},
			{"xr": 0.90, "sc": 0.72, "flip": false, "ph": 5.1, "a": 0.78}
		]
		var f_sz = flag_tex.get_size()
		var scale_norm = screen_size.x / 1080.0
		for fs in flag_specs:
			var f_rect = TextureRect.new()
			f_rect.texture = flag_tex
			f_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			f_rect.stretch_mode = TextureRect.STRETCH_SCALE
			f_rect.flip_h = bool(fs["flip"])
			f_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
			f_rect.modulate = Color(1.0, 1.0, 1.0, float(fs["a"]))
			var fw = f_sz.x * float(fs["sc"]) * scale_norm
			var fh = f_sz.y * float(fs["sc"]) * scale_norm
			f_rect.size = Vector2(fw, fh)
			f_rect.position = Vector2(screen_size.x * float(fs["xr"]) - fw * 0.5, screen_size.y - strip_h - fh * 0.14)
			var mat = ShaderMaterial.new()
			mat.shader = flag_shader
			mat.set_shader_parameter("wave_speed", 3.1)
			mat.set_shader_parameter("wave_amp", 0.028)
			mat.set_shader_parameter("phase_offset", float(fs["ph"]))
			mat.set_shader_parameter("flip_dir", 1.0 if bool(fs["flip"]) else 0.0)
			f_rect.material = mat
			root.add_child(f_rect)

	# 2. Detailed Nano Banana Crowd Silhouette (whole-crowd subtle seamless hop)
	var crowd_tex: Texture2D = load("res://stadium_crowd_layer.png") if ResourceLoader.exists("res://stadium_crowd_layer.png") else null
	if crowd_tex:
		var target_ch = strip_h * 0.78
		bottom_crowd_rect = TextureRect.new()
		bottom_crowd_rect.name = "BottomCrowdLayer"
		bottom_crowd_rect.texture = crowd_tex
		bottom_crowd_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		bottom_crowd_rect.stretch_mode = TextureRect.STRETCH_SCALE
		bottom_crowd_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bottom_crowd_rect.modulate = Color(1.0, 1.0, 1.0, 0.88)
		bottom_crowd_rect.size = Vector2(screen_size.x, target_ch)
		bottom_crowd_base_y = screen_size.y - target_ch + 10.0
		bottom_crowd_rect.position = Vector2(0.0, bottom_crowd_base_y)
		root.add_child(bottom_crowd_rect)

		# Subtle 12px bottom anchor strip so hop never reveals a gap at the very bottom edge
		var anchor_bar = ColorRect.new()
		anchor_bar.color = Color8(10, 15, 24, 215)
		anchor_bar.position = Vector2(0.0, screen_size.y - 12.0)
		anchor_bar.size = Vector2(screen_size.x, 14.0)
		anchor_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
		root.add_child(anchor_bar)

func _generate_added_time_1() -> int:
	var r = randf()
	if r < 0.20: return 0
	elif r < 0.40: return 1
	elif r < 0.80: return 2
	else: return 3

func _generate_added_time_2() -> int:
	var r = randf()
	if r < 0.10: return 0
	elif r < 0.20: return 1
	elif r < 0.30: return 2
	elif r < 0.40: return 3
	elif r < 0.60: return 4
	elif r < 0.80: return 5
	elif r < 0.90: return 6
	else: return 7


func _on_restart_pressed():
	Global.check_daily_reset()
	if Global.is_offline_match_blocked():
		Global.track_friction_event("offline_gate", "pitch_replay")
		_show_pitch_offline_required_dialog(func():
			if Global.consume_match_right():
				Global.record_match_network_usage()
				Global.track_event("match_start", {"source": "replay", "dur_mode": Global.match_duration})
				_reset_match_for_replay()
		)
		return
	if not Global.has_match_right():
		Global.track_friction_event("out_of_matches", "pitch_replay")
		if Global.is_rewarded_ads_enabled():
			_show_pitch_out_of_matches_rescue(func():
				if Global.consume_match_right():
					Global.record_match_network_usage()
					Global.track_event("match_start", {"source": "replay_rescue", "dur_mode": Global.match_duration})
					_reset_match_for_replay()
			)
		else:
			Global.change_scene_with_loading("res://main_menu.tscn")
		return
	if not Global.consume_match_right():
		Global.change_scene_with_loading("res://main_menu.tscn")
		return
	Global.record_match_network_usage()
	Global.track_event("match_start", {"source": "replay", "dur_mode": Global.match_duration})
	if is_instance_valid(restart_btn):
		restart_btn.disabled = true
	if is_instance_valid(next_derby_btn):
		next_derby_btn.disabled = true
	Global.show_interstitial_ad(func():
		if not is_instance_valid(self) or not is_inside_tree():
			return
		if is_instance_valid(restart_btn):
			restart_btn.disabled = false
		if is_instance_valid(next_derby_btn):
			next_derby_btn.disabled = false
		_reset_match_for_replay()
	)

func _on_next_derby_pressed():
	Global.check_daily_reset()
	if Global.is_offline_match_blocked():
		Global.track_friction_event("offline_gate", "pitch_next_derby")
		_show_pitch_offline_required_dialog(func():
			if Global.consume_match_right():
				Global.record_match_network_usage()
				var derby_off = Global.pick_next_hot_derby()
				Global.home_team_name = str(derby_off.get("home", Global.home_team_name))
				Global.away_team_name = str(derby_off.get("away", Global.away_team_name))
				Global.save_progression()
				Global.track_event("match_start", {"source": "next_derby", "dur_mode": Global.match_duration})
				Global.change_scene_with_loading("res://pitch.tscn")
		)
		return
	if not Global.has_match_right():
		Global.track_friction_event("out_of_matches", "pitch_next_derby")
		if Global.is_rewarded_ads_enabled():
			_show_pitch_out_of_matches_rescue(func():
				if Global.consume_match_right():
					Global.record_match_network_usage()
					var derby_r = Global.pick_next_hot_derby()
					Global.home_team_name = str(derby_r.get("home", Global.home_team_name))
					Global.away_team_name = str(derby_r.get("away", Global.away_team_name))
					Global.save_progression()
					Global.track_event("match_start", {"source": "next_derby_rescue", "dur_mode": Global.match_duration})
					Global.change_scene_with_loading("res://pitch.tscn")
			)
		else:
			Global.change_scene_with_loading("res://main_menu.tscn")
		return
	if not Global.consume_match_right():
		Global.change_scene_with_loading("res://main_menu.tscn")
		return
	Global.record_match_network_usage()
	Global.track_event("match_start", {"source": "next_derby", "dur_mode": Global.match_duration})
	if is_instance_valid(restart_btn):
		restart_btn.disabled = true
	if is_instance_valid(next_derby_btn):
		next_derby_btn.disabled = true
	var derby = Global.pick_next_hot_derby()
	Global.home_team_name = str(derby.get("home", Global.home_team_name))
	Global.away_team_name = str(derby.get("away", Global.away_team_name))
	Global.save_progression()
	_clean_match_banner()
	Global.show_interstitial_ad(func():
		if not is_instance_valid(self) or not is_inside_tree():
			return
		Global.change_scene_with_loading("res://pitch.tscn")
	)

func _show_pitch_out_of_matches_rescue(on_unlocked: Callable):
	var layer = post_match_ui_layer if is_instance_valid(post_match_ui_layer) else main_ui_layer
	if not is_instance_valid(layer):
		Global.change_scene_with_loading("res://main_menu.tscn")
		return
	var existing = layer.get_node_or_null("PitchRescueOverlay")
	if is_instance_valid(existing):
		existing.queue_free()
	Global.track_friction_event("pitch_rescue_shown", "out_of_matches")

	var custom_font = preload("res://Teko-Bold.ttf")
	var lang = Global.current_lang
	var coins_amt = Global.rewarded_coin_amount
	var extra_matches = max(1, int(coins_amt / Global.MATCH_TOKEN_COST))
	var title_txt = "ÜCRETSİZ MAÇ HAKKI BİTTİ"
	var desc_txt = "Kısa bir video izleyerek +%d Jeton (+%d Maç) kazan ve hemen sahaya dön!" % [coins_amt, extra_matches]
	var watch_txt = "VİDEO İZLE (+%d JETON)" % coins_amt
	var menu_txt = "ANA MENÜ"
	var wait_txt = "Reklam hazırlanıyor, tekrar dene..."
	if lang == "ENG":
		title_txt = "OUT OF FREE MATCHES"
		desc_txt = "Watch a short video to earn +%d Coins (+%d Matches) and keep playing!" % [coins_amt, extra_matches]
		watch_txt = "WATCH VIDEO (+%d COINS)" % coins_amt
		menu_txt = "MAIN MENU"
		wait_txt = "Ad is loading, try again..."
	elif lang == "ESP":
		title_txt = "SIN PARTIDOS GRATIS"
		desc_txt = "¡Mira un video corto para ganar +%d Monedas (+%d Partidos) y sigue jugando!" % [coins_amt, extra_matches]
		watch_txt = "VER VIDEO (+%d MONEDAS)" % coins_amt
		menu_txt = "MENÚ PRINCIPAL"
		wait_txt = "Cargando anuncio, reintenta..."
	elif lang == "POR":
		title_txt = "SEM PARTIDAS GRÁTIS"
		desc_txt = "Assiste a um vídeo curto para ganhar +%d Moedas (+%d Partidas) e continua a jogar!" % [coins_amt, extra_matches]
		watch_txt = "VER VÍDEO (+%d MOEDAS)" % coins_amt
		menu_txt = "MENU PRINCIPAL"
		wait_txt = "A carregar anúncio, tenta novamente..."
	elif lang == "ITA":
		title_txt = "PARTITE GRATIS ESAURITE"
		desc_txt = "Guarda un breve video per ottenere +%d Monete (+%d Partite) e continua a giocare!" % [coins_amt, extra_matches]
		watch_txt = "GUARDA VIDEO (+%d MONETE)" % coins_amt
		menu_txt = "MENU PRINCIPALE"
		wait_txt = "Caricamento annuncio, riprova..."
	elif lang == "RUS":
		title_txt = "БЕСПЛАТНЫЕ МАТЧИ ЗАКОНЧИЛИСЬ"
		desc_txt = "Посмотрите короткое видео, получите +%d монет (+%d матча) и продолжайте игру!" % [coins_amt, extra_matches]
		watch_txt = "СМОТРЕТЬ ВИДЕО (+%d МОНЕТ)" % coins_amt
		menu_txt = "ГЛАВНОЕ МЕНЮ"
		wait_txt = "Загрузка рекламы, попробуйте снова..."
	elif lang == "UZB":
		title_txt = "BEPUL O'YINLAR TUGADI"
		desc_txt = "Qisqa video ko'rib +%d tanga (+%d o'yin) oling va darhol maydonga qayting!" % [coins_amt, extra_matches]
		watch_txt = "VIDEO KO'RISH (+%d TANGA)" % coins_amt
		menu_txt = "ASOSIY MENYU"
		wait_txt = "Reklama yuklanmoqda, qayta urining..."
	elif lang == "DEU":
		title_txt = "KEINE FREISPIELE MEHR"
		desc_txt = "Schau ein kurzes Video für +%d Münzen (+%d Spiele) und spiele sofort weiter!" % [coins_amt, extra_matches]
		watch_txt = "VIDEO ANSEHEN (+%d MÜNZEN)" % coins_amt
		menu_txt = "HAUPTMENÜ"
		wait_txt = "Werbung wird geladen, erneut versuchen..."
	elif lang == "FRA":
		title_txt = "PLUS DE MATCHS GRATUITS"
		desc_txt = "Regardez une courte vidéo pour gagner +%d pièces (+%d matchs) et continuer !" % [coins_amt, extra_matches]
		watch_txt = "VOIR LA VIDÉO (+%d PIÈCES)" % coins_amt
		menu_txt = "MENU PRINCIPAL"
		wait_txt = "Chargement de la pub, réessayez..."

	var overlay = ColorRect.new()
	overlay.name = "PitchRescueOverlay"
	overlay.color = Color(0, 0, 0, 0.80)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 140
	layer.add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel = PanelContainer.new()
	var p_sb = StyleBoxFlat.new()
	p_sb.bg_color = active_theme.bg_bottom.darkened(0.24)
	p_sb.bg_color.a = 0.98
	p_sb.corner_radius_top_left = 22; p_sb.corner_radius_top_right = 22
	p_sb.corner_radius_bottom_left = 22; p_sb.corner_radius_bottom_right = 22
	p_sb.border_width_left = 2; p_sb.border_width_right = 2
	p_sb.border_width_top = 2; p_sb.border_width_bottom = 5
	p_sb.border_color = active_theme.accent
	p_sb.content_margin_left = 24; p_sb.content_margin_right = 24
	p_sb.content_margin_top = 22; p_sb.content_margin_bottom = 22
	panel.add_theme_stylebox_override("panel", p_sb)
	panel.custom_minimum_size = Vector2(minf(get_viewport_rect().size.x * 0.88, 440.0), 0)
	center.add_child(panel)

	var vbox = VBoxContainer.new()
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 14)
	panel.add_child(vbox)

	var t_lbl = Label.new()
	t_lbl.text = title_txt
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 32)
	t_lbl.add_theme_color_override("font_color", Color8(255, 220, 80))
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

	var watch_btn = Button.new()
	watch_btn.text = " " + watch_txt
	if ResourceLoader.exists("res://video.svg"):
		watch_btn.icon = load("res://video.svg")
		watch_btn.expand_icon = true
		watch_btn.add_theme_constant_override("icon_max_width", 24)
		watch_btn.add_theme_constant_override("h_separation", 8)
	watch_btn.custom_minimum_size = Vector2(0, 56)
	watch_btn.add_theme_font_override("font", custom_font)
	watch_btn.add_theme_font_size_override("font_size", 25)
	watch_btn.add_theme_color_override("font_color", Color.WHITE)
	var w_sb = StyleBoxFlat.new()
	w_sb.bg_color = Color8(34, 175, 85)
	w_sb.corner_radius_top_left = 14; w_sb.corner_radius_top_right = 14
	w_sb.corner_radius_bottom_left = 14; w_sb.corner_radius_bottom_right = 14
	w_sb.border_width_bottom = 4; w_sb.border_color = Color8(18, 110, 50)
	w_sb.content_margin_left = 16; w_sb.content_margin_right = 16
	w_sb.content_margin_top = 10; w_sb.content_margin_bottom = 10
	watch_btn.add_theme_stylebox_override("normal", w_sb)
	var w_hv = w_sb.duplicate(); w_hv.bg_color = Color8(44, 195, 98)
	var w_pr = w_sb.duplicate(); w_pr.border_width_bottom = 1; w_pr.content_margin_top = 13
	watch_btn.add_theme_stylebox_override("hover", w_hv)
	watch_btn.add_theme_stylebox_override("pressed", w_pr)
	watch_btn.add_theme_stylebox_override("focus", w_sb)
	watch_btn.pressed.connect(func():
		Global.play_click()
		watch_btn.disabled = true
		Global.show_rewarded_ad_for_reward(
			func():
				Global.ad_credits += coins_amt
				Global.save_progression()
				Global.play_reward_collect()
				Global.track_ad_event("rewarded", "earned", "pitch_rescue")
				Global.track_friction_event("pitch_rescue_accepted", "rewarded")
				if is_instance_valid(overlay):
					overlay.queue_free()
				if on_unlocked.is_valid():
					on_unlocked.call(),
			func():
				if is_instance_valid(watch_btn):
					watch_btn.disabled = false,
			func():
				Global.trigger_network_recovery_now()
				Global.track_ad_event("rewarded", "unavailable", "pitch_rescue")
				if is_instance_valid(watch_btn):
					watch_btn.text = wait_txt
					get_tree().create_timer(1.8).timeout.connect(func():
						if is_instance_valid(watch_btn):
							watch_btn.text = " " + watch_txt
							watch_btn.disabled = false
					)
		)
	)
	vbox.add_child(watch_btn)

	var menu_btn = Button.new()
	menu_btn.text = menu_txt
	menu_btn.custom_minimum_size = Vector2(0, 48)
	menu_btn.add_theme_font_override("font", custom_font)
	menu_btn.add_theme_font_size_override("font_size", 22)
	menu_btn.add_theme_color_override("font_color", Color(0.88, 0.92, 0.96))
	var m_sb = StyleBoxFlat.new()
	m_sb.bg_color = active_theme.bg_top.darkened(0.25)
	m_sb.corner_radius_top_left = 12; m_sb.corner_radius_top_right = 12
	m_sb.corner_radius_bottom_left = 12; m_sb.corner_radius_bottom_right = 12
	m_sb.border_width_bottom = 3; m_sb.border_color = active_theme.accent.darkened(0.35)
	menu_btn.add_theme_stylebox_override("normal", m_sb)
	menu_btn.add_theme_stylebox_override("hover", m_sb)
	menu_btn.add_theme_stylebox_override("pressed", m_sb)
	menu_btn.add_theme_stylebox_override("focus", m_sb)
	menu_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(overlay):
			overlay.queue_free()
		_clean_match_banner()
		Global.change_scene_with_loading("res://main_menu.tscn")
	)
	vbox.add_child(menu_btn)

func _show_pitch_offline_required_dialog(on_reconnected: Callable):
	var layer = post_match_ui_layer if is_instance_valid(post_match_ui_layer) else main_ui_layer
	if not is_instance_valid(layer):
		Global.change_scene_with_loading("res://main_menu.tscn")
		return
	var existing = layer.get_node_or_null("PitchOfflineRequiredOverlay")
	if is_instance_valid(existing):
		existing.queue_free()

	var custom_font = preload("res://Teko-Bold.ttf")
	var lang = Global.current_lang
	var title_txt = "İNTERNET BAĞLANTISI GEREKLİ"
	var desc_txt = "Çevrimdışı ücretsiz maç limitine (%d maç) ulaştın. Devam etmek için interneti aç veya Reklamsız Oyun ile her yerde çevrimdışı oyna!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
	var retry_txt = "TEKRAR DENE"
	var checking_txt = "Kontrol ediliyor..."
	var menu_txt = "ANA MENÜ"
	if lang == "ENG":
		title_txt = "INTERNET CONNECTION REQUIRED"
		desc_txt = "You've reached the offline free match limit (%d matches). Turn on internet to continue or unlock Ad-Free Game!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "TRY AGAIN"
		checking_txt = "Checking..."
		menu_txt = "MAIN MENU"
	elif lang == "ESP":
		title_txt = "CONEXIÓN A INTERNET REQUERIDA"
		desc_txt = "Alcanzaste el límite de partidos sin conexión (%d). Activa internet para seguir o desbloquea Juego Sin Anuncios." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "REINTENTAR"
		checking_txt = "Comprobando..."
		menu_txt = "MENÚ PRINCIPAL"
	elif lang == "POR":
		title_txt = "LIGAÇÃO À INTERNET NECESSÁRIA"
		desc_txt = "Atingiste o limite de jogos offline (%d). Liga a internet para continuar ou desbloqueia o Jogo Sem Anúncios." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "TENTAR NOVAMENTE"
		checking_txt = "A verificar..."
		menu_txt = "MENU PRINCIPAL"
	elif lang == "ITA":
		title_txt = "CONNESSIONE INTERNET RICHIESTA"
		desc_txt = "Hai raggiunto il limite di partite offline (%d). Attiva internet per continuare o sblocca Gioco Senza Pubblicità." % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "RIPROVA"
		checking_txt = "Controllo..."
		menu_txt = "MENU PRINCIPALE"
	elif lang == "RUS":
		title_txt = "ТРЕБУЕТСЯ ИНТЕРНЕТ"
		desc_txt = "Достигнут лимит офлайн-матчей (%d). Включите интернет или откройте режим Без рекламы для игры офлайн!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "ПОВТОРИТЬ"
		checking_txt = "Проверка..."
		menu_txt = "ГЛАВНОЕ МЕНЮ"
	elif lang == "UZB":
		title_txt = "INTERNET ALOQASI KERAK"
		desc_txt = "Oflayn bepul o'yin limiti (%d ta o'yin) tugadi. Davom etish uchun internetni yoqing yoki Reklamasiz O'yinni oching!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "QAYTA URINISH"
		checking_txt = "Tekshirilmoqda..."
		menu_txt = "ASOSIY MENYU"
	elif lang == "DEU":
		title_txt = "INTERNETVERBINDUNG ERFORDERLICH"
		desc_txt = "Offline-Freispiellimit (%d Spiele) erreicht. Aktiviere Internet oder schalte Werbefrei zum Offline-Spielen frei!" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "ERNEUT VERSUCHEN"
		checking_txt = "Wird geprüft..."
		menu_txt = "HAUPTMENÜ"
	elif lang == "FRA":
		title_txt = "CONNEXION INTERNET REQUISE"
		desc_txt = "Limite de matchs hors ligne (%d) atteinte. Activez internet ou débloquez Sans Pub pour jouer hors ligne !" % Global.OFFLINE_FREE_MATCH_ALLOWANCE
		retry_txt = "RÉESSAYER"
		checking_txt = "Vérification..."
		menu_txt = "MENU PRINCIPAL"

	var overlay = ColorRect.new()
	overlay.name = "PitchOfflineRequiredOverlay"
	overlay.color = Color(0, 0, 0, 0.84)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 148
	layer.add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x * 0.94, 400.0, 560.0), 0)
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
	t_lbl.add_theme_font_override("font", custom_font)
	t_lbl.add_theme_font_size_override("font_size", 36)
	t_lbl.add_theme_color_override("font_color", Color8(255, 220, 80))
	t_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	t_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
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
	retry_btn.custom_minimum_size = Vector2(290, 68)
	retry_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	retry_btn.add_theme_font_override("font", custom_font)
	retry_btn.add_theme_font_size_override("font_size", 30)
	retry_btn.add_theme_color_override("font_color", Color.WHITE)
	var r_sb = StyleBoxFlat.new()
	r_sb.bg_color = Color8(34, 175, 85)
	r_sb.corner_radius_top_left = 16; r_sb.corner_radius_top_right = 16
	r_sb.corner_radius_bottom_left = 16; r_sb.corner_radius_bottom_right = 16
	r_sb.border_width_bottom = 5; r_sb.border_color = Color8(18, 110, 50)
	retry_btn.add_theme_stylebox_override("normal", r_sb)
	retry_btn.add_theme_stylebox_override("hover", r_sb)
	retry_btn.add_theme_stylebox_override("pressed", r_sb)
	retry_btn.add_theme_stylebox_override("focus", r_sb)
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
				if on_reconnected.is_valid():
					on_reconnected.call()
			else:
				if is_instance_valid(retry_btn):
					retry_btn.disabled = false
					retry_btn.text = retry_txt
		)
	)
	vbox.add_child(retry_btn)

	var menu_btn = Button.new()
	menu_btn.text = menu_txt
	menu_btn.custom_minimum_size = Vector2(245, 58)
	menu_btn.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
	menu_btn.add_theme_font_override("font", custom_font)
	menu_btn.add_theme_font_size_override("font_size", 26)
	menu_btn.add_theme_color_override("font_color", Color(0.84, 0.90, 0.96))
	var m_sb = StyleBoxFlat.new()
	m_sb.bg_color = active_theme.bg_top.darkened(0.28)
	m_sb.corner_radius_top_left = 12; m_sb.corner_radius_top_right = 12
	m_sb.corner_radius_bottom_left = 12; m_sb.corner_radius_bottom_right = 12
	m_sb.border_width_bottom = 3; m_sb.border_color = active_theme.bg_top.darkened(0.50)
	menu_btn.add_theme_stylebox_override("normal", m_sb)
	menu_btn.add_theme_stylebox_override("hover", m_sb)
	menu_btn.add_theme_stylebox_override("pressed", m_sb)
	menu_btn.add_theme_stylebox_override("focus", m_sb)
	menu_btn.pressed.connect(func():
		Global.play_click()
		if is_instance_valid(overlay):
			overlay.queue_free()
		_clean_match_banner()
		Global.change_scene_with_loading("res://main_menu.tscn")
	)
	vbox.add_child(menu_btn)

func _show_pitch_notification_permission_prompt():
	var layer = post_match_ui_layer if is_instance_valid(post_match_ui_layer) else main_ui_layer
	if not is_instance_valid(layer):
		return
	if is_instance_valid(layer.get_node_or_null("PitchNotifPermissionOverlay")):
		return
	var custom_font = preload("res://Teko-Bold.ttf")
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
		desc_txt = ("Напомним за 2 часа до матча %s! Без спама, только в дни игр." % fav_disp) if has_fav else "Сообщим о главных игровых днях (до 2 раз в неделю). Без спама!"
		allow_txt = "РАЗРЕШИТЬ"
		later_txt = "НЕ СЕЙЧАС"
	elif lang == "UZB":
		title_txt = "O'YIN KUNI BILDIRISHNOMALARI"
		desc_txt = ("%s o'yinidan 2 soat oldin xabar beramiz! Spamsiz, faqat o'yin kunlari." % fav_disp) if has_fav else "Haftaning eng katta o'yin kunlarida (haftada eng ko'pi 2 marta) xabar beramiz!"
		allow_txt = "RUXSAT BERISH"
		later_txt = "HOZIR EMAS"
	elif lang == "DEU":
		title_txt = "SPIELTAG-ERINNERUNGEN"
		desc_txt = ("Wir erinnern dich 2 Std. vor dem Spiel von %s! Kein Spam, nur Spieltage." % fav_disp) if has_fav else "Wir melden uns an großen Spieltagen (max. 2x pro Woche). Kein Spam!"
		allow_txt = "ERLAUBEN"
		later_txt = "SPÄTER"
	elif lang == "FRA":
		title_txt = "ALERTES JOUR DE MATCH"
		desc_txt = ("Alerte 2h avant le match de %s ! Zéro spam, uniquement les jours de match." % fav_disp) if has_fav else "Alertes les grands jours de match (max 2 par semaine). Zéro spam !"
		allow_txt = "AUTORISER"
		later_txt = "PLUS TARD"

	var overlay = ColorRect.new()
	overlay.name = "PitchNotifPermissionOverlay"
	overlay.color = Color(0, 0, 0, 0.78)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	overlay.z_index = 145
	layer.add_child(overlay)

	var center = CenterContainer.new()
	center.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.add_child(center)

	var panel = PanelContainer.new()
	panel.custom_minimum_size = Vector2(clampf(get_viewport_rect().size.x * 0.88, 330.0, 460.0), 0)
	var p_sb = StyleBoxFlat.new()
	p_sb.bg_color = active_theme.bg_bottom.darkened(0.24)
	p_sb.bg_color.a = 0.98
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
	var a_sb = StyleBoxFlat.new()
	a_sb.bg_color = Color8(34, 175, 85)
	a_sb.corner_radius_top_left = 14; a_sb.corner_radius_top_right = 14
	a_sb.corner_radius_bottom_left = 14; a_sb.corner_radius_bottom_right = 14
	a_sb.border_width_bottom = 4; a_sb.border_color = Color8(18, 110, 50)
	allow_btn.add_theme_stylebox_override("normal", a_sb)
	allow_btn.add_theme_stylebox_override("hover", a_sb)
	allow_btn.add_theme_stylebox_override("pressed", a_sb)
	allow_btn.add_theme_stylebox_override("focus", a_sb)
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
	var l_sb = StyleBoxFlat.new()
	l_sb.bg_color = active_theme.bg_top.darkened(0.28)
	l_sb.corner_radius_top_left = 12; l_sb.corner_radius_top_right = 12
	l_sb.corner_radius_bottom_left = 12; l_sb.corner_radius_bottom_right = 12
	l_sb.border_width_bottom = 3; l_sb.border_color = active_theme.bg_top.darkened(0.50)
	later_btn.add_theme_stylebox_override("normal", l_sb)
	later_btn.add_theme_stylebox_override("hover", l_sb)
	later_btn.add_theme_stylebox_override("pressed", l_sb)
	later_btn.add_theme_stylebox_override("focus", l_sb)
	later_btn.pressed.connect(func():
		Global.play_click()
		Global.notification_permission_asked = true
		Global.save_progression(false)
		if is_instance_valid(overlay):
			overlay.queue_free()
	)
	vbox.add_child(later_btn)

func _reset_match_for_replay():
	# Reset states
	score1 = 0
	score2 = 0
	sim_minute = 0
	frame_counter = 0
	active_cards.clear()
	particles.clear()
	red_cards_1 = 0
	red_cards_2 = 0
	yellow_cards_1 = 0
	yellow_cards_2 = 0
	red_card_spawned_this_half = false
	yellow_cards_spawned_this_half = 0
	target_yellow_cards = randi_range(1, 3)
	team1_trailed = false
	team2_trailed = false
	goal_events.clear()
	display_added_time = false
	is_paused = false
	event_timer = 0.0
	screen_shake_timer = 0
	end_match_timer = 0
	goal_rotating = false
	goal_angle = PI / 2.0
	halftime_timer = 0
	goal_banner_timer = 0.0
	_end_penalty_bonus(false)
	_roll_half_penalty(1)
	if is_instance_valid(goal_banner_panel):
		goal_banner_panel.modulate.a = 0.0
	if is_instance_valid(s1_lbl): s1_lbl.text = "0"
	if is_instance_valid(s2_lbl): s2_lbl.text = "0"
	if is_instance_valid(time_lbl): time_lbl.text = "0'"
	added_time_1 = _generate_added_time_1()
	added_time_2 = _generate_added_time_2()
	
	if is_instance_valid(stadium_player):
		stadium_player.stop()
	
	Engine.time_scale = 1.0
	pause_btn.icon = preload("res://pauseicon.svg")
	
	ball1.init_ball(Global.home_team_name, CENTER, ARENA_RADIUS)
	ball2.init_ball(Global.away_team_name, CENTER, ARENA_RADIUS, ball1.position)
	
	state = "FIRST_HALF"
	_match_interstitial_preloaded = false
	start_delay_timer = int(0.5 * FPS_TARGET)
	kickoff_whistle_played = false
	update_card_ui()
	restart_btn.visible = false
	if is_instance_valid(next_derby_btn):
		next_derby_btn.visible = false
	if is_instance_valid(share_btn):
		share_btn.visible = false
	if is_instance_valid(share_badge_panel):
		share_badge_panel.visible = false
	pending_share_reward = false
	share_left_app = false
	post_match_reward_shown = false
	pending_match_reward = {}
	if is_instance_valid(post_match_reward_panel):
		post_match_reward_panel.queue_free()
		post_match_reward_panel = null

func _roll_half_penalty(half_num: int):
	penalty_used_this_half = false
	penalty_scheduled_this_half = false
	penalty_trigger_minute = -1.0
	var prob = PENALTY_PROB_FIRST_HALF if half_num == 1 else PENALTY_PROB_SECOND_HALF
	if randf() < prob:
		penalty_scheduled_this_half = true
		if half_num == 1:
			penalty_trigger_minute = randf_range(5.0, 34.0)
		else:
			penalty_trigger_minute = randf_range(50.0, 79.0)

func get_current_goal_width_radians() -> float:
	return GOAL_WIDTH_RADIANS * PENALTY_GOAL_WIDTH_MULT if penalty_bonus_active else GOAL_WIDTH_RADIANS

func _start_penalty_bonus():
	if penalty_bonus_active or penalty_used_this_half:
		return
	penalty_used_this_half = true
	penalty_scheduled_this_half = false
	penalty_bonus_active = true
	penalty_timer = PENALTY_DURATION_SEC
	if is_instance_valid(ball1):
		ball1.penalty_bonus_active = true
	if is_instance_valid(ball2):
		ball2.penalty_bonus_active = true
	if is_instance_valid(penalty_disclaimer_panel):
		penalty_disclaimer_panel.visible = true
		penalty_disclaimer_panel.modulate.a = 0.0
		var tw = create_tween()
		tw.tween_property(penalty_disclaimer_panel, "modulate:a", 1.0, 0.14)

func _end_penalty_bonus(clamp_speed: bool = false):
	var was_active = penalty_bonus_active or penalty_timer > 0.0
	penalty_bonus_active = false
	penalty_timer = 0.0
	for b in [ball1, ball2]:
		if is_instance_valid(b):
			b.penalty_bonus_active = false
			if was_active and clamp_speed and b.velocity.length() > b.SPEED * 1.18:
				b.velocity = b.velocity.normalized() * (b.SPEED * 1.12)
	if is_instance_valid(penalty_disclaimer_panel):
		penalty_disclaimer_panel.visible = false
		penalty_disclaimer_panel.modulate.a = 0.0

func _toggle_pause():
	is_paused = !is_paused
	if is_paused:
		Engine.time_scale = 0.0 # Bütün fizik/zaman akışını dondurur
		pause_btn.icon = preload("res://resumeicon.svg")
		if is_instance_valid(stadium_player):
			stadium_player.stream_paused = true
	else:
		Engine.time_scale = 1.0 # Eski hıza döndür
		pause_btn.icon = preload("res://pauseicon.svg")
		if is_instance_valid(stadium_player):
			stadium_player.stream_paused = false

func spawn_card(ctype: String):
	if goal_cooldown_timer > 0.0: return # Disable cards during goal cooldown
	var angle = randf() * TAU
	var dist = sqrt(randf()) * (ARENA_RADIUS - 60.0)
	var cpos = CENTER + Vector2(cos(angle), sin(angle)) * dist
	var cvel = Vector2(randf_range(-0.53, 0.53), randf_range(-0.53, 0.53))
	active_cards.append({
		"type": ctype,
		"pos": cpos,
		"vel": cvel,
		"life": 10 * FRAMES_PER_SIM_MINUTE,
		"blink_start": 5 * FRAMES_PER_SIM_MINUTE
	})

func create_particle(p_pos: Vector2, base_vel: Vector2, p_color: Color):
	if goal_cooldown_timer > 0.0: return # No particles during goal cooldown for performance
	var angle = randf_range(0, TAU)
	var speed = randf_range(1.33, 4.0)
	var rand_vel = Vector2(cos(angle), sin(angle)) * speed
	particles.append({
		"pos": p_pos, "vel": rand_vel + base_vel, "color": p_color,
		"life": 48.0, "fade_start": 30.0, "radius": randf_range(1.0, 3.0)
	})

func check_card_collision(c: Dictionary, ball) -> bool:
	var hw = 8.0; var hh = 12.0
	var closest_x = clamp(ball.position.x, c.pos.x - hw, c.pos.x + hw)
	var closest_y = clamp(ball.position.y, c.pos.y - hh, c.pos.y + hh)
	var dx = ball.position.x - closest_x
	var dy = ball.position.y - closest_y
	return (dx*dx + dy*dy) < (52.0 * 52.0)  

func update_card_ui():
	draw_stacked_cards(t1_yellow_box, yellow_cards_1, Color8(255, 220, 0))
	draw_stacked_cards(t1_red_box, red_cards_1, Color8(250, 10, 10))
	draw_stacked_cards(t2_red_box, red_cards_2, Color8(250, 10, 10))
	draw_stacked_cards(t2_yellow_box, yellow_cards_2, Color8(255, 220, 0))

func draw_stacked_cards(container: Control, count: int, color: Color):
	for child in container.get_children():
		container.remove_child(child)
		child.queue_free()

	if count == 0:
		container.custom_minimum_size = Vector2(0, 0)
		return

	var card_w = 16
	var card_h = 24
	var overlap_offset = 8
	
	container.custom_minimum_size = Vector2(card_w + (count - 1) * overlap_offset, card_h)
	container.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	
	for i in range(count):
		var p = Panel.new()
		var style = StyleBoxFlat.new()
		style.bg_color = color
		style.border_width_left = 1; style.border_width_top = 1
		style.border_width_right = 1; style.border_width_bottom = 1
		style.border_color = Color.WHITE
		style.corner_radius_top_left = 2; style.corner_radius_top_right = 2
		style.corner_radius_bottom_left = 2; style.corner_radius_bottom_right = 2
		style.shadow_color = Color8(0,0,0,100)
		style.shadow_size = 2
		p.add_theme_stylebox_override("panel", style)
		
		p.size = Vector2(card_w, card_h)
		p.position = Vector2(i * overlap_offset, 0) 
		container.add_child(p)

func _physics_process(delta):
	if is_paused: return # DURDURULDUYSA FIZIK IŞLEMLERINI ATLAA
	if not is_instance_valid(event_lbl) or not is_instance_valid(s1_lbl): return

	var run_physics = false
	if event_timer > 0:
		event_timer -= delta
		if event_timer < 0.4: event_lbl.modulate.a = event_timer / 0.4
		else: event_lbl.modulate.a = 1.0
	else:
		event_lbl.modulate.a = 0.0
		
	if goal_cooldown_timer > 0.0:
		goal_cooldown_timer -= delta
		
	if goal_banner_timer > 0.0:
		goal_banner_timer -= delta
		if goal_banner_timer > 4.5:
			goal_banner_panel.modulate.a = (5.0 - goal_banner_timer) / 0.5
		elif goal_banner_timer < 1.0:
			goal_banner_panel.modulate.a = goal_banner_timer
		else:
			goal_banner_panel.modulate.a = 1.0
	else:
		goal_banner_panel.modulate.a = 0.0
		
	if state == "INTRO":
		if intro_timer > 0:
			intro_timer -= 1
			intro_overlay.modulate.a = float(intro_timer) / (1.0 * FPS_TARGET)
		else:
			state = "FIRST_HALF"
			intro_overlay.visible = false
			start_delay_timer = int(0.5 * FPS_TARGET)
			
	elif state == "FIRST_HALF" or state == "SECOND_HALF":
		if start_delay_timer > 0:
			start_delay_timer -= 1
		else:
			if not kickoff_whistle_played:
				kickoff_whistle_played = true
				Global.play_whistle_kickoff()
			if is_instance_valid(stadium_player) and not stadium_player.playing:
				stadium_player.play()
			run_physics = true
			frame_counter += 1
			var total_mins_played = frame_counter / FRAMES_PER_SIM_MINUTE
			
			var half_offset = 0 if state == "FIRST_HALF" else 45
			sim_minute = half_offset + total_mins_played
			
			if not red_card_spawned_this_half and randf() < (0.015 if state == "FIRST_HALF" else 0.035) / (45.0 * 60.0) * 13.33:
				spawn_card("red")
				red_card_spawned_this_half = true
				
			if yellow_cards_spawned_this_half < target_yellow_cards and randf() < 0.15 / (45.0 * 60.0) * 13.33:
				spawn_card("yellow")
				yellow_cards_spawned_this_half += 1
			
			if penalty_bonus_active:
				penalty_timer -= delta
				if penalty_timer <= 0.0:
					_end_penalty_bonus(true)
			elif penalty_scheduled_this_half and not penalty_used_this_half and goal_cooldown_timer <= 0.0 and sim_minute >= penalty_trigger_minute:
				_start_penalty_bonus()
			
			if state == "SECOND_HALF" and sim_minute >= 75 and not _match_interstitial_preloaded and not Global.is_automation_mode:
				_match_interstitial_preloaded = true
				Global.maybe_preload_interstitial_if_due()
			
			if sim_minute >= half_offset + 45:
				display_added_time = true
				var added_t = added_time_1 if state == "FIRST_HALF" else added_time_2
				if sim_minute >= half_offset + 45 + added_t:
					_end_penalty_bonus(true)
					if state == "FIRST_HALF":
						state = "HALFTIME"
						halftime_timer = 0
						active_cards.clear()
						Global.play_whistle_kickoff()
					else:
						state = "FULLTIME"
						end_match_timer = 0
						Global.play_whistle_fulltime()
			else: display_added_time = false
					
	elif state == "HALFTIME":
		halftime_timer += 1
		if halftime_timer > 0.75 * FPS_TARGET:
			state = "SECOND_HALF"
			frame_counter = 0
			display_added_time = false
			kickoff_whistle_played = false
			red_card_spawned_this_half = false
			yellow_cards_spawned_this_half = 0
			target_yellow_cards = randi_range(1, 3)
			_roll_half_penalty(2)
			ball1.init_ball(Global.home_team_name, CENTER, ARENA_RADIUS)
			ball2.init_ball(Global.away_team_name, CENTER, ARENA_RADIUS, ball1.position)
			
	elif state == "FULLTIME":
		end_match_timer += 1
		if end_match_timer == 1:
			if not Global.is_automation_mode and not Global.has_custom_fighters():
				# Record result once on the first frame of FULLTIME
				Global.match_history.append({
					"home": Global.home_team_name,
					"away": Global.away_team_name,
					"home_score": score1,
					"away_score": score2,
					"home_yellow": yellow_cards_1,
					"home_red": red_cards_1,
					"away_yellow": yellow_cards_2,
					"away_red": red_cards_2
				})
				Global.record_match_result(
					Global.home_team_name,
					Global.away_team_name,
					score1,
					score2,
					{
						"team1_trailed": team1_trailed,
						"team2_trailed": team2_trailed,
						"is_comeback": (score1 > score2 and team1_trailed) or (score2 > score1 and team2_trailed)
					}
				)
				Global.save_stats()
				Global.increment_matches_played()
				Global.came_from_completed_match = true
				Global.last_match_total_goals = score1 + score2
				var fav_played = Global.favorite_team != "" and (Global.is_team_match(Global.home_team_name, Global.favorite_team) or Global.is_team_match(Global.away_team_name, Global.favorite_team))
				if fav_played:
					Global.last_match_was_win = (Global.is_team_match(Global.home_team_name, Global.favorite_team) and score1 > score2) or (Global.is_team_match(Global.away_team_name, Global.favorite_team) and score2 > score1)
				else:
					Global.last_match_was_win = (score1 != score2)
				
				# --- GOOGLE PLAY ACHIEVEMENTS TRIGGERS ---
				var total_matches = max(Global.lifetime_matches_played, Global.match_history.size())
				if total_matches >= 10:
					Global.unlock_achievement("TEN_MATCHES")
				if score1 > score2 or score2 > score1:
					Global.unlock_achievement("FIRST_WIN")
				if (score1 > 0 and score2 == 0) or (score2 > 0 and score1 == 0):
					Global.unlock_achievement("CLEAN_SHEET")
				if score1 >= 5 or score2 >= 5:
					Global.unlock_achievement("FIVE_GOALS")
				if score1 >= 3 or score2 >= 3:
					Global.unlock_achievement("HAT_TRICK")
				if (score1 > score2 and team1_trailed) or (score2 > score1 and team2_trailed):
					Global.unlock_achievement("COMEBACK_KING")
				if Global.favorite_team != "":
					if (Global.is_team_match(Global.home_team_name, Global.favorite_team) and score1 > score2) or (Global.is_team_match(Global.away_team_name, Global.favorite_team) and score2 > score1):
						Global.unlock_achievement("FAVORITE_CHAMPION")

				var gpgs_score = Global.recalculate_favorite_team_goals() if Global.favorite_team != "" else (score1 + score2)
				if gpgs_score > 0:
					Global.submit_score(gpgs_score)
						
				_report_match_to_server()
				if Global.favorite_team != "":
					Global.maybe_auto_sync_leaderboard(true)
				pending_match_reward = Global.award_post_match_coins(score1, score2)
				post_match_reward_shown = false
				if not Global.is_automation_mode:
					Global._analytics_session_matches += 1
					Global.track_event("match_end", {
						"goals": score1 + score2,
						"early_exit": false,
						"coins": int(pending_match_reward.get("total", 0)),
						"fav_win": bool(pending_match_reward.get("fav_win", false))
					})
					
		if not Global.is_automation_mode and not post_match_reward_shown and not pending_match_reward.is_empty() and end_match_timer > int(0.85 * FPS_TARGET):
			post_match_reward_shown = true
			_show_post_match_coin_reward(pending_match_reward)

		if end_match_timer > 2.0 * FPS_TARGET and not restart_btn.visible:
			restart_btn.visible = true
			if not Global.is_automation_mode and is_instance_valid(next_derby_btn):
				next_derby_btn.visible = true
			if not Global.is_automation_mode and is_instance_valid(share_btn):
				share_btn.visible = true
				_refresh_share_badge()
				if is_instance_valid(share_badge_panel):
					share_badge_panel.visible = true
			if not Global.is_automation_mode and Global.should_show_rating_prompt(true):
				Global.request_native_in_app_review()
			elif not Global.is_automation_mode and Global.should_prompt_notification_permission():
				get_tree().create_timer(0.9).timeout.connect(func():
					if is_instance_valid(self) and is_inside_tree() and state == "FULLTIME" and Global.should_prompt_notification_permission():
						_show_pitch_notification_permission_prompt()
				)
			
	if run_physics:
		s1_lbl.text = str(score1)
		s2_lbl.text = str(score2)
		
		var time_str = ""
		var s_min = int(sim_minute)
		if state == "FIRST_HALF": time_str = ("45+" + str(int(sim_minute - 45.0) + 1) + "'") if (display_added_time and added_time_1 > 0) else (str(s_min) + "'")
		elif state == "HALFTIME": time_str = Global.LANG[Global.current_lang]["HT"]
		elif state == "SECOND_HALF": time_str = ("90+" + str(int(sim_minute - 90.0) + 1) + "'") if (display_added_time and added_time_2 > 0) else (str(s_min) + "'")
		elif state == "FULLTIME": time_str = Global.LANG[Global.current_lang]["FT"]
		time_lbl.text = time_str
		
		if goal_rotating: goal_angle = fmod(goal_angle + goal_rot_speed, TAU)
			
		var posts = calculate_goal_posts(CENTER.x, CENTER.y, ARENA_RADIUS, goal_angle, get_current_goal_width_radians())
		
		ball1.move()
		ball2.move()
		var hit1_post = ball1.collide_post(posts.p1) or ball1.collide_post(posts.p2)
		var hit2_post = ball2.collide_post(posts.p1) or ball2.collide_post(posts.p2)
		var hit1_wall = ball1.collide_wall(CENTER, ARENA_RADIUS)
		var hit2_wall = ball2.collide_wall(CENTER, ARENA_RADIUS)
		var hit_balls = resolve_collisions(ball1, ball2)
		if hit1_post or hit2_post:
			Global.play_post_hit()
		elif hit1_wall or hit2_wall or hit_balls:
			Global.play_click()
		check_goal(ball1, 1); check_goal(ball2, 2)
		
		var ui_needs_update = false
		for i in range(active_cards.size() - 1, -1, -1):
			var c = active_cards[i]
			c.life -= 1
			if c.life <= 0:
				active_cards.remove_at(i)
				continue
			c.pos += c.vel
			if c.pos.distance_to(CENTER) > ARENA_RADIUS - 50: c.vel *= -1
			
			if check_card_collision(c, ball1):
				if c.type == "red": ball1.nerf_timer = int(2.0 * FPS_TARGET); red_cards_1 += 1
				else: ball1.yellow_nerf_timer = int(2.0 * FPS_TARGET); yellow_cards_1 += 1
				Global.play_card_whistle()
				active_cards.remove_at(i)
				ui_needs_update = true
				continue
			if check_card_collision(c, ball2):
				if c.type == "red": ball2.nerf_timer = int(2.0 * FPS_TARGET); red_cards_2 += 1
				else: ball2.yellow_nerf_timer = int(2.0 * FPS_TARGET); yellow_cards_2 += 1
				Global.play_card_whistle()
				active_cards.remove_at(i)
				ui_needs_update = true
				continue
				
		if ui_needs_update: update_card_ui()

		for i in range(particles.size() - 1, -1, -1):
			var p = particles[i]
			p.pos += p.vel
			p.life -= 1.0
			if p.life <= 0: particles.remove_at(i)
			
	queue_redraw()
	ball1.queue_redraw()
	ball2.queue_redraw()

	if is_instance_valid(bottom_crowd_rect):
		bottom_crowd_anim_t += delta
		var hop_amp = 13.0 if goal_banner_timer > 0 else 8.5
		bottom_crowd_rect.position.y = bottom_crowd_base_y - absf(sin(bottom_crowd_anim_t * 3.1)) * hop_amp

	if Global.shake_enabled and screen_shake_timer > 0:
		var shake_intensity = int((float(screen_shake_timer) / 22.0) * 12.0)
		game_camera.offset = Vector2(randf_range(-shake_intensity, shake_intensity), randf_range(-shake_intensity, shake_intensity))
		screen_shake_timer -= 1
	else:
		game_camera.offset = Vector2.ZERO

func resolve_collisions(b1, b2) -> bool:
	var d = b2.position - b1.position
	var dist = d.length()
	var combined_r = b1.BALL_RADIUS + b2.BALL_RADIUS
	
	if dist < combined_r:
		if dist == 0: dist = 0.1
		var n = d.normalized() if dist > 0.001 else Vector2(1, 0)
		var overlap = combined_r - dist
		var total_mass = b1.mass + b2.mass
		var m1_ratio = b2.mass / total_mass
		var m2_ratio = b1.mass / total_mass
		
		b1.position -= n * overlap * m1_ratio
		b2.position += n * overlap * m2_ratio
		
		var rx = b2.velocity.x - b1.velocity.x
		var ry = b2.velocity.y - b1.velocity.y
		var vel_along_normal = rx * n.x + ry * n.y
		
		if vel_along_normal > 0: return false
		
		var cur_elasticity = ELASTICITY * (PENALTY_ELASTICITY_MULT if penalty_bonus_active else 1.0)
		var j = -(1.0 + cur_elasticity) * vel_along_normal
		j /= (1.0 / b1.mass + 1.0 / b2.mass)
		var impulse_x = j * n.x; var impulse_y = j * n.y
		b1.velocity.x -= impulse_x / b1.mass; b1.velocity.y -= impulse_y / b1.mass
		b2.velocity.x += impulse_x / b2.mass; b2.velocity.y += impulse_y / b2.mass
		
		var hit_pos = b1.position + n * b1.BALL_RADIUS
		for _i in range(5): create_particle(hit_pos, -n * 4.0, b1.team_colors[randi() % b1.team_colors.size()])
		for _i in range(5): create_particle(hit_pos, n * 4.0, b2.team_colors[randi() % b2.team_colors.size()])
		return true
	return false

func check_goal(b, team_id):
	var dist = b.position.distance_to(CENTER)
	if dist > ARENA_RADIUS - b.BALL_RADIUS - 5.0:
		var ball_ang = (b.position - CENTER).angle()
		var goal_n = fposmod(goal_angle, TAU)
		var ball_n = fposmod(ball_ang, TAU)
		var diff = abs(ball_n - goal_n)
		while diff > PI: diff = abs(diff - TAU)
		if diff < get_current_goal_width_radians() / 2.0:
			trigger_goal(b, team_id)

func trigger_goal(b, team_id):
	var was_penalty_goal = penalty_bonus_active
	_end_penalty_bonus(false)
	Global.play_goal_music()
	Global.trigger_vibration(500)
	
	var goal_str = Global.LANG[Global.current_lang]["GOAL"]
	if not Global.custom_goal_callout.is_empty():
		var side_key = "home" if team_id == 1 else "away"
		if Global.custom_goal_callout.has(side_key) and str(Global.custom_goal_callout[side_key]).strip_edges() != "":
			goal_str = str(Global.custom_goal_callout[side_key])
		elif Global.custom_goal_callout.has(Global.current_lang) and str(Global.custom_goal_callout[Global.current_lang]).strip_edges() != "":
			goal_str = str(Global.custom_goal_callout[Global.current_lang])
	var scoring_ball = ball1 if team_id == 1 else ball2
	var primary_col = scoring_ball.team_colors[0]
	var secondary_col = scoring_ball.team_colors[1] if scoring_ball.team_colors.size() > 1 else Color.WHITE
	
	var lum = primary_col.get_luminance()
	var outline_col = Color.WHITE if lum < 0.35 else Color.BLACK
	if abs(secondary_col.get_luminance() - lum) > 0.38:
		outline_col = secondary_col
	
	if team_id == 1:
		score1 += 1
		if score1 < score2:
			team1_trailed = true
	else:
		score2 += 1
		if score2 < score1:
			team2_trailed = true
		
	trigger_popup(goal_str, primary_col, outline_col)
	if is_instance_valid(arena_ambient_fx):
		arena_ambient_fx.trigger_goal_burst(primary_col)
	if is_instance_valid(stadium_crowd):
		stadium_crowd.trigger_cheer(team_id)
		
	if score1 < score2: team1_trailed = true
	if score2 < score1: team2_trailed = true
		
	var time_str = ""
	var s_min = int(sim_minute) + 1
	if state == "FIRST_HALF":
		if display_added_time:
			var extra = int(sim_minute - 45.0) + 1
			time_str = "45+" + str(extra)
		else:
			time_str = str(min(s_min, 45))
	elif state == "SECOND_HALF":
		if display_added_time:
			var extra = int(sim_minute - 90.0) + 1
			time_str = "90+" + str(extra)
		else:
			time_str = str(min(s_min, 90))
	else:
		time_str = str(s_min)
	
	var scoring_team_name = Global.home_team_name if team_id == 1 else Global.away_team_name
	var custom_names = []
	if Global.custom_player_names.has(scoring_team_name):
		var team_dict = Global.custom_player_names[scoring_team_name]
		if typeof(team_dict) == TYPE_DICTIONARY:
			for key in team_dict:
				var pname = String(team_dict[key]).strip_edges()
				if pname != "":
					custom_names.append(pname)
	
	var scorer_team = ball1 if team_id == 1 else ball2
	var scorer_col = scorer_team.team_colors[0]
	var s_lum = scorer_col.get_luminance()
	var scorer_display_col = scorer_col.lightened(0.35) if s_lum < 0.25 else (scorer_col.darkened(0.15) if s_lum > 0.85 else scorer_col)
	var s_outline = Color.BLACK if s_lum > 0.45 else Color.WHITE

	var time_note = (time_str + "' pen") if was_penalty_goal else (time_str + "'")
	var final_scorer_name = ""
	if custom_names.size() > 0:
		var chosen_name = custom_names[randi() % custom_names.size()]
		final_scorer_name = chosen_name
		goal_banner_lbl.text = chosen_name + " (" + time_note + ")"
	else:
		var available_nums = [7, 8, 9, 10, 11, 14, 17, 19, 21, 23]
		var scorer_num = available_nums[randi() % available_nums.size()]
		final_scorer_name = "#" + str(scorer_num)
		goal_banner_lbl.text = final_scorer_name + " (" + time_note + ")"
	goal_events.append({
		"team_id": team_id,
		"team_name": scoring_team_name,
		"scorer": final_scorer_name,
		"minute": time_str,
		"is_penalty": was_penalty_goal,
		"sim_minute": sim_minute,
		"score1": score1,
		"score2": score2
	})
	goal_banner_lbl.add_theme_color_override("font_color", scorer_display_col)
	goal_banner_lbl.add_theme_color_override("font_outline_color", s_outline)
	goal_banner_lbl.add_theme_constant_override("outline_size", 3)
	goal_banner_timer = 5.0

	if score1 + score2 >= 1: goal_rotating = true
	if Global.shake_enabled: screen_shake_timer = 22
	
	goal_cooldown_timer = 1.0
	
	ball1.reset_and_explode(CENTER)
	ball2.reset_and_explode(CENTER)

func calculate_goal_posts(cx: float, cy: float, radius: float, angle: float, width_rad: float) -> Dictionary:
	var gx = cx + cos(angle) * (radius - INWARD_OFFSET)
	var gy = cy + sin(angle) * (radius - INWARD_OFFSET)
	var half_width = (width_rad * radius) / 2.0
	var dx = cos(angle + PI / 2.0) * half_width
	var dy = sin(angle + PI / 2.0) * half_width
	return {"p1": Vector2(gx - dx, gy - dy), "p2": Vector2(gx + dx, gy + dy)}

func _draw():
	var posts = calculate_goal_posts(CENTER.x, CENTER.y, ARENA_RADIUS, goal_angle, get_current_goal_width_radians())
	var p1: Vector2 = posts.p1; var p2: Vector2 = posts.p2
	var dx = cos(goal_angle) * GOAL_DEPTH; var dy = sin(goal_angle) * GOAL_DEPTH
	var b1 = p1 + Vector2(dx, dy); var b2 = p2 + Vector2(dx, dy)

	var rel_x1 = p1.x - CENTER.x; var rel_y1 = p1.y - CENTER.y
	var B1 = 2.0 * (rel_x1 * cos(goal_angle) + rel_y1 * sin(goal_angle))
	var C1 = rel_x1 * rel_x1 + rel_y1 * rel_y1 - ARENA_RADIUS * ARENA_RADIUS
	var D1 = B1 * B1 - 4.0 * C1
	var t1 = 20.0; if D1 >= 0: t1 = (-B1 + sqrt(D1)) / 2.0
	var nf1 = p1 + Vector2(t1 * cos(goal_angle), t1 * sin(goal_angle))

	var rel_x2 = p2.x - CENTER.x; var rel_y2 = p2.y - CENTER.y
	var B2 = 2.0 * (rel_x2 * cos(goal_angle) + rel_y2 * sin(goal_angle))
	var C2 = rel_x2 * rel_x2 + rel_y2 * rel_y2 - ARENA_RADIUS * ARENA_RADIUS
	var D2 = B2 * B2 - 4.0 * C2
	var t2 = 20.0; if D2 >= 0: t2 = (-B2 + sqrt(D2)) / 2.0
	var nf2 = p2 + Vector2(t2 * cos(goal_angle), t2 * sin(goal_angle))

	var ang1 = atan2(nf1.y - CENTER.y, nf1.x - CENTER.x); var ang2 = atan2(nf2.y - CENTER.y, nf2.x - CENTER.x)
	var diff = ang2 - ang1
	while diff > PI: diff -= 2.0 * PI
	while diff < -PI: diff += 2.0 * PI

	var steps_lr = 10; var steps_fb = 5
	for j in range(1, steps_fb + 1):
		var ratio_fb = float(j) / float(steps_fb)
		var points = PackedVector2Array()
		for i in range(steps_lr + 1):
			var ratio_lr = float(i) / float(steps_lr)
			var a = ang1 + diff * ratio_lr
			var arc_pos = CENTER + Vector2(ARENA_RADIUS * cos(a), ARENA_RADIUS * sin(a))
			var back_pos = b1 + (b2 - b1) * ratio_lr
			points.append(arc_pos + (back_pos - arc_pos) * ratio_fb)
		if points.size() > 1: draw_polyline(points, net_color, 1.0, true)

	for i in range(1, steps_lr):
		var ratio_lr = float(i) / float(steps_lr)
		var a = ang1 + diff * ratio_lr
		draw_line(CENTER + Vector2(ARENA_RADIUS * cos(a), ARENA_RADIUS * sin(a)), b1 + (b2 - b1) * ratio_lr, net_color, 1.0, true)

	draw_polyline(PackedVector2Array([p1, b1, b2, p2]), white, 7.0, true)
	draw_circle(p1, POST_RADIUS, white); draw_circle(p2, POST_RADIUS, white)
	
	for c in active_cards:
		var visible = true
		if c.life < c.blink_start:
			if int(c.life / 10) % 2 == 0: visible = false
		if visible:
			var rect = Rect2(c.pos.x - 8, c.pos.y - 12, 16, 24)
			var color = Color8(250, 10, 10) if c.type == "red" else Color8(255, 220, 0)
			draw_rect(rect, color)
			draw_rect(rect, Color.WHITE, false, 1.0)
			
	for p in particles:
		var alpha = 1.0
		if p.life < p.fade_start: alpha = p.life / p.fade_start
		var c = p.color; c.a = alpha
		draw_circle(p.pos, p.radius, c)
	
func trigger_popup(msg: String, color: Color = Color.WHITE, outline_col: Color = Color.BLACK):
	event_lbl.text = msg
	event_lbl.add_theme_color_override("font_color", color)
	event_lbl.add_theme_color_override("font_outline_color", outline_col)
	event_lbl.add_theme_constant_override("outline_size", 10)
	event_lbl.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 240))
	event_lbl.add_theme_constant_override("shadow_offset_y", 6)
	event_lbl.add_theme_constant_override("shadow_offset_x", 0)
	event_lbl.reset_size()
	var act_size = event_lbl.get_combined_minimum_size()
	event_lbl.size = act_size
	event_lbl.pivot_offset = act_size / 2.0
	event_lbl.position = CENTER - event_lbl.pivot_offset
	event_lbl.scale = Vector2(0.35, 0.35)
	event_lbl.modulate.a = 1.0
	var tw = create_tween()
	tw.set_trans(Tween.TRANS_BACK)
	tw.set_ease(Tween.EASE_OUT)
	tw.tween_property(event_lbl, "scale", Vector2(1.25, 1.25), 0.16)
	tw.set_trans(Tween.TRANS_SINE)
	tw.tween_property(event_lbl, "scale", Vector2(1.0, 1.0), 0.10)
	event_timer = 1.3
	# Performance: skip high-step drawing during cooldown

func _draw_match_watermark(canvas: Node2D, vp: Vector2, arena_center: Vector2):
	var base_col = Color(0.92, 0.94, 0.97)
	var line_col = Color(base_col.r, base_col.g, base_col.b, 0.065)
	var faint_col = Color(base_col.r, base_col.g, base_col.b, 0.042)
	var motif_col = Color(base_col.r, base_col.g, base_col.b, 0.075)

	var mx = vp.x * 0.045
	var my = vp.y * 0.035
	var pr = Rect2(mx, my, vp.x - mx * 2.0, vp.y - my * 2.0)
	canvas.draw_rect(pr, faint_col, false, 2.0)
	canvas.draw_line(Vector2(pr.position.x, arena_center.y), Vector2(pr.end.x, arena_center.y), faint_col, 1.8)
	var c_rad = 32.0
	canvas.draw_arc(pr.position, c_rad, 0.0, 0.5 * PI, 16, line_col, 1.8, true)
	canvas.draw_arc(Vector2(pr.end.x, pr.position.y), c_rad, 0.5 * PI, PI, 16, line_col, 1.8, true)
	canvas.draw_arc(Vector2(pr.position.x, pr.end.y), c_rad, 1.5 * PI, TAU, 16, line_col, 1.8, true)
	canvas.draw_arc(pr.end, c_rad, PI, 1.5 * PI, 16, line_col, 1.8, true)

	var pen_w = pr.size.x * 0.54
	var pen_h = pr.size.y * 0.10
	canvas.draw_rect(Rect2(vp.x * 0.5 - pen_w * 0.5, pr.position.y, pen_w, pen_h), faint_col, false, 1.6)
	canvas.draw_rect(Rect2(vp.x * 0.5 - pen_w * 0.5, pr.end.y - pen_h, pen_w, pen_h), faint_col, false, 1.6)

	var draw_hex = func(pos: Vector2, r: float, col: Color):
		for off in [Vector2.ZERO, Vector2(r * 1.75, 0), Vector2(r * 0.875, r * 1.52)]:
			var c = pos + off
			var pts = PackedVector2Array()
			for i in range(6):
				var a = i * TAU / 6.0
				pts.append(c + Vector2(cos(a), sin(a)) * r)
			pts.append(pts[0])
			canvas.draw_polyline(pts, col, 1.5, true)

	var draw_star = func(pos: Vector2, r: float, col: Color):
		var pts = PackedVector2Array()
		for i in range(10):
			var rad = r if i % 2 == 0 else r * 0.42
			var a = -PI * 0.5 + i * PI / 5.0
			pts.append(pos + Vector2(cos(a), sin(a)) * rad)
		pts.append(pts[0])
		canvas.draw_polyline(pts, col, 1.5, true)

	var draw_trophy = func(pos: Vector2, s: float, col: Color):
		canvas.draw_arc(pos + Vector2(0, -s * 0.2), s * 0.45, 0.0, PI, 24, col, 1.8, true)
		canvas.draw_line(pos + Vector2(-s * 0.45, -s * 0.2), pos + Vector2(s * 0.45, -s * 0.2), col, 1.8, true)
		canvas.draw_arc(pos + Vector2(-s * 0.45, -s * 0.02), s * 0.18, 0.5 * PI, 1.5 * PI, 14, col, 1.5, true)
		canvas.draw_arc(pos + Vector2(s * 0.45, -s * 0.02), s * 0.18, -0.5 * PI, 0.5 * PI, 14, col, 1.5, true)
		canvas.draw_line(pos + Vector2(0, s * 0.25), pos + Vector2(0, s * 0.55), col, 2.0, true)
		canvas.draw_rect(Rect2(pos.x - s * 0.34, pos.y + s * 0.55, s * 0.68, s * 0.16), col, false, 1.6)

	var draw_ball_m = func(pos: Vector2, r: float, col: Color):
		canvas.draw_arc(pos, r, 0.0, TAU, 32, col, 1.8, true)
		var pts = PackedVector2Array()
		for i in range(5):
			var a = -PI * 0.5 + i * TAU / 5.0
			pts.append(pos + Vector2(cos(a), sin(a)) * (r * 0.38))
		pts.append(pts[0])
		canvas.draw_polyline(pts, col, 1.5, true)
		for i in range(5):
			var a = -PI * 0.5 + i * TAU / 5.0
			canvas.draw_line(pos + Vector2(cos(a), sin(a)) * (r * 0.38), pos + Vector2(cos(a), sin(a)) * (r * 0.92), col, 1.3, true)

	var draw_shield = func(pos: Vector2, s: float, col: Color):
		var pts = PackedVector2Array([
			pos + Vector2(0, -s * 0.62), pos + Vector2(s * 0.52, -s * 0.42),
			pos + Vector2(s * 0.44, s * 0.14), pos + Vector2(0, s * 0.64),
			pos + Vector2(-s * 0.44, s * 0.14), pos + Vector2(-s * 0.52, -s * 0.42),
			pos + Vector2(0, -s * 0.62)
		])
		canvas.draw_polyline(pts, col, 1.8, true)
		canvas.draw_line(pos + Vector2(-s * 0.34, -s * 0.25), pos + Vector2(s * 0.32, s * 0.24), col, 1.5, true)

	var draw_tactical = func(start_p: Vector2, end_p: Vector2, ctrl_offset: Vector2, col: Color):
		var x_sz = 8.0
		canvas.draw_line(start_p + Vector2(-x_sz, -x_sz), start_p + Vector2(x_sz, x_sz), col, 1.6, true)
		canvas.draw_line(start_p + Vector2(x_sz, -x_sz), start_p + Vector2(-x_sz, x_sz), col, 1.6, true)
		canvas.draw_arc(end_p, 9.0, 0.0, TAU, 18, col, 1.6, true)
		var mid_p = (start_p + end_p) * 0.5 + ctrl_offset
		for i in range(0, 12, 2):
			var t0 = float(i) / 12.0; var t1 = float(i + 1) / 12.0
			canvas.draw_line(start_p.lerp(mid_p, t0).lerp(mid_p.lerp(end_p, t0), t0), start_p.lerp(mid_p, t1).lerp(mid_p.lerp(end_p, t1), t1), col, 1.5, true)

	draw_ball_m.call(Vector2(vp.x * 0.12, vp.y * 0.11), 30.0, motif_col)
	draw_trophy.call(Vector2(vp.x * 0.88, vp.y * 0.11), 32.0, motif_col)
	draw_star.call(Vector2(vp.x * 0.50, vp.y * 0.20), 22.0, faint_col)
	draw_hex.call(Vector2(vp.x * 0.07, vp.y * 0.76), 17.0, line_col)
	draw_shield.call(Vector2(vp.x * 0.88, vp.y * 0.77), 34.0, motif_col)
	draw_tactical.call(Vector2(vp.x * 0.15, vp.y * 0.86), Vector2(vp.x * 0.35, vp.y * 0.80), Vector2(18, -22), motif_col)
	draw_tactical.call(Vector2(vp.x * 0.85, vp.y * 0.86), Vector2(vp.x * 0.65, vp.y * 0.80), Vector2(-18, -22), line_col)
	draw_ball_m.call(Vector2(vp.x * 0.50, vp.y * 0.87), 34.0, line_col)
	draw_star.call(Vector2(vp.x * 0.14, vp.y * 0.22), 14.0, faint_col)
	draw_star.call(Vector2(vp.x * 0.86, vp.y * 0.22), 14.0, faint_col)

func _draw_team_curved_pennant(node: Node2D, r_in: float, r_out: float, a_start: float, a_end: float, team_cols: Array):
	var steps = 32
	var cols: Array = team_cols if team_cols.size() > 0 else [Color.WHITE]
	var c0: Color = cols[0]
	var c1: Color = cols[1] if cols.size() > 1 else c0

	# Draw curved radial stripes filling the banner interior cleanly from flat top (a_start) to lower end (a_end)
	var band_count = 5
	for b in range(band_count):
		var t0 = float(b) / float(band_count)
		var t1 = float(b + 1) / float(band_count)
		var ba0 = lerp(a_start, a_end, t0)
		var ba1 = lerp(a_start, a_end, t1)
		var seg_steps = 8
		var seg_poly = PackedVector2Array()
		for i in range(seg_steps + 1):
			var a = lerp(ba0, ba1, float(i) / float(seg_steps))
			seg_poly.append(Vector2(cos(a), sin(a)) * r_out)
		for i in range(seg_steps, -1, -1):
			var a = lerp(ba0, ba1, float(i) / float(seg_steps))
			seg_poly.append(Vector2(cos(a), sin(a)) * r_in)
		var band_col: Color = c0 if (b % 2 == 0) else c1
		if cols.size() >= 3:
			band_col = cols[b % cols.size()]
		band_col.a = 0.78
		node.draw_colored_polygon(seg_poly, band_col)

	# Full outer contour (flat radial cut at both ends, zero triangular tips)
	var poly = PackedVector2Array()
	for i in range(steps + 1):
		var a = lerp(a_start, a_end, float(i) / float(steps))
		poly.append(Vector2(cos(a), sin(a)) * r_out)
	for i in range(steps, -1, -1):
		var a = lerp(a_start, a_end, float(i) / float(steps))
		poly.append(Vector2(cos(a), sin(a)) * r_in)

	# Subtle translucent gloss sheen on outer half & whitish-grey rim border
	var mid_r = (r_in + r_out) * 0.5
	var gloss = PackedVector2Array()
	for i in range(steps + 1):
		var a = lerp(a_start, a_end, float(i) / float(steps))
		gloss.append(Vector2(cos(a), sin(a)) * r_out)
	for i in range(steps, -1, -1):
		var a = lerp(a_start, a_end, float(i) / float(steps))
		gloss.append(Vector2(cos(a), sin(a)) * mid_r)
	node.draw_colored_polygon(gloss, Color(1.0, 1.0, 1.0, 0.11))

	var closed_outline = poly.duplicate()
	closed_outline.append(poly[0])
	node.draw_polyline(closed_outline, Color(0.93, 0.95, 0.98, 0.76), 2.8, true)
	node.draw_arc(Vector2.ZERO, r_in + 6.0, min(a_start, a_end), max(a_start, a_end), steps, Color(1.0, 1.0, 1.0, 0.28), 1.2, true)
	node.draw_arc(Vector2.ZERO, r_out - 6.0, min(a_start, a_end), max(a_start, a_end), steps, Color(1.0, 1.0, 1.0, 0.28), 1.2, true)

func _draw_arena_backdrop(node: Node2D):
	# Ultra-subtle pure whitish-grey stadium halo around pitch (smooth continuous falloff, zero accent tint)
	var halo_steps = 8
	for i in range(halo_steps):
		var t = float(i) / float(halo_steps - 1)
		var r_halo = ARENA_RADIUS + lerp(2.0, 32.0, t)
		var w_halo = lerp(4.5, 11.0, t)
		var a_halo = pow(1.0 - t, 1.9) * 0.085
		if a_halo >= 0.004:
			node.draw_arc(Vector2.ZERO, r_halo, 0.0, TAU, 96, Color(0.95, 0.97, 1.0, a_halo), w_halo, true)

	# Curved orbital team-colored pennants (flat top, thicker band, shorter arc, spaced outward)
	var gap_scale = clamp((CENTER.y - 210.0) / 395.0, 0.72, 1.0)
	var r_in = ARENA_RADIUS + 40.0 * gap_scale
	var r_out = r_in + 74.0 * gap_scale
	var home_cols = Global.get_team_data(Global.home_team_name).get("colors", [Color.RED, Color.WHITE])
	var away_cols = Global.get_team_data(Global.away_team_name).get("colors", [Color.BLUE, Color.WHITE])
	_draw_team_curved_pennant(node, r_in, r_out, -PI * 0.62, -PI * 0.85, home_cols)
	_draw_team_curved_pennant(node, r_in, r_out, -PI * 0.38, -PI * 0.15, away_cols)

func _report_match_to_server():
	var http = HTTPRequest.new()
	http.timeout = 5.0
	add_child(http)
	http.request_completed.connect(func(_result, _response_code, _headers, _body):
		if is_instance_valid(http):
			http.queue_free()
	)
	var url = "https://www.ebstudyo.com/api/report_match.php"
	var headers = [
		"Content-Type: application/json",
		"User-Agent: BolGolFutbolApp/" + Global.CURRENT_GAME_VERSION
	]
	var body = JSON.stringify({
		"mode": "player",
		"home": Global.home_team_name,
		"away": Global.away_team_name
	})
	var err = http.request(url, headers, HTTPClient.METHOD_POST, body)
	if err != OK and is_instance_valid(http):
		http.queue_free()

func _show_post_match_coin_reward(reward_data: Dictionary):
	if not is_instance_valid(main_ui_layer) or reward_data.is_empty():
		return
	if is_instance_valid(post_match_reward_panel):
		post_match_reward_panel.queue_free()
		post_match_reward_panel = null

	var custom_font = preload("res://Teko-Bold.ttf")
	var lang = Global.current_lang
	var curr_name = "Jeton"
	var header_txt = "MAÇ ÖDÜLÜ"
	var lbl_match = "Maç Oynama"
	var lbl_goals = "Goller (%d×5)"
	var lbl_fav = "Favori Takım Galibiyeti"
	var lbl_total = "TOPLAM"
	if lang == "ENG":
		curr_name = "Coins"
		header_txt = "MATCH REWARD"
		lbl_match = "Match Played"
		lbl_goals = "Goals (%d×5)"
		lbl_fav = "Favorite Team Win"
		lbl_total = "TOTAL"
	elif lang == "ESP":
		curr_name = "Monedas"
		header_txt = "PREMIO DEL PARTIDO"
		lbl_match = "Partido Jugado"
		lbl_goals = "Goles (%d×5)"
		lbl_fav = "Victoria Equipo Favorito"
		lbl_total = "TOTAL"
	elif lang == "POR":
		curr_name = "Moedas"
		header_txt = "PRÉMIO DA PARTIDA"
		lbl_match = "Partida Jogada"
		lbl_goals = "Gols (%d×5)"
		lbl_fav = "Vitória Time Favorito"
		lbl_total = "TOTAL"
	elif lang == "ITA":
		curr_name = "Monete"
		header_txt = "PREMIO PARTITA"
		lbl_match = "Partita Giocata"
		lbl_goals = "Gol (%d×5)"
		lbl_fav = "Vittoria Squadra Preferita"
		lbl_total = "TOTALE"
	elif lang == "RUS":
		curr_name = "Монет"
		header_txt = "НАГРАДА ЗА МАТЧ"
		lbl_match = "Сыгранный матч"
		lbl_goals = "Голы (%d×5)"
		lbl_fav = "Победа любимой команды"
		lbl_total = "ИТОГО"
	elif lang == "UZB":
		curr_name = "Tanga"
		header_txt = "O'YIN MUKOFOTI"
		lbl_match = "O'ynalgan o'yin"
		lbl_goals = "Gollar (%d×5)"
		lbl_fav = "Sevimli jamoa g'alabasi"
		lbl_total = "JAMI"
	elif lang == "DEU":
		curr_name = "Münzen"
		header_txt = "SPIELBELOHNUNG"
		lbl_match = "Gespieltes Match"
		lbl_goals = "Tore (%d×5)"
		lbl_fav = "Sieg Lieblingsteam"
		lbl_total = "GESAMT"
	elif lang == "FRA":
		curr_name = "Pièces"
		header_txt = "RÉCOMPENSE DU MATCH"
		lbl_match = "Match joué"
		lbl_goals = "Buts (%d×5)"
		lbl_fav = "Victoire équipe favorite"
		lbl_total = "TOTAL"

	var rows_data: Array = []
	var base_c = int(reward_data.get("base", 5))
	rows_data.append({"label": lbl_match, "coins": base_c, "color": Color.WHITE})

	var g_count = int(reward_data.get("goals_count", 0))
	var g_coins = int(reward_data.get("goals_coins", 0))
	if g_count > 0 and g_coins > 0:
		rows_data.append({"label": lbl_goals % g_count, "coins": g_coins, "color": Color8(130, 255, 170)})

	if bool(reward_data.get("fav_win", false)):
		var f_coins = int(reward_data.get("fav_coins", 10))
		rows_data.append({"label": lbl_fav, "coins": f_coins, "color": Color8(255, 225, 95)})

	var total_c = int(reward_data.get("total", base_c))

	var panel = PanelContainer.new()
	panel.name = "PostMatchRewardPanel"
	var p_sb = StyleBoxFlat.new()
	var bg_col = active_theme.bg_bottom.darkened(0.32)
	bg_col.a = 0.94
	p_sb.bg_color = bg_col
	p_sb.corner_radius_top_left = 18; p_sb.corner_radius_top_right = 18
	p_sb.corner_radius_bottom_left = 18; p_sb.corner_radius_bottom_right = 18
	p_sb.border_width_left = 2; p_sb.border_width_right = 2
	p_sb.border_width_top = 2; p_sb.border_width_bottom = 4
	p_sb.border_color = active_theme.accent.lightened(0.15)
	p_sb.shadow_color = Color8(0, 0, 0, 175)
	p_sb.shadow_size = 20
	p_sb.shadow_offset = Vector2(0, 6)
	p_sb.content_margin_left = 18; p_sb.content_margin_right = 18
	p_sb.content_margin_top = 12; p_sb.content_margin_bottom = 12
	panel.add_theme_stylebox_override("panel", p_sb)

	var vp_size = get_viewport_rect().size
	var card_w = minf(336.0, vp_size.x - 44.0)
	panel.custom_minimum_size = Vector2(card_w, 0)
	var show_2x_btn = Global.is_rewarded_ads_enabled() and Global.post_match_2x_enabled and total_c > 0 and not Global.is_automation_mode
	panel.mouse_filter = Control.MOUSE_FILTER_STOP if show_2x_btn else Control.MOUSE_FILTER_IGNORE

	var vbox = VBoxContainer.new()
	vbox.add_theme_constant_override("separation", 6)
	vbox.mouse_filter = Control.MOUSE_FILTER_PASS if show_2x_btn else Control.MOUSE_FILTER_IGNORE
	panel.add_child(vbox)

	# Header
	var hdr_hbox = HBoxContainer.new()
	hdr_hbox.alignment = BoxContainer.ALIGNMENT_CENTER
	hdr_hbox.add_theme_constant_override("separation", 8)
	hdr_hbox.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var hdr_icon = TextureRect.new()
	hdr_icon.texture = preload("res://jeton_icon.svg")
	hdr_icon.custom_minimum_size = Vector2(22, 22)
	hdr_icon.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	hdr_icon.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	hdr_icon.mouse_filter = Control.MOUSE_FILTER_IGNORE
	hdr_hbox.add_child(hdr_icon)

	var hdr_lbl = Label.new()
	hdr_lbl.text = header_txt
	hdr_lbl.add_theme_font_override("font", custom_font)
	hdr_lbl.add_theme_font_size_override("font_size", 24)
	hdr_lbl.add_theme_color_override("font_color", Color8(255, 220, 80))
	hdr_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	hdr_lbl.add_theme_constant_override("outline_size", 3)
	hdr_hbox.add_child(hdr_lbl)
	vbox.add_child(hdr_hbox)

	var row_nodes: Array = []
	for r_item in rows_data:
		var r_hb = HBoxContainer.new()
		r_hb.add_theme_constant_override("separation", 8)
		r_hb.modulate.a = 0.0
		r_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE

		var name_l = Label.new()
		name_l.text = String(r_item["label"])
		name_l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		name_l.add_theme_font_override("font", custom_font)
		name_l.add_theme_font_size_override("font_size", 21)
		name_l.add_theme_color_override("font_color", r_item["color"])
		name_l.add_theme_color_override("font_shadow_color", Color8(0, 0, 0, 180))
		name_l.add_theme_constant_override("shadow_offset_y", 1)
		r_hb.add_child(name_l)

		var val_l = Label.new()
		val_l.text = "+" + str(int(r_item["coins"]))
		val_l.add_theme_font_override("font", custom_font)
		val_l.add_theme_font_size_override("font_size", 23)
		val_l.add_theme_color_override("font_color", Color8(255, 225, 70))
		val_l.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
		val_l.add_theme_constant_override("outline_size", 3)
		r_hb.add_child(val_l)

		var mini_coin = TextureRect.new()
		mini_coin.texture = preload("res://jeton_icon.svg")
		mini_coin.custom_minimum_size = Vector2(18, 18)
		mini_coin.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		mini_coin.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		mini_coin.size_flags_vertical = Control.SIZE_SHRINK_CENTER
		r_hb.add_child(mini_coin)

		vbox.add_child(r_hb)
		row_nodes.append({"node": r_hb, "coins": int(r_item["coins"])})

	var sep = ColorRect.new()
	sep.custom_minimum_size = Vector2(0, 2)
	sep.color = active_theme.accent
	sep.color.a = 0.45
	sep.modulate.a = 0.0
	vbox.add_child(sep)

	var total_hb = HBoxContainer.new()
	total_hb.add_theme_constant_override("separation", 8)
	total_hb.modulate.a = 0.0
	total_hb.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var tot_title = Label.new()
	tot_title.text = lbl_total
	tot_title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	tot_title.add_theme_font_override("font", custom_font)
	tot_title.add_theme_font_size_override("font_size", 24)
	tot_title.add_theme_color_override("font_color", Color.WHITE)
	tot_title.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 220))
	tot_title.add_theme_constant_override("outline_size", 3)
	total_hb.add_child(tot_title)

	var tot_val_lbl = Label.new()
	tot_val_lbl.text = "+0 " + curr_name
	tot_val_lbl.add_theme_font_override("font", custom_font)
	tot_val_lbl.add_theme_font_size_override("font_size", 27)
	tot_val_lbl.add_theme_color_override("font_color", Color8(110, 255, 145))
	tot_val_lbl.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 235))
	tot_val_lbl.add_theme_constant_override("outline_size", 4)
	total_hb.add_child(tot_val_lbl)
	vbox.add_child(total_hb)

	var double_btn: Button = null
	if show_2x_btn:
		var mult = clampi(Global.post_match_reward_multiplier, 2, 5)
		var bonus_c = total_c * (mult - 1)
		var final_total_c = total_c * mult
		var lbl_mult = "%dx JETON (+%d)" % [mult, final_total_c]
		var lbl_mult_done = "✓ %dx ALINDI! (+%d)" % [mult, final_total_c]
		var lbl_mult_wait = "Reklam hazırlanıyor..."
		if lang == "ENG":
			lbl_mult = "%dx COINS (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx CLAIMED! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Ad loading..."
		elif lang == "ESP":
			lbl_mult = "%dx MONEDAS (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ ¡%dx OBTENIDO! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Cargando anuncio..."
		elif lang == "POR":
			lbl_mult = "%dx MOEDAS (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx RECEBIDO! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "A carregar anúncio..."
		elif lang == "ITA":
			lbl_mult = "%dx MONETE (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx RISCATTATO! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Caricamento..."
		elif lang == "RUS":
			lbl_mult = "%dx МОНЕТ (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx ПОЛУЧЕНО! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Загрузка..."
		elif lang == "UZB":
			lbl_mult = "%dx TANGA (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx OLINDI! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Yuklanmoqda..."
		elif lang == "DEU":
			lbl_mult = "%dx MÜNZEN (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx ERHALTEN! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Wird geladen..."
		elif lang == "FRA":
			lbl_mult = "%dx PIÈCES (+%d)" % [mult, final_total_c]
			lbl_mult_done = "✓ %dx REÇU ! (+%d)" % [mult, final_total_c]
			lbl_mult_wait = "Chargement..."

		double_btn = Button.new()
		double_btn.name = "PostMatchDoubleCoinsButton"
		double_btn.text = " " + lbl_mult
		if ResourceLoader.exists("res://video.svg"):
			double_btn.icon = load("res://video.svg")
			double_btn.expand_icon = true
			double_btn.icon_alignment = HORIZONTAL_ALIGNMENT_LEFT
			double_btn.add_theme_constant_override("icon_max_width", 22)
			double_btn.add_theme_constant_override("h_separation", 8)
		double_btn.custom_minimum_size = Vector2(0, 50)
		double_btn.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		double_btn.add_theme_font_override("font", custom_font)
		double_btn.add_theme_font_size_override("font_size", 23)
		double_btn.add_theme_color_override("font_color", Color.WHITE)
		double_btn.add_theme_color_override("font_outline_color", Color8(0, 0, 0, 235))
		double_btn.add_theme_constant_override("outline_size", 3)
		var d_sb = StyleBoxFlat.new()
		d_sb.bg_color = Color8(224, 152, 18)
		d_sb.corner_radius_top_left = 12; d_sb.corner_radius_top_right = 12
		d_sb.corner_radius_bottom_left = 12; d_sb.corner_radius_bottom_right = 12
		d_sb.border_width_left = 1; d_sb.border_width_right = 1
		d_sb.border_width_top = 1; d_sb.border_width_bottom = 4
		d_sb.border_color = Color8(140, 82, 5)
		d_sb.content_margin_left = 12; d_sb.content_margin_right = 12
		d_sb.content_margin_top = 8; d_sb.content_margin_bottom = 8
		var d_hv = d_sb.duplicate(); d_hv.bg_color = Color8(242, 170, 32)
		var d_pr = d_sb.duplicate(); d_pr.border_width_bottom = 1; d_pr.content_margin_top = 11
		var d_dis = d_sb.duplicate(); d_dis.bg_color = Color8(36, 138, 72); d_dis.border_color = Color8(22, 92, 46)
		double_btn.add_theme_stylebox_override("normal", d_sb)
		double_btn.add_theme_stylebox_override("hover", d_hv)
		double_btn.add_theme_stylebox_override("pressed", d_pr)
		double_btn.add_theme_stylebox_override("focus", d_sb)
		double_btn.add_theme_stylebox_override("disabled", d_dis)
		double_btn.modulate.a = 0.0
		var claimed_ref = [false]
		var placement_tag = "post_match_%dx" % mult
		double_btn.pressed.connect(func():
			if claimed_ref[0]:
				return
			Global.play_click()
			double_btn.disabled = true
			if not Global.is_rewarded_ad_loaded_now():
				double_btn.text = lbl_mult_wait
			Global.show_rewarded_ad_for_reward(
				func():
					claimed_ref[0] = true
					Global.ad_credits += bonus_c
					Global.save_progression()
					Global.play_reward_collect()
					Global.track_ad_event("rewarded", "earned", placement_tag)
					if is_instance_valid(tot_val_lbl):
						tot_val_lbl.text = "+" + str(final_total_c) + " " + curr_name
						tot_val_lbl.add_theme_color_override("font_color", Color8(255, 225, 65))
					if is_instance_valid(double_btn):
						double_btn.icon = null
						double_btn.text = lbl_mult_done
						double_btn.disabled = true,
				func():
					if not claimed_ref[0] and is_instance_valid(double_btn):
						double_btn.text = " " + lbl_mult
						double_btn.disabled = false,
				func():
					Global.trigger_network_recovery_now()
					Global.track_ad_event("rewarded", "unavailable", placement_tag)
					if not claimed_ref[0] and is_instance_valid(double_btn):
						double_btn.text = lbl_mult_wait
						get_tree().create_timer(1.8).timeout.connect(func():
							if not claimed_ref[0] and is_instance_valid(double_btn):
								double_btn.text = " " + lbl_mult
								double_btn.disabled = false
						)
			)
		)
		vbox.add_child(double_btn)

	var reward_parent = post_match_ui_layer if is_instance_valid(post_match_ui_layer) else main_ui_layer
	panel.z_index = 100
	reward_parent.add_child(panel)
	post_match_reward_panel = panel

	# Position neatly centered strictly above restart_btn & share_btn with zero overlap
	panel.reset_size()
	var extra_2x_h = 58.0 if show_2x_btn else 0.0
	var actual_h = maxf(panel.get_combined_minimum_size().y, 118.0 + float(rows_data.size()) * 36.0 + extra_2x_h)
	var max_allowed_y = restart_btn.position.y - actual_h - 18.0
	var target_y = clampf(max_allowed_y, 195.0, max_allowed_y)
	panel.position = Vector2((vp_size.x - card_w) * 0.5, target_y + 18.0)
	panel.modulate.a = 0.0

	var tw = create_tween()
	tw.set_parallel(true)
	tw.tween_property(panel, "modulate:a", 1.0, 0.24).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(panel, "position:y", target_y, 0.28).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)

	var running_total: int = 0
	var seq_tw = create_tween()
	seq_tw.tween_interval(0.24)
	for i in range(row_nodes.size()):
		var rn = row_nodes[i]["node"]
		var add_amt = int(row_nodes[i]["coins"])
		var prev_tot = running_total
		running_total += add_amt
		var target_tot = running_total
		var step_i = i
		seq_tw.tween_callback(func():
			if not is_instance_valid(rn): return
			Global.play_coin_tick(step_i)
		)
		seq_tw.tween_property(rn, "modulate:a", 1.0, 0.20).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
		if i == 0:
			seq_tw.parallel().tween_property(sep, "modulate:a", 1.0, 0.20)
			seq_tw.parallel().tween_property(total_hb, "modulate:a", 1.0, 0.20)
		seq_tw.tween_method(func(val: float):
			if is_instance_valid(tot_val_lbl):
				tot_val_lbl.text = "+" + str(int(round(val))) + " " + curr_name
		, float(prev_tot), float(target_tot), 0.22).set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT)
		seq_tw.tween_interval(0.10)

	seq_tw.tween_callback(func():
		if is_instance_valid(tot_val_lbl):
			tot_val_lbl.text = "+" + str(total_c) + " " + curr_name
			Global.play_reward_collect()
		if is_instance_valid(double_btn):
			var dtw = create_tween()
			dtw.tween_property(double_btn, "modulate:a", 1.0, 0.22).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	)

func _refresh_share_badge():
	if not is_instance_valid(share_badge_panel) or not is_instance_valid(share_badge_lbl) or not is_instance_valid(share_btn):
		return
	var sb = share_badge_panel.get_theme_stylebox("panel")
	if Global.can_claim_share_reward():
		share_badge_lbl.text = "+" + str(Global.SHARE_REWARD_COINS)
		share_badge_lbl.add_theme_color_override("font_color", Color8(255, 232, 120))
		if is_instance_valid(share_badge_coin_icon):
			share_badge_coin_icon.visible = true
		if sb is StyleBoxFlat:
			sb.border_color = Color8(255, 208, 65, 230)
	else:
		var rem_sec = Global.get_share_reward_remaining_sec()
		var rem_days = max(1, int(ceil(rem_sec / 86400.0)))
		var day_unit = "d"
		match Global.current_lang:
			"TR": day_unit = "g"
			"ITA": day_unit = "g"
			"RUS": day_unit = "д"
			"UZB": day_unit = "k"
			"DEU": day_unit = "T"
			"FRA": day_unit = "j"
		share_badge_lbl.text = str(rem_days) + day_unit
		share_badge_lbl.add_theme_color_override("font_color", Color(0.85, 0.90, 0.96, 0.80))
		if is_instance_valid(share_badge_coin_icon):
			share_badge_coin_icon.visible = false
		if sb is StyleBoxFlat:
			sb.border_color = active_theme.accent.darkened(0.2)
	share_badge_panel.reset_size()
	var pill_w = max(share_badge_panel.get_combined_minimum_size().x, 56.0)
	share_badge_panel.position = Vector2(
		share_btn.position.x + (share_btn.custom_minimum_size.x - pill_w) * 0.5,
		share_btn.position.y + share_btn.custom_minimum_size.y + 8.0
	)

func _build_share_text() -> String:
	var h_name = Global.get_team_display_name(Global.home_team_name)
	var a_name = Global.get_team_display_name(Global.away_team_name)
	var score_line = "%s %d - %d %s" % [h_name, score1, score2, a_name]
	var link = Global.PLAY_STORE_URL + "&referrer=utm_source%3Dapp_share%26utm_medium%3Dpost_match%26utm_campaign%3Dshare_500"
	match Global.current_lang:
		"ENG":
			return "Bol Gol Football match result: %s! Try this fast 2D arcade football game: %s" % [score_line, link]
		"ESP":
			return "Resultado en Bol Gol Fútbol: %s! Prueba este rápido juego de fútbol arcade: %s" % [score_line, link]
		"POR":
			return "Resultado no Bol Gol Futebol: %s! Experimenta este jogo de futebol arcade: %s" % [score_line, link]
		"ITA":
			return "Risultato su Bol Gol Calcio: %s! Prova questo gioco di calcio arcade: %s" % [score_line, link]
		"RUS":
			return "Счёт в Bol Gol Futbol: %s! Попробуй этот быстрый 2D футбол: %s" % [score_line, link]
		"UZB":
			return "Bol Gol Futbol natijasi: %s! Ushbu tezkor 2D futbol o'yinini bepul sinab ko'r: %s" % [score_line, link]
		"DEU":
			return "Bol Gol Futbol Ergebnis: %s! Teste dieses schnelle 2D-Arcade-Fußballspiel: %s" % [score_line, link]
		"FRA":
			return "Score sur Bol Gol Futbol : %s ! Essaie ce jeu de foot arcade 2D : %s" % [score_line, link]
		_:
			return "Bol Gol Futbol maç sonucu: %s! Sen de hemen ücretsiz dene: %s" % [score_line, link]

func _get_share_chooser_title() -> String:
	match Global.current_lang:
		"ENG": return "Share Match Result"
		"ESP": return "Compartir Resultado"
		"POR": return "Partilhar Resultado"
		"ITA": return "Condividi Risultato"
		"RUS": return "Поделиться результатом"
		"UZB": return "Natijani ulashish"
		"DEU": return "Ergebnis teilen"
		"FRA": return "Partager le score"
		_: return "Maç Sonucunu Paylaş"

func _on_share_pressed():
	var msg = _build_share_text()
	var chooser_title = _get_share_chooser_title()
	if Global.can_claim_share_reward():
		pending_share_reward = true
		share_left_app = false
		share_leave_ticks_msec = Time.get_ticks_msec()
	else:
		pending_share_reward = false
		var rem_days = max(1, int(ceil(Global.get_share_reward_remaining_sec() / 86400.0)))
		var cd_msg = "Paylaşım ödülü 5 günde 1 kez verilir (%d gün kaldı)." % rem_days
		if Global.current_lang == "ENG": cd_msg = "Share reward available once every 5 days (%d d left)." % rem_days
		elif Global.current_lang == "ESP": cd_msg = "Recompensa cada 5 días (faltan %d d)." % rem_days
		elif Global.current_lang == "POR": cd_msg = "Recompensa a cada 5 dias (faltam %d d)." % rem_days
		elif Global.current_lang == "ITA": cd_msg = "Premio ogni 5 giorni (%d g rimasti)." % rem_days
		elif Global.current_lang == "RUS": cd_msg = "Награда раз в 5 дней (осталось %d д.)." % rem_days
		elif Global.current_lang == "UZB": cd_msg = "Mukofot har 5 kunda 1 marta (%d kun qoldi)." % rem_days
		elif Global.current_lang == "DEU": cd_msg = "Belohnung alle 5 Tage (noch %d T.)." % rem_days
		elif Global.current_lang == "FRA": cd_msg = "Récompense tous les 5 jours (%d j restants)." % rem_days
		_show_share_toast(cd_msg, false)

	var launched = false
	if OS.get_name() == "Android":
		var godot_app = JavaClassWrapper.wrap("com.godot.game.GodotApp")
		if godot_app != null:
			launched = bool(godot_app.shareText(chooser_title, msg))
		if not launched:
			DisplayServer.clipboard_set(msg)
			var cp_msg = "Result copied to clipboard!"
			match Global.current_lang:
				"TR": cp_msg = "Skor kopyalandı!"
				"ESP": cp_msg = "¡Resultado copiado!"
				"POR": cp_msg = "Resultado copiado!"
				"ITA": cp_msg = "Risultato copiato!"
				"RUS": cp_msg = "Результат скопирован!"
				"UZB": cp_msg = "Natija nusxalandi!"
				"DEU": cp_msg = "Ergebnis kopiert!"
				"FRA": cp_msg = "Score copié !"
			_show_share_toast(cp_msg, false)
	elif OS.get_name() == "Web":
		var safe_t = chooser_title.replace("\\", "\\\\").replace("\"", "\\\"")
		var safe_m = msg.replace("\\", "\\\\").replace("\"", "\\\"").replace("\n", "\\n")
		JavaScriptBridge.eval("if(navigator.share){navigator.share({title:\"%s\",text:\"%s\"}).catch(function(){});}else if(navigator.clipboard){navigator.clipboard.writeText(\"%s\").catch(function(){});}" % [safe_t, safe_m, safe_m])
		launched = true
	else:
		DisplayServer.clipboard_set(msg)
		var desk_msg = "Maç sonucu panoya kopyalandı!"
		if Global.current_lang == "ENG": desk_msg = "Match result copied to clipboard!"
		elif Global.current_lang == "ESP": desk_msg = "¡Resultado copiado al portapapeles!"
		elif Global.current_lang == "POR": desk_msg = "Resultado copiado para a área de transferência!"
		elif Global.current_lang == "ITA": desk_msg = "Risultato copiato negli appunti!"
		elif Global.current_lang == "RUS": desk_msg = "Результат скопирован в буфер обмена!"
		elif Global.current_lang == "UZB": desk_msg = "Natija vaqtinchalik xotiraga nusxalandi!"
		elif Global.current_lang == "DEU": desk_msg = "Ergebnis in die Zwischenablage kopiert!"
		elif Global.current_lang == "FRA": desk_msg = "Score copié dans le presse-papiers !"
		_show_share_toast(desk_msg, false)
		pending_share_reward = false
	if not launched:
		pending_share_reward = false

func _evaluate_pending_share_reward():
	if not pending_share_reward:
		return
	var elapsed_sec = float(Time.get_ticks_msec() - share_leave_ticks_msec) / 1000.0
	pending_share_reward = false
	share_left_app = false
	if elapsed_sec >= 5.0 and Global.can_claim_share_reward():
		var earned = Global.claim_share_reward()
		if earned > 0:
			Global.play_reward_collect()
			_refresh_share_badge()
			var ok_msg = "+%d Jeton! Paylaşım ödülü kazanıldı (5 günde 1)." % earned
			if Global.current_lang == "ENG": ok_msg = "+%d Coins! Share reward claimed (once per 5 days)." % earned
			elif Global.current_lang == "ESP": ok_msg = "+%d Monedas! Recompensa por compartir recibida." % earned
			elif Global.current_lang == "POR": ok_msg = "+%d Moedas! Recompensa de partilha recebida." % earned
			elif Global.current_lang == "ITA": ok_msg = "+%d Monete! Premio condivisione ricevuto." % earned
			elif Global.current_lang == "RUS": ok_msg = "+%d монет! Награда за публикацию получена." % earned
			elif Global.current_lang == "UZB": ok_msg = "+%d Tanga! Ulashish mukofoti berildi." % earned
			elif Global.current_lang == "DEU": ok_msg = "+%d Münzen! Teilen-Belohnung erhalten." % earned
			elif Global.current_lang == "FRA": ok_msg = "+%d Pièces ! Récompense de partage reçue." % earned
			_show_share_toast(ok_msg, true)
	else:
		var retry_msg = "Ödül için sonucu bir uygulamada paylaşıp oyuna dön!"
		if Global.current_lang == "ENG": retry_msg = "Share the result in any app and return for your reward!"
		elif Global.current_lang == "ESP": retry_msg = "¡Comparte el resultado en una app y vuelve por tu premio!"
		elif Global.current_lang == "POR": retry_msg = "Partilha o resultado numa app e volta pela recompensa!"
		elif Global.current_lang == "ITA": retry_msg = "Condividi il risultato in un'app e torna per il premio!"
		elif Global.current_lang == "RUS": retry_msg = "Поделитесь результатом в приложении и вернитесь за наградой!"
		elif Global.current_lang == "UZB": retry_msg = "Mukofot uchun natijani biror ilovada ulashib o'yinga qayting!"
		elif Global.current_lang == "DEU": retry_msg = "Teile das Ergebnis in einer App und kehre für deine Belohnung zurück!"
		elif Global.current_lang == "FRA": retry_msg = "Partagez le score dans une appli et revenez pour votre récompense !"
		_show_share_toast(retry_msg, false)

func _show_share_toast(msg: String, is_success: bool):
	if is_instance_valid(share_toast_panel):
		share_toast_panel.queue_free()
		share_toast_panel = null
	if not is_instance_valid(main_ui_layer):
		return
	var p = PanelContainer.new()
	var sb = StyleBoxFlat.new()
	sb.bg_color = Color8(18, 48, 30, 240) if is_success else active_theme.bg_bottom.darkened(0.45)
	sb.bg_color.a = 0.95
	sb.corner_radius_top_left = 14; sb.corner_radius_top_right = 14
	sb.corner_radius_bottom_left = 14; sb.corner_radius_bottom_right = 14
	sb.border_width_left = 2; sb.border_width_right = 2
	sb.border_width_top = 2; sb.border_width_bottom = 3
	sb.border_color = Color8(110, 255, 145) if is_success else active_theme.accent
	sb.content_margin_left = 16; sb.content_margin_right = 16
	sb.content_margin_top = 10; sb.content_margin_bottom = 10
	p.add_theme_stylebox_override("panel", sb)

	var lbl = Label.new()
	lbl.text = msg
	lbl.add_theme_font_override("font", preload("res://Teko-Bold.ttf"))
	lbl.add_theme_font_size_override("font_size", 20)
	lbl.add_theme_color_override("font_color", Color.WHITE)
	lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	lbl.custom_minimum_size = Vector2(360, 0)
	p.add_child(lbl)

	var vp = get_viewport_rect().size
	p.position = Vector2((vp.x - 392.0) * 0.5, CENTER.y - ARENA_RADIUS - 72.0)
	p.modulate.a = 0.0
	main_ui_layer.add_child(p)
	share_toast_panel = p

	var tw = create_tween()
	tw.tween_property(p, "modulate:a", 1.0, 0.2)
	tw.tween_interval(3.0)
	tw.tween_property(p, "modulate:a", 0.0, 0.3)
	tw.tween_callback(func():
		if is_instance_valid(p):
			p.queue_free()
	)
