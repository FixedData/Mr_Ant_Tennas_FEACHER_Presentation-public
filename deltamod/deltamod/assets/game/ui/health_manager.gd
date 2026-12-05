extends Node
class_name DeltaHealthManager
@warning_ignore_start("shadowed_global_identifier")

signal on_damage_taken(char_data: CharData, dmg: int)
signal on_health_gained(char_data: CharData, hp: int)
signal on_char_status_changed(char_data: CharData)

@onready var song: DeltaSong = get_tree().get_first_node_in_group(&"deltaSong")
@onready var ps: DeltaPlayState = get_tree().get_first_node_in_group(&"playstate")

@export var die_on_any_death: bool = false

var chars: Array[CharData] = []

func _ready() -> void:
	Signals.play_note_miss.connect(note_miss)
	Signals.play_note_hit.connect(note_hit)

func note_hit(note: BasicNote, lane: int, delta: float, manager: StrumManager) -> void:
	if manager.enemy_slot:
		return
	
	if not song:
		return
	
	var grp: StringName = song.get_group_from_note_or_manager(note, manager)
	
	for char in chars:
		if char.group == grp:
			var delta_char = get_visible_char_in_group(grp)
			if not delta_char:
				break
			if delta_char.get(&"is_invincible") == true:
				continue
			
			on_health_gained.emit(char, char.gain_health())
			
			
			
			if char.health > 0 and delta_char.downed:
				delta_char.downed = false
				on_char_status_changed.emit(char)
				ps.unmute_track(note.id)
		else:
			var delta_char = get_visible_char_in_group(char.group)
			if not delta_char:
				break
			if delta_char.get(&"is_invincible") == true:
				continue
			
			if delta_char.downed:
				on_health_gained.emit(char, char.gain_health())
			
				if char.health > 0 and delta_char.downed:
					delta_char.downed = false
					on_char_status_changed.emit(char)
					ps.unmute_track(song.get_id_from_group(char.group))


func note_miss(note: BasicNote, lane: int, manager: StrumManager) -> void:
	if manager.enemy_slot:
		return
	
	if not song:
		return
	
	var grp: StringName = song.get_group_from_note_or_manager(note, manager)
	
	for char in chars:
		if char.group == grp:
			var delta_char = get_visible_char_in_group(grp)
			if not delta_char:
				break
			if delta_char.get(&"is_invincible") == true:
				break
			
			var dmg = char.take_damage(1.0 - delta_char.defence)
			on_damage_taken.emit(char, dmg)
			get_tree().call_group(char.group, &"take_damage", dmg)
			
			if char.health < 1 and not delta_char.downed:
				delta_char.spawn_damage_number("Down").get_node(^"Label").modulate = Color.RED
				delta_char.downed = true
				on_char_status_changed.emit(char)
				ps.mute_track(note.id)
			break
			
	var dead_count: int = 0
	for char in chars:
		if char.health < 1:
			dead_count += 1
	
	if dead_count == chars.size() or (die_on_any_death and dead_count > 0):
		Signals.play_died.emit()

func kill_char(grp: StringName) -> void:
	for char in chars:
		if char.group == grp:
			var old = char.on_downed_health
			char.on_downed_health = -999
			
			var dmg = char.take_damage(999)
			var delta_char = get_visible_char_in_group(grp)
			on_damage_taken.emit(char, dmg)
			
			char.on_downed_health = old
			delta_char.spawn_damage_number("Swoon").get_node(^"Label").modulate = Color.RED
			
			if not delta_char.downed:
				delta_char.downed = true
				on_char_status_changed.emit(char)
				ps.mute_track(song.get_id_from_group(grp))
			break

func revive_char(grp: StringName) -> void:
	for char in chars:
		if char.group == grp:
			var delta_char = get_visible_char_in_group(grp)
			
			var add = 0
			if char.health < 0:
				add = absi(char.health)
			
			on_health_gained.emit(char, char.gain_health(char.max_health / 2 + add))
			
			if char.health > 0 and delta_char.downed:
				delta_char.downed = false
				on_char_status_changed.emit(char)
				ps.unmute_track(song.get_id_from_group(grp))
				
			break
func add_char_from_struct(data : CharUIStructure):
	var character = CharData.new()
	character.max_health = data.max_hp
	character.group = data.group
	character.on_downed_health = data.on_downed_hp
	
	chars.append(character)

func get_visible_char_in_group(grp: StringName) -> Node:
	var nodes = get_tree().get_nodes_in_group(grp)
	
	for node in nodes:
		if node.call(&"is_visible_in_tree") == true:
			return node
	return null

class CharData:
	const DAMAGE_RANGE: Vector2i = Vector2i(12, 24)
	const HEALTH_GAIN_RANGE: Vector2i = Vector2i(2, 2)
	
	var on_downed_health: int = -100
	
	var max_health: int = 999 : 
		set(v):
			max_health = v
			health = max_health
			
	var health: int = 0
	
	var group: StringName
	
	func gain_health(custom: int = -1) -> int:
		var health_to_gain = custom
		
		if custom == -1:
			health_to_gain = randi_range(HEALTH_GAIN_RANGE.x, HEALTH_GAIN_RANGE.y)
		
		health_to_gain = snappedi(health_to_gain, 2)
		
		health = clampi(health + health_to_gain, -999, max_health)
		
		return health_to_gain
	
	func take_damage(resist_mult: float = 1.0) -> int:
		var dmg_to_take = randi_range(DAMAGE_RANGE.x, DAMAGE_RANGE.y)
		
		dmg_to_take = int(dmg_to_take * resist_mult)
		
		dmg_to_take = snappedi(dmg_to_take, 2)
		
		var old_health = health
		
		health = clampi(health - dmg_to_take, -999, max_health)
		
		if old_health > -1 and health < 0:
			health = on_downed_health
		
	
		
		return dmg_to_take
