extends AnimatedSprite2D

@export var velocity: Vector2
@export var gravity: float = 0.0
@export var lifetime: float = 1.0

var elapsed: float = 0.0

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	pass # Replace with function body.


# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	if get_parent().visible:
		position += velocity * delta
		velocity.y += gravity * delta
		
		elapsed += delta / lifetime
		var alpha = ease(elapsed, 2.0)
		modulate.a = 1.0 - alpha
		
