extends InteractionBase

## "Wake the Lantern" v2 — *The Breath*.
## Spend one breath of fire in a single press-drag-release stroke, threading three memories
## in the order Father taught (start -> the line -> the end), without taking the straight road.
## Resource (breath) + gesture (trace) + deduction (order) + theme (the straight road).
## Canvas-drawn, no .tscn. Same InteractionBase contract; flags exit via _finish().

const NODE_R := 52.0

# --- tunables (from config.breath, with gentle defaults) ---
var drain_rate := 0.085
var dark_drain_mult := 1.6
var sip_correct := 0.22
var sip_wrong := 0.06
var relight_cost := 0.10
var straight_penalty := 2.0
var straight_band := 0.10
var drink_pad := 24.0
var linger_need := 0.35
var max_gutters := 3

# --- state ---
var nodes: Array = []
var solution: Array = []
var order: Array = []
var home_pos := Vector2.ZERO
var flame_pos := Vector2.ZERO
var stroke: PackedVector2Array = PackedVector2Array()
var dragging := false
var resolved := false
var breath := 1.0
var gutters := 0
var heard := 0.0
var clumsy := false
var linger_t := 0.0
var linger_node := -1
var motes: Array = []
var solve_sweep := 0.0
var flare := 0.0
var shake := 0.0
var t := 0.0
var flicker := 1.0
var _flick_target := 1.0
var _flick_timer := 0.0

var feedback_label: Label
var flare_rect: ColorRect

func _build() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	solution = config.get("solution", [])
	var b: Dictionary = config.get("breath", {})
	drain_rate = float(b.get("drain_rate", drain_rate))
	dark_drain_mult = float(b.get("dark_drain_mult", dark_drain_mult))
	sip_correct = float(b.get("sip_on_correct", sip_correct))
	sip_wrong = float(b.get("sip_on_wrong", sip_wrong))
	relight_cost = float(b.get("relight_cost", relight_cost))
	straight_penalty = float(b.get("straight_penalty", straight_penalty))
	straight_band = float(b.get("straight_band", straight_band))
	drink_pad = float(b.get("drink_radius_pad", drink_pad))
	linger_need = float(b.get("linger_seconds", linger_need))
	max_gutters = int(config.get("max_gutters", max_gutters))

	var frac_fallback := [Vector2(0.26, 0.34), Vector2(0.32, 0.56), Vector2(0.72, 0.50)]
	var raw: Array = config.get("nodes", [])
	for i in raw.size():
		var n: Dictionary = raw[i]
		var fr: Vector2 = frac_fallback[i % frac_fallback.size()]
		if n.has("frac"):
			var f: Array = n["frac"]
			fr = Vector2(float(f[0]), float(f[1]))
		nodes.append({
			"id": String(n.get("id", "")), "label": String(n.get("label", "")),
			"hint": String(n.get("hint", "")), "frac": fr,
			"lit": false, "bloom": 0.0, "reveal": 0.0,
		})

	# Header (ignore mouse so the whole field is one drag surface).
	var header := VBoxContainer.new()
	header.set_anchors_preset(Control.PRESET_TOP_WIDE)
	header.offset_left = 44
	header.offset_right = -44
	header.offset_top = 66
	header.add_theme_constant_override("separation", 6)
	header.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(header)
	var eye := UI.eyebrow("Prologue · The Lantern")
	eye.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(eye)
	var title := UI.display_label(String(config.get("title", "Wake the Lantern")), 32, UI.AMBER)
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(title)
	var prompt := UI.body_label(String(config.get("prompt", "")), 22, UI.PARCHMENT)
	prompt.mouse_filter = Control.MOUSE_FILTER_IGNORE
	header.add_child(prompt)

	# Footer feedback line.
	var footer := VBoxContainer.new()
	footer.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	footer.offset_left = 44
	footer.offset_right = -44
	footer.offset_top = -64
	footer.offset_bottom = -28
	footer.alignment = BoxContainer.ALIGNMENT_END
	footer.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(footer)
	feedback_label = UI.body_label("Press the ember. Spend the breath in one stroke.", 19, UI.MUTED)
	feedback_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	feedback_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
	footer.add_child(feedback_label)

	flare_rect = ColorRect.new()
	flare_rect.color = Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.0)
	flare_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	flare_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(flare_rect)

	resized.connect(_layout)
	call_deferred("_layout")
	set_process(true)

