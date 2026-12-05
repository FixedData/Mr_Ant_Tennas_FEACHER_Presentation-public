extends Node2D

@export var dance_frame_offset : int = 0

@onready var werewire: AnimatedSprite2D = $werewire
@onready var pacified_werewire: Sprite2D = $"pacified werewire"
@onready var plug: Sprite2D = $Plug
@onready var afterimage_factory: AfterimageFactory = $AfterimageFactory
@onready var animation_player: AnimationPlayer = $AnimationPlayer

var being_pacified: bool = false

func _ready() -> void:
	werewire.set_frame_and_progress(werewire.frame + dance_frame_offset, werewire.frame_progress)

func play(anim: StringName) -> void:
	werewire.play(anim)

func pacifiy() -> void:
	if being_pacified:
		return
	
	being_pacified = true
	
	animation_player.play(&"pacify")
