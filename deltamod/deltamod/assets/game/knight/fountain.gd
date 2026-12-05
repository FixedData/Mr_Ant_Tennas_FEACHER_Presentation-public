extends Node2D

@onready var animated_sprite_2d: AnimatedSprite2D = $fountain/AnimatedSprite2D
@onready var animated_sprite_2d_4: AnimatedSprite2D = $fountain/AnimatedSprite2D4
@onready var animated_sprite_2d_3: AnimatedSprite2D = $fountain/AnimatedSprite2D3
@onready var animated_sprite_2d_2: AnimatedSprite2D = $fountain/AnimatedSprite2D2

func _ready() -> void:
	animated_sprite_2d.set_frame_and_progress(0, 0.0)
	animated_sprite_2d_4.set_frame_and_progress(0, 0.0)
	animated_sprite_2d_3.set_frame_and_progress(0, 0.0)
	animated_sprite_2d_2.set_frame_and_progress(0, 0.0)



func start_shifting():
	$AnimationPlayer.play("new_animation")
	$AnimationPlayer2.play("new_animation")
	$AnimationPlayer3.play("new_animation")
	
