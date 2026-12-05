extends Node2D

const EPSILON: float = 0.2
const entries_required: int = 4

@onready var stream_player: AudioStreamPlayer = $calibrator/Base
@onready var conductor = $Conductor

@onready var instructions: Label = $calibrator/MarginContainer/Instructions
@onready var offset_label: Label = $"calibrator/Offset Label"
@onready var visualizer: Node2D = $calibrator/Visualizer


var previous_offsets: Array[float] = []
var index: int = 0

var next_hit: float = 0.0
var song_position: float = 0.0
var last_position: float = 0.0
var output_latency: float = AudioServer.get_output_latency()
var can_hit: bool = true

var max_range: float = 1
var max_length: float = 850

var _elapsed: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready():
	#Global.set_window_title("Calibrating Offset")
	
	for i in entries_required:
		previous_offsets.append(0.0)
	
	instructions.text = str("Press ", Global.get_bind_string(&"menu_accept"), " to calibrate your offset.")
	instructions.text += "\nPress %s to Exit" % Global.get_bind_string(&"menu_cancel")
	instructions.text += "\nPress DEL to RESET"
	
	conductor.tempo = stream_player.stream.get_bpm()
	max_range = conductor.seconds_per_beat
	
	if DeltaruneSave.get_flag("first_time", true):
		$BG.self_modulate.a = 0.0
		$calibrator.modulate.a = 0.0
		SoundManager.play_music("uid://d2txfsqboqpsb")
		$intro/AnimationPlayer.play(&'introbefore')
		await $intro/AnimationPlayer.animation_finished
		SoundManager.music.stop()
		$intro/AnimationPlayer.play(&'intro')
	else:
		begin_calibration()

func begin_calibration() -> void:
	stream_player.play()
	$calibrator.modulate.a = 1.0

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	offset_label.text = str("OFFSET: ", str(floori(SettingsManager.data.offset * 1000)), " MS")
	
	if stream_player.playing:
	
		song_position = stream_player.get_playback_position() + \
					AudioServer.get_time_since_last_mix() - output_latency
					
		var distance: float = song_position - next_hit
		if distance > NoahStats.SHIT_RATING_WINDOW:
			can_hit = true
			update_next_hit()
			
		if song_position + EPSILON < last_position:
			next_hit = conductor.seconds_per_beat
			
		last_position = song_position
		
		queue_redraw()
	
	
	_elapsed += delta
	offset_label.material.set_shader_parameter("strength", remap(abs(sin(_elapsed)), 0.0, 1.0, 0.5, 0.7))


func _draw() -> void:
	if not stream_player.playing:
		return
	var rect_base_position: Vector2i = visualizer.global_position
	
	var rect_size: int = 64
	var top: int = rect_base_position.y - (rect_size / 2)
	
	var offset_position: float = SettingsManager.data.offset / max_range
	
	var rect: Rect2 = Rect2(Vector2(rect_base_position.x - (max_length / 2), top), Vector2(max_length, rect_size))
	draw_rect(rect, Color(0.0, 0.0, 0.0, 0.25), true)
	
	rect = Rect2(-2 + rect_base_position.x, top, 4, rect_size)
	draw_rect(rect, Color.WHITE, true)
	
	rect = Rect2(offset_position * (max_length / 2) - 2 + rect_base_position.x, top, 4, rect_size)
	draw_rect(rect, Color(0.54509806632996, 0.61960786581039, 1), true)
	
	var distance: float = (song_position - next_hit) / max_range
	rect = Rect2(distance * (max_length / 2) - 2 + rect_base_position.x, top, 4, rect_size)
	draw_rect(rect, Color.RED, true)
	
	for i in previous_offsets:
		rect = Rect2((i / max_range) * (max_length / 2) - 2 + rect_base_position.x, top, 4, rect_size)
		draw_rect(rect, Color.SLATE_GRAY, true)


# Input Manager
func _input(event):
	if stream_player.playing:
		if event.is_action_pressed(&"menu_cancel"):
			SoundManager.cancel.play()
			if not GameManager.song_scene.is_empty():
				Global.change_scene_to(GameManager.song_scene)
			else:
				if DeltaruneSave.get_flag("first_time", true):
					DeltaruneSave.set_flag("first_time", false)
					stream_player.volume_linear = 0.0
					visible = false
					$intro/impact.play()
					await $intro/impact.finished
					Global.change_scene_to(DeltaConstants.TITLE_SCENE, &"")
				else:
					Global.change_scene_to(DeltaUtils.get_main_menu_scene())
		elif event.is_action_pressed(&"menu_accept"):
			if can_hit:
				var distance: float = song_position - next_hit
				if next_hit == 0 and distance > NoahStats.SHIT_RATING_WINDOW:
					distance -= stream_player.stream.get_length()
				
				print("Hit: ", next_hit, " at ", song_position, " rel: ", -distance)
				
				previous_offsets[index % entries_required] = -distance
				can_hit = false
				
				index += 1
				if index >= entries_required:
					var sum: float = 0.0
					for i in previous_offsets:
						sum += i
					
					SettingsManager.data.offset = snapped(sum / previous_offsets.size(), 0.001)
		elif event is InputEventKey:
			if not event.is_echo() and event.keycode == KEY_DELETE:
				previous_offsets.clear()
				for i in entries_required:
					previous_offsets.append(0.0)
					
				SettingsManager.data.offset = 0.0


func get_length_in_beats() -> int:
	var length: float = stream_player.stream.get_length()
	return int(length / conductor.seconds_per_beat)


func update_next_hit():
	var next_beat: int = wrapi(conductor.current_beat + 1, 0, get_length_in_beats() + 1)
	next_hit = next_beat * conductor.seconds_per_beat


func _exit_tree() -> void:
	SettingsManager.flush()
