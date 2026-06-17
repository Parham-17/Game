extends InteractionBase

## "Decode the Pulse" (Prologue 2).
## Eli's voice arrives as rhythm-pulses in the static. Match each incoming pulse to the
## glyph that carries the same rhythm. Every WRONG answer is a memory spoken aloud — the
## blind Wardens climb toward it. This teaches the Warden rule through consequence
## (story audit A4) and gives the puzzle real wrong-answers (audit A9). Getting caught
## still lets the chapter continue, but at a cost (eli_signal_weakened).

var pulses: Array = []
var solved := 0
var wrong := 0
var tolerance := 3
var resolved := false
var t := 0.0

var pulse_label: Label
var feedback: Label
var warden_fill: ColorRect
var glyph_buttons: Dictionary = {}

func _rhythm(rhythm: Array) -> String:
	var parts := PackedStringArray()
	for r in rhythm:
		parts.append("—" if String(r) == "l" else "•")
	return "   ".join(parts)

func _build() -> void:
	pulses = config.get("pulses", [])
	tolerance = int(config.get("warden_tolerance", 3))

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

	box.add_child(UI.eyebrow("Decode"))
	box.add_child(UI.display_label(String(config.get("title", "Decode Eli's Message")), 30, UI.AMBER))
	box.add_child(UI.body_label(String(config.get("prompt", "")), 21, UI.PARCHMENT))

	var spacer := Control.new()
	spacer.size_flags_vertical = Control.SIZE_EXPAND_FILL
	box.add_child(spacer)

	box.add_child(UI.eyebrow("Eli's pulse"))
	pulse_label = UI.display_label("", 58, Color(0.60, 0.82, 1.0, 1.0))
	pulse_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(pulse_label)
	var hint := UI.body_label("Touch the glyph that holds the same rhythm.", 19, UI.MUTED)
	hint.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	box.add_child(hint)

	box.add_child(UI.body_label("Below you, something climbs.", 18, UI.MUTED))
	var bar := Control.new()
	bar.custom_minimum_size = Vector2(1, 12)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	box.add_child(bar)
	var bar_bg := ColorRect.new()
	bar_bg.color = Color(0.10, 0.12, 0.16, 1.0)
	bar_bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bar_bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(bar_bg)
	warden_fill = ColorRect.new()
	warden_fill.color = UI.SIGNAL_BLUE
	warden_fill.anchor_left = 0.0
	warden_fill.anchor_right = 0.0
	warden_fill.anchor_top = 0.0
	warden_fill.anchor_bottom = 1.0
	warden_fill.mouse_filter = Control.MOUSE_FILTER_IGNORE
	bar.add_child(warden_fill)

	feedback = UI.body_label("", 20, UI.MUTED)
	box.add_child(feedback)

	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 16)
	box.add_child(row)
	for p in pulses:
		var gname := String(p.get("glyph", ""))
		var b := Button.new()
		b.text = "%s\n%s" % [gname.to_upper(), _rhythm(p.get("rhythm", []))]
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.pressed.connect(_attempt.bind(gname))
		row.add_child(b)
		glyph_buttons[gname] = b

	set_process(true)
	_refresh()

func _refresh() -> void:
	if solved < pulses.size():
		pulse_label.text = _rhythm(pulses[solved].get("rhythm", []))

func _attempt(glyph_name: String) -> void:
	if resolved or solved >= pulses.size():
		return
	var target := String(pulses[solved].get("glyph", ""))
	if glyph_name == target:
		var b: Button = glyph_buttons[glyph_name]
		b.disabled = true
		solved += 1
		AudioDirector.play_sfx("confirm")
		feedback.label_settings.font_color = UI.AMBER
		feedback.text = "The static answers. A piece of his voice holds."
		if solved >= pulses.size():
			resolved = true
			AudioDirector.play_sfx("success")
			feedback.text = String(config.get("success", "The message resolves."))
			await get_tree().create_timer(1.4).timeout
			_finish("win", config.get("on_win", {}))
		else:
			_refresh()
	else:
		wrong += 1
		AudioDirector.play_sfx("fail")
		feedback.label_settings.font_color = UI.EMBER
		feedback.text = String(config.get("fail", "Wrong. Something climbs faster."))
		_update_warden()
		if wrong >= tolerance:
			resolved = true
			feedback.text = "The landing creaks above you. You pinch the lantern dark and press into the wall."
			await get_tree().create_timer(1.6).timeout
			_finish("fail", config.get("on_caught", {}))

func _update_warden() -> void:
	var ratio := clampf(float(wrong) / float(tolerance), 0.0, 1.0)
	var tw := create_tween()
	tw.tween_property(warden_fill, "anchor_right", ratio, 0.3)

func _process(delta: float) -> void:
	t += delta
	if pulse_label != null and not resolved:
		pulse_label.modulate.a = 0.65 + 0.35 * sin(t * 3.0)
