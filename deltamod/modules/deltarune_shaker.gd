extends Node
class_name DeltaruneShaker

@export var auto_add_to_shaker_group: bool =  true
@export_custom(PROPERTY_HINT_NODE_TYPE, "Sprite2D,AnimatedSprite2D") var shake_target: Node2D :
	set(v):
		if "offset" in v:
			initial_offset = Vector2(v.offset.x, v.offset.y)
		
		shake_target = v

var initial_offset: Vector2 = Vector2.ZERO
#region shake
var shake_decay: float = 8.0
var shake_time: float = 0.0
var max_shake_distance: Vector2 = Vector2(3, 3)
var _flip: bool = false
var elapsed: float = 0.0

var shake_offset: Vector2 = Vector2.ZERO
#endregion

#region hurt
var hurt_decay: float = 150.0
var hurt_distance: float = -20.0

var hurt_offset: Vector2 = Vector2.ZERO
#endregion

func _ready() -> void:
	if auto_add_to_shaker_group:
		add_to_group(&"shakers")
	
func hurt() -> void:
	hurt_offset.x = hurt_distance

func start_shake() -> void:
	shake_time = 1.0

func process_shake() -> void:
	var amt = shake_time
	var _shake = max_shake_distance * amt * (1.0 if  _flip else -1.0)
	
	_flip = not _flip
	
	shake_target.offset = _shake
	shake_offset = _shake

func _process(delta: float) -> void:
	if not shake_target:
		return
	
	if shake_time > 0.0:
		elapsed += delta

		while elapsed >= 1.0 / 30.0:
			elapsed -= 1.0 / 30.0
			delta = 1.0 / 30.0
			
			shake_time = shake_time - shake_decay * delta
			
			if shake_time <= 0.0:
				shake_offset = Vector2.ZERO
			else:
				process_shake()
	
	hurt_offset.x = move_toward(hurt_offset.x, 0.0, delta * hurt_decay)
	
	shake_target.offset = shake_offset + hurt_offset + initial_offset
