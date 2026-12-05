extends Node2D
class_name CreditsFlowerScene

static var killed_all_gubbies: bool = false
static var obtained_sword: bool = false

@onready var credits_mus: AudioStreamPlayer = %CreditsBG
@onready var conductor: Conductor = %Conductor

@onready var camera: Camera2D = $Camera2D
@onready var kris: CharacterBody2D = $Kris
@onready var collider: TileMapLayer = $collider
@onready var collider_right: TileMapLayer = $collider_right
@onready var retro_sword: Sprite2D = $RetroSword

@export var top_hud:Node
@export var dialogue:RetroDialogue

var room_width: int = 16 * 12
var room_height: int = 16 * 8

var __silent: bool = false

const CREDIT_GUBBY = "uid://c1adofojdo46h"

var awesome_credits = [
	["fidy50", 'creator, charter'],
	["vladosikos17", 'director, composer', true],
	["infry", 'director, artist'],
	["dasxxy", 'composed "feacher"'],
	["z sharp studios", 'va, lyrics', true],
	["data5", 'coder, king', true],
	["wizardmantis", 'credits coder', true],
	["noxhy", 'noah engine'],
	["grimlock495", 'charter'],
	["salesman", 'va, 2d, 3d artist', true],
	["adrii", 'sprite artist', true],
	["benniebo0", 'sprites, cutscene', true],
	["chilltin", '2d, promo artist'],
	["lemonmarkers", 'artist, animator', true],
	["jadenutslol", 'tenna animator', true],
	["seanicgames", 'tenna artist'],
]

#ADD SPECIAL THANKS JUST AS A TEXT THAT APPEARS PLEASEEEEEEEE!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!!
#Estrogen_Storm - Susies Voice
#Denji - Old Susie Sprite
#Cynopotra
#RedTV

func _ready() -> void:
	for gubby in get_tree().get_nodes_in_group("gubby"):
		gubby.state = "walking"
	
	conductor.tempo = 128.5
	conductor.offset = 11.23
	conductor.new_beat.connect(beat_hit)
	
	
	
	if obtained_sword:
		retro_sword.queue_free()
		if not killed_all_gubbies:
			start_credits()
			
		else:
			__silent = true
			show_exit()
			__silent = false
			if DeltaruneSave.beat_lake: $flower2.play()
			

func _process(delta: float) -> void:
	#if Input.is_action_just_pressed("8"):
		#dialogue.show_box()
		#kris.can_input = false
		#await dialogue.dialogue_finished
		#kris.can_input = true
		#dialogue.is_post = true
	
	if kris.can_input:
		var cur_room:Vector2 = Vector2(
			floori(kris.position.x / room_width),
			floori(kris.position.y / room_height),
		)
		
		var next_room:Vector2 = Vector2(
			floori((kris.position.x + kris.velocity.x / 6.0) / room_width),
			floori((kris.position.y + kris.velocity.y / 6.0) / room_height)
		)
		
		if next_room.x > cur_room.x: transition_room(Vector2.RIGHT)
		elif next_room.x < cur_room.x: transition_room(Vector2.LEFT)
		elif next_room.y > cur_room.y: transition_room(Vector2.DOWN)
		elif next_room.y < cur_room.y: transition_room(Vector2.UP)

func transition_room(dir:Vector2):
	# TODO this doesnt work
	if collider.get_cell_tile_data(Vector2(kris.position.x + 16.0 * dir.x, kris.position.y + 16.0 * dir.y)) != null:
		return
	
	if dir.x != 0: # so kris turns left and right during transitions
		kris.velocity = Vector2(kris.SPEED * dir.x, 0)
	
	var next_cam_pos:Vector2 = Vector2(camera.position.x + room_width * dir.x, camera.position.y + room_height * dir.y)
	match next_cam_pos.x:
		-96.0:
			kris.can_input = false
			kris.velocity = Vector2.ZERO
			kris.spr.stop()
			for gub in get_tree().get_nodes_in_group("gubby"):
				gub.process_mode = Node.PROCESS_MODE_DISABLED
			Global.change_scene_to(DeltaConstants.MAIN_MENU_SCENE)
			return
		288.0:
			%CreditsBG.stream_paused = true
			for gub in get_tree().get_nodes_in_group("gubby"):
				gub.process_mode = Node.PROCESS_MODE_DISABLED
		96.0:
			%CreditsBG.stream_paused = false
			for gub in get_tree().get_nodes_in_group("gubby"):
				gub.process_mode = Node.PROCESS_MODE_INHERIT
	
	
	kris.can_input = false
	var tween:Tween = create_tween().set_parallel(true)
	tween.tween_property(camera, "position", next_cam_pos, 0.5)
	tween.tween_property(kris, "position", Vector2(kris.position.x + 16.0 * dir.x, kris.position.y + 16.0 * dir.y), 0.5)
	await tween.finished
	kris.can_input = true

