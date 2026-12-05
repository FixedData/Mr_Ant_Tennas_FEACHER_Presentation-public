extends Node

static var first_time: bool = true

# Called when the node enters the scene tree for the first time.
func _init() -> void:
	
	Global.set_volume_display("res://deltamod/_override/deltarune_volume_tray.tscn")
	ProjectSettings.set_setting("rendering/textures/canvas_textures/default_texture_filter", CanvasItem.TextureFilter.TEXTURE_FILTER_NEAREST)
	ProjectSettings.set_setting("rendering/2d/snap/snap_2d_transforms_to_pixel", true)
	ProjectSettings.set_setting("rendering/2d/snap/snap_2d_vertices_to_pixel", true)
	
	#ProjectSettings.set_setting("display/window/size/viewport_width", 640)
	#ProjectSettings.set_setting("display/window/size/viewport_height", 480)
	#DisplayServer.window_set_size(Vector2i(640, 480))
	#
	#Global._correct_window_size()
	if first_time:
		EditorResources.strum_count = 16
		EditorResources.strum_data.append({
			"name": "Third",
			"strums": [8, 11],
			"track": 2,
			"volume": 1,
			"hit_sounds": true,
		})
		EditorResources.strum_data.append({
			"name": "Fourth",
			"strums": [12, 15],
			"track": 3,
			"volume": 1,
			"hit_sounds": true,
		})
		add_soul_input()
		first_time = false
	
	PhysicsServer3D.set_active(false)
	
	GameManager.current_character = "kris"
	
	SoundManager.music.stream = load("uid://d2txfsqboqpsb")
	SoundManager.accept.stream = load("uid://c8hsry8xcb4gu")
	SoundManager.scroll.stream = load("uid://daqjgfxxrl708")
	SoundManager.cancel.stream = load("uid://bas3p1rlp31mi")
	
	DisplayServer.set_icon(load("uid://djs6gofdbi7tk").get_image())
	
	Constants.set_script(preload("uid://02jaro6vu8ds"))
	Signals.set_script(preload("res://deltamod/_override/deltarune_signals.gd"))
	DeltaruneSave.load_save()
	
	
	
	if ModManager.start_scene:
		Global.change_scene_to("uid://rjutlt8pf7k0", &'', false)


func add_soul_input():
	InputMap.add_action(&"soul_left", 0.5)
	InputMap.add_action(&"soul_down", 0.5)
	InputMap.add_action(&"soul_up", 0.5)
	InputMap.add_action(&"soul_right", 0.5)
	
	var key_events = [InputEventKey.new(), InputEventKey.new()]
	
	key_events[0].keycode = KEY_A
	key_events[1].keycode = KEY_LEFT
	
	for key in key_events:
		InputMap.action_add_event(&"soul_left", key)
		
	key_events = [InputEventKey.new(), InputEventKey.new()]
	
	key_events[0].keycode = KEY_S
	key_events[1].keycode = KEY_DOWN
	
	for key in key_events:
		InputMap.action_add_event(&"soul_down", key)
		
	key_events = [InputEventKey.new(), InputEventKey.new()]
	
	key_events[0].keycode = KEY_W
	key_events[1].keycode = KEY_UP
	
	for key in key_events:
		InputMap.action_add_event(&"soul_up", key)
		
	key_events = [InputEventKey.new(), InputEventKey.new()]
	
	key_events[0].keycode = KEY_D
	key_events[1].keycode = KEY_RIGHT
	
	for key in key_events:
		InputMap.action_add_event(&"soul_right", key)
