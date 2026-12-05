@tool
extends Node2D

# this is a recreation i think of the gamemaker one
#i hate everything and everyone why wasnt it a shader.
# granted i prob couldve but looking for this code made me mad and itsd just easier to mimic
# i hope this doesnt run bad. if it does fuck eveyrone and eveyrthing ill make it a shader
@export var can_update: bool = true
@export var texture: Texture2D = load("res://deltamod/deltamod/assets/game/tenna/events/fire.png")
@export var wave_amp: float = 12.0
@export var line_thickness: int = 2
@export var y_rate: float = 1.0
@export var wave_rate: float = 1.0
@export var update_fps: int = 30



var elapsed: float = 0.0

var wave_sin: float = 0.0
var y_sin: float = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if texture and can_update:
		elapsed += delta
		var dt: float = 1.0 / float(update_fps)
		if elapsed > dt:
			elapsed = 0.0
			wave_sin += 60.0 * dt * wave_rate
			y_sin += 60.0 * dt * y_rate
			queue_redraw()
	
	
func _draw() -> void:

	var sin_y := sin(y_sin / 16.0) * 3.0
	
	var width: int = texture.get_width()
	var height: int = texture.get_height()

	for i in range(0, height, line_thickness):
		var wave: float = sin((wave_sin + i * 8.0) / 30.0) * wave_amp
		
		wave = snappedf(wave, 1.0) #snap cuz it looks more retro
		
		
		var src_rect: Rect2 = Rect2(0, i, width, 4)
		var pos_rect: Rect2 = Rect2(wave - (width / 2.0), i + sin_y - (height / 2.0), width, line_thickness)
		
		var col: Color = Color(1.0, 1.0, 1.0, 0.8)
		
		pos_rect.position.x += -10
		draw_texture_rect_region(texture, pos_rect, src_rect, col)
		pos_rect.position.x += 265.0
		draw_texture_rect_region(texture, pos_rect, src_rect, col)
		pos_rect.position.x += -520.0
		draw_texture_rect_region(texture, pos_rect, src_rect, col)
		
