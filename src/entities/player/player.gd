extends CharacterBody2D
class_name Player

@export var stats: PlayerStats = null
@export var move_speed: float = 300.0
@export var auto_walk: bool = true  # Auto walk ke kanan (side-scroll)
@export var can_control: bool = true

@onready var animated_sprite: AnimatedSprite2D = $AnimatedSprite2D
@onready var collision_shape: CollisionShape2D = $CollisionShape2D
@onready var enemy_detector: Area2D = $EnemyDetector
@onready var hurt_flash_timer: Timer = $HurtFlashTimer

var anim_controller: PlayerAnimationController = PlayerAnimationController.new()

var _is_moving: bool = false
var _is_in_battle: bool = false
var _target_position: Vector2 = Vector2.ZERO
var _flash_count: int = 0

func _ready() -> void:
	if stats == null:
		stats = PlayerStats.create_default()

	move_speed = stats.move_speed

	if animated_sprite:
		anim_controller.setup(animated_sprite)

	_connect_signals()

	GameManager.player_max_hp = stats.max_hp
	GameManager.player_current_hp = stats.max_hp

	print("[Player] %s ready! HP: %d/%d ⚔️" % [
		stats.character_name, stats.max_hp, stats.max_hp
	])

func _physics_process(delta: float) -> void:
	if not can_control or _is_in_battle:
		velocity = Vector2.ZERO
		if not anim_controller.is_locked():
			anim_controller.play(PlayerAnimationController.ANIM_IDLE)
		return

	_handle_movement(delta)
	move_and_slide()

func _handle_movement(_delta: float) -> void:
	var input_dir := Vector2.ZERO

	if auto_walk:
		input_dir.x = 1.0
	else:
		input_dir.x = Input.get_axis("move_left", "move_right")

	if Input.is_action_pressed("touch_tap"):
		var viewport_size := get_viewport_rect().size
		var touch_pos := get_viewport().get_mouse_position()
		if touch_pos.x > viewport_size.x * 0.5:
			input_dir.x = 1.0
		else:
			input_dir.x = -1.0

	velocity = input_dir * move_speed

	if not anim_controller.is_locked():
		if input_dir.x != 0:
			anim_controller.play(PlayerAnimationController.ANIM_RUN)
			anim_controller.set_facing_right(input_dir.x > 0)
		else:
			anim_controller.play(PlayerAnimationController.ANIM_IDLE)

func enter_battle() -> void:
	_is_in_battle = true
	can_control = false
	velocity = Vector2.ZERO
	anim_controller.play(PlayerAnimationController.ANIM_IDLE)

func exit_battle() -> void:
	_is_in_battle = false
	can_control = true

func perform_attack() -> void:
	anim_controller.play_attack()
	AudioManager.play_sfx("attack")

func take_damage(amount: int) -> void:
	anim_controller.play_hurt()
	AudioManager.play_sfx("damage")
	_start_hurt_flash()

	EventBus.camera_shake_requested.emit(5.0, 0.3)

func die() -> void:
	can_control = false
	anim_controller.play_death()
	AudioManager.play_sfx("game_over")

func celebrate() -> void:
	anim_controller.play_victory()

func _start_hurt_flash() -> void:
	_flash_count = 0
	if hurt_flash_timer:
		hurt_flash_timer.start()

func _on_hurt_flash_timer_timeout() -> void:
	if animated_sprite:
		animated_sprite.modulate.a = 0.3 if _flash_count % 2 == 0 else 1.0
	_flash_count += 1
	if _flash_count >= 6:
		hurt_flash_timer.stop()
		if animated_sprite:
			animated_sprite.modulate.a = 1.0

func _connect_signals() -> void:
	EventBus.battle_started.connect(_on_battle_started)
	EventBus.battle_ended.connect(_on_battle_ended)
	EventBus.player_damaged.connect(_on_player_damaged)
	EventBus.player_died.connect(_on_player_died)

	if enemy_detector:
		enemy_detector.area_entered.connect(_on_enemy_detector_area_entered)

func _on_battle_started(_enemy_data: Resource) -> void:
	enter_battle()

func _on_battle_ended(_is_victory: bool) -> void:
	if _is_victory:
		celebrate()
		await get_tree().create_timer(1.0).timeout
	exit_battle()

func _on_player_damaged(amount: int) -> void:
	take_damage(amount)

func _on_player_died() -> void:
	die()

func _on_enemy_detector_area_entered(area: Area2D) -> void:
	var enemy: Node = area.get_parent()
	if enemy is BaseEnemy:
		var enemy_data_res: EnemyData = (enemy as BaseEnemy).get_enemy_data()
		if enemy_data_res != null:
			EventBus.enemy_encountered.emit(enemy_data_res)
			GameManager.enter_battle(enemy_data_res)
