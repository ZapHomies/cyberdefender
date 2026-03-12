extends CanvasLayer
class_name BattleUI

signal attack_chosen(attack_index: int, answer_index: int)

const ATTACKS := [
	{"name": "🔥 FIREWALL BLAST",    "short": "BLAST",   "color": Color(1.0, 0.4, 0.0)},
	{"name": "🔍 ANTIVIRUS SCAN",    "short": "SCAN",    "color": Color(0.0, 0.85, 1.0)},
	{"name": "🛡 ENCRYPT SHIELD",    "short": "SHIELD",  "color": Color(0.2, 1.0, 0.4)},
]

var _root: Control            = null

var _player_hp_bar: ProgressBar = null
var _enemy_hp_bar:  ProgressBar = null
var _player_hp_lbl: Label       = null
var _enemy_hp_lbl:  Label       = null
var _round_lbl:     Label       = null
var _combo_lbl:     Label       = null

var _player_sprite: AnimatedSprite2D = null
var _enemy_sprite:  AnimatedSprite2D = null
var _enemy_name_lbl: Label           = null

var _question_lbl:  Label   = null
var _answer_btns:   Array[Button] = []

var _result_overlay: Control = null
var _result_lbl:     Label   = null
var _result_explain: Label   = null
var _continue_btn:   Button  = null

var _current_question: Dictionary = {}
var _selected_attack: int = 0
var _buttons_locked: bool = false

func _ready() -> void:
	layer = 20
	_build_full_ui()
	_connect_event_signals()
	hide()

func _build_full_ui() -> void:
	_root = Control.new()
	_root.name = "BattleUIRoot"
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(_root)

	var overlay := ColorRect.new()
	overlay.color = Color(0.0, 0.0, 0.05, 0.55)
	overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(overlay)

	_build_top_bar()       # Layer 1: HP bars + Round info
	_build_character_area() # Layer 2: Player + Enemy sprites (large)
	_build_bottom_strip()  # Layer 3: Question + 3 Attack/Answer buttons
	_build_result_overlay()# Layer 4: Result panel (hidden by default)

