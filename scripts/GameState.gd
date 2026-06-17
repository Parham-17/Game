extends Node

signal state_changed
signal chapter_completed(chapter_id: String, choice_id: String)

const SAVE_PATH := "user://ashes_of_the_heartline_save.json"
const STARTING_CHAPTER := "prologue_01"

var fate: Dictionary = {
	"mercy": 0,
	"truth": 0,
	"survival": 0
}

var unlocked_chapters: Dictionary = {
	STARTING_CHAPTER: true
}

var completed_chapters: Dictionary = {}
var decisions: Dictionary = {}
var flags: Dictionary = {}

const DEFAULT_SETTINGS := {
	"music_volume": 0.8,
	"ambience_volume": 0.8,
	"sfx_volume": 0.9,
	"muted": false,
	"text_speed": 1.0,
}
var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)

func reset_game() -> void:
	fate = {
		"mercy": 0,
		"truth": 0,
		"survival": 0
	}
	unlocked_chapters = {
		STARTING_CHAPTER: true
	}
	completed_chapters = {}
	decisions = {}
	flags = {}
	save_game()
	state_changed.emit()

func is_chapter_unlocked(chapter_id: String) -> bool:
	return unlocked_chapters.has(chapter_id)

func is_chapter_completed(chapter_id: String) -> bool:
	return completed_chapters.has(chapter_id)

func complete_chapter(chapter_id: String, choice_id: String, effects: Dictionary) -> void:
	if completed_chapters.has(chapter_id):
		return

	completed_chapters[chapter_id] = true
	decisions[chapter_id] = choice_id
	_apply_effects(effects)
	save_game()
	chapter_completed.emit(chapter_id, choice_id)
	state_changed.emit()

func dominant_fate() -> String:
	var result: String = "mercy"
	var best_score: int = -999
	for key in fate.keys():
		if int(fate[key]) > best_score:
			best_score = int(fate[key])
			result = key
	return result

func fate_label() -> String:
	match dominant_fate():
		"mercy":
			return "Protector"
		"truth":
			return "Witness"
		"survival":
			return "Survivor"
		_:
			return "Unwritten"

func has_save() -> bool:
	return FileAccess.file_exists(SAVE_PATH)

func has_progress() -> bool:
	if bool(flags.get("seen_intro", false)):
		return true
	if not completed_chapters.is_empty():
		return true
	if not decisions.is_empty():
		return true
	return unlocked_chapters.size() > 1

func has_started_chapters() -> bool:
	return not completed_chapters.is_empty() or unlocked_chapters.size() > 1

func set_volume(channel: String, value: float) -> void:
	var key := channel + "_volume"
	if settings.has(key):
		settings[key] = clampf(value, 0.0, 1.0)

func set_muted(value: bool) -> void:
	settings["muted"] = value
	save_settings()

func set_text_speed(value: float) -> void:
	settings["text_speed"] = maxf(0.0, value)
	save_settings()

func get_text_speed() -> float:
	return float(settings.get("text_speed", 1.0))

func reset_settings() -> void:
	settings = DEFAULT_SETTINGS.duplicate(true)
	save_settings()

func save_settings() -> void:
	save_game()

func save_game() -> void:
	var data: Dictionary = {
		"fate": fate,
		"unlocked_chapters": unlocked_chapters.keys(),
		"completed_chapters": completed_chapters.keys(),
		"decisions": decisions,
		"flags": flags,
		"settings": settings
	}
	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.WRITE)
	if file == null:
		push_warning("Could not write save file.")
		return
	file.store_string(JSON.stringify(data, "\t"))

func load_game() -> void:
	if not FileAccess.file_exists(SAVE_PATH):
		return

	var file: FileAccess = FileAccess.open(SAVE_PATH, FileAccess.READ)
	if file == null:
		push_warning("Could not read save file.")
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_warning("Save file is not valid JSON.")
		return

	if typeof(parsed.get("fate", {})) == TYPE_DICTIONARY:
		for key in fate.keys():
			fate[key] = int(parsed["fate"].get(key, 0))

	unlocked_chapters = {}
	for chapter_id in parsed.get("unlocked_chapters", [STARTING_CHAPTER]):
		unlocked_chapters[String(chapter_id)] = true
	if unlocked_chapters.is_empty():
		unlocked_chapters[STARTING_CHAPTER] = true

	completed_chapters = {}
	for chapter_id in parsed.get("completed_chapters", []):
		completed_chapters[String(chapter_id)] = true

	decisions = parsed.get("decisions", {})
	flags = parsed.get("flags", {})

	settings = DEFAULT_SETTINGS.duplicate(true)
	var saved_settings: Dictionary = parsed.get("settings", {})
	for k in DEFAULT_SETTINGS.keys():
		if saved_settings.has(k):
			settings[k] = saved_settings[k]
	state_changed.emit()

## Public entry point for interactions that resolve mid-chapter (before a choice).
func apply_effects(effects: Dictionary) -> void:
	if effects.is_empty():
		return
	_apply_effects(effects)
	save_game()
	state_changed.emit()

func _apply_effects(effects: Dictionary) -> void:
	var fate_effects: Dictionary = effects.get("fate", {})
	for key in fate_effects.keys():
		if fate.has(key):
			fate[key] = int(fate[key]) + int(fate_effects[key])

	for chapter_id in effects.get("unlock", []):
		unlocked_chapters[String(chapter_id)] = true

	for chapter_id in effects.get("lock", []):
		unlocked_chapters.erase(String(chapter_id))

	var flag_effects: Dictionary = effects.get("flags", {})
	for key in flag_effects.keys():
		flags[key] = flag_effects[key]
