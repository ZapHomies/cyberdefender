extends Node2D
class_name MatrixRain

@export var column_count: int = 60
@export var char_size: int = 16
@export var fall_speed_min: float = 80.0
@export var fall_speed_max: float = 200.0
@export var trail_length_min: int = 6
@export var trail_length_max: int = 20
@export var primary_color: Color = Color(0.0, 1.0, 0.55, 1.0)  # Matrix green
@export var enabled: bool = true

class RainColumn:
	var x: float = 0.0
	var y: float = 0.0
	var speed: float = 100.0
	var trail_length: int = 12
	var chars: Array[String] = []
	var active: bool = true

	func randomize_chars(length: int) -> void:
		chars.clear()
		var pool := "01アイウエオカキクケコサシスセソタチツテトナニヌネノ01010101ABCDEF"
		for i in length:
			chars.append(pool[randi() % pool.length()])

var _columns: Array[RainColumn] = []
var _screen_width: float = 1920.0
var _screen_height: float = 1080.0
var _font: Font = null
var _char_update_timer: float = 0.0
var _char_update_interval: float = 0.12

func _ready() -> void:
	_screen_width = get_viewport_rect().size.x
	_screen_height = get_viewport_rect().size.y

	if has_node("/root/CyberTheme"):
		_font = CyberTheme.get_font_mono()

	if _font == null:
		var sys := SystemFont.new()
		sys.font_names = PackedStringArray(["Courier New", "Consolas", "monospace"])
		_font = sys

	_initialize_columns()

func _process(delta: float) -> void:
	if not enabled:
		return

	_char_update_timer += delta
	var refresh_chars := _char_update_timer >= _char_update_interval
	if refresh_chars:
		_char_update_timer = 0.0

	for col in _columns:
		col.y += col.speed * delta

		if col.y - col.trail_length * char_size > _screen_height:
			col.y = -col.trail_length * char_size * randf_range(0.5, 2.0)
			col.speed = randf_range(fall_speed_min, fall_speed_max)
			col.randomize_chars(col.trail_length)

		if refresh_chars and col.chars.size() > 0:
			var num_change := randi_range(1, 3)
			for _i in num_change:
				var idx := randi() % col.chars.size()
				var pool := "01アイウエオABCDEF01010110"
				col.chars[idx] = pool[randi() % pool.length()]

	queue_redraw()

func _draw() -> void:
	if _font == null or not enabled:
		return

	for col in _columns:
		var trail := col.trail_length
		for i in trail:
			var char_y := col.y - i * char_size
			if char_y < -char_size or char_y > _screen_height + char_size:
				continue

			var alpha: float
			var color: Color

			if i == 0:
				color = Color(0.85, 1.0, 0.9, 0.95)
			else:
				var fade := 1.0 - float(i) / float(trail)
				fade = pow(fade, 1.8)   # Eksponensial fade
				color = Color(primary_color.r, primary_color.g, primary_color.b, fade * 0.85)

			var char_str := col.chars[i] if i < col.chars.size() else "0"
			draw_string(_font, Vector2(col.x, char_y),
				char_str, HORIZONTAL_ALIGNMENT_LEFT, -1, char_size, color)

func _initialize_columns() -> void:
	_columns.clear()
	var spacing := _screen_width / column_count

	for i in column_count:
		var col := RainColumn.new()
		col.x = i * spacing + randf_range(0, spacing * 0.5)
		col.y = randf_range(-_screen_height, 0)
		col.speed = randf_range(fall_speed_min, fall_speed_max)
		col.trail_length = randi_range(trail_length_min, trail_length_max)
		col.randomize_chars(col.trail_length)
		_columns.append(col)
