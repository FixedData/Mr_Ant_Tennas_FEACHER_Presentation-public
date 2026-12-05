extends "res://deltamod/deltamod/assets/game/ui/darkworld_ui.gd"

@onready var glass_handler: Node = $glass_handler

@onready var glass: Sprite2D = $"note_frame_l-glass/glass"
@onready var glass1: Sprite2D = $"note_frame_r-glass/glass"

@onready var note_frame_l_glass: Polygon2D = $"note_frame_l-glass"
@onready var note_frame_r_glass: Polygon2D = $"note_frame_r-glass"
@onready var shards: Node2D = $shards

var glass_frames: Array[Texture2D] = [
	load("res://deltamod/deltamod/assets/game/ui/images/strum_frame-glass.png"),
	load("res://deltamod/deltamod/assets/game/ui/images/strum_frame_ds-glass.png")
]


func on_settings_refreshed() -> void:
	super()
	
	if SettingsManager.data.downscroll:
		
		if not glass_handler.shattered:
			note_frame_l_glass.position.y = 120
			note_frame_r_glass.position.y = 120
		shards.position.y = 240 + 240 * 0.70
		
	else:
		if not glass_handler.shattered:
			note_frame_l_glass.position.y = -240
			note_frame_r_glass.position.y = -240
		shards.position.y = 0
	

func update_frame() -> void:
	super()
	
	var tex: Texture2D = glass_frames[int(SettingsManager.data.downscroll)]
	glass.texture = tex
	glass1.texture = tex
	