func _build_top_bar() -> void:
	var bar := Control.new()
	bar.name = "TopBar"
	bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	bar.offset_bottom = 72
	_root.add_child(bar)

	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.85)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bg)

	var border := ColorRect.new()
	border.color = Color(0.0, 0.9, 1.0, 0.6)
	border.set_anchors_preset(Control.PRESET_TOP_WIDE)
	border.offset_bottom = 2
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(border)

	var border2 := ColorRect.new()
	border2.color = Color(0.0, 0.5, 0.6, 0.4)
	border2.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	border2.offset_top = -1
	border2.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(border2)

	var player_side := Control.new()
	player_side.set_anchors_preset(Control.PRESET_TOP_LEFT)
	player_side.offset_right = 700
	player_side.offset_bottom = 72
	player_side.offset_left = 16
	player_side.offset_top = 0
	bar.add_child(player_side)

	var p_icon := Label.new()
	p_icon.text = "❤ GUARDIAN"
	p_icon.set_anchors_preset(Control.PRESET_TOP_LEFT)
	p_icon.offset_right = 200
	p_icon.offset_bottom = 30
	p_icon.offset_top = 6
	CyberTheme.style_label(p_icon, 14, Color(0.0, 1.0, 0.85))
	player_side.add_child(p_icon)

	_player_hp_lbl = Label.new()
	_player_hp_lbl.text = "100/100"
	_player_hp_lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_player_hp_lbl.offset_left = 200
	_player_hp_lbl.offset_right = 340
	_player_hp_lbl.offset_bottom = 30
	_player_hp_lbl.offset_top = 6
	_player_hp_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CyberTheme.style_label(_player_hp_lbl, 13, Color(0.8, 0.95, 0.8))
	player_side.add_child(_player_hp_lbl)

	_player_hp_bar = ProgressBar.new()
	_player_hp_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_player_hp_bar.offset_top = 34
	_player_hp_bar.offset_bottom = 60
	_player_hp_bar.min_value = 0.0
	_player_hp_bar.max_value = 100.0
	_player_hp_bar.value = 100.0
	_player_hp_bar.show_percentage = false
	_style_hp_bar(_player_hp_bar, Color(0.0, 0.9, 0.4))
	player_side.add_child(_player_hp_bar)

	_round_lbl = Label.new()
	_round_lbl.text = "ROUND 1"
	_round_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_round_lbl.offset_top = 12
	_round_lbl.offset_bottom = 42
	_round_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_round_lbl, 20, CyberTheme.COLOR_WARNING)
	bar.add_child(_round_lbl)

	_combo_lbl = Label.new()
	_combo_lbl.text = ""
	_combo_lbl.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_combo_lbl.offset_top = -26
	_combo_lbl.offset_bottom = -4
	_combo_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_combo_lbl, 14, CyberTheme.COLOR_WARNING)
	bar.add_child(_combo_lbl)

	var enemy_side := Control.new()
	enemy_side.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	enemy_side.offset_left = -716
	enemy_side.offset_right = -16
	enemy_side.offset_bottom = 72
	enemy_side.offset_top = 0
	bar.add_child(enemy_side)

	_enemy_name_lbl = Label.new()
	_enemy_name_lbl.text = "☠ MALWARE"
	_enemy_name_lbl.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	_enemy_name_lbl.offset_left = -340
	_enemy_name_lbl.offset_right = 0
	_enemy_name_lbl.offset_bottom = 30
	_enemy_name_lbl.offset_top = 6
	_enemy_name_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	CyberTheme.style_label(_enemy_name_lbl, 14, Color(1.0, 0.3, 0.3))
	enemy_side.add_child(_enemy_name_lbl)

	_enemy_hp_lbl = Label.new()
	_enemy_hp_lbl.text = "100/100"
	_enemy_hp_lbl.set_anchors_preset(Control.PRESET_TOP_LEFT)
	_enemy_hp_lbl.offset_right = 140
	_enemy_hp_lbl.offset_bottom = 30
	_enemy_hp_lbl.offset_top = 6
	CyberTheme.style_label(_enemy_hp_lbl, 13, Color(0.95, 0.8, 0.8))
	enemy_side.add_child(_enemy_hp_lbl)

	_enemy_hp_bar = ProgressBar.new()
	_enemy_hp_bar.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_enemy_hp_bar.offset_top = 34
	_enemy_hp_bar.offset_bottom = 60
	_enemy_hp_bar.min_value = 0.0
	_enemy_hp_bar.max_value = 100.0
	_enemy_hp_bar.value = 100.0
	_enemy_hp_bar.show_percentage = false
	_style_hp_bar(_enemy_hp_bar, Color(1.0, 0.2, 0.2))
	enemy_side.add_child(_enemy_hp_bar)

