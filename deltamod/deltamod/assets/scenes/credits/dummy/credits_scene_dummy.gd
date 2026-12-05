extends Node2D

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("menu_cancel"):
		Global.change_scene_to("res://deltamod/deltamod/assets/menus/start/start_menu.tscn")
