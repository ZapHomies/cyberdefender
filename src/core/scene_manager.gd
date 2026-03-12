extends Node

const FADE_DURATION: float = 0.5
const MIN_LOADING_TIME: float = 0.3

var _current_scene_path: String = ""
var _is_transitioning: bool = false
var _transition_overlay: ColorRect = null
var _tween: Tween = null

const SCENES := {
	"main": "res://scenes/main.tscn",
	"main_menu": "res://scenes/main_menu.tscn",
	"game_world": "res://scenes/game_world.tscn",
	"game_over": "res://scenes/game_over.tscn",
}

func _ready() -> void:
	_setup_transition_overlay()
	EventBus.scene_transition_requested.connect(change_scene)
	print("[SceneManager] Initialized ✅")

func change_scene(scene_key: String) -> void:
	if _is_transitioning:
		push_warning("[SceneManager] Transition already in progress!")
		return

	var scene_path: String
	if SCENES.has(scene_key):
		scene_path = SCENES[scene_key]
	elif scene_key.begins_with("res://"):
		scene_path = scene_key
	else:
		push_error("[SceneManager] Unknown scene key: %s" % scene_key)
		return

	_is_transitioning = true
	await _fade_out()
	_load_scene(scene_path)
	await _fade_in()
	_is_transitioning = false

func change_scene_instant(scene_key: String) -> void:
	var scene_path: String
	if SCENES.has(scene_key):
		scene_path = SCENES[scene_key]
	else:
		scene_path = scene_key
	_load_scene(scene_path)

func reload_current_scene() -> void:
	if _current_scene_path.is_empty():
		push_warning("[SceneManager] No current scene to reload")
		return
	change_scene(_current_scene_path)

func get_current_scene() -> Node:
	return get_tree().current_scene

func _setup_transition_overlay() -> void:
	_transition_overlay = ColorRect.new()
	_transition_overlay.color = Color(0.02, 0.02, 0.05, 1.0)
	_transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_transition_overlay.z_index = 100

	_transition_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)

	_transition_overlay.modulate.a = 0.0

	var canvas_layer := CanvasLayer.new()
	canvas_layer.layer = 100
	canvas_layer.add_child(_transition_overlay)
	add_child(canvas_layer)

func _fade_out() -> void:
	_transition_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_transition_overlay, "modulate:a", 1.0, FADE_DURATION)\
		.set_ease(Tween.EASE_IN)\
		.set_trans(Tween.TRANS_CUBIC)
	await _tween.finished

func _fade_in() -> void:
	await get_tree().create_timer(MIN_LOADING_TIME).timeout

	if _tween:
		_tween.kill()
	_tween = create_tween()
	_tween.tween_property(_transition_overlay, "modulate:a", 0.0, FADE_DURATION)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_CUBIC)
	await _tween.finished
	_transition_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE

func _load_scene(scene_path: String) -> void:
	var error := get_tree().change_scene_to_file(scene_path)
	if error != OK:
		push_error("[SceneManager] Failed to load scene: %s (Error: %d)" % [scene_path, error])
		return
	_current_scene_path = scene_path
	print("[SceneManager] Loaded scene: %s" % scene_path)
