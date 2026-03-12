extends BaseEnemy

var _split_count: int = 0
const MAX_SPLITS: int = 1  # Hanya bisa split sekali

func _ready() -> void:
	enemy_data = EnemyData.create_worm()
	super._ready()

func _start_idle_animation() -> void:
	var tween := create_tween().set_loops()
	tween.tween_property(self, "position:x",
		position.x + 15.0, 0.8)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)
	tween.tween_property(self, "position:x",
		position.x - 15.0, 0.8)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)

	var v_tween := create_tween().set_loops()
	v_tween.tween_property(self, "position:y",
		position.y - 8.0, 0.6)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)
	v_tween.tween_property(self, "position:y",
		position.y + 8.0, 0.6)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)

func take_damage(amount: int) -> void:
	super.take_damage(amount)

	if is_alive and _split_count < MAX_SPLITS:
		var hp_pct := float(current_hp) / float(enemy_data.max_hp)
		if hp_pct <= 0.5:
			_replicate()

func _replicate() -> void:
	_split_count += 1
	var heal_amount := int(enemy_data.max_hp * 0.2)
	heal(heal_amount)
	EventBus.show_notification.emit("🐛 Worm bereplikasi! HP bertambah!", "warning")

	if animated_sprite:
		var tween := create_tween()
		tween.tween_property(animated_sprite, "modulate", Color(0, 1, 0), 0.2)
		tween.tween_property(animated_sprite, "modulate", enemy_data.color_primary, 0.3)
