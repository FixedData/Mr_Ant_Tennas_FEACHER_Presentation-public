extends CanvasLayer

const TENNA_PRELOAD = preload("res://deltamod/deltamod/playable_songs/feacher/SNG_feacher.tscn")

@onready var bottom: ColorRect = $bottom
@onready var top: ColorRect = $top

@onready var top_modulate: Control = $top/modulate
@onready var arrows: Array[TextureRect] = [$"top/modulate/arrowL", $"top/modulate/arrowR"]
@onready var chapter_rect: TextureRect = $top/modulate/HBoxContainer2/chapter
@onready var song_name: Label = $top/modulate/HBoxContainer2/song_name

@onready var rank: Label = $top/modulate/HBoxContainer2/HBoxContainer/rank
@onready var star: TextureRect = $top/modulate/HBoxContainer2/HBoxContainer/star

@onready var options: HBoxContainer = $bottom/options
@onready var tenna_selection: HBoxContainer = $bottom/tenna_selection

@onready var canvas: Node2D = $canvas
@onready var scroll: Control = $canvas/scroll

@onready var soul: AnimatedSprite2D = %soul
@onready var soul_trail: Node2D = $soul_trail
@onready var menu_theme: AudioStreamPlayer = $MenuTheme

# NODE NAME -> DATA
var song_keys: Dictionary[String, Dictionary] = {
	"tenna": 
		{
			"name": "TENNAS FEACHER PRESENTATION",
			"chapter": "CHAPTER 3",
			"icon": "res://deltamod/deltamod/assets/scenes/start/resources/ui/tenna.png",
			"meta": "res://deltamod/deltamod/playable_songs/feacher/META_feacher.res"
		},
	"knight": 
		{
			"name": "GASH",
			"chapter": "CHAPTER 3",
			"icon": "res://deltamod/deltamod/assets/scenes/start/resources/ui/knight.png",
			"meta": "res://deltamod/deltamod/playable_songs/gash/META_gash.tres"
		},
	"berdly":
		{
			"name": "BERDLY SERENADE SPECTACULAR",
			"chapter": "CHAPTER 2",
			"icon": "res://deltamod/deltamod/assets/scenes/start/resources/ui/berdly.png",
			"meta": "res://deltamod/deltamod/playable_songs/serenade-spectacular/META_serenade-spectacular.tres"
		},
	"weirdly":
		{
			"name": "SERENADE",
			"chapter": "CHAPTER 2",
			"icon": "res://deltamod/deltamod/assets/scenes/start/resources/weirdly/icon.png",
			"meta": "res://deltamod/deltamod/playable_songs/serenade/META_serenade.tres"
		},
	"lake":
		{
			"name": "A SONG FROM THE LAKE",
			"chapter": "CHAPTER 5",
			"icon": "res://deltamod/deltamod/assets/scenes/start/resources/ui/rose.png",
			"meta": "res://deltamod/deltamod/playable_songs/a-song-from-the-lake/META_a-song-from-the-lake.tres"
		},
}

var cur_sel: int = 1
static var cur_song: int = 0

var changing_song: bool = true
var can_interact: bool = true
var picking_story:bool : 
	set(v):
		picking_story = v
		tenna_selection.visible = v
		options.visible = not v
		if v:
			update_tenna_story_selection()
var is_story_mode: bool = true

var elapsed: float = 0
var soul_twn: Tween = null

#
var scroll_twn: Tween = null

func _ready() -> void:
	get_window().content_scale_size = Vector2(640, 480)
	GameManager.song_scene = ''
	
	if not DeltaruneSave.get_flag("unlocked_weirdly", false):
		song_keys.erase("weirdly")
		song_keys.erase("lake")
	
	change_sel()
	change_song()
	change_selected_bar(changing_song)
	
	if scroll_twn:
		scroll_twn.kill()
	
	canvas.position.x = int(-640 * cur_song)
	
	call_deferred("move_soul", true)
	
	if DeltaruneSave.unlocked_berdly and not DeltaruneSave.beat_berdly:
		change_to_pre_berdly()

	
	menu_theme.play()

