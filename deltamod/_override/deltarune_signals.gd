extends "res://noah/signals.gd"
@warning_ignore_start('unused_signal')


signal character_took_damage(char: DeltaruneCharacter, dmg: int)

signal character_status_changed(char: DeltaruneCharacter, downed: bool)