func _layout() -> void:
	if size == Vector2.ZERO:
		return
	home_pos = Vector2(size.x * 0.5, size.y * 0.84)
	if not dragging and order.is_empty():
		flame_pos = home_pos
	queue_redraw()

func _node_center(n: Dictionary) -> Vector2:
	return size * (n["frac"] as Vector2)

# ----------------------------- input -----------------------------
func _gui_input(e: InputEvent) -> void:
	if resolved:
		return
	if e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT:
		if e.pressed: _try_grab(e.position)
		else: _release()
	elif e is InputEventScreenTouch:
		if e.pressed: _try_grab(e.position)
		else: _release()
	elif (e is InputEventMouseMotion or e is InputEventScreenDrag) and dragging:
		flame_pos = e.position

func _try_grab(p: Vector2) -> void:
	if p.distance_to(flame_pos) <= NODE_R * 1.8 or p.distance_to(home_pos) <= NODE_R * 1.8:
		dragging = true
		flame_pos = p
		if order.is_empty():
			stroke = PackedVector2Array([home_pos])
			AudioDirector.play_sfx("breath_in")
		else:
			breath = maxf(0.0, breath - relight_cost)
			clumsy = true

func _release() -> void:
	if not dragging:
		return
	dragging = false
	linger_node = -1
	linger_t = 0.0
	if not resolved:
		flame_pos = _last_lit_pos()
	queue_redraw()

# --------------------------- per-frame ---------------------------
func _process(delta: float) -> void:
	t += delta
	# flame flicker
	_flick_timer -= delta
	if _flick_timer <= 0.0:
		_flick_target = randf_range(0.6, 1.15)
		_flick_timer = randf_range(0.05, 0.16)
	flicker = lerpf(flicker, _flick_target * (0.85 + 0.15 * sin(t * 5.0)), clampf(delta * 12.0, 0.0, 1.0))

	if shake > 0.0: shake = maxf(0.0, shake - delta * 6.0)
	if flare > 0.0: flare = maxf(0.0, flare - delta * 1.3)
	for n in nodes:
		n["bloom"] = maxf(0.0, n["bloom"] - delta * 2.0)
		var want := 1.0 if (linger_node >= 0 and nodes[linger_node] == n) else 0.0
		n["reveal"] = move_toward(n["reveal"], want, delta * 3.0)
	_step_motes(delta)
	flare_rect.color.a = flare * 0.28

	if dragging and not resolved:
		if stroke.is_empty() or stroke[stroke.size() - 1].distance_to(flame_pos) > 7.0:
			stroke.append(flame_pos)

		var near := _nearest_unlit_node(flame_pos)
		var near_d := 99999.0
		if near >= 0:
			near_d = _node_center(nodes[near]).distance_to(flame_pos)
		var in_dark := near < 0 or near_d > NODE_R + drink_pad + 40.0
		var drain := drain_rate * (dark_drain_mult if in_dark else 1.0)

		# System C — the straight road
		var cx := size.x * 0.5
		if absf(flame_pos.x - cx) < size.x * straight_band and flame_pos.y < home_pos.y - 60.0:
			drain *= straight_penalty
			heard = minf(1.0, heard + delta * 0.5)
			clumsy = true
			if int(t * 6.0) % 4 == 0:
				AudioDirector.play_sfx("straight_warn")
		breath = maxf(0.0, breath - drain * delta)

		# linger to drink
		if near >= 0 and near_d <= NODE_R + drink_pad:
			if near == linger_node:
				linger_t += delta
			else:
				linger_node = near
				linger_t = 0.0
			if linger_t >= linger_need:
				_drink(near)
		else:
			linger_node = -1
			linger_t = 0.0

		if breath <= 0.0:
			_gutter()

	if solve_sweep > 0.0 and solve_sweep < 1.0:
		solve_sweep = minf(1.0, solve_sweep + delta * 2.0)
	queue_redraw()

func _drink(i: int) -> void:
	nodes[i]["lit"] = true
	nodes[i]["bloom"] = 1.0
	order.append(nodes[i]["id"])
	flame_pos = _node_center(nodes[i])
	stroke.append(flame_pos)
	_spawn_motes(flame_pos)
	var idx := order.size() - 1
	var correct := idx < solution.size() and String(solution[idx]) == String(nodes[i]["id"])
	if correct:
		breath = minf(1.0, breath + sip_correct)
		AudioDirector.play_sfx("drink")
	else:
		breath = minf(1.0, breath + sip_wrong)
		clumsy = true
		AudioDirector.play_sfx("drink_off")
	linger_node = -1
	linger_t = 0.0
	if order.size() >= nodes.size():
		_evaluate()

