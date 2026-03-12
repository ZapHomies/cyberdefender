extends Button
class_name AnimatedButton

@export var hover_scale: float = 1.05
@export var press_scale: float = 0.95
@export var animation_speed: float = 0.1
@export var glow_on_hover: bool = true
@export var button_color: Color = Color(0.0, 0.6, 1.0)

var _original_scale: Vector2 = Vector2.ONE

func _ready() -> void:
	_original_scale = scale
	_setup_style()

	mouse_entered.connect(_on_hover_enter)
	mouse_exited.connect(_on_hover_exit)
	button_down.connect(_on_button_down)
	button_up.connect(_on_button_up)

func _setup_style() -> void:
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(button_color.r, button_color.g, button_color.b, 0.15)
	normal.border_color = Color(button_color.r, button_color.g, button_color.b, 0.5)
	normal.set_border_width_all(2)
	normal.set_corner_radius_all(12)
	normal.content_margin_left = 20
	normal.content_margin_right = 20
	normal.content_margin_top = 12
	normal.content_margin_bottom = 12
	add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate()
	hover.bg_color = Color(button_color.r, button_color.g, button_color.b, 0.3)
	hover.border_color = button_color
	add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate()
	pressed.bg_color = Color(button_color.r, button_color.g, button_color.b, 0.5)
	add_theme_stylebox_override("pressed", pressed)

	var disabled_style := normal.duplicate()
	disabled_style.bg_color = Color(0.2, 0.2, 0.2, 0.3)
	disabled_style.border_color = Color(0.3, 0.3, 0.3, 0.3)
	add_theme_stylebox_override("disabled", disabled_style)

	add_theme_font_size_override("font_size", 16)
	add_theme_color_override("font_color", Color.WHITE)
	add_theme_color_override("font_hover_color", button_color)

func _on_hover_enter() -> void:
	AudioManager.play_sfx("button_hover")
	var tween := create_tween()
	tween.tween_property(self, "scale",
		_original_scale * hover_scale, animation_speed)\
		.set_ease(Tween.EASE_OUT)

func _on_hover_exit() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale",
		_original_scale, animation_speed)\
		.set_ease(Tween.EASE_OUT)

func _on_button_down() -> void:
	AudioManager.play_sfx("button_click")
	var tween := create_tween()
	tween.tween_property(self, "scale",
		_original_scale * press_scale, 0.05)

func _on_button_up() -> void:
	var tween := create_tween()
	tween.tween_property(self, "scale",
		_original_scale * hover_scale, 0.1)
