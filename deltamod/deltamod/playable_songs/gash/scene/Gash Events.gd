extends Node

@onready var playstate: DeltaPlayState = get_tree().get_first_node_in_group(&"playstate")

@export var rimlight_node: Node2D
@export var knight_stage: Node2D
@export var knight_stage2: Node2D
@export var battle_ui: DeltaBattleUI
@export var phase3: Control
@export var knight_final: Node2D
@export var fountain: Node2D
@export var knight: Character

@export var slash_effect: Parallax2D
@export var black_cover: ColorRect

@export var glass_handler: Node
@export var note_frame: AnimatedSprite2D

var cycle_rim: bool = false

func _ready() -> void:
	Signals.play_conductor_step_hit.connect(play_conductor_step_hit)
	Signals.play_conductor_beat_hit.connect(play_conductor_beat_hit)
	Signals.play_song_start.connect(play_song_start)
	Signals.play_song_finished.connect(play_song_finished)
	Signals.play_note_hit.connect(play_note_hit)
	Signals.play_note_miss.connect(play_note_miss)
	Signals.play_note_holding.connect(play_note_holding)
	Signals.play_note_created.connect(play_note_created)
	Signals.play_new_event.connect(play_new_event)
	
	rimlight_node.material.set_shader_parameter('rim_strength', 0.0)
	rimlight_node.material.set_shader_parameter("modulate",Color.WHITE)
	rimlight_node.material.set_shader_parameter("rim_color", Color("#abb3ff"))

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
				"kill_ralsei":
					var coords = get_tree().get_first_node_in_group(&'ralsei')
					
					
					#var strums = get_tree().get_nodes_in_group(&"strums")
					#for strum: Strum in strums[0].strums:
						#for note in strum.note_list:
							#note.cancel_out_movement()
					note_frame.visible = false
					
					glass_handler.shake()
					
					await slash_effect.slash_at_coords(coords.get_transform().get_origin())
					
					glass_handler.shatter()
					
					battle_ui.delta_health_manager.kill_char(&"ralsei")
				"resolve_scrolling":
					pass
					#var strums = get_tree().get_nodes_in_group(&"strums")
					#
					#for strum: Strum in strums[0].strums:
						#for note in strum.note_list:
							#note.canceled_movement = false
							#create_tween().tween_property(note, "visual_offset", 0.0 , 0.8)
				"revive_ralsei":
					battle_ui.delta_health_manager.revive_char(&"ralsei")

				"rimlight":
					#battle_ui.delta_health_manager.revive_char(&"ralsei")
					$"../introStuff/Intro".active = false #unfortunately this thing i sbeing weird with me
					
					create_tween().tween_property(rimlight_node.material, "shader_parameter/modulate", Color("#656565"), 1.0)
					create_tween().tween_property(rimlight_node.material, "shader_parameter/rim_strength", 1.0, 1.0)
					create_tween().tween_property(knight_stage, "modulate:a", 0.0, 1.0)
					
				"rimlight_rainbow":
					create_tween().tween_property(knight_stage2, "modulate:a", 1.0, 1.0)
					cycle_rim = true
				"rimlight_end":
					create_tween().tween_property(rimlight_node.material, "shader_parameter/modulate", Color.WHITE, 1.0)
					create_tween().tween_property(rimlight_node.material, "shader_parameter/rim_strength", 0.0, 1.0)
					create_tween().tween_property(knight_stage2, "modulate:a", 0.0, 1.0)
					create_tween().tween_property(knight_stage, "modulate:a", 1.0, 1.0)
					
					knight_stage.get_node(^"Node2D/Polygon2D/down").autoscroll *= 5
					knight_stage.get_node(^"Node2D/Polygon2D/up").autoscroll *= 5
				
				"knight_leave":
					for enemy in get_tree().get_nodes_in_group(&"enemy"):
						if "leave" in enemy:
							enemy.leave()
				
				"battle_ui_rise":
					
					var block = battle_ui.get_node(^"ColorRect")
					if SettingsManager.data.downscroll:
						block.position.y *= -1
					
					var offset = 480 * sign(int(SettingsManager.data.downscroll) - 0.1)
					
					create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).tween_property(battle_ui, "offset_transform_position:y", offset, 1.0).finished.connect(func():
						battle_ui.get_node("ColorRect").visible = false
						
						phase3.visible = true
						knight_final.position.y = 240 + 480
						create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC).tween_property(knight_final, "position:y", 260, 2.0)
					)
					
				"knight_phase2":
					phase3.fade_in()
					phase3.toggle_particles()
				
				"knight particles":
					phase3.toggle_particles()
				
				"slow_particles":
					phase3.weaken_effect()
				"knight_slash":
					## VLAD GOOBY HERE
					knight_final.play_animation("slash", Character.AnimContext.LOCKED)
					create_tween().set_ease(Tween.EASE_OUT_IN).set_trans(Tween.TRANS_CUBIC).tween_property(knight_final, "position:x", knight_final.position.x + 40, 0.6)
					
					await get_tree().create_timer(0.3).timeout
					
					phase3.self_modulate.a = 0.0
					phase3.animation_player.play("gubby/transition")
				"knight_return":
					battle_ui.init_battle_ui(false)
					battle_ui.offset_transform_position.y = 0
					knight.animation_player.visible = true
					knight.play_animation('return',Character.AnimContext.SPECIAL)
				
				"knight_pre_end":
					knight.play_animation(&"pre-slash", Character.AnimContext.LOCKED)
					
				"outro":
					$"../OUTRO".play('outro')
					knight.current_context = Character.AnimContext.NONE
					knight.play_animation(&"pre-slash", Character.AnimContext.LOCKED)
					#get_tree().call_group("susie", "play_animation", "miss", Character.AnimContext.LOCKED)
				"ending":
					slash_effect.z_index = 999
					await slash_effect.slash_at_coords(Vector2(640 / 2, 480 / 2), 1.5)
					black_cover.visible = true
					#battle_ui.delta_health_manager.kill_char(&"player")
					#battle_ui.delta_health_manager.kill_char(&"susie")
					#battle_ui.delta_health_manager.kill_char(&"ralsei")
					


func _process(delta: float) -> void:
	if cycle_rim:
		var col: Color = rimlight_node.material.get_shader_parameter("rim_color")
		
		col = Color.from_hsv(col.h + delta * 0.25, col.s, col.v)
		rimlight_node.material.set_shader_parameter("rim_color",col)
		
		col.r *= 5.0
		col.g *= 5.0
		col.b *= 5.0
		col.s *= 2.0
		fountain.modulate = col
		
		
