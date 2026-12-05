extends AnimatedSprite2D

var twn: Tween

func _ready() -> void:
	play(&"default")
	animation_looped.connect(initiate_fade_out)
	animation_finished.connect(initiate_fade_out)

func initiate_fade_out() -> void:
	if twn:
		return
	
	twn = create_tween()
	
	await twn.tween_property(self, "self_modulate:a", 0.0, 0.2).finished
	
	queue_free()
