extends Node2D

const POST_RADIUS = 4.0
const POST_ELASTICITY = 1.05
const BALL_RADIUS = 56.7
const SPEED = 9
const MIN_SPEED = 6.3
const GRAVITY = 0.005
const FRICTION = 0.999
const BOUNCE_DAMPING = 0.965

var ARENA_CENTER = Vector2.ZERO
var ARENA_RADIUS_LIMIT: float = 279.0
var GRAVITY_CENTER: Vector2 = Vector2.ZERO
var current_team_name = ""
var team_colors = [Color.WHITE, Color.BLACK]
var team_short_name = ""
var logo_texture: Texture2D
var badge_texture: Texture2D  # Mascot badge drawn on top of ball
var hat_texture: Texture2D    # Crown cosmetic worn by favorite team
var is_favorite_team: bool = false
var ball_skin: String = ""
var portrait_mode: String = "badge"
var custom_hat_id: String = ""
var custom_hat_path: String = ""

var velocity = Vector2.ZERO
var mass = 1.0
var nerf_timer = 0
var yellow_nerf_timer = 0
var speed_multiplier = 1.0
var penalty_bonus_active: bool = false

var shadow_color = Color(0, 0, 0, 80.0 / 255.0)
var white = Color.WHITE
var shadow_offset = Vector2(8, 8)

var max_history = 10
var history = []

func init_ball(team_name: String, center_pos: Vector2, _r_limit: float, avoid_pos: Vector2 = Vector2(-9999, -9999)):
	ARENA_CENTER = center_pos
	if _r_limit > 0.0:
		ARENA_RADIUS_LIMIT = _r_limit
	GRAVITY_CENTER = ARENA_CENTER + Vector2(0.0, ARENA_RADIUS_LIMIT)
	current_team_name = team_name # Save the team name so it doesn't default to GS
	var td = Global.get_team_data(team_name)
	team_colors = td.get("colors", [Color.WHITE, Color.BLACK])
	team_short_name = str(td.get("short", team_name.left(3).to_upper()))
	portrait_mode = str(td.get("portrait_mode", "badge"))
	if td.get("type", "") == "custom":
		var custom_skin = str(td.get("ball_skin", ""))
		if custom_skin != "":
			ball_skin = custom_skin
		custom_hat_id = str(td.get("hat_id", ""))
		custom_hat_path = str(td.get("hat_path", ""))
	else:
		custom_hat_id = ""
		custom_hat_path = ""
	
	is_favorite_team = (current_team_name == Global.favorite_team)
	
	hat_texture = null
	if custom_hat_path != "":
		hat_texture = Global.load_external_texture(custom_hat_path, false)
	elif custom_hat_id != "" and custom_hat_id != "none":
		hat_texture = Global.get_hat_texture(custom_hat_id)
	elif is_favorite_team and Global.equipped_hat != "none":
		hat_texture = Global.get_hat_texture(Global.equipped_hat)
	z_index = 6 if hat_texture else 2
	
	logo_texture = Global.get_team_logo(team_name)
	self.set("current_logo_path", team_name)

	# Assign mascot crest or national flag cleanly using team type (prevents POR/BRA club-vs-flag collisions)
	badge_texture = Global.get_team_badge_texture(team_name)
	
	var valid_spawn = false
	var attempts = 0
	while not valid_spawn and attempts < 100:
		var spawn_angle = randf() * TAU
		var spawn_dist = randf_range(20.0, 80.0) 
		position = center_pos + Vector2(cos(spawn_angle), sin(spawn_angle)) * spawn_dist
		if avoid_pos != Vector2(-9999, -9999) and position.distance_to(avoid_pos) < BALL_RADIUS * 2.2:
			attempts += 1
		else:
			valid_spawn = true
	
	var target_angle = (center_pos - position).angle() + randf_range(-0.5, 0.5)
	velocity = Vector2(cos(target_angle), sin(target_angle)) * SPEED
	
	speed_multiplier = 1.0
	nerf_timer = 0
	yellow_nerf_timer = 0
	penalty_bonus_active = false
	
	if not history.is_empty():
		history.clear()

