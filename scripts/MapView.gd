extends Control

## Noor's living lantern-map. Draws the aged paper map (map_paper.png) fit to the view,
## then lays the chapter nodes and the routes Noor has walked on top of it — markers glow
## by state, walked roads burn amber, the map "remembers" the path taken.

signal chapter_selected(chapter_id: String)

const MAP_PATH := "res://assets/art/map_paper.png"
const NODE_RADIUS := 26.0
const TAP_RADIUS := 54.0
const LABEL_WIDTH := 220.0

var chapters: Array = []
var map_texture: Texture2D = null
var t := 0.0

func _ready() -> void:
	var loaded: Variant = load(MAP_PATH)
	if loaded is Texture2D:
		map_texture = loaded
	set_process(true)

func set_chapters(value: Array) -> void:
	chapters = value
	queue_redraw()

func _process(delta: float) -> void:
	t += delta
	queue_redraw()

func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton and event.pressed and event.button_index == MOUSE_BUTTON_LEFT:
		_select_node_at(event.position)
	elif event is InputEventScreenTouch and event.pressed:
		_select_node_at(event.position)

# The rect the paper map is drawn into (contain-fit, centered), so nodes sit on the art.
func _image_rect() -> Rect2:
	var area: Vector2 = get_size()
	if map_texture == null:
		return Rect2(Vector2.ZERO, area)
	var ts := Vector2(map_texture.get_size())
	if ts.x <= 0.0 or ts.y <= 0.0:
		return Rect2(Vector2.ZERO, area)
	var scale := minf(area.x / ts.x, area.y / ts.y)
	var sz := ts * scale
	return Rect2((area - sz) * 0.5, sz)

func _draw() -> void:
	var rect := _image_rect()
	if map_texture != null:
		draw_texture_rect(map_texture, rect, false)
	# Dark the very bottom edge a touch so node labels there stay legible.
	draw_rect(Rect2(rect.position + Vector2(0, rect.size.y * 0.88), Vector2(rect.size.x, rect.size.y * 0.12)),
		Color(UI.INK.r, UI.INK.g, UI.INK.b, 0.35))

	var positions := _chapter_positions()
	_draw_routes(positions)
	_draw_nodes(positions)

func _draw_routes(positions: Dictionary) -> void:
	var visible_ids := _visible_chapter_ids()
	for chapter in chapters:
		var from_id: String = String(chapter.get("id", ""))
		if not positions.has(from_id) or not visible_ids.has(from_id):
			continue
		for to_id in StoryDatabase.get_outgoing_chapter_ids(from_id):
			if not positions.has(to_id) or not visible_ids.has(to_id):
				continue
			var a: Vector2 = positions[from_id]
			var b: Vector2 = positions[to_id]
			# Walked = both ends done (or from done into the node Noor actually unlocked).
			var walked: bool = GameState.is_chapter_completed(from_id) and (GameState.is_chapter_completed(to_id) or GameState.is_chapter_unlocked(to_id))
			if walked:
				draw_line(a, b, Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.14), 9.0, true)
				draw_line(a, b, Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.78), 2.5, true)
			elif GameState.is_chapter_completed(from_id):
				# A road that opened but wasn't taken — faint cold ink.
				draw_line(a, b, Color(UI.SIGNAL_BLUE.r, UI.SIGNAL_BLUE.g, UI.SIGNAL_BLUE.b, 0.30), 1.5, true)

