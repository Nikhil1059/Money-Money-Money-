extends Node

var score = 0
var taiyaki_scene = preload("res://taiyaki.tscn")	
var last_spawn_x: float = 576.0
var rush_timer: float = 10.0
var intro_bill_timer: float = 0.0

var time_left: float = 7.0
var max_time: float = 7.0
var game_active: bool = false

func _ready() -> void:
	$WalletIcon.pivot_offset = $WalletIcon.size / 2.0
	$ClockBar.self_modulate = Color(0.2, 0.85, 0.35)
	$StartScreen/VBoxContainer/StartButton.pressed.connect(_on_start_button_pressed)
	$Player.visible = false
	$WalletIcon.visible = false
	$Score.visible = false
	$ClockBar.visible = false
	$ClockLabel.visible = false

func start_game() -> void:
	game_active = true
	$WalletIcon.visible = true
	$Score.visible = true
	$ClockBar.visible = true
	$ClockLabel.visible = true
	_on_timer_timeout()
	$Timer.start()

func _process(delta: float) -> void:
	
	if $StartScreen.visible:
		intro_bill_timer -= delta
		if intro_bill_timer <= 0.0:
			intro_bill_timer = 0.16
			var demo_bill = taiyaki_scene.instantiate()
			demo_bill.position= Vector2(randf_range(60.0, 1092.0), -50)
			demo_bill.add_to_group("demo_bills")
			add_child(demo_bill)
		return
	
	if not game_active:
		return
	rush_timer -= delta
	time_left -= delta
	
	if max_time > 7.0 and time_left <= 7.0:
		max_time = 7.0
	$ClockLabel.text = "%.1fs" % max(0.0, time_left)
	$ClockBar.max_value = max_time
	$ClockBar.value = max(0.0, time_left)
	
	if time_left <= 1.8:
		$ClockBar.self_modulate = Color(0.95, 0.2, 0.2)
	elif time_left <= 3.2:
		$ClockBar.self_modulate = Color(1.0, 0.8, 0.15)
	else:
		$ClockBar.self_modulate = Color(0.2, 0.85, 0.35)
	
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
		var offset = randf_range(min_dist, max_dist) * direction_sign
		
		if last_spawn_x + offset > 1072.0 or last_spawn_x + offset < 80.0:
			offset = -offset
		spawn_x = clamp(last_spawn_x + offset, 80.0, 1072.0)
			
	last_spawn_x = spawn_x
	taiyaki.position = Vector2(spawn_x, -50)
	add_child(taiyaki)

func update_score(points: int = 1) -> void:
	if not game_active:
		return
	score += points
	$Score.text = str(score) + "$"
	$WalletIcon.scale = Vector2(1.05, 1.05)
	var tween= create_tween()
	tween.tween_property($WalletIcon, "scale", Vector2(0.8, 0.8), 0.18).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	$Timer.wait_time = clamp(1.45 - (score * 0.008), 1 , 1.45)
	
	if points >= 3:
		max_time = 8.5	
		time_left = min(max_time, time_left + 3.2)
	else:
		var bonus_time = $Timer.wait_time + 0.35
		time_left = min(max_time, time_left + bonus_time)
		
func _on_start_button_pressed() ->void:
	get_tree().set_group("demo_bills", "monitoring", false)
	get_tree().call_group("demo_bills", "queue_free")
	$Player.visible = true
	$StartScreen.visible = false
	$Player.has_started = true
