## ============================================================================
## sprite_setup.gd - Auto Sprite Configurator  
## ============================================================================
## Script ini mengatur AnimatedSprite2D untuk Player dan Enemy
## menggunakan texture placeholder yang sudah dibuat oleh asset_generator.gd
##
## Cara pakai: Tools → Execute Script → sprite_setup.gd
## ============================================================================
@tool
extends EditorScript


func _run() -> void:
	print("🎭 [SpriteSetup] Mengatur AnimatedSprite2D untuk semua karakter...")

	_setup_guardian_sprite()
	_setup_enemy_sprites()

	print("✅ [SpriteSetup] Setup selesai! Reload scene di Godot Editor.")


# ============================================================
# GUARDIAN
# ============================================================

func _setup_guardian_sprite() -> void:
	var frames := SpriteFrames.new()

	var animations := {
		"idle":    ["res://assets/sprites/characters/guardian/guardian_idle.png"],
		"run":     ["res://assets/sprites/characters/guardian/guardian_run.png"],
		"attack":  ["res://assets/sprites/characters/guardian/guardian_attack.png"],
		"hurt":    ["res://assets/sprites/characters/guardian/guardian_hurt.png"],
		"death":   ["res://assets/sprites/characters/guardian/guardian_death.png"],
		"victory": ["res://assets/sprites/characters/guardian/guardian_victory.png"],
	}

	frames.remove_animation("default")

	for anim_name in animations:
		frames.add_animation(anim_name)
		frames.set_animation_loop(anim_name, anim_name in ["idle", "run"])
		frames.set_animation_speed(anim_name, 8.0)

		var paths: Array = animations[anim_name]
		for path in paths:
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				if tex:
					frames.add_frame(anim_name, tex)
			else:
				# Buat placeholder texture 128x128
				var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
				img.fill(_get_guardian_placeholder_color(anim_name))
				var tex := ImageTexture.create_from_image(img)
				frames.add_frame(anim_name, tex)

	var save_path := "res://assets/sprites/characters/guardian/guardian_frames.tres"
	ResourceSaver.save(frames, save_path)
	print("  ✔ Guardian SpriteFrames saved: %s" % save_path)


func _get_guardian_placeholder_color(anim: String) -> Color:
	match anim:
		"idle":    return Color(0.0, 0.5, 0.8, 0.9)
		"run":     return Color(0.0, 0.7, 0.9, 0.9)
		"attack":  return Color(0.0, 1.0, 0.6, 0.9)
		"hurt":    return Color(1.0, 0.3, 0.3, 0.9)
		"death":   return Color(0.3, 0.0, 0.0, 0.7)
		"victory": return Color(1.0, 0.9, 0.0, 0.9)
	return Color(0.5, 0.5, 0.5, 0.9)


# ============================================================
# ENEMIES
# ============================================================

func _setup_enemy_sprites() -> void:
	var enemy_configs := {
		"malware":    {"color": Color(1.0, 0.1, 0.1), "dir": "res://assets/sprites/characters/enemies/malware/"},
		"spyware":    {"color": Color(0.7, 0.0, 1.0), "dir": "res://assets/sprites/characters/enemies/spyware/"},
		"trojan":     {"color": Color(0.8, 0.5, 0.0), "dir": "res://assets/sprites/characters/enemies/trojan/"},
		"worm":       {"color": Color(0.5, 1.0, 0.0), "dir": "res://assets/sprites/characters/enemies/worm/"},
		"ransomware": {"color": Color(1.0, 0.0, 0.5), "dir": "res://assets/sprites/characters/enemies/ransomware/"},
	}

	for ename in enemy_configs:
		var cfg: Dictionary = enemy_configs[ename]
		var base_color: Color = cfg["color"]
		var sprite_dir: String = cfg["dir"]
		var ename_str: String = str(ename)

		var frames := SpriteFrames.new()
		frames.remove_animation("default")

		var anims := ["idle", "attack", "hurt", "death"]
		for anim in anims:
			frames.add_animation(anim)
			frames.set_animation_loop(anim, anim == "idle")
			frames.set_animation_speed(anim, 6.0)

			var path := sprite_dir + ename_str + "_" + str(anim) + ".png"
			if ResourceLoader.exists(path):
				var tex := load(path) as Texture2D
				if tex:
					frames.add_frame(anim, tex)
			else:
				# Placeholder berwarna sesuai enemy
				var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
				var anim_str: String = str(anim)
				var final_color := base_color if anim_str != "hurt" else Color.WHITE
				img.fill(final_color)
				# Gambar mata sederhana
				for px in range(45, 55):
					img.set_pixel(px, 50, Color.BLACK)
					img.set_pixel(px, 55, Color.BLACK)
				for px in range(73, 83):
					img.set_pixel(px, 50, Color.BLACK)
					img.set_pixel(px, 55, Color.BLACK)
				var tex := ImageTexture.create_from_image(img)
				frames.add_frame(anim, tex)

		var save_path := sprite_dir + ename_str + "_frames.tres"
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(sprite_dir))
		ResourceSaver.save(frames, save_path)

	print("  ✔ Enemy SpriteFrames: 5 enemies selesai")


# ============================================================
# BACKGROUNDS
# ============================================================

func _setup_backgrounds() -> void:
	var bg_configs := {
		"bg_network":    Color(0.0, 0.8, 0.6),
		"bg_datacenter": Color(0.5, 0.0, 1.0),
		"bg_fortress":   Color(1.0, 0.2, 0.0),
	}

	for bg_name in bg_configs:
		var path := "res://assets/sprites/backgrounds/" + str(bg_name) + ".png"
		if not ResourceLoader.exists(path):
			var img := Image.create(1920, 1080, false, Image.FORMAT_RGB8)
			var accent: Color = bg_configs[bg_name]
			img.fill(Color(0.02, 0.03, 0.06))
			# Grid
			for x in range(0, 1920, 60):
				for y in range(0, 1080):
					img.set_pixel(x, y, Color(accent.r * 0.08, accent.g * 0.08, accent.b * 0.08))
			for y in range(0, 1080, 60):
				for x in range(0, 1920):
					img.set_pixel(x, y, Color(accent.r * 0.08, accent.g * 0.08, accent.b * 0.08))
			# Ground
			for y in range(900, 1080):
				for x in range(0, 1920):
					img.set_pixel(x, y, Color(accent.r * 0.12, accent.g * 0.12, accent.b * 0.12))
			var full_path := ProjectSettings.globalize_path(path)
			DirAccess.make_dir_recursive_absolute(full_path.get_base_dir())
			img.save_png(full_path)

	print("  ✔ Backgrounds: 3 textures")
