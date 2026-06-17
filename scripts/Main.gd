extends Control

const MapViewScript := preload("res://scripts/MapView.gd")
const RainOverlayScript := preload("res://scripts/RainOverlay.gd")
const LanternGlowScript := preload("res://scripts/ui/LanternGlow.gd")

const TITLE_BACKDROP := "res://assets/art/title_menu_bg.png"

const INTRO_PANELS := [
	{ "image": "res://assets/art/cinematic/intro_01.png", "caption": "The city of Veyr lived on stolen light — the Heartline, fed by the memories of children.", "duration": 5.5 },
	{ "image": "res://assets/art/cinematic/intro_02.png", "caption": "Then the Heartline broke. The towers went dark, and the rain came down black.", "duration": 5.0 },
	{ "image": "res://assets/art/cinematic/intro_03.png", "caption": "In one cold room, Noor kept her little brother Eli close to the last lantern still burning.", "duration": 5.5 },
	{ "image": "res://assets/art/cinematic/intro_04.png", "caption": "The Static Wardens hunt the memory-touched. They came for Eli in the dark.", "duration": 5.0 },
	{ "image": "res://assets/art/cinematic/intro_05.png", "caption": "When the dark let go, Eli was gone — only the thread from his wrist, cut.", "duration": 5.5 },
	{ "image": "res://assets/art/cinematic/intro_06.png", "caption": "So Noor takes up her father's living map and walks into the drowned city to bring him home.", "duration": 6.0 },
]

var active_chapter_id: String = ""
var active_beat_index: int = 0
var active_interaction_done: bool = false

# Legacy puzzle state (still used by chapters not yet converted to interactions).
var active_puzzle_solved: bool = false
var active_puzzle_selection: Array[String] = []
var active_puzzle_message: String = ""
var active_match_left_id: String = ""
var active_match_right_id: String = ""
var active_match_pairs: Dictionary = {}

var content_root: Control
var fade: ColorRect

func _ready() -> void:
	theme = UI.make_theme()
	GameState.load_game()
	AudioDirector.apply_volumes()
	AudioDirector.play_ambience("rain")
	_build_base()
	_show_title()

func _build_base() -> void:
	var background := ColorRect.new()
	background.color = UI.INK
	background.set_anchors_preset(Control.PRESET_FULL_RECT)
	background.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(background)

	content_root = Control.new()
	content_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(content_root)

	var layer := CanvasLayer.new()
	layer.layer = 10
	add_child(layer)
	fade = ColorRect.new()
	fade.color = Color(UI.INK.r, UI.INK.g, UI.INK.b, 0.0)
	fade.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	layer.add_child(fade)

func _transition(next: Callable) -> void:
	var tw := create_tween()
	tw.tween_property(fade, "color:a", 1.0, 0.16)
	tw.tween_callback(next)
	tw.tween_property(fade, "color:a", 0.0, 0.24)

func _clear_content() -> void:
	for child in content_root.get_children():
		child.queue_free()

# --------------------------------------------------------------------------- #
#  Title
# --------------------------------------------------------------------------- #
func _show_title() -> void:
	_clear_content()
	AudioDirector.play_music("theme")
	_add_image_backdrop(TITLE_BACKDROP, 0.08, 0.0, 0.55, false)
	_add_lantern_glow(Vector2(0.13, 0.43), 150.0)

	var margin := _screen_margin()
	content_root.add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	box.add_child(UI.eyebrow("A branching tragedy"))
	box.add_child(UI.display_label("ASHES OF\nTHE HEARTLINE", 58, UI.AMBER))
	box.add_child(UI.body_label("Noor carries the last living map through a drowned city where every road saves something and buries something else.", 24, UI.MUTED))

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(1, 16)
	box.add_child(spacer)

	if GameState.has_progress():
		var continue_button := _button("Continue")
		continue_button.pressed.connect(func() -> void: _transition(_show_map))
		box.add_child(continue_button)

	var new_button := _button("New Game")
	new_button.pressed.connect(_on_new_game)
	box.add_child(new_button)

	if GameState.has_started_chapters():
		var chapters_button := _button("Chapters")
		chapters_button.pressed.connect(func() -> void: _transition(_show_chapter_select))
		box.add_child(chapters_button)

	var settings_button := _button("Settings")
	settings_button.pressed.connect(func() -> void: _transition(_show_settings))
	box.add_child(settings_button)

	if GameState.has_save():
		box.add_child(_hairline())
		var reset_button := _button("Reset Fate", "danger")
		reset_button.pressed.connect(func() -> void: _transition(_show_reset_confirm))
		box.add_child(reset_button)

