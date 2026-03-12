extends Resource
class_name LevelData

@export var level_id: int = 1
@export var level_name: String = "LAN Party Zone"
@export_multiline var level_description: String = ""
@export var background_path: String = ""
@export var bgm_key: String = "adventure"

@export_group("Enemies")
@export var enemy_sequence: Array[String] = []  # Urutan enemy: "malware", "spyware", dll
@export var enemy_spawn_interval: float = 3.0   # Jarak spawn antar enemy (detik)
@export var boss_enemy: String = ""             # Kosong = tidak ada boss

@export_group("Win Condition")
@export var enemies_to_defeat: int = 5
@export var time_limit: float = 0.0            # 0 = tidak ada batas waktu

@export_group("Rewards")
@export var completion_score: int = 500
@export var completion_exp: int = 200

static func create_level_1() -> LevelData:
	var data := LevelData.new()
	data.level_id = 1
	data.level_name = "Network Gateway"
	data.level_description = "Gerbang awal dunia digital. Malware berkeliaran di sini."
	data.background_path = "res://assets/sprites/backgrounds/bg_network.png"
	data.bgm_key = "adventure"
	data.enemy_sequence = ["malware", "malware", "malware", "spyware", "malware"]
	data.enemies_to_defeat = 5
	data.completion_score = 500
	return data

static func create_level_2() -> LevelData:
	var data := LevelData.new()
	data.level_id = 2
	data.level_name = "Data Center"
	data.level_description = "Pusat data yang terinfeksi Spyware. Hati-hati dengan yang tersembunyi!"
	data.background_path = "res://assets/sprites/backgrounds/bg_datacenter.png"
	data.bgm_key = "adventure"
	data.enemy_sequence = ["malware", "spyware", "spyware", "malware", "spyware", "trojan"]
	data.enemies_to_defeat = 6
	data.completion_score = 750
	return data

static func create_level_3() -> LevelData:
	var data := LevelData.new()
	data.level_id = 3
	data.level_name = "Trojan Stronghold"
	data.level_description = "Benteng Trojan Horse. Jangan percaya semua yang kamu lihat!"
	data.background_path = "res://assets/sprites/backgrounds/bg_fortress.png"
	data.bgm_key = "adventure"
	data.enemy_sequence = ["spyware", "trojan", "malware", "trojan", "worm", "trojan"]
	data.boss_enemy = "trojan"
	data.enemies_to_defeat = 6
	data.completion_score = 1000
	return data

static func create_boss_level() -> LevelData:
	var data := LevelData.new()
	data.level_id = 10
	data.level_name = "Ransomware HQ"
	data.level_description = "Markas besar Ransomware. Pertarungan terakhir untuk menyelamatkan dunia digital!"
	data.background_path = "res://assets/sprites/backgrounds/bg_boss.png"
	data.bgm_key = "boss"
	data.enemy_sequence = ["worm", "trojan", "spyware", "worm"]
	data.boss_enemy = "ransomware"
	data.enemies_to_defeat = 5
	data.completion_score = 3000
	return data
