extends Node2D

@export var swirl_distance: float = 0.0
@export var rate: float = 1.0
@export var start_swirl: bool = false

@onready var noelle_cloud: Sprite2D = $"noelle cloud"
@onready var noelle_cloud2: Sprite2D = $"noelle cloud2"

var elapsed: float = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if start_swirl:
		
		elapsed += delta
		var _x: float = cos((180.0 / PI) * elapsed * rate) * swirl_distance
		var _y: float = sin((180.0 / PI) * elapsed * rate) * swirl_distance
		
		noelle_cloud.position.x = _y
		noelle_cloud.position.y = _x
		
		_x = cos((180.0 / PI) * elapsed * rate + PI) * swirl_distance
		_y = sin((180.0 / PI) * elapsed * rate + PI) * swirl_distance
		
		noelle_cloud2.position.x = _y
		noelle_cloud2.position.y = _x
		