func _on_new_game() -> void:
	if GameState.has_progress():
		_transition(_show_new_game_confirm)
	else:
		_begin_new_game()

func _begin_new_game() -> void:
	GameState.reset_game()
	_transition(_play_intro)

func _do_reset() -> void:
	GameState.reset_game()
	_transition(_show_title)

func _show_new_game_confirm() -> void:
	_confirm_screen("Begin again", "Start a new thread?",
		"Your current journey through Veyr will be unwritten. This cannot be undone.",
		"Begin Anew", _begin_new_game, "Keep My Path")

func _show_reset_confirm() -> void:
	_confirm_screen("A clean slate", "Reset Fate?",
		"Every road you chose, every name you spoke, every chapter you opened will be returned to the dark. Noor begins again at the first lamp.",
		"Erase Everything", _do_reset, "Go Back")

func _confirm_screen(eyebrow_text: String, title_text: String, body_text: String, confirm_label: String, confirm_cb: Callable, cancel_label: String) -> void:
	_clear_content()
	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_root.add_child(bg)
	_add_lantern_glow(Vector2(0.5, 0.12), 120.0)

	var margin := _screen_margin()
	content_root.add_child(margin)
	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 14)
	margin.add_child(box)

	box.add_child(UI.eyebrow(eyebrow_text))
	box.add_child(UI.display_label(title_text, 40, UI.AMBER))
	box.add_child(_hairline())
	box.add_child(UI.body_label(body_text, 24, UI.PARCHMENT))
	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(1, 16)
	box.add_child(spacer)

	var confirm := _button(confirm_label, "danger")
	confirm.pressed.connect(confirm_cb)
	box.add_child(confirm)
	var cancel := _button(cancel_label)
	cancel.pressed.connect(func() -> void: _transition(_show_title))
	box.add_child(cancel)

func _show_chapter_select() -> void:
	_clear_content()
	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_root.add_child(bg)
	_add_lantern_glow(Vector2(0.85, 0.12), 110.0)

	var margin := _screen_margin()
	content_root.add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 12)
	scroll.add_child(box)

	box.add_child(UI.eyebrow("The roads behind"))
	box.add_child(UI.display_label("Chapters", 40, UI.AMBER))
	box.add_child(UI.body_label("Return to a road already walked.", 21, UI.MUTED))
	box.add_child(_hairline())

	var any := false
	for chapter in StoryDatabase.get_chapters_in_order():
		var id: String = String(chapter.get("id", ""))
		if not (GameState.is_chapter_completed(id) or GameState.is_chapter_unlocked(id)):
			continue
		any = true
		var row_button := Button.new()
		row_button.text = "%s   %s" % [chapter.get("number", ""), chapter.get("title", "")]
		row_button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		row_button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		row_button.pressed.connect(func() -> void: _transition(_show_chapter_preview.bind(id)))
		box.add_child(row_button)
		box.add_child(UI.body_label("%s  ·  %s" % [chapter.get("act", ""), _chapter_status(id)], 19, UI.MUTED))

	if not any:
		box.add_child(UI.body_label("No roads walked yet.", 22, UI.MUTED))

	box.add_child(_hairline())
	var back := _button("Return")
	back.pressed.connect(func() -> void: _transition(_show_title))
	box.add_child(back)