func _build_character_area() -> void:
	var area := Control.new()
	area.name = "CharArea"
	area.set_anchors_preset(Control.PRESET_FULL_RECT)
	area.offset_top    = 72    # di bawah top bar
	area.offset_bottom = -240  # di atas bottom strip
	area.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	_root.add_child(area)

	var ground := ColorRect.new()
	ground.color = Color(0.0, 0.5, 0.4, 0.2)
	ground.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	ground.offset_top = -3
	ground.offset_bottom = 0
	ground.mouse_filter = Control.MOUSE_FILTER_IGNORE
	area.add_child(ground)

	var player_anchor := Control.new()
	player_anchor.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	player_anchor.offset_left   = 120
	player_anchor.offset_right  = 380
	player_anchor.offset_top    = -260
	player_anchor.offset_bottom = 0
	player_anchor.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	area.add_child(player_anchor)

	var p_shadow := ColorRect.new()
	p_shadow.color = Color(0.0, 0.8, 0.6, 0.08)
	p_shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	p_shadow.offset_left = 30
	p_shadow.offset_right = -30
	p_shadow.offset_top = 20
	p_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	player_anchor.add_child(p_shadow)

	_player_sprite = AnimatedSprite2D.new()
	_player_sprite.name = "PlayerSpriteBattle"
	_player_sprite.position = Vector2(130, 220)
	_player_sprite.scale = Vector2(3.5, 3.5)
	var p_frames_path := "res://assets/sprites/characters/guardian/guardian_frames.tres"
	if ResourceLoader.exists(p_frames_path):
		_player_sprite.sprite_frames = load(p_frames_path)
		_player_sprite.animation = "idle"
		_player_sprite.play()
	else:
		_player_sprite.sprite_frames = _make_placeholder_frames(Color(0.0, 0.7, 1.0), "GUARDIAN")
		_player_sprite.animation = "idle"
		_player_sprite.play()
	player_anchor.add_child(_player_sprite)

	var p_name := Label.new()
	p_name.text = "[ CYBER GUARDIAN ]"
	p_name.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	p_name.offset_top = -22
	p_name.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(p_name, 12, Color(0.0, 0.9, 0.8))
	player_anchor.add_child(p_name)

	var enemy_anchor := Control.new()
	enemy_anchor.name = "EnemyAnchor"
	enemy_anchor.set_anchors_preset(Control.PRESET_BOTTOM_RIGHT)
	enemy_anchor.offset_left   = -400
	enemy_anchor.offset_right  = -80
	enemy_anchor.offset_top    = -280
	enemy_anchor.offset_bottom = 0
	enemy_anchor.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	area.add_child(enemy_anchor)

	var e_shadow := ColorRect.new()
	e_shadow.color = Color(1.0, 0.1, 0.1, 0.06)
	e_shadow.set_anchors_preset(Control.PRESET_FULL_RECT)
	e_shadow.offset_left = 30
	e_shadow.offset_right = -30
	e_shadow.offset_top = 20
	e_shadow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	enemy_anchor.add_child(e_shadow)

	_enemy_sprite = AnimatedSprite2D.new()
	_enemy_sprite.name = "EnemySpriteBattle"
	_enemy_sprite.position = Vector2(150, 230)
	_enemy_sprite.scale = Vector2(-3.0, 3.0)  # flip_h via negative scale
	var e_frames_path := "res://assets/sprites/characters/enemies/malware/malware_frames.tres"
	if ResourceLoader.exists(e_frames_path):
		_enemy_sprite.sprite_frames = load(e_frames_path)
		_enemy_sprite.animation = "idle"
		_enemy_sprite.play()
	else:
		_enemy_sprite.sprite_frames = _make_placeholder_frames(Color(1.0, 0.1, 0.1), "MALWARE")
		_enemy_sprite.animation = "idle"
		_enemy_sprite.play()
	enemy_anchor.add_child(_enemy_sprite)

	var vs_lbl := Label.new()
	vs_lbl.text = "VS"
	vs_lbl.set_anchors_preset(Control.PRESET_CENTER)
	vs_lbl.offset_left = -50
	vs_lbl.offset_right = 50
	vs_lbl.offset_top = -50
	vs_lbl.offset_bottom = 50
	vs_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	vs_lbl.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	CyberTheme.style_label(vs_lbl, 40, Color(0.5, 0.5, 0.6, 0.5))
	area.add_child(vs_lbl)

func _build_bottom_strip() -> void:
	var strip := Control.new()
	strip.name = "BottomStrip"
	strip.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	strip.offset_top    = -240
	strip.offset_bottom = 0
	_root.add_child(strip)

	var bg := ColorRect.new()
	bg.color = Color(0.0, 0.0, 0.0, 0.90)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(bg)

	var line := ColorRect.new()
	line.color = Color(0.0, 0.9, 1.0, 0.7)
	line.set_anchors_preset(Control.PRESET_TOP_WIDE)
	line.offset_bottom = 2
	line.mouse_filter = Control.MOUSE_FILTER_IGNORE
	strip.add_child(line)

	_question_lbl = Label.new()
	_question_lbl.name = "QuestionLabel"
	_question_lbl.text = "> Pilih serangan untuk menjawab pertanyaan..."
	_question_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_question_lbl.offset_left   = 20
	_question_lbl.offset_right  = -20
	_question_lbl.offset_top    = 8
	_question_lbl.offset_bottom = 68
	_question_lbl.autowrap_mode = TextServer.AUTOWRAP_WORD
	_question_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_question_lbl.vertical_alignment   = VERTICAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_question_lbl, 17, CyberTheme.COLOR_WHITE)
	strip.add_child(_question_lbl)

	_build_attack_strip(strip)

