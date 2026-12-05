extends Node2D
var grav: float = -0.5
var grav2: float = -0.5

@onready var tenna_back_arm: Sprite2D = $TennaBackArm
@onready var tenna_front_arm: Sprite2D = $TennaFrontArm

func _process(delta: float) -> void:
	
	grav += delta * 200.0
	
	
	tenna_back_arm.position.y += grav * delta
	tenna_back_arm.position.x -= 25.0 * delta
	tenna_back_arm.rotation += 0.502 * delta
	
	tenna_front_arm.position.y += grav * delta + (0.2 * delta)
	tenna_front_arm.position.x -= 7.0 * delta
	tenna_front_arm.rotation -= 0.5025 * delta
	
