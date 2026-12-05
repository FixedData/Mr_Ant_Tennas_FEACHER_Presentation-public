extends Node

@export var tenna_stage: Node2D

@export var transition_static: Sprite2D
@export var characters: Array[Character]

@export var fire_event: Node2D
@export var horse_event: Node2D
@export var rockstar_event: Node2D
@export var chef_event: Node2D
@export var crowds: Array[Node]
@export var cutscene: VideoStreamPlayer
@export var camera: Camera2D
@export var battle_ui: DeltaBattleUI
@export var tv_time_marker: Marker2D
@export var subtitles: Label
@export var outro_tenna_animation: AnimationPlayer
@export var outro_tenna: AnimatedSprite2D
@export var outro_black: ColorRect
@export var gash_transition: Node2D

@onready var ui: DarkworldUI = get_tree().get_first_node_in_group(&"ui")
@onready var note_frame: AnimatedSprite2D = ui.get_node(^"note_frame")
@onready var player_strums: Node2D = ui.get_node(^"Player")
@onready var crowd: Node2D = tenna_stage.get_node(^"GameshowCrowd")
@onready var tenna_start_position: Vector2 = tenna.position

var camera_twn: Tween
var fire_twn: Tween

var tenna: Character :
	get():
		return characters[characters.size() - 1]

func _ready() -> void:
	Signals.play_conductor_step_hit.connect(play_conductor_step_hit)
	Signals.play_conductor_beat_hit.connect(play_conductor_beat_hit)
	Signals.play_new_event.connect(play_new_event)
	
	tenna_stage.get_node(^"%score label").label_settings.outline_color = Color("0300fa")



func play_conductor_step_hit(step: int, measure: int) -> void:
		pass

func play_conductor_beat_hit(step: int, measure: int) -> void:
	pass

