extends Node2D
var cur = 0
@onready var hello: Label = $hello
@onready var title_gray: Label = $"title gray"
@onready var actual_thing_yellow: Label = $"actual thing yellow"

var idx: int = 0

func _ready():
	get_window().content_scale_size = Vector2(640, 480)

func _on_animation_player_animation_finished(anim_name: StringName) -> void:
	Global.change_scene_to(DeltaConstants.MAIN_MENU_SCENE)

func _update_dialogue():
	idx += 1

func _process(delta: float) -> void:
	if idx == 0:
		hello.text = 'DELTARUNE\nby Toby Fox'
	if idx == 1:
		hello.text = "Mr \"Ant\" Tenna's\nFEACHER Presentation\nby Fidy50"
	if idx == 2:
		hello.text = "Berdly's Serenade Spectacular!\nby infry and vladosikos17"
	if idx == 3:
		title_gray.text = '-Main Artist-\n\n-Animated Cutscenes-\n\n-HUD assets and Concepts-\n\n\n-Cleanup and Background Assets-'
		hello.text = 'infry\n\nBennieBo0\n\nLemonMarkers\nSalesman999\n\nAdrii\nvladosikos17'
	if idx == 4:
		title_gray.text = '-Music-\n(Berdly\'s Serenade Spectacular)\n\n(Serenade)'
		hello.text = '\nvladosikos17 and xyy\n\nvladosikos17'
	if idx == 5:
		title_gray.text = '-Music-\n(A Song from the Lake)'
		hello.text = '\nvladosikos17'
	if idx == 6:
		title_gray.text = '-Programming-\n-Menus-\n-VFX Implementation-\n\n-Song Event Implementation-'
		hello.text = '\n\ndata5\n\ndata5\nvladosikos17\ninfry'
	if idx == 7:
		title_gray.text = '-Charting-'
		hello.text = 'Grimlock495'
	if idx == 8:
		title_gray.text = '-Special Thanks-'
		hello.text = 'noxhy (Noah Engine)\nLexxiemow (Storyboard Concepts)\nfunkypop (funkypop)\nKaneTide (Stick Of Truth)'
