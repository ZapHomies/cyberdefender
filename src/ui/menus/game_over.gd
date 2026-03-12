extends Control

var _stats_labels: Array[Label] = []
var _retry_btn: Button = null
var _menu_btn:  Button = null

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_ui()
	_run_failure_sequence()

func _build_ui() -> void:
	var bg := ColorRect.new()
	bg.color = Color(0.01, 0.0, 0.02)   # Almost pure black with red tint
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	var red_overlay := ColorRect.new()
	red_overlay.color = Color(0.3, 0.0, 0.0, 0.08)
	red_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	red_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(red_overlay)

	var shader := load("res://assets/shaders/scanlines.gdshader") as Shader
	if shader:
		var mat := ShaderMaterial.new()
		mat.shader = shader
		mat.set_shader_parameter("scanline_intensity", 0.20)
		mat.set_shader_parameter("tint_color", Vector4(1.0, 0.0, 0.1, 1.0))
		mat.set_shader_parameter("tint_strength", 0.06)
		mat.set_shader_parameter("vignette_strength", 1.0)
		red_overlay.material = mat

	var panel := _RedPanel.new()
	panel.set_anchors_preset(Control.PRESET_CENTER)
	panel.offset_left  = -420
	panel.offset_right =  420
	panel.offset_top   = -320
	panel.offset_bottom = 320
	add_child(panel)

	var panel_bg := ColorRect.new()
	panel_bg.color = Color(0.04, 0.0, 0.02, 0.95)
	panel_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	panel.add_child(panel_bg)

	var fail_header := Label.new()
	fail_header.text = "!!! SYSTEM FAILURE !!!"
	fail_header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	fail_header.offset_top = 18
	fail_header.offset_bottom = 55
	fail_header.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(fail_header, 36, CyberTheme.COLOR_DANGER)
	fail_header.add_theme_constant_override("outline_size", 4)
	fail_header.add_theme_color_override("font_outline_color", Color(0.5, 0.0, 0.0, 0.9))
	panel.add_child(fail_header)

	var blink_tw := create_tween().set_loops()
	blink_tw.tween_property(fail_header, "modulate:a", 0.5, 0.4)
	blink_tw.tween_property(fail_header, "modulate:a", 1.0, 0.3)

	var err_code := Label.new()
	err_code.text = "ERROR CODE: 0xCYBERDEAD  //  GUARDIAN UNIT OFFLINE"
	err_code.set_anchors_preset(Control.PRESET_TOP_WIDE)
	err_code.offset_top = 56
	err_code.offset_bottom = 74
	err_code.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(err_code, CyberTheme.FONT_SIZE_TINY, Color(0.7, 0.2, 0.2))
	panel.add_child(err_code)

	var div := ColorRect.new()
	div.set_anchors_preset(Control.PRESET_TOP_WIDE)
	div.offset_top = 76
	div.offset_bottom = 78
	div.offset_left = 20
	div.offset_right = -20
	div.color = Color(0.5, 0.0, 0.1, 0.4)
	panel.add_child(div)

	var stats_container := VBoxContainer.new()
	stats_container.set_anchors_preset(Control.PRESET_TOP_WIDE)
	stats_container.offset_top = 84
	stats_container.offset_bottom = 290
	stats_container.offset_left = 30
	stats_container.offset_right = -30
	stats_container.add_theme_constant_override("separation", 6)
	panel.add_child(stats_container)
	_build_stats_section(stats_container)

	var div2 := ColorRect.new()
	div2.set_anchors_preset(Control.PRESET_TOP_WIDE)
	div2.offset_top = 295
	div2.offset_bottom = 297
	div2.offset_left = 20
	div2.offset_right = -20
	div2.color = Color(0.5, 0.0, 0.1, 0.4)
	panel.add_child(div2)

	var prompt := Label.new()
	prompt.text = "> PILIH TINDAKAN:"
	prompt.set_anchors_preset(Control.PRESET_TOP_WIDE)
	prompt.offset_top = 302
	prompt.offset_bottom = 322
	prompt.offset_left = 30
	CyberTheme.style_label(prompt, CyberTheme.FONT_SIZE_SMALL, Color(0.6, 0.3, 0.3))
	panel.add_child(prompt)

	var btn_container := HBoxContainer.new()
	btn_container.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	btn_container.offset_top = -80
	btn_container.offset_bottom = -20
	btn_container.offset_left = 30
	btn_container.offset_right = -30
	btn_container.add_theme_constant_override("separation", 20)
	btn_container.alignment = BoxContainer.ALIGNMENT_CENTER
	panel.add_child(btn_container)

	_retry_btn = _create_action_button("[ ↺  COBA LAGI ]", CyberTheme.COLOR_WARNING)
	_retry_btn.custom_minimum_size = Vector2(280, 52)
	_retry_btn.pressed.connect(_on_retry)
	btn_container.add_child(_retry_btn)

	_menu_btn = _create_action_button("[ ⌂  MENU UTAMA ]", CyberTheme.COLOR_MUTED)
	_menu_btn.custom_minimum_size = Vector2(280, 52)
	_menu_btn.pressed.connect(_on_main_menu)
	btn_container.add_child(_menu_btn)

	_retry_btn.disabled = true
	_menu_btn.disabled = true

