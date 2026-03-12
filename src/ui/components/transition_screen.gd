extends CanvasLayer
class_name TransitionScreen

enum TransitionType {
	FADE,
	SLIDE_LEFT,
	SLIDE_RIGHT,
	DIAMOND_WIPE
}

var _overlay: ColorRect = null
var _transition_color: Color = Color(0.02, 0.02, 0.05)

func _ready() -> void:
	layer = 90
	_overlay = ColorRect.new()
	_overlay.color = _transition_color
	_overlay.set_anchors_preset(Control.PRESET_FULL_RECT)
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.modulate.a = 0.0
	add_child(_overlay)

func transition_in(
	type: TransitionType = TransitionType.FADE,
	duration: float = 0.5
) -> void:
	_overlay.mouse_filter = Control.MOUSE_FILTER_STOP
	var tween := create_tween()

	match type:
		TransitionType.FADE:
			tween.tween_property(_overlay, "modulate:a", 1.0, duration)\
				.set_ease(Tween.EASE_IN)
		TransitionType.SLIDE_LEFT:
			_overlay.modulate.a = 1.0
			_overlay.position.x = 1920
			tween.tween_property(_overlay, "position:x", 0.0, duration)\
				.set_ease(Tween.EASE_IN)
		TransitionType.SLIDE_RIGHT:
			_overlay.modulate.a = 1.0
			_overlay.position.x = -1920
			tween.tween_property(_overlay, "position:x", 0.0, duration)\
				.set_ease(Tween.EASE_IN)

	await tween.finished

func transition_out(
	type: TransitionType = TransitionType.FADE,
	duration: float = 0.5
) -> void:
	var tween := create_tween()

	match type:
		TransitionType.FADE:
			tween.tween_property(_overlay, "modulate:a", 0.0, duration)\
				.set_ease(Tween.EASE_OUT)
		TransitionType.SLIDE_LEFT:
			tween.tween_property(_overlay, "position:x", -1920.0, duration)\
				.set_ease(Tween.EASE_OUT)
		TransitionType.SLIDE_RIGHT:
			tween.tween_property(_overlay, "position:x", 1920.0, duration)\
				.set_ease(Tween.EASE_OUT)

	await tween.finished
	_overlay.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_overlay.modulate.a = 0.0
	_overlay.position = Vector2.ZERO
