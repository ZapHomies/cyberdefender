extends CharacterBody2D
class_name BaseEnemy

@export var enemy_data: EnemyData = null

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var detection_area: Area2D = $DetectionArea
@onready var health_bar: ProgressBar = $HealthBar
@onready var name_label: Label = $NameLabel

var current_hp: int = 100
var is_alive: bool = true
var _is_in_battle: bool = false
var _idle_tween: Tween = null

func _ready() -> void:
	if enemy_data == null:
		enemy_data = EnemyData.create_malware()

	_initialize_from_data()
	_start_idle_animation()
	print("[Enemy] %s spawned! HP: %d 👾" % [enemy_data.enemy_name, current_hp])

func get_enemy_data() -> EnemyData:
	return enemy_data

func take_damage(amount: int) -> void:
	if not is_alive:
		return

	var actual_damage := maxi(amount - enemy_data.defense, 1)
	current_hp = maxi(current_hp - actual_damage, 0)

	_update_health_bar()

	_play_hit_effect()

	EventBus.enemy_damaged.emit(actual_damage, enemy_data.enemy_name)

	if current_hp <= 0:
		defeat()

	print("[Enemy] %s took %d damage! HP: %d/%d" % [
		enemy_data.enemy_name, actual_damage, current_hp, enemy_data.max_hp
	])

func defeat() -> void:
	is_alive = false

	_play_death_animation()

	EventBus.enemy_defeated.emit(enemy_data.enemy_name, enemy_data.reward_score)
	AudioManager.play_sfx("enemy_die")

	print("[Enemy] 💥 %s defeated!" % enemy_data.enemy_name)

func attack_player() -> void:
	_play_attack_animation()
	AudioManager.play_sfx("damage")

func heal(amount: int) -> void:
	if not is_alive:
		return
	current_hp = mini(current_hp + amount, enemy_data.max_hp)
	_update_health_bar()

func _initialize_from_data() -> void:
	current_hp = enemy_data.max_hp

	if name_label:
		name_label.text = enemy_data.enemy_name

	if health_bar:
		health_bar.max_value = enemy_data.max_hp
		health_bar.value = current_hp

	if animated_sprite:
		animated_sprite.modulate = enemy_data.color_primary
		animated_sprite.scale = Vector2.ONE * enemy_data.scale_factor

func _update_health_bar() -> void:
	if health_bar:
		var tween := create_tween()
		tween.tween_property(health_bar, "value", float(current_hp), 0.3)\
			.set_ease(Tween.EASE_OUT)\
			.set_trans(Tween.TRANS_CUBIC)

func _start_idle_animation() -> void:
	if _idle_tween:
		_idle_tween.kill()
	_idle_tween = create_tween().set_loops()
	_idle_tween.tween_property(self, "position:y",
		position.y - 10.0, 1.0 / enemy_data.idle_animation_speed)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)
	_idle_tween.tween_property(self, "position:y",
		position.y + 10.0, 1.0 / enemy_data.idle_animation_speed)\
		.set_ease(Tween.EASE_IN_OUT)\
		.set_trans(Tween.TRANS_SINE)

func _play_hit_effect() -> void:
	if animated_sprite == null:
		return
	var tween := create_tween()
	tween.tween_property(animated_sprite, "modulate", Color.WHITE, 0.05)
	tween.tween_property(animated_sprite, "modulate", enemy_data.color_primary, 0.15)

	var original_pos := position
	var shake_tween := create_tween()
	for i in 3:
		shake_tween.tween_property(self, "position",
			original_pos + Vector2(randf_range(-8, 8), randf_range(-5, 5)), 0.05)
	shake_tween.tween_property(self, "position", original_pos, 0.05)

func _play_attack_animation() -> void:
	if animated_sprite == null:
		return
	var original_pos := position
	var tween := create_tween()
	tween.tween_property(self, "position",
		position + Vector2(-50, 0), 0.15)\
		.set_ease(Tween.EASE_OUT)
	tween.tween_property(self, "position",
		original_pos, 0.3)\
		.set_ease(Tween.EASE_IN_OUT)

func _play_death_animation() -> void:
	if _idle_tween:
		_idle_tween.kill()

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(self, "modulate:a", 0.0, 0.8)
	tween.tween_property(self, "scale", Vector2(0.1, 0.1), 0.8)\
		.set_ease(Tween.EASE_IN)
	tween.tween_property(self, "rotation", PI * 2, 0.8)

	await tween.finished
	queue_free()
