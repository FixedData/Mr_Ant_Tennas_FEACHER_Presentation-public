extends DeltaSong

var snow_layer: int = 0
@onready var snow_anim_player: AnimationPlayer = $UI/snow_anim_player
@onready var snow_layer_node: Node2D = %snowLayer
@onready var ds_offset: Node2D = $UI/ds_offset
@onready var note_frame: AnimatedSprite2D = $UI/note_frame

func _ready() -> void:
	super()
	if OS.is_debug_build() and SettingsManager.data.chart_start_at_current_position:
		$AnimationPlayer.seek(ChartEditor.song_position)
	
	Signals.play_song_finished.connect(song_finished)

func song_finished():
	DeltaruneSave.beat_weirdly = true

func on_settings_loaded() -> void:
	if SettingsManager.data.downscroll:
		ds_offset.position.y = 90.0
	else:
		ds_offset.position.y = 0.0	

func _on_create_note(time: float, lane: int, note_length: float, note_type: String, tempo: float):
	if playstate:
		if not playstate.strums.is_empty():
			var strumline_idx = lane / DIRECTIONS
			var id: int = -1
			match note_type:
				"GF Sing":
					strumline_idx = 0
					id = 2
			var note = playstate.strums[strumline_idx].create_note(time, lane % 4, note_length, note_type, tempo, id)


func get_group_from_note_or_manager(note: Note, manager: StrumManager) -> StringName:
	if note.note_type == 'GF Sing':
		return &"noelle"
	match manager.id:
		1: return &'enemy'
		2: return &"noelle"
		_: return &"player"

func get_id_from_group(grp: StringName) -> int:
	if grp == &"player":
		return 0
	elif grp == &"noelle":
		return 2
	return 1

func _on_new_event(time: float, event_name: String, event_parameters: Array):
	super(time, event_name, event_parameters)
	
	match event_name:
		"comment":
			match event_parameters[0]:
				"open_ui": # same thiing as starting the battle
					#hacky but itll do
					var health_manager: DeltaHealthManager = $UI/battleUI/DeltaHealthManager
					
					var ref_hp = $"UI/battleUI/bg/char_box/char_container".get_child(1)
					var method = func(v):
						health_manager.chars[1].health = v
						#ref_hp.dirty_dirty
						#ref_hp.health = v
						ref_hp.healthbar.value = v
						ref_hp.hp.text = str(v)
						ref_hp.dirty_dirty_visuals()
						
					create_tween().tween_method(method, health_manager.chars[1].health, 55, 100)
					$"UI/battleUI".init_battle_ui()
				"spellingbee":
					$SpellingBee.play("new_animation")
					$SpellingBee/Node2D.visible = true
					$UI/Player.visible = false
					$ColorRect4.visible = true
					$UI.visible = false
					#$SpellingBee/DICK.visible = true
				"build_up_snow":
					
					snow_layer_node.play("layer" + str(snow_layer))
					snow_anim_player.play("layer" + str(snow_layer))
					snow_layer += 1
					
					match snow_layer:
						2:
							note_frame.play()
					

func show_combo(rating: NoahStats.HIT_RATING, _combo: int):
	pass

func died() -> void:
	Global.manual_pause = true
	
	var scene = load("res://deltamod/deltamod/assets/scenes/gameovers/general/gameover_common.tscn").instantiate()
	scene.music = "res://deltamod/deltamod/assets/music/berdly_game_over.ogg"
	scene.messages.resize(0)
	add_child(scene)
	
	get_tree().paused = true
	playstate.paused = true