var gubby_spawner_state:int = -9999

var cur_gub:CreditGubby
var cur_gub_right:CreditGubby

func beat_hit(beat: int, measure_relative: int):
	print(beat)
	match beat:
		-16:
			%CreditsLabel.text = "MR. ANT 'TENNAS'\nFEACHER PRESENTATION!"
			%CreditsLabel.visible = true
		0:
			%CreditsLabel.visible = false
			gubby_spawner_state = 0
		82:
			%CreditsLabel.text = "- SPECIAL THANKS -\n\n\n\n\n\n"
			%CreditsLabel.visible = true
		86:
			%CreditsLabel.text = "- SPECIAL THANKS -\nEstrogen Storm\n\n\n\n\n"
		90:
			%CreditsLabel.text = "- SPECIAL THANKS -\nEstrogen Storm\nDenji\n\n\n\n"
		94:
			%CreditsLabel.text = "- SPECIAL THANKS -\nEstrogen Storm\nDenji\nCynopotra\n\n\n"
		98:
			%CreditsLabel.text = "- SPECIAL THANKS -\nEstrogen Storm\nDenji\nCynopotra\nHeaddzo\n\n"
		102:
			%CreditsLabel.text = "- SPECIAL THANKS -\nEstrogen Storm\nDenji\nCynopotra\nHeaddzo\nRedTV\n"
		106:
			%CreditsLabel.text = "- SPECIAL THANKS -\nFunkypop\n\n\n\n\n"
		110:
			%CreditsLabel.text = "- SPECIAL THANKS -\nFunkypop\nKaneTide\n\n\n\n"
		112:
			%CreditsLabel.text = "- SPECIAL THANKS -\nFunkypop\nKaneTide\nDeathwish\n\n\n"
		114:
			%CreditsLabel.text = "THANKS FOR PLAYING!!!"
			for gub:CreditGubby in get_tree().get_nodes_in_group("gubby"):
				if gub.is_invincible:
					gub.hide()
		115:
			# end credits open right
			pass
	
	match gubby_spawner_state:
		0:
			var gub_data = awesome_credits.pop_front()
			if !gub_data:
				return
			
			cur_gub = load(CREDIT_GUBBY).instantiate()
			add_child(cur_gub)
			cur_gub.state = "talking"
			cur_gub.spr.flip_h = true
			cur_gub.set_text(gub_data[0], gub_data[1])
			cur_gub.set_spr(gub_data[0])
			
			if gub_data[0] == "dasxxy":
				cur_gub.jump_chance = 10
				cur_gub.jump_height /= 2.0
			elif gub_data[0] == "fidy50":
				cur_gub.is_invincible = true
			elif gub_data[0] == "noxhy":
				cur_gub.walk_spd = 2.0
				cur_gub.jump_chance = 10
				cur_gub.jump_speed = 6.66
				cur_gub.jump_height *= 6.66
				cur_gub.walk_pos_wait_min /= 6.66
				cur_gub.walk_pos_wait_max /= 6.66
			elif gub_data[0] == "wizardmantis":
				cur_gub.jump_height *= 5.0
			
			cur_gub.position = Vector2(2 * 16, 3.5 * 16)
			if gub_data.size() > 2:
				cur_gub.spr.offset.x = 3
			create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).tween_property(cur_gub, "position:y", 2.5 * 16, 1.0)
		2:
			var gub_data = awesome_credits.pop_front()
			if !gub_data:
				return
			
			cur_gub_right = load(CREDIT_GUBBY).instantiate()
			add_child(cur_gub_right)
			cur_gub_right.state = "talking"
			cur_gub_right.set_text(gub_data[0], gub_data[1], false)
			cur_gub_right.set_spr(gub_data[0])
			
			if gub_data[0] == "dasxxy":
				cur_gub_right.jump_chance = 10
				cur_gub_right.jump_height /= 2.0
			elif gub_data[0] == "fidy50":
				cur_gub_right.is_invincible = true
			elif gub_data[0] == "noxhy":
				cur_gub_right.walk_spd = 2.0
				cur_gub_right.jump_chance = 10
				cur_gub_right.jump_speed = 6.66
				cur_gub_right.jump_height *= 6.66
				cur_gub_right.walk_pos_wait_min /= 6.66
				cur_gub_right.walk_pos_wait_max /= 6.66
			elif gub_data[0] == "wizardmantis":
				cur_gub_right.jump_height *= 5.0
			
			if gub_data.size() > 2:
				cur_gub_right.spr.offset.x = -3
			cur_gub_right.position = Vector2(10 * 16, 4.5 * 16)
			create_tween().set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_QUINT).tween_property(cur_gub_right, "position:y", 4 * 16, 1.0)
		6:
			var cur_plat = cur_gub.platform
			cur_gub.remove_child(cur_gub.platform)
			cur_gub.add_sibling(cur_plat)
			cur_gub.state = "jumping"
			flicker_kill_platform(cur_plat)
			
			cur_gub.text.visible = false
			
			var cur_plat_right = cur_gub_right.platform
			cur_gub_right.remove_child(cur_gub_right.platform)
			cur_gub_right.add_sibling(cur_plat_right)
			cur_gub_right.state = "jumping"
			flicker_kill_platform(cur_plat_right)
			
			cur_gub_right.text.visible = false
			
			create_tween().tween_property(cur_gub, "position:y", 6 * 16, 1.0)
			create_tween().tween_property(cur_gub_right, "position:y", 6 * 16, 1.0)
			
			if awesome_credits.size() > 0:
				gubby_spawner_state = -3
			
			await get_tree().create_timer(1.0, false).timeout
			if cur_gub: cur_gub.state = "walking"
			if cur_gub_right: cur_gub_right.state = "walking"
	
	gubby_spawner_state += 1

