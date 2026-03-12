extends RefCounted
class_name AttackSystem

enum AttackType {
	FIREWALL_BLAST,     # Serangan firewall — damage normal
	ANTIVIRUS_SCAN,     # Scan & destroy — damage tinggi, bonus crit
	ENCRYPTION_SHIELD   # Shield + counter — damage medium + heal player
}

const ATTACKS: Dictionary = {
	AttackType.FIREWALL_BLAST: {
		"name": "🔥 Firewall Blast",
		"description": "Tembakan energi firewall yang membakar virus!",
		"damage_multiplier": 1.0,
		"color": Color(1.0, 0.4, 0.0),
		"heal_player": 0,
		"crit_chance": 0.1,
	},
	AttackType.ANTIVIRUS_SCAN: {
		"name": "🔍 Antivirus Scan",
		"description": "Scan mendalam yang menghancurkan kode virus!",
		"damage_multiplier": 1.3,
		"color": Color(0.0, 0.8, 1.0),
		"heal_player": 0,
		"crit_chance": 0.25,
	},
	AttackType.ENCRYPTION_SHIELD: {
		"name": "🛡️ Encryption Shield",
		"description": "Perisai enkripsi yang memantulkan serangan!",
		"damage_multiplier": 0.8,
		"color": Color(0.0, 1.0, 0.4),
		"heal_player": 10,
		"crit_chance": 0.05,
	},
}

static func calculate_damage(
	attack_type: AttackType,
	base_damage: int,
	attacker_level: int = 1
) -> Dictionary:
	var attack_data: Dictionary = ATTACKS[attack_type]
	var multiplier: float = attack_data["damage_multiplier"]
	var crit_chance: float = attack_data["crit_chance"]

	var damage := int(base_damage * multiplier)

	damage += attacker_level * 2

	var is_critical := randf() < crit_chance
	if is_critical:
		damage = int(damage * 1.5)

	return {
		"damage": damage,
		"is_critical": is_critical,
		"attack_name": attack_data["name"],
		"color": attack_data["color"],
		"heal_amount": attack_data["heal_player"],
	}

static func get_attack_options() -> Array[Dictionary]:
	var options: Array[Dictionary] = []
	for type in AttackType.values():
		var data: Dictionary = ATTACKS[type].duplicate()
		data["type"] = type
		options.append(data)
	return options

static func get_attack_name(attack_type: AttackType) -> String:
	return ATTACKS[attack_type]["name"]

static func get_attack_description(attack_type: AttackType) -> String:
	return ATTACKS[attack_type]["description"]
