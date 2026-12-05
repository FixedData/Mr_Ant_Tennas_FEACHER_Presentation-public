extends Node3D
@onready var pl: CharacterBody3D = $"../CharacterBody3D"

#var 

func _physics_process(delta: float) -> void:
	position.x = move_toward(position.x, pl.position.x, delta * 4)
	position.y = move_toward(position.y, pl.position.y, delta * 4)
	position.z = move_toward(position.z, pl.position.z, delta * 4)
	
	var dist = position.distance_to(pl.position)
	if dist < 1:
		get_tree().change_scene_to_file(DeltaConstants.MAIN_MENU_SCENE)
		Input.set_mouse_mode(Input.MOUSE_MODE_VISIBLE)
		DisplayServer.window_set_mode(pl.remembered)
