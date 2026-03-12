## ============================================================================
## game_world_setup.gd - ONE-TIME GAME WORLD CONFIGURATOR
## ============================================================================
## Jalankan script ini SEKALI di Godot Editor untuk auto-assign semua
## SpriteFrames ke AnimatedSprite2D node di game_world.tscn
##
## Cara: Script → Open → Run (▶)
## ============================================================================
@tool
extends EditorScript

const GUARDIAN_FRAMES  := "res://assets/sprites/characters/guardian/guardian_frames.tres"
const ENEMY_DIRS := {
	"malware":    "res://assets/sprites/characters/enemies/malware/malware_frames.tres",
	"spyware":    "res://assets/sprites/characters/enemies/spyware/spyware_frames.tres",
	"trojan":     "res://assets/sprites/characters/enemies/trojan/trojan_frames.tres",
	"worm":       "res://assets/sprites/characters/enemies/worm/worm_frames.tres",
	"ransomware": "res://assets/sprites/characters/enemies/ransomware/ransomware_frames.tres",
}
const BG_PATH := "res://assets/sprites/backgrounds/bg_network.png"


func _run() -> void:
	print("🔧 [GameSetup] Setting up game world...")
	_patch_game_world()
	_patch_enemy_scenes()
	print("✅ [GameSetup] Done! Reload project lalu tekan F5.")


func _patch_game_world() -> void:
	var scene := load("res://scenes/game_world.tscn") as PackedScene
	if scene == null:
		push_error("game_world.tscn tidak ditemukan!")
		return
	var root := scene.instantiate()

	# === Assign Guardian SpriteFrames ===
	var player_sprite := root.get_node_or_null("Player/AnimatedSprite2D") as AnimatedSprite2D
	if player_sprite and ResourceLoader.exists(GUARDIAN_FRAMES):
		player_sprite.sprite_frames = load(GUARDIAN_FRAMES) as SpriteFrames
		player_sprite.animation = "idle"
		player_sprite.scale = Vector2(3.0, 3.0)
		print("  ✔ Guardian sprite assigned")

	# === Assign Background ===
	var parallax := root.get_node_or_null("ParallaxBackground") as ParallaxBackground
	if parallax:
		_setup_parallax(parallax)
		print("  ✔ Parallax background configured")

	# === Save packed scene ===
	var packed := PackedScene.new()
	packed.pack(root)
	ResourceSaver.save(packed, "res://scenes/game_world.tscn")
	root.queue_free()
	print("  ✔ game_world.tscn saved")


func _setup_parallax(parallax: ParallaxBackground) -> void:
	# Clear existing layers
	for child in parallax.get_children():
		child.queue_free()

	# Layer 1: Far background
	var layer1 := ParallaxLayer.new()
	layer1.name = "BackgroundFar"
	layer1.motion_scale = Vector2(0.1, 0.0)
	parallax.add_child(layer1)

	var bg_sprite := Sprite2D.new()
	bg_sprite.name = "BGSprite"
	if ResourceLoader.exists(BG_PATH):
		bg_sprite.texture = load(BG_PATH) as Texture2D
	else:
		# Fallback: solid colored rectangle
		var img := Image.create(1920, 1080, false, Image.FORMAT_RGB8)
		img.fill(Color(0.02, 0.04, 0.1))
		bg_sprite.texture = ImageTexture.create_from_image(img)
	bg_sprite.position = Vector2(960, 540)
	bg_sprite.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR
	layer1.add_child(bg_sprite)


func _patch_enemy_scenes() -> void:
	for ename in ENEMY_DIRS:
		var scene_path := "res://scenes/enemies/%s.tscn" % ename
		var frames_path: String = ENEMY_DIRS[ename]
		if not ResourceLoader.exists(scene_path):
			continue
		var scene := load(scene_path) as PackedScene
		var root := scene.instantiate()
		var sprite := root.get_node_or_null("AnimatedSprite2D") as AnimatedSprite2D
		if sprite and ResourceLoader.exists(frames_path):
			sprite.sprite_frames = load(frames_path) as SpriteFrames
			sprite.animation = "idle"
			sprite.scale = Vector2(2.5, 2.5)
		var packed := PackedScene.new()
		packed.pack(root)
		ResourceSaver.save(packed, scene_path)
		root.queue_free()
	print("  ✔ Enemy scenes patched: %d enemies" % ENEMY_DIRS.size())
