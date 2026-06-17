extends Node

const DATA_PATH := "res://data/chapters.json"

var starting_chapter: String = ""
var chapters: Dictionary = {}
var chapter_order: Array[String] = []

func _ready() -> void:
	load_database()

func load_database() -> void:
	chapters = {}
	chapter_order = []

	var file: FileAccess = FileAccess.open(DATA_PATH, FileAccess.READ)
	if file == null:
		push_error("Could not open story database at %s" % DATA_PATH)
		return

	var parsed: Variant = JSON.parse_string(file.get_as_text())
	if typeof(parsed) != TYPE_DICTIONARY:
		push_error("Story database is not valid JSON.")
		return

	starting_chapter = String(parsed.get("starting_chapter", "prologue_01"))

	for chapter in parsed.get("chapters", []):
		if typeof(chapter) != TYPE_DICTIONARY:
			continue
		var chapter_id: String = String(chapter.get("id", ""))
		if chapter_id.is_empty():
			continue
		chapters[chapter_id] = chapter
		chapter_order.append(chapter_id)

func get_chapter(chapter_id: String) -> Dictionary:
	return chapters.get(chapter_id, {})

func get_chapters_in_order() -> Array:
	var result: Array = []
	for chapter_id in chapter_order:
		result.append(chapters[chapter_id])
	return result

func get_choice(chapter_id: String, choice_id: String) -> Dictionary:
	var chapter: Dictionary = get_chapter(chapter_id)
	for choice in chapter.get("choices", []):
		if String(choice.get("id", "")) == choice_id:
			return choice
	return {}

func get_interaction(chapter_id: String) -> Dictionary:
	var chapter: Dictionary = get_chapter(chapter_id)
	if chapter.has("interaction"):
		return chapter["interaction"]
	return {}

func get_outgoing_chapter_ids(chapter_id: String) -> Array[String]:
	var ids: Array[String] = []
	var chapter: Dictionary = get_chapter(chapter_id)
	for choice in chapter.get("choices", []):
		var effects: Dictionary = choice.get("effects", {})
		for target in effects.get("unlock", []):
			var target_id: String = String(target)
			if not ids.has(target_id):
				ids.append(target_id)
	return ids