func change_to_pre_berdly():
	menu_theme.stream = load("res://deltamod/deltamod/assets/scenes/start/resources/berdly/andIamhereTOO!!!.ogg")
	$canvas/scroll/berdly/transition.assigned_animation = 'transition'  
	#$canvas/scroll/berdly/transition.pause()
	
	$canvas/scroll/berdly/transition.seek(1.533, true)
	$canvas/scroll/berdly/transition.active = false
	for i in [$canvas/scroll/berdly/kris, $canvas/scroll/berdly/berdly, $canvas/scroll/berdly/noelle]: i.visible = false

func _process(delta: float) -> void:
	if can_interact:
		var axis = Global.get_input_axis_just_pressed(&"menu_left", &"menu_right")
		if axis:
			if picking_story:
				SoundManager.scroll.play()
				is_story_mode = not is_story_mode
				update_tenna_story_selection()
			elif changing_song:
				change_song(axis)
			else:
				change_sel(axis)
		elif not axis:
			axis = Global.get_input_axis_just_pressed(&"menu_up", &"menu_down")
			if axis and not picking_story:
				change_selected_bar()
		
		if Input.is_action_just_pressed(&"menu_accept"):
			confirm()
		
		if Input.is_action_just_pressed(&"menu_cancel") and picking_story:
			picking_story = false
			SoundManager.cancel.play()
			move_soul()
		
	
	if changing_song:
		var arrow_axis = Input.get_axis(&"menu_left", &"menu_right")
		
		for arrow in arrows:
			arrow.modulate = Color.WHITE
		
		if arrow_axis:
			arrows[mini(arrow_axis + 1, arrows.size() - 1)].modulate = Color.YELLOW
		
	if OS.is_debug_build() and Input.is_action_just_pressed("chart_editor"):
		DeltaruneSave.unlock_all_flags()
	

func change_song(diff: int = 0) -> void:
	if diff:
		SoundManager.scroll.play()
	
	cur_song = wrapi(cur_song + diff, 0, song_keys.size())
	
	if scroll_twn:
		scroll_twn.kill()
	
	scroll_twn = create_tween()
	scroll_twn.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(canvas, "position:x", int(-640 * cur_song), 0.2)
	
	var cur = scroll.get_child(cur_song)
	
	song_name.text = song_keys[cur.name].name
	chapter_rect.texture = load(song_keys[cur.name].icon)
	
	var grade = SaveManager.get_grade(load(song_keys[cur.name].meta), 'hard')
	
	var star_complete_tex = load("res://deltamod/deltamod/assets/scenes/start/resources/ui/star_fc.png")
	var star_tex = load("res://deltamod/deltamod/assets/scenes/start/resources/ui/star.png")
	star.texture = star_complete_tex if grade > -1 else star_tex
	
	rank.text = 'RANK: ' + DeltaUtils.get_rank_from_grade(grade)
	
	move_soul()

func change_sel(diff: int = 0) -> void:
	if diff:
		SoundManager.scroll.play()
	
	options.get_child(cur_sel).modulate = Color.WHITE
	
	cur_sel = wrapi(cur_sel + diff, 0, options.get_child_count())
	
	options.get_child(cur_sel).modulate = Color.YELLOW
	
	move_soul()

func confirm():
	if not scroll.get_child(cur_song).has_meta(&"skip_sfx"):
		SoundManager.play_sound_once("uid://cwahpk2ywmpae")
	can_interact = false
	
	var txt = options.get_child(cur_sel).text
	
	if changing_song:
		txt = "PLAY"
		
	
	match (txt):
		"CREDITS":
			if scroll.get_child(cur_song).name == 'lake':
				Global.change_scene_to("uid://c6skjfddgvggl")
			else:
				Global.change_scene_to("uid://d0bnmb67s4ooy")
		"PLAY":
			DeltaUtils.is_story_mode = false
			if scroll.get_child(cur_song).name == 'tenna':
				if not picking_story:
					can_interact = true
					pressed_tenna()
					return
				else:
					start_tenna_song()
				return
			
			var is_first_bird: bool = !DeltaruneSave.beat_berdly and scroll.get_child(cur_song).name == 'berdly'
			
			hide_ui(scroll.get_child(cur_song).name == 'lake')
			
			create_tween().tween_property($MenuTheme, "volume_db", -80, 2)
			
			var song = load(song_keys[scroll.get_child(cur_song).name].meta)
			var scene = song.scene
			if not song.difficulties['hard'].scene.is_empty():
				scene = song.difficulties["hard"].scene
			
			var node = scroll.get_child(cur_song)
			if node and node.get_node_or_null("transition") and not is_first_bird:
				node.get_node("transition").play("transition")
				if node.get_node_or_null("Intro"):
					node.get_node("Intro").play()
				
				await node.get_node("transition").animation_finished
			
			await hide_bars().finished
			
			GameManager.load_song(song, "hard")
			Global.change_scene_to(scene)
		"CONFIG":
			soul.visible = false
			soul_trail.visible = false
			var menu: Control = load(Constants.OPTIONS_MENU_SCENE).instantiate()
			menu.position.x = (640 - menu.size.x) / 2.0
			menu.position.y = (480 - menu.size.y) / 2.0
			menu.z_index = 200
			menu.parent_soul = soul
			add_child(menu)
			menu.exit.connect(func():
				can_interact = true
				soul.visible = true
				soul_trail.visible = true
			)
			

