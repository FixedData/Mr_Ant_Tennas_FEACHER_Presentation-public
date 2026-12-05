extends Node

@export var stage_actors: Array[Character] = []

@export var tenna_stage: Node2D

@export var fire_event: Node2D

@export var rockstar_event: Node2D

@export var chef_event: Node2D

@export var transition_static: Sprite2D

@onready var crowd: Node2D = tenna_stage.get_node(^"GameshowCrowd")


func _ready() -> void:
	
	tenna_stage.get_node(^"Control/VBoxContainer/score label").label_settings.outline_color = Color("0300fa")
	crowd.position.y = 200
	
	Signals.play_conductor_step_hit.connect(play_conductor_step_hit)
	Signals.play_conductor_beat_hit.connect(play_conductor_beat_hit)
	Signals.play_song_start.connect(play_song_start)
	Signals.play_song_finished.connect(play_song_finished)
	Signals.play_note_hit.connect(play_note_hit)
	Signals.play_note_miss.connect(play_note_miss)
	Signals.play_note_holding.connect(play_note_holding)
	Signals.play_note_created.connect(play_note_created)
	Signals.play_new_event.connect(play_new_event)
	Signals.play_combo_break.connect(play_combo_break)

func play_conductor_step_hit(step: int, measure: int) -> void:
	pass

func play_conductor_beat_hit(step: int, measure: int) -> void:
	pass

func play_song_start() -> void:
	pass

func play_song_finished() -> void:
	pass

func play_note_hit(note: Note, lane: int, hit_time_difference: float, strum_manager: StrumManager) -> void:
	pass

func play_note_miss(note: Note, lane: int, strum_manager: StrumManager) -> void:
	pass

func play_note_holding(note: Note, lane: int, hold_delta: float, strum_manager: StrumManager) -> void:
	pass

func play_note_created(note: Note, strum: Strum) -> void:
	pass

func play_new_event(time: float,event_name: String, params: Array) -> void:
	match event_name:
		"comment":
			match params[0]:
				"darken/crowd":
					
					
					
					var twn = create_tween().set_parallel()
					twn.tween_property(tenna_stage, "modulate", Color(0.5,0.5,0.5,1.0), GameManager.conductor.seconds_per_beat * 2.0)
					twn.set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
					twn.tween_property(crowd, "position:y", 0, GameManager.conductor.seconds_per_beat * 2)
				
				"end_darken":
					pass
					#var twn = create_tween().set_parallel()
					#twn.tween_property(tenna_stage, "modulate", Color.WHITE, GameManager.conductor.seconds_per_beat * 4.0)
					#twn.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
					#twn.tween_property(crowd, "position:y", 200, GameManager.conductor.seconds_per_beat * 4)
				"fire":
					var b: float = GameManager.conductor.seconds_per_beat
					var twn1 = create_tween().set_parallel()
					twn1.tween_property(tenna_stage, "modulate", Color.WHITE, b * 4.0)
					twn1.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
					twn1.tween_property(crowd, "position:y", 200, b * 4)
					
					var fire = fire_event.get_node("Fire")
					var blend_rect = fire_event.get_node("ColorRect")
					
					fire.can_update = true
					
					var twn = create_tween().set_parallel()
					twn.tween_property(blend_rect, "color:a", 0.6, b)
					twn.set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
					twn.tween_property(fire, "position:y", 416, b * 2.0)
					twn.tween_property(tenna_stage.get_node(^"ColorRect/Parallax2D/AnimatedSprite2D"), "modulate:", Color(6.228, 0.0, 0.0), b * 2)
					twn.tween_property(tenna_stage.get_node(^"Control/VBoxContainer/score label").label_settings, "outline_color", Color(1, 0, 0), b * 2)
				
				"stop_fire":
					fire_event.visible = false
					fire_event.process_mode = Node.PROCESS_MODE_DISABLED
					#tenna_stage.modulate = Color.WHITE
					var twn = create_tween()
					twn.tween_property(tenna_stage, "modulate", Color(0.0, 0.0 ,0.0, 1.0), GameManager.conductor.seconds_per_beat * 3.0)
					get_tree().call_group(&"enemy", &"play_animation", &"backshot", Character.AnimContext.SPECIAL)
				
				"switch_static_vis":
					transition_static.visible = not transition_static.visible
					get_tree().set_group(&"enemy", &"current_context", Character.AnimContext.NONE)
					
				
				"rockstar_event":
					rockstar_event.visible = true
					for actor in stage_actors: actor.visible = false
				
				"chef_event":
					chef_event.visible = true
					for actor in stage_actors: actor.visible = false
				
					
				_:
					pass

func play_combo_break() -> void:
	pass
