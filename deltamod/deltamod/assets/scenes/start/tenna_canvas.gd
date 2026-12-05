extends Control

@export var cut_left: Control
@export var cut_right: Control
@export var bg: Node2D

func _ready() -> void:
	var copy = bg.duplicate()
	cut_left.add_child(copy)
	
	var copy2 = bg.duplicate()
	cut_right.add_child(copy2)
	
	cut_left.visible = false
	cut_right.visible = false

func was_cut():
	cut_left.visible = true
	cut_right.visible = true
	bg.visible = false
