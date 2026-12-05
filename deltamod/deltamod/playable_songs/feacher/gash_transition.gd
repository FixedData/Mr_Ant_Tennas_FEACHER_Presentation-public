extends Node2D

@export var tenna: AnimatedSprite2D
@onready var gash: InstancePlaceholder = %gash_song

@onready var ui: DarkworldUI = get_tree().get_first_node_in_group(&"ui")
@onready var song: DeltaSong = get_tree().get_first_node_in_group(&"deltaSong")
@onready var playstate: PlayState = get_tree().get_first_node_in_group(&"playstate")
@onready var color_rect: ColorRect = $ColorRect
@onready var audio_stream_player: AudioStreamPlayer = $AudioStreamPlayer
@onready var tenna_slashed: AnimatedSprite2D = $tenna_slashed

var playback: AudioStreamPlaybackPolyphonic

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	audio_stream_player.play()
	playback = audio_stream_player.get_stream_playback()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass


func kill_tenna() -> void:
	
	GameManager.save_and_refresh_stats(playstate.song_stats)
	
	playstate.paused = true
	song.can_pause = false
	
	color_rect.visible = true
	tenna_slashed.visible = true
	
	tenna_slashed.play("default")
	
	#var sprite = tenna
	
	#tenna_slashed.position = sprite.get_global_transform().get_origin()
	
	#var snd = load("uid://dfaald0evl247")
	#playback.play_stream(snd, 0.0, 0.0, 1.0)
	#playback.play_stream(snd, 0.0, 0.0, 0.6)
	
	SoundManager.play_sound_once(load("uid://c0mfkeshkehht"))
	
	for child in ui.get_children():
		if "visible" in child: child.visible = false
	
	ChartEditor.song_position = 0.0
	GameManager.load_song(load("res://deltamod/deltamod/playable_songs/gash/META_gash.tres"), 'hard')
	tenna_slashed.animation_finished.connect(func():
		get_tree().change_scene_to_file("res://deltamod/deltamod/playable_songs/gash/scene/SONG_gash.tscn")
	)
	
