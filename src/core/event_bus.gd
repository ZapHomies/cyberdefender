extends Node

signal game_state_changed(new_state: int)
signal level_started(level_id: int)
signal level_completed(level_id: int)
signal game_over_triggered(final_score: int)

signal player_health_changed(current_hp: int, max_hp: int)
signal player_damaged(amount: int)
signal player_died()
signal score_changed(new_score: int)

signal enemy_encountered(enemy_data: Resource)
signal enemy_damaged(amount: int, enemy_name: String)
signal enemy_defeated(enemy_name: String, reward_score: int)

signal battle_started(enemy_data: Resource)
signal battle_ended(is_victory: bool)
signal attack_launched(attack_type: String, is_correct: bool)
signal battle_continue_requested()

signal quiz_question_displayed(question_data: Dictionary)
signal quiz_answered(is_correct: bool, correct_answer: String)
signal quiz_timeout()

signal show_notification(message: String, type: String)
signal scene_transition_requested(scene_path: String)
signal camera_shake_requested(intensity: float, duration: float)
