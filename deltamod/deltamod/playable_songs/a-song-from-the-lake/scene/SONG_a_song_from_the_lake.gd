extends BasicSong
@onready var dialogue: AnimatedSprite2D = $Camera2D/Dialogue

var intro_dialouge: Array = [
	"* Kris...?",
	"* Kris, are you feeling all\n  right...?",
	"* I know it is the weekend,\n  but...",
	"* You have not left your room\n  all day.",
	"* The... Festival was today, you\n  know.",
	"* The sun is going down now...",
	"* If you get up now, you could\n  still see the parade.",
	"* Kris, at the very least, you \n  should eat something.",
	"* There is some honey toast on\n  the table downstairs...",
	"* I made it for you.",
	"* ... well, I will be downstairs\n  reading.",
	"* I know it has been difficult \n  without your brother...",
	"* But...",
	"* ... well.",
	"* No one can make you get out of bed, honey."
	
	
]
func advance_dialogue(idx: int):
	
	dialogue.play_dialogue(intro_dialouge[idx], [], 1.0)

@export var story: bool

@onready var delta_song: DeltaSong = get_tree().get_first_node_in_group(&"deltaSong")
@onready var text_box: Sprite2D = $Camera2D/ColorRect/box

func start_song() -> void:
	if DeltaUtils.is_story_mode:
		can_pause = false
		#delta_song.can_pause = false
		$intro/intro.play("intro")
		$intro/intro.animation_finished.connect(func(s):
			Signals.play_song_ready_to_start.emit()
			$AnimationPlayer.play("song")
			can_pause = true
			
		)
	else:
		super()
		$AnimationPlayer.play("song")

func _ready() -> void:
	super()
	get_window().content_scale_size = Vector2(640, 480)
	if GameManager.play_mode == GameManager.PLAY_MODE.PLAYLIST:
		playstate.next_scene = "res://deltamod/deltamod/assets/scenes/credits/lake/credits_scene_lake.tscn"
	else:
		playstate.next_scene = DeltaUtils.get_main_menu_scene()
		
	if OS.is_debug_build() and SettingsManager.data.chart_start_at_current_position:
		$AnimationPlayer.seek(ChartEditor.song_position)
	
	Signals.settings_loaded.connect(settings_loaded)
	Signals.play_song_finished.connect(song_finished)
	settings_loaded()

func song_finished():
	DeltaruneSave.beat_lake = true

func _on_new_event(time: float, event_name: String, event_parameters: Array) -> void:
	match event_name: 
		"comment":
			match event_parameters[0]:
				"noahisfatandgay":
					$AnimationPlayer.play()

func settings_loaded():
	if SettingsManager.data.downscroll:
		text_box.position.y = 64.0
	else:
		text_box.position.y = 207.0
	#
