extends ColorRect

@onready var bg_modulate: Node2D = $"bg modulate"

@onready var slash_right: Polygon2D = $SlashRight
@onready var slash_left: Polygon2D = $slashLeft
@onready var slash_graphic: Sprite2D = $slash_graphic
@onready var animation_player: AnimationPlayer = $AnimationPlayer
@onready var effect: ColorRect = $effect


var copies: Array = []
var particles: Array = []

var cached_pos: Vector2
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	cached_pos = position
	
	var copy = bg_modulate.duplicate()
	copy.modulate.a = 0.0
	slash_right.add_child(copy)
	
	var copy2 = bg_modulate.duplicate()
	copy2.modulate.a = 0.0
	slash_left.add_child(copy2)
	
	copies = [copy, copy2]
	particles = [copy.get_node(^"particles"), copy2.get_node(^"particles")]
	
	bg_modulate.visible = false
	
	effect.material.set_shader_parameter("u_mix", 1.0)
	
	Signals.settings_loaded.connect(settings_loaded)
	settings_loaded()

func settings_loaded():
	position = cached_pos - get_parent().position
	
func toggle_particles():
	$"bg modulate/particles".emitting = not $"bg modulate/particles".emitting
	
	
	if $"bg modulate/particles/idiot".is_playing():
		$"bg modulate/particles/idiot".pause()
	else:
		$"bg modulate/particles/idiot".play("iodiot")
		
	for copy in copies:
		copy.get_node(^"particles").emitting = $"bg modulate/particles".emitting
		
		var anim = copy.get_node(^"particles/idiot")
		if anim.is_playing():
			anim.pause()
		else:
			anim.play("iodiot")

func was_cut():
	
	slash_left.add_child(slash_graphic.duplicate())
	
	slash_right.add_child(slash_graphic.duplicate())
	
	slash_graphic.visible = false
	
	bg_modulate.visible = false
	slash_left.visible = true
	slash_right.visible = true

func fade_in():
	for copy in copies:
		create_tween().tween_property(copy, "modulate:a", 1.0, GameManager.conductor.seconds_per_beat * 4.0)


func weaken_effect() -> void:
	var twn = create_tween().set_parallel()
	
	twn.tween_property(effect.material, "shader_parameter/u_mix", 0.0, 0.5)
	
	for particle in particles:
		twn.tween_property(particle, ^"speed_scale", 0.0, 0.5)
