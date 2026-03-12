extends CanvasLayer

var _panel: Panel = null
var _is_visible: bool = false

func _ready() -> void:
	layer = 50
	_build_ui()
	_hide_menu()
	EventBus.game_state_changed.connect(_on_game_state_changed)

func _build_ui() -> void:
	var overlay := ColorRect.new()
	overlay.color = Color(0, 0, 0, 0.6)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	add_child(overlay)

	_panel = Panel.new()
	_panel.set_anchors_preset(Control.PRESET_CENTER)
	_panel.offset_left = -200
	_panel.offset_right = 200
	_panel.offset_top = -180
	_panel.offset_bottom = 180
	var panel_style := StyleBoxFlat.new()
	panel_style.bg_color = Color(0.05, 0.05, 0.15, 0.95)
	panel_style.border_color = Color(0.0, 0.7, 1.0, 0.5)
	panel_style.border_width_left = 2
	panel_style.border_width_right = 2
	panel_style.border_width_top = 2
	panel_style.border_width_bottom = 2
	panel_style.corner_radius_top_left = 16
	panel_style.corner_radius_top_right = 16
	panel_style.corner_radius_bottom_left = 16
	panel_style.corner_radius_bottom_right = 16
	_panel.add_theme_stylebox_override("panel", panel_style)
	add_child(_panel)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	vbox.offset_left = 30
	vbox.offset_right = -30
	vbox.offset_top = 30
	vbox.offset_bottom = -30
	vbox.alignment = BoxContainer.ALIGNMENT_CENTER
	vbox.add_theme_constant_override("separation", 15)
	_panel.add_child(vbox)

	var title := Label.new()
	title.text = "⏸️ PAUSED"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 32)
	title.add_theme_color_override("font_color", Color(0.0, 0.9, 1.0))
	vbox.add_child(title)

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(0, 20)
	vbox.add_child(spacer)

	var resume_btn := _create_button("▶️  Resume", Color(0.0, 0.8, 0.4))
	resume_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("button_click")
		GameManager.toggle_pause()
	)
	vbox.add_child(resume_btn)

	var save_btn := _create_button("💾  Save Game", Color(0.0, 0.6, 1.0))
	save_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("button_click")
		SaveManager.save_game()
		EventBus.show_notification.emit("💾 Game tersimpan!", "success")
	)
	vbox.add_child(save_btn)

	var menu_btn := _create_button("🏠  Main Menu", Color(0.8, 0.6, 0.0))
	menu_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("button_click")
		get_tree().paused = false
		GameManager.current_state = GameManager.GameState.MENU
		SceneManager.change_scene("main_menu")
	)
	vbox.add_child(menu_btn)

	var quit_btn := _create_button("🚪  Quit", Color(0.8, 0.2, 0.2))
	quit_btn.pressed.connect(func() -> void:
		AudioManager.play_sfx("button_click")
		get_tree().quit()
	)
	vbox.add_child(quit_btn)

func _create_button(text: String, color: Color) -> Button:
	var btn := Button.new()
	btn.text = text
	btn.custom_minimum_size = Vector2(250, 45)
	var style := StyleBoxFlat.new()
	style.bg_color = Color(color.r, color.g, color.b, 0.2)
	style.border_color = Color(color.r, color.g, color.b, 0.6)
	style.set_border_width_all(1)
	style.set_corner_radius_all(10)
	btn.add_theme_stylebox_override("normal", style)
	var hover := style.duplicate()
	hover.bg_color = Color(color.r, color.g, color.b, 0.4)
	btn.add_theme_stylebox_override("hover", hover)
	btn.add_theme_font_size_override("font_size", 16)
	btn.add_theme_color_override("font_color", Color.WHITE)
	return btn

func _on_game_state_changed(new_state: int) -> void:
	if new_state == GameManager.GameState.PAUSED:
		_show_menu()
	else:
		_hide_menu()

func _show_menu() -> void:
	visible = true
	_is_visible = true
	if _panel:
		_panel.scale = Vector2(0.8, 0.8)
		_panel.modulate.a = 0.0
		var tween := create_tween()
		tween.set_parallel(true)
		tween.tween_property(_panel, "scale", Vector2.ONE, 0.2)
		tween.tween_property(_panel, "modulate:a", 1.0, 0.2)

func _hide_menu() -> void:
	visible = false
	_is_visible = false