func reset_and_explode(center_pos: Vector2):
	init_ball(current_team_name, center_pos, ARENA_RADIUS_LIMIT) # Uses saved team and arena radius instead of Global.keys()[0]
	for _i in range(20):
		var p_color = team_colors[randi() % team_colors.size()]
		get_parent().create_particle(position, Vector2.ZERO, p_color)

func move():
	speed_multiplier = 1.0
	if nerf_timer > 0:
		speed_multiplier = 0.35
		nerf_timer -= 1
	elif yellow_nerf_timer > 0:
		speed_multiplier = 0.65
		yellow_nerf_timer -= 1
	if penalty_bonus_active:
		speed_multiplier *= 1.10
		
	var current_speed = velocity.length()
	if current_speed < MIN_SPEED:
		if current_speed == 0: velocity = Vector2(1, 0)
		velocity = velocity.normalized() * MIN_SPEED
		
	velocity *= FRICTION
	
	var to_gravity = GRAVITY_CENTER - position
	if to_gravity.length_squared() > 0.0001:
		velocity += to_gravity.normalized() * GRAVITY
	
	position += velocity * speed_multiplier
	
	history.push_front(position)
	if history.size() > max_history:
		history.pop_back()

func collide_wall(center_pos: Vector2, r_limit: float) -> bool:
	var dist = position.distance_to(center_pos)
	if dist > r_limit - BALL_RADIUS:
		var n = (center_pos - position).normalized()
		var overlap = (dist + BALL_RADIUS) - r_limit
		position += n * overlap
		
		var dot = velocity.dot(n)
		velocity -= 2.0 * dot * n
		var bounce_damping = BOUNCE_DAMPING * (1.15 if penalty_bonus_active else 1.0)
		velocity *= bounce_damping
		if penalty_bonus_active and velocity.length() > SPEED * 1.65:
			velocity = velocity.normalized() * (SPEED * 1.65)
		
		var hit_pos = position - n * BALL_RADIUS
		var p_color = team_colors[randi() % team_colors.size()]
		var is_crit = randf() < 0.1
		var particle_count = 12 if is_crit else 8
		var base_vel = n * (6.67 if is_crit else 3.33)
		
		for _i in range(particle_count):
			get_parent().create_particle(hit_pos, base_vel, p_color)
		return true
	return false

func collide_post(post_pos: Vector2) -> bool:
	var dist = position.distance_to(post_pos)
	if dist < BALL_RADIUS + POST_RADIUS:
		var n = (position - post_pos).normalized()
		var overlap = (BALL_RADIUS + POST_RADIUS) - dist
		var dot = velocity.dot(n)
		
		velocity -= 2.0 * dot * n
		var post_elast = POST_ELASTICITY * (1.15 if penalty_bonus_active else 1.0)
		velocity *= post_elast
		if penalty_bonus_active and velocity.length() > SPEED * 1.65:
			velocity = velocity.normalized() * (SPEED * 1.65)
		position += n * overlap
		
		var hit_pos = position - n * BALL_RADIUS
		var p_color = team_colors[randi() % team_colors.size()]
		
		for _i in range(8):
			get_parent().create_particle(hit_pos, n * 4.0, p_color)
		return true
	return false