func _build_attack_strip(parent: Control) -> void:
	var hbox := HBoxContainer.new()
	hbox.name = "AttackHBox"
	hbox.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	hbox.offset_left   = 12
	hbox.offset_right  = -12
	hbox.offset_top    = -162
	hbox.offset_bottom = -10
	hbox.add_theme_constant_override("separation", 10)
	parent.add_child(hbox)

	for i in 3:
		var col := _build_attack_col(i)
		hbox.add_child(col)

func _build_attack_col(col_idx: int) -> Control:
	var atk_data: Dictionary = ATTACKS[col_idx]
	var accent: Color = atk_data["color"]

	var col := Control.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.custom_minimum_size = Vector2(0, 150)

	var col_bg := ColorRect.new()
	col_bg.color = Color(accent.r * 0.06, accent.g * 0.06, accent.b * 0.06, 0.95)
	col_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	col_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(col_bg)

	for edge_data in [
		[Rect2i(0,0,2,0), Color(accent.r, accent.g, accent.b, 0.9)],   # Left (full height)
		[Rect2i(0,0,0,2), Color(accent.r, accent.g, accent.b, 0.7)],   # Top (full width)
	]:
		pass  # Will handle with StyleBoxFlat instead

	var header := Label.new()
	header.text = atk_data["name"]
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_top    = 6
	header.offset_bottom = 34
	header.offset_left   = 8
	header.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	CyberTheme.style_label(header, 14, accent)
	col.add_child(header)

	var div := ColorRect.new()
	div.color = Color(accent.r, accent.g, accent.b, 0.3)
	div.set_anchors_preset(Control.PRESET_TOP_WIDE)
	div.offset_top    = 34
	div.offset_bottom = 36
	div.offset_left   = 6
	div.offset_right  = -6
	div.mouse_filter  = Control.MOUSE_FILTER_IGNORE
	col.add_child(div)

	var btn := Button.new()
	btn.name = "AttackBtn_%d" % col_idx
	btn.text = ""   # Will be set when question arrives
	btn.set_anchors_preset(Control.PRESET_FULL_RECT)
	btn.offset_top = 36
	btn.focus_mode = Control.FOCUS_NONE
	btn.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND

	var normal_sb := StyleBoxFlat.new()
	normal_sb.bg_color = Color(accent.r * 0.06, accent.g * 0.06, accent.b * 0.06, 0.0)
	normal_sb.border_color = Color(accent.r, accent.g, accent.b, 0.5)
	normal_sb.set_border_width_all(1)
	normal_sb.border_width_left = 3
	normal_sb.set_corner_radius_all(0)
	normal_sb.content_margin_left  = 10.0
	normal_sb.content_margin_right = 10.0
	normal_sb.content_margin_top   = 8.0
	normal_sb.content_margin_bottom = 8.0
	btn.add_theme_stylebox_override("normal", normal_sb)

	var hover_sb := normal_sb.duplicate() as StyleBoxFlat
	hover_sb.bg_color = Color(accent.r * 0.2, accent.g * 0.2, accent.b * 0.2, 0.9)
	hover_sb.border_color = accent
	hover_sb.border_width_left = 5
	hover_sb.shadow_color = Color(accent.r, accent.g, accent.b, 0.5)
	hover_sb.shadow_size = 8
	btn.add_theme_stylebox_override("hover", hover_sb)

	btn.add_theme_color_override("font_color", Color(accent.r * 0.9, accent.g * 0.9, accent.b * 0.9))
	btn.add_theme_color_override("font_hover_color", accent)
	btn.add_theme_font_size_override("font_size", 15)
	btn.add_theme_constant_override("h_separation", 4)
	btn.add_theme_constant_override("icon_max_width", 0)

	var captured_idx := col_idx
	btn.pressed.connect(func() -> void:
		_on_attack_pressed(captured_idx)
	)
	btn.mouse_entered.connect(func() -> void:
		AudioManager.play_sfx("button_hover")
	)
	col.add_child(btn)
	_answer_btns.append(btn)

	return col

