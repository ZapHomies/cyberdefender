extends Resource
class_name EnemyData

enum EnemyType {
	MALWARE,
	SPYWARE,
	TROJAN,
	WORM,
	RANSOMWARE
}

enum DifficultyTier {
	EASY,
	MEDIUM,
	HARD,
	EXPERT,
	BOSS
}

@export var enemy_name: String = "Unknown Virus"
@export var enemy_type: EnemyType = EnemyType.MALWARE
@export var difficulty: DifficultyTier = DifficultyTier.EASY
@export_multiline var description: String = ""

@export_group("Stats")
@export var max_hp: int = 100
@export var attack_damage: int = 15
@export var defense: int = 5
@export var reward_score: int = 100
@export var reward_exp: int = 50

@export_group("Visual")
@export var sprite_path: String = ""
@export var color_primary: Color = Color.RED
@export var color_secondary: Color = Color.DARK_RED
@export var scale_factor: float = 1.0
@export var idle_animation_speed: float = 1.0

@export_group("Quiz")
@export var quiz_category: String = "programming_basics"
@export var min_questions_to_defeat: int = 3
@export var quiz_difficulty: String = "easy"

static func create_malware() -> EnemyData:
	var data := EnemyData.new()
	data.enemy_name = "Malware"
	data.enemy_type = EnemyType.MALWARE
	data.difficulty = DifficultyTier.EASY
	data.description = "Virus dasar yang menginfeksi file. Mudah dihancurkan dengan pengetahuan dasar pemrograman."
	data.max_hp = 100
	data.attack_damage = 15
	data.defense = 3
	data.reward_score = 100
	data.reward_exp = 50
	data.color_primary = Color(0.8, 0.1, 0.1)
	data.color_secondary = Color(0.5, 0.0, 0.0)
	data.quiz_category = "programming_basics"
	data.min_questions_to_defeat = 2
	data.quiz_difficulty = "easy"
	return data

static func create_spyware() -> EnemyData:
	var data := EnemyData.new()
	data.enemy_name = "Spyware"
	data.enemy_type = EnemyType.SPYWARE
	data.difficulty = DifficultyTier.MEDIUM
	data.description = "Virus yang diam-diam mencuri data. Membutuhkan pengetahuan keamanan untuk mengalahkannya."
	data.max_hp = 150
	data.attack_damage = 20
	data.defense = 5
	data.reward_score = 200
	data.reward_exp = 80
	data.color_primary = Color(0.6, 0.0, 0.8)
	data.color_secondary = Color(0.3, 0.0, 0.5)
	data.quiz_category = "cybersecurity"
	data.min_questions_to_defeat = 3
	data.quiz_difficulty = "medium"
	return data

static func create_trojan() -> EnemyData:
	var data := EnemyData.new()
	data.enemy_name = "Trojan Horse"
	data.enemy_type = EnemyType.TROJAN
	data.difficulty = DifficultyTier.HARD
	data.description = "Menyamar sebagai program baik, tapi sebenarnya berbahaya. Pertanyaan sulit tentang networking."
	data.max_hp = 200
	data.attack_damage = 25
	data.defense = 8
	data.reward_score = 350
	data.reward_exp = 120
	data.color_primary = Color(0.9, 0.6, 0.0)
	data.color_secondary = Color(0.6, 0.3, 0.0)
	data.quiz_category = "networking"
	data.min_questions_to_defeat = 4
	data.quiz_difficulty = "hard"
	return data

static func create_worm() -> EnemyData:
	var data := EnemyData.new()
	data.enemy_name = "Worm"
	data.enemy_type = EnemyType.WORM
	data.difficulty = DifficultyTier.EXPERT
	data.description = "Menyebar sendiri melalui jaringan tanpa interaksi pengguna. Memerlukan pengetahuan OS mendalam."
	data.max_hp = 250
	data.attack_damage = 30
	data.defense = 10
	data.reward_score = 500
	data.reward_exp = 180
	data.color_primary = Color(0.0, 0.7, 0.3)
	data.color_secondary = Color(0.0, 0.4, 0.15)
	data.quiz_category = "os_fundamentals"
	data.min_questions_to_defeat = 4
	data.quiz_difficulty = "hard"
	return data

static func create_ransomware() -> EnemyData:
	var data := EnemyData.new()
	data.enemy_name = "Ransomware"
	data.enemy_type = EnemyType.RANSOMWARE
	data.difficulty = DifficultyTier.BOSS
	data.description = "Boss virus yang mengenkripsi semua data dan meminta tebusan. Hanya bisa dikalahkan oleh master!"
	data.max_hp = 300
	data.attack_damage = 35
	data.defense = 15
	data.reward_score = 1000
	data.reward_exp = 300
	data.color_primary = Color(1.0, 0.0, 0.3)
	data.color_secondary = Color(0.5, 0.0, 0.15)
	data.quiz_category = "cybersecurity"
	data.min_questions_to_defeat = 5
	data.quiz_difficulty = "expert"
	data.scale_factor = 1.5
	return data