func _evaluate() -> void:
	if _order_matches():
		_win()
	else:
		feedback_label.label_settings.font_color = UI.EMBER
		feedback_label.text = String(config.get("fail", "The road doubles back on itself."))
		var keep := _correct_prefix_len()
		order = order.slice(0, keep)
		for n in nodes:
			n["lit"] = order.has(n["id"])
		clumsy = true
		flame_pos = _last_lit_pos()

func _gutter() -> void:
	gutters += 1
	clumsy = true
	AudioDirector.play_sfx("gutter")
	shake = 1.0
	dragging = false
	if gutters >= max_gutters:
		_win(true)
		return
	feedback_label.label_settings.font_color = UI.MUTED
	if gutters >= 2:
		feedback_label.text = String(config.get("father_hint", config.get("gutter", "")))
	else:
		feedback_label.text = String(config.get("gutter", "The breath gutters out."))
	order.clear()
	stroke = PackedVector2Array()
	for n in nodes:
		n["lit"] = false
	flame_pos = home_pos
	breath = 0.55

func _win(forced := false) -> void:
	if resolved:
		return
	resolved = true
	dragging = false
	solve_sweep = 0.001
	flare = 1.0
	shake = 0.0
	AudioDirector.play_sfx("lantern")
	feedback_label.label_settings.font_color = UI.AMBER
	feedback_label.text = String(config.get("success", "The lantern exhales."))
	var key := "on_win"
	if forced or clumsy or gutters > 0:
		key = "on_grind"
	if heard >= 1.0 and config.has("on_heard"):
		key = "on_heard"
	await get_tree().create_timer(1.5).timeout
	AudioDirector.play_sfx("confirm")
	_finish("win", config.get(key, config.get("on_win", {})))

# ----------------------------- helpers -----------------------------
func _nearest_unlit_node(p: Vector2) -> int:
	var best := -1
	var best_d := 99999.0
	for i in nodes.size():
		if nodes[i]["lit"]:
			continue
		var d := _node_center(nodes[i]).distance_to(p)
		if d < best_d:
			best_d = d
			best = i
	return best

func _last_lit_pos() -> Vector2:
	if order.is_empty():
		return home_pos
	var last_id: String = order[order.size() - 1]
	for n in nodes:
		if n["id"] == last_id:
			return _node_center(n)
	return home_pos

func _order_matches() -> bool:
	if order.size() != solution.size():
		return false
	for i in solution.size():
		if String(order[i]) != String(solution[i]):
			return false
	return true

func _correct_prefix_len() -> int:
	var n := 0
	for i in order.size():
		if i < solution.size() and String(order[i]) == String(solution[i]):
			n += 1
		else:
			break
	return n

func _spawn_motes(p: Vector2) -> void:
	for i in range(5):
		motes.append({
			"pos": p + Vector2(randf_range(-12, 12), randf_range(-8, 8)),
			"vel": Vector2(randf_range(-18, 18), randf_range(-70, -34)),
			"life": 1.0,
		})

func _step_motes(delta: float) -> void:
	for m in motes:
		m["pos"] += m["vel"] * delta
		m["vel"] *= 0.96
		m["life"] -= delta * 1.3
	motes = motes.filter(func(m): return m["life"] > 0.0)

# ------------------------------ draw ------------------------------
func _draw() -> void:
	if size == Vector2.ZERO:
		return
	if shake > 0.0:
		draw_set_transform(Vector2(sin(t * 60.0) * 5.0 * shake, cos(t * 70.0) * 4.0 * shake))
	var pulse := 0.5 + 0.5 * sin(t * 2.2)
	_draw_straight_road(pulse)
	_draw_trail()
	_draw_nodes(pulse)
	_draw_flame()
	_draw_motes()
	_draw_breath_gauge()
	if shake > 0.0:
		draw_set_transform(Vector2.ZERO)

func _draw_straight_road(pulse: float) -> void:
	var cx := size.x * 0.5
	var top := size.y * 0.20
	var heat := 0.10 + heard * 0.7
	var col := Color(UI.SIGNAL_BLUE.r, UI.SIGNAL_BLUE.g, UI.SIGNAL_BLUE.b, heat * (0.7 + 0.3 * pulse))
	draw_dashed_line(Vector2(cx, home_pos.y), Vector2(cx, top), col, 2.0 + heard * 2.0, 14.0, true)

