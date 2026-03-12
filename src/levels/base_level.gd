extends Node2D
class_name BaseLevel

@export var level_data: LevelData = null
@export var player_spawn_point: Vector2 = Vector2(200, 540)

@onready var player: Player = $Player
@onready var enemy_spawn_root: Node2D = $EnemySpawnRoot
@onready var camera: Camera2D = $Camera2D
@onready var parallax_bg: ParallaxBackground = $ParallaxBackground
@onready var hud: CanvasLayer = $HUD
@onready var battle_ui: CanvasLayer = $BattleUI

var _enemies_in_sequence: Array[String] = []
var _current_enemy_index: int = 0
var _active_enemy: BaseEnemy = null
var _battle_manager: BattleManager = null
var _enemies_defeated: int = 0
var _level_complete: bool = false

const ENEMY_SCENES: Dictionary = {
	"malware": "res://scenes/enemies/malware.tscn",
	"spyware": "res://scenes/enemies/spyware.tscn",
	"trojan": "res://scenes/enemies/trojan.tscn",
	"worm": "res://scenes/enemies/worm.tscn",
	"ransomware": "res://scenes/enemies/ransomware.tscn",
}

func _ready() -> void:
	if level_data == null:
		level_data = LevelData.create_level_1()

	_enemies_in_sequence = level_data.enemy_sequence.duplicate()

	_battle_manager = BattleManager.new()
	add_child(_battle_manager)

	_connect_signals()

	_setup_camera()

	if player:
		player.position = player_spawn_point

	AudioManager.play_bgm(level_data.bgm_key)

	await get_tree().create_timer(2.0).timeout
	_spawn_next_enemy()

	print("[Level] ▶️ Level '%s' started!" % level_data.level_name)

func _connect_signals() -> void:
	EventBus.game_over_triggered.connect(_on_game_over)

	if _battle_manager:
		_battle_manager.battle_victory.connect(_on_battle_victory)
		_battle_manager.battle_defeat.connect(_on_battle_defeat)

	var _bui := get_node_or_null("BattleUI") as BattleUI
	if _bui:
		_bui.attack_chosen.connect(func(attack_idx: int, _answer_idx: int) -> void:
			if _battle_manager and _battle_manager.is_battle_active:
				_battle_manager.process_answer(attack_idx, (attack_idx % 3) as AttackSystem.AttackType)
		)

	EventBus.battle_continue_requested.connect(func() -> void:
		if not _battle_manager or not _battle_manager.is_battle_active:
			return
		var _bui2 := get_node_or_null("BattleUI") as BattleUI
		if _bui2 == null:
			return
		var q := _battle_manager._quiz_manager.get_next_question()
		if not q.is_empty():
			_bui2.set_question(q, _battle_manager.current_round)
	)

	EventBus.battle_ended.connect(func(_is_vic: bool) -> void:
		var _bui3 := get_node_or_null("BattleUI") as BattleUI
		if _bui3:
			_bui3.hide_battle()
	)

	EventBus.enemy_damaged.connect(func(amount: int, _nm: String) -> void:
		var _bui4 := get_node_or_null("BattleUI") as BattleUI
		if _bui4 and _battle_manager and _battle_manager.current_enemy:
			var en := _battle_manager.current_enemy
			_bui4.update_enemy_hp(en.current_hp, en.enemy_data.max_hp)
	)

	EventBus.quiz_answered.connect(func(_ok: bool, _ans: String) -> void:
		var _bui5 := get_node_or_null("BattleUI") as BattleUI
		if _bui5:
			_bui5.show_combo(GameManager.correct_streak)
	)

func _spawn_next_enemy() -> void:
	if _level_complete:
		return

	if _current_enemy_index >= _enemies_in_sequence.size():
		if not level_data.boss_enemy.is_empty():
			_spawn_enemy(level_data.boss_enemy, true)
		else:
			_check_level_complete()
		return

	var enemy_type := _enemies_in_sequence[_current_enemy_index]
	_current_enemy_index += 1
	_spawn_enemy(enemy_type)

