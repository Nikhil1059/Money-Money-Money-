extends Node

var score = 0
var bank_money: int = 0
var taiyaki_scene = preload("res://taiyaki.tscn")
var thief_scene= preload("res://thief.tscn")
var thief_timer: float = 0.0
var last_spawn_x: float = 576.0
var rush_timer: float = 10.0
var intro_bill_timer: float = 0.0

var tex_heart_full = preload("res://walk/background/Assets/platformPack_item017.png")
var tex_heart_empty = preload("res://walk/background/Assets/platformPack_item005.png")
var hearts: int = 3
var max_hearts: int = 3

var game_active: bool = false

func _ready() -> void:
	$WalletIcon.pivot_offset = $WalletIcon.size / 2.0
	$HeartsContainer.visible = false
	$StartScreen/VBoxContainer/StartButton.pressed.connect(_on_start_button_pressed)
	$GameOverPanel/VBoxContainer/MenuButton.pressed.connect(_on_menu_button_pressed)
	$Player.visible = false
	$WalletIcon.visible = false
	$Score.visible = false
	$GameOverPanel.visible = false

func start_game() -> void:
	game_active = true
	score = 0
	thief_timer = randf_range(2.0, 5.0)
	$Score.text = "0$"
	$WalletIcon.visible = true
	$Score.visible = true
	$HeartsContainer.visible = true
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
	thief_timer -= delta
	if thief_timer <= 0.0:
		thief_timer = randf_range(15.0, 30.0)
		spawn_thief()
	

	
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
		var min_dist = min(310.0, 180.0 + (score * 4.0))
		var max_dist = min(520.0, 360.0 + (score * 5.0))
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
	
		
func _on_start_button_pressed() ->void:
	get_tree().set_group("demo_bills", "monitoring", false)
	get_tree().call_group("demo_bills", "queue_free")
	$Player.visible = true
	$StartScreen.visible = false
	$Player.has_started = true
	
func lose_heart() -> void:
		if not game_active or hearts <= 0:
			return
		hearts -= 1
		var heart_node = $HeartsContainer.get_child(hearts)
		heart_node.pivot_offset = heart_node.size / 2.0
		
		var tween = create_tween()
		for i in range(3):
			tween.tween_property(heart_node, "texture", tex_heart_empty, 0.08)
			tween.parallel().tween_property(heart_node, "scale", Vector2(1.25, 1.25), 0.08)
			tween.tween_property(heart_node, "texture", tex_heart_full, 0.08)
			tween.parallel().tween_property(heart_node, "scale", Vector2(1.0, 1.0), 0.08)
		tween.tween_property(heart_node, "texture", tex_heart_empty, 0.05)
			
		if hearts <= 0:
			game_active = false
			$Timer.stop()
			$Player.game_over = true
			bank_money += score
			$GameOverPanel/VBoxContainer/CollectedLabel.text = "Collected: $" + str(score) + "\nTotal Bank: $" + str(bank_money)
			$GameOverPanel.visible = true
			
func _on_menu_button_pressed() -> void:
	$GameOverPanel.visible = false
	$Player.visible = false
	$HeartsContainer.visible = false
	$WalletIcon.visible = false
	$Score.visible = false
	hearts = max_hearts
	get_tree().call_group("thieves", "queue_free")
	for i in range(max_hearts):
		$HeartsContainer.get_child(i).texture = tex_heart_full
	$Player.game_over = false
	$Player.has_started = false
	$Player.is_intro = true
	$Player.is_landing = false
	$Player.position = Vector2(576, -60)
	$StartScreen.visible = true
	
func spawn_thief() -> void:
	print("spawning thif")
	var thief = thief_scene.instantiate()
	var from_left = randf() > 0.5
	thief.direction = 1.0 if from_left else -1.0
	thief.z_index = 10
	thief.position = Vector2(-45.0 if from_left else 1197.0, $Player.position.y)
	thief.add_to_group("thieves")
	add_child(thief)
	
func on_thief_steal() -> void:
	if not game_active or score <= 0:
		return
	var stolen = min(score, max(3, int(score * 0.25)))
	score -= stolen
	$Score.text = str(score)+ "$"
	
			
