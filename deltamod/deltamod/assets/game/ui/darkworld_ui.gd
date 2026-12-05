extends BasicUI
class_name DarkworldUI

@onready var player: StrumManager = $Player

@onready var strum_frame: AnimatedSprite2D = $note_frame

var player_strum_y: float = 0.0
var strum_frame_y: float = 0.0
func _ready() -> void:
	default_offset = offset
	
	Signals.settings_loaded.connect(on_settings_refreshed)
	
	player_strum_y = player.position.y
	strum_frame_y = strum_frame.position.y
	call_deferred(&"on_settings_refreshed")
	

func on_settings_refreshed() -> void:
	
	var mult: float = -1.0 if SettingsManager.data.downscroll else 1.0
	
	for strum_line in get_tree().get_nodes_in_group(&"strums"):
		strum_line.position.y = player_strum_y * mult
		for strum in strum_line.strums:
			strum.hold_cover_sprite.flip_v = SettingsManager.data.downscroll

	get_tree().call_group(&"strums", &"set_scroll", mult)
	
	
	strum_frame.position.y = strum_frame_y * mult
	update_frame()

func update_frame() -> void:
	var was_playing = strum_frame.is_playing()
	var frame = strum_frame.frame
	var progress = strum_frame.frame_progress
	
	if SettingsManager.data.downscroll:
		strum_frame.animation = 'downscroll'
	else:
		strum_frame.animation = 'upscroll'
	
	strum_frame.frame = frame
	strum_frame.frame_progress = progress
	
	if was_playing:
		strum_frame.play()
