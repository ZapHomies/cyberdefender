extends Node
class_name PlayerAnimationController

const ANIM_IDLE := "idle"
const ANIM_RUN := "run"
const ANIM_ATTACK := "attack"
const ANIM_HURT := "hurt"
const ANIM_DEATH := "death"
const ANIM_VICTORY := "victory"

var _animated_sprite: AnimatedSprite2D = null
var _current_anim: String = ANIM_IDLE
var _is_locked: bool = false  # Lock animasi saat animasi penting sedang jalan

func setup(animated_sprite: AnimatedSprite2D) -> void:
	_animated_sprite = animated_sprite
	if _animated_sprite:
		_animated_sprite.animation_finished.connect(_on_animation_finished)
		play(ANIM_IDLE)

func play(anim_name: String, force: bool = false) -> void:
	if _animated_sprite == null:
		return
	if _is_locked and not force:
		return
	if _current_anim == anim_name and not force:
		return

	_current_anim = anim_name

	if _animated_sprite.sprite_frames and \
	   _animated_sprite.sprite_frames.has_animation(anim_name):
		_animated_sprite.play(anim_name)
	else:
		if _animated_sprite.sprite_frames and \
		   _animated_sprite.sprite_frames.has_animation(ANIM_IDLE):
			_animated_sprite.play(ANIM_IDLE)

func play_attack() -> void:
	_is_locked = true
	play(ANIM_ATTACK, true)

func play_hurt() -> void:
	_is_locked = true
	play(ANIM_HURT, true)

func play_death() -> void:
	_is_locked = true
	play(ANIM_DEATH, true)

func play_victory() -> void:
	_is_locked = true
	play(ANIM_VICTORY, true)

func set_facing_right(facing_right: bool) -> void:
	if _animated_sprite:
		_animated_sprite.flip_h = not facing_right

func get_current_animation() -> String:
	return _current_anim

func is_locked() -> bool:
	return _is_locked

func _on_animation_finished() -> void:
	if _current_anim in [ANIM_ATTACK, ANIM_HURT, ANIM_VICTORY]:
		_is_locked = false
		play(ANIM_IDLE)