func _draw():
	for i in range(history.size()):
		var ratio = float(max_history - i) / max_history
		var trail_radius = int(BALL_RADIUS * ratio * 0.8)
		if trail_radius > 0:
			var alpha = ratio * 0.5
			var trail_color = team_colors[0]
			trail_color.a = alpha
			draw_circle(history[i] - position, trail_radius, trail_color)

	draw_circle(shadow_offset, BALL_RADIUS - 2.0, shadow_color)

	var team_data = Global.get_team_data(current_team_name)
	var is_national = str(team_data.get("type", "")) == "national"
	var is_flag_ball = (is_national or portrait_mode == "full_circle") and badge_texture != null

	if is_flag_ball:
		# National team flag completely covers the inside of the ball
		var flag_rect = Rect2(-BALL_RADIUS, -BALL_RADIUS, BALL_RADIUS * 2.0, BALL_RADIUS * 2.0)
		draw_texture_rect(badge_texture, flag_rect, false)
		draw_arc(Vector2.ZERO, BALL_RADIUS - 0.5, 0, TAU, 48, Color(0, 0, 0, 0.25), 1.2, true)
	else:
		draw_circle(Vector2.ZERO, BALL_RADIUS, team_colors[0])

		# Draw alternating stripes using 3 smooth curved polygons instead of 113 draw_line calls
		var stripe_w = (BALL_RADIUS * 2.0) / 6.0
		var c1 = team_colors[1]
		for s_idx in [1, 3, 5]:
			var x_start = -BALL_RADIUS + s_idx * stripe_w
			var x_end = -BALL_RADIUS + (s_idx + 1) * stripe_w
			var pts = PackedVector2Array()
			var step = 4.0
			var x = x_start
			while x <= x_end:
				var y = -sqrt(max(0.0, BALL_RADIUS * BALL_RADIUS - x * x))
				pts.append(Vector2(x, y))
				x += step
			var y_end_top = -sqrt(max(0.0, BALL_RADIUS * BALL_RADIUS - x_end * x_end))
			pts.append(Vector2(x_end, y_end_top))
			x = x_end
			while x >= x_start:
				var y = sqrt(max(0.0, BALL_RADIUS * BALL_RADIUS - x * x))
				pts.append(Vector2(x, y))
				x -= step
			var y_start_bot = sqrt(max(0.0, BALL_RADIUS * BALL_RADIUS - x_start * x_start))
			pts.append(Vector2(x_start, y_start_bot))
			draw_colored_polygon(pts, c1)

	var skin_id = ball_skin if ball_skin != "" else Global.equipped_ball_skin
	Global.draw_ball_skin(self, Vector2.ZERO, BALL_RADIUS, skin_id)
	
	if not is_flag_ball:
		if logo_texture:
			var logo_rect = Global.get_centered_badge_rect(logo_texture, Vector2.ZERO, 80.0, current_team_name)
			draw_texture_rect(logo_texture, logo_rect, false)

		# Draw team mascot badge centered on ball with aspect-ratio preservation & optical parity
		if badge_texture:
			var badge_rect = Global.get_centered_badge_rect(badge_texture, Vector2.ZERO, 82.0, current_team_name)
			draw_texture_rect(badge_texture, badge_rect, false)

	if nerf_timer > 0 or yellow_nerf_timer > 0:
		var crd_w = 12
		var crd_h = 18
		var offset_amount = BALL_RADIUS + 4.0
		var card_top_right = Vector2(offset_amount / 1.414, -offset_amount / 1.414)
		var c_rect = Rect2(card_top_right.x, card_top_right.y - crd_h, crd_w, crd_h)
		
		# If red card is active, it takes precedence in display
		var is_red = nerf_timer > 0
		var visible_alpha = 1.0
		
		var active_timer = nerf_timer if is_red else yellow_nerf_timer
		# Start blinking if time is less than 5 seconds (5 * 60 FPS = 300 frames)
		if active_timer < 300:
			if int(active_timer / 7.5) % 2 == 0: visible_alpha = 0.0
			
		if visible_alpha > 0.0:
			var card_color = Color8(250, 10, 10) if is_red else Color8(255, 220, 0)
			draw_rect(c_rect, card_color)
			draw_rect(c_rect, Color.WHITE, false, 1.0)
	
	# Draw crown / custom hat cosmetic on top of ball
	if hat_texture:
		var active_hat_id = custom_hat_id if (custom_hat_id != "" and custom_hat_id != "none") else Global.equipped_hat
		var h_cfg = Global.get_hat_config(active_hat_id)
		var hat_w = float(h_cfg.get("ball_w", 48.0))
		var hat_h = float(h_cfg.get("ball_h", 36.0))
		var y_overlap = float(h_cfg.get("ball_y_overlap", 12.0))
		if not h_cfg.has("ball_w"):
			if active_hat_id == "viking_helmet":
				hat_w = 78.0
				hat_h = 52.0
				y_overlap = 18.0
			elif active_hat_id == "magic_hat":
				hat_w = 50.0
				hat_h = 42.0
				y_overlap = 12.0
			elif active_hat_id == "player_mask":
				hat_w = 62.0
				hat_h = 44.0
				y_overlap = 25.0
		var hat_rect = Rect2(-hat_w / 2.0, -BALL_RADIUS - hat_h + y_overlap, hat_w, hat_h)
		draw_texture_rect(hat_texture, hat_rect, false)
