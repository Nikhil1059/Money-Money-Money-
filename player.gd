extends CharacterBody2D

const SPEED = 400.0
const GRAVITY  = 980.0

@onready var anim: AnimatedSprite2D = $AnimatedSprite2d

func _physics_process(delta: float) -> void:
	
	if  not is_on_floor():
		velocity.y += GRAVITY * delta
	var direction := Input.get_axis("ui_left", "ui_right")
	
	if direction:
		velocity.x = direction * SPEED
		anim.flip_h = direction < 0
		anim.play("Walk")
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		anim.play("Idle")
		
	move_and_slide()
	  
			