func _build_stats_section(container: VBoxContainer) -> void:
	var stats := GameManager.get_stats()

	var stat_rows := [
		["FINAL SCORE",     str(stats.get("score", 0)),                   CyberTheme.COLOR_WARNING],
		["LEVEL REACHED",   "LEVEL %s" % str(stats.get("level", 1)),      CyberTheme.COLOR_PRIMARY],
		["ENEMIES DEFEATED","%s UNITS ELIMINATED" % str(stats.get("enemies_defeated", 0)), CyberTheme.COLOR_ACCENT],
		["CORRECT ANSWERS", "%s / %s" % [str(stats.get("total_correct", 0)),
			str(stats.get("total_correct", 0) + stats.get("total_wrong", 0))], CyberTheme.COLOR_ACCENT],
		["ACCURACY",        "%.1f%%" % (float(stats.get("total_correct", 0)) /
			max(stats.get("total_correct", 0) + stats.get("total_wrong", 0), 1) * 100.0),
			CyberTheme.COLOR_PRIMARY],
		["BEST STREAK",     "x%s COMBO" % str(stats.get("correct_streak", 0)), CyberTheme.COLOR_WARNING],
		["CAUSE OF FAILURE","HEALTH POINTS DEPLETED — GUARDIAN OFFLINE",   CyberTheme.COLOR_DANGER],
	]

	for row_data in stat_rows:
		var hbox := HBoxContainer.new()
		hbox.add_theme_constant_override("separation", 8)
		container.add_child(hbox)

		var key_lbl := Label.new()
		key_lbl.text = "> " + (row_data[0] as String) + ":"
		key_lbl.custom_minimum_size = Vector2(220, 0)
		CyberTheme.style_label(key_lbl, CyberTheme.FONT_SIZE_SMALL, Color(0.4, 0.3, 0.35))
		hbox.add_child(key_lbl)

		var val_lbl := Label.new()
		val_lbl.text = row_data[1] as String
		val_lbl.modulate.a = 0.0
		CyberTheme.style_label(val_lbl, CyberTheme.FONT_SIZE_SMALL, row_data[2] as Color)
		hbox.add_child(val_lbl)
		_stats_labels.append(val_lbl)

