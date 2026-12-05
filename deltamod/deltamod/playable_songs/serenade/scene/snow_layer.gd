extends Node2D

@onready var animation_player: AnimationPlayer = $AnimationPlayer

func play(anim: StringName):
	animation_player.play(anim)
