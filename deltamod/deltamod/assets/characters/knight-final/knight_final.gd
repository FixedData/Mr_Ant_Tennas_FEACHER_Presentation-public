@tool
extends DeltaruneCharacter

var screamify: bool = false

var elapsed: float = 0.0
var intensify: float = 1.0

var bobble_count = 0;
var bobble_freq = 1;
var bobble_amp = 4;
func _process(delta: float) -> void:
	
	super(delta)
	if not Engine.is_editor_hint():
		elapsed += delta / (1.0 / 30.0)
		bobble_count += bobble_freq * delta
		call(&"queue_redraw")
		screamify = current_animation != &"idle"

func _draw() -> void:
	if not animation_player:
		return
	
	if not animation_player is AnimatedSprite2D:
		return
	
	if not screamify:
		return
	
	var frame = (animation_player as AnimatedSprite2D).sprite_frames.get_frame_texture(animation_player.animation, animation_player.frame)
	
	var dividend: int = 2
	var y_size = frame.get_height() / dividend
	
	# TODO SHADER THIS ?
	for i in y_size:
		
		var pos_rect: Rect2 = Rect2(0, 0,  frame.get_width(), 1)
		var src_rect: Rect2 = Rect2(0, i * dividend, frame.get_width(), 1)
		
		if i % 2 == 0:
			pos_rect.position.x = -frame.get_width() / 2.0 + sin(((i * dividend) + (elapsed * 4)) * 0.15) * (intensify - 1.5) * 8.0
			pos_rect.position.y = (i * dividend) - y_size + (sin(bobble_count * 0.1) * bobble_amp)
			call(&"draw_texture_rect_region", frame, pos_rect, src_rect, Color.WHITE * 0.75)
		else:
			pos_rect.position.x = -frame.get_width() / 2.0 - sin(((i * dividend) + (elapsed * 4)) * 0.15) * (intensify - 1.5) * 8.0
			
			pos_rect.position.y = (i * dividend) - y_size + (sin(bobble_count * 0.1) * bobble_amp)
			
			call(&"draw_texture_rect_region", frame, pos_rect, src_rect, Color.WHITE * 0.75)
