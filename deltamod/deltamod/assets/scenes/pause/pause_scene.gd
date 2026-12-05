extends Node

@onready var afterimage: Node2D = $afterimage
@onready var soul: AnimatedSprite2D = %soul
@onready var options: HBoxContainer = $"y offset/options"
@onready var text_rect: TextureRect = $"y offset/text rect"
@onready var animation_player: AnimationPlayer = $AnimationPlayer

@onready var time_box: VBoxContainer = $"y offset/time box"
@onready var label: Label = $"y offset/time box/Label"
@onready var y_offset: Control = $"y offset"


var color_rect: ColorRect

## Dictionary of pages of options
var pages: Dictionary[StringName, Array] = {
	&"default": [&"Resume", &"Restart", &"Config", &"Quit"],
	&"charting": [&"Resume", &"Restart", &"Config", &"Quit"],
	&"difficulties": [&'Back']
}

## Scene to enter when exiting
var exit_scene: String = 'uid://dpu0uppx4yioi' # default is chart editor

## The current loaded page from [member pages]
var cur_page: Array = []

## The current index within [member cur_page]
var cur_selected: int = 0

var option_nodes: Array[Node] = []

var changing_difficulty: bool = false

var cursor_tween: Tween = null

var can_interact: bool = true

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	exit_scene = DeltaUtils.get_main_menu_scene()
	
	if GameManager.current_song:
		if GameManager.current_song.difficulties.is_empty():
			pages.get(&"default").remove_at(pages.get(&"default").find(&"Change Difficulty"))
		
		for difficulty in GameManager.current_song.difficulties:
			pages.difficulties.append(difficulty)
	else:
		pages.get(&"default").remove_at(pages.get(&"default").find(&"Change Difficulty"))
		
	match GameManager.play_mode:
		GameManager.PLAY_MODE.CHARTING:
			load_page(&"charting")
		_:
			load_page(&"default")
	
	if GameManager.conductor:
		label.text = Global.format_time(GameManager.conductor.time, false)
	
	
	var ui: CanvasLayer = get_tree().get_first_node_in_group("ui")
	
	if ui:
		color_rect = ColorRect.new()
		color_rect.size = ui.get_viewport().get_visible_rect().size
		color_rect.position = - ui.offset
		color_rect.z_index = -1
		
		color_rect.color = Color(0, 0, 0, 0)
		ui.add_child(color_rect)
		
		create_tween().tween_property(color_rect, "color", Color(0.0, 0.0, 0.0, 0.3), 0.1)
	
	change_selection(cur_selected)
	
	offset_soul_onto_kris()

	time_box.visible = true
	
	animation_player.play(&"appear")
	
	SoundManager.play_sound_once("uid://degs7t3s4tb6x")
	

func _exit_tree() -> void:
	if color_rect:
		color_rect.queue_free()

func offset_soul_onto_kris():
	
	move_cursor(cur_selected, true)
	var kris = get_tree().get_first_node_in_group(&"player")
	if kris:
		var offset: Vector2 = get_kris_screen_position()
		offset.x -= (7 * 0.5)
		offset.y += (7 * 0.5)
		
		soul.offset = offset - soul.global_position
		
		var twn = create_tween()
		twn.tween_property(soul, "offset", Vector2.ZERO, 0.2)

func send_soul_to_kris(): #confusing names
	var kris = get_tree().get_first_node_in_group(&"player")
	if kris:
		var offset: Vector2 = get_kris_screen_position()
		
		offset.x -= (7 * 0.5)
		offset.y += (7 * 0.5)
		
		var twn = create_tween()
		twn.tween_property(soul, "position", offset, 0.07)

func get_kris_screen_position() -> Vector2:
	var kris = get_kris()
	if not kris:
		return Vector2.ZERO
	var cast = kris as Node2D
	var anim_player = kris.animation_player as AnimatedSprite2D
	
	var offset: Vector2 = Vector2.ZERO
	
	offset = cast.get_global_transform_with_canvas().get_origin() / 2.0
	offset += anim_player.offset

	return offset

func get_kris() -> Node2D:
	for node in get_tree().get_nodes_in_group(&"player"):
		if node.is_visible_in_tree():
			return node
	
	return null
# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta) -> void:
	if can_interact:
		var axis = Global.get_input_axis_just_pressed(&"menu_right", &"menu_left")
		
		if axis:
			change_selection(cur_selected - axis)
		if Input.is_action_just_pressed(&"menu_accept"):
			select_option(cur_selected)

