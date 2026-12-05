extends DeltaSong

const WEIRD_ROUTE_CONTRIBUTING_NOTES_TIME: float = 6.0

const WEIRD_ROUTE_TIME: float = 14.0
const WEIRD_PITCH_THRESHOLD: float = 0.15 + 0.0001
const MISS_THRESHOLD: int = 6

var misses:int = 0
var intended_speed: float = 1.0

@onready var particle_offset: Node2D = $"particle offset"
@onready var touhou_reference: Sprite2D = $TouhouReference
@onready var weirdly_cut: ColorRect = $UI/weirdly_cut
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var bg: Node2D = $BG
@export var intro_kris: DeltaruneCharacter

@onready var health_manager: DeltaHealthManager = $UI/battleUI.delta_health_manager

func transition_into_weird_route() -> void:
	can_pause = false
	weirdly_cut.visible = true
	playstate.song_speed = 0.00001
	
	DeltaruneSave.set_flag("unlocked_weirdly", true)
	
	$AudioStreamPlayer.play()
	await $AudioStreamPlayer.finished
	DeltaUtils.is_story_mode = true
	GameManager.load_songs([
		load("res://deltamod/deltamod/playable_songs/serenade/META_serenade.tres"),
		load("res://deltamod/deltamod/playable_songs/a-song-from-the-lake/META_a-song-from-the-lake.tres")
	], "hard", GameManager.PLAY_MODE.PLAYLIST)
	get_tree().change_scene_to_file("res://deltamod/deltamod/playable_songs/serenade/scene/SONG_serenade.tscn")

func weird_route_queued() -> bool:
	return misses > MISS_THRESHOLD
	
func abort_weird_route() -> void:
	SoundManager.play_sound_once(load("res://deltamod/deltamod/assets/sounds/snd_ominous_cancel.wav"))
	get_tree().call_deferred("reload_current_scene")


func _ready() -> void:
	super()
	
	if OS.is_debug_build() and SettingsManager.data.chart_start_at_current_position:
		$AnimationPlayer.seek(ChartEditor.song_position)
	
	Signals.play_song_finished.connect(song_finished)

func start_song() -> void:
	super()
	if DeltaruneSave.beat_berdly:
		DeltaruneSave.set_flag("played_berdly_twice", true)

func song_finished():
	if not DeltaruneSave.beat_berdly:
		playstate.next_scene = "res://deltamod/deltamod/assets/scenes/credits/credits_wrapper.tscn"
	DeltaruneSave.beat_berdly = true

func on_settings_loaded():
	if 'position' in self:
		if SettingsManager.data.downscroll:
			self.position.y = 15
		else:
			self.position.y = 0
	particle_offset.position.y = 20 if SettingsManager.data.downscroll else 0
	touhou_reference.position.y = 280 if not SettingsManager.data.downscroll else 144

func note_miss(note: Note, lane: int, strum_manager: StrumManager) -> void:
	super(note, lane, strum_manager)
	if playstate:
		if note.time < WEIRD_ROUTE_CONTRIBUTING_NOTES_TIME:
			misses += 1
		
		if weird_route_queued():
			intro_kris.defence = 0.9
			animation_player.active = false
			$Noelle.visible = false
			var group = get_group_from_note_or_manager(note, strum_manager)
			if group == &"player":
				intended_speed -= 0.025


func note_hit(note: BasicNote, lane: int, hit_time: float, strum_manager: StrumManager) -> void:
	super(note, lane, hit_time, strum_manager)
	if get_group_from_note_or_manager(note, strum_manager) == &"player" and weird_route_queued():
		abort_weird_route()

func _process(delta: float) -> void:
	super(delta)
	
	if playstate:
		if not weirdly_cut.visible and weird_route_queued():
			playstate.song_speed = lerp(playstate.song_speed, intended_speed, 1.0 - exp(-delta * 3))
			var col = Color(0.25,0.25,0.25, 1.0).lerp(Color.WHITE, playstate.song_speed)
			bg.modulate = col
			
			if playstate.song_speed <= WEIRD_PITCH_THRESHOLD:
				transition_into_weird_route()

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
	if weird_route_queued():
		return
	super(time, event_name, event_parameters)
	
	match event_name:
		"comment":
			match event_parameters[0]:
				"xyy":
					$AnimationPlayer2.play("new_animation")
				"beat1":
					$"camerazooms on beat".play("zoom1")
				"beat2":
					$"camerazooms on beat".play("zoom2")
				"beat3":
					$"camerazooms on beat".play("zoom3")
				"ui1":
					$UI/battleUI.init_battle_ui()
				"ui2":
					$UI/battleUI.init_battle_ui(true)
				"shake":
					$shake.play("shake")
				"unlock":
					get_tree().set_group("noelle","current_context",Character.AnimContext.NONE)
				"hide_ui":
					var player = $UI.get_node("Player")
					var frame = $UI.get_node("note_frame")
					var twn = create_tween().set_parallel()
					
					twn.tween_property(player, "modulate:a", 0.0, 1.5)
					twn.tween_property(frame, "modulate:a", 0.0, 1.5)
				"check_noelle":
					if health_manager.chars[1].health <= -150:
						SoundManager.play_sound_once("res://deltamod/deltamod/assets/sounds/snd_icespell.ogg")
						playstate.paused = true
						$black_out.color.a = 1.0
						$AudioStreamPlayer.stream = load('res://deltamod/deltamod/assets/sounds/Snd_ominous_music.wav')
						await get_tree().create_timer(1.0).timeout
						transition_into_weird_route()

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
