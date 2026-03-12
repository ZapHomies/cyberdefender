extends Control
class_name CyberPanel

@export var title: String = ""
@export var panel_color: Color = CyberTheme.COLOR_BG_PANEL
@export var border_color: Color = CyberTheme.COLOR_BORDER
@export var corner_size: float = 12.0
@export var show_hex_id: bool = true
@export var corner_style: String = "brackets"  # "brackets" atau "diagonal"
@export var animate_scan: bool = true

var _hex_id: String = ""
var _scan_pos: float = 0.0
var _content_margin: float = 16.0

func _ready() -> void:
	_hex_id = "0x%04X" % randi_range(0, 0xFFFF)

func _draw() -> void:
	var rect := Rect2(Vector2.ZERO, size)
	var c    := border_color

	var bg := panel_color
	draw_rect(rect, bg)

	draw_rect(rect, Color(c.r, c.g, c.b, 0.5), false, 1.0)

	draw_rect(Rect2(rect.position + Vector2.ONE, rect.size - Vector2.ONE * 2),
		Color(c.r, c.g, c.b, 0.08), false, 1.0)

	_draw_corners(c)

	if animate_scan:
		var scan_y: float = _scan_pos * size.y
		var scan_alpha: float = sin(_scan_pos * PI) * 0.12
		draw_line(
			Vector2(0, scan_y),
			Vector2(size.x, scan_y),
			Color(c.r, c.g, c.b, scan_alpha),
			1.5
		)

	if not title.is_empty():
		var bar_rect := Rect2(0, 0, size.x, 28)
		draw_rect(bar_rect, Color(c.r, c.g, c.b, 0.12))
		draw_line(Vector2(0, 28), Vector2(size.x, 28), Color(c.r, c.g, c.b, 0.4), 1.0)

	if show_hex_id:
		var font := CyberTheme.get_font_mono() if has_node("/root/CyberTheme") else null
		if font:
			var hex_pos := Vector2(size.x - 70, size.y - 6)
			draw_string(font, hex_pos, _hex_id,
				HORIZONTAL_ALIGNMENT_RIGHT, -1, 9,
				Color(c.r, c.g, c.b, 0.3))

func _draw_corners(c: Color) -> void:
	var cs := corner_size
	var lw := 2.0
	var bright := Color(c.r, c.g, c.b, 0.9)

	match corner_style:
		"brackets":
			draw_line(Vector2(0, cs), Vector2(0, 0), bright, lw)
			draw_line(Vector2(0, 0), Vector2(cs, 0), bright, lw)
			draw_line(Vector2(size.x - cs, 0), Vector2(size.x, 0), bright, lw)
			draw_line(Vector2(size.x, 0), Vector2(size.x, cs), bright, lw)
			draw_line(Vector2(0, size.y - cs), Vector2(0, size.y), bright, lw)
			draw_line(Vector2(0, size.y), Vector2(cs, size.y), bright, lw)
			draw_line(Vector2(size.x - cs, size.y), Vector2(size.x, size.y), bright, lw)
			draw_line(Vector2(size.x, size.y - cs), Vector2(size.x, size.y), bright, lw)
		"diagonal":
			draw_line(Vector2(cs, 0), Vector2(0, cs), bright, lw)
			draw_line(Vector2(size.x - cs, 0), Vector2(size.x, cs), bright, lw)
			draw_line(Vector2(0, size.y - cs), Vector2(cs, size.y), bright, lw)
			draw_line(Vector2(size.x, size.y - cs), Vector2(size.x - cs, size.y), bright, lw)

func _process(delta: float) -> void:
	if animate_scan:
		_scan_pos = fmod(_scan_pos + delta * 0.4, 1.0)
		queue_redraw()

func set_highlighted(highlighted: bool) -> void:
	if highlighted:
		border_color = CyberTheme.COLOR_PRIMARY_BRIGHT if ClassDB.class_exists("CyberTheme") \
			else Color(0.0, 1.0, 0.9)
	else:
		border_color = CyberTheme.COLOR_BORDER
	queue_redraw()

func get_content_rect() -> Rect2:
	return Rect2(
		Vector2(_content_margin, _content_margin + (30 if not title.is_empty() else 0)),
		size - Vector2(_content_margin * 2, _content_margin * 2)
	)