func load_page(page: String):
	for node in option_nodes:
		node.queue_free()
	
	option_nodes.clear()
	
	cur_page = pages.get(page)
	
	var frames: SpriteFrames = load("uid://bf7qujc5jjdn0")
	
	for i in cur_page:
		var menu_option_instance = TextureButton.new()
		menu_option_instance.mouse_filter = Control.MOUSE_FILTER_IGNORE
		menu_option_instance.texture_normal = frames.get_frame_texture(i.to_lower() + '_i', 0)
		menu_option_instance.texture_pressed = frames.get_frame_texture(i.to_lower() + '_s', 0)
		menu_option_instance.custom_minimum_size = Vector2(0, 52)
		menu_option_instance.toggle_mode = true
		
		options.add_child(menu_option_instance)
		option_nodes.append(menu_option_instance)
	
	await get_tree().process_frame
	time_box.position = options.position
	time_box.position.x += options.size.x + options.get_theme_constant("separation") * 0.5

## Changes selection directly to a given key
func change_selection(i: int):
	SoundManager.scroll.play()
	
	option_nodes[cur_selected].button_pressed = false
	
	cur_selected = wrapi(i, 0, cur_page.size())
	
	option_nodes[cur_selected].button_pressed = true
	
	move_cursor(cur_selected)
	
	var text_frames = load("uid://bmnqrybtrnqqv")
	
	text_rect.texture = text_frames.get_frame_texture(cur_page[cur_selected].to_lower(), 0)
	

func move_cursor(idx: int, instant: bool = false):
	var cur_label: Control = option_nodes[idx]
	
	var new_p = cur_label.global_position + -y_offset.position
	
	# 20x20 is soul size u can guess the numbers im using are now
	#new_p.y += (cur_label.size.y - 20) / 2 + 10 
	#new_p.x += cur_label.size.x - cur_label.get_minimum_size().x - 20
	
	new_p.x += cur_label.size.x * 0.25
	new_p.y += cur_label.size.y * 0.25
	
	
	if cursor_tween:
		cursor_tween.kill()
		
	if instant:
		soul.position = new_p
	else:
		cursor_tween = create_tween()
		cursor_tween.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(soul, "position", new_p, 0.2)


func select_option(i: int):
	var option = cur_page[i]
	SoundManager.play_sound_once("uid://cwahpk2ywmpae")
	can_interact = false
	
	match option.to_lower():
		&"resume": resume()
		&"config": open_options_menu()
		&"restart": restart()
		&"quit": exit_menu()
		&"return to editor": open_chart_editor()
		
		&"change difficulty":
			load_page(&"difficulties")
			change_selection(0)
			changing_difficulty = true
		
		&"back":
			load_page(&"default")
			change_selection(0)
			changing_difficulty = false
		_:
			if changing_difficulty:
				change_difficulty(option)

func resume() -> void:
	animation_player.play(&"hide")
	if color_rect:
		create_tween().tween_property(color_rect,"color", Color(0,0,0,0), 0.05)
	send_soul_to_kris()
	await animation_player.animation_finished
	SoundManager.play_sound_once("uid://bplm1d5lf717k")
	
	get_tree().paused = false
	Signals.play_unpaused.emit()
	queue_free()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func open_options_menu() -> void:
	#process_mode = Node.PROCESS_MODE_DISABLED
	soul.visible = false
	afterimage.visible = false
	
	var scene: Control = load(Constants.OPTIONS_MENU_SCENE).instantiate()
	scene.scale = Vector2(0.5,0.5)
	scene.position.x = (320 - (scene.size.x * 0.5)) / 2.0
	scene.position.y = (240 - (scene.size.y * 0.5)) / 2.0
	scene.parent_soul = soul
	scene.exit.connect(func():
		can_interact = true
		soul.visible = true
		afterimage.visible = true
	)
	
	add_child(scene)
	#Global.change_scene_to(Constants.OPTIONS_MENU_SCENE)

func exit_menu() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(exit_scene)

func open_chart_editor() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(Constants.CHART_EDITOR_SCENE)

func change_difficulty(difficulty: String):
	GameManager.difficulty = difficulty
	GameManager.deaths = 0
	get_tree().paused = false
	get_tree().reload_current_scene()