func _show_settings() -> void:
	_clear_content()
	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_root.add_child(bg)
	_add_lantern_glow(Vector2(0.5, 0.10), 120.0)

	var margin := _screen_margin()
	content_root.add_child(margin)
	var scroll := ScrollContainer.new()
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	margin.add_child(scroll)
	var box := VBoxContainer.new()
	box.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_theme_constant_override("separation", 18)
	scroll.add_child(box)

	box.add_child(UI.eyebrow("The lantern's keep"))
	box.add_child(UI.display_label("Settings", 40, UI.AMBER))
	box.add_child(_hairline())

	box.add_child(UI.eyebrow("Sound"))
	box.add_child(_settings_slider_row("Music", "music"))
	box.add_child(_settings_slider_row("Ambience", "ambience"))
	box.add_child(_settings_slider_row("Effects", "sfx"))

	var mute_row := HBoxContainer.new()
	mute_row.add_theme_constant_override("separation", 16)
	var mute_label := UI.body_label("Mute all", 22, UI.PARCHMENT)
	mute_label.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	mute_row.add_child(mute_label)
	var mute := CheckButton.new()
	mute.button_pressed = bool(GameState.settings.get("muted", false))
	mute.toggled.connect(func(on: bool) -> void:
		GameState.set_muted(on)
		AudioDirector.apply_volumes()
	)
	mute_row.add_child(mute)
	box.add_child(mute_row)

	box.add_child(_hairline())
	box.add_child(UI.eyebrow("Reading"))
	box.add_child(UI.body_label("Text speed", 22, UI.PARCHMENT))
	var seg := HBoxContainer.new()
	seg.add_theme_constant_override("separation", 10)
	for sp in [["Slow", 2.0], ["Normal", 1.0], ["Fast", 0.5], ["Instant", 0.0]]:
		var sp_label: String = sp[0]
		var sp_val: float = sp[1]
		var active: bool = is_equal_approx(GameState.get_text_speed(), sp_val)
		var seg_button := _button(sp_label, "active" if active else "primary")
		seg_button.pressed.connect(func() -> void:
			GameState.set_text_speed(sp_val)
			_transition(_show_settings)
		)
		seg.add_child(seg_button)
	box.add_child(seg)

	box.add_child(_hairline())
	box.add_child(UI.eyebrow("Before you go on"))
	box.add_child(UI.body_label("Ashes of the Heartline deals with loss, the harm done to children, and grief. It is grim but never graphic. Tend to yourself as you walk.", 20, UI.MUTED))

	box.add_child(_hairline())
	var defaults := _button("Restore Defaults")
	defaults.pressed.connect(func() -> void:
		GameState.reset_settings()
		AudioDirector.apply_volumes()
		_transition(_show_settings)
	)
	box.add_child(defaults)
	var settings_back := _button("Return")
	settings_back.pressed.connect(func() -> void:
		GameState.save_settings()
		_transition(_show_title)
	)
	box.add_child(settings_back)

func _settings_slider_row(label_text: String, channel: String) -> Control:
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	var lbl := UI.body_label(label_text, 22, UI.PARCHMENT)
	lbl.custom_minimum_size = Vector2(140, 0)
	row.add_child(lbl)
	var slider := HSlider.new()
	slider.min_value = 0.0
	slider.max_value = 1.0
	slider.step = 0.05
	slider.value = float(GameState.settings.get(channel + "_volume", 0.8))
	slider.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	slider.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	slider.custom_minimum_size = Vector2(160, 24)
	slider.value_changed.connect(func(v: float) -> void:
		GameState.set_volume(channel, v)
		AudioDirector.apply_volumes()
	)
	slider.drag_ended.connect(func(_changed: bool) -> void:
		GameState.save_settings()
	)
	row.add_child(slider)
	return row

# --------------------------------------------------------------------------- #
#  Opening cinematic (motion comic)
# --------------------------------------------------------------------------- #
func _play_intro() -> void:
	_clear_content()
	GameState.flags["seen_intro"] = true
	GameState.save_game()
	var cinematic := CinematicPlayer.new()
	cinematic.set_anchors_preset(Control.PRESET_FULL_RECT)
	cinematic.finished.connect(func() -> void: _transition(_show_map))
	content_root.add_child(cinematic)
	cinematic.play(INTRO_PANELS)

