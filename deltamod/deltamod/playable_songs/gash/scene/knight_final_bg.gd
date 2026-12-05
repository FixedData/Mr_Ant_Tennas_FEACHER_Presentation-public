extends Sprite2D

var hue: float = 0.0
var flip: bool = false
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if flip:
		hue -= delta * 30.0
	else:
		hue += delta * 30.0
	
	if hue > (288.0):
		flip = true
	elif hue < (128.0):
		flip = false
	
	modulate = Color.from_hsv(int(hue) % 255 / 255.0, 1.0, 0.4)
	