var shown_exit:bool = false
func show_exit():
	if shown_exit: return
	shown_exit = true
	collider_right.queue_free()
	credits_mus.stop()
	for gub:CreditGubby in get_tree().get_nodes_in_group("gubby"):
		if gub.is_invincible:
			gub.hide()
	
	if not __silent:
		%SndLinkSecretBad.play()
		await %SndLinkSecretBad.finished
		$songfadein.play("new_animation")
		$flower1.play()

func flicker_kill_platform(plat):
	for i in 10:
		await get_tree().create_timer(1.0 / 30.0, false).timeout
		plat.modulate.a = i % 2
		if i == 10:
			plat.queue_free()


func on_sword_collected(body: Node2D) -> void:
	if body == kris:
		play_sword_collection()

func play_sword_collection():
	kris.can_input = false
	kris.special_anim = true
	
	kris.process_animation(Vector2.DOWN)
	kris.spr.pause()
	retro_sword.position = kris.position
	
	var twn = create_tween()
	twn.tween_property(retro_sword, "position:y", retro_sword.position.y - (16 + 4), 0.5)
	
	await twn.finished
	
	SoundManager.play_sound_once("res://deltamod/deltamod/assets/scenes/credits/resources/sfx/snd_board_secret_normal.wav")
	kris.spr.call_deferred(&"play", "sword")
	
	await get_tree().create_timer(2).timeout
	
	kris.can_input = true
	kris.special_anim = false
	kris.process_animation(Vector2.DOWN)
	obtained_sword = true
	
	
	retro_sword.queue_free()
	
	start_credits()


func start_credits():
	
	credits_mus.play()
	pass
