extends "res://noah/constants.gd"
class_name DeltaConstants

#region Scene UIDs
const MAIN_MENU_SCENE: String = "res://deltamod/deltamod/assets/scenes/start/main_menu_scene.tscn"
const TITLE_SCENE: String = "res://deltamod/deltamod/assets/scenes/title/title_scene.tscn"
const TENNA_TITLE_SCENE: String = 'res://deltamod/deltamod/assets/scenes/start/demo/main_menu_scene_tenna.tscn'
const PAUSE_SCENE: String = 'res://deltamod/deltamod/assets/scenes/pause/pause_scene.tscn'
const OFFSET_CALIBRATION_SCENE: String = "res://deltamod/deltamod/assets/scenes/offset_calibration/deltarune_offset_calibrator.tscn"
#endregion

const DELTA_GOLD_RANK_NAME: String = 'T'
## The perfect rank. acquired if the player hits all notes.
const DELTA_PERFECT_RANK_NAME: String = 'S'
## The Excellent rank. acquired if [member NoahStats.grade] is equal or above [constant NoahStats.EXCELLENT_RANK_REQ].
const DELTA_EXCELLENT_RANK_NAME: String = 'A'
## The Gret rank. acquired if [member NoahStats.grade] is equal or above [constant NoahStats.GREAT_RANK_REQ].
const DELTA_GREAT_RANK_NAME: String = 'B'
## The Good rank. acquired if [member NoahStats.grade] is equal or above [constant NoahStats.GOOD_RANK_REQ].
const DELTA_GOOD_RANK_NAME: String = 'C'
## The lowest rank. acquired if [member NoahStats.grade] is lower than [constant NoahStats.GOOD_RANK_REQ].
const DELTA_LOSS_RANK_NAME: String = 'Z'

func _init() -> void:
	START_MENU_SCENE = "uid://pm31xpawmtmb"
	OPTIONS_MENU_SCENE = "res://deltamod/deltamod/assets/scenes/options/options_scene.tscn"
	TRANSITIONS.set(&"retro_fade", &"res://deltamod/_override/transitions/retro_fade.tscn")
	DEFAULT_TRANSITION = &"retro_fade"
	
	NOTE_TYPES.set("Ralsei Note", "")
	NOTE_TYPES.set("Susie Note", "")
	NOTE_TYPES.set("GF Sing", "")
	
	EVENT_DATA.set("subtitles",{
		"parameters": ["sub"]
	})
