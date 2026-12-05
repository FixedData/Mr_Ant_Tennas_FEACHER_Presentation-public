extends Node2D

@export var apply_offset: bool = false

@export var target: AnimatedSprite2D

#@export var velocity: Vector2

@export var spawn_rate: float = 1.0 / 8.0

@export var lifetime: float = 1.0

## -1 = uncapped
@export var update_framerate: int = -1

@export_category("shifting")
@export var shifting: bool = false
@export_range(0,100) var shift_distance: float
var shifted_up: bool = false

var _elapsed: float = 0.0


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if target and target.sprite_frames:
		
		_elapsed += delta
		if _elapsed >= spawn_rate:
			_elapsed = 0
			var img = AfterImage.new()
			
			#img.vel = velocity
			img.lifetime = lifetime
			img.fps = update_framerate
			
			img.sprite_frames = target.sprite_frames
			img.animation = target.animation
			img.frame = target.frame
			img.frame_progress = target.frame_progress
			img.global_position = target.global_position
			img.scale = target.scale
			img.flip_h = target.flip_h
			if apply_offset:
				img.offset = target.offset
			
			if shifting:
				var shift = shift_distance
				if shifted_up: shift *= -1
				img.vel += shift * Vector2.ONE
				shifted_up = !shifted_up
			
			add_child(img)

class AfterImage extends AnimatedSprite2D:
	
	var vel: Vector2
	var _elapsed: float = 0.0
	var _elapsed2: float = 0.0
	var lifetime: float = 0.0
	var fps: int = -1
	
	var intended_position: Vector2
	var intended_a: float
	
	func _ready() -> void:
		intended_position = position
	
	func _process(delta: float) -> void:
		
		
		_elapsed += delta
		_elapsed2 += delta
		intended_position += vel * delta
		intended_a = 1.0 - _elapsed / lifetime
		
		if fps == -1 or _elapsed2 >= 1.0 / float(fps):
			_elapsed2 = 0.0
			
			self_modulate.a = intended_a
			position = intended_position
		
		if _elapsed >= lifetime:
			queue_free()
