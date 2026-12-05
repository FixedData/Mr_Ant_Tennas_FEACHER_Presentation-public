extends AnimatedSprite2D

@onready var rich_text_label: RichTextLabel = $RichTextLabel
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer

@export var first_sounds: Array[AudioStream] = []

const EXCLUDED_CHARS: PackedStringArray = ["."," ","!", ",", '*']

var tween: Tween
var vis_count: int = -1

func play_dialogue(text: String, sounds: Array = [],length: float = 1.0) -> void:
	rich_text_label.text = text
	rich_text_label.visible_ratio = 0.0
	
	audio_stream_player.stop()
	
	if tween:
		tween.kill()
	
	#for stream in audio_stream_player.stream.streams_count:
		#(audio_stream_player.stream as AudioStreamRandomizer).remove_stream(stream)
	
	if sounds.is_empty():
		sounds = first_sounds
	
	# it some reason kept data between songs and i dont have the time to fix it
	audio_stream_player.stream = AudioStreamRandomizer.new()
	var idx = 0
	for snd in sounds:
		(audio_stream_player.stream as AudioStreamRandomizer).add_stream(idx, snd)
		idx += 1
	
	var time = text.length() * 0.03
	
	tween = create_tween()
	tween.tween_method(update_visible_ratio, 0.0, 1.0, time)

func update_visible_ratio(v: float):
	rich_text_label.visible_ratio = v
	if rich_text_label.visible_characters > -1 and rich_text_label.visible_characters % 2 != 0 and not EXCLUDED_CHARS.has(rich_text_label.text[rich_text_label.visible_characters]) and vis_count != rich_text_label.visible_characters:
		audio_stream_player.play()
		vis_count = rich_text_label.visible_characters

func is_dialogue_awaiting() -> bool:
	if not tween:
		return true
	
	return tween.is_running()

func force_finish() -> void:
	if tween:
		tween.kill()
	update_visible_ratio(1.0)
