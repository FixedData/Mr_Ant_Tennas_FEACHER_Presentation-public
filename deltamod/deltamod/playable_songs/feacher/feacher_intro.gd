@icon("res://addons/at-icons/node2d/bug.svg")
extends Node2D

@export var story: bool

@export var tenna_stage: Node2D
@export var battle_ui: DeltaBattleUI

@export var kris_cutscene_position: Marker2D
@export var susie_cutscene_position: Marker2D
@export var ralsei_cutscene_position: Marker2D
@export var tenna_cutscene_position: Marker2D

@onready var kris_original_position: Vector2 = kris.global_position
@onready var susie_original_position: Vector2 = susie.global_position
@onready var ralsei_original_position: Vector2 = ralsei.global_position
@onready var tenna_original_position: Vector2 = tenna.global_position

@export var kris: Character
@export var susie: Character
@export var ralsei: Character
@export var tenna: Character

@export var ui_black_layer: ColorRect
@export var tv_time_animation: AnimationPlayer
@export var snd_tv_time: AudioStreamPlayer

@onready var ui: DarkworldUI = get_tree().get_first_node_in_group(&"ui")
@onready var note_frame: AnimatedSprite2D = %"Darkworld UI".get_node(^"note_frame")
@onready var player_strums: Node2D = %"Darkworld UI".get_node(^"Player")

@onready var playstate: PlayState = get_tree().get_first_node_in_group(&"playstate")
@onready var delta_song: DeltaSong = get_tree().get_first_node_in_group(&"deltaSong")

@onready var kris_afterimage: AfterimageFactory = $kris_afterimage
@onready var susie_afterimage: AfterimageFactory = $susie_afterimage
@onready var ralsei_afterimage: AfterimageFactory = $ralsei_afterimage

@onready var left: Control = $left
@onready var right: Control = $right

@onready var timer: Timer = $Timer
@onready var dialogue: AnimatedSprite2D = $Dialogue

var dialogues: Array[Array] = [
	["* And, I've just been having SO\n  much fun playing with you all,", 2.0],
	["* I... just don't want it to end!", 1.0],
	["* I know. JUST what YOU need...\n* One more game, for our GRAND\n  prize.", 3.0],
	["* The Stars, the Audience, and\n  most importantly our lovely\n  host!", 3.0],
	["* Say it with me folks!", 1.0],
	["", 0.0]
]

var dialogue_index: int = 0
var dialogue_interact: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if SettingsManager.data.downscroll:
		position.y -= 50
	
	tenna_stage.visible = true
	
	left.add_child(tenna_stage.duplicate())
	right.add_child(tenna_stage.duplicate())
	right.get_child(0).position.x -= right.size.x
	
	left.position -= position
	right.position -= position
	
	left.position.x -= left.size.x
	right.position.x += right.size.x
	
	toggle_afterimages(false)
	toggle_afterimages_active(false)
	
	if DeltaUtils.is_story_mode:
		delta_song.can_pause = false
		initiate_cutscene()
	else:
		battle_ui.init_battle_ui()
		battle_ui.anim_elapsed = 0.999
		Signals.play_song_ready_to_start.emit()
	

func initiate_cutscene() -> void:
	
	tenna_stage.visible = false
	
	kris.position = kris_cutscene_position.global_position
	susie.position = susie_cutscene_position.global_position
	ralsei.position = ralsei_cutscene_position.global_position
	tenna.position = tenna_cutscene_position.global_position
	
	kris.play_animation(&"default")
	susie.play_animation(&"default")
	ralsei.play_animation(&"default")
	tenna.play_animation(&"off_normal")
	
	note_frame.modulate.a = 0.0
	player_strums.modulate.a = 0.0
	
	ui_black_layer.color.a = 1.0
	
	var twn = create_tween()
	twn.tween_property(ui_black_layer, "color:a", 0.0, 2.0).set_delay(0.5)
	
	twn.finished.connect(func():
		dialogue.visible = true
		dialogue.audio_stream_player.volume_linear = 0.5
		
		advance_dialogue()
		
		dialogue_interact = true
	)

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if dialogue_interact and Input.is_action_just_pressed(&"menu_accept"):
		if dialogue_index > dialogues.size() - 1:
			complete_dialogue()
		elif not dialogue.is_dialogue_awaiting():
			advance_dialogue()
		else:
			dialogue.force_finish()


