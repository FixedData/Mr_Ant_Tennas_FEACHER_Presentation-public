extends Label

@export var gradient_colour: Color = Color.BLACK

func _ready() -> void:
	material = ShaderMaterial.new()
	material.shader = load("uid://b3nd23aie6i7f")
	if label_settings:
		label_settings.shadow_color = Color.BLACK
	elif has_theme_color_override("font_shadow_color"):
		add_theme_color_override("font_shadow_color", Color.BLACK)

func _process(delta: float) -> void:
	if material and material is ShaderMaterial:
		material.set_shader_parameter("grad", gradient_colour)
		
		if has_theme_font("font"):
			var size = get_theme_font("font").get_string_size(text,HORIZONTAL_ALIGNMENT_LEFT,-1, get_theme_font_size("font_size"))
			material.set_shader_parameter("label_size", size)
			return
		
		material.set_shader_parameter("label_size", get_minimum_size())
		
		material.set_shader_parameter("line_count", get_visible_line_count())
		material.set_shader_parameter('line_spacing', get_theme_constant("line_spacing"))
		
		var font_size: int = 0
		if label_settings:
			font_size = label_settings.font_size
		elif has_theme_font_size_override("font_size"):
			font_size = get_theme_font_size("font_size")
			
		if font_size:
			material.set_shader_parameter("line_size", font_size)
			