func change_selected_bar(override: int = 0):
	if override:
		changing_song = bool(override)
	else:
		changing_song = not changing_song
		SoundManager.scroll.play()
	
	options.modulate = Color.WHITE if not changing_song else Color.DIM_GRAY
	
	top_modulate.modulate = Color.WHITE if changing_song else Color.DIM_GRAY
	
	options.get_child(cur_sel).modulate = Color.WHITE if changing_song else Color.YELLOW
	
	song_name.modulate = Color.WHITE if not changing_song else Color.YELLOW
	
	move_soul()


func move_soul(instant: bool = false):

	var new_p = song_name.global_position
	var visual_text_size = song_name.label_settings.font.get_string_size(
		song_name.text,song_name.horizontal_alignment,
		 -1,
		song_name.label_settings.font_size
	)
	new_p.x += (song_name.size.x - visual_text_size.x) - soul.sprite_frames.get_frame_texture("default", 0).get_size().x * 2
	new_p.y += (song_name.size.y - visual_text_size.y) + soul.sprite_frames.get_frame_texture("default", 0).get_size().y * 1.25 #1.25 just looked better
	
	
	if soul_twn:
		soul_twn.kill()
	
	if not changing_song:
		var opt = options.get_child(cur_sel)
		if picking_story:
			opt = tenna_selection.get_child(!is_story_mode)
		new_p = opt.global_position + Vector2(-soul.sprite_frames.get_frame_texture("default", 0).get_size().x * 2, opt.size.y * 0.5) 
	
	if instant:
		soul.position = new_p
	else:
		soul_twn = create_tween()
		soul_twn.set_trans(Tween.TRANS_CUBIC).set_ease(Tween.EASE_OUT).tween_property(soul, "position", new_p, 0.2)

func hide_ui(instant: bool = false):
	if instant:
		top_modulate.modulate.a = 0.0
		options.modulate.a = 0.0
		soul.modulate.a = 0.0
		soul_trail.modulate.a = 0.0
		top.modulate.a = 0.0
		bottom.modulate.a = 0.0
	else:
		var twn = create_tween().set_parallel()
		twn.tween_property(top_modulate, "modulate:a", 0.0, 0.4)
		twn.tween_property(options, "modulate:a", 0.0, 0.4)
		twn.tween_property(soul, "modulate:a", 0.0, 0.4)
		twn.tween_property(soul_trail, "modulate:a", 0.0, 0.4)

func hide_bars() -> Tween:
	var twn = create_tween().set_parallel().set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_SINE)
	
	twn.tween_property(top, "position:y", -(top.size.y + 2), 0.5)
	twn.tween_property(bottom, "position:y", 422 + 58 + 2, 0.5)
	return twn
	

func pressed_tenna():
	picking_story = true
	if changing_song:
		change_selected_bar()

func update_tenna_story_selection():
	
	tenna_selection.get_child(0).modulate = Color.YELLOW if is_story_mode else Color.WHITE
	tenna_selection.get_child(1).modulate = Color.YELLOW if not is_story_mode else Color.WHITE
	
	call_deferred("move_soul")