func _spawn_enemy(enemy_type: String, is_boss: bool = false) -> void:
	if not ENEMY_SCENES.has(enemy_type):
		push_error("[Level] Unknown enemy type: %s" % enemy_type)
		return

	var scene_path: String = ENEMY_SCENES[enemy_type]
	var enemy_scene := load(scene_path) as PackedScene
	if enemy_scene == null:
		push_warning("[Level] Scene not found: %s — using placeholder" % scene_path)
		_spawn_placeholder_enemy(enemy_type, is_boss)
		return

	_active_enemy = enemy_scene.instantiate() as BaseEnemy
	_setup_enemy_spawn(_active_enemy, is_boss)

func _spawn_placeholder_enemy(enemy_type: String, is_boss: bool = false) -> void:
	_active_enemy = BaseEnemy.new()
	match enemy_type:
		"malware": _active_enemy.enemy_data = EnemyData.create_malware()
		"spyware": _active_enemy.enemy_data = EnemyData.create_spyware()
		"trojan": _active_enemy.enemy_data = EnemyData.create_trojan()
		"worm": _active_enemy.enemy_data = EnemyData.create_worm()
		"ransomware": _active_enemy.enemy_data = EnemyData.create_ransomware()
	_setup_enemy_spawn(_active_enemy, is_boss)

func _setup_enemy_spawn(enemy: BaseEnemy, is_boss: bool) -> void:
	var viewport_size := get_viewport_rect().size
	enemy.position = Vector2(viewport_size.x + 100, player_spawn_point.y)

	if is_boss:
		enemy.scale *= 1.3

	if enemy_spawn_root:
		enemy_spawn_root.add_child(enemy)
	else:
		add_child(enemy)

	var tween := create_tween()
	tween.tween_property(enemy, "position:x",
		viewport_size.x * 0.65, 1.5)\
		.set_ease(Tween.EASE_OUT)\
		.set_trans(Tween.TRANS_CUBIC)

	await tween.finished
	if enemy.is_alive:
		_battle_manager.start_battle(enemy)

		var _bui := get_node_or_null("BattleUI") as BattleUI
		if _bui:
			_bui.show_battle(enemy.enemy_data)
			await get_tree().create_timer(0.3).timeout
			var q := _battle_manager._quiz_manager.get_next_question()
			if not q.is_empty():
				_bui.set_question(q, _battle_manager.current_round)
				EventBus.quiz_question_displayed.emit(q)

	print("[Level] 👾 Spawned: %s" % enemy.enemy_data.enemy_name)

func _on_battle_ended(_is_victory: bool) -> void:
	pass  # Dihandle oleh BattleManager

func _on_battle_victory(_enemy_name: String, _stats: Dictionary) -> void:
	_enemies_defeated += 1
	_active_enemy = null

	await get_tree().create_timer(level_data.enemy_spawn_interval).timeout
	_spawn_next_enemy()

func _on_battle_defeat() -> void:
	pass

func _check_level_complete() -> void:
	if _level_complete:
		return

	_level_complete = true
	AudioManager.play_sfx("level_complete")
	AudioManager.play_bgm("victory")
	EventBus.show_notification.emit("🎉 Level selesai! Lanjut ke level berikutnya...", "success")

	await get_tree().create_timer(3.0).timeout
	GameManager.advance_to_next_level()
	SceneManager.change_scene("game_world")

	print("[Level] ✅ Level '%s' completed!" % level_data.level_name)

func _on_game_over(_score: int) -> void:
	await get_tree().create_timer(1.0).timeout
	SceneManager.change_scene("game_over")

func _setup_camera() -> void:
	if camera == null:
		return

	EventBus.camera_shake_requested.connect(_on_camera_shake)

func _on_camera_shake(intensity: float, duration: float) -> void:
	if camera == null:
		return

	var original_offset := camera.offset
	var shake_tween := create_tween()
	shake_tween.set_loops(int(duration / 0.05))
	shake_tween.tween_callback(func() -> void:
		camera.offset = original_offset + Vector2(
			randf_range(-intensity, intensity),
			randf_range(-intensity, intensity)
		)
	)
	shake_tween.tween_interval(0.05)

	await shake_tween.finished
	camera.offset = original_offset
