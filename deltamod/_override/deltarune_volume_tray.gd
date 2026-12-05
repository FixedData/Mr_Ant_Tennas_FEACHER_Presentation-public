extends VolumeDisplay

@onready var timer: Timer = $"Hide Timer"
@onready var max_label: Control = $max_label
@onready var vol_label: Label = $not_max/vol_label
@onready var texture_rect: TextureRect = $TextureRect
@onready var not_max: Control = $not_max

func _ready() -> void:
	position.y = (ProjectSettings.get_setting("display/window/size/viewport_height") - texture_rect.size.y) * 0.25
	visible = false

func show_volume() -> void:
	visible = true
	position.y = (ProjectSettings.get_setting("display/window/size/viewport_height") - texture_rect.size.y) * 0.25
	SoundManager.scroll.play()
	
	var perc = SettingsManager.data.master_volume
	if AudioServer.is_bus_mute(0):
		perc = 0.0
	
	texture_rect.material.set_shader_parameter("perc", perc)
	
	if perc >= 1.0:
		max_label.visible = true
		not_max.visible = false
	else:
		max_label.visible = false
		not_max.visible = true
		
	texture_rect.material.set_shader_parameter("red", perc >= 1.0)
	
	
	var volume = str(roundi(perc * 100))
		
	vol_label.text = volume
	timer.start()

func hide_volume() -> void:
	visible = false
