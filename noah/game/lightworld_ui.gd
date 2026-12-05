extends BasicUI
@onready var player: StrumManager = $Player

var strum_y: float = 0.0
func _ready() -> void:
	strum_y = player.position.y
	super()

	
	Signals.settings_loaded.connect(settings_loaded)
	

func settings_loaded():
	var mult: float = -1.0 if SettingsManager.data.downscroll else 1.0
	
	for strum_line in get_tree().get_nodes_in_group(&"strums"):
		strum_line.position.y = strum_y * mult
		for strum in strum_line.strums:
			strum.hold_cover_sprite.flip_v = SettingsManager.data.downscroll
