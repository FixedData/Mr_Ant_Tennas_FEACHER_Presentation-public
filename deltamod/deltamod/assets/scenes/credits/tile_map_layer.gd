extends TileMapLayer

func _ready() -> void:
	if DeltaruneSave.beat_lake:
		set_cell(Vector2(31, 4), 0, Vector2(3, 1))
	elif DeltaruneSave.beat_berdly:
		set_cell(Vector2(31, 4), 0, Vector2(1, 1))
