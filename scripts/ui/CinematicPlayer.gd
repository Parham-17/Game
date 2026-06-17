class_name CinematicPlayer
extends Control

## Motion-comic player. Plays a sequence of still panels with a slow Ken Burns push,
## crossfades between them, and fading captions. Auto-advances after each panel's
## duration; tap anywhere to advance early; Skip jumps to the end.
## Panel = { "image": res_path, "caption": String, "duration": float }

signal finished

var panels: Array = []
var index := -1
var layers: Array[TextureRect] = []
var caption: Label
var skip_button: Button
var busy := false
var done := false

func play(sequence: Array) -> void:
	panels = sequence
	clip_contents = true
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_STOP

	var bg := ColorRect.new()
	bg.color = UI.INK
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(bg)

	for panel in panels:
		var tr := TextureRect.new()
		var tex: Variant = load(String(panel.get("image", "")))
		if tex != null:
			tr.texture = tex
		tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		tr.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		tr.set_anchors_preset(Control.PRESET_FULL_RECT)
		tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
		tr.modulate.a = 0.0
		add_child(tr)
		layers.append(tr)

	add_child(UI.make_bottom_scrim(0.0, 0.5, 0.97))

	var cap_margin := MarginContainer.new()
	cap_margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	cap_margin.add_theme_constant_override("margin_left", 60)
	cap_margin.add_theme_constant_override("margin_right", 60)
	cap_margin.add_theme_constant_override("margin_bottom", 120)
	cap_margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(cap_margin)
	var cap_box := VBoxContainer.new()
	cap_box.alignment = BoxContainer.ALIGNMENT_END
	cap_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_margin.add_child(cap_box)
	caption = UI.body_label("", 27, UI.PARCHMENT)
	caption.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	caption.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cap_box.add_child(caption)

	skip_button = Button.new()
	skip_button.text = "Skip"
	skip_button.set_anchors_preset(Control.PRESET_TOP_RIGHT)
	skip_button.anchor_left = 1.0
	skip_button.offset_left = -200.0
	skip_button.offset_top = 50.0
	skip_button.offset_right = -50.0
	skip_button.pressed.connect(_finish)
	add_child(skip_button)

	set_process_input(false)
	call_deferred("_begin")

func _begin() -> void:
	await get_tree().process_frame
	_advance()

func _gui_input(event: InputEvent) -> void:
	if (event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT) \
		or (event is InputEventScreenTouch and event.pressed):
		_advance()

func _advance() -> void:
	if busy or done:
		return
	index += 1
	if index >= panels.size():
		_finish()
		return
	busy = true

	var tr: TextureRect = layers[index]
	# Ken Burns: scale up slowly from a slight overscan so edges never show.
	if size.x > 0.0:
		tr.pivot_offset = size * 0.5
	tr.scale = Vector2(1.04, 1.04)
	var kb := create_tween()
	kb.tween_property(tr, "scale", Vector2(1.13, 1.13), 6.5).set_trans(Tween.TRANS_SINE)

	var fade := create_tween()
	fade.set_parallel(true)
	fade.tween_property(tr, "modulate:a", 1.0, 0.8)
	if index > 0:
		fade.tween_property(layers[index - 1], "modulate:a", 0.0, 0.8)

	caption.text = String(panels[index].get("caption", ""))
	caption.modulate.a = 0.0
	var cap_tween := create_tween()
	cap_tween.tween_interval(0.5)
	cap_tween.tween_property(caption, "modulate:a", 1.0, 0.7)

	var my_index := index
	await get_tree().create_timer(0.85).timeout
	busy = false
	# Auto-advance unless the player already tapped ahead.
	var dur := float(panels[index].get("duration", 5.0))
	await get_tree().create_timer(dur).timeout
	if my_index == index and not busy and not done:
		_advance()

func _finish() -> void:
	if done:
		return
	done = true
	finished.emit()
