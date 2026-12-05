extends AnimationPlayer

@export var interpolated: bool = false

## -1 means uncap
@export var framerate: int = 30

var elapsed: float = 0.0
var interpolated_delta: float = 0.0

func _ready() -> void:
	callback_mode_process = AnimationMixer.ANIMATION_CALLBACK_MODE_PROCESS_MANUAL

func _process(delta: float) -> void:
	
	if active:
		if framerate == -1:
			advance(delta)
		else:
			
			elapsed += delta
			while elapsed >= 1.0 / float(framerate):
				elapsed -= 1.0 / float(framerate)
				advance(1.0 / float(framerate))
