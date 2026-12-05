extends Control

@onready var label: Label = $Label

var char: Character

var text: String = '0'

func _ready() -> void:
	label.text = text

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	queue_free()


func _process(delta: float) -> void:
	if char and char.animation_player and char.animation_player is AnimatedSprite2D:
		offset_transform_position = char.animation_player.offset
