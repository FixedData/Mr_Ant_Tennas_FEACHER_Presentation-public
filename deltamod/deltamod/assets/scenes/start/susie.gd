extends AnimatedSprite2D

@onready var wink: Sprite2D = $"../Wink" # sigh


var elapsed: float = 0.0


func _process(delta: float) -> void:
	
	if animation == &'default':
		elapsed += delta
		if elapsed >= 3.0:
			elapsed = 0.0
			if randi() % 4 == 0 and animation != &'laugh': play("laugh")

func _on_animation_finished() -> void:
	if animation == &'laugh':
		play(&"default")
		elapsed = 0.0


func _on_animation_changed() -> void:
	wink.visible = animation == &"laugh"
	