# --------------------------------------------------------------------------- #
#  Map
# --------------------------------------------------------------------------- #
func _show_map() -> void:
	_clear_content()
	AudioDirector.stop_music()

	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	content_root.add_child(bg)

	var root := VBoxContainer.new()
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_theme_constant_override("separation", 12)
	content_root.add_child(root)

	var header := _screen_margin()
	header.size_flags_vertical = Control.SIZE_SHRINK_BEGIN
	header.add_theme_constant_override("margin_bottom", 8)
	root.add_child(header)

	var header_box := VBoxContainer.new()
	header_box.add_theme_constant_override("separation", 6)
	header.add_child(header_box)
	header_box.add_child(UI.eyebrow("Route memory"))
	header_box.add_child(UI.display_label("The Living Map", 40, UI.AMBER))
	header_box.add_child(UI.body_label("%s   ·   Mercy %s / Truth %s / Survival %s" % [
		GameState.fate_label(),
		GameState.fate["mercy"],
		GameState.fate["truth"],
		GameState.fate["survival"],
	], 21, UI.MUTED))

	var map_frame := PanelContainer.new()
	map_frame.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_frame.add_theme_stylebox_override("panel", _panel_style(Color(0.020, 0.024, 0.032, 0.92), Color(0.18, 0.22, 0.30, 0.7)))
	root.add_child(map_frame)

	var map_margin := MarginContainer.new()
	for s in ["margin_left", "margin_right", "margin_top", "margin_bottom"]:
		map_margin.add_theme_constant_override(s, 24)
	map_frame.add_child(map_margin)

	var map_view = MapViewScript.new()
	map_view.custom_minimum_size = Vector2(1, 1)
	map_view.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	map_view.size_flags_vertical = Control.SIZE_EXPAND_FILL
	map_view.set_chapters(StoryDatabase.get_chapters_in_order())
	map_view.chapter_selected.connect(func(cid: String) -> void: _transition(_show_chapter_preview.bind(cid)))
	map_margin.add_child(map_view)

	var footer := _screen_margin()
	footer.size_flags_vertical = Control.SIZE_SHRINK_END
	footer.add_theme_constant_override("margin_top", 8)
	root.add_child(footer)
	var footer_box := HBoxContainer.new()
	footer_box.add_theme_constant_override("separation", 24)
	footer.add_child(footer_box)

	var back_button := _button("Menu")
	back_button.pressed.connect(func() -> void: _transition(_show_title))
	footer_box.add_child(back_button)

	var log_button := _button("Choice Log")
	log_button.pressed.connect(func() -> void: _transition(_show_choice_log))
	footer_box.add_child(log_button)

# --------------------------------------------------------------------------- #
#  Choice log
# --------------------------------------------------------------------------- #
func _show_choice_log() -> void:
	_clear_content()
	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	content_root.add_child(bg)

	var margin := _screen_margin()
	content_root.add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 16)
	margin.add_child(box)
	box.add_child(UI.eyebrow("Recorded consequences"))
	box.add_child(UI.display_label("Choice Log", 40, UI.AMBER))

	if GameState.decisions.is_empty():
		box.add_child(UI.body_label("No decisions have been made yet.", 24, UI.MUTED))
	else:
		for chapter_id in GameState.decisions.keys():
			var chapter: Dictionary = StoryDatabase.get_chapter(String(chapter_id))
			var choice: Dictionary = StoryDatabase.get_choice(String(chapter_id), String(GameState.decisions[chapter_id]))
			box.add_child(_hairline())
			box.add_child(UI.display_label(String(chapter.get("title", chapter_id)), 24, UI.PARCHMENT))
			box.add_child(UI.body_label(String(choice.get("label", "Unknown choice")), 21, UI.MUTED))

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(1, 20)
	box.add_child(spacer)
	var back := _button("Back to Map")
	back.pressed.connect(func() -> void: _transition(_show_map))
	box.add_child(back)

# --------------------------------------------------------------------------- #
#  Chapter preview
# --------------------------------------------------------------------------- #
func _show_chapter_preview(chapter_id: String) -> void:
	_clear_content()
	var chapter: Dictionary = StoryDatabase.get_chapter(chapter_id)
	_add_cinematic_background(String(chapter.get("background", "")))
	_add_chapter_lantern(chapter)

	var margin := _screen_margin()
	content_root.add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 12)
	margin.add_child(box)

	box.add_child(UI.eyebrow(String(chapter.get("act", "Chapter"))))
	box.add_child(UI.display_label("%s  %s" % [chapter.get("number", ""), chapter.get("title", "")], 40, UI.AMBER))
	box.add_child(UI.body_label(String(chapter.get("location", "")), 21, UI.SIGNAL_BLUE))
	box.add_child(_hairline())
	box.add_child(UI.body_label(String(chapter.get("short_description", "")), 25, UI.PARCHMENT))
	box.add_child(UI.body_label("%s   ·   %s" % [chapter.get("duration", ""), _chapter_status(chapter_id)], 20, UI.MUTED))

	var spacer := Control.new()
	spacer.custom_minimum_size = Vector2(1, 18)
	box.add_child(spacer)

	var start_button := _button("Enter Chapter")
	start_button.pressed.connect(func() -> void: _transition(_show_chapter.bind(chapter_id)))
	box.add_child(start_button)

	var map_button := _button("Return to Map")
	map_button.pressed.connect(func() -> void: _transition(_show_map))
	box.add_child(map_button)

