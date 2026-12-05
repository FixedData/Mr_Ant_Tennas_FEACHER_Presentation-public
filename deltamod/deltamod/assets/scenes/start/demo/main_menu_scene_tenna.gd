extends Node2D

const V_OFFSET: float = 40
const V_SPACING: float = 50
const SOUL_X_OFFSET: float = -20
const SOUL_Y_OFFSET: float = 1

var menu_option_packed: PackedScene = load("uid://dl643tdkfhwa6")
var options: Dictionary[String, Dictionary] = {
	"play": {},
	"options": {},
	#"credits": {},
	"quit": {}
}

var current: int = 0
var can_interact: bool = true

@onready var soul: Sprite2D = $Soul
@onready var afterimage: Node2D = $afterimage

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	GameManager.song_scene = ''
	get_window().content_scale_size = Vector2(640, 480)
	#Global._correct_window_size()
	
	if !SoundManager.music.playing:
		SoundManager.music.play()
	
	var i: int = 0
	for option in options:
		var instance: MenuOption = menu_option_packed.instantiate()
		instance.text = option.capitalize()
		instance.position.y = V_SPACING * i + V_OFFSET
		instance.position += Vector2(get_window().content_scale_size / 2)
		add_child(instance)
		instance.add_to_group(&"options")
		i += 1
		
	await get_tree().process_frame
	
	scroll(current)
	


func _process(delta: float) -> void:
	var axis: int = Global.get_input_axis_just_pressed(&"menu_up", &"menu_down")
	if axis and can_interact:
		scroll(current + axis)
	
	if Input.is_action_just_pressed(&"menu_accept") and can_interact:
		accept(current)
	
	if OS.is_debug_build() and Input.is_action_just_pressed("chart_editor"):
		DeltaruneSave.unlock_all_flags()

func scroll(i: int) -> void:
	if i != current:
		SoundManager.scroll.play()
	i = wrapi(i, 0, options.size())
	current = i
	
	var nodes = get_tree().get_nodes_in_group(&"options")
	get_tree().set_group(&"options", "modulate", Color.WHITE)
	nodes[i].modulate = Color.YELLOW
	var new_pos: Vector2 = nodes[i].position + Vector2(nodes[i].label.size.x / -2 + SOUL_X_OFFSET, SOUL_Y_OFFSET)
	create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(soul, "position", new_pos, 0.2)

func accept(i: int) -> void:
	can_interact = false
	match options.keys()[i]:
		"play":
			play_song()
			SoundManager.music.stop()
		
		"options":
			SoundManager.play_sound_once("uid://cwahpk2ywmpae")
			soul.visible = false
			afterimage.visible = false
			
			var opt_scene = load(Constants.OPTIONS_MENU_SCENE).instantiate()
			opt_scene.position.x = (640 - opt_scene.size.x) / 2
			opt_scene.position.y = (480 - opt_scene.size.y) / 2
			opt_scene.parent_soul = soul
			
			add_child(opt_scene)
			
			opt_scene.exit.connect(func():
				can_interact = true
				soul.visible = true
				afterimage.visible = true
			)
		
		"credits":
			Global.change_scene_to("res://deltamod/deltamod/assets/menus/credits/credits.tscn")
			SoundManager.music.stop()
		
		"quit":
			SoundManager.music.stop()
			$AudioStreamPlayer.play()
			await $AudioStreamPlayer.finished
			get_tree().quit()

func play_song():
	DeltaUtils.is_story_mode = true
	var sng = load("res://deltamod/deltamod/playable_songs/feacher/META_feacher.res")

	var scene = sng.scene
	if not sng.difficulties["hard"].scene.is_empty():
		scene = sng.difficulties["hard"].scene
		
	GameManager.load_song(sng, "hard")
	
	Global.change_scene_to(scene)