func _run_failure_sequence() -> void:
	for i in 4:
		modulate = Color(1.2, 0.5, 0.5) if i % 2 == 0 else Color(1.0, 1.0, 1.0)
		await get_tree().create_timer(0.07).timeout
	modulate = Color(1.0, 1.0, 1.0)

	for lbl in _stats_labels:
		await get_tree().create_timer(0.18).timeout
		if is_instance_valid(lbl):
			lbl.modulate.a = 1.0

	await get_tree().create_timer(0.5).timeout

	if _retry_btn and is_instance_valid(_retry_btn):
		_retry_btn.disabled = false
		var tw := create_tween()
		tw.tween_property(_retry_btn, "modulate:a", 1.0, 0.3)

	if _menu_btn and is_instance_valid(_menu_btn):
		_menu_btn.disabled = false
		var tw2 := create_tween()
		tw2.tween_property(_menu_btn, "modulate:a", 1.0, 0.3)

	AudioManager.play_sfx("game_over")

func _on_retry() -> void:
	AudioManager.play_sfx("button_click")
	GameManager.start_new_game()
	SceneManager.change_scene("game_world")

func _on_main_menu() -> void:
	AudioManager.play_sfx("button_click")
	SceneManager.change_scene("main_menu")

func _create_action_button(text: String, accent: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.focus_mode = Control.FOCUS_NONE
	btn.modulate.a = 0.0

	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(accent.r, accent.g, accent.b, 0.08)
	normal.border_color = Color(accent.r, accent.g, accent.b, 0.45)
	normal.set_border_width_all(1)
	normal.border_width_left = 3
	normal.set_corner_radius_all(0)
	normal.content_margin_left  = 16.0
	normal.content_margin_right = 16.0
	normal.content_margin_top   = 10.0
	normal.content_margin_bottom = 10.0
	btn.add_theme_stylebox_override("normal", normal)

	var hover := normal.duplicate() as StyleBoxFlat
	hover.bg_color = Color(accent.r, accent.g, accent.b, 0.22)
	hover.border_color = accent
	hover.border_width_left = 4
	btn.add_theme_stylebox_override("hover", hover)

	btn.add_theme_font_size_override("font_size", CyberTheme.FONT_SIZE_BODY)
	btn.add_theme_color_override("font_color", Color(accent.r * 0.9, accent.g * 0.9, accent.b * 0.9))
	btn.add_theme_color_override("font_hover_color", accent)

	btn.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("button_hover")
		var tw := create_tween()
		tw.tween_property(btn, "scale", Vector2(1.02, 1.02), 0.08)
	)
	btn.mouse_exited.connect(func() -> void:
		var tw := create_tween()
		tw.tween_property(btn, "scale", Vector2.ONE, 0.08)
	)
	return btn

class _RedPanel extends Control:
	var _pulse: float = 0.0

	func _draw() -> void:
		var c := Color(1.0, 0.1, 0.2)   # Danger red
		var w := size.x
		var h := size.y
		var alpha := 0.4 + sin(_pulse) * 0.15
		draw_rect(Rect2(0, 0, w, h), Color(c.r, c.g, c.b, alpha), false, 2.0)
		var bc := Color(c.r, c.g, c.b, 0.95)
		var cs := 14.0
		draw_line(Vector2(0, cs), Vector2(0, 0), bc, 2.5)
		draw_line(Vector2(0, 0), Vector2(cs, 0), bc, 2.5)
		draw_line(Vector2(w - cs, 0), Vector2(w, 0), bc, 2.5)
		draw_line(Vector2(w, 0), Vector2(w, cs), bc, 2.5)
		draw_line(Vector2(0, h - cs), Vector2(0, h), bc, 2.5)
		draw_line(Vector2(0, h), Vector2(cs, h), bc, 2.5)
		draw_line(Vector2(w - cs, h), Vector2(w, h), bc, 2.5)
		draw_line(Vector2(w, h - cs), Vector2(w, h), bc, 2.5)
		var dim := Color(c.r, c.g, c.b, 0.3)
		draw_line(Vector2(cs, 0), Vector2(cs * 2, 0), dim, 1.0)
		draw_line(Vector2(0, cs), Vector2(0, cs * 2), dim, 1.0)

	func _process(delta: float) -> void:
		_pulse += delta * 2.0
		queue_redraw()