func _chapter_status(chapter_id: String) -> String:
	if GameState.is_chapter_completed(chapter_id):
		return "Completed"
	if GameState.is_chapter_unlocked(chapter_id):
		return "Available"
	return "Veiled"

# --------------------------------------------------------------------------- #
#  Chapter beats + interaction
# --------------------------------------------------------------------------- #
func _show_chapter(chapter_id: String) -> void:
	active_chapter_id = chapter_id
	active_beat_index = 0
	active_interaction_done = false
	active_puzzle_solved = false
	active_puzzle_selection.clear()
	active_puzzle_message = ""
	active_match_left_id = ""
	active_match_right_id = ""
	active_match_pairs = {}
	_show_chapter_beat()

func _show_chapter_beat() -> void:
	_clear_content()
	var chapter: Dictionary = StoryDatabase.get_chapter(active_chapter_id)
	_add_cinematic_background(String(chapter.get("background", "")))
	_add_chapter_lantern(chapter)

	var beats: Array = chapter.get("beats", [])
	var last_beat_index: int = maxi(0, beats.size() - 1)
	var is_last_beat: bool = active_beat_index >= last_beat_index

	# On the final beat, hand off to the chapter's signature interaction if one exists.
	if is_last_beat and not active_interaction_done:
		var cfg: Dictionary = StoryDatabase.get_interaction(active_chapter_id)
		if not cfg.is_empty() and InteractionRegistry.has_type(String(cfg.get("type", ""))):
			var interaction := InteractionRegistry.create(cfg)
			if interaction != null:
				var cfg2: Dictionary = cfg.duplicate(true)
				cfg2["choices"] = chapter.get("choices", [])
				interaction.setup(cfg2, GameState)
				interaction.interaction_finished.connect(_on_interaction_finished)
				content_root.add_child(interaction)
				return

	var beat: Dictionary = {}
	if not beats.is_empty() and active_beat_index < beats.size():
		beat = beats[active_beat_index]

	var margin := _screen_margin()
	content_root.add_child(margin)

	var box := VBoxContainer.new()
	box.alignment = BoxContainer.ALIGNMENT_END
	box.add_theme_constant_override("separation", 18)
	margin.add_child(box)

	var beats_total: int = maxi(1, beats.size())
	box.add_child(UI.eyebrow("%s / %s   ·   %s" % [active_beat_index + 1, beats_total, chapter.get("title", "")]))

	var headline := UI.display_label(String(beat.get("headline", chapter.get("mission_objective", ""))), 33, UI.PARCHMENT)
	box.add_child(headline)
	var body := UI.body_label(String(beat.get("body", chapter.get("short_description", ""))), 28, Color(0.88, 0.89, 0.92, 1.0))
	box.add_child(body)
	_fade_in(headline)
	_fade_in(body, 0.12)

	box.add_child(_hairline())

	if is_last_beat:
		var puzzle: Dictionary = chapter.get("puzzle", {})
		if not puzzle.is_empty() and not active_puzzle_solved:
			_add_puzzle(box, puzzle)
		else:
			_add_choices(box, chapter)
	else:
		var continue_button := _button("Continue")
		continue_button.pressed.connect(func() -> void:
			active_beat_index += 1
			_show_chapter_beat()
		)
		box.add_child(continue_button)

	var map_button := _button("Return to Map")
	map_button.pressed.connect(func() -> void: _transition(_show_map))
	box.add_child(map_button)

func _on_interaction_finished(result: Dictionary) -> void:
	active_interaction_done = true
	var effects: Dictionary = result.get("effects", {})
	if bool(result.get("binds_choice", false)):
		GameState.complete_chapter(active_chapter_id, String(result.get("choice_id", "")), effects)
		_transition(_show_map)
	else:
		GameState.apply_effects(effects)
		_show_chapter_beat()

