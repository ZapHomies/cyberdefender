extends BaseEnemy

var _cloak_opacity: float = 0.6

func _ready() -> void:
	enemy_data = EnemyData.create_spyware()
	super._ready()
	if animated_sprite:
		animated_sprite.modulate.a = _cloak_opacity

func _start_idle_animation() -> void:
	super._start_idle_animation()
	_start_cloak_flicker()

func _start_cloak_flicker() -> void:
	var tween := create_tween().set_loops()
	tween.tween_interval(randf_range(3.0, 6.0))
	tween.tween_property(self, "modulate:a", 0.2, 0.3)
	tween.tween_property(self, "modulate:a", _cloak_opacity, 0.5)
