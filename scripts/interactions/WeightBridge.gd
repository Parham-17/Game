extends InteractionBase

## "The Bridge Keeps Count" (Act 1.1).
## Saint Orra's bridge only holds people whose names are remembered. Send the remembered
## across; the one who won't fit becomes the moral choice — so the interaction PRODUCES
## the choice instead of sitting beside it (story audit A5). binds_choice=true: the
## chapter's existing choices are surfaced here as the final gesture, and the chosen one's
## effects complete the chapter through the normal path.

var tokens: Array = []
var placed: Array = []
var choices_shown := false
var resolved := false
var lost := false
var flood := 0.0
var flood_seconds := 45.0

var status: Label
var flood_fill: ColorRect
var token_box: VBoxContainer
var choice_box: VBoxContainer

func _build() -> void:
	tokens = config.get("tokens", [])
	flood_seconds = float(config.get("flood_seconds", 45))

	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.add_theme_constant_override("margin_left", 56)
	margin.add_theme_constant_override("margin_right", 56)
	margin.add_theme_constant_override("margin_top", 100)
	margin.add_theme_constant_override("margin_bottom", 84)
	add_child(margin)

	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 18)
	margin.add_child(box)

	box.add_child(UI.eyebrow("Saint Orra's Bridge"))
	box.add_child(UI.display_label(String(config.get("title", "The Bridge Keeps Count")), 30, UI.AMBER))
	box.add_child(UI.body_label(String(config.get("prompt", "")), 21, UI.PARCHMENT))

	# Flood line — gentle rising pressure.
	box.add_child(UI.body_label("The water is rising.", 18, UI.MUTED))
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(1, 12)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(bar)
	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.10, 0.12, 0.16, 1.0)
	bar_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_bg)
	flood_fill = ColorRect.new()
	flood_fill.color = Color(UI.SIGNAL_BLUE.r, UI.SIGNAL_BLUE.g, UI.SIGNAL_BLUE.b, 0.7)
	flood_fill.anchor_left = 0.0
	flood_fill.anchor_right = 0.0
	flood_fill.anchor_top = 0.0
	flood_fill.anchor_bottom = 1.0
	flood_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(flood_fill)

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	status = UI.body_label("Send the remembered across. The stone will not hold everyone.", 20, UI.MUTED)
	box.add_child(status)

	token_box = VBoxContainer.new()
	token_box.add_theme_constant_override("separation", 12)
	box.add_child(token_box)
	for token in tokens:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 4)
		var b := Button.new()
		b.text = String(token.get("label", "Someone"))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.set_meta("token_id", String(token.get("id", "")))
		b.pressed.connect(_place.bind(b, token))
		row.add_child(b)
		var note := String(token.get("note", ""))
		if not note.is_empty():
			var n := UI.body_label(note, 19, UI.MUTED)
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(n)
		token_box.add_child(row)

	choice_box = VBoxContainer.new()
	choice_box.add_theme_constant_override("separation", 16)
	box.add_child(choice_box)

	set_process(true)

func _place(button: Button, token: Dictionary) -> void:
	if resolved or choices_shown:
		return
	AudioDirector.play_sfx("confirm")
	button.disabled = true
	button.add_theme_color_override("font_disabled_color", UI.AMBER)
	button.text = "✓  " + String(token.get("label", "Someone")) + "  — across"
	placed.append(String(token.get("id", "")))
	if placed.size() >= mini(2, tokens.size()):
		_reveal_choices()

func _reveal_choices() -> void:
	if choices_shown:
		return
	choices_shown = true
	status.label_settings.font_color = UI.PARCHMENT
	if lost:
		status.text = String(config.get("fail", "A name goes dark under the water.")) + " One soul is left at the rail. Decide."
	else:
		status.text = String(config.get("success", "The bridge accepts the order.")) + " One name still will not fit. Decide."

	var choices: Array = config.get("choices", [])
	for choice in choices:
		var row := VBoxContainer.new()
		row.add_theme_constant_override("separation", 5)
		var b := Button.new()
		b.text = String(choice.get("label", "Choose"))
		b.alignment = HORIZONTAL_ALIGNMENT_LEFT
		b.pressed.connect(_choose.bind(choice))
		row.add_child(b)
		var desc := String(choice.get("description", ""))
		if not desc.is_empty():
			var d := UI.body_label(desc, 19, UI.MUTED)
			d.mouse_filter = Control.MOUSE_FILTER_IGNORE
			row.add_child(d)
		choice_box.add_child(row)

func _choose(choice: Dictionary) -> void:
	if resolved:
		return
	resolved = true
	AudioDirector.play_sfx("confirm")
	var effects: Dictionary = (choice.get("effects", {}) as Dictionary).duplicate(true)
	if lost:
		var fail_flags: Dictionary = config.get("on_fail", {}).get("flags", {})
		var flags: Dictionary = effects.get("flags", {})
		for k in fail_flags.keys():
			flags[k] = fail_flags[k]
		effects["flags"] = flags
	_finish("win", effects, String(choice.get("id", "")))

func _process(delta: float) -> void:
	if choices_shown or resolved:
		return
	flood += delta
	flood_fill.anchor_right = clampf(flood / flood_seconds, 0.0, 1.0)
	if flood >= flood_seconds and not lost:
		lost = true
		_reveal_choices()
