extends Node

@onready var lv_label: Label = %LVLabel
@onready var lv_bar: ProgressBar = %LVBar
@onready var swords: HBoxContainer = $SWORDS
@onready var lvl: TextureRect = $SWORDS/lvl
@export var gubby_kill_sound: AudioStreamPlayer

var __silent: bool = false
var cur_killed_gubbies:int = 0 :
	set(v):
		if v > 0 and not __silent:
			gubby_kill_sound.play()
			print('??')
		cur_killed_gubbies = v

var level_data = [
	["LV1", 0],
	["LV2", 2],
	["LV3", 2 + 5],
	["MAX", 2 + 5 + 8]
]

var last_lavel = level_data[0][0]
var cur_level = level_data[0][0]

func _ready() -> void:
	if CreditsFlowerScene.killed_all_gubbies:
		__silent = true
		cur_killed_gubbies = 15
		update_bar()
		
		while swords.get_child_count() < 3:
			add_sword()
		__silent = false
		

func update_bar():
	var cur_killed_bottom:int = 0
	var cur_killed_next:int = 0
	
	var idx:int = 0
	for lv in level_data:
		if cur_killed_gubbies >= lv[1]:
			cur_killed_bottom = lv[1]
			cur_level = lv[0]
			if idx + 1 < level_data.size():
				cur_killed_next = level_data[idx + 1][1]
		
		idx += 1
	
	lv_bar.visible = CreditsFlowerScene.obtained_sword
	lv_label.visible = CreditsFlowerScene.obtained_sword
	swords.visible = CreditsFlowerScene.obtained_sword
	
	lv_bar.min_value = cur_killed_bottom
	lv_bar.max_value = cur_killed_next
	lv_bar.value = cur_killed_gubbies
	lv_label.text = cur_level
	
	if cur_level != last_lavel:
		if not __silent:
			$"../../levelup".play()
		add_sword()
		last_lavel = cur_level
	

func add_sword():
	lvl.get_parent().add_child(lvl.duplicate())

func _process(delta:float):
	update_bar() # todo move to signal