func play_new_event(time: float,event_name: String, params: Array) -> void:
	match event_name:
		"subtitles":
			subtitles.text = params[0]
		"comment":
			match params[0]:
				"darken/crowd":
					var twn = create_tween().set_parallel()
					twn.tween_property(tenna_stage, "modulate", Color(0.5,0.5,0.5,1.0), GameManager.conductor.seconds_per_beat * 2.0)
					twn.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
					twn.tween_property(crowd, "position:y", -20, GameManager.conductor.seconds_per_beat * 2)
					
					change_spotlights(true, GameManager.conductor.seconds_per_beat * 2)
					
				
				"switch_static_vis":
					transition_static.visible = not transition_static.visible
					get_tree().set_group(&"enemy", &"current_context", Character.AnimContext.NONE)
				"fire":
					fire_event.visible = true
					
					var b: float = GameManager.conductor.seconds_per_beat
					change_spotlights(false, b * 2)
					
					var twn1 = create_tween().set_parallel()
					
					twn1.tween_property(tenna_stage, ^"modulate", Color.WHITE, b * 4.0)
					twn1.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
					twn1.tween_property(crowd, ^"position:y", 200, b * 4)
					
					var fire = fire_event.get_node(^"Fire")
					var blend_rect = fire_event.get_node(^"ColorRect")
					
					fire.can_update = true
					
					fire_twn = create_tween().set_parallel()
					fire_twn.tween_property(blend_rect, "color:a", 0.6, b)
					fire_twn.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
					fire_twn.tween_property(fire, "position:y", 416, b * 2.0)
					fire_twn.tween_property(tenna_stage.get_node(^"%stars"), ^"modulate", Color(6.228, 0.0, 0.0), b * 2)
					fire_twn.tween_property(tenna_stage.get_node(^"%score label").label_settings, ^"outline_color", Color(1, 0, 0), b * 2)
					
				"stop_fire":
					var b: float = GameManager.conductor.seconds_per_beat
					
					if fire_twn:
						fire_twn.kill()
					fire_twn = create_tween() .set_parallel()
					
					fire_twn.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC)
					fire_twn.tween_property(fire_event.get_node(^"Fire"), "position:y", 640, b)
					
					fire_twn.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_LINEAR)
					
					fire_twn.tween_property(fire_event.get_node(^"ColorRect"), "color:a", 0.0, b)
					fire_twn.tween_property(tenna_stage.get_node(^"%stars"), ^"modulate:", Color.WHITE, b)
					fire_twn.tween_property(tenna_stage.get_node(^"%score label").label_settings, ^"outline_color", Color("0300fa"), b)
					
					
					fire_event.process_mode = Node.PROCESS_MODE_DISABLED
					
					fire_twn.tween_property(tenna_stage, "modulate", Color(0.0, 0.0 ,0.0, 1.0), b * 3.0)
					
					
					get_tree().call_group(&"enemy", &"play_animation", &"backshot", Character.AnimContext.SPECIAL)
					
				"pre_cutscene":
					var b: float = GameManager.conductor.seconds_per_beat
					
					camera_twn = create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_EXPO)
					camera_twn.tween_property(camera, "position:y", -480 / 2, b * 4)
				"cutscene":
					change_notes_visibility(false)
					battle_ui.init_battle_ui(true)
					
					create_tween().tween_property(cutscene, "modulate:a", 1.0, 1.0)
					cutscene.play()
				"reveal_notes":
					change_notes_visibility(true, true)
					
					if camera_twn:
						camera_twn.kill()
					
					# while here lets fix dat.
					crowd.visible = true
					tenna_stage.modulate = Color.WHITE
					camera.position.y = 270
					rockstar_event.visible = false
					for crowd in crowds: crowd.visible = false
					
					tenna_stage.get_node(^"%score label").label_settings.outline_color = Color("0300fa")
					tenna_stage.get_node(^"%stars").modulate = Color.WHITE
					
					for _char in characters: _char.visible = true
				
				"move_tenna_tv_time":
					tenna.play_animation(&"tv_time", Character.AnimContext.LOCKED)
					tenna.global_position = tv_time_marker.position
					
					
				"fade_out_cutscene":
					create_tween().tween_property(cutscene, "modulate:a", 0.0, Global.string_to_time("1b"))
					
				"return_to_stage":
					
					change_notes_visibility(true)
					battle_ui.init_battle_ui()
					await create_tween().tween_property(tenna, "position", tenna_start_position, 0.2).finished
					tenna.current_context = Character.AnimContext.NONE
					tenna.dance()
					var b: float = GameManager.conductor.seconds_per_beat
					
					crowd.visible = true
					crowd.position.y = 200
					create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).tween_property(crowd, ^"position:y", -20, b * 4)
					
					cutscene.visible = false
				"rockstar_event":
					crowd.visible = false
					rockstar_event.visible = true
					for actor in characters: actor.visible = false
					rockstar_event.get_node(^"bitch dance").play("dance")
					for crowd in crowds: crowd.visible = true
				
				"rockstar_event_no_restart":
					crowd.visible = false
					rockstar_event.visible = true
					for actor in characters: actor.visible = false
					for crowd in crowds: crowd.visible = true
					
				"chef_event":
					crowd.visible = false
					chef_event.visible = true
					for actor in characters: actor.visible = false
					for crowd in crowds: crowd.visible = true
					
				"horse_event":
					crowd.visible = false
					horse_event.visible = true
					for crowd in crowds: crowd.visible = true
					
					for actor in characters: actor.visible = false
					
				"normal_stage":
					crowd.visible = true
					fire_event.visible = false
					rockstar_event.visible = false
					horse_event.visible = false
					chef_event.visible = false
					for crowd in crowds: crowd.visible = false
					
					for _char in characters: _char.visible = true
				"normal_stage2":
					crowd.visible = true
					fire_event.visible = false
					rockstar_event.visible = false
					horse_event.visible = false
					chef_event.visible = false
					for crowd in crowds: crowd.visible = false
					
					for _char in characters: _char.visible = true
					tenna.visible = false
				"outro_tenna":
					outro_tenna.visible = true
					tenna.visible = false
					outro_tenna_animation.play("outro")
				"cut_to_black":
					crowd.visible = false
					outro_black.color.a = 1.0
					tenna.visible = false
					outro_tenna_animation.play("outro2")
					for child in ui.get_children(): child.visible = false
					
					subtitles.visible = true
					#ui.visible = false
				"tenna_back":
					tenna.visible = true
					outro_tenna.visible = false
				"kill_tenna":
					if DeltaUtils.is_story_mode:
						gash_transition.kill_tenna()


func _on_cutscene_finished() -> void:
	cutscene.visible = false


func change_notes_visibility(v: bool, no_border: bool = false):
	var b: float = GameManager.conductor.seconds_per_beat * 2
	
	var twn = create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)
	
	var mult = -1.0 if SettingsManager.data.downscroll else 1.0
	var offset = -200 * mult
	
	var backing_pos = 0
	var strum_pos = ui.player_strum_y * mult
	
	if not v:
		
		player_strums.position.y = strum_pos
		note_frame.offset.y = 0.0
		
		backing_pos = offset
		strum_pos = (ui.player_strum_y * mult + offset)
		twn.set_ease(Tween.EASE_IN)
	else:
		if not is_equal_approx(player_strums.position.y, strum_pos):
			player_strums.position.y = (ui.player_strum_y * mult + offset)
		note_frame.offset.y = offset
	
	if not no_border:
		twn.tween_property(note_frame, "offset:y", backing_pos, b)
		twn.tween_property(note_frame, "modulate:a", int(v), b)
	twn.tween_property(player_strums, "position:y", strum_pos, b)
	twn.tween_property(player_strums, "modulate:a", int(v), b)

var spotlight_twn: Tween
func change_spotlights(v: bool, time: float) -> void:
	var mod = 0.3 if v else 0.0
	
	if spotlight_twn:
		spotlight_twn.kill()
	
	spotlight_twn = create_tween().set_parallel()
	
	for _char in characters:
		spotlight_twn.tween_property(_char.get_node(^"spotlight"), "modulate:a", mod, time)