var tenna_scene: Node2D = null
func start_tenna_song() -> void:
	can_interact = false
	create_tween().tween_property($MenuTheme, "volume_db", -80, 2)
	
	DeltaUtils.is_story_mode = is_story_mode
	
	
	var song = load(song_keys[scroll.get_child(cur_song).name].meta)
	var scene = song.scene
	if not song.difficulties['hard'].scene.is_empty():
		scene = song.difficulties["hard"].scene
		
	
	var anim: AnimationPlayer = scroll.get_child(cur_song).get_node(^"transition")
	
	var clip_left_track = anim.get_animation(&"transition").find_track(^"clip_left:position",Animation.TYPE_VALUE)
	var clip_right_track = anim.get_animation(&"transition").find_track(^"clip_right:position",Animation.TYPE_VALUE)
	var method_track = anim.get_animation(&"transition").find_track(^".",Animation.TYPE_METHOD)
	
	
	if is_story_mode:
		anim.get_animation(&"transition").track_set_enabled(clip_left_track, false)
		anim.get_animation(&"transition").track_set_enabled(clip_right_track, false)
		anim.get_animation(&"transition").track_set_enabled(method_track, false)
		anim.play("transition")
		await anim.animation_finished
		GameManager.load_song(song, "hard")
		Global.change_scene_to(scene)
	else:
		anim.play("transition")
		GameManager.load_song(song, "hard")
		tenna_scene = TENNA_PRELOAD.instantiate()

		

func adjust_scene_for_tenna():
	if is_story_mode:
		return
	

	
	add_child(tenna_scene)
	DeltaUtils.swap_root(tenna_scene)
	
	var song: DeltaSong = get_tree().get_first_node_in_group(&"deltaSong")
	if song:
		song.can_kill = false

	var kris = get_visible_char_in_group(&"player")
	var susie = get_visible_char_in_group(&"susie")
	var ralsei = get_visible_char_in_group(&"ralsei")
	var tenna = get_visible_char_in_group(&"enemy")
	
	kris.visible = false
	susie.visible = false
	ralsei.visible = false
	tenna.visible = false
	
	
	hide_ui()
	hide_bars()
	
	var get_real_position = func(char: Character):
		return char.animation_player.get_global_transform().get_origin() - Vector2(0.0, 30.0)
	
	var kris_pos = get_real_position.call(kris)
	var susie_pos = get_real_position.call(susie)
	var ralsei_pos = get_real_position.call(ralsei)
	
	
	var tenna_scroll: Control = scroll.get_child(cur_song)
	
	tenna_scroll.get_node(^"kris_afterimage").visible = true
	tenna_scroll.get_node(^"susie_afterimage").visible = true
	tenna_scroll.get_node(^"ralsei_afterimage").visible = true
	
	var twn = create_tween().set_parallel()
	
	twn.tween_property(tenna_scroll.get_node(^"kris"), "position", kris_pos, 0.4)
	twn.tween_property(tenna_scroll.get_node(^"susie"), "position", susie_pos, 0.4)
	twn.tween_property(tenna_scroll.get_node(^"ralsei"), "position", ralsei_pos, 0.4)
	twn.tween_property(tenna_scroll.get_node(^"tenna_spr"), "position", get_real_position.call(tenna) - (tenna_scroll.get_node(^"tenna_spr").offset * 2.0), 0.4)
	
	
	$Timer.start(0.4)
	await $Timer.timeout
	

	
	tenna_scroll.get_node(^"kris").visible = false
	tenna_scroll.get_node(^"susie").visible = false
	tenna_scroll.get_node(^"ralsei").visible = false
	tenna_scroll.get_node(^"tenna_spr").visible = false
	tenna_scroll.get_node(^"Crowd").visible = false
	
	tenna_scroll.get_node(^"kris_afterimage").active = false
	tenna_scroll.get_node(^"susie_afterimage").active = false
	tenna_scroll.get_node(^"ralsei_afterimage").active = false
	
	if is_instance_valid(kris):
		kris.visible = true
	if is_instance_valid(susie):
		susie.visible = true
	if is_instance_valid(ralsei):
		ralsei.visible = true
	if is_instance_valid(tenna):
		tenna.visible = true
	
	$Timer.start(0.3)
	await $Timer.timeout
	
	if song:
		song.can_kill = true
	
	tenna_scroll.get_node(^"momy im jefy").visible = false

func tenna_finished():
	if not is_story_mode:
		queue_free()

func get_visible_char_in_group(grp: StringName) -> Node:
	var nodes = get_tree().get_nodes_in_group(grp)
	
	for node in nodes:
		if node.call(&"is_visible_in_tree") == true:
			return node
	return null
