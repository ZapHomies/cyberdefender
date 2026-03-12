## ============================================================================
## asset_generator.gd - Procedural Asset Generator
## ============================================================================
## Script ini membuat texture placeholder secara PROCEDURAL di Godot
## tanpa perlu file eksternal. Digunakan saat sprite asli belum tersedia.
##
## Cara pakai: Attach ke Node, jalankan sekali, lalu hapus/nonaktifkan.
## ============================================================================
@tool
extends EditorScript


func _run() -> void:
	print("🎨 [AssetGen] Mulai generate placeholder textures...")
	_gen_guardian_frames()
	_gen_enemy_frames()
	_gen_ui_elements()
	_gen_backgrounds()
	print("✅ [AssetGen] Semua placeholder texture selesai dibuat!")


# ============================================================
# GUARDIAN SPRITES
# ============================================================

func _gen_guardian_frames() -> void:
	var dir := "res://assets/sprites/characters/guardian/"
	var frames := {
		"guardian_idle":    _draw_guardian(Color(0.0, 0.9, 1.0), false),
		"guardian_run":     _draw_guardian(Color(0.0, 0.9, 1.0), true),
		"guardian_attack":  _draw_guardian_attack(),
		"guardian_hurt":    _draw_guardian(Color(1.0, 0.3, 0.3), false),
		"guardian_death":   _draw_guardian_death(),
		"guardian_victory": _draw_guardian_victory(),
	}
	_save_textures(dir, frames)
	print("  ✔ Guardian sprites: %d files" % frames.size())


func _draw_guardian(accent: Color, _running: bool) -> Image:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))

	# Body (dark blue armor)
	_draw_rect_on_img(img, Rect2i(44, 32, 40, 56), Color(0.08, 0.1, 0.25))

	# Helmet
	_draw_rect_on_img(img, Rect2i(42, 18, 44, 32), Color(0.06, 0.08, 0.2))

	# Visor glow (cyan)
	_draw_rect_on_img(img, Rect2i(48, 26, 32, 8), accent)

	# Arms
	_draw_rect_on_img(img, Rect2i(28, 36, 16, 36), Color(0.08, 0.1, 0.25))
	_draw_rect_on_img(img, Rect2i(84, 36, 16, 36), Color(0.08, 0.1, 0.25))

	# Legs
	_draw_rect_on_img(img, Rect2i(44, 88, 16, 32), Color(0.06, 0.08, 0.2))
	_draw_rect_on_img(img, Rect2i(68, 88, 16, 32), Color(0.06, 0.08, 0.2))

	# Armor outline/glow
	_draw_border(img, Rect2i(44, 32, 40, 56), accent, 1)
	_draw_border(img, Rect2i(42, 18, 44, 32), accent, 1)

	# Sword (right hand)
	_draw_rect_on_img(img, Rect2i(96, 28, 6, 50), Color(0.0, 1.0, 0.9, 0.9))

	# Shield left hand
	_draw_rect_on_img(img, Rect2i(16, 34, 14, 24), Color(0.1, 0.2, 0.4))
	_draw_border(img, Rect2i(16, 34, 14, 24), accent, 1)

	return img


func _draw_guardian_attack() -> Image:
	var img := _draw_guardian(Color(0.0, 0.9, 1.0), false)
	# Add sword swing effect (horizontal line)
	for x in range(60, 120):
		for y in range(40, 46):
			img.set_pixel(x, y, Color(0.0, 1.0, 0.9, 0.7))
	return img


func _draw_guardian_death() -> Image:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Fallen guardian (horizontal)
	_draw_rect_on_img(img, Rect2i(10, 80, 108, 28), Color(0.06, 0.08, 0.15, 0.7))
	_draw_rect_on_img(img, Rect2i(10, 80, 108, 28), Color(1.0, 0.1, 0.1, 0.2))
	return img


func _draw_guardian_victory() -> Image:
	var img := _draw_guardian(Color(1.0, 0.9, 0.0), false)
	# Add sparkles
	for i in 8:
		var x := randi() % 120 + 4
		var y := randi() % 60 + 4
		img.set_pixel(x, y, Color(1.0, 1.0, 0.0, 0.9))
	return img


# ============================================================
# ENEMY SPRITES
# ============================================================

