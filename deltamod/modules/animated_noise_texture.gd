extends Sprite2D

func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		if visible:
			elapsed = 1.0 / float(fps)


@export var frame_count: int = 8 :
	set(v):
		frame_count = v
		generate_noise_cache()
@export var fps: int = 30

var noise_cache: Dictionary[int, Texture2D] = {}

var elapsed: float = 0.0
var _frame: int = 0

func _ready() -> void:
	generate_noise_cache()

func _process(delta: float) -> void:
	
	if texture and texture is NoiseTexture2D and texture.noise and visible:
		elapsed += delta
		
		if elapsed >= (1.0 / float(fps)):
			elapsed = 0.0
			
			_frame = wrapi(_frame + 1, 0, frame_count)
			
			if not noise_cache.has(_frame):
				generate_noise_cache()
				
			texture = noise_cache[_frame]


func generate_noise_cache():
	if not texture is NoiseTexture2D:
		return
	
	if not texture.noise:
		return
	noise_cache.clear()
	
	for count in range(frame_count):
		var clone = texture.duplicate_deep()
		
		clone.noise.seed = count
		noise_cache.set(count, clone)
