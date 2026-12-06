extends Node
var score = 0
var taiyaki_scene = preload("res://taiyaki.tscn")	
var last_spawn_x: float = 576.0

func _on_timer_timeout() -> void:
	var taiyaki = taiyaki_scene.instantiate()
	
	#picks a spot min 120px away and max 420px away
	var offset = randf_range(120.0, 420.0) * (1 if randf() > 0.5 else -1)
	var spawn_x = clamp(last_spawn_x + offset, 80.0, 1072.0)
	last_spawn_x = spawn_x
	taiyaki.position = Vector2(randf_range(50,1100), -50)
	add_child(taiyaki)

func update_score():
	score += 1
	$Score.text = "Money: " + str(score)
	$Timer.wait_time = max(0.65, 1.4 - (score * 0.015))
