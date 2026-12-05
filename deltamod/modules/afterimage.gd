extends Node2D
class_name AfterimageFactory

# i made this then i keep adding more and more and more and its a mess wow.

@export var scale_mode: bool = false

@export var use_factory_material: bool = false

@export var target_offset: Vector2 = Vector2.ZERO

@export_custom(PROPERTY_HINT_NODE_TYPE, "AnimatedSprite2D,Sprite2D,Character") var target: Node

@export var active: bool = true : 
	set(v):
		if v:
			_elapsed = spawn_rate
		
		active = v
		


@export var velocity: Vector2

@export var acceleration: Vector2

@export var spawn_rate: float = 1.0 / 8.0

@export var lifetime: float = 1.0

## -1 = uncapped
@export var update_framerate: int = -1

@export_category("shifting")
@export var shifting: bool = false
@export_range(0,100) var shift_distance: float
var shifted_up: bool = false

var _elapsed: float = 0.0

var dummy_collection: SpriteFrames = SpriteFrames.new()

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if active and target and target.visible:
		
		_elapsed += delta
		if _elapsed >= spawn_rate:
			_elapsed = 0
			var img = AfterImage.new()
			
			img.vel = velocity
			img.lifetime = lifetime
			img.fps = update_framerate
			img.scale_mode = scale_mode
			
			
			var _target_offset: Vector2 = Vector2.ZERO
			if target is AnimatedSprite2D:
				img.sprite_frames = target.sprite_frames
				img.animation = target.animation
				img.frame = target.frame
				img.frame_progress = target.frame_progress
				img.flip_h = target.flip_h
				img.flip_v = target.flip_v
				
				_target_offset = target.offset
				
			elif target is Sprite2D:
				if dummy_collection.get_frame_count(&"default") > 0 :
					if dummy_collection.get_frame_texture(&"default", 0) != target.texture:
						dummy_collection.add_frame(&"default", target.texture, 1.0 ,0)
				else:
					dummy_collection.add_frame(&"default", target.texture, 1.0 ,0)
				img.sprite_frames = dummy_collection
				img.animation = &"default"
				img.flip_h = target.flip_h
				img.flip_v = target.flip_v
				
				_target_offset = target.offset
			elif target is Character and target.animation_player is AnimatedSprite2D:
				img.sprite_frames = target.animation_player.sprite_frames
				img.animation = target.animation_player.animation
				img.frame = target.animation_player.frame
				img.frame_progress = target.animation_player.frame_progress
				img.flip_h = target.animation_player.flip_h
				img.flip_v = target.animation_player.flip_v
				_target_offset = target.animation_player.offset + target.animation_player.position
				
			img.position = (target.position + (_target_offset * target.scale) - position + target_offset) / scale
			img.scale = target.scale / scale
			img.modulate = target.modulate
			img.accel = acceleration
			
			if use_factory_material:
				img.use_parent_material = true
			
			if shifting:
				var shift = shift_distance
				if shifted_up: shift *= -1
				img.vel += shift * Vector2.ONE
				shifted_up = !shifted_up
			
			add_child(img)

func force_spawn_afterimage_next_frame() -> void:
	_elapsed = spawn_rate
	
	var last_active: bool = active
	active = true
	_process(0.0)
	active = last_active

class AfterImage extends AnimatedSprite2D:
	
	var vel: Vector2
	var accel: Vector2
	var _elapsed: float = 0.0
	var _elapsed2: float = 0.0
	var lifetime: float = 0.0
	var fps: int = -1
	
	var intended_position: Vector2
	var intended_a: float
	var intended_scale: Vector2
	
	var scale_mode: bool = false
	
	func _ready() -> void:
		intended_position = position
		intended_scale = scale
	
	func _process(delta: float) -> void:
		
		
		vel += accel * delta
		_elapsed += delta
		_elapsed2 += delta
		intended_position += vel * delta
		intended_a = 1.0 - _elapsed / lifetime
		intended_scale += vel * delta
		
		if fps == -1 or _elapsed2 >= 1.0 / float(fps):
			_elapsed2 = 0.0
			
			self_modulate.a = intended_a
			if scale_mode:
				scale = intended_scale
			else:
				position = intended_position
		
		if _elapsed >= lifetime:
			queue_free()
