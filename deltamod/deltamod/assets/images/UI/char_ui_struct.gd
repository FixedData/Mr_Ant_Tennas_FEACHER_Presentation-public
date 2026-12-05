extends Resource
class_name CharUIStructure

@export var group: StringName = ''

## fuck you vlad
@export_file("*.png") var portrait_path: String = ""

## fuck you vlad
@export_file("*.png") var name_path: String = ""

@export var max_hp: int = 160

@export var on_downed_hp: int = -50

@export var highlight_colour: Color = Color.CYAN

@export var note_types: Array[StringName] = [""]

@export var is_enemy: bool = false
