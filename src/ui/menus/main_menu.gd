extends Control

var _title_label: Label = null
var _subtitle_label: Label = null
var _buttons: Array[Button] = []
var _status_label: Label = null
var _scanline_overlay: ColorRect = null
var _matrix_rain: Node2D = null
var _boot_done: bool = false
var _typing_timer: float = 0.0
var _typing_index: int = 0
const _TITLE_TEXT := "CYBER GUARDIAN"
const _BOOT_LINES := [
	"> INITIALIZING CYBER DEFENSE SYSTEM...",
	"> LOADING ANTIVIRUS DATABASE... [OK]",
	"> SCANNING NETWORK PERIMETER... [OK]",
	"> THREAT LEVEL: CRITICAL",
	"> GUARDIAN ONLINE — READY FOR COMBAT",
]
var _boot_line_index: int = 0
var _boot_label: Label = null
var _boot_lines_shown: Array[Label] = []

func _ready() -> void:
	_build_background()   # 1. Background (darkest layer)
	_build_ui()           # 2. UI elements
	_add_scanline_overlay() # 3. Scanline shader (topmost layer)
	_run_boot_sequence()

func _build_background() -> void:
	var bg := ColorRect.new()
	bg.color = CyberTheme.COLOR_BG_BASE   # Dark navy
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var grid := _create_circuit_grid()
	add_child(grid)

	_matrix_rain = MatrixRain.new()
	_matrix_rain.column_count = 45
	_matrix_rain.char_size = 14
	_matrix_rain.fall_speed_min = 60.0
	_matrix_rain.fall_speed_max = 160.0
	_matrix_rain.primary_color = Color(0.0, 0.8, 0.4, 1.0)
	_matrix_rain.modulate = Color(1, 1, 1, 0.15)
	add_child(_matrix_rain)

func _add_scanline_overlay() -> void:
	_scanline_overlay = ColorRect.new()
	_scanline_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_scanline_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_scanline_overlay.color = Color(0, 0, 0, 0)

	var scanline_shader := load("res://assets/shaders/scanlines.gdshader") as Shader
	if scanline_shader:
		var mat := ShaderMaterial.new()
		mat.shader = scanline_shader
		mat.set_shader_parameter("scanline_intensity", 0.08)
		mat.set_shader_parameter("vignette_strength", 0.5)
		mat.set_shader_parameter("tint_strength", 0.04)
		mat.set_shader_parameter("tint_color", Vector4(0.0, 0.9, 1.0, 1.0))
		_scanline_overlay.material = mat

	add_child(_scanline_overlay)

func _create_circuit_grid() -> Node2D:
	var canvas := _CircuitGrid.new()
	canvas.name = "CircuitGrid"
	return canvas

class _CircuitGrid extends Node2D:
	var _time: float = 0.0
	var _dots: Array[Vector2] = []
	var _initialized: bool = false

	func _ready() -> void:
		var step := 60.0
		var vp := get_viewport_rect().size
		for x in range(0, int(vp.x) + 1, int(step)):
			for y in range(0, int(vp.y) + 1, int(step)):
				if randf() > 0.65:
					_dots.append(Vector2(x, y))
		_initialized = true

	func _process(delta: float) -> void:
		_time += delta
		queue_redraw()

	func _draw() -> void:
		if not _initialized:
			return
		var vp := get_viewport_rect().size
		var step := 60.0
		var grid_col := Color(0.0, 0.7, 0.5, 0.05)
		for x in range(0, int(vp.x) + 1, int(step)):
			draw_line(Vector2(x, 0), Vector2(x, vp.y), grid_col, 0.5)
		for y in range(0, int(vp.y) + 1, int(step)):
			draw_line(Vector2(0, y), Vector2(vp.x, y), grid_col, 0.5)
		for dot in _dots:
			var pulse := sin(_time * 1.8 + dot.x * 0.05 + dot.y * 0.07) * 0.5 + 0.5
			var dot_col := Color(0.0, 1.0, 0.7, pulse * 0.15)
			draw_circle(dot, 2.0, dot_col)
		var trace_progress := fmod(_time * 0.3, 1.0)
		var trace_x := trace_progress * vp.x
		var trace_col := Color(0.0, 1.0, 0.8, 0.08)
		draw_line(Vector2(trace_x, 0), Vector2(trace_x, vp.y), trace_col, 1.0)

