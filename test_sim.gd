extends Node

var pitch_scene = preload("res://pitch.tscn")
var matches_to_simulate: int = 10
var target_duration: int = 1 # 0 = Kısa (24s), 1 = Normal/Orta (36s), 2 = Uzun (48s)

func _ready():
	Global.is_automation_mode = true
	var args = OS.get_cmdline_user_args()
	for arg in args:
		if arg.begins_with("--duration="):
			target_duration = int(arg.substr("--duration=".length()))
		elif arg.begins_with("--matches="):
			matches_to_simulate = max(1, int(arg.substr("--matches=".length())))
		elif arg.begins_with("--seed="):
			seed(int(arg.substr("--seed=".length())))

	Global.match_duration = target_duration
	var dur_label = "KISA (24s)" if target_duration == 0 else ("ORTA/NORMAL (36s)" if target_duration == 1 else "UZUN (48s)")
	print("=== SIMULATING %d MATCHES | DURATION=%d (%s) ===" % [matches_to_simulate, target_duration, dur_label])

	var keys = Global.TEAMS.keys()
	var total_goals: int = 0
	var min_goals: int = 999
	var max_goals: int = 0
	var zero_goal_matches: int = 0
	var goals_list: Array = []

	for i in range(matches_to_simulate):
		var home_team = keys[randi() % keys.size()]
		var away_team = keys[randi() % keys.size()]
		while away_team == home_team:
			away_team = keys[randi() % keys.size()]

		Global.home_team_name = home_team
		Global.away_team_name = away_team
		Global.match_duration = target_duration

		var pitch = pitch_scene.instantiate()
		add_child(pitch)
		pitch.set_physics_process(false)
		pitch.set_process(false)

		var dt = 1.0 / 60.0
		var safety_frames = 0
		while pitch.state != "FULLTIME" and safety_frames < 20000:
			pitch._physics_process(dt)
			safety_frames += 1

		var s1 = int(pitch.score1)
		var s2 = int(pitch.score2)
		var g = s1 + s2
		total_goals += g
		if g < min_goals:
			min_goals = g
		if g > max_goals:
			max_goals = g
		if g == 0:
			zero_goal_matches += 1
		goals_list.append(g)

		print("Mac %02d: %s %d - %d %s (Toplam: %d gol, %d frame)" % [i + 1, home_team, s1, s2, away_team, g, safety_frames])
		pitch.free()

	goals_list.sort()
	var median_goals: float = 0.0
	var n = goals_list.size()
	if n > 0:
		if n % 2 == 1:
			median_goals = float(goals_list[n / 2])
		else:
			median_goals = (float(goals_list[n / 2 - 1]) + float(goals_list[n / 2])) * 0.5

	var avg = float(total_goals) / float(matches_to_simulate)
	print("=== SUMMARY [%s] ===" % dur_label)
	print("Matches: %d | Total Goals: %d | Avg: %.2f | Median: %.2f | Min: %d | Max: %d | 0-0 Draws: %d" % [
		matches_to_simulate, total_goals, avg, median_goals, min_goals, max_goals, zero_goal_matches
	])
	get_tree().quit()
