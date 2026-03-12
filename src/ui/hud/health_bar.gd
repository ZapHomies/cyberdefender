extends Control
class_name HealthBarUI

@export var show_label: bool = true
@export var show_numbers: bool = true
@export var bar_height: float = 20.0
@export var animate_damage: bool = true
@export var damage_delay: float = 0.5

@export_group("Colors")
@export var color_full: Color = Color(0.0, 0.9, 0.3)
@export var color_medium: Color = Color(1.0, 0.8, 0.0)
@export var color_low: Color = Color(1.0, 0.1, 0.1)
@export var color_background: Color = Color(0.15, 0.15, 0.2, 0.8)
@export var color_damage_trail: Color = Color(1.0, 0.3, 0.1, 0.6)

var _progress_bar: ProgressBar = null
var _damage_bar: ProgressBar = null
var _label: Label = null
var _name_label: Label = null

var _max_value: float = 100.0
var _current_value: float = 100.0
var _display_value: float = 100.0
var _damage_trail_value: float = 100.0

func _ready() -> void:
	_build_ui()
	_update_display()

func set_max_hp(value: float) -> void:
	_max_value = value
	if _progress_bar:
		_progress_bar.max_value = value
	if _damage_bar:
		_damage_bar.max_value = value
	_update_display()

func set_hp(value: float, animate: bool = true) -> void:
	var old_value := _current_value
	_current_value = clampf(value, 0.0, _max_value)

	if animate and animate_damage:
		_animate_hp_change(old_value, _current_value)
	else:
		_display_value = _current_value
		_damage_trail_value = _current_value
		_update_display()

func set_display_name(display_name: String) -> void:
	if _name_label:
		_name_label.text = display_name
		_name_label.visible = true

func flash_damage() -> void:
	if _progress_bar:
		var tween := create_tween()
		tween.tween_property(_progress_bar, "modulate", Color.WHITE, 0.05)
		tween.tween_property(_progress_bar, "modulate", Color(1, 1, 1, 1), 0.15)

func _build_ui() -> void:
	custom_minimum_size = Vector2(200, bar_height + 25)

	var vbox := VBoxContainer.new()
	vbox.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(vbox)

	_name_label = Label.new()
	_name_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_LEFT
	_name_label.add_theme_font_size_override("font_size", 12)
	_name_label.add_theme_color_override("font_color", Color(0.8, 0.8, 0.9))
	_name_label.visible = false
	vbox.add_child(_name_label)

	var bar_container := Control.new()
	bar_container.custom_minimum_size = Vector2(0, bar_height)
	vbox.add_child(bar_container)

	var bg := ColorRect.new()
	bg.color = color_background
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_container.add_child(bg)

	_damage_bar = ProgressBar.new()
	_damage_bar.max_value = _max_value
	_damage_bar.value = _max_value
	_damage_bar.show_percentage = false
	_damage_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	var damage_style := StyleBoxFlat.new()
	damage_style.bg_color = color_damage_trail
	_damage_bar.add_theme_stylebox_override("fill", damage_style)
	var damage_bg_style := StyleBoxEmpty.new()
	_damage_bar.add_theme_stylebox_override("background", damage_bg_style)
	bar_container.add_child(_damage_bar)

	_progress_bar = ProgressBar.new()
	_progress_bar.max_value = _max_value
	_progress_bar.value = _max_value
	_progress_bar.show_percentage = false
	_progress_bar.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_container.add_child(_progress_bar)

	if show_numbers:
		_label = Label.new()
		_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		_label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		_label.set_anchors_preset(Control.PRESET_FULL_RECT)
		_label.add_theme_font_size_override("font_size", 11)
		_label.add_theme_color_override("font_color", Color.WHITE)
		_label.add_theme_constant_override("outline_size", 2)
		_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.8))
		bar_container.add_child(_label)

func _animate_hp_change(from: float, to: float) -> void:
	var bar_tween := create_tween()
	bar_tween.tween_method(func(val: float) -> void:
		_display_value = val
		_update_display()
	, from, to, 0.3).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_CUBIC)

	if from > to:
		await get_tree().create_timer(damage_delay).timeout
		var trail_tween := create_tween()
		trail_tween.tween_property(_damage_bar, "value", to, 0.6)\
			.set_ease(Tween.EASE_IN_OUT)

	flash_damage()

func _update_display() -> void:
	if _progress_bar:
		_progress_bar.value = _display_value

	var percentage := _display_value / _max_value if _max_value > 0 else 0.0
	var bar_color: Color
	if percentage > 0.6:
		bar_color = color_full
	elif percentage > 0.3:
		bar_color = color_medium
	else:
		bar_color = color_low

	if _progress_bar:
		var style := StyleBoxFlat.new()
		style.bg_color = bar_color
		_progress_bar.add_theme_stylebox_override("fill", style)
		var bg_style := StyleBoxEmpty.new()
		_progress_bar.add_theme_stylebox_override("background", bg_style)

	if _label and show_numbers:
		_label.text = "%d / %d" % [int(_display_value), int(_max_value)]
