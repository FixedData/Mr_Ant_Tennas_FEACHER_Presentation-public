extends Sprite2D

@onready var spotlighbts_2: Sprite2D = $Spotlighbts2

@export var COLORS: Array[Color] = []

@export var index: int = 0

var elapsed: float = 0.0
func _process(delta: float) -> void:
	
	elapsed += delta
	
	if elapsed > 1.0:
		flash()
		elapsed = 0.0


func flash() -> void:
	index = wrapi(index + 1, 0, COLORS.size())
	
	spotlighbts_2.modulate = COLORS[index]
