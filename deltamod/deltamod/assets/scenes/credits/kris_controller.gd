extends CharacterBody2D

@onready var spr: OffsetSprite2D = $AnimatedSprite2D
@onready var sword_collision_rot: Area2D = $SwordCollisionRot
@onready var collision_slash: CollisionShape2D = $SwordCollisionRot/CollisionSlash

var special_anim: bool = false
var can_input:bool = true
var facing:Vector2
var prev_pos:Vector2

const SPEED = 48.0

func _physics_process(delta: float) -> void:
	if can_input and !(spr.animation.begins_with("slash") and spr.is_playing()):
		var direction_x := Input.get_axis("soul_left", "soul_right")
		if direction_x: velocity.x = direction_x * SPEED
		else: velocity.x = move_toward(velocity.x, 0, SPEED)
		
		var direction_y := Input.get_axis("soul_up", "soul_down")
		if direction_y: velocity.y = direction_y * SPEED
		else: velocity.y = move_toward(velocity.y, 0, SPEED)
		
		move_and_slide()
		process_animation(Input.get_vector("soul_left", "soul_right", "soul_up", "soul_down"))
		
		if Input.is_action_just_pressed("menu_accept"):
			print(position.distance_to(Vector2(505, 72)))
			if position.distance_to(Vector2(505, 72)) < 20.0:
				var d:RetroDialogue = get_parent().dialogue
				
				d.show_box()
				can_input = false
				await d.dialogue_finished
				can_input = true
				d.is_post = true
			elif CreditsFlowerScene.obtained_sword:
				process_slash()
	elif not special_anim:
		process_animation(velocity)

func process_slash():
	if not spr.animation.begins_with("walk_"):
		return
	
	var rot:float = 0
	if spr.animation.ends_with("down"): rot = 90.0
	if spr.animation.ends_with("left"): rot = 180.0 
	if spr.animation.ends_with("up"): rot = 270.0
	
	var anim:String = spr.animation.trim_prefix("walk_")
	spr.play("slash_" + anim)
	$sword.play()
	
	sword_collision_rot.rotation_degrees = rot
	await get_tree().process_frame
	await get_tree().process_frame
	await get_tree().process_frame
	get_tree().call_group("gubby", "check_hit", collision_slash)
	if get_parent().top_hud.cur_killed_gubbies == 15:
		get_parent().show_exit()
		CreditsFlowerScene.killed_all_gubbies = true

func process_animation(dir):
	if spr.animation.begins_with("slash_"):
		if spr.is_playing():
			return
		else:
			spr.play('walk_' + spr.animation.split("_")[1])
	elif velocity == Vector2(0.0, 0.0):
		spr.stop()
	
	if not dir:
		spr.pause()
	else:
		if dir.y:
			spr.play("walk_" + ('up' if dir.y < 0 else "down"))
		elif dir.x:
			var anim ="walk_" + ('left' if dir.x < 0 else "right")
			spr.play(anim)
