extends Area2D

const RUN_SPEED = 320.0
const ESCAPE_SPEED = 620.0

var direction: float = 1.0
var is_peeking: bool = true
var has_stolen: bool = false

@onready var anim: AnimatedSprite2D = $AnimatedSprite2D
@onready var warning: Label = $WarningLabel

func _ready() -> void:
	body_entered.connect(_on_body_entered)
	anim.flip_h = direction < 0
	anim.visible = false
	warning.position.x = 75.0 if direction > 0 else -95.0
	warning.visible = true
	warning.scale = Vector2(0.5, 0.5)
	var tween = create_tween()
	tween.tween_property(warning, "scale", Vector2(1.2, 1.2), 0.2).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	tween.tween_property(warning, "scale", Vector2(1.0, 1.0), 0.15)
	await get_tree(). create_timer(1.0).timeout
	warning.visible = false
	anim.visible = true
	is_peeking = false
	anim.play("Run")
	
func _process(delta: float) -> void:
	if is_peeking:
		return
	var speed = ESCAPE_SPEED if has_stolen else RUN_SPEED
	position.x += direction * speed * delta
	if position.x < -150.0 or position.x > 1302.0:
		queue_free()
		
func _on_body_entered(body: Node2D) -> void:

	if has_stolen or not body.is_in_group("player"):
		return
	has_stolen = true
	get_parent().on_thief_steal()
