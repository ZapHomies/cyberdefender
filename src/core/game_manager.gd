extends Node

enum GameState {
	MENU,
	PLAYING,
	PAUSED,
	BATTLE,
	GAME_OVER,
	TRANSITIONING
}

enum Difficulty {
	EASY,
	MEDIUM,
	HARD,
	EXPERT
}

const DEFAULT_MAX_HP: int = 100
const DEFAULT_ATTACK_DAMAGE: int = 25
const WRONG_ANSWER_DAMAGE: int = 20
const SCORE_PER_CORRECT: int = 100
const SCORE_BONUS_STREAK: int = 50
const MAX_LEVELS: int = 10

var current_state: GameState = GameState.MENU:
	set(value):
		var old_state := current_state
		current_state = value
		if old_state != value:
			EventBus.game_state_changed.emit(value)

var current_level: int = 1
var current_difficulty: Difficulty = Difficulty.EASY

var player_max_hp: int = DEFAULT_MAX_HP
var player_current_hp: int = DEFAULT_MAX_HP:
	set(value):
		player_current_hp = clampi(value, 0, player_max_hp)
		EventBus.player_health_changed.emit(player_current_hp, player_max_hp)
		if player_current_hp <= 0:
			_on_player_died()

var player_score: int = 0:
	set(value):
		player_score = value
		EventBus.score_changed.emit(player_score)

var correct_streak: int = 0
var total_correct: int = 0
var total_wrong: int = 0
var enemies_defeated: int = 0

func _ready() -> void:
	_connect_signals()
	print("[GameManager] Initialized — Ready to guard the cyber world! 🛡️")

func _connect_signals() -> void:
	EventBus.quiz_answered.connect(_on_quiz_answered)
	EventBus.enemy_defeated.connect(_on_enemy_defeated)

func start_new_game() -> void:
	_reset_stats()
	current_level = 1
	current_difficulty = Difficulty.EASY
	current_state = GameState.PLAYING
	EventBus.level_started.emit(current_level)
	print("[GameManager] New game started! Level: %d" % current_level)

func advance_to_next_level() -> void:
	current_level += 1
	_update_difficulty()

	if current_level > MAX_LEVELS:
		_on_game_completed()
		return

	EventBus.level_completed.emit(current_level - 1)
	EventBus.level_started.emit(current_level)
	print("[GameManager] Advanced to Level %d (Difficulty: %s)" % [
		current_level, Difficulty.keys()[current_difficulty]
	])

func damage_player(amount: int = WRONG_ANSWER_DAMAGE) -> void:
	player_current_hp -= amount
	correct_streak = 0
	total_wrong += 1
	EventBus.player_damaged.emit(amount)
	print("[GameManager] Player took %d damage! HP: %d/%d" % [
		amount, player_current_hp, player_max_hp
	])

func add_score(base_score: int = SCORE_PER_CORRECT) -> void:
	var bonus := correct_streak * SCORE_BONUS_STREAK
	var total := base_score + bonus
	player_score += total
	correct_streak += 1
	total_correct += 1
	print("[GameManager] +%d score (streak bonus: %d)! Total: %d" % [
		total, bonus, player_score
	])

func calculate_attack_damage() -> int:
	var base := DEFAULT_ATTACK_DAMAGE
	var streak_bonus := mini(correct_streak * 5, 30)
	var level_bonus := current_level * 2
	return base + streak_bonus + level_bonus

func toggle_pause() -> void:
	if current_state == GameState.PLAYING:
		current_state = GameState.PAUSED
		get_tree().paused = true
	elif current_state == GameState.PAUSED:
		current_state = GameState.PLAYING
		get_tree().paused = false

func enter_battle(enemy_data: Resource) -> void:
	current_state = GameState.BATTLE
	EventBus.battle_started.emit(enemy_data)

func exit_battle(is_victory: bool) -> void:
	current_state = GameState.PLAYING
	EventBus.battle_ended.emit(is_victory)

func get_stats() -> Dictionary:
	return {
		"level": current_level,
		"score": player_score,
		"hp": player_current_hp,
		"max_hp": player_max_hp,
		"total_correct": total_correct,
		"total_wrong": total_wrong,
		"correct_streak": correct_streak,
		"enemies_defeated": enemies_defeated,
		"difficulty": Difficulty.keys()[current_difficulty],
		"accuracy": _calculate_accuracy()
	}

func _reset_stats() -> void:
	player_max_hp = DEFAULT_MAX_HP
	player_current_hp = DEFAULT_MAX_HP
	player_score = 0
	correct_streak = 0
	total_correct = 0
	total_wrong = 0
	enemies_defeated = 0

func _update_difficulty() -> void:
	if current_level <= 3:
		current_difficulty = Difficulty.EASY
	elif current_level <= 6:
		current_difficulty = Difficulty.MEDIUM
	elif current_level <= 8:
		current_difficulty = Difficulty.HARD
	else:
		current_difficulty = Difficulty.EXPERT

func _calculate_accuracy() -> float:
	var total := total_correct + total_wrong
	if total == 0:
		return 0.0
	return float(total_correct) / float(total) * 100.0

func _on_quiz_answered(is_correct: bool, _correct_answer: String) -> void:
	if is_correct:
		add_score()
	else:
		damage_player()

func _on_enemy_defeated(_enemy_name: String, reward_score: int) -> void:
	enemies_defeated += 1
	player_score += reward_score

func _on_player_died() -> void:
	current_state = GameState.GAME_OVER
	EventBus.player_died.emit()
	EventBus.game_over_triggered.emit(player_score)
	print("[GameManager] 💀 Game Over! Final Score: %d" % player_score)

func _on_game_completed() -> void:
	current_state = GameState.GAME_OVER
	EventBus.show_notification.emit("🎉 Selamat! Kamu berhasil melindungi dunia digital!", "success")
	print("[GameManager] 🎉 Game Completed! Final Score: %d" % player_score)
