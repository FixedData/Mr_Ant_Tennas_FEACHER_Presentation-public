extends Parallax2D

@export var framerate: int = -1
@export var quantize_step: int = -1
@export var should_round: bool = true

var float_scroll_offset: Vector2
var autoscroll_shadow: Vector2 # change this instead of auto scroll in runtime

var elapsed: float = 0.0

func _ready() -> void:
	float_scroll_offset = scroll_offset
	autoscroll_shadow = autoscroll
	autoscroll = Vector2.ZERO
	
	
func _process(delta: float) -> void:
	#float_scroll_offset += scroll_offset - float_scroll_offset
	float_scroll_offset += autoscroll_shadow * delta
	
	if framerate == -1:
		update_scroll_offset()
	else:
		elapsed += delta
		
		if elapsed >= (1.0 / float(framerate)):
			elapsed -= 1.0 / float(framerate)
			update_scroll_offset()
		

func quant_value(v: Variant, step: Variant) -> Variant:
	return floor(v / (step)) * (step)

func update_scroll_offset():
	
	var next_scroll: Vector2 = float_scroll_offset
	if quantize_step != -1:
		scroll_offset = quant_value(next_scroll, quantize_step)
	
	if should_round:
		scroll_offset = next_scroll.round()
	#
	#print('auto scroll: ', autoscroll_shadow)
	scroll_offset = next_scroll