func _add_choices(parent: VBoxContainer, chapter: Dictionary) -> void:
	var choices: Array = chapter.get("choices", [])
	if choices.is_empty():
		var close_button := _button("Close Chapter")
		close_button.pressed.connect(func() -> void:
			GameState.complete_chapter(active_chapter_id, "complete", {})
			_transition(_show_map)
		)
		parent.add_child(close_button)
		return

	for i in choices.size():
		var choice: Dictionary = choices[i]
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		row.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		var button := Button.new()
		button.text = "%d.   %s" % [i + 1, String(choice.get("label", "Choose"))]
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		button.pressed.connect(_complete_with_choice.bind(choice))
		row.add_child(button)
		var description := String(choice.get("description", ""))
		if not description.is_empty():
			var desc := UI.body_label(description, 20, UI.MUTED)
			desc.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(desc)
		parent.add_child(row)

func _complete_with_choice(choice: Dictionary) -> void:
	AudioDirector.play_sfx("confirm")
	GameState.complete_chapter(active_chapter_id, String(choice.get("id", "")), choice.get("effects", {}))
	_transition(_show_map)

# --------------------------------------------------------------------------- #
#  Legacy puzzles (sequence / match_pairs) — for chapters not yet converted
# --------------------------------------------------------------------------- #
func _add_puzzle(parent: VBoxContainer, puzzle: Dictionary) -> void:
	match String(puzzle.get("type", "")):
		"sequence":
			_add_sequence_puzzle(parent, puzzle)
		"match_pairs":
			_add_match_pairs_puzzle(parent, puzzle)
		_:
			parent.add_child(UI.body_label("This puzzle type is not implemented yet.", 22, UI.EMBER))

func _add_sequence_puzzle(parent: VBoxContainer, puzzle: Dictionary) -> void:
	parent.add_child(UI.display_label(String(puzzle.get("title", "Puzzle")), 28, UI.AMBER))
	parent.add_child(UI.body_label(String(puzzle.get("prompt", "")), 23, UI.PARCHMENT))

	var selected_text := "Selected: "
	if active_puzzle_selection.is_empty():
		selected_text += "none"
	else:
		selected_text += " -> ".join(PackedStringArray(_labels_for_ids(puzzle, active_puzzle_selection)))
	parent.add_child(UI.body_label(selected_text, 21, UI.SIGNAL_BLUE))

	if not active_puzzle_message.is_empty():
		parent.add_child(UI.body_label(active_puzzle_message, 21, UI.EMBER))

	var items: Array = puzzle.get("items", [])
	for item in items:
		var item_id: String = String(item.get("id", ""))
		if active_puzzle_selection.has(item_id):
			continue
		var item_button := _button(String(item.get("label", "Memory")))
		item_button.tooltip_text = String(item.get("description", ""))
		item_button.pressed.connect(_select_puzzle_item.bind(item_id))
		parent.add_child(item_button)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	parent.add_child(actions)
	var reset_button := _button("Clear")
	reset_button.pressed.connect(func() -> void:
		active_puzzle_selection.clear()
		active_puzzle_message = ""
		_show_chapter_beat()
	)
	actions.add_child(reset_button)
	var check_button := _button("Confirm")
	check_button.disabled = active_puzzle_selection.size() < items.size()
	check_button.pressed.connect(_check_sequence_puzzle.bind(puzzle))
	actions.add_child(check_button)

func _select_puzzle_item(item_id: String) -> void:
	if not active_puzzle_selection.has(item_id):
		active_puzzle_selection.append(item_id)
	active_puzzle_message = ""
	_show_chapter_beat()

func _check_sequence_puzzle(puzzle: Dictionary) -> void:
	if _sequence_matches(puzzle.get("correct_order", [])):
		active_puzzle_solved = true
		active_puzzle_message = String(puzzle.get("success", "Solved."))
	else:
		active_puzzle_selection.clear()
		active_puzzle_message = String(puzzle.get("failure", "That order is wrong."))
	_show_chapter_beat()

func _sequence_matches(correct_order: Array) -> bool:
	if active_puzzle_selection.size() != correct_order.size():
		return false
	for index in range(active_puzzle_selection.size()):
		if active_puzzle_selection[index] != String(correct_order[index]):
			return false
	return true

