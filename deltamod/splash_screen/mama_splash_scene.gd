extends Node2D

var pressed: bool = false

#func _ready() -> void:
	#get_window().content_scale_size = Vector2(640, 480)
	#Global._correct_window_size()


func _process(delta: float) -> void:
	if OS.is_debug_build() and Input.is_action_just_pressed("menu_accept") and not pressed:
		exit()

func exit():
	pressed = true
	$AnimationPlayer2.play("exit")

func change_scene():
	if DeltaruneSave.get_flag("first_time", true):
		Global.change_scene_to(DeltaConstants.OFFSET_CALIBRATION_SCENE, &"")
	else:
		Global.change_scene_to(DeltaConstants.TITLE_SCENE, &"")