func _gen_enemy_frames() -> void:
	var enemies := {
		"malware":    {"color": Color(1.0, 0.1, 0.1), "dir": "res://assets/sprites/characters/enemies/malware/"},
		"spyware":    {"color": Color(0.7, 0.0, 1.0), "dir": "res://assets/sprites/characters/enemies/spyware/"},
		"trojan":     {"color": Color(0.8, 0.5, 0.0), "dir": "res://assets/sprites/characters/enemies/trojan/"},
		"worm":       {"color": Color(0.5, 1.0, 0.0), "dir": "res://assets/sprites/characters/enemies/worm/"},
		"ransomware": {"color": Color(1.0, 0.0, 0.5), "dir": "res://assets/sprites/characters/enemies/ransomware/"},
	}

	for ename in enemies:
		var data: Dictionary = enemies[ename]
		var c: Color = data["color"]
		var d: String = data["dir"]
		var ename_str: String = str(ename)
		var frames: Dictionary = {
			ename_str + "_idle":   _draw_enemy_blob(c, 1.0),
			ename_str + "_attack": _draw_enemy_blob(c, 1.3),
			ename_str + "_hurt":   _draw_enemy_blob(Color(1.0, 1.0, 1.0), 0.9),
			ename_str + "_death":  _draw_enemy_explode(c),
		}
		_save_textures(d, frames)
	print("  ✔ Enemy sprites: 5 enemies x 4 frames")


func _draw_enemy_blob(color: Color, scale_factor: float) -> Image:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var cx := 64
	var cy := 70
	var r := int(38 * scale_factor)

	# Main body ellipse
	for x in range(cx - r, cx + r):
		for y in range(cy - int(r * 0.8), cy + int(r * 0.7)):
			var dx := float(x - cx) / r
			var dy := float(y - cy) / (r * 0.75)
			if dx * dx + dy * dy <= 1.0:
				var edge_factor := 1.0 - (dx * dx + dy * dy)
				var px_color := Color(
					color.r * (0.5 + edge_factor * 0.5),
					color.g * (0.5 + edge_factor * 0.5),
					color.b * (0.5 + edge_factor * 0.5),
					0.9
				)
				img.set_pixel(x, y, px_color)

	# Eyes (white circles)
	_draw_rect_on_img(img, Rect2i(cx - 18, cy - 18, 10, 10), Color.WHITE)
	_draw_rect_on_img(img, Rect2i(cx + 8,  cy - 18, 10, 10), Color.WHITE)
	# Pupils (dark)
	_draw_rect_on_img(img, Rect2i(cx - 15, cy - 15, 5, 5), Color(0.05, 0.0, 0.0))
	_draw_rect_on_img(img, Rect2i(cx + 11, cy - 15, 5, 5), Color(0.05, 0.0, 0.0))
	# Angry mouth
	for x in range(cx - 12, cx + 12):
		img.set_pixel(x, cy + 8, Color(0.1, 0.0, 0.0, 0.9))

	# Glow outline
	for i in range(-1, 2):
		for j in range(-1, 2):
			if i == 0 and j == 0:
				continue
			for x in range(cx - r, cx + r):
				for y in range(cy - int(r * 0.8), cy + int(r * 0.7)):
					if x + i >= 0 and x + i < 128 and y + j >= 0 and y + j < 128:
						var curr := img.get_pixel(x, y)
						var next_px := img.get_pixel(x + i, y + j)
						if curr.a > 0.5 and next_px.a < 0.1:
							img.set_pixel(x + i, y + j, Color(color.r, color.g, color.b, 0.4))

	return img