func _add_match_pairs_puzzle(parent: VBoxContainer, puzzle: Dictionary) -> void:
	parent.add_child(UI.display_label(String(puzzle.get("title", "Puzzle")), 28, UI.AMBER))
	parent.add_child(UI.body_label(String(puzzle.get("prompt", "")), 23, UI.PARCHMENT))

	var pair_count: int = puzzle.get("pairs", []).size()
	parent.add_child(UI.body_label("%s / %s decoded" % [active_match_pairs.size(), pair_count], 21, UI.SIGNAL_BLUE))
	if not active_puzzle_message.is_empty():
		parent.add_child(UI.body_label(active_puzzle_message, 21, UI.EMBER))

	var columns := HBoxContainer.new()
	columns.add_theme_constant_override("separation", 16)
	parent.add_child(columns)

	var left_column := VBoxContainer.new()
	left_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left_column.add_theme_constant_override("separation", 10)
	columns.add_child(left_column)
	left_column.add_child(UI.eyebrow(String(puzzle.get("left_title", "Left"))))

	var right_column := VBoxContainer.new()
	right_column.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	right_column.add_theme_constant_override("separation", 10)
	columns.add_child(right_column)
	right_column.add_child(UI.eyebrow(String(puzzle.get("right_title", "Right"))))

	var pairs: Array = puzzle.get("pairs", [])
	for pair in pairs:
		var pair_id: String = String(pair.get("id", ""))
		if active_match_pairs.has(pair_id):
			continue
		var left_button := _button(String(pair.get("left", "")), _match_button_variant(pair_id, active_match_left_id))
		left_button.pressed.connect(_select_match_left.bind(pair_id))
		left_column.add_child(left_button)

	for index in range(pairs.size() - 1, -1, -1):
		var pair: Dictionary = pairs[index]
		var pair_id: String = String(pair.get("id", ""))
		if active_match_pairs.has(pair_id):
			continue
		var right_button := _button(String(pair.get("right", "")), _match_button_variant(pair_id, active_match_right_id))
		right_button.pressed.connect(_select_match_right.bind(pair_id))
		right_column.add_child(right_button)

	var actions := HBoxContainer.new()
	actions.add_theme_constant_override("separation", 16)
	parent.add_child(actions)
	var clear_button := _button("Clear")
	clear_button.pressed.connect(func() -> void:
		active_match_left_id = ""
		active_match_right_id = ""
		active_puzzle_message = ""
		_show_chapter_beat()
	)
	actions.add_child(clear_button)
	var check_button := _button("Bind Symbols")
	check_button.disabled = active_match_left_id.is_empty() or active_match_right_id.is_empty()
	check_button.pressed.connect(_check_match_pair.bind(puzzle))
	actions.add_child(check_button)

func _select_match_left(pair_id: String) -> void:
	active_match_left_id = pair_id
	active_puzzle_message = ""
	_show_chapter_beat()

func _select_match_right(pair_id: String) -> void:
	active_match_right_id = pair_id
	active_puzzle_message = ""
	_show_chapter_beat()

func _check_match_pair(puzzle: Dictionary) -> void:
	if active_match_left_id == active_match_right_id and not active_match_left_id.is_empty():
		active_match_pairs[active_match_left_id] = true
		active_match_left_id = ""
		active_match_right_id = ""
		active_puzzle_message = "A piece of Eli's message holds."
	else:
		active_match_left_id = ""
		active_match_right_id = ""
		active_puzzle_message = String(puzzle.get("failure", "That pairing is wrong."))
	if active_match_pairs.size() >= puzzle.get("pairs", []).size():
		active_puzzle_solved = true
		active_puzzle_message = String(puzzle.get("success", "Solved."))
	_show_chapter_beat()

func _match_button_variant(pair_id: String, selected_id: String) -> String:
	return "active" if pair_id == selected_id else "primary"

func _labels_for_ids(puzzle: Dictionary, ids: Array[String]) -> Array[String]:
	var labels: Array[String] = []
	var lookup: Dictionary = {}
	for item in puzzle.get("items", []):
		lookup[String(item.get("id", ""))] = String(item.get("label", "Memory"))
	for item_id in ids:
		labels.append(String(lookup.get(item_id, item_id)))
	return labels

