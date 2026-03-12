extends Node
class_name QuizManager

signal question_ready(question_data: Dictionary)
signal answer_result(is_correct: bool, explanation: String)

var _question_bank: QuestionBank = QuestionBank.new()
var _current_question: Question = null
var _current_category: String = ""
var _current_difficulty: String = ""
var _questions_asked: int = 0
var _correct_count: int = 0
var _is_loaded: bool = false

func _ready() -> void:
	_question_bank.load_all_questions()
	_is_loaded = true
	print("[QuizManager] Ready with %d questions 📚" % _question_bank.get_total_count())

func load_questions_for_category(category: String, difficulty: String = "") -> void:
	_current_category = category
	_current_difficulty = difficulty
	_questions_asked = 0
	_correct_count = 0

	var count := _question_bank.get_category_count(category)
	print("[QuizManager] Loaded category '%s' (%d questions)" % [category, count])

func get_next_question() -> Dictionary:
	_current_question = _question_bank.get_random_unused(
		_current_category, _current_difficulty
	)

	if _current_question == null:
		return {}

	_questions_asked += 1

	var question_dict := {
		"question":        _current_question.text,
		"options":         _current_question.options,
		"category":        _current_question.category,
		"difficulty":      _current_question.difficulty,
		"question_number": _questions_asked,
		"explanation":     _current_question.explanation,
	}

	question_ready.emit(question_dict)
	return question_dict

func check_answer(answer_index: int) -> bool:
	if _current_question == null:
		push_error("[QuizManager] No current question!")
		return false

	var is_correct := _current_question.is_correct(answer_index)

	if is_correct:
		_correct_count += 1

	answer_result.emit(is_correct, _current_question.explanation)
	return is_correct

func get_current_correct_answer() -> String:
	if _current_question:
		return _current_question.get_correct_answer()
	return ""

func get_correct_index() -> int:
	if _current_question:
		return _current_question.correct_index
	return -1

func get_explanation() -> String:
	if _current_question:
		return _current_question.explanation
	return ""

func get_quiz_stats() -> Dictionary:
	return {
		"asked": _questions_asked,
		"correct": _correct_count,
		"accuracy": _calculate_accuracy(),
		"category": _current_category,
	}

func reset() -> void:
	_current_question = null
	_questions_asked = 0
	_correct_count = 0
	_question_bank.reset_used()

func _calculate_accuracy() -> float:
	if _questions_asked == 0:
		return 0.0
	return float(_correct_count) / float(_questions_asked) * 100.0
