extends TextureRect

@onready var portrait: Sprite2D = $portrait
@onready var texture_rect: TextureRect = $TextureRect
@onready var healthbar: ProgressBar = $healthbar
@onready var hp: Label = $hp
@onready var hp_max: Label = $hp_max
@onready var timer: Timer = $Timer
@onready var active_timer: Timer = $"Active Timer"

var damage_ratio: float = 1.0

var _was_dead: bool = false

var active: bool = false :
	set(v):
		if _was_dead:
			v = false
		active_timer.start(GameManager.conductor.seconds_per_beat * 4)
		if active == v:
			return
		active = v
		self_modulate.a = 1.0 if active else 0.0


var data: CharUIStructure

var portrait_has_hurt_anim: bool = false

# Called when the node enters the scene tree for the first time.
func _ready() -> void:
	generate_from_struct()

func damage_taken(char, damage: int) -> void:
	if char.group == data.group:
		healthbar.value = char.health
		hp.text = str(char.health)
		if portrait_has_hurt_anim:
			portrait.frame = 1
			timer.start()
		dirty_dirty_visuals()


func health_gained(char, hp_gain: int) -> void:
	if char.group == data.group:
		healthbar.value = char.health
		hp.text = str(char.health)
		dirty_dirty_visuals()
		active = true
	#else:
		#active = false

func char_status_changed(char):
	if char.group == data.group:
		_was_dead = char.health < 1
		if _was_dead:
			active = false

func dirty_dirty_visuals() -> void:
	if healthbar.value < data.max_hp * 0.25:
		if healthbar.value < 1:
			hp.self_modulate = Color.RED
		else:
			hp.self_modulate = Color.YELLOW
	else:
		hp.self_modulate = Color.WHITE

	
func generate_from_struct():
	if not data:
		return
		
	self_modulate = Color(data.highlight_colour.r, data.highlight_colour.g, data.highlight_colour.b, 0.0)
	
	healthbar.max_value = data.max_hp
	healthbar.value = data.max_hp
	
	hp_max.text = str(data.max_hp)
	hp.text = str(data.max_hp)
	
	var box = StyleBoxFlat.new()
	box.bg_color = data.highlight_colour
	healthbar.add_theme_stylebox_override("fill", box)

	if ResourceLoader.exists(data.name_path):
		texture_rect.texture = load(data.name_path)
	
	if ResourceLoader.exists(data.portrait_path):
		portrait.texture = load(data.portrait_path)
		portrait_has_hurt_anim = portrait.texture.get_width() / 33 > 1
		if portrait_has_hurt_anim:
			portrait.hframes = 2


func reset_portrait() -> void:
	portrait.frame = 0


func _on_active_timer_timeout() -> void:
	active = false
