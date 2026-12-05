extends Node2D

@export var x_speed:float = 400.0
@export var x_pad:float = 35.0
@export var y_speed:float = 7.5
@export var y_jump:float = 40.0
@export var y_jump_offset:float = 6.5
@export var crowd_distance:float = 47.5
@export var noise_speed:float = 50.0
@export var noise_mult:float = 25.0

var elapsed:float = 0.0

var noise = FastNoiseLite.new()
func _ready() -> void:
	noise.seed = 4
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX

func _process(delta: float) -> void:
	elapsed += delta
	
	var idx:int = 0
	for child in self.get_children():
		var total_x = elapsed * x_speed + idx * crowd_distance
		child.position.x = noise.get_noise_1d(idx * 20 + elapsed * noise_speed) * noise_mult + 320 + wrapf(total_x, -320 - x_pad, 320 + x_pad)
		child.position.y = noise.get_noise_1d(idx * 20 + elapsed * noise_speed) * -noise_mult + 240 - max(0.0, sin(elapsed * y_speed + idx * y_jump_offset) * y_jump)
		idx += 1
