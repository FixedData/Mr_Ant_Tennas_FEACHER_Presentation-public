@tool
extends Node2D
# anotehr gamemaker conversion

@export var sprite_frames: SpriteFrames
@export var rate: float = 1.0
@export var update_fps: int = 30

@export var count: int = 8


var siner: float = 0.0
var siner_speed: float = 0.4

var anim: float = 0.0
var anim_speed: float = 0.2

var elapsed: float = 0.0


# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if is_visible_in_tree() and sprite_frames and sprite_frames.get_frame_count(&"default") > 0:
		elapsed += delta
		var dt: float = 1.0 / float(update_fps)
		if elapsed > dt:
			elapsed = 0.0
			siner += siner_speed * dt * 30.0 * rate
			anim += anim_speed * dt * 30.0 * rate
		queue_redraw()

func _draw() -> void:
	# i created the wrong effect.
	if not sprite_frames:
		return
	
	var total_width: float = ((count + 2) * 126) + (cos((siner + ((count + 2) * 80)) / 4) * 8)
	
	var total_frames: int = sprite_frames.get_frame_count(&'default') - 1
	
	var frame: Texture2D = sprite_frames.get_frame_texture(&"default", wrapi(int(anim * 1.5), 0, total_frames))
	for i in range(0, count + 2):
		var y_offset: float = -20 if i % 2 == 0 else 20
		var _xpos: float = (i * 126) + (cos((siner + (i * 80)) / 4) * 8)
		draw_texture(sprite_frames.get_frame_texture(&"default", wrapi(int(anim * 1.5), 0, total_frames)), Vector2(_xpos + (-total_width / 2.0),y_offset + (sin(siner) * 8)))
	
	frame = sprite_frames.get_frame_texture(&"default", wrapi(int(anim), 0, 2))
	for i in range(0, count + 1):
		var y_offset: float = 20 if i % 2 == 1 else 0
		var _xpos: float = (40 + (132 * i)) - (sin((siner * ((i * 6) + 1) * 6) / 400) * 2)
		draw_texture(frame, Vector2(_xpos + (-total_width / 2.0), y_offset + (sin(siner) * 8)))
	
	frame = sprite_frames.get_frame_texture(&"default", wrapi(int(anim + 0.6),0, total_frames))
	for i in range(0, count + 2):
		var y_offset: float = 30 if i % 2 == 1 else 0
		var _xpos: float = 40 + (i * 120)
		draw_texture(frame, Vector2(_xpos + (-total_width / 2.0), y_offset + (sin(siner + (i * 20)) * 8)))
	
	frame = sprite_frames.get_frame_texture(&"default", wrapi(int(anim + 0.8), 0, total_frames))
	for i in range(0, count):
		var y_offset: float = 30 if i % 2 == 1 else 10
		var _xpos: float = 88 + (i * 140)
		draw_texture(frame, Vector2(_xpos + (-total_width / 2.0), y_offset + sin(siner)))
