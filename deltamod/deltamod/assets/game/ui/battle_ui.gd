extends Control
class_name DeltaBattleUI

@export var start_open: bool = true

@export var characters: Array[CharUIStructure] = []

@onready var score_counter: Label = $"bg/labels/score_seperation/score_hbox/score_counter"
@onready var combo_counter: Label = $"bg/labels/score_seperation/combo_hbox/combo_counter"
@onready var miss_counter: Label = $bg/labels/miss_counter
@onready var miss_text: Label = $bg/labels/miss_text
@onready var char_box: TextureRect = $bg/char_box
@onready var char_container: HBoxContainer = $bg/char_box/char_container
@onready var labels: Control = $bg/labels
@onready var bg: ColorRect = $bg
@onready var score_seperation: HBoxContainer = $bg/labels/score_seperation

@onready var delta_health_manager: DeltaHealthManager = $DeltaHealthManager

var PRELOAD = load('uid://dtj6tgrbgq7pl')

#region tween in stuff
var anim_elapsed: float = 0.0
var anim_duration: float = 0.5
var is_animating: bool = false
var animate_leaving: bool = false
var fps_elapsed: float = 0.0
#endregion

func _ready() -> void:
	for _char in characters:
		var child = PRELOAD.instantiate()
		child.data = _char
		char_container.add_child(child)
		
		delta_health_manager.on_damage_taken.connect(child.damage_taken)
		delta_health_manager.on_health_gained.connect(child.health_gained)
		delta_health_manager.on_char_status_changed.connect(child.char_status_changed)
		
		delta_health_manager.add_char_from_struct(_char)
		
	
	Signals.play_stats_changed.connect(on_stats_changed)
	Signals.settings_loaded.connect(on_settings_updated)
	
	call_deferred(&"on_settings_updated")
	
	if start_open:
		anim_elapsed = 1.0
	
	call_deferred(&"process_open_animation", 1.0 if start_open else 0.0)


func on_stats_changed(v: NoahStats):
	
	var abs_score = absi(v.score_as_int)
	var prefix: String = '' if v.score_as_int >= 0 else '-'
	miss_counter.text = str(v.misses)
	score_counter.text = prefix + str(abs_score).lpad(4, '0')
	combo_counter.text = str(v.max_combo).lpad(4, '0')

func on_settings_updated():
	if SettingsManager.data.downscroll:
		bg.position.y = 0
		char_box.position.y = bg.size.y - char_box.size.y
		labels.position.y = 0
		score_seperation.position.y = 19
		
		# a little funny but its alright ig
		miss_text.position.y = 22
		miss_counter.position.y = 2
	else:
		bg.position.y = 480 - bg.size.y
		char_box.position.y = 0
		labels.position.y = char_box.size.y
		score_seperation.position.y = 1
		
		miss_text.position.y = 30
		miss_counter.position.y = 10
	
	
	process_open_animation(anim_elapsed)


func _process(delta: float) -> void:
	
	if is_animating:
		fps_elapsed += delta
		while fps_elapsed >= (1.0 / 30.0):
			fps_elapsed -= 1.0 / 30.0
			anim_elapsed += (1.0 / 30.0) / anim_duration
			
		process_open_animation(anim_elapsed)

func init_battle_ui(is_leaving: bool = false):
	anim_elapsed = 0.0
	is_animating = true
	animate_leaving = is_leaving

func process_open_animation(progress: float):
	progress = clampf(progress, 0.0, 1.0)
	if progress >= 1.0:
		is_animating = false
	
	progress = sin((PI / 2.0) * progress)
	
	var start_pos = bg.size.y
	if SettingsManager.data.downscroll:
		start_pos *= -1
	
	if not animate_leaving:
		progress = 1.0 - progress
	offset_transform_position.y = start_pos * progress
	
	labels.offset_transform_position.y = (start_pos * 1.01) * progress
	char_container.offset_transform_position.y = (start_pos * 1.01) * progress
	
