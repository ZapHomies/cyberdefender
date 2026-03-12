extends BaseEnemy

var _encryption_particles_active: bool = false
var _rage_mode: bool = false

func _ready() -> void:
	enemy_data = EnemyData.create_ransomware()
	super._ready()

func take_damage(amount: int) -> void:
	super.take_damage(amount)

	if not _rage_mode and is_alive:
		var hp_percentage := float(current_hp) / float(enemy_data.max_hp)
		if hp_percentage <= 0.3:
			_activate_rage_mode()

func _activate_rage_mode() -> void:
	_rage_mode = true
	enemy_data.attack_damage = int(enemy_data.attack_damage * 1.5)

	if animated_sprite:
		var tween := create_tween().set_loops()
		tween.tween_property(animated_sprite, "modulate",
			Color(1.0, 0.0, 0.0, 1.0), 0.5)
		tween.tween_property(animated_sprite, "modulate",
			Color(1.0, 0.3, 0.0, 1.0), 0.5)

	EventBus.show_notification.emit("🔥 Ransomware memasuki RAGE MODE!", "danger")
	EventBus.camera_shake_requested.emit(10.0, 1.0)
