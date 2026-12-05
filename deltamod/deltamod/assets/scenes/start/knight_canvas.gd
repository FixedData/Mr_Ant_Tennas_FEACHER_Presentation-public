extends Control


@export var slash_left: Polygon2D
@export var slash_right: Polygon2D
@export var cut_graphic: Sprite2D
@export var bg: Node2D

func _ready() -> void:
	var copy = bg.duplicate()
	copy.modulate.a = 1.0
	slash_left.add_child(copy)
	
	var copy2 = bg.duplicate()
	copy2.modulate.a = 1.0
	
	slash_right.add_child(copy2)
	
	slash_left.visible = false
	slash_right.visible = false


func was_cut():
	
	slash_left.visible = true
	slash_right.visible = true
	
	slash_left.add_child(cut_graphic.duplicate())
	
	slash_right.add_child(cut_graphic.duplicate())
	
	bg.visible = false
	cut_graphic.visible = false
	
	get_tree().set_group("noise", "visible", true)