func _build_ui() -> void:
	var ui_root := Control.new()
	ui_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	ui_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(ui_root)

	var left_panel := _create_cyber_panel_rect(
		Rect2(40, 40, 500, 300),
		"SYSTEM.LOG",
		CyberTheme.COLOR_ACCENT
	)
	ui_root.add_child(left_panel)
	_build_boot_terminal(left_panel)

	_build_center_menu(ui_root)

	var right_panel := _create_cyber_panel_rect(
		Rect2(1380, 40, 500, 300),
		"SYS.MONITOR",
		CyberTheme.COLOR_PRIMARY
	)
	ui_root.add_child(right_panel)
	_build_system_stats(right_panel)

	_build_status_bar(ui_root)

	var ver := Label.new()
	ver.text = "v%s  //  ENGINE: GODOT 4.6" % ProjectSettings.get_setting("application/config/version", "1.0.0")
	ver.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	ver.offset_left = -350
	ver.offset_top  = -28
	ver.offset_right = -10
	ver.offset_bottom = -8
	ver.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CyberTheme.style_label(ver, CyberTheme.FONT_SIZE_TINY, Color(0.3, 0.5, 0.5))
	ui_root.add_child(ver)

func _build_boot_terminal(parent: Control) -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 12
	vbox.offset_right = -12
	vbox.offset_top = 35
	vbox.offset_bottom = -12
	vbox.add_theme_constant_override("separation", 4)
	parent.add_child(vbox)

	var hdr := Label.new()
	hdr.text = "// CYBER_GUARDIAN BOOT LOG v1.0"
	CyberTheme.style_label(hdr, CyberTheme.FONT_SIZE_TINY, CyberTheme.COLOR_ACCENT)
	vbox.add_child(hdr)

	var sep_line := Label.new()
	sep_line.text = "─" .repeat(50)
	CyberTheme.style_label(sep_line, CyberTheme.FONT_SIZE_TINY, Color(0.2, 0.5, 0.3))
	vbox.add_child(sep_line)

	for i in _BOOT_LINES.size():
		var line_label := Label.new()
		line_label.text = ""
		line_label.autowrap_mode = TextServer.AUTOWRAP_OFF
		CyberTheme.style_label(line_label, CyberTheme.FONT_SIZE_TINY,
			CyberTheme.COLOR_ACCENT if i < _BOOT_LINES.size() - 1 else CyberTheme.COLOR_WARNING)
		vbox.add_child(line_label)
		_boot_lines_shown.append(line_label)

	_boot_label = Label.new()
	_boot_label.text = "█"
	CyberTheme.style_label(_boot_label, CyberTheme.FONT_SIZE_TINY, CyberTheme.COLOR_ACCENT)
	vbox.add_child(_boot_label)
	_boot_lines_shown.append(_boot_label)

