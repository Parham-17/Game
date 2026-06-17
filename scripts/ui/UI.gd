class_name UI
extends RefCounted

## Central style system for Ashes of the Heartline.
## Palette + fonts + a global Theme so the whole app stops looking like a form.
## Values come from docs/visual_style_guide.md §0/§4 (Gate-1 locked).

# ---- Palette ----
const INK        := Color("#070608")
const COAL       := Color("#15171C")
const AMBER      := Color("#E8BC6A")
const EMBER      := Color("#C8741E")
const PARCHMENT  := Color("#D8CDBB")
const SIGNAL_BLUE := Color("#3E6E9E")
const BLOOD      := Color("#7A2A24")
const MUTED      := Color(0.60, 0.64, 0.71, 1.0)   # secondary / meta text
const FAINT      := Color(0.42, 0.45, 0.52, 1.0)

const FONT_DISPLAY_PATH := "res://assets/fonts/Cinzel.ttf"
const FONT_BODY_PATH    := "res://assets/fonts/EBGaramond.ttf"

## The design viewport is 1170x2532 (full iPhone). Sizes below are authored small
## and multiplied by this so text is legible on a real phone/tablet, not just on a
## downscaled desktop window. Tune this one number to globally scale all text.
const TEXT_SCALE := 1.9

static var _display: Font
static var _body: Font

static func display_font() -> Font:
	if _display == null:
		_display = _load_font(FONT_DISPLAY_PATH)
	return _display

static func body_font() -> Font:
	if _body == null:
		_body = _load_font(FONT_BODY_PATH)
	return _body

static func _load_font(path: String) -> Font:
	var res: Variant = load(path)
	if res is Font:
		return res
	# Fallback if the import pipeline hasn't run yet.
	var ff := FontFile.new()
	if ff.has_method("load_dynamic_font"):
		ff.load_dynamic_font(path)
	return ff

## A global Theme applied to the root Control. Everything inherits it.
static func make_theme() -> Theme:
	var t := Theme.new()
	t.default_font = body_font()
	t.default_font_size = _sz(26)

	# Labels default to parchment.
	t.set_color("font_color", "Label", PARCHMENT)

	# Buttons: diegetic — flat, sharp corners, thin amber underline. No pill.
	t.set_font("font", "Button", display_font())
	t.set_font_size("font_size", "Button", _sz(21))
	t.set_color("font_color", "Button", Color(0.90, 0.86, 0.78, 1.0))
	t.set_color("font_hover_color", "Button", AMBER)
	t.set_color("font_pressed_color", "Button", AMBER)
	t.set_color("font_focus_color", "Button", AMBER)
	t.set_color("font_disabled_color", "Button", Color(0.42, 0.42, 0.45, 1.0))
	t.set_stylebox("normal", "Button", _button_box(false, false))
	t.set_stylebox("hover", "Button", _button_box(true, false))
	t.set_stylebox("pressed", "Button", _button_box(true, false))
	t.set_stylebox("disabled", "Button", _button_box(false, true))
	t.set_stylebox("focus", "Button", StyleBoxEmpty.new())
	return t

static func _button_box(active: bool, disabled: bool) -> StyleBoxFlat:
	var s := StyleBoxFlat.new()
	# Faint ink plate + an "L" of amber rule (left + bottom) so buttons read as
	# deliberate panels, not bare text.
	s.bg_color = Color(0.06, 0.06, 0.085, 0.55 if active else 0.20)
	s.border_width_bottom = 2
	s.border_width_left = 3
	if disabled:
		s.border_color = Color(0.30, 0.30, 0.33, 0.35)
	elif active:
		s.border_color = AMBER
	else:
		s.border_color = Color(0.64, 0.51, 0.32, 0.7)
	s.content_margin_left = 30
	s.content_margin_right = 24
	s.content_margin_top = 30
	s.content_margin_bottom = 30
	# corners stay sharp (radius 0)
	return s

## A bottom-anchored gradient scrim (transparent -> ink) so background art shows
## through but text stays readable. Replaces the old uniform 52% black sheet.
static func make_bottom_scrim(top_alpha := 0.0, mid_alpha := 0.55, bottom_alpha := 0.96) -> TextureRect:
	var grad := Gradient.new()
	grad.offsets = PackedFloat32Array([0.0, 0.62, 1.0])
	grad.colors = PackedColorArray([
		Color(INK.r, INK.g, INK.b, top_alpha),
		Color(INK.r, INK.g, INK.b, mid_alpha),
		Color(INK.r, INK.g, INK.b, bottom_alpha),
	])
	var tex := GradientTexture2D.new()
	tex.gradient = grad
	tex.width = 16
	tex.height = 512
	tex.fill_from = Vector2(0, 0)
	tex.fill_to = Vector2(0, 1)
	var tr := TextureRect.new()
	tr.texture = tex
	tr.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	tr.stretch_mode = TextureRect.STRETCH_SCALE
	tr.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tr.set_anchors_preset(Control.PRESET_FULL_RECT)
	return tr

## Display-type label (Cinzel) — for titles.
static func display_label(text: String, size := 46, color := AMBER) -> Label:
	var l := Label.new()
	l.text = text
	l.label_settings = _settings(display_font(), _sz(size), color, 6)
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

## Body label (EB Garamond) — for prose.
static func body_label(text: String, size := 27, color := PARCHMENT) -> Label:
	var l := Label.new()
	l.text = text
	l.label_settings = _settings(body_font(), _sz(size), color, _sz(8))
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

## Small-caps eyebrow (Cinzel), letterspaced, cold blue.
static func eyebrow(text: String) -> Label:
	var l := Label.new()
	l.text = _spaced(text.to_upper())
	# Brighter than the base signal-blue so the small letterspaced label stays legible
	# on near-black backgrounds.
	var ls := _settings(display_font(), _sz(18), Color(0.70, 0.84, 1.0, 1.0), 0)
	ls.outline_size = _sz(5)
	ls.outline_color = Color(0.0, 0.0, 0.0, 0.9)
	l.label_settings = ls
	l.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	return l

static func _spaced(s: String) -> String:
	var out := ""
	for i in s.length():
		out += s[i]
		if i < s.length() - 1:
			out += " "
	return out

static func _sz(n: int) -> int:
	return int(round(float(n) * TEXT_SCALE))

static func _settings(font: Font, size: int, color: Color, line_spacing: int) -> LabelSettings:
	var ls := LabelSettings.new()
	ls.font = font
	ls.font_size = size
	ls.font_color = color
	ls.line_spacing = line_spacing
	ls.shadow_color = Color(0.0, 0.0, 0.0, 0.6)
	ls.shadow_offset = Vector2(1, 2)
	return ls
