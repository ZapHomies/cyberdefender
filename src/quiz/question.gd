extends RefCounted
class_name Question

var id: String = ""
var text: String = ""
var options: Array[String] = []
var correct_index: int = 0
var category: String = ""
var difficulty: String = "easy"
var explanation: String = ""

static func from_dict(data: Dictionary) -> Question:
	var q := Question.new()
	q.id = data.get("id", "")
	q.text = data.get("question", "")
	q.options = []
	for opt in data.get("options", []):
		q.options.append(str(opt))
	q.correct_index = data.get("correct_index", 0)
	q.category = data.get("category", "")
	q.difficulty = data.get("difficulty", "easy")
	q.explanation = data.get("explanation", "")
	return q

func to_dict() -> Dictionary:
	return {
		"id": id,
		"question": text,
		"options": options,
		"correct_index": correct_index,
		"category": category,
		"difficulty": difficulty,
		"explanation": explanation,
	}

func is_correct(answer_index: int) -> bool:
	return answer_index == correct_index

func get_correct_answer() -> String:
	if correct_index >= 0 and correct_index < options.size():
		return options[correct_index]
	return ""
