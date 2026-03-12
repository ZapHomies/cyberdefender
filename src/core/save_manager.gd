extends Node

const SAVE_DIR := "user://saves/"
const SAVE_FILE_TEMPLATE := "save_slot_%d.cfg"
const SETTINGS_FILE := "user://settings.cfg"
const AUTO_SAVE_INTERVAL: float = 60.0  # seconds
const MAX_SAVE_SLOTS: int = 3

var current_slot: int = 1
var _auto_save_timer: Timer = null
var _settings: ConfigFile = null

func _ready() -> void:
	_ensure_save_directory()
	_load_settings()
	_setup_auto_save()
	print("[SaveManager] Initialized — Save dir: %s ✅" % SAVE_DIR)

func save_game(slot: int = -1) -> bool:
	if slot < 0:
		slot = current_slot

	var save_data := ConfigFile.new()
	var stats := GameManager.get_stats()

	save_data.set_value("player", "current_hp", GameManager.player_current_hp)
	save_data.set_value("player", "max_hp", GameManager.player_max_hp)
	save_data.set_value("player", "score", GameManager.player_score)
	save_data.set_value("player", "correct_streak", GameManager.correct_streak)
	save_data.set_value("player", "total_correct", GameManager.total_correct)
	save_data.set_value("player", "total_wrong", GameManager.total_wrong)
	save_data.set_value("player", "enemies_defeated", GameManager.enemies_defeated)

	save_data.set_value("level", "current_level", GameManager.current_level)
	save_data.set_value("level", "difficulty", GameManager.current_difficulty)

	save_data.set_value("meta", "save_date", Time.get_datetime_string_from_system())
	save_data.set_value("meta", "version", ProjectSettings.get_setting("application/config/version"))

	var save_path := _get_save_path(slot)
	var error := save_data.save(save_path)

	if error != OK:
		push_error("[SaveManager] Failed to save game! Error: %d" % error)
		return false

	print("[SaveManager] 💾 Game saved to slot %d" % slot)
	return true

func load_game(slot: int = -1) -> bool:
	if slot < 0:
		slot = current_slot

	var save_path := _get_save_path(slot)
	var save_data := ConfigFile.new()
	var error := save_data.load(save_path)

	if error != OK:
		push_warning("[SaveManager] No save found in slot %d" % slot)
		return false

	GameManager.player_max_hp = save_data.get_value("player", "max_hp", 100)
	GameManager.player_current_hp = save_data.get_value("player", "current_hp", 100)
	GameManager.player_score = save_data.get_value("player", "score", 0)
	GameManager.correct_streak = save_data.get_value("player", "correct_streak", 0)
	GameManager.total_correct = save_data.get_value("player", "total_correct", 0)
	GameManager.total_wrong = save_data.get_value("player", "total_wrong", 0)
	GameManager.enemies_defeated = save_data.get_value("player", "enemies_defeated", 0)

	GameManager.current_level = save_data.get_value("level", "current_level", 1)
	GameManager.current_difficulty = save_data.get_value("level", "difficulty", GameManager.Difficulty.EASY)

	current_slot = slot
	print("[SaveManager] 📂 Game loaded from slot %d" % slot)
	return true

func delete_save(slot: int) -> void:
	var save_path := _get_save_path(slot)
	if FileAccess.file_exists(save_path):
		DirAccess.remove_absolute(save_path)
		print("[SaveManager] 🗑️ Save slot %d deleted" % slot)

func has_save(slot: int) -> bool:
	return FileAccess.file_exists(_get_save_path(slot))

func get_all_save_info() -> Array[Dictionary]:
	var saves: Array[Dictionary] = []
	for i in range(1, MAX_SAVE_SLOTS + 1):
		var info := get_save_info(i)
		saves.append(info)
	return saves

func get_save_info(slot: int) -> Dictionary:
	var save_path := _get_save_path(slot)
	if not FileAccess.file_exists(save_path):
		return {"slot": slot, "exists": false}

	var save_data := ConfigFile.new()
	save_data.load(save_path)

	return {
		"slot": slot,
		"exists": true,
		"level": save_data.get_value("level", "current_level", 1),
		"score": save_data.get_value("player", "score", 0),
		"save_date": save_data.get_value("meta", "save_date", "Unknown"),
	}

func save_setting(section: String, key: String, value: Variant) -> void:
	_settings.set_value(section, key, value)
	_settings.save(SETTINGS_FILE)

func load_setting(section: String, key: String, default: Variant = null) -> Variant:
	return _settings.get_value(section, key, default)

func _get_save_path(slot: int) -> String:
	return SAVE_DIR + SAVE_FILE_TEMPLATE % slot

func _ensure_save_directory() -> void:
	if not DirAccess.dir_exists_absolute(SAVE_DIR):
		DirAccess.make_dir_recursive_absolute(SAVE_DIR)

func _load_settings() -> void:
	_settings = ConfigFile.new()
	if FileAccess.file_exists(SETTINGS_FILE):
		_settings.load(SETTINGS_FILE)

func _setup_auto_save() -> void:
	_auto_save_timer = Timer.new()
	_auto_save_timer.wait_time = AUTO_SAVE_INTERVAL
	_auto_save_timer.timeout.connect(_on_auto_save)
	add_child(_auto_save_timer)
	_auto_save_timer.start()

func _on_auto_save() -> void:
	if GameManager.current_state == GameManager.GameState.PLAYING:
		save_game()
