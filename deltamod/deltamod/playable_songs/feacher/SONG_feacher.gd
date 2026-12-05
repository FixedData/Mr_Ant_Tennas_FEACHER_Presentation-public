extends DeltaSong

@export var intro_handler: Node2D

func start_song() -> void:
	#intro_handler.
	#await get_tree().create_timer(0.9).timeout
	#
	#intro_handler.initiate_battle()
	pass


func _on_create_note(time: float, lane: int, note_length: float, note_type: String, tempo: float):
	if playstate:
		if not playstate.strums.is_empty():
			var id: int = -1
			var strumline_idx = lane / DIRECTIONS
			match note_type:
				"Susie Note":
					strumline_idx = 0
					id = 2
				"Ralsei Note":
					strumline_idx = 0
					id = 3
			playstate.strums[strumline_idx].create_note(time, lane % 4, note_length, note_type, tempo, id)

func get_group_from_note_or_manager(note: Note, manager: StrumManager) -> StringName:
	if note:
		if note.note_type == "Susie Note": return &"susie"
		elif note.note_type == 'Ralsei Note': return &"ralsei"
		
	match manager.id:
		1: return &'enemy'
		2: return &"susie"
		3: return &"ralsei"
		_: return &"player"
		
func get_id_from_group(grp: StringName) -> int:
	if grp == &"player": return 0
	elif grp == &"susie": return 2
	elif grp == &"ralsei": return 3
	return 1

func on_settings_loaded() -> void:
	#return
	if 'position' in self:
		if SettingsManager.data.downscroll:
			self.position.y = 50
		else:
			self.position.y = 0
