extends CharacterBody2D
var end = false

const SPEED = 1


func _physics_process(delta: float) -> void:
	if end:
		position.x += randf_range(-3, 3) * delta
		position.y += randf_range(-3, 3) * delta
	var direction := Input.get_axis("soul_left", "soul_right")
	if direction:
		velocity.x = direction * SPEED
	else:
		velocity.x = move_toward(velocity.x, 0, SPEED)
		
	var direction2 := Input.get_axis("soul_up", "soul_down")
	if direction2:
		velocity.y = direction2 * SPEED
	else:
		velocity.y = move_toward(velocity.y, 0, SPEED)
	move_and_slide()

func end2():
	end = true
