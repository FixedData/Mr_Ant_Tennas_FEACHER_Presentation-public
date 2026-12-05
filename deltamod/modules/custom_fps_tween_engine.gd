extends Node

@export var framerate: int = 30
var elapsed: float = 0.0

var tweens: Array[Tween] = []


func add_tween(tween: Tween):
	if not tween:
		return
		
	
	tweens.append(tween)
	tween.pause()

func _process(delta: float) -> void:
	
	if framerate == -1:
		advance_tweens(delta)
	else:
		elapsed += delta
		
		if elapsed >= 1.0 / float(framerate):
			elapsed -= 1.0 / float(framerate)
			advance_tweens(1.0 / float(framerate))

func advance_tweens(delta: float):
	
	for tween in tweens:
		if not tween:
			continue
		
		tween.custom_step(delta)