func _draw_enemy_explode(color: Color) -> Image:
	var img := Image.create(128, 128, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	# Explosion particles
	for i in 20:
		var x := randi() % 110 + 9
		var y := randi() % 110 + 9
		var sz := randi() % 6 + 2
		_draw_rect_on_img(img, Rect2i(x, y, sz, sz), Color(color.r, color.g, color.b, 0.6 + randf() * 0.4))
	return img


# ============================================================
# UI ELEMENTS
# ============================================================

func _gen_ui_elements() -> void:
	var dir := "res://assets/sprites/ui/"

	# Health bar background
	var hb_bg := Image.create(300, 30, false, Image.FORMAT_RGBA8)
	hb_bg.fill(Color(0.05, 0.05, 0.1, 0.9))
	_draw_border(hb_bg, Rect2i(0, 0, 300, 30), Color(0.0, 0.7, 0.8, 0.5), 1)

	# Health bar fill (green → red gradient)
	var hb_fill := Image.create(300, 30, false, Image.FORMAT_RGBA8)
	for x in 300:
		var t := float(x) / 299.0
		var col := Color(t, 1.0 - t, 0.0, 0.9)
		for y in 30:
			hb_fill.set_pixel(x, y, col)

	# Icon - Shield
	var shield_icon := _draw_shield_icon()

	# Game icon (256x256)
	var icon := _draw_game_icon()

	_save_textures(dir, {
		"health_bar_bg": hb_bg,
		"health_bar_fill": hb_fill,
		"icon_shield": shield_icon,
		"icon": icon,
	})
	print("  ✔ UI elements: 4 textures")


func _draw_shield_icon() -> Image:
	var img := Image.create(64, 64, false, Image.FORMAT_RGBA8)
	img.fill(Color(0, 0, 0, 0))
	var c := Color(0.0, 0.9, 1.0)
	# Shield shape
	for y in range(8, 52):
		var width: int
		if y < 32:
			width = int(28 + float(y - 8) / 24.0 * 4)
		else:
			width = int(32 - float(y - 32) / 20.0 * 28)
		var cx := 32
		_draw_rect_on_img(img, Rect2i(cx - width, y, width * 2, 1), Color(0.08, 0.12, 0.25))
		img.set_pixel(cx - width, y, c)
		img.set_pixel(cx + width - 1, y, c)
	# Circuit pattern inside
	for x in range(24, 40):
		img.set_pixel(x, 28, Color(c.r, c.g, c.b, 0.5))
	for y in range(20, 36):
		img.set_pixel(32, y, Color(c.r, c.g, c.b, 0.5))
	return img


func _draw_game_icon() -> Image:
	var img := Image.create(256, 256, false, Image.FORMAT_RGBA8)
	img.fill(Color(0.02, 0.04, 0.1))

	var c := Color(0.0, 0.9, 1.0)

	# Shield outline
	_draw_rect_on_img(img, Rect2i(68, 32, 120, 192), Color(0.06, 0.1, 0.2))
	for i in range(0, 120, 12):
		_draw_rect_on_img(img, Rect2i(68, 32 + i, 120, 1), Color(c.r, c.g, c.b, 0.08))
	_draw_border(img, Rect2i(68, 32, 120, 192), c, 2)

	# Cyber cross in shield
	_draw_rect_on_img(img, Rect2i(120, 80, 16, 96), c)
	_draw_rect_on_img(img, Rect2i(88, 112, 80, 16), c)

	return img


# ============================================================
# BACKGROUNDS
# ============================================================

func _gen_backgrounds() -> void:
	var dir := "res://assets/sprites/backgrounds/"
	var bgs := {
		"bg_network":    _gen_bg(Color(0.01, 0.03, 0.08), Color(0.0, 0.8, 0.6)),
		"bg_datacenter": _gen_bg(Color(0.02, 0.02, 0.06), Color(0.5, 0.0, 1.0)),
		"bg_fortress":   _gen_bg(Color(0.05, 0.02, 0.02), Color(1.0, 0.2, 0.0)),
	}
	_save_textures(dir, bgs)
	print("  ✔ Backgrounds: %d textures" % bgs.size())


func _gen_bg(base: Color, accent: Color) -> Image:
	# Use smaller size for placeholder (scale up in Godot)
	var img := Image.create(480, 270, false, Image.FORMAT_RGBA8)
	img.fill(base)

	# Horizontal scan lines
	for y in range(0, 270, 4):
		for x in 480:
			var curr := img.get_pixel(x, y)
			img.set_pixel(x, y, Color(curr.r + 0.01, curr.g + 0.01, curr.b + 0.01))

	# Circuit grid
	for x in range(0, 480, 30):
		for y in 270:
			img.set_pixel(x, y, Color(accent.r, accent.g, accent.b, 0.06))
	for y in range(0, 270, 30):
		for x in 480:
			img.set_pixel(x, y, Color(accent.r, accent.g, accent.b, 0.06))

	# Node dots at intersections
	for xi in range(0, 480, 30):
		for yi in range(0, 270, 30):
			_draw_rect_on_img(img, Rect2i(xi - 2, yi - 2, 4, 4),
				Color(accent.r, accent.g, accent.b, 0.25))

	# Ground platform
	for y in range(220, 270):
		for x in 480:
			var t := float(y - 220) / 50.0
			img.set_pixel(x, y, Color(
				base.r + accent.r * 0.1 * t,
				base.g + accent.g * 0.1 * t,
				base.b + accent.b * 0.1 * t
			))

	# Ground edge line
	for x in 480:
		img.set_pixel(x, 220, Color(accent.r, accent.g, accent.b, 0.5))

	return img


# ============================================================
# UTILITIES
# ============================================================

func _draw_rect_on_img(img: Image, rect: Rect2i, color: Color) -> void:
	for x in range(rect.position.x, rect.position.x + rect.size.x):
		for y in range(rect.position.y, rect.position.y + rect.size.y):
			if x >= 0 and x < img.get_width() and y >= 0 and y < img.get_height():
				img.set_pixel(x, y, color)


func _draw_border(img: Image, rect: Rect2i, color: Color, thickness: int) -> void:
	for t in thickness:
		for x in range(rect.position.x + t, rect.position.x + rect.size.x - t):
			img.set_pixel(x, rect.position.y + t, color)
			img.set_pixel(x, rect.position.y + rect.size.y - 1 - t, color)
		for y in range(rect.position.y + t, rect.position.y + rect.size.y - t):
			img.set_pixel(rect.position.x + t, y, color)
			img.set_pixel(rect.position.x + rect.size.x - 1 - t, y, color)


func _save_textures(dir: String, textures: Dictionary) -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(dir))
	for tex_key in textures:
		var img: Image = textures[tex_key]
		var path: String = dir + str(tex_key) + ".png"
		var err: Error = img.save_png(ProjectSettings.globalize_path(path))
		if err != OK:
			push_error("  ✗ Gagal simpan: %s (Error %d)" % [path, err])
