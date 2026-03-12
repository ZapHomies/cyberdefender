extends Node

const BGM_CROSSFADE_DURATION: float = 1.0
const SFX_POOL_SIZE: int = 8
const DEFAULT_BGM_VOLUME: float = 0.7
const DEFAULT_SFX_VOLUME: float = 0.8

var _bgm_player: AudioStreamPlayer = null
var _bgm_player_next: AudioStreamPlayer = null
var _sfx_pool: Array[AudioStreamPlayer] = []
var _sfx_pool_index: int = 0

var bgm_volume: float = DEFAULT_BGM_VOLUME:
	set(value):
		bgm_volume = clampf(value, 0.0, 1.0)
		if _bgm_player:
			_bgm_player.volume_db = linear_to_db(bgm_volume)

var sfx_volume: float = DEFAULT_SFX_VOLUME:
	set(value):
		sfx_volume = clampf(value, 0.0, 1.0)

var is_muted: bool = false

const SFX := {
	"correct": "res://assets/audio/sfx/correct_answer.wav",
	"wrong": "res://assets/audio/sfx/wrong_answer.wav",
	"attack": "res://assets/audio/sfx/attack_hit.wav",
	"enemy_die": "res://assets/audio/sfx/enemy_defeated.wav",
	"button_click": "res://assets/audio/sfx/button_click.wav",
	"button_hover": "res://assets/audio/sfx/button_hover.wav",
	"level_complete": "res://assets/audio/sfx/level_complete.wav",
	"game_over": "res://assets/audio/sfx/game_over.wav",
	"damage": "res://assets/audio/sfx/player_damage.wav",
	"heal": "res://assets/audio/sfx/heal.wav",
	"notification": "res://assets/audio/sfx/notification.wav",
}

const BGM := {
	"menu": "res://assets/audio/bgm/menu_theme.ogg",
	"adventure": "res://assets/audio/bgm/adventure_theme.ogg",
	"battle": "res://assets/audio/bgm/battle_theme.ogg",
	"boss": "res://assets/audio/bgm/boss_theme.ogg",
	"game_over": "res://assets/audio/bgm/game_over_theme.ogg",
	"victory": "res://assets/audio/bgm/victory_theme.ogg",
}

func _ready() -> void:
	_setup_audio_players()
	print("[AudioManager] Initialized with %d SFX pool 🔊" % SFX_POOL_SIZE)

func play_bgm(bgm_key: String) -> void:
	if is_muted:
		return

	var path: String
	if BGM.has(bgm_key):
		path = BGM[bgm_key]
	else:
		path = bgm_key

	if not ResourceLoader.exists(path):
		print("[AudioManager] BGM file tidak ada (belum dibuat): %s" % path)
		return

	var stream := load(path) as AudioStream
	if stream == null:
		return

	if _bgm_player.playing:
		_crossfade_bgm(stream)
	else:
		_bgm_player.stream = stream
		_bgm_player.volume_db = linear_to_db(bgm_volume)
		_bgm_player.play()

func stop_bgm(fade_duration: float = BGM_CROSSFADE_DURATION) -> void:
	if not _bgm_player.playing:
		return
	var tween := create_tween()
	tween.tween_property(_bgm_player, "volume_db", -80.0, fade_duration)
	await tween.finished
	_bgm_player.stop()

func play_sfx(sfx_key: String) -> void:
	if is_muted:
		return

	var path: String
	if SFX.has(sfx_key):
		path = SFX[sfx_key]
	else:
		path = sfx_key

	if not ResourceLoader.exists(path):
		return

	var stream := load(path) as AudioStream
	if stream == null:
		return

	var player := _sfx_pool[_sfx_pool_index]
	player.stream = stream
	player.volume_db = linear_to_db(sfx_volume)
	player.play()

	_sfx_pool_index = (_sfx_pool_index + 1) % SFX_POOL_SIZE

func toggle_mute() -> void:
	is_muted = !is_muted
	if is_muted:
		_bgm_player.volume_db = -80.0
	else:
		_bgm_player.volume_db = linear_to_db(bgm_volume)

func _setup_audio_players() -> void:
	_bgm_player = AudioStreamPlayer.new()
	_bgm_player.bus = "Master"
	add_child(_bgm_player)

	_bgm_player_next = AudioStreamPlayer.new()
	_bgm_player_next.bus = "Master"
	add_child(_bgm_player_next)

	for i in SFX_POOL_SIZE:
		var sfx_player := AudioStreamPlayer.new()
		sfx_player.bus = "Master"
		add_child(sfx_player)
		_sfx_pool.append(sfx_player)

func _crossfade_bgm(new_stream: AudioStream) -> void:
	_bgm_player_next.stream = new_stream
	_bgm_player_next.volume_db = -80.0
	_bgm_player_next.play()

	var tween := create_tween()
	tween.set_parallel(true)
	tween.tween_property(_bgm_player, "volume_db", -80.0, BGM_CROSSFADE_DURATION)
	tween.tween_property(_bgm_player_next, "volume_db",
		linear_to_db(bgm_volume), BGM_CROSSFADE_DURATION)

	await tween.finished

	_bgm_player.stop()

	var temp := _bgm_player
	_bgm_player = _bgm_player_next
	_bgm_player_next = temp
