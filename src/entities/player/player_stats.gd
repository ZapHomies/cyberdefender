extends Resource
class_name PlayerStats

@export var character_name: String = "Cyber Guardian"
@export var max_hp: int = 100
@export var attack_power: int = 25
@export var defense: int = 10
@export var move_speed: float = 300.0
@export var sprite_path: String = "res://assets/sprites/characters/guardian.png"

@export var level: int = 1
@export var experience: int = 0
@export var exp_to_next_level: int = 100

func can_level_up() -> bool:
	return experience >= exp_to_next_level

func level_up() -> void:
	if not can_level_up():
		return
	experience -= exp_to_next_level
	level += 1
	max_hp += 10
	attack_power += 3
	defense += 2
	exp_to_next_level = int(exp_to_next_level * 1.5)

static func create_default() -> PlayerStats:
	var stats := PlayerStats.new()
	stats.character_name = "Cyber Guardian"
	stats.max_hp = 100
	stats.attack_power = 25
	stats.defense = 10
	stats.move_speed = 300.0
	return stats
