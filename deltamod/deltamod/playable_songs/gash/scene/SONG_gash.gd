extends DeltaSong

func _ready() -> void:
	super()
	
	Signals.play_song_finished.connect(on_song_complete)
	if OS.is_debug_build() and SettingsManager.data.chart_start_at_current_position:
		$introStuff/Intro.seek(ChartEditor.song_position, true)
		

func on_song_complete():
	DeltaruneSave.set_flag("unlocked_berdly", true)
	if not DeltaruneSave.beat_berdly:
		playstate.next_scene = "res://deltamod/deltamod/assets/scenes/title/title_scene.tscn"
	else:
		playstate.next_scene = DeltaUtils.get_main_menu_scene()


func on_settings_loaded():
	if 'position' in self:
		if SettingsManager.data.downscroll:
			self.position.y = 20
		else:
			self.position.y = 0
			
func _on_create_note(time: float, lane: int, note_length: float, note_type: String, tempo: float):
	if playstate:
		if not playstate.strums.is_empty():
			var id: int = -1
			var strumline_idx: int = lane / DIRECTIONS
			match note_type:
				"Susie Note":
					strumline_idx = 0
					id = 2
				"Ralsei Note":
					strumline_idx = 0
					id = 3
					
			var note = playstate.strums[strumline_idx].create_note(time, lane % 4, note_length, note_type, tempo, id)

func get_group_from_note_or_manager(note: Note, manager: StrumManager) -> StringName:
	if note:
		if note.note_type == "Susie Note":
			return &"susie"
		elif note.note_type == 'Ralsei Note':
			return &"ralsei"
	match manager.id:
		1: return &'enemy'
		2: return &"susie"
		3: return &"ralsei"
		_: return &"player"

func get_id_from_group(grp: StringName) -> int:
	if grp == &"player":
		return 0
	elif grp == &"susie":
		return 2
	elif grp == &"ralsei":
		return 3
	return 1
	
func _on_new_event(time: float, event_name: String, event_parameters: Array):
	super(time, event_name, event_parameters)

func show_combo(rating: NoahStats.HIT_RATING, _combo: int):
	pass
