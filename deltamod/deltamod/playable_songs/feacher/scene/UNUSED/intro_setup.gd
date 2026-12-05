@icon("res://addons/at-icons/node2d/bug.svg")
extends Node2D

@export var feacher: DeltaSong
@export var tenna_stage: Node2D

@export var story: bool = true

@export var actors: Array[Node2D]


var cut_left: Control
var cut_right: Control
# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	
	if story:
		set_song_visibility(false)
		
		for actor in actors:
			actor.visible = false
		
		cut_left = Control.new()
		cut_right = Control.new()
		
		call_deferred(&"add_sibling", cut_left)
		call_deferred(&"add_sibling", cut_right)
		
		cut_left.clip_contents = true
		cut_right.clip_contents = true
		
		
		cut_left.size = tenna_stage.get_node(^"size_helper").size / Vector2(2, 1)
		cut_right.size = tenna_stage.get_node(^"size_helper").size / Vector2(2, 1)
		
		
		cut_right.position.x = cut_right.size.x
		
		tenna_stage.visible = true
		
		cut_left.add_child(tenna_stage.duplicate())
		cut_right.add_child(tenna_stage.duplicate())
		
		cut_right.get_child(0).position.x -= cut_right.size.x
		
		tenna_stage.visible = false
		
		cut_right.position.x += 640
		cut_left.position.x -= 640

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	pass

func build_bg() -> void:
	
	var twn = create_tween().set_parallel()
	
	twn.tween_property(cut_left, "position:x", 0, 0.7)
	twn.tween_property(cut_right, "position:x", cut_right.size.x, 0.7)
	
	await get_tree().create_timer(0.8).timeout
	
	
	set_song_visibility(true)


func set_song_visibility(v: bool):
	feacher.get_node(^"%tenna stage").visible = true
	
	
	
	pass
	
	
	
	
	
	
	
	
