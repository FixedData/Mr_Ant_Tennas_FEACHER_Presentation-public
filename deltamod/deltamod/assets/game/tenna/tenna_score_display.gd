extends Control

@onready var score_label: Label = %score


func _ready() -> void:
	Signals.play_stats_changed.connect(stats_changed)
	

func stats_changed(stats: NoahStats):
	score_label.text = str(stats.score_as_int)