func advance_dialogue() -> void:
	var d = dialogues[dialogue_index]
	
	dialogue.play_dialogue(d[0], [], d[1])
	
	match dialogue_index:
		0:
			pass
		1:
			tenna.play_animation(&"off_down")
		2:
			pass
		3:
			tenna.play_animation(&"off_normal")
		4:
			pass
		5:
			#TODO TV TIME HERE
			tv_time_animation.play("time")
			snd_tv_time.play()
	
	dialogue_index += 1

func complete_dialogue() -> void:
	pass

func initiate_battle() -> void:
	
	
	#tv_time_animation.active = false
	
	right.get_child(0).get_node(^"%stars_parallax").autoscroll_shadow = tenna_stage.get_node(^"%stars_parallax").autoscroll_shadow
	left.get_child(0).get_node(^"%stars_parallax").autoscroll_shadow = tenna_stage.get_node(^"%stars_parallax").autoscroll_shadow
	right.get_child(0).get_node(^"%stars_parallax").float_scroll_offset = tenna_stage.get_node(^"%stars_parallax").float_scroll_offset
	left.get_child(0).get_node(^"%stars_parallax").float_scroll_offset = tenna_stage.get_node(^"%stars_parallax").float_scroll_offset

	right.get_child(0).get_node(^"%stars2_parallax").autoscroll_shadow = tenna_stage.get_node(^"%stars2_parallax").autoscroll_shadow
	left.get_child(0).get_node(^"%stars2_parallax").autoscroll_shadow = tenna_stage.get_node(^"%stars2_parallax").autoscroll_shadow
	right.get_child(0).get_node(^"%stars2_parallax").float_scroll_offset = tenna_stage.get_node(^"%stars2_parallax").float_scroll_offset
	left.get_child(0).get_node(^"%stars2_parallax").float_scroll_offset = tenna_stage.get_node(^"%stars2_parallax").float_scroll_offset
	
	dialogue.visible = false
	toggle_afterimages(true)
	toggle_afterimages_active(true)
	
	
	var time: float = 0.3
	var twn = create_tween().set_parallel()
	
	twn.tween_property(left, "position:x", 0, time)
	twn.tween_property(right, "position:x", right.size.x, time)
	
	twn.tween_property(kris, "position", kris_original_position, time)
	twn.tween_property(susie, "position", susie_original_position, time)
	twn.tween_property(ralsei, "position", ralsei_original_position, time)
	twn.tween_property(tenna, "position", tenna_original_position, time)
	
	battle_ui.init_battle_ui(false)
	
	note_frame.modulate.a = 1.0
	player_strums.modulate.a = 1.0
	
	var note_twn = create_tween().set_parallel().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_SINE)
	
	
	var mult = -1.0 if SettingsManager.data.downscroll else 1.0
	var offset = -200 * mult
	
	note_frame.position.y = (ui.strum_frame_y * mult + offset)
	player_strums.position.y = (ui.player_strum_y * mult + offset)
	
	note_twn.tween_property(note_frame, "position:y", ui.strum_frame_y * mult, 0.4)
	note_twn.tween_property(player_strums, "position:y", ui.player_strum_y * mult, 0.4)
	
	kris.play_animation(&"trans_battle")
	tenna.play_animation(&"point_up")
	
	timer.start(time)
	await timer.timeout
	
	SoundManager.play_sound_once(load("res://deltamod/deltamod/playable_songs/feacher/resources/snd_weaponpull.wav"))
	
	toggle_afterimages_active(false)
	
	kris.play_animation(&"slash")
	susie.play_animation(&"trans_battle")
	ralsei.play_animation(&"trans_battle")
	tenna.dance()
	
	right.visible = false
	left.visible = false
	tenna_stage.visible = true
	
	delta_song.can_pause = true
	
	Signals.play_song_ready_to_start.emit()

func toggle_afterimages(v: bool) -> void:
	kris_afterimage.visible = v
	susie_afterimage.visible = v
	ralsei_afterimage.visible = v

func toggle_afterimages_active(v: bool) -> void:
	kris_afterimage.active = v
	susie_afterimage.active = v
	ralsei_afterimage.active = v
	
	
func settings_loaded():
	pass
