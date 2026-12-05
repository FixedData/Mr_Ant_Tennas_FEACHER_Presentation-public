extends BasicSong
class_name DeltaSong

var NOTE_DIM: Color = Color.INDIAN_RED

@export var can_show_attack_decal: bool = true

@export_enum("tenna","berdly","knight") var enemy_attack_decal: int = 0 : 
	set(v):
		enemy_attack_decal = v
		preload_demage_decal()
var damage_decal_node_preload: GDScript = load("res://deltamod/deltamod/assets/game/damage_decal.gd")
var damage_decal: SpriteFrames

var can_kill: bool = true


func _enter_tree() -> void:
	if not is_in_group(&"deltaSong"):
		add_to_group(&"deltaSong")

func _ready() -> void:
	
	var ps = get_tree().get_first_node_in_group("playstate")
	if ps:
		ps.song_starts_immediately = true
		ps.next_scene = DeltaUtils.get_main_menu_scene()
	super()
	get_window().content_scale_size = Vector2(640, 480)
	
	preload_demage_decal()
	
	Signals.character_took_damage.connect(took_damage)
	Signals.settings_loaded.connect(on_settings_loaded)
	on_settings_loaded()

func _process(delta: float) -> void:
	if can_pause and Input.is_action_just_pressed(&"pause"):
		pause()
	
	if Input.is_action_just_pressed(&"kill") and can_kill:
		Signals.play_died.emit()
	
	if Input.is_action_just_pressed(&"chart_editor") and OS.is_debug_build():
		EditorResources.event_editor = false
		EditorResources.song = GameManager.current_song
		EditorResources.difficulty = GameManager.difficulty
		Global.change_scene_to(Constants.CHART_EDITOR_SCENE)

func preload_demage_decal() -> void:
	match enemy_attack_decal:
		# tenna
		0: damage_decal = load("res://deltamod/deltamod/assets/resources/tenna_attack_decal.tres")
		#berdly
		1: damage_decal = load("res://deltamod/deltamod/assets/resources/berdly_attack_decal.tres")
		#knight
		2: damage_decal = load("res://deltamod/deltamod/assets/resources/knight_attack_decal.tres")

func on_settings_loaded() -> void:
	pass


func died() -> void:
	Global.manual_pause = true
	
	var scene = load("res://deltamod/deltamod/assets/scenes/gameovers/general/gameover_common.tscn").instantiate()
	add_child(scene)
	
	get_tree().paused = true
	playstate.paused = true

func took_damage(_char: DeltaruneCharacter, dmg: int):
	if can_show_attack_decal:
		var node = damage_decal_node_preload.new()
		
		node.sprite_frames = damage_decal
		
		node.position = _char.position
		node.scale = _char.scale
		
		_char.add_sibling(node)

func note_hit(note: BasicNote, lane: int, hit_time: float, strum_manager: StrumManager) -> void:
	var group: StringName = get_group_from_note_or_manager(note, strum_manager)
	var anim_to_play: String = note.anim_prefix + get_direction(lane)
	
	if not note.no_animation:
		get_tree().call_group(group, &"play_animation", anim_to_play,
			Character.AnimContext.SING, true)
		
		get_tree().call_group(group, &"set_sing_timer")

func note_miss(note: Note, lane: int, strum_manager: StrumManager) -> void:
	pass

func note_holding(note: Note, lane: int, hold_difference: float, strum_manager: StrumManager) -> void:
	var group: StringName = get_group_from_note_or_manager(note, strum_manager)
	get_tree().call_group(group, &"set_sing_timer")

func get_group_from_note_or_manager(note: Note, manager: StrumManager) -> StringName:
	return &"player" if not manager.enemy_slot else &"enemy"

func get_id_from_group(grp: StringName) -> int:
	if grp == &"player":
		return 0
	return 1
