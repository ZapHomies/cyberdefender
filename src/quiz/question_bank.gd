extends RefCounted
class_name QuestionBank

const QUESTION_FILES: Dictionary = {
	"programming_basics": "res://src/data/questions/programming_basics.json",
	"cybersecurity": "res://src/data/questions/cybersecurity.json",
	"networking": "res://src/data/questions/networking.json",
	"os_fundamentals": "res://src/data/questions/os_fundamentals.json",
}

var _all_questions: Array[Question] = []
var _questions_by_category: Dictionary = {}
var _used_question_ids: Array[String] = []

func load_all_questions() -> void:
	_all_questions.clear()
	_questions_by_category.clear()

	for category in QUESTION_FILES:
		var questions := _load_from_file(QUESTION_FILES[category], category)
		_questions_by_category[category] = questions
		_all_questions.append_array(questions)

	print("[QuestionBank] Loaded %d questions across %d categories" % [
		_all_questions.size(), _questions_by_category.size()
	])

func get_questions(category: String, difficulty: String = "") -> Array[Question]:
	if not _questions_by_category.has(category):
		push_warning("[QuestionBank] Category not found: %s" % category)
		return []

	var questions: Array[Question] = _questions_by_category[category]

	if difficulty.is_empty():
		return questions

	var filtered: Array[Question] = []
	for q in questions:
		if q.difficulty == difficulty:
			filtered.append(q)
	return filtered

func get_random_unused(category: String, difficulty: String = "") -> Question:
	var available := get_questions(category, difficulty)

	var unused: Array[Question] = []
	for q in available:
		if q.id not in _used_question_ids:
			unused.append(q)

	if unused.is_empty():
		_reset_used_for_category(category)
		unused = available

	if unused.is_empty():
		push_error("[QuestionBank] No questions available for %s/%s!" % [category, difficulty])
		return null

	var random_index := randi() % unused.size()
	var question := unused[random_index]
	_used_question_ids.append(question.id)
	return question

func reset_used() -> void:
	_used_question_ids.clear()

func get_total_count() -> int:
	return _all_questions.size()

func get_category_count(category: String) -> int:
	if _questions_by_category.has(category):
		return _questions_by_category[category].size()
	return 0

func _load_from_file(file_path: String, category: String) -> Array[Question]:
	var questions: Array[Question] = []

	if not FileAccess.file_exists(file_path):
		push_warning("[QuestionBank] File not found: %s" % file_path)
		return questions

	var file := FileAccess.open(file_path, FileAccess.READ)
	if file == null:
		push_error("[QuestionBank] Cannot open file: %s" % file_path)
		return questions

	var json_text := file.get_as_text()
	file.close()

	var json := JSON.new()
	var error := json.parse(json_text)
	if error != OK:
		push_error("[QuestionBank] JSON parse error in %s: %s" % [
			file_path, json.get_error_message()
		])
		return questions

	var data = json.data
	if data is Dictionary and data.has("questions"):
		for q_data in data["questions"]:
			q_data["category"] = category
			var question := Question.from_dict(q_data)
			questions.append(question)

	print("[QuestionBank] Loaded %d questions from %s" % [questions.size(), category])
	return questions

func _reset_used_for_category(category: String) -> void:
	var cat_questions := get_questions(category)
	for q in cat_questions:
		_used_question_ids.erase(q.id)
