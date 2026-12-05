extends Node2D

var can_skip: bool = true

func _ready() -> void:
	
	await get_tree().create_timer(0.5).timeout
	if can_skip:
		$AnimationPlayer.play(&"title")
		
		if not DeltaruneSave.get_flag("unlocked_berdly", false):
			var anim: Animation = $AnimationPlayer.get_animation("title")
			anim.length = 10.3
		
		$AnimationPlayer.animation_finished.connect(change_scene)

func _process(delta: float) -> void:
	
	if (Input.is_action_just_pressed(&"menu_accept") or Input.is_action_just_pressed(&"menu_cancel")) and can_skip:
		change_scene(&"finish")
	

func change_scene(anim: StringName):
	if anim == &"title":
		$AnimationPlayer.play(&"finish")
	elif anim == &"finish":
		can_skip = false
		if randi() % 1000 + 1 == 999 and DeltaruneSave.get_flag("sisu", false) == false:
			get_tree().change_scene_to_file("res://deltamod/deltamod/assets/SUSIE/sisu.tscn")
		else:
			Global.change_scene_to(DeltaUtils.get_main_menu_scene())
