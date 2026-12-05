extends CanvasLayer

@onready var buttons: HBoxContainer = $buttons

@onready var label: Label = $Label

@export var music: String = "res://deltamod/deltamod/assets/music/tenna_game_over.ogg"

var messages: Array[CharSpeech] = [
	CharSpeech.new("res://deltamod/deltamod/assets/sounds/snd_txtral.wav", ["This is not\nyour fate...! ", "Please,\ndon't give up!"]),
	CharSpeech.new("res://deltamod/deltamod/assets/sounds/snd_txtsus.wav", ["Come on,\nthat all you got!?", "Kris,\nget up...!"])
]

var message: CharSpeech

var can_interact: bool = false

var will_continue: bool = false

func enable_berdly():
	pass

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	$music.stream = load(music)
	do_anim()
	
	message = messages.pick_random()
	
	for node in get_tree().get_nodes_in_group(&"player"):
		if node.is_visible_in_tree():
			var pos = node.get_global_transform_with_canvas().get_origin()
			$soul.position = pos
			break



# Called every frame. 'delta' is the elapsed time since the previous frame.
func _process(delta: float) -> void:
	
	if can_interact:
		var axis = Global.get_input_axis_just_pressed(&"menu_left", &"menu_right")
		
		if axis:
			if Input.is_action_just_pressed("menu_right"):
				will_continue = false
			else:
				will_continue = true
			
			SoundManager.scroll.play()
			var new_pos: float
			
			if will_continue:
				buttons.get_child(0).modulate = Color.YELLOW
				buttons.get_child(1).modulate = Color.WHITE
				
				new_pos = buttons.get_child(0).position.x + (buttons.get_child(0).size.x / 2.0)
			else:
				buttons.get_child(1).modulate = Color.YELLOW
				buttons.get_child(0).modulate = Color.WHITE
				new_pos = buttons.get_child(1).position.x + (buttons.get_child(1).size.x / 2.0)
			
			create_tween().set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property($"ugly soul", "position:x", new_pos, 0.2)
		
		if Input.is_action_just_pressed(&"menu_accept"):
			can_interact = false
			var twn = create_tween().set_parallel()
			twn.tween_property($buttons, "modulate:a", 0.0, 0.5)
			twn.tween_property($"ugly soul", "modulate:a", 0.0, 0.5)
			
			if not will_continue:
				$buttons.visible = false
				$"ugly soul".visible = false
				$Gameover.visible = false
				$music.stop()
				twn.tween_property($"give up text", "visible_ratio", 1.0, 4.0).set_delay(0.3)
				
				twn.finished.connect(return_to_menu)
				
			else:
				 
				twn.tween_property($"white", "color:a", 1.0, 1.0)
				await get_tree().create_timer(1.6).timeout
				return_to_song()
			
			

func return_to_song():
	#$Timer.start()
	#await $Timer.timeout
	get_tree().paused = false
	get_tree().reload_current_scene()

func return_to_menu():
	$Timer.start()
	await $Timer.timeout
	get_tree().quit()

func do_anim(): # duct tape
	$soul.animation = &"default"
	
	await get_tree().create_timer(1).timeout
	#crack
	
	$sfx_break1.play()
	$soul.animation = &"broken"
	
	await get_tree().create_timer(1.1).timeout
	#blwoup
	
	$sfx_break2.play()
	$soul.self_modulate.a = 0.0
	$"soul/Soul Chunks".visible = true
	
	await get_tree().create_timer(2).timeout
	#fade in
	
	await create_tween().tween_property($Gameover, "modulate:a", 1.0, 1.0).finished
	
	$music.play()
	
	var count = 0
	if message:
		while (count < message.messages.size()):
		
			label.text = message.messages[count]
			await create_tween().tween_method(update_char,0.0, 1.0, 2.0).finished
			await get_tree().create_timer(2.0).timeout
			count += 1
			if count >= message.messages.size():
				label.visible = false
				can_interact = true
				
				var twn = create_tween().set_parallel()
				twn.tween_property($buttons, "modulate:a", 1.0, 0.5)
				twn.tween_property($"ugly soul", "modulate:a", 1.0, 0.5)
	else:
		label.visible = false
		can_interact = true
		
		var twn = create_tween().set_parallel()
		twn.tween_property($buttons, "modulate:a", 1.0, 0.5)
		twn.tween_property($"ugly soul", "modulate:a", 1.0, 0.5)

var last_visible_char:int = -1
var excluded_chars:Array[String] = ["."," ","!", ","]
func update_char(v: float):
		label.visible_ratio = v
		if not excluded_chars.has(label.text[label.visible_characters]) and last_visible_char != label.visible_characters:
			SoundManager.play_sound_once(message.voice)
			last_visible_char = label.visible_characters

class CharSpeech extends Resource:
	var voice: String = ''
	var messages: Array[String] = []
	
	func _init(_voice: String, _messages: Array[String]) -> void:
		self.voice = _voice
		self.messages = _messages
	