func _build_result_overlay() -> void:
	_result_overlay = Control.new()
	_result_overlay.name = "ResultOverlay"
	_result_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_result_overlay.visible = false
	_root.add_child(_result_overlay)

	var dim := ColorRect.new()
	dim.color = Color(0.0, 0.0, 0.0, 0.7)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_result_overlay.add_child(dim)

	var card := Control.new()
	card.set_anchors_preset(Control.PRESET_CENTER)
	card.offset_left   = -480
	card.offset_right  =  480
	card.offset_top    = -200
	card.offset_bottom =  200
	_result_overlay.add_child(card)

	var card_bg := ColorRect.new()
	card_bg.color = Color(0.02, 0.04, 0.1, 0.98)
	card_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	card_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(card_bg)

	_result_lbl = Label.new()
	_result_lbl.name = "ResultIcon"
	_result_lbl.text = "✅ BENAR!"
	_result_lbl.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_result_lbl.offset_top    = 20
	_result_lbl.offset_bottom = 80
	_result_lbl.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	CyberTheme.style_label(_result_lbl, 40, CyberTheme.COLOR_ACCENT)
	card.add_child(_result_lbl)

	_result_explain = Label.new()
	_result_explain.name = "Explanation"
	_result_explain.text = ""
	_result_explain.set_anchors_preset(Control.PRESET_TOP_WIDE)
	_result_explain.offset_top    = 90
	_result_explain.offset_bottom = 290
	_result_explain.offset_left   = 24
	_result_explain.offset_right  = -24
	_result_explain.autowrap_mode = TextServer.AUTOWRAP_WORD
	_result_explain.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_result_explain.vertical_alignment   = VERTICAL_ALIGNMENT_TOP
	CyberTheme.style_label(_result_explain, 16, CyberTheme.COLOR_WHITE)
	card.add_child(_result_explain)

	var border := ColorRect.new()
	border.color = CyberTheme.COLOR_PRIMARY
	border.set_anchors_preset(Control.PRESET_TOP_WIDE)
	border.offset_bottom = 2
	border.mouse_filter = Control.MOUSE_FILTER_IGNORE
	card.add_child(border)

	_continue_btn = Button.new()
	_continue_btn.name = "ContinueBtn"
	_continue_btn.text = "> LANJUTKAN <<"
	_continue_btn.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	_continue_btn.offset_top    = -56
	_continue_btn.offset_bottom = -12
	_continue_btn.offset_left   = 80
	_continue_btn.offset_right  = -80
	_continue_btn.focus_mode    = Control.FOCUS_NONE
	CyberTheme.style_button(_continue_btn, CyberTheme.COLOR_PRIMARY)
	_continue_btn.pressed.connect(_on_continue_pressed)
	card.add_child(_continue_btn)

func show_battle(enemy_data: EnemyData) -> void:
	if _enemy_name_lbl:
		_enemy_name_lbl.text = "☠ %s" % enemy_data.enemy_name.to_upper()

	if _enemy_hp_bar:
		_enemy_hp_bar.max_value = float(enemy_data.max_hp)
		_enemy_hp_bar.value     = float(enemy_data.max_hp)

	if _enemy_hp_lbl:
		_enemy_hp_lbl.text = "%d/%d" % [enemy_data.max_hp, enemy_data.max_hp]

	_load_enemy_sprite(enemy_data)

	_update_player_hp(GameManager.player_current_hp, GameManager.player_max_hp)

	show()
	_buttons_locked = false

	AudioManager.play_bgm("battle")

	if _root:
		_root.modulate = Color(1, 1, 1, 0)
		var tw := create_tween()
		tw.tween_property(_root, "modulate", Color.WHITE, 0.4).set_ease(Tween.EASE_OUT)

