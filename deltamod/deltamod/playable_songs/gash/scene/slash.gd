extends Parallax2D

@onready var slash: Sprite2D = $slash
@onready var timer: Timer = $Timer
@onready var color_rect: ColorRect = $ColorRect

func slash_at_coords(pos: Vector2, time: float = -1) -> Signal:
	visible = true
	slash.position = pos - Vector2(320, 240)
	
	timer.start(time)
	
	return timer.timeout


func _on_timer_timeout() -> void:
	visible = false
