extends AnimatedSprite2D


func play_continuous(anim: StringName) -> void:
	var last_frame = frame
	var last_progress = frame_progress
	
	play(anim)
	
	set_frame_and_progress(last_frame, last_progress)