func _build_center_menu(parent: Control) -> void:
	var center_container := VBoxContainer.new()
	center_container.set_anchors_preset(Control.PRESET_CENTER)
	center_container.offset_left = -320
	center_container.offset_right = 320
	center_container.offset_top = -280
	center_container.offset_bottom = 280
	center_container.alignment = BoxContainer.ALIGNMENT_CENTER
	center_container.add_theme_constant_override("separation", 8)
	parent.add_child(center_container)

	var deco_top := Label.new()
	deco_top.text = "━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━"
	CyberTheme.style_label(deco_top, CyberTheme.FONT_SIZE_TINY, Color(0.0, 0.7, 0.8, 0.6))
	deco_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_container.add_child(deco_top)

	var tag := Label.new()
	tag.text = "[ ANTIVIRUS DEFENSE SYSTEM ]"
	CyberTheme.style_label(tag, CyberTheme.FONT_SIZE_SMALL, Color(0.0, 0.7, 0.5, 0.8))
	tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	center_container.add_child(tag)

	_title_label = Label.new()
	_title_label.text = ""   # Diisi oleh typing animation
	_title_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_title_label, CyberTheme.FONT_SIZE_TITLE, CyberTheme.COLOR_PRIMARY)
	_title_label.add_theme_color_override("font_outline_color", Color(0.0, 0.4, 0.6, 0.9))
	_title_label.add_theme_constant_override("outline_size", 3)
	center_container.add_child(_title_label)

	_subtitle_label = Label.new()
	_subtitle_label.text = "Lindungi Dunia Digital dari Serangan Virus"
	_subtitle_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_subtitle_label, CyberTheme.FONT_SIZE_SMALL, CyberTheme.COLOR_MUTED)
	_subtitle_label.modulate.a = 0.0
	center_container.add_child(_subtitle_label)

	var sp1 := Control.new()
	sp1.custom_minimum_size = Vector2(0, 20)
	center_container.add_child(sp1)

	var div := Label.new()
	div.text = "╔══════════════════════════════════════╗"
	CyberTheme.style_label(div, CyberTheme.FONT_SIZE_TINY, Color(0.0, 0.7, 0.8, 0.5))
	div.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	div.modulate.a = 0.0
	center_container.add_child(div)

	var button_defs := [
		["[  MULAI PERTEMPURAN  ]", CyberTheme.COLOR_ACCENT,   "new_game"],
		["[  LANJUTKAN SESI     ]", CyberTheme.COLOR_PRIMARY,  "continue"],
		["[  PENGATURAN SISTEM  ]", CyberTheme.COLOR_MUTED,    "settings"],
		["[  KELUAR PROGRAM     ]", CyberTheme.COLOR_DANGER,   "quit"],
	]

	for i in button_defs.size():
		var def: Array = button_defs[i]
		var btn := _create_cyber_button(def[0], def[1] as Color, def[2] as String)
		btn.modulate.a = 0.0
		center_container.add_child(btn)
		_buttons.append(btn)

	var div2 := Label.new()
	div2.text = "╚══════════════════════════════════════╝"
	CyberTheme.style_label(div2, CyberTheme.FONT_SIZE_TINY, Color(0.0, 0.7, 0.8, 0.5))
	div2.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	div2.modulate.a = 0.0
	center_container.add_child(div2)

func _build_system_stats(parent: Control) -> void:
	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 12
	vbox.offset_right = -12
	vbox.offset_top = 35
	vbox.offset_bottom = -12
	vbox.add_theme_constant_override("separation", 6)
	parent.add_child(vbox)

	var hdr := Label.new()
	hdr.text = "// THREAT MONITOR"
	CyberTheme.style_label(hdr, CyberTheme.FONT_SIZE_TINY, CyberTheme.COLOR_PRIMARY)
	vbox.add_child(hdr)

	var stats_data := [
		["MALWARE DETECTED", "██████████ 100%", CyberTheme.COLOR_DANGER],
		["FIREWALL STATUS",  "ACTIVE [OK]",      CyberTheme.COLOR_ACCENT],
		["THREAT LEVEL",    "CRITICAL ██████",   CyberTheme.COLOR_WARNING],
		["GUARDIAN POWER",  "CHARGING... 87%",   CyberTheme.COLOR_PRIMARY],
		["QUESTIONS READY", "60 LOADED [OK]",    CyberTheme.COLOR_ACCENT],
		["SAVE SYSTEM",     "ONLINE [OK]",        CyberTheme.COLOR_ACCENT],
	]

	for stat in stats_data:
		var row := HBoxContainer.new()
		row.add_theme_constant_override("separation", 8)
		vbox.add_child(row)

		var key_lbl := Label.new()
		key_lbl.text = stat[0] as String
		key_lbl.custom_minimum_size = Vector2(140, 0)
		CyberTheme.style_label(key_lbl, CyberTheme.FONT_SIZE_TINY, Color(0.5, 0.6, 0.65))
		row.add_child(key_lbl)

		var val_lbl := Label.new()
		val_lbl.text = stat[1] as String
		CyberTheme.style_label(val_lbl, CyberTheme.FONT_SIZE_TINY, stat[2] as Color)
		row.add_child(val_lbl)

	_start_threat_blink(vbox)

func _start_threat_blink(container: VBoxContainer) -> void:
	await get_tree().create_timer(2.5).timeout
	if not is_inside_tree():
		return
	var rows: Array = container.get_children()
	if rows.size() > 3:
		var threat_row := rows[3] as HBoxContainer
		var tween := create_tween().set_loops()
		tween.tween_property(threat_row, "modulate:a", 0.3, 0.5)
		tween.tween_property(threat_row, "modulate:a", 1.0, 0.5)