func _draw_nodes(positions: Dictionary) -> void:
	var font: Font = UI.display_font()
	var pulse := 0.5 + 0.5 * sin(t * 2.4)
	var flicker := 0.85 + 0.15 * sin(t * 7.0)
	var visible_ids := _visible_chapter_ids()

	for chapter in chapters:
		var id: String = String(chapter.get("id", ""))
		if not positions.has(id) or not visible_ids.has(id):
			continue
		var pos: Vector2 = positions[id]
		var unlocked: bool = GameState.is_chapter_unlocked(id)
		var completed: bool = GameState.is_chapter_completed(id)

		if not unlocked and not completed:
			# Veiled neighbour — a faint sealed ink dot, no label.
			draw_circle(pos, 7.0, Color(0.05, 0.06, 0.08, 0.9))
			draw_arc(pos, 9.0, 0.0, TAU, 24, Color(0.34, 0.40, 0.50, 0.45), 1.0, true)
			continue

		if completed:
			# A lantern-mark that has been lit: warm amber seal.
			_glow(pos, NODE_RADIUS * 1.3, UI.AMBER, 0.10)
			draw_circle(pos, NODE_RADIUS * 0.55, Color(0.16, 0.11, 0.06, 0.95))
			draw_arc(pos, NODE_RADIUS * 0.62, 0.0, TAU, 40, UI.AMBER, 2.0, true)
			draw_circle(pos, NODE_RADIUS * 0.22, Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.9 * flicker))
		else:
			# Available — a live, pulsing flame waiting to be lit.
			_glow(pos, NODE_RADIUS * (1.6 + 0.4 * pulse), UI.AMBER, 0.10 + 0.07 * pulse)
			draw_circle(pos, NODE_RADIUS * 0.62, Color(0.20, 0.13, 0.06, 0.92))
			draw_arc(pos, NODE_RADIUS * 0.7, 0.0, TAU, 48, Color(1.0, 0.85, 0.55, 0.85 + 0.15 * pulse), 2.5, true)
			draw_circle(pos, NODE_RADIUS * 0.26, Color(1.0, 0.9, 0.65, flicker))

		# Place name (the chapter title) reads like a marked location on a chart.
		var label: String = String(chapter.get("title", chapter.get("map_label", "?")))
		var col: Color = Color(0.97, 0.88, 0.66, 1.0) if not completed else Color(0.84, 0.76, 0.60, 1.0)
		var label_pos := pos + Vector2(-LABEL_WIDTH * 0.5, NODE_RADIUS + 20.0)
		draw_string_outline(font, label_pos, label, HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, 17, 5, Color(0.0, 0.0, 0.0, 0.85))
		draw_string(font, label_pos, label, HORIZONTAL_ALIGNMENT_CENTER, LABEL_WIDTH, 17, col)

func _glow(center: Vector2, radius: float, color: Color, alpha: float) -> void:
	for i in range(5, 0, -1):
		var r := radius * float(i) / 5.0
		var a := alpha * (1.0 - float(i) / 6.0)
		draw_circle(center, r, Color(color.r, color.g, color.b, a))

func _select_node_at(point: Vector2) -> void:
	var positions := _chapter_positions()
	var visible_ids := _visible_chapter_ids()
	for chapter in chapters:
		var id: String = String(chapter.get("id", ""))
		if not positions.has(id) or not visible_ids.has(id):
			continue
		if point.distance_to(positions[id]) <= TAP_RADIUS and GameState.is_chapter_unlocked(id):
			chapter_selected.emit(id)
			return

func _chapter_positions() -> Dictionary:
	var result: Dictionary = {}
	var rect := _image_rect()
	for chapter in chapters:
		var id: String = String(chapter.get("id", ""))
		var position: Dictionary = chapter.get("map_position", {})
		var x: float = float(position.get("x", 0.5))
		var y: float = float(position.get("y", 0.5))
		result[id] = rect.position + Vector2(rect.size.x * x, rect.size.y * y)
	return result

func _visible_chapter_ids() -> Dictionary:
	var result: Dictionary = {}
	for chapter in chapters:
		var id: String = String(chapter.get("id", ""))
		if GameState.is_chapter_unlocked(id) or GameState.is_chapter_completed(id):
			result[id] = true
			for outgoing_id in StoryDatabase.get_outgoing_chapter_ids(id):
				result[String(outgoing_id)] = true
	return result
