extends BaseEnemy

var _disguise_active: bool = true
var _true_color: Color = Color.TRANSPARENT

func _ready() -> void:
	enemy_data = EnemyData.create_trojan()
	super._ready()
	_true_color = enemy_data.color_primary
	if animated_sprite:
		animated_sprite.modulate = Color(0.2, 0.8, 0.4)

func enter_battle() -> void:
	_reveal_true_form()

func _reveal_true_form() -> void:
	if not _disguise_active:
		return
	_disguise_active = false

	if animated_sprite:
		var tween := create_tween()
		tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.2)
		tween.tween_property(animated_sprite, "modulate", _true_color, 0.5)

		EventBus.camera_shake_requested.emit(8.0, 0.5)
		EventBus.show_notification.emit("⚠️ Trojan Horse terungkap!", "warning")
