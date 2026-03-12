extends Node

const COLOR_PRIMARY         := Color(0.0,   1.0,   0.9,   1.0)   # #00FFE6
const COLOR_PRIMARY_DIM     := Color(0.0,   0.6,   0.55,  1.0)   # redup
const COLOR_PRIMARY_GLOW    := Color(0.0,   1.0,   0.9,   0.3)   # glow transparan

const COLOR_ACCENT          := Color(0.0,   1.0,   0.4,   1.0)   # #00FF66
const COLOR_ACCENT_DIM      := Color(0.0,   0.5,   0.2,   1.0)

const COLOR_WARNING         := Color(1.0,   0.55,  0.0,   1.0)   # #FF8C00
const COLOR_DANGER          := Color(1.0,   0.1,   0.2,   1.0)   # #FF1A33
const COLOR_DANGER_DIM      := Color(0.5,   0.05,  0.1,   1.0)

const COLOR_WHITE           := Color(0.9,   0.95,  1.0,   1.0)   # slightly blue-white
const COLOR_MUTED           := Color(0.4,   0.5,   0.55,  1.0)
const COLOR_DARK            := Color(0.02,  0.05,  0.08,  1.0)   # #050D14 near-black

const COLOR_BG_BASE         := Color(0.01,  0.03,  0.06,  1.0)   # #020508
const COLOR_BG_PANEL        := Color(0.04,  0.07,  0.12,  0.92)  # panel bg
const COLOR_BG_PANEL_BRIGHT := Color(0.06,  0.12,  0.18,  0.9)
const COLOR_BORDER          := Color(0.0,   0.7,   0.8,   0.5)   # default border
const COLOR_BORDER_BRIGHT   := Color(0.0,   1.0,   0.9,   0.9)   # hover border

const FONT_SIZE_TITLE    := 52
const FONT_SIZE_SUBTITLE := 20
const FONT_SIZE_HEADING  := 24
const FONT_SIZE_BODY     := 16
const FONT_SIZE_SMALL    := 12
const FONT_SIZE_TINY     := 10

const FONT_PATH_MONO     := "res://assets/fonts/ShareTechMono-Regular.ttf"
const FONT_PATH_FUTURA   := "res://assets/fonts/Orbitron-Regular.ttf"
const FONT_PATH_BOLD     := "res://assets/fonts/Orbitron-Bold.ttf"

var _font_mono:   FontFile = null
var _font_title:  FontFile = null
var _font_bold:   FontFile = null
var _system_mono: SystemFont = null

func _ready() -> void:
	_load_fonts()
	print("[CyberTheme] ⚡ Theme system initialized")

func get_font_mono() -> Font:
	if _font_mono:
		return _font_mono
	return _get_system_mono()

func get_font_title() -> Font:
	if _font_title:
		return _font_title
	if _font_mono:
		return _font_mono
	return _get_system_mono()

func get_font_bold() -> Font:
	if _font_bold:
		return _font_bold
	return get_font_title()

static func make_panel_style(
	bg_color: Color = COLOR_BG_PANEL,
	border_color: Color = COLOR_BORDER,
	corner_radius: int = 4,
	border_width: int = 1
) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = bg_color
	style.border_color = border_color
	style.set_border_width_all(border_width)
	style.set_corner_radius_all(corner_radius)
	return style

static func make_button_style(accent: Color = COLOR_PRIMARY) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	s.bg_color = Color(accent.r, accent.g, accent.b, 0.08)
	s.border_color = Color(accent.r, accent.g, accent.b, 0.45)
	s.set_border_width_all(1)
	s.set_corner_radius_all(3)
	s.content_margin_left  = 20.0
	s.content_margin_right = 20.0
	s.content_margin_top   = 10.0
	s.content_margin_bottom = 10.0
	return s

static func make_button_hover_style(accent: Color = COLOR_PRIMARY) -> StyleBoxFlat:
	var s := make_button_style(accent)
	s.bg_color = Color(accent.r, accent.g, accent.b, 0.18)
	s.border_color = accent
	s.shadow_color = Color(accent.r, accent.g, accent.b, 0.4)
	s.shadow_size = 6
	return s

static func make_button_pressed_style(accent: Color = COLOR_PRIMARY) -> StyleBoxFlat:
	var s := make_button_style(accent)
	s.bg_color = Color(accent.r, accent.g, accent.b, 0.3)
	s.border_color = accent
	return s

func style_label(
	label: Label,
	font_size: int = FONT_SIZE_BODY,
	color: Color = COLOR_WHITE,
	outline: bool = true
) -> void:
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", color)
	if outline:
		label.add_theme_constant_override("outline_size", 2)
		label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	if Engine.has_singleton("CyberTheme"):
		var ct := Engine.get_singleton("CyberTheme")
		var font: Font = ct.get_font_mono()
		if font:
			label.add_theme_font_override("font", font)

func style_button(
	button: Button,
	accent: Color = COLOR_PRIMARY,
	font_size: int = FONT_SIZE_BODY
) -> void:
	button.add_theme_stylebox_override("normal", make_button_style(accent))
	button.add_theme_stylebox_override("hover", make_button_hover_style(accent))
	button.add_theme_stylebox_override("pressed", make_button_pressed_style(accent))

	var disabled := StyleBoxFlat.new()
	disabled.bg_color = Color(0.1, 0.1, 0.12, 0.5)
	disabled.border_color = Color(0.2, 0.2, 0.25, 0.3)
	disabled.set_border_width_all(1)
	disabled.set_corner_radius_all(3)
	button.add_theme_stylebox_override("disabled", disabled)

	button.add_theme_font_size_override("font_size", font_size)
	button.add_theme_color_override("font_color", COLOR_WHITE)
	button.add_theme_color_override("font_hover_color", accent)
	button.add_theme_color_override("font_focus_color", accent)
	button.add_theme_color_override("font_disabled_color", COLOR_MUTED)
	if Engine.has_singleton("CyberTheme"):
		var ct := Engine.get_singleton("CyberTheme")
		var font: Font = ct.get_font_mono()
		if font:
			button.add_theme_font_override("font", font)

func _load_fonts() -> void:
	if FileAccess.file_exists(FONT_PATH_MONO):
		_font_mono = load(FONT_PATH_MONO)
		print("[CyberTheme] ✅ Monospace font loaded")
	else:
		push_warning("[CyberTheme] Font tidak ditemukan: %s — gunakan system font" % FONT_PATH_MONO)

	if FileAccess.file_exists(FONT_PATH_FUTURA):
		_font_title = load(FONT_PATH_FUTURA)
		print("[CyberTheme] ✅ Title font loaded")

	if FileAccess.file_exists(FONT_PATH_BOLD):
		_font_bold = load(FONT_PATH_BOLD)

func _get_system_mono() -> SystemFont:
	if _system_mono == null:
		_system_mono = SystemFont.new()
		_system_mono.font_names = PackedStringArray([
			"Courier New", "Consolas", "Lucida Console", "monospace"
		])
	return _system_mono
