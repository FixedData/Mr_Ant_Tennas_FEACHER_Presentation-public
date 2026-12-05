@tool
extends Character
class_name DeltaruneCharacter

## this isnt deltarune but i wanted u
@export var _is_player: bool = false


const INVINCIBILITY_TIME: float = 0.33
var invinc_elapsed: float = 0.0
var is_invincible: bool : 
	get(): return invinc_elapsed > 0.0
	
var heal_emitter: GPUParticles2D
var heal_snd: AudioStreamPlayer

## x is the min y is the max
@export_range(0.0, 1.0,0.01) var defence: float = 0.0

var DMG_NUMBER_PRELOAD: PackedScene = load("uid://bo8jun8yxxmfg")
var dmg_snd: AudioStreamPlayer

var shaker: DeltaruneShaker

func take_damage(dmg: int) -> void:
	if get(&"visible") == false:
		return
	play_animation(&"miss")
	
	dmg_snd.play()
	
	shaker.hurt()
	invinc_elapsed = INVINCIBILITY_TIME
	
	spawn_damage_number(str(absi(dmg)))
	
	#TODO why does the char tell every shaker to shake ?
	get_tree().call_group(&"shakers", &"start_shake")
	Signals.character_took_damage.emit(self, dmg)

func spawn_damage_number(text: String) -> Node:
	var instance = DMG_NUMBER_PRELOAD.instantiate()
	instance.text = text
	instance.position.y -= 7 * 2
	instance.char = self
	add_child(instance)
	return instance

var downed: bool = false : set = set_downed

func set_downed(v: bool) -> void:
	downed = v
	if v:
		play_animation(&"downed", AnimContext.LOCKED)
	else:
		if current_context == AnimContext.LOCKED:
			current_context = AnimContext.NONE
			heal_snd.play()
			heal_emitter.emitting = true
			animation_player.self_modulate = Color.WHITE * 10.0
			create_tween().tween_property(animation_player, "self_modulate", Color.WHITE, 0.2)
		
		play_animation(&"idle")
	
	Signals.character_status_changed.emit(self, v)

func _ready() -> void:
	super()
	
	if not Engine.is_editor_hint():
		dmg_snd = AudioStreamPlayer.new()
		add_child(dmg_snd)
		dmg_snd.stream = load("res://deltamod/deltamod/assets/sounds/snd_hurt1.wav")
		
		heal_snd = AudioStreamPlayer.new()
		add_child(heal_snd)
		heal_snd.stream = load("res://deltamod/deltamod/assets/sounds/snd_heal_c.wav")
		
		heal_emitter = load("res://deltamod/deltamod/assets/game/heal_particles.tscn").instantiate()
		add_child(heal_emitter)
	if not Engine.is_editor_hint() and animation_player is AnimatedSprite2D:
		shaker = DeltaruneShaker.new()
		add_child(shaker)
		shaker.shake_target = animation_player

func _process(delta: float) -> void:
	
	if Engine.is_editor_hint():
		_editor_process(delta)
	else:
		if holding:
			hold_animation()
		
		sing_time -= delta
		if sing_time <= 0 and !can_dance and not is_pressing_inputs():
			can_dance = true
		
		if invinc_elapsed >= 0.0:
			invinc_elapsed -= delta
			
			if animation_player and animation_player is AnimatedSprite2D:
				if invinc_elapsed <= 0.0:
					animation_player.visible = true
				else:
					animation_player.visible = int(invinc_elapsed * 100) % 2 == 0


func is_pressing_inputs() -> bool:
	if not _is_player:
		return false
	return Input.is_action_pressed(&"note_left") or \
		Input.is_action_pressed(&"note_down") or \
		Input.is_action_pressed(&"note_up") or \
		Input.is_action_pressed(&"note_right")
	
