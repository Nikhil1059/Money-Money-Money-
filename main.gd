extends Node

var score = 0
var taiyaki_scene = preload("res://taiyaki.tscn")	
var last_spawn_x: float = 576.0
var rush_timer: float = 10.0

var time_left: float = 5.0
var max_time: float = 5.0
var game_active: bool = false

func start_game() -> void:
	game_active = true
	_on_timer_timeout()
	$Timer.start()

func _process(delta: float) -> void:
	if not game_active:
		return
	rush_timer -= delta
	time_left -= delta
	
	if max_time > 5.0 and time_left <= 5.0:
		max_time = 5.0
	$ClockLabel.text = "%.1fs" % max(0.0, time_left)
	$ClockBar.max_value = max_time
	$ClockBar.value = max(0.0, time_left)
	
	if time_left <= 0.0:
		game_active = false
		$Timer.stop()
		$Player.game_over = true
		$GameOverLabel.visible = true
		print("TIME UP!")
	
func _on_timer_timeout() -> void:
	var taiyaki = taiyaki_scene.instantiate()
	var spawn_x: float
	
	if rush_timer <= 0.0:
		rush_timer = randf_range(9.0, 11.5)
		if last_spawn_x < 576.0:
			spawn_x = randf_range(820.0, 980.0)
		else:
			spawn_x = randf_range(170.0, 330.0)
		taiyaki.make_gold_bar()
	else:
		var direction_sign = 1.0 if randf() > 0.5 else -1.0
		var min_dist = min(450.0, 220.0 + (score * 8.0))
		var max_dist = min(720.0, 480.0 + (score * 8.0))
		var offset = randf_range(120.0, 420.0) * direction_sign
		
		if last_spawn_x + offset > 1072.0 or last_spawn_x + offset < 80.0:
			offset = -offset
		spawn_x = clamp(last_spawn_x + offset, 80.0, 1072.0)
			
	last_spawn_x = spawn_x
	taiyaki.position = Vector2(spawn_x, -50)
	add_child(taiyaki)

func update_score(points: int = 1) -> void:
	score += points
	$Score.text = "Money: " + str(score)
	$Timer.wait_time = max(0.8, 1.4 + (score * 0.02))
	
	if points >= 3:
		max_time = 8.0
		time_left = min(max_time, time_left + 2.8)
	else:
		var bonus_time = max(0.85, 1.85 - (score * 0.04))
		time_left = min(max_time, time_left + bonus_time)
