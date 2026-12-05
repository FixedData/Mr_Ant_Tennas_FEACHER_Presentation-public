extends Node

@onready var container: VBoxContainer = %container
@onready var soul: AnimatedSprite2D = %soul
@onready var margin_container: MarginContainer = $block/MarginContainer
@onready var afterimage: Node2D = $block/afterimage

var soul_twn: Tween = null

var can_interact: bool = true

## Dictionary of pages of options
var pages: Dictionary[StringName, Array] = {
	&"default": [&"RESUME", &"RESTART", &"CONFIG", &"QUIT"],
	&"charting": [&"Resume", &"Config", &"Restart", &"Return to editor"],
	&"difficulties": [&'Back']
}

## Scene to enter when exiting
var exit_scene: String = 'uid://c3lux2ajoe1g6' # default is chart editor

## The current loaded page from [member pages]
var cur_page: Array = []

## The current index within [member cur_page]
var cur_selected: int = 0

var option_nodes: Array[Node] = []

var changing_difficulty: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if GameManager.current_song:
		if GameManager.current_song.difficulties.is_empty():
			pages.erase(&"Change Difficulty")
		
		for difficulty in GameManager.current_song.difficulties:
			pages.difficulties.append(difficulty)
	else:
		pages.erase(&"Change Difficulty")
		
	match GameManager.play_mode:
		GameManager.PLAY_MODE.CHARTING:
			load_page(&"charting")
		_:
			load_page(&"default")
	
	change_selection(cur_selected)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta) -> void:
	if can_interact:
		var axis = Global.get_input_axis_just_pressed(&"menu_down", &"menu_up")
		
		if axis:
			change_selection(cur_selected - axis)
		if Input.is_action_just_pressed(&"menu_cancel") or Input.is_action_just_pressed(&"menu_accept"):
			select_option(cur_selected)


func load_page(page: String):
	for node in option_nodes:
		node.queue_free()
	
	option_nodes.clear()
	
	
	cur_page = pages.get(page)
	
	var label_settings = LabelSettings.new()
	label_settings.font = load("res://deltamod/deltamod/assets/fonts/default.fnt")
	label_settings.font_size = 12
	
	for i in cur_page:
		var menu_option_instance = Label.new()
		menu_option_instance.label_settings = label_settings
		menu_option_instance.text = i
		
		container.add_child(menu_option_instance)
		option_nodes.append(menu_option_instance)

## Changes selection directly to a given key
func change_selection(i: int):
	SoundManager.scroll.play()
	
	cur_selected = wrapi(i, 0, cur_page.size())
	
	option_nodes[cur_selected].modulate = Color(1, 1, 1)
	
	var new_y = option_nodes[cur_selected].position.y + margin_container.get_theme_constant("margin_top") + \
		option_nodes[cur_selected].size.y * 0.5
	
	if soul_twn:
		soul_twn.kill()
		
	soul_twn = create_tween()
	soul_twn.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(soul, "position:y", new_y, 0.2)

#func 

func select_option(i: int):
	can_interact = false
	var option = cur_page[i]
	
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
	get_tree().paused = false
	Signals.play_unpaused.emit()
	queue_free()

func restart() -> void:
	get_tree().paused = false
	get_tree().reload_current_scene()

func open_options_menu() -> void:
	soul.visible = false
	afterimage.visible = false
	
	var scene: NinePatchRect = load(Constants.OPTIONS_MENU_SCENE).instantiate()
	scene.texture = load("res://deltamod/deltamod/assets/light_world_box_frame_scaled_up.png")
	scene.region_rect.size = Vector2.ONE * 76 * 2
	scene.patch_margin_bottom = 6
	scene.patch_margin_left = 6
	scene.patch_margin_right = 6
	scene.patch_margin_top = 6
	scene.size = Vector2(int(scene.size.x / 1.25),74 * 3)
	scene.MAX_SETTINGS_ON_SCREEN = 7
	
	scene.position.x = $block.position.x + ($block.size.x * 2) + 6
	scene.position.y = $block.position.y
	
	scene.get_node("config title").size.x = scene.region_rect.size.x
	(scene.get_node("config title") as Label).add_theme_font_override(&"font",
		load("res://deltamod/deltamod/assets/fonts/default.fnt"))
	
	(scene.get_node("config title") as Label).add_theme_color_override("font_color", Color.WHITE)
	(scene.get_node("config title") as Label).position.y += 15
	scene.parent_soul = soul
	scene.exit.connect(func():
		can_interact = true
		soul.visible = true
		afterimage.visible = true
	)
	add_child(scene)

func exit_menu() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(DeltaUtils.get_main_menu_scene())

func open_chart_editor() -> void:
	process_mode = Node.PROCESS_MODE_DISABLED
	GameManager.reset_stats()
	Global.change_scene_to(Constants.CHART_EDITOR_SCENE)

func change_difficulty(difficulty: String):
	GameManager.difficulty = difficulty
	GameManager.deaths = 0
	get_tree().paused = false
	get_tree().reload_current_scene()
