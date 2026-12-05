extends Node

@export var left: Polygon2D
@export var right: Polygon2D

var left_sprite: Sprite2D
var right_sprite: Sprite2D

var shattered: bool = false

var shakers: Array[DeltaruneShaker]

var accel: float = -200.0

var elapsed: float = 0.0

func _ready() -> void:
	left_sprite = left.get_node(^"glass")
	right_sprite = right.get_node(^"glass")
	
	for node in [left, right, left_sprite, right_sprite]:
		
		var shaker = DeltaruneShaker.new()
		shaker.shake_target = node
		add_child(shaker)
		shaker.remove_from_group(&"shakers")
		shaker.max_shake_distance *= 2
		shakers.append(shaker)

func shatter() -> void:
	
	create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).tween_property(left, "position:x", left.position.x - 20, 0.1)
	create_tween().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_CUBIC).tween_property(right, "position:x", right.position.x + 20, 0.1)
	
	shattered = true
	elapsed = 0.0

func shake() -> void:
	left.visible = true
	right.visible = true
	for shaker in shakers:
		shaker.start_shake()


func _process(delta: float) -> void:
	if shattered and left.visible:
		elapsed += delta
		accel += delta
		left.rotation_degrees += 10 * delta
		right.rotation_degrees += -10 * delta
		
		left.position.y += accel * delta
		right.position.y += accel * delta
		left.position.x -= 50 * delta
		right.position.x += 50 * delta
		
		accel += 900 * delta
		
		if left.position.y > 640:
			left.visible = false
			right.visible = false
