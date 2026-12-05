extends Node2D

#@onready var camera_2d: Camera2D = $Camera2D
var spr_crowd_frames:SpriteFrames = load("uid://d35xbaeyjq5ug")

func camerax():
	#if camera_2d:
		#return camera_2d.position.x
	return 0.0

func cameray():
	#if camera_2d:
		#return camera_2d.position.y
	return 0.0

var rate:float = 1.0 # TODO
var siner:float = 0.0
var scrollx:float = 0

var vx = camerax() + 314

#var total_elapsed:float = 0.0
func _process(delta: float) -> void:
	#total_elapsed += delta
	#if total_elapsed >= 1.0 / 30.0:
		#total_elapsed = 0.0
	#else:
		#return
		
	#if camera_2d:
		#camera_2d.position.x += 0
	
	vx = camerax() + 314
	siner += rate * delta * 30.0
	scrollx = wrapf(scrollx + (3 * rate * delta * 30.0), 0.0, 70.0)
	
	queue_redraw()

func _draw() -> void:
	for i in range(-12, 10, 2):
		_draw_audience_member(i)
	for i in range(-11, 10, 2):
		_draw_audience_member(i)

func _draw_audience_member(i:int):
	var myx = vx + ((i * 70) / 2) + (scrollx * 1.5)
	draw_texture(
		spr_crowd_frames.get_frame_texture("default", wrap(abs(myx / 60), 0, 3)),
		Vector2(
			myx - 87.0 / 2.0,
			cameray() + 360 + (sin((siner / 12) + (myx / 80)) * 12) + (sin(myx / 20) * 8) + 85.0 / 2.0
		)
	)