func _build_status_bar(parent: Control) -> void:
	var bar := HBoxContainer.new()
	bar.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	bar.offset_top = -30
	bar.offset_bottom = 0
	bar.offset_left = 0
	bar.offset_right = 0
	bar.mouse_filter = Control.MOUSE_FILTER_IGNORE

	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.0, 0.5, 0.6, 0.15)
	bar_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_bg)

	var status_items := [
		"◉ SYSTEM ONLINE",
		"║",
		"⚡ GPU: VULKAN 1.4",
		"║",
		"🛡️ ANTIVIRUS ACTIVE",
		"║",
		"📡 NETWORK: SECURE",
	]

	for item_text in status_items:
		var lbl := Label.new()
		lbl.text = "  " + item_text + "  "
		var col := CyberTheme.COLOR_PRIMARY if "║" not in item_text else Color(0.2, 0.3, 0.35)
		CyberTheme.style_label(lbl, CyberTheme.FONT_SIZE_TINY, col, false)
		bar.add_child(lbl)

	_status_label = Label.new()
	_status_label.text = ""
	_status_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_status_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CyberTheme.style_label(_status_label, CyberTheme.FONT_SIZE_TINY,
		Color(0.4, 0.6, 0.5), false)
	bar.add_child(_status_label)

	parent.add_child(bar)

	var timer := Timer.new()
	timer.wait_time = 1.0
	timer.timeout.connect(func() -> void:
		if _status_label and is_instance_valid(_status_label):
			var t := Time.get_time_dict_from_system()
			_status_label.text = "SYS_TIME: %02d:%02d:%02d  " % [t["hour"], t["minute"], t["second"]]
	)
	add_child(timer)
	timer.start()

func _run_boot_sequence() -> void:
	for btn in _buttons:
		btn.disabled = true

	for i in _BOOT_LINES.size():
		await get_tree().create_timer(0.45).timeout
		if i < _boot_lines_shown.size() and is_instance_valid(_boot_lines_shown[i]):
			var lbl := _boot_lines_shown[i]
			lbl.text = _BOOT_LINES[i]
			var full_text: String = _BOOT_LINES[i]
			lbl.text = ""
			for c_idx in full_text.length():
				lbl.text = full_text.substr(0, c_idx + 1)
				await get_tree().create_timer(0.012).timeout

	await get_tree().create_timer(0.6).timeout

	_boot_done = true
	AudioManager.play_sfx("notification")
	_start_title_sequence()

func _start_title_sequence() -> void:
	_title_label.text = "> "
	for i in _TITLE_TEXT.length():
		await get_tree().create_timer(0.07).timeout
		_title_label.text = "> " + _TITLE_TEXT.substr(0, i + 1)
		if i < _TITLE_TEXT.length() - 1:
			_title_label.text += "█"

	_title_label.text = _TITLE_TEXT

	var tween := create_tween().set_loops()
	tween.tween_property(_title_label, "modulate",
		Color(0.85, 1.0, 1.0, 1.0), 2.0).set_ease(Tween.EASE_IN_OUT)
	tween.tween_property(_title_label, "modulate",
		Color(1.0, 1.0, 1.0, 1.0), 2.0).set_ease(Tween.EASE_IN_OUT)

	await get_tree().create_timer(0.3).timeout

	var fade_tween := create_tween()
	fade_tween.tween_property(_subtitle_label, "modulate:a", 1.0, 0.5)

	for btn in _buttons:
		var btn_tween := create_tween()
		btn_tween.tween_interval(_buttons.find(btn) * 0.12)
		btn_tween.tween_property(btn, "modulate:a", 1.0, 0.4)
		btn.disabled = (_buttons.find(btn) == 1 and not SaveManager.has_save(1))

	AudioManager.play_bgm("menu")