# --------------------------------------------------------------------------- #
#  Backgrounds
# --------------------------------------------------------------------------- #
func _add_cinematic_background(path: String) -> void:
	# Rain is already painted into the backgrounds where it belongs; no animated overlay
	# (it read as "raining indoors" on interior scenes like the apartment).
	_add_image_backdrop(path, 0.05, 0.0, 0.42, false)

func _add_lantern_glow(pos_frac: Vector2, radius: float, texture: Texture2D = null) -> void:
	var glow := LanternGlowScript.new()
	glow.setup(pos_frac, radius, texture)
	content_root.add_child(glow)

# Reads a chapter's optional "lantern_glow" {x,y,radius} (image-space) and drops a
# cover-mapped living-flame glow over the painted lantern in that scene.
func _add_chapter_lantern(chapter: Dictionary) -> void:
	var lg: Dictionary = chapter.get("lantern_glow", {})
	if lg.is_empty():
		return
	var pos := Vector2(float(lg.get("x", 0.5)), float(lg.get("y", 0.5)))
	var radius := float(lg.get("radius", 150.0))
	var tex: Texture2D = null
	var bg := String(chapter.get("background", ""))
	if not bg.is_empty():
		var loaded: Variant = load(bg)
		if loaded is Texture2D:
			tex = loaded
	_add_lantern_glow(pos, radius, tex)

func _add_image_backdrop(path: String, global_dark: float, scrim_top: float, scrim_mid: float, with_rain: bool) -> void:
	if path.is_empty():
		return
	var texture: Variant = load(path)
	if texture == null:
		return

	var image := TextureRect.new()
	image.texture = texture
	image.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	image.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	image.mouse_filter = Control.MOUSE_FILTER_IGNORE
	image.set_anchors_preset(Control.PRESET_FULL_RECT)
	# Overscan ~26px beyond every edge so no image border/hairline can ever show; the
	# window clips the overflow.
	image.offset_left = -26
	image.offset_top = -26
	image.offset_right = 26
	image.offset_bottom = 26
	content_root.add_child(image)

	if global_dark > 0.0:
		var shade := ColorRect.new()
		shade.color = Color(UI.INK.r, UI.INK.g, UI.INK.b, global_dark)
		shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
		shade.set_anchors_preset(Control.PRESET_FULL_RECT)
		content_root.add_child(shade)

	content_root.add_child(UI.make_bottom_scrim(scrim_top, scrim_mid, 0.97))

	if with_rain:
		var rain = RainOverlayScript.new()
		rain.set_anchors_preset(Control.PRESET_FULL_RECT)
		rain.mouse_filter = Control.MOUSE_FILTER_IGNORE
		content_root.add_child(rain)

# --------------------------------------------------------------------------- #
#  Helpers
# --------------------------------------------------------------------------- #
func _fade_in(node: CanvasItem, delay := 0.0) -> void:
	node.modulate.a = 0.0
	var tw := create_tween()
	if delay > 0.0:
		tw.tween_interval(delay)
	tw.tween_property(node, "modulate:a", 1.0, 0.45)

func _screen_margin() -> MarginContainer:
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 100)
	margin.add_theme_constant_override("margin_bottom", 84)
	return margin

func _hairline() -> ColorRect:
	var line := ColorRect.new()
	line.color = Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.32)
	line.custom_minimum_size = Vector2(1, 1)
	line.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return line

func _button(text: String, variant := "primary") -> Button:
	var button := Button.new()
	button.text = text
	button.custom_minimum_size = Vector2(1, 0)
	button.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	match variant:
		"danger":
			button.add_theme_color_override("font_color", Color(0.78, 0.42, 0.36, 1.0))
			button.add_theme_color_override("font_hover_color", UI.BLOOD.lightened(0.3))
		"active":
			button.add_theme_color_override("font_color", UI.AMBER)
	return button

func _panel_style(fill: Color, border: Color) -> StyleBoxFlat:
	var style := StyleBoxFlat.new()
	style.bg_color = fill
	style.border_color = border
	style.set_border_width_all(1)
	style.content_margin_left = 16
	style.content_margin_right = 16
	style.content_margin_top = 14
	style.content_margin_bottom = 14
	return style