func _draw_trail() -> void:
	if stroke.size() >= 2:
		var a := 0.30 + 0.30 * breath
		if solve_sweep > 0.0:
			a = 0.85
		draw_polyline(stroke, Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, a), 3.0, true)
	# brighter committed road through the lit nodes, in order
	var pts: PackedVector2Array = [home_pos]
	for id in order:
		for n in nodes:
			if n["id"] == id:
				pts.append(_node_center(n))
	if pts.size() >= 2:
		var bright := 0.5 + 0.5 * solve_sweep
		draw_polyline(pts, Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.18), 9.0, true)
		draw_polyline(pts, Color(1.0, 0.86, 0.55, bright), 2.5, true)

func _draw_nodes(pulse: float) -> void:
	var body := UI.body_font()
	for n in nodes:
		var c := _node_center(n)
		if n["lit"]:
			var bloom: float = n["bloom"]
			_draw_glow(c, NODE_R * (1.2 + 0.8 * bloom), UI.AMBER, 0.4 + 0.3 * bloom)
			draw_circle(c, NODE_R * 0.55, Color(0.22, 0.15, 0.07, 0.95))
			draw_arc(c, NODE_R * 0.62, 0.0, TAU, 40, UI.AMBER, 2.5, true)
		else:
			draw_circle(c, NODE_R * 0.5, Color(0.07, 0.08, 0.10, 0.85))
			draw_arc(c, NODE_R * 0.6, 0.0, TAU, 40, Color(UI.SIGNAL_BLUE.r, UI.SIGNAL_BLUE.g, UI.SIGNAL_BLUE.b, 0.5 + 0.3 * pulse), 1.5, true)
		var label: String = n["label"]
		var lcol: Color = UI.PARCHMENT if n["lit"] else UI.MUTED
		var lw := body.get_string_size(label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20).x
		draw_string(body, c + Vector2(-lw * 0.5, NODE_R + 4.0), label, HORIZONTAL_ALIGNMENT_LEFT, -1, 20, lcol)
		# proximity-revealed hint
		var rev: float = n["reveal"]
		if rev > 0.02 and not n["lit"]:
			var hint: String = n["hint"]
			draw_string(body, c + Vector2(-150.0, NODE_R + 30.0), hint, HORIZONTAL_ALIGNMENT_CENTER, 300.0, 15, Color(0.78, 0.80, 0.86, rev * 0.9))

func _draw_flame() -> void:
	# ember (home) when idle
	if order.is_empty() and not dragging:
		_draw_glow(home_pos, NODE_R * 0.9, UI.EMBER, 0.3)
	var col := UI.EMBER.lerp(UI.AMBER, breath)
	var r := (16.0 + 14.0 * breath) * (0.9 + 0.2 * flicker)
	_draw_glow(flame_pos, r * (2.0 + flare * 2.0), col, 0.4 * flicker + flare * 0.3)
	draw_circle(flame_pos, r, Color(col.r, col.g, col.b, 0.95))
	draw_circle(flame_pos, r * 0.5, Color(1.0, 0.95, 0.8, flicker))

func _draw_motes() -> void:
	for m in motes:
		var l: float = m["life"]
		draw_circle(m["pos"], 2.5 * l, Color(1.0, 0.88, 0.6, l * 0.8))

func _draw_breath_gauge() -> void:
	var mx := 48.0
	var y := size.y * 0.90
	var w := size.x - mx * 2.0
	draw_rect(Rect2(Vector2(mx, y), Vector2(w, 5.0)), Color(0.10, 0.10, 0.12, 0.8))
	var fill_col := UI.AMBER
	if breath < 0.15:
		fill_col = UI.BLOOD.lerp(UI.EMBER, breath / 0.15)
	elif breath < 0.4:
		fill_col = UI.EMBER.lerp(UI.AMBER, (breath - 0.15) / 0.25)
	var tremor := 0.0
	if breath < 0.25:
		tremor = sin(t * 30.0) * 1.5
	draw_rect(Rect2(Vector2(mx, y + tremor), Vector2(w * breath, 5.0)), fill_col)

func _draw_glow(center: Vector2, radius: float, color: Color, alpha: float) -> void:
	var steps := 5
	for i in range(steps, 0, -1):
		var rr := radius * float(i) / float(steps)
		var a := alpha * (1.0 - float(i) / float(steps + 1))
		draw_circle(center, rr, Color(color.r, color.g, color.b, a))
