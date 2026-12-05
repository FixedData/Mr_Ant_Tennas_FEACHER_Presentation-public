class_name RetroDialogue extends Node2D

@onready var bg: ColorRect = $Background
@onready var text: Label = $Background/Label
@onready var next_arrow: Sprite2D = $Background/NextArrow

@onready var sfx_text: AudioStreamPlayer = $TextMain
@onready var sfx_end: AudioStreamPlayer = $TextMainEnd

signal dialogue_finished

var dialogues:Array = get_dialogue()
var cur_dialogue_idx:int = 0

var text_elapsed:float = 0.0
var next_arrow_elapsed:float = 0.0

var is_hidden:bool = true

var interact_count: int = 0

func _ready() -> void:
	hide_box(true)

func _process(delta: float) -> void:
	if Input.is_action_just_pressed("menu_accept") and !is_hidden:
		if text.visible_characters == -1:
			next()
		else:
			text.visible_characters = -1
			show_next_arrow()
	
	if text.visible_characters != -1:
		text_elapsed += delta
		if text_elapsed >= 1.0 / 30.0:
			text_elapsed = 0.0
			sfx_text.play()
			# play tick sound
			text.visible_characters += 1
			if text.visible_characters == text.get_total_character_count():
				text.visible_characters = -1
				show_next_arrow()
	else:
		text_elapsed = 0.0
	
	if next_arrow.visible:
		next_arrow_elapsed += delta
		next_arrow.modulate.a = 1.0 if next_arrow_elapsed < 0.75 else 0.0
		if next_arrow_elapsed >= 1.0:
			next_arrow_elapsed = 0.0
	else:
		next_arrow_elapsed = 0.0

func next():
	if cur_dialogue_idx >= dialogues.size() - 1:
		hide_box()
	else:
		cur_dialogue_idx += 1
		sfx_text.play()
		text.text = dialogues[cur_dialogue_idx]
		text.visible_characters = 0
		next_arrow.visible = false

func show_next_arrow():
	sfx_end.play()
	next_arrow.visible = true

func show_box():
	dialogues = get_dialogue()
	
	text.visible = false
	next_arrow.visible = false
	
	bg.size.y = 0
	create_tween().tween_property(bg, "size:y", 80.0, 1.0 / 60.0 * 12.0)
	await get_tree().create_timer(1.0 / 60.0 * 13.0).timeout
	
	text.visible = true
	next_arrow.visible = false
	
	cur_dialogue_idx = 0
	text.text = dialogues[cur_dialogue_idx]
	text.visible_characters = 0
	is_hidden = false

func hide_box(instant:bool = false):
	is_hidden = true
	text.visible = false
	next_arrow.visible = false
	
	if instant:
		bg.size.y = 0
	else:
		bg.size.y = 80
		create_tween().tween_property(bg, "size:y", 0, 1.0 / 60.0 * 12.0)
		await get_tree().create_timer(1.0 / 60.0 * 13.0).timeout
	
	emit_signal("dialogue_finished")

var is_post:bool = false
func get_dialogue():
	
	var planned_dialogue: Array = get_dialogue_base()
	
	# if beat berdly:
	if DeltaruneSave.beat_berdly:
		planned_dialogue = get_dialogue_berdly()
	
	# if beat berdly weird (before lake / dying in lake):
	if DeltaruneSave.beat_weirdly:
		planned_dialogue = get_dialogue_weirdly()
	
	# if beat lake
	if DeltaruneSave.beat_lake:
		planned_dialogue = get_dialogue_lake()
	interact_count += 1
	
	return planned_dialogue


func get_dialogue_base() -> Array:
	var ret: Array
	match interact_count:
		0:
			ret = [
				"hello? is anyone \nthere?",
				"Where are you? I \ncan't see anything \nin here.",
				"What? Am I lost? \nAre you lost? \nWhere are we?",
				"... the end? no... \nNO, that can't be \nright.",
				"this can't be the end.",
				"because, i know...",
				"there is something \nwaiting for you \nback home."
			]
		_:
			ret = ["you tried to speak to \nthe hole, but nothing \ncame out."]
	return ret

