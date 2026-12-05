extends Node


@onready var dialogue_intro: AnimatedSprite2D = $".."

var dialogues: Array = [
	["* And, I've just been having SO\n  much fun playing with you all,", 2.0],
	["* I... just don't want it to end!", 1.0],
	["* So... for the audience...\n  for the contestants...\n  for the host,", 3.0],
	["* and most importantly the grand\n  finale,", 1.0],
	["* say it with me folks!", 1.0],
	["", 0.0]
]
var dialogue_index: int = 0

@export var can_interact: bool = false

# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if can_interact and Input.is_action_just_pressed(&"menu_accept"):
		if dialogue_index > dialogues.size() - 1:
			complete_dialogue()
		elif not dialogue_intro.is_dialogue_awaiting():
			advance_dialogue()
		else:
			dialogue_intro.force_finish()

func advance_dialogue():
	var d = dialogues[dialogue_index]
	
	dialogue_intro.play_dialogue(d[0], [], d[1])
	
	on_dialogue(dialogue_index)
	
	dialogue_index += 1
	

func on_dialogue(idx: int):
	
	var p: AnimationPlayer = get_parent().get_parent()
	match idx:
		0:
			p.play("intro1")
		1:
			p.play('intro2')
		2:
			p.play("intro3")
		5:
			p.play('intro4')

func complete_dialogue() -> void:
	Signals.play_song_ready_to_start.emit()
	pass
