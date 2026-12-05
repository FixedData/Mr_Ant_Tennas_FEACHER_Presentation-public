class_name CreditGubby extends Node2D

@onready var spr: AnimatedSprite2D = $AnimatedSprite2D
@onready var area_2d: Area2D = $Area2D
@onready var collision: CollisionShape2D = $Area2D/CollisionShape2D

@onready var platform: Sprite2D = $Platform
@onready var text: RichTextLabel = $Text

var state:String = "spawned in bro"

var can_walk:bool = false
var walk_pos_x:float = randi_range(2, 10) * 16
var walk_pos_wait:float = 0.0
var walk_pos_wait_min:float = 2.0
var walk_pos_wait_max:float = 8.0
var walk_spd:float = 1.0

var is_jumping:bool = false
var jump_chance:int = 100
var jump_height:float = 20
var jump_speed:float = 1.0
var jump_cooldown: float = 0.0

var is_invincible:bool = false

func _ready() -> void:
	pass # Replace with function body.

func _process(delta: float) -> void:
	if !spr:
		return
	
	if state == "talking":
		spr.play("talk")
	elif state == "jumping":
		spr.play("jump")
	elif state == "walking":
		if !is_jumping:
			if jump_cooldown <= 0.0:
				is_jumping = randi_range(1, jump_chance) == 1
				jump_cooldown = 0.5
			else:
				jump_cooldown -= delta
			
			if is_jumping:
				state = "jumping"
				var twn = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
				twn.tween_property(self, "position:y", position.y - jump_height, jump_height / 30.0 / jump_speed)
				twn.set_ease(Tween.EASE_IN)
				twn.tween_property(self, "position:y", position.y, jump_height / 30.0 / jump_speed)
				await twn.finished
				state = "walking"
				spr.animation = "walk"
				spr.pause()
				is_jumping = false
		
		walk_pos_wait -= delta
		if walk_pos_wait < 0.0 or walk_pos_wait == NAN:
			spr.play("walk", walk_spd)
			self.position.x = move_toward(self.position.x, walk_pos_x, 30.0 * delta * walk_spd)
			if self.position.x < walk_pos_x:
				spr.flip_h = true
			elif self.position.x > walk_pos_x:
				spr.flip_h = false
			else:
				if walk_pos_wait != NAN:
					walk_pos_wait = randf_range(walk_pos_wait_min, walk_pos_wait_max)
					walk_pos_x = randi_range(2, 10) * 16
					spr.stop()

func set_text(new_name:String, new_text:String, is_left_gubby:bool = true):
	text.text = new_name.to_upper() + "[br]" + new_text.to_upper()
	
	if is_left_gubby:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
		text.position.x += 16
	else:
		text.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		text.position.x -= 16
		text.position.x -= text.size.x

func set_spr(new_name:String):
	var path:String = 'res://deltamod/deltamod/assets/scenes/credits/resources/gubbys/%s.png' % [new_name]
	var frames = SpriteFrames.new()

	var anim_data = {"idle": [0], "walk": [2, 3, 4, 5], "talk": [1, 0], "jump": [6]}
	for anim_name in anim_data.keys():
		frames.add_animation(anim_name)
		for anim_frame in anim_data[anim_name]:
			var atlas = AtlasTexture.new()
			atlas.atlas = load(path)
			atlas.region = Rect2(39 * anim_frame, 0, 39, 35)
			atlas.filter_clip = true
			frames.add_frame(anim_name, atlas)
	
	frames.remove_animation("default")
	spr.sprite_frames = frames

func make_death_effect():
	SoundManager.play_sound_once("res://deltamod/deltamod/assets/scenes/credits/resources/sfx/snd_board_kill_ominous.wav")
	var new_node:AnimatedSprite2D = AnimatedSprite2D.new()
	new_node.global_position = self.global_position - Vector2(0, 8.0)
	new_node.sprite_frames = load("res://deltamod/deltamod/assets/scenes/credits/resources/death.tres")
	new_node.play("default")
	new_node.animation_finished.connect(func():
		new_node.queue_free()
	)
	self.get_parent().add_child(new_node)

func check_hit(coll:CollisionShape2D):
	if is_invincible:
		return false
	
	if collision.shape.collide(collision.global_transform, coll.shape, coll.global_transform):
		self.get_parent().top_hud.cur_killed_gubbies += 1
		make_death_effect()
		queue_free()
