extends Node

## Global audio. Two looping channels (music + ambience) that crossfade, plus fire-and-forget
## SFX. Autoloaded as `AudioDirector`, so any script can call AudioDirector.play_music(...) etc.

const TRACKS := {
	"theme": "res://assets/audio/theme.mp3",
	"rain": "res://assets/audio/ambience.mp3",
}

const SFX := {
	"lantern": "res://assets/audio/sfx_lantern.mp3",
	"confirm": "res://assets/audio/sfx_confirm.mp3",
	"success": "res://assets/audio/sfx_success.mp3",
	"fail": "res://assets/audio/sfx_fail.mp3",
	# Wake-the-Lantern cues — aliased to existing files for now.
	"breath_in": "res://assets/audio/sfx_lantern.mp3",
	"drink": "res://assets/audio/sfx_success.mp3",
	"drink_off": "res://assets/audio/sfx_fail.mp3",
	"straight_warn": "res://assets/audio/sfx_fail.mp3",
	"gutter": "res://assets/audio/sfx_fail.mp3",
}

const MUSIC_DB := -9.0
const AMBIENCE_DB := -17.0
const SFX_DB := -5.0
const SILENT_DB := -45.0

var music: AudioStreamPlayer
var ambience: AudioStreamPlayer
var _cache: Dictionary = {}
var _sfx_volume := 1.0

func _ready() -> void:
	music = AudioStreamPlayer.new()
	add_child(music)
	ambience = AudioStreamPlayer.new()
	add_child(ambience)

func _stream(path: String, do_loop: bool) -> AudioStream:
	if not _cache.has(path):
		var s: Variant = load(path)
		if s != null:
			s.set("loop", do_loop)
		_cache[path] = s
	return _cache[path]

func play_music(key: String, fade := 1.4) -> void:
	_play_channel(music, String(TRACKS.get(key, "")), _scaled_db(MUSIC_DB, _vol("music_volume"), _muted()), fade)

func play_ambience(key: String, fade := 2.0) -> void:
	_play_channel(ambience, String(TRACKS.get(key, "")), _scaled_db(AMBIENCE_DB, _vol("ambience_volume"), _muted()), fade)

## Re-derive the channels' volume_db from GameState.settings. Call in Main._ready() after
## load_game(), and live on every Settings slider change.
func apply_volumes() -> void:
	_sfx_volume = _vol("sfx_volume")
	var muted := _muted()
	music.volume_db = _scaled_db(MUSIC_DB, _vol("music_volume"), muted)
	ambience.volume_db = _scaled_db(AMBIENCE_DB, _vol("ambience_volume"), muted)

func _scaled_db(base_db: float, vol: float, muted: bool) -> float:
	return SILENT_DB if (muted or vol <= 0.001) else base_db + linear_to_db(vol)

func _muted() -> bool:
	return bool(GameState.settings.get("muted", false))

func _vol(key: String) -> float:
	return float(GameState.settings.get(key, 1.0))

func stop_music(fade := 1.2) -> void:
	_fade_out(music, fade)

func stop_ambience(fade := 1.5) -> void:
	_fade_out(ambience, fade)

func play_sfx(key: String) -> void:
	var path := String(SFX.get(key, ""))
	if path.is_empty():
		return
	var stream := _stream(path, false)
	if stream == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = stream
	p.volume_db = SILENT_DB if _muted() else SFX_DB + linear_to_db(maxf(_sfx_volume, 0.0001))
	add_child(p)
	p.finished.connect(p.queue_free)
	p.play()

func _play_channel(player: AudioStreamPlayer, path: String, target_db: float, fade: float) -> void:
	if path.is_empty():
		return
	var stream := _stream(path, true)
	if player.stream == stream and player.playing:
		return
	player.stream = stream
	player.volume_db = SILENT_DB
	player.play()
	var tw := create_tween()
	tw.tween_property(player, "volume_db", target_db, fade)

func _fade_out(player: AudioStreamPlayer, fade: float) -> void:
	if not player.playing:
		return
	var tw := create_tween()
	tw.tween_property(player, "volume_db", SILENT_DB, fade)
	tw.tween_callback(player.stop)