func _create_cyber_button(text: String, accent: Color, action: String) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(400, 48)
	btn.focus_mode = Control.FOCUS_NONE  # Hindari ugly focus box

	var normal := CyberTheme.make_button_style(accent)
	normal.bg_color = Color(accent.r, accent.g, accent.b, 0.06)
	normal.border_color = Color(accent.r, accent.g, accent.b, 0.4)
	normal.border_width_left = 2
	normal.border_width_right = 0
	normal.border_width_top = 1
	normal.border_width_bottom = 1
	normal.corner_radius_top_left = 0
	normal.corner_radius_top_right = 0
	normal.corner_radius_bottom_left = 0
	normal.corner_radius_bottom_right = 0
	btn.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(accent.r, accent.g, accent.b, 0.18)
	hover.border_color = accent
	hover.border_width_left = 4
	btn.add_theme_stylebox_override("hover", hover)

	var pressed := normal.duplicate() as StyleBoxFlat
	pressed.bg_color = Color(accent.r, accent.g, accent.b, 0.30)
	btn.add_theme_stylebox_override("pressed", pressed)

	btn.add_theme_font_size_override("font_size", CyberTheme.FONT_SIZE_BODY)
	btn.add_theme_color_override("font_color", Color(accent.r * 0.9, accent.g * 0.9, accent.b * 0.9))
	btn.add_theme_color_override("font_hover_color", accent)
	btn.add_theme_color_override("font_disabled_color", CyberTheme.COLOR_MUTED)

	btn.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("button_hover")
		var tw := create_tween()
		tw.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.08)
	)
	btn.mouse_exited.connect(func() -> void:
		var tw := create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.08)
	)

	btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("button_click")
		_on_action(action)
	)

	return btn

func _create_cyber_panel_rect(rect: Rect2, title: String, color: Color) -> Control:
	var panel := Control.new()
	panel.position = rect.position
	panel.size = rect.size

	var bg := ColorRect.new()
	bg.color = CyberTheme.COLOR_BG_PANEL
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(bg)

	var title_bar := ColorRect.new()
	title_bar.color = Color(color.r, color.g, color.b, 0.15)
	title_bar.offset_bottom = 26
	title_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_bar.offset_bottom = 26
	panel.add_child(title_bar)

	var title_lbl := Label.new()
	title_lbl.text = "  " + title
	title_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	title_lbl.offset_bottom = 26
	CyberTheme.style_label(title_lbl, CyberTheme.FONT_SIZE_TINY, color)
	panel.add_child(title_lbl)

	var border := _NeonBorderRect.new()
	border.border_color = color
	border.corner_size = 10.0
	border.set_anchors_preset(Control.PRESET_FULL_RECT)
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	panel.add_child(border)

	return panel

class _NeonBorderRect extends Control:
	var border_color: Color = Color(0.0, 1.0, 0.9)
	var corner_size: float = 10.0
	var _pulse: float = 0.0

	func _draw() -> void:
		var c := border_color
		var cs := corner_size
		var w := size.x
		var h := size.y
		var lw := 1.5
		var alpha := 0.5 + sin(_pulse) * 0.2
		var col := Color(c.r, c.g, c.b, alpha)
		draw_rect(Rect2(0, 0, w, h), col, false, lw)
		var bc := Color(c.r, c.g, c.b, 0.95)
		draw_line(Vector2(0, cs), Vector2(0, 0), bc, lw + 0.5)
		draw_line(Vector2(0, 0), Vector2(cs, 0), bc, lw + 0.5)
		draw_line(Vector2(w - cs, 0), Vector2(w, 0), bc, lw + 0.5)
		draw_line(Vector2(w, 0), Vector2(w, cs), bc, lw + 0.5)
		draw_line(Vector2(0, h - cs), Vector2(0, h), bc, lw + 0.5)
		draw_line(Vector2(0, h), Vector2(cs, h), bc, lw + 0.5)
		draw_line(Vector2(w - cs, h), Vector2(w, h), bc, lw + 0.5)
		draw_line(Vector2(w, h - cs), Vector2(w, h), bc, lw + 0.5)

	func _process(delta: float) -> void:
		_pulse += delta * 1.5
		queue_redraw()

func _on_action(action: String) -> void:
	match action:
		"new_game":
			_show_confirm_start()
		"continue":
			if SaveManager.load_game():
				SceneManager.change_scene("game_world")
			else:
				EventBus.show_notification.emit("❌ Tidak ada save game ditemukan!", "danger")
		"settings":
			EventBus.show_notification.emit("⚙️ Settings — Coming Soon", "warning")
		"quit":
			_show_quit_confirm()

func _show_confirm_start() -> void:
	GameManager.start_new_game()
	SceneManager.change_scene("game_world")

func _show_quit_confirm() -> void:
	get_tree().quit()