func hide_battle() -> void:
	if _root:
		var tw := create_tween()
		tw.tween_property(_root, "modulate", Color(1, 1, 1, 0), 0.3)
		await tw.finished
		_root.modulate = Color.WHITE
	hide()

func set_question(question_data: Dictionary, round_num: int) -> void:
	_current_question = question_data

	if _round_lbl:
		_round_lbl.text = "ROUND  %d" % round_num

	var q_text: String = question_data.get("question", "❌ No question loaded")
	if _question_lbl:
		_question_lbl.text = "> %s" % q_text

	var options: Array = question_data.get("options", [])
	var letters: Array[String] = ["A", "B", "C"]
	for i in mini(options.size(), _answer_btns.size()):
		var letter: String = letters[i]
		_answer_btns[i].text = "[%s]  %s" % [letter, str(options[i])]
		_answer_btns[i].disabled = false
		_answer_btns[i].modulate = Color.WHITE

	if _result_overlay:
		_result_overlay.visible = false
	_buttons_locked = false

func update_enemy_hp(current: int, maximum: int) -> void:
	if _enemy_hp_bar:
		_enemy_hp_bar.max_value = float(maximum)
		_enemy_hp_bar.value = float(current)
		_animate_bar(_enemy_hp_bar)
	if _enemy_hp_lbl:
		_enemy_hp_lbl.text = "%d/%d" % [current, maximum]

	if _enemy_sprite and _enemy_sprite.sprite_frames:
		if _enemy_sprite.sprite_frames.has_animation("hurt"):
			_enemy_sprite.play("hurt")
			await get_tree().create_timer(0.4).timeout
			if _enemy_sprite.sprite_frames.has_animation("idle"):
				_enemy_sprite.play("idle")

func update_player_hp(current: int, maximum: int) -> void:
	_update_player_hp(current, maximum)

func show_combo(streak: int) -> void:
	if _combo_lbl == null:
		return
	if streak <= 1:
		_combo_lbl.text = ""
		return
	_combo_lbl.text = "⚡ %d COMBO!" % streak
	var tw := create_tween()
	tw.tween_property(_combo_lbl, "scale", Vector2(1.15, 1.15), 0.1)
	tw.tween_property(_combo_lbl, "scale", Vector2.ONE, 0.15)

func show_result(is_correct: bool, explanation: String, damage: int) -> void:
	if _result_overlay == null:
		return

	_buttons_locked = true
	_result_overlay.visible = true

	if is_correct:
		_result_lbl.text = "✅ BENAR! -%d DMG" % damage
		_result_lbl.add_theme_color_override("font_color", CyberTheme.COLOR_ACCENT)
		if _player_sprite and _player_sprite.sprite_frames:
			if _player_sprite.sprite_frames.has_animation("attack"):
				_player_sprite.play("attack")
				await get_tree().create_timer(0.5).timeout
				if _player_sprite.sprite_frames.has_animation("idle"):
					_player_sprite.play("idle")
	else:
		_result_lbl.text = "❌ SALAH! -%d HP" % damage
		_result_lbl.add_theme_color_override("font_color", CyberTheme.COLOR_DANGER)
		if _player_sprite and _player_sprite.sprite_frames:
			if _player_sprite.sprite_frames.has_animation("hurt"):
				_player_sprite.play("hurt")
				await get_tree().create_timer(0.5).timeout
				if _player_sprite.sprite_frames.has_animation("idle"):
					_player_sprite.play("idle")

	_result_explain.text = explanation if not explanation.is_empty() \
		else "Tekan Lanjutkan untuk soal berikutnya."

	_result_overlay.modulate = Color(1, 1, 1, 0)
	var tw := create_tween()
	tw.tween_property(_result_overlay, "modulate", Color.WHITE, 0.25)

