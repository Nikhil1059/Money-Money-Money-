extends Area2D

var speed = 240.0
var sway_speed: float = 3.0
var sway_amount: float = 35.0
var time_passed: float = 0.0
var start_x: float = 0.0

@onready var main_scene = get_parent()

func _ready() -> void:
	start_x = position.x
	speed = randf_range(210.0, 270.0)
	time_passed = randf_range(0.0, TAU)

func _process(delta: float) -> void:
	time_passed += delta
	position.y += speed*delta
	position.x = start_x + sin(time_passed * sway_speed) * sway_amount
	rotation = sin(time_passed * sway_speed) * 0.25
	if position.y > 700:
		queue_free()


func _on_body_entered(body: Node2D) -> void:
	if body.name == "Player":
		get_parent().update_score()
		queue_free()
	elif body.name == "Ground":
		set_process(false)
		var tween = create_tween()
		tween.tween_property(self, "modulate:a", 0.0, 0.2)
		tween.tween_callback(queue_free)
	
	
