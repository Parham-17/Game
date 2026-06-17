extends Control

var _time: float = 0.0

func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE

func _process(delta: float) -> void:
	_time += delta
	queue_redraw()

func _draw() -> void:
	var area: Vector2 = get_size()
	if area.x <= 0.0 or area.y <= 0.0:
		return

	var center_x: float = area.x * 0.5
	var top: float = area.y * 0.10
	var bottom: float = area.y * 0.82
	var line_color: Color = Color(0.38, 0.58, 0.78, 0.16)
	var amber: Color = Color(0.94, 0.66, 0.28, 0.34)
	var blue: Color = Color(0.28, 0.68, 0.95, 0.22)

	for index in range(9):
		var t: float = float(index) / 8.0
		var y: float = lerp(top, bottom, t)
		var sway: float = sin(_time * 0.45 + float(index) * 1.7) * area.x * 0.035
		var node: Vector2 = Vector2(center_x + sway, y)
		var radius: float = 7.0 + sin(_time * 1.2 + float(index)) * 1.4
		var node_color: Color = amber if index % 3 == 0 else blue

		draw_circle(node, radius + 9.0, Color(node_color.r, node_color.g, node_color.b, 0.04))
		draw_circle(node, radius, node_color)

		if index > 0:
			var previous_t: float = float(index - 1) / 8.0
			var previous_y: float = lerp(top, bottom, previous_t)
			var previous_sway: float = sin(_time * 0.45 + float(index - 1) * 1.7) * area.x * 0.035
			draw_line(Vector2(center_x + previous_sway, previous_y), node, line_color, 2.0, true)

	for branch in range(12):
		var start_t: float = fmod(float(branch) * 0.137 + 0.08, 0.86)
		var y: float = lerp(top, bottom, start_t)
		var direction: float = -1.0 if branch % 2 == 0 else 1.0
		var start: Vector2 = Vector2(center_x + sin(_time * 0.35 + float(branch)) * area.x * 0.03, y)
		var end: Vector2 = start + Vector2(direction * area.x * (0.14 + fmod(float(branch), 4.0) * 0.018), area.y * 0.05)
		draw_line(start, end, Color(0.70, 0.55, 0.34, 0.10), 1.5, true)
		draw_circle(end, 4.0, Color(0.82, 0.60, 0.35, 0.13))
