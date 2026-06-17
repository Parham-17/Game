extends Control

## A soft additive amber glow laid over a painted lantern in a background, with a living
## flame flicker (a slow breath + faster jitter + a fine tremor). Position and radius are
## given relative to the control so it tracks the lantern in the (cover-scaled) art.

var pos_frac := Vector2(0.5, 0.5)
var base_radius := 160.0
var glow_color := Color("#E8BC6A")
var image_texture: Texture2D = null
var _t := 0.0
var _intensity := 1.0
var _flicker_target := 1.0
var _flicker_timer := 0.0

func setup(p: Vector2, radius: float, texture: Texture2D = null) -> void:
	pos_frac = p
	base_radius = radius
	image_texture = texture

# When given the background texture, map pos_frac (image space) through the same
# KEEP_ASPECT_COVERED transform the background uses, so the glow stays on the painted
# lantern at any screen aspect. Without a texture, pos_frac is screen-relative.
func _center() -> Vector2:
	if image_texture != null:
		var ts := Vector2(image_texture.get_size())
		if ts.x > 0.0 and ts.y > 0.0:
			var sc := maxf(size.x / ts.x, size.y / ts.y)
			var d := ts * sc
			var off := (size - d) * 0.5
			return off + Vector2(pos_frac.x * d.x, pos_frac.y * d.y)
	return size * pos_frac

func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var mat := CanvasItemMaterial.new()
	mat.blend_mode = CanvasItemMaterial.BLEND_MODE_ADD
	material = mat
	set_process(true)

func _process(delta: float) -> void:
	_t += delta
	# Erratic flame: a random target that jumps every fraction of a second (the sudden
	# dips/flares a real flame makes), smoothed, over a layered breathing wave.
	_flicker_timer -= delta
	if _flicker_timer <= 0.0:
		_flicker_target = randf_range(0.45, 1.30)
		_flicker_timer = randf_range(0.05, 0.16)
	var wave := 0.72 + 0.20 * sin(_t * 4.3) + 0.10 * sin(_t * 11.7)
	var target := _flicker_target * wave
	_intensity = lerpf(_intensity, target, clampf(delta * 14.0, 0.0, 1.0))
	queue_redraw()

func _draw() -> void:
	if size == Vector2.ZERO:
		return
	var c := _center()
	var steps := 7
	var r0 := base_radius * (0.85 + 0.32 * _intensity)
	for i in range(steps, 0, -1):
		var r := r0 * float(i) / float(steps)
		var a := 0.15 * _intensity * (1.0 - float(i) / float(steps + 1))
		draw_circle(c, r, Color(glow_color.r, glow_color.g, glow_color.b, a))
	# warm hot core
	draw_circle(c, base_radius * 0.16, Color(1.0, 0.93, 0.74, 0.28 * _intensity))