static var created_file: bool = false
func get_dialogue_berdly() -> Array:
	var ret: Array
	
	if not DeltaruneSave.get_flag("played_berdly_twice", false) and interact_count > 2:
		interact_count = 0
	elif DeltaruneSave.get_flag("played_berdly_twice", false) == true:
		if interact_count == 2:
			interact_count += 1
		interact_count = wrapi(interact_count, 0, 4)
		if not created_file:
			created_file = true
			#DeltaUtils.save_file_to_desktop()
		
		
		
	
	match interact_count:
		0:
			ret = [
				"You peered into the \nhole, and saw a \nblinding red light.",
				"Who's there?",
				"...Huh? Is this the \nend?",
				"No... There has to be \nsomething more.",
				"What? Don't chicken \nout now! This is \nwhat you wanted!",
				"...",
				"'Kris', was it?",
				"You seem so, weird.",
				"You come across as so, \nso stingy.",
				"Always the leader,",
				"Always worrying about \nyourself,",
				"Always having to do \neverything yourself.",
				"You're missing out on \neverything!",
				"At this rate, you'll \ndig your own grave.",
				"living this \nselfish life, \nhaha!!",
				"...",
				"So, Kris, just sit \nthis one out.",
				"Because their pain \nbelongs to you."
			]
		1:
			ret = [
				"Kris, you know there's \nmore to this, \ndon't you?",
				"...",
				"It's obvious with you.",
				"Always missing their \n'precious' little \nrelationships.",
				"Always blue when they \nrealize they're \nrunning out of time.",
				"Always flying too close \nto the sun.",
				"It's disappointing, \nreally.",
				"Realizing that, from \nthe beginning, it's \nnever been about you.",
				"That there's someone \nmore important than \nyou.",
				"It hurts to see them \nwin.",
				"It hurts more to never \nsee them come back.",
				"It hurts the worst when \nyou do nothing \nand move on.",
				"Take note of that, \nKris. Keep it, \nthrow it out.",
				"Who cares, you'll \nmiss it anyways!",
				"At the end of the day \nKris,",
				"you aren't that \nimportant, Kris! Haha!"
			]
		2:
			ret = [
				"What? You want me to \nrepeat myself?",
				"You aren't taking me \nliterally, Kris.",
				"This time listen \ncarefully, Kris."
			]
		3:
			
			ret = [
				"Kris. Kris. Kris.",
				"There's so much I can't \ntell you.",
				"So much you don't know.",
				"But, something \nhappened the \nother day.",
				"A little birdie spoke \nto me.",
				"That birdie told me \nthat you were too \nscared.",
				"That little birdie told \nme you missed \nout on everything.",
				"That little birdie told \nme you'll stand there",
				"and take the worst \npain that you deserve.",
				"That little birdie \nwaited until it \nwas all over.",
				"That little birdie \nfelt nothing \nbut the cold."
			]
		_:
			ret = [
				"Listen to me \nseriously this \ntime."
			]
	return ret

func get_dialogue_weirdly() -> Array:
	var ret: Array
	match interact_count:
		0:
			ret = [
				"You stared deeply into \nthe hole.",
				"You saw roots strewn \nabout, beating to \na steady pulse.",
				"Kris, be a dear and \nnever come back.",
				"You aren't welcome \nhere,",
				"You never will be."
			]
		_:
			ret = ["but, you couldn't \nmuster up a word."]
	return ret

func get_dialogue_lake() -> Array:
	var ret: Array
	match interact_count:
		0:
			ret = [
				"there's a beautiful \nrose here.",
				"it's roots are so \ndeeply imbued inside \nthe hole,",
				"you couldn't see it's \nbeginning nor it's \nend.",
				"It now stands proudly \noutside the hole,",
				"with no voice, no \neyes, and no ears.",
				"You opened your mouth \nto speak...",
				"instead, that part of \nyou couldn't help \nbut smile."
			]
		1:
			ret = ["Your smile started to \nstrain."]
		_:
			ret = ["The smile stood."]
	return ret
