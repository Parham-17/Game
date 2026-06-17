extends Control

@export var drop_count: int = 90
@export var rain_color: Color = Color(0.55, 0.70, 0.86, 0.20)
@export var static_color: Color = Color(0.35, 0.68, 0.95, 0.10)

var _time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var viewport_size: Vector2 = get_size()
	if viewport_size.x <= 0.0 or viewport_size.y <= 0.0:
		return

	for index in range(drop_count):
		var seed: float = float(index + 1)
		var x: float = fmod(seed * 97.13 + sin(seed) * 41.0, viewport_size.x)
		var y: float = fmod(seed * 181.71 + _time * (520.0 + seed * 3.0), viewport_size.y + 180.0) - 120.0
		var length: float = 42.0 + fmod(seed * 13.0, 52.0)
		var slant: float = 9.0 + fmod(seed, 7.0)
		draw_line(Vector2(x, y), Vector2(x + slant, y + length), rain_color, 2.0, true)

	for index in range(18):
		var seed: float = float(index + 11)
		var y: float = fmod(seed * 113.0 + _time * 46.0, viewport_size.y)
		var alpha: float = 0.04 + fmod(seed, 5.0) * 0.012
		draw_line(
			Vector2(0.0, y),
			Vector2(viewport_size.x, y + sin(_time * 2.0 + seed) * 12.0),
			Color(static_color.r, static_color.g, static_color.b, alpha),
			1.0,
			true
		)