func _update_player_hp(current: int, maximum: int) -> void:
	if _player_hp_bar:
		_player_hp_bar.max_value = float(maximum)
		_player_hp_bar.value = float(current)
		_animate_bar(_player_hp_bar)
	if _player_hp_lbl:
		_player_hp_lbl.text = "%d/%d" % [current, maximum]

func _load_enemy_sprite(enemy_data: EnemyData) -> void:
	if _enemy_sprite == null:
		return
	var frames_path := "res://assets/sprites/characters/enemies/%s/%s_frames.tres" % [
		enemy_data.enemy_name.to_lower(), enemy_data.enemy_name.to_lower()
	]
	if ResourceLoader.exists(frames_path):
		_enemy_sprite.sprite_frames = load(frames_path)
		_enemy_sprite.animation = "idle"
		_enemy_sprite.play()
	else:
		var color := Color(1.0, 0.2, 0.2)
		match enemy_data.enemy_name.to_lower():
			"spyware":   color = Color(0.7, 0.0, 1.0)
			"trojan":    color = Color(0.9, 0.5, 0.0)
			"worm":      color = Color(0.4, 1.0, 0.0)
			"ransomware": color = Color(1.0, 0.0, 0.5)
		_enemy_sprite.sprite_frames = _make_placeholder_frames(color, enemy_data.enemy_name)
		_enemy_sprite.animation = "idle"
		_enemy_sprite.play()

	if _enemy_name_lbl:
		_enemy_name_lbl.text = "☠ %s" % enemy_data.enemy_name.to_upper()

func _make_placeholder_frames(color: Color, label: String) -> SpriteFrames:
	var frames := SpriteFrames.new()
	if frames.has_animation("default"):
		frames.remove_animation("default")

	for anim_name in ["idle", "attack", "hurt", "death"]:
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, anim_name in ["idle"])
		frames.set_animation_speed(anim_name, 4.0)

		var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
		var c := color if anim_name != "hurt" else Color.WHITE
		img.fill(c)

		for y in range(20, 30):
			for x in range(10, 54):
				img.set_pixel(x, y, Color(0,0,0,0.8))

		var tex := ImageTexture.create_from_image(img)
		frames.add_frame(anim_name, tex)
	return frames

func _style_hp_bar(bar: ProgressBar, fill_color: Color) -> void:
	var bg_style := StyleBoxFlat.new()
	bg_style.bg_color = Color(0.05, 0.05, 0.1, 0.9)
	bg_style.set_corner_radius_all(3)
	bar.add_theme_stylebox_override("background", bg_style)

	var fill_style := StyleBoxFlat.new()
	fill_style.bg_color = fill_color
	fill_style.set_corner_radius_all(3)
	fill_style.shadow_color = Color(fill_color.r, fill_color.g, fill_color.b, 0.5)
	fill_style.shadow_size = 4
	bar.add_theme_stylebox_override("fill", fill_style)

func _animate_bar(bar: ProgressBar) -> void:
	var tw := create_tween()
	tw.tween_property(bar, "value", bar.value, 0.3).set_ease(Tween.EASE_OUT)

func _connect_event_signals() -> void:
	EventBus.player_health_changed.connect(func(cur: int, mx: int) -> void:
		update_player_hp(cur, mx)
	)

func _on_attack_pressed(col_idx: int) -> void:
	if _buttons_locked:
		return
	_buttons_locked = true
	_selected_attack = col_idx

	var options: Array = _current_question.get("options", [])
	if options.is_empty():
		push_error("[BattleUI] No options — question not loaded yet!")
		_buttons_locked = false
		return

	AudioManager.play_sfx("button_click")

	for i in _answer_btns.size():
		_answer_btns[i].modulate = Color(0.5, 0.5, 0.5) if i != col_idx else Color.WHITE

	attack_chosen.emit(col_idx, col_idx)

func _on_continue_pressed() -> void:
	AudioManager.play_sfx("button_click")
	_result_overlay.visible = false
	_buttons_locked = false
	EventBus.battle_continue_requested.emit()
