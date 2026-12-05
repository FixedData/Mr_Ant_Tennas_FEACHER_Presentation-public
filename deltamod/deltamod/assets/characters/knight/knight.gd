@tool
extends DeltaruneCharacter

@export var can_shift: bool = true

@onready var jump_player: AnimationPlayer = $jump_player
@onready var danimation_player: AnimationPlayer = $AnimationPlayer
@onready var afterimage_generator: Node2D = $afterimage_generator

@onready var shake_offset: Node2D = $shake_offset
@onready var float_offset: Node2D = $shake_offset/jump_offset/float_offset
@onready var jump_offset: Node2D = $shake_offset/jump_offset

var noise = FastNoiseLite.new()

var shake_strength: float = 0.0
var shake_pow: int = 2
var shake_decay: float = 2.2
var shake_max_offset = Vector2(2, 2)
var noise_y: int = 0

var is_leaving: bool = false


func _ready() -> void:
	super()
	
	noise.seed = 4
	noise.noise_type = FastNoiseLite.TYPE_SIMPLEX
	
	if not Engine.is_editor_hint():
		(animation_player as AnimatedSprite2D).animation_finished.connect(func():
			if animation_player.animation == &"leave" and is_leaving:
				animation_player.visible = false
				is_leaving = false
			)

func _process(delta: float) -> void:
	super(delta)
	if not Engine.is_editor_hint():
		if afterimage_generator:
			afterimage_generator.shifting = current_animation != &"idle" and can_shift
		
		if shake_strength:
			shake_strength = max(shake_strength - shake_decay * delta, 0)
			shake()

		if is_node_ready():
			afterimage_generator.target_offset = shake_offset.position + jump_offset.position + float_offset.position

func play_animation(anim_id: StringName = &"", context: AnimContext = AnimContext.NONE, restart: bool = true, time: float = -1.0):
	super(anim_id, context, restart, time)
	
	if jump_player.has_animation(anim_id):
		#jump_player.play(anim_id)
		shake_strength = 1.0


func shake():
	var amount = pow(shake_strength, shake_pow)
	
	noise_y += wrapi(noise_y + 1, 0, 100)
	shake_offset.position.x = shake_max_offset.x * amount * noise.get_noise_2d(noise.seed * 2, noise_y)
	shake_offset.position.y = shake_max_offset.y * amount * noise.get_noise_2d(noise.seed * 3, noise_y)

func leave() -> void:
	is_leaving = true
	play_animation(&"leave", Character.AnimContext.SPECIAL)
