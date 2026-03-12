extends CanvasLayer
class_name HUD

var _health_bar: HealthBarUI = null
var _score_label: Label = null
var _level_label: Label = null
var _streak_label: Label = null
var _pause_button: Button = null
var _notification_label: Label = null
var _notification_tween: Tween = null

func _ready() -> void:
	layer = 10
	_build_hud()
	_connect_signals()
	_update_all()

func _connect_signals() -> void:
	EventBus.player_health_changed.connect(_on_health_changed)
	EventBus.score_changed.connect(_on_score_changed)
	EventBus.level_started.connect(_on_level_started)
	EventBus.quiz_answered.connect(_on_quiz_answered)
	EventBus.show_notification.connect(_on_show_notification)
	EventBus.game_state_changed.connect(_on_game_state_changed)

func _build_hud() -> void:
	var root := Control.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)

	var top_bar := HBoxContainer.new()
	top_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	top_bar.offset_left = 20
	top_bar.offset_right = -20
	top_bar.offset_top = 15
	top_bar.offset_bottom = 65
	root.add_child(top_bar)

	_health_bar = HealthBarUI.new()
	_health_bar.custom_minimum_size = Vector2(250, 35)
	_health_bar.set_display_name("Cyber Guardian")
	top_bar.add_child(_health_bar)

	var spacer := Control.new()
	spacer.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer)

	_score_label = _create_hud_label("Score: 0", 18)
	_score_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_score_label.custom_minimum_size = Vector2(200, 0)
	top_bar.add_child(_score_label)

	var spacer2 := Control.new()
	spacer2.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	top_bar.add_child(spacer2)

	_level_label = _create_hud_label("Level 1", 16)
	top_bar.add_child(_level_label)

	_streak_label = _create_hud_label("", 14)
	_streak_label.set_anchors_preset(Control.PRESET_CENTER_TOP)
	_streak_label.offset_top = 55
	_streak_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_streak_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0))
	root.add_child(_streak_label)

	_pause_button = Button.new()
	_pause_button.text = "⏸️"
	_pause_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_pause_button.offset_left = -70
	_pause_button.offset_right = -15
	_pause_button.offset_top = 15
	_pause_button.offset_bottom = 55
	_pause_button.mouse_filter = Control.MOUSE_FILTER_STOP
	_pause_button.pressed.connect(_on_pause_pressed)
	var btn_style := StyleBoxFlat.new()
	btn_style.bg_color = Color(0.1, 0.1, 0.2, 0.7)
	btn_style.corner_radius_top_left = 8
	btn_style.corner_radius_top_right = 8
	btn_style.corner_radius_bottom_left = 8
	btn_style.corner_radius_bottom_right = 8
	_pause_button.add_theme_stylebox_override("normal", btn_style)
	root.add_child(_pause_button)

	_notification_label = _create_hud_label("", 16)
	_notification_label.set_anchors_preset(Control.PRESET_CENTER_BOTTOM)
	_notification_label.offset_top = -80
	_notification_label.offset_bottom = -40
	_notification_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_notification_label.custom_minimum_size = Vector2(400, 0)
	_notification_label.modulate.a = 0.0
	root.add_child(_notification_label)

func _create_hud_label(text: String, font_size: int) -> Label:
	var label := Label.new()
	label.text = text
	label.add_theme_font_size_override("font_size", font_size)
	label.add_theme_color_override("font_color", Color.WHITE)
	label.add_theme_constant_override("outline_size", 3)
	label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	return label

func _update_all() -> void:
	_on_health_changed(GameManager.player_current_hp, GameManager.player_max_hp)
	_on_score_changed(GameManager.player_score)
	_on_level_started(GameManager.current_level)

func _on_health_changed(current_hp: int, max_hp: int) -> void:
	if _health_bar:
		_health_bar.set_max_hp(float(max_hp))
		_health_bar.set_hp(float(current_hp))

func _on_score_changed(new_score: int) -> void:
	if _score_label:
		_score_label.text = "🏆 Score: %d" % new_score
		var tween := create_tween()
		tween.tween_property(_score_label, "scale", Vector2(1.2, 1.2), 0.1)
		tween.tween_property(_score_label, "scale", Vector2.ONE, 0.2)\
			.set_ease(Tween.EASE_OUT)

func _on_level_started(level_id: int) -> void:
	if _level_label:
		_level_label.text = "📍 Level %d" % level_id

func _on_quiz_answered(is_correct: bool, _answer: String) -> void:
	if _streak_label:
		if is_correct and GameManager.correct_streak > 1:
			_streak_label.text = "🔥 Streak x%d" % GameManager.correct_streak
			_streak_label.visible = true
			var tween := create_tween()
			tween.tween_property(_streak_label, "scale", Vector2(1.3, 1.3), 0.1)
			tween.tween_property(_streak_label, "scale", Vector2.ONE, 0.15)
		elif not is_correct:
			_streak_label.text = ""
			_streak_label.visible = false

func _on_show_notification(message: String, type: String) -> void:
	if _notification_label == null:
		return

	_notification_label.text = message

	match type:
		"success":
			_notification_label.add_theme_color_override("font_color", Color(0.0, 1.0, 0.3))
		"warning":
			_notification_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.0))
		"danger":
			_notification_label.add_theme_color_override("font_color", Color(1.0, 0.2, 0.2))
		_:
			_notification_label.add_theme_color_override("font_color", Color.WHITE)

	if _notification_tween:
		_notification_tween.kill()
	_notification_tween = create_tween()
	_notification_tween.tween_property(_notification_label, "modulate:a", 1.0, 0.3)
	_notification_tween.tween_interval(3.0)
	_notification_tween.tween_property(_notification_label, "modulate:a", 0.0, 0.5)

func _on_game_state_changed(new_state: int) -> void:
	visible = new_state in [
		GameManager.GameState.PLAYING,
		GameManager.GameState.BATTLE,
		GameManager.GameState.PAUSED,
	]

func _on_pause_pressed() -> void:
	GameManager.toggle_pause()
	AudioManager.play_sfx("button_click")
