extends Node
class_name BattleManager

signal battle_round_started(round_number: int)
signal attack_executed(result: Dictionary)
signal battle_victory(enemy_name: String, stats: Dictionary)
signal battle_defeat()

var current_enemy: BaseEnemy = null
var current_enemy_data: EnemyData = null
var current_round: int = 0
var is_battle_active: bool = false
var _quiz_manager: QuizManager = null
var _questions_answered: int = 0

func _ready() -> void:
	_quiz_manager = QuizManager.new()
	add_child(_quiz_manager)
	_connect_signals()

func start_battle(enemy: BaseEnemy) -> void:
	if is_battle_active:
		push_warning("[BattleManager] Battle already active!")
		return

	current_enemy = enemy
	current_enemy_data = enemy.get_enemy_data()
	current_round = 0
	_questions_answered = 0
	is_battle_active = true

	_quiz_manager.load_questions_for_category(
		current_enemy_data.quiz_category,
		current_enemy_data.quiz_difficulty
	)

	print("[Battle] ⚔️ Battle started vs %s!" % current_enemy_data.enemy_name)
	AudioManager.play_bgm("battle")
	_start_next_round()

func process_answer(answer_index: int, attack_type: AttackSystem.AttackType) -> void:
	if not is_battle_active:
		return

	var is_correct := _quiz_manager.check_answer(answer_index)
	var correct_answer := _quiz_manager.get_current_correct_answer()
	var explanation := _quiz_manager.get_explanation()

	_questions_answered += 1
	EventBus.quiz_answered.emit(is_correct, correct_answer)

	if is_correct:
		var damage := GameManager.calculate_attack_damage()
		_emit_battle_result(true, explanation, damage)
		_on_correct_answer(attack_type)
	else:
		_emit_battle_result(false, explanation, GameManager.WRONG_ANSWER_DAMAGE)
		_on_wrong_answer()

func _emit_battle_result(is_correct: bool, explanation: String, damage: int) -> void:
	var tree := Engine.get_main_loop() as SceneTree
	if tree == null:
		return
	var bui := tree.current_scene.find_child("BattleUI", true, false)
	if bui and bui.has_method("show_result"):
		bui.show_result(is_correct, explanation, damage)
	if not is_correct:
		EventBus.camera_shake_requested.emit(8.0, 0.3)

func force_end_battle() -> void:
	is_battle_active = false
	current_enemy = null
	current_enemy_data = null
	AudioManager.play_bgm("adventure")

func _start_next_round() -> void:
	if not is_battle_active:
		return

	current_round += 1
	battle_round_started.emit(current_round)

	var question := _quiz_manager.get_next_question()
	if question.is_empty():
		_quiz_manager.load_questions_for_category(
			current_enemy_data.quiz_category,
			current_enemy_data.quiz_difficulty
		)
		question = _quiz_manager.get_next_question()

	EventBus.quiz_question_displayed.emit(question)

func _on_correct_answer(attack_type: AttackSystem.AttackType) -> void:
	var base_damage := GameManager.calculate_attack_damage()
	var result := AttackSystem.calculate_damage(
		attack_type,
		base_damage,
		GameManager.current_level
	)

	if current_enemy and current_enemy.is_alive:
		current_enemy.take_damage(result["damage"])

		if result["heal_amount"] > 0:
			GameManager.player_current_hp += result["heal_amount"]

		attack_executed.emit(result)
		AudioManager.play_sfx("correct")

		if current_enemy.current_hp <= 0:
			_on_enemy_defeated()
			return

	await get_tree().create_timer(1.5).timeout
	_start_next_round()

func _on_wrong_answer() -> void:
	if current_enemy and current_enemy.is_alive:
		current_enemy.attack_player()

	AudioManager.play_sfx("wrong")
	EventBus.attack_launched.emit("enemy_attack", false)

	if GameManager.player_current_hp <= 0:
		_on_player_defeated()
		return

	await get_tree().create_timer(1.5).timeout
	_start_next_round()

func _on_enemy_defeated() -> void:
	is_battle_active = false

	var stats := {
		"rounds": current_round,
		"questions_answered": _questions_answered,
		"enemy_name": current_enemy_data.enemy_name,
		"reward_score": current_enemy_data.reward_score,
		"reward_exp": current_enemy_data.reward_exp,
	}

	battle_victory.emit(current_enemy_data.enemy_name, stats)
	GameManager.exit_battle(true)
	AudioManager.play_sfx("enemy_die")
	AudioManager.play_bgm("adventure")

	print("[Battle] 🎉 Victory! %s defeated in %d rounds!" % [
		current_enemy_data.enemy_name, current_round
	])

	current_enemy = null
	current_enemy_data = null

func _on_player_defeated() -> void:
	is_battle_active = false
	battle_defeat.emit()
	GameManager.exit_battle(false)
	AudioManager.play_sfx("game_over")

	print("[Battle] 💀 Defeat! Player lost the battle.")

	current_enemy = null
	current_enemy_data = null

func _connect_signals() -> void:
	EventBus.enemy_encountered.connect(func(enemy_data: Resource) -> void:
		pass
	)
