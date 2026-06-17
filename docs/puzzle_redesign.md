# REDESIGN — Prologue 1 Interaction: **"Wake the Lantern"** (v2: *The Breath*)

> Replaces the shallow "drag flame onto 3 nodes in order" in `scripts/interactions/LightTrace.gd`. Same file, same `InteractionBase` contract (`setup()` → `_build()` → `_finish()`), same `InteractionRegistry` type key `"light_trace"`, same `GameState.apply_effects()` exit path, same `AudioDirector` SFX. Canvas-drawn (`_draw`), no `.tscn`, fully style-controlled. This is the **template interaction** — §10 generalizes it.

---

## 0. The problem with v1 (what we're fixing, with line cites)

Reading `LightTrace.gd` as it stands:
- **No real skill or discovery.** `_light_node()` (L133) just appends to `current_order`; the only thing you can get wrong is *ordering*, and the order is handed to you literally in the prompt: *"where you begin, the line you follow, where it ends."* The three nodes already sit in fixed `FRACTIONS` (L11), so it's three taps, left-to-right-ish, press a button. There is no moment of figuring anything out.
- **The flame does nothing.** It's a draggable circle that snaps to the last node (`_rest_flame`, L142). It carries no resource, no state, no risk. Dragging vs. tapping are identical (`_gui_input` accepts both, L104–123), so the "tactile" verb is cosmetic.
- **Failure is toothless and confusing.** Wrong order keeps the correct prefix (L166–172) — fine — but the *fantasy* (a dying flame you're nursing) is never expressed mechanically. And `max_attempts` auto-wins (L173) with a line that contradicts the others.
- **The juice is one `flare` float** (L100) and a static glow. No screen response, no flame physics, no audio variety (`"lantern"`/`"fail"` only).
- **It doesn't teach the game.** P1 is the tutorial chapter; the lantern-map and "do not follow the straight road" (Eli's line in `prologue_01.beats[1]`) are the spine of the whole game. v1 teaches *nothing* about reading the living map.

The redesign keeps every external contract intact (so `Main.gd` / `InteractionRegistry` / `chapters.json` need only a data-block swap) but rebuilds the **core verb** into something with depth.

---

## 1. The core mechanic — *one continuous breath of light through the dead map*

**Player fantasy (unchanged, deepened):** *You hold your dead father's lantern. It has one last breath of fire in it. You have to spend that single breath in one unbroken stroke — start, thread, destination — the way he taught you to read any road — before the flame runs out. Pull it too straight and the map punishes you for taking the easy line.*

The redesign turns three discrete taps into **one resource-managed gesture-trace** with three fused systems:

### System A — The Breath (a depleting light resource)
The flame is no longer an infinite draggable dot. It is a **single charge of amber light** with a `breath` value (1.0 → 0.0). The instant you press the **Ember** (the live coal at the lantern's mouth, home position) and start dragging, the breath begins to *spend* — slowly while you move deliberately, **faster while the flame is in open dark** (not near a memory), and it *refills a sip* each time you successfully "drink" a memory. So the puzzle is: **plan a route that visits all three memories before the breath gutters out**, lingering on each to drink, never wandering. This is the satisfying part — it's a tiny *line-drawing-under-pressure* puzzle, not a quiz. It rewards a confident, economical stroke (exactly the feeling of a hand that knows the road).

### System B — The Order (Father's lesson, now *derivable*, not stated)
The solution order is still `tin_star → blue_thread → glass_bird`, but the prompt **no longer spells it out as start/thread/end**. Instead each memory carries a `hint` (already in the data) and the order is *teachable through the objects themselves*:
- **Tin Star** = Father's badge — *"Always know where you start."* → the BEGINNING.
- **Blue Thread** = the thread tied to Eli's wrist *"so the dark couldn't take him quietly"* → the LINE you follow (it's literally a thread/line — the connective middle).
- **Glass Bird** = *"the last thing of his you still have"* → the END / destination.

You drink them in that order in one stroke. Drink out of order and the breath you spent on the wrong reach is *wasted* (it doesn't refill), pushing you toward gutter — so wrong order is punished by the **resource**, not by a hard "WRONG" buzzer. Discovery: the player works out the order from the meanings, and the resource turns "thinking" into "thinking under a dwindling light."

### System C — The Straight Road (the diegetic twist that makes it *this game*)
A faint **straight blue line** runs vertically through the play area from the Ember up toward the top of the screen — the "easy road," visually the shortest path. Eli's warning (`beats[1]`: *"do not follow the straight road"*) is foreshadowed *as a mechanic here*: if your drawn trace runs too close to that straight blue line for too long (you tried to cut straight up instead of threading the memories), the line flares cold blue, the breath **drains double**, and a Warden-static whisper ticks up a hidden `heard` meter. It's optional/avoidable, but a player who tries to "just go straight" learns viscerally — one chapter before the story says it out loud — that the straight road costs you. This single feature is what makes the interaction *carry theme*, and it's almost free (one distance check per frame).

**Why this is satisfying:** it fuses *spatial planning* (route), *deduction* (order from meaning), and *resource tension* (breath), and every one of the three has a clean physical readout (the flame, the trail, the breath gauge). It's the difference between a quiz and a *performance you can do well or clumsily*.

---

## 2. Moment-to-moment input (mouse now → touch later)

**One verb: press-hold-drag-release.** Identical on desktop and iPhone — this is the whole point of choosing it for the tutorial.

1. **Press** on the Ember (home, `HOME_FRACTION = (0.5, 0.86)`). The flame is born on your cursor/finger; `breath` starts spending. SFX `breath_in` (the lantern drawing air).
2. **Drag** the flame through the dark toward a memory. A live **amber trail** (a `Line2D`-style polyline, drawn in `_draw`) records your stroke. Moving through dark spends breath at the open-dark rate; the trail thins/cools as breath drops.
3. **Hover a memory ~0.35 s** ("linger to drink"): the memory *warms*, you hear `drink` (a soft intake/chime), the breath gets a **sip back**, and the node locks lit. You cannot drink the same node twice. Drinking the *next correct* node in sequence sips more breath back than drinking an out-of-order one (gentle nudge).
4. **Continue in one stroke** to the next memory. You do **not** have to release between memories (v1 forced this; here a single fluid stroke is the ideal line). Releasing early "drops the breath": the flame falls back to the Ember, breath partially recovers, and you can re-attempt the stroke — but each fresh draw from the Ember costs a fixed `relight_cost`, so dithering is mildly penalized (anti-frustration: it's a *sip*, not a wall).
5. When all three are lit **in the correct order with breath remaining**, the lantern **flares and resolves automatically** — no separate "Light it" button (v1 had one, L77; we delete it; the gesture *is* the commit). If you light all three in the *wrong* order, they stay lit but the lantern won't catch — a feedback line tells you *"the road doesn't hold; it doubles back on itself"* and you re-draw.

**Input mapping detail (touch-parity):**
- Desktop: `InputEventMouseButton` press/release + `InputEventMouseMotion` (as today, L104–123).
- iPhone: add the `InputEventScreenTouch` / `InputEventScreenDrag` branch (MapView already does the touch branch, `MapView.gd:26`). Hit radii are generous (`NODE_R = 52`, drink radius `NODE_R + 24`) so a fingertip works; nothing relies on hover-without-press (there is no hover on touch — "linger to drink" is satisfied by *dragging onto and pausing over*, which works identically with a finger held down).

---

## 3. Layered UI layout (portrait 1170×2532, style-bible compliant)

Everything obeys `docs/visual_style_guide.md`: heavy ink, one amber key, sparse signal-blue, bottom band quiet. All sizes via `UI._sz()` scaling; colors are `UI.AMBER / SIGNAL_BLUE / PARCHMENT / EMBER / MUTED / INK`.

```
┌─────────────────────────────────────┐  y≈0.00
│  eyebrow:  "PROLOGUE · THE LANTERN"  │   (UI.eyebrow — cold blue, letterspaced)
│  title:    Wake the Lantern          │   (UI.display_label 34, AMBER)
│  prompt:   "It has one breath left.  │   (UI.body_label 22, PARCHMENT)
│   Spend it the way Father taught you │
│   to read a road."                   │
├─────────────────────────────────────┤  y≈0.16  ← header VBox, MOUSE_FILTER_IGNORE
│                                       │
│        · Tin Star (0.24,0.34)         │
│            (cold ring, blue label)    │
│                                       │
│   the faint STRAIGHT BLUE ROAD runs   │   ← drawn first, behind everything,
│   up the center as a dim dashed line  │     8% alpha; flares if abused (System C)
│                                       │
│  · Blue Thread          · Glass Bird  │
│    (0.30,0.55)            (0.72,0.50)  │
│                                       │
│             ✶ the FLAME ✶             │   ← lives on cursor while dragging;
│           (amber trail behind)        │     otherwise resting at the Ember
│                                       │
│            ◉ the EMBER (home)         │  y≈0.86  HOME_FRACTION=(0.5,0.86)
├─────────────────────────────────────┤
│  ▓▓▓▓▓▓▓▓░░░░  BREATH gauge          │  y≈0.92  thin amber bar, bottom-anchored,
│  feedback: "..." (one poetic line)    │          drains L→R; turns ember/blood when low
└─────────────────────────────────────┘  y≈1.00
```

**Z-order (draw order in `_draw`, back→front):**
1. The **straight-road** dim blue guide line (System C) + a soft ink vignette so the play area reads darker than the header.
2. **Committed trail** (amber polyline through drunk nodes) + the **live drag trail** (current stroke), both drawn with `draw_polyline(...antialiased)`.
3. **Memory nodes** (cold/unlit = thin signal-blue ring + parchment-muted label; lit = amber glow + warm fill + parchment label) — reuse v1's `_draw_glow` (L239) and node art (L218–231), upgraded.
4. The **Ember** at home (a small banked coal, dim amber) — the grab target when idle.
5. The **flame** itself — a layered glow (`_draw_glow`) + hot core, *scaled by current `breath`* so a low flame is visibly smaller and redder (`lerp(EMBER, AMBER, breath)`).
6. The **breath gauge** (bottom): a 1px-tall amber bar filled `breath` wide; tints toward `UI.EMBER` below 0.4 and a whisper of `UI.BLOOD` below 0.15 (the one sanctioned rare use of blood — a true-tragedy micro-beat).

**Header/footer are `Control` + `VBoxContainer` with `MOUSE_FILTER_IGNORE`** (as v1 did, L53/59) so the entire ink field underneath stays one big drag surface. The interaction root keeps `MOUSE_FILTER_STOP` (L32).

---

## 4. Escalating difficulty & discovery (within one ~75-second tutorial)

This is the tutorial chapter, so escalation is *gentle and self-revealing*, in three internal phases driven by data, not new code paths:

- **Phase 1 — "It breathes" (free).** First press: the breath bar appears with a one-time ghost line *showing the flame falling back to the Ember if you let go* — taught by *doing*, not text. The first drink is very forgiving (large drink radius, big sip-back). Goal: learn press-drag-drink-release.
- **Phase 2 — "Read the road" (the deduction).** The three hints are the only guidance to order. The trail makes your hypothesis visible before it's "graded," so you can read your own attempted line (v1 had this idea, L209; we keep and strengthen it). Wrong order = wasted breath, not a buzzer, so experimentation is cheap but not free.
- **Phase 3 — "Don't go straight" (the twist).** Once any player tries to shortcut up the center toward the bright top, System C bites — the straight road flares cold, breath double-drains, a faint static-whisper plays. This is the *aha* that the game's central rule (avoid the straight road) is real. It is **optional** — a clean threading stroke never triggers it — so it rewards the careful and instructs the reckless.

Hidden difficulty knobs in the data (`drain_rate`, `dark_drain_mult`, `sip_on_correct`, `sip_on_wrong`, `straight_penalty`, `relight_cost`) let us tune *every* later light-based interaction from JSON without touching code — see §9.

---

## 5. Hints that aren't hand-holdy

Three diegetic, escalating, non-modal hints — **no tutorial walls, no arrows**:
1. **The hints already on the objects** (`nodes[i].hint`) appear under a node only when the flame *lingers near it* (proximity-revealed, like blowing dust off a memory). So you discover meaning by exploring with the flame, not by reading a wall of text.
2. **The trail is the hint.** Seeing your own crooked line teaches you the straight one. No system tells you "wrong order" — the *breath running low* tells you your route was wasteful.
3. **Father's whisper as a soft floor.** If `breath` gutters out **twice** without solving, the lantern exhales a single remembered line of Father's in `UI.SIGNAL_BLUE` italic-feel (data field `father_hint`, e.g. *"Start where you stand, child. Then follow the line. The end is the last thing you can't let go."*) — this *encodes* the order (badge→thread→bird) poetically without ever saying the IDs. It's a kindness, fired only on real struggle, and it's character, not UI.

---

## 6. Juicy feedback (light · motion · sound · screen)

Everything below is cheap (canvas draws, tweens, one `Camera2D`-free screen-shake via `content offset`, existing SFX) and on-style.

**Light:**
- The flame is a **living flicker** — port `LanternGlow.gd`'s flicker model (`_flicker_target` random jumps + layered `sin` breathing, `LanternGlow.gd:42–53`) into the flame's intensity so it never sits still. Reuse it verbatim; it already exists and is on-style.
- **Drink a memory:** the node does an amber *bloom* (glow radius tweens up then settles) and emits a few rising spark particles (3–5 tiny `draw_circle` motes animated in `_process`). The trail segment to that node thickens and brightens — you're "filling the channel."
- **Solve:** the whole committed trail ignites root-to-tip (a sweep where the polyline brightens from Ember outward over ~0.5 s), then a single **amber flare** washes the screen (a full-rect `ColorRect` amber at ~0.25 alpha tweening to 0), and the map "opens" — a few **signal-blue veins** draw outward from the center along the solved path (foreshadowing the world map). This realizes the existing `success` string: *"the paper map opens like a wound, drawing the first road in blue fire."*

**Motion / screen response:**
- **Low breath (<0.25):** a slow, shallow vignette pulse + the flame visibly shrinks and reddens; the breath bar gets a faint tremor. Dread without a timer number.
- **Gutter (breath hits 0 before solving):** a quick hard darken (screen dims ~0.4 for 0.2 s), the flame collapses to the Ember with a small downward "drop," tiny screen-shake (±4 px for 0.15 s via tweening `content_root` or the interaction's own `position`). Then it re-banks at the Ember at partial breath — recoverable.
- **Straight-road abuse:** the dim blue guide line *snaps bright* and a cold blue pulse runs up it; the flame edges go cold for that moment. Reads as the city itself disapproving.

**Sound (extend `AudioDirector.SFX` — see §8):**
| Cue | When | Note |
|---|---|---|
| `breath_in` | press / relight | soft draw of air; reuse `lantern` if no new asset |
| `drink` | each correct drink | warm low chime / intake |
| `drink_off` | out-of-order drink | duller, "wrong key" version of `drink` (or reuse `fail` at low volume) |
| `straight_warn` | straight-road abuse | cold static tick (reuse `fail`, pitched/quiet) |
| `gutter` | breath hits 0 | the flame dying (reuse `fail`) |
| `lantern` | solve flare | existing `sfx_lantern.mp3` — the big exhale |
| `confirm` | resolve → handoff | existing |

> **Scope-honest audio:** ship day-one mapping every new cue to an existing file via `AudioDirector.play_sfx(key, volume_db)` with volume/pitch variation; add dedicated `.mp3`s later. No engine change needed beyond a few `SFX` dict entries.

---

## 7. Win / partial / fail states & GameState consequences

All outcomes exit through the **unchanged** `_finish(outcome, effects)` → `Main.gd._on_interaction_finished` → `GameState.apply_effects()` path (verified: `InteractionBase.gd:25`, `Main.gd:352`, `GameState.gd:122`). P1 is the teaching chapter so **no fate change and no game-over** — consequences are *flags* that later chapters can read.

| State | Trigger | Effects written | Story meaning |
|---|---|---|---|
| **WIN (clean)** | All 3 drunk in correct order, breath > 0, straight road never abused | `on_win` → `flags.lantern_awake=true` | The map opens true. The default. |
| **WIN (clumsy)** | Solved, but breath gutted ≥1 time OR straight-road triggered OR solved after the `father_hint` floor | `on_grind` → `flags.lantern_awake=true, lantern_woke_clumsily=true` | A tiny future-readable scar (supports the "lantern has a cost" arc). |
| **WIN (heard)** *(new, optional)* | Solved but straight-road abused past a threshold (`heard` meter filled) | `on_win` + `flags.straight_road_warned=true` | Seeds the central theme: she was *told* and learns it costs. A later chapter can callback. |
| **Soft fail (recoverable, in-frame)** | Breath gutters before solve, or wrong full order | none yet — re-bank at Ember, partial breath, re-draw | Failure is *the flame dying in your hands*, not a screen. Teaches by retry. |
| **Floor grant** | Gutter ≥ `max_gutters` (default 3) | auto-resolve as **WIN (clumsy)** | Anti-frustration. The flame "steadies, clumsy but lit." Never blocks progress. |

After resolve, `active_interaction_done=true` and `_show_chapter_beat()` returns to P1's existing neutral fate choice (`comfort_mother / study_map / take_knife`). **`binds_choice` stays `false`** for this interaction (it does not produce the choice — `weight_bridge` is the one that does).

All flags persist via `GameState.save_game()` inside `apply_effects()` (`GameState.gd:126`), so a map round-trip never loses the lantern's awake state (closes the "A8 persistence" concern noted in `mechanics_design.md §4.7`).

---

## 8. `chapters.json` data block (drop-in replacement for `prologue_01.interaction`)

Backward compatible: same `type:"light_trace"`, same `on_win`/`on_grind`, same `nodes`. New fields are all optional with sane code defaults so older saves/blocks still run.

```json
"interaction": {
  "type": "light_trace",
  "title": "Wake the Lantern",
  "prompt": "It has one breath of fire left. Spend it in a single stroke — the way Father taught you to read any road.",
  "success": "The lantern exhales. The paper map opens like a wound, drawing the first road in blue fire.",
  "fail": "The flame thins in your hand. The road you drew doubles back on itself and forgets where it was going.",
  "gutter": "The breath gutters out. The dark leans in, then lets you try once more.",
  "straight_warn": "The straight road brightens, eager. Something far below turns its head.",
  "father_hint": "Start where you stand, child. Then follow the line he wore. The end is the last of him you cannot let go.",
  "nodes": [
    { "id": "tin_star",    "label": "Tin Star",    "frac": [0.24, 0.34], "hint": "His badge. 'Always know where you start.'" },
    { "id": "blue_thread", "label": "Blue Thread",  "frac": [0.30, 0.55], "hint": "The thread you tied to Eli's wrist so the dark couldn't take him quietly." },
    { "id": "glass_bird",  "label": "Glass Bird",   "frac": [0.72, 0.50], "hint": "The toy he broke the night he stopped fearing thunder. The last thing of his you still have." }
  ],
  "solution": ["tin_star", "blue_thread", "glass_bird"],

  "breath": {
    "drain_rate":       0.085,
    "dark_drain_mult":  1.6,
    "sip_on_correct":   0.22,
    "sip_on_wrong":     0.06,
    "relight_cost":     0.10,
    "straight_penalty": 2.0,
    "straight_band":    0.10,
    "drink_radius_pad": 24,
    "linger_seconds":   0.35
  },
  "max_gutters": 3,
  "binds_choice": false,

  "on_win":   { "flags": { "lantern_awake": true } },
  "on_grind": { "flags": { "lantern_awake": true, "lantern_woke_clumsily": true } },
  "on_heard": { "flags": { "lantern_awake": true, "straight_road_warned": true } }
}
```
*Field meanings:* `drain_rate` = breath/sec while threading; `dark_drain_mult` = multiplier when the flame is in open dark (not near a node); `sip_on_correct/wrong` = breath refunded per drink; `relight_cost` = breath lost each time you re-grab from the Ember; `straight_penalty` = extra drain multiplier inside the straight-road band; `straight_band` = half-width (fraction of screen width) of the forbidden center corridor; `linger_seconds` = hold-over time to drink. `frac` per node is now data-driven (v1 hard-coded `FRACTIONS`, `LightTrace.gd:11`) so layouts vary per chapter.

---

## 9. Godot node / draw + signal sketch (engineer-ready, `LightTrace.gd` rewrite)

Pure canvas (no `.tscn`), `extends InteractionBase`. Reuses `UI`, `AudioDirector`, and `LanternGlow`'s flicker math.

```
LightTrace (InteractionBase / Control, MOUSE_FILTER_STOP, FULL_RECT)
├─ Header VBox        (IGNORE)  eyebrow + title + prompt        (UI.* labels)
├─ [ canvas play field — drawn in _draw(), no child nodes ]
│     • straight-road guide line (dim blue, System C)
│     • committed trail + live drag trail (draw_polyline)
│     • memory nodes (cold/lit) + proximity-revealed hints
│     • the Ember (home) + the flame (breath-scaled glow+core)
│     • spark motes on drink (transient, animated in _process)
├─ Footer VBox        (IGNORE)  breath gauge + one feedback line
└─ FlareRect (ColorRect, IGNORE, a=0)  full-screen amber wash on solve
```

```gdscript
extends InteractionBase
## "Wake the Lantern" v2 — spend one breath of light in a single stroke,
## threading three memories in the order Father taught (start→line→end),
## without taking the straight road. Resource + gesture + deduction, canvas-drawn.

const NODE_R := 52.0

# --- tunables (filled from config.breath, with defaults) ---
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
var nodes: Array = []            # [{id,label,hint,frac,lit,bloom,reveal}]
var solution: Array = []
var order: Array = []            # ids drunk, in the order drunk
var home_pos := Vector2.ZERO
var flame_pos := Vector2.ZERO
var dragging := false
var resolved := false
var breath := 1.0
var gutters := 0
var heard := 0.0                 # straight-road abuse meter (0..1)
var clumsy := false              # any gutter / straight abuse → on_grind
var linger_t := 0.0
var linger_node := -1
var motes: Array = []            # [{pos,vel,life}]
var solve_sweep := 0.0           # 0..1 win trail ignition
var flare := 0.0                 # win screen wash
var shake := 0.0
var t := 0.0
var prompt_label: Label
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

    for n in config.get("nodes", []):
        var fr: Variant = n.get("frac", [0.5, 0.5])
        nodes.append({
            "id": String(n.get("id","")), "label": String(n.get("label","")),
            "hint": String(n.get("hint","")), "frac": Vector2(fr[0], fr[1]),
            "lit": false, "bloom": 0.0, "reveal": 0.0,
        })

    # header + footer (IGNORE mouse) — same pattern as v1; details omitted for brevity
    _build_header()           # eyebrow + title + UI.body_label(prompt)
    _build_footer()           # breath gauge area + feedback_label
    flare_rect = ColorRect.new()
    flare_rect.color = Color(UI.AMBER.r, UI.AMBER.g, UI.AMBER.b, 0.0)
    flare_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
    flare_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
    add_child(flare_rect)

    resized.connect(_layout); call_deferred("_layout"); set_process(true)

func _layout() -> void:
    if size == Vector2.ZERO: return
    home_pos = Vector2(size.x * 0.5, size.y * 0.86)
    if not dragging and order.is_empty(): flame_pos = home_pos
    queue_redraw()

func _node_center(n: Dictionary) -> Vector2: return size * (n["frac"] as Vector2)

# ---------------- input (mouse now, touch parity) ----------------
func _gui_input(e: InputEvent) -> void:
    if resolved: return
    if (e is InputEventMouseButton and e.button_index == MOUSE_BUTTON_LEFT) :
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
        if order.is_empty(): AudioDirector.play_sfx("breath_in")
        else:
            breath = maxf(0.0, breath - relight_cost)   # re-grab costs a sip
            clumsy = true

func _release() -> void:
    if not dragging: return
    dragging = false
    linger_node = -1; linger_t = 0.0
    if not resolved:
        flame_pos = _last_lit_pos()                      # flame falls home/last node
    queue_redraw()

# ---------------- per-frame: breath, drink, straight road, juice ----------------
func _process(delta: float) -> void:
    t += delta
    if shake > 0.0: shake = maxf(0.0, shake - delta * 6.0)
    for n in nodes: n["bloom"] = maxf(0.0, n["bloom"] - delta * 2.0)
    _step_motes(delta)
    if flare > 0.0: flare = maxf(0.0, flare - delta * 1.3)

    if dragging and not resolved:
        var near := _nearest_unlit_node(flame_pos)
        var in_dark := near < 0 or _node_center(nodes[near]).distance_to(flame_pos) > NODE_R + drink_pad + 40.0
        var drain := drain_rate * (dark_drain_mult if in_dark else 1.0)

        # System C — straight road: too close to center corridor → punish
        var cx := size.x * 0.5
        if absf(flame_pos.x - cx) < size.x * straight_band and flame_pos.y < home_pos.y - 60.0:
            drain *= straight_penalty
            heard = minf(1.0, heard + delta * 0.5)
            clumsy = true
            if int(t * 6.0) % 3 == 0: AudioDirector.play_sfx("straight_warn", -16.0)
        breath = maxf(0.0, breath - drain * delta)

        # linger-to-drink
        if near >= 0 and _node_center(nodes[near]).distance_to(flame_pos) <= NODE_R + drink_pad:
            if near == linger_node: linger_t += delta
            else: linger_node = near; linger_t = 0.0
            nodes[near]["reveal"] = minf(1.0, nodes[near]["reveal"] + delta * 4.0)  # show hint
            if linger_t >= linger_need: _drink(near)
        else:
            linger_node = -1; linger_t = 0.0

        if breath <= 0.0: _gutter()

    if solve_sweep > 0.0 and solve_sweep < 1.0:
        solve_sweep = minf(1.0, solve_sweep + delta * 2.0)
    queue_redraw()

func _drink(i: int) -> void:
    nodes[i]["lit"] = true; nodes[i]["bloom"] = 1.0
    order.append(nodes[i]["id"])
    flame_pos = _node_center(nodes[i])
    _spawn_motes(flame_pos)
    var correct := order.size() <= solution.size() and String(solution[order.size()-1]) == String(nodes[i]["id"])
    if correct:
        breath = minf(1.0, breath + sip_correct); AudioDirector.play_sfx("drink")
    else:
        breath = minf(1.0, breath + sip_wrong); clumsy = true; AudioDirector.play_sfx("drink_off", -6.0)
    linger_node = -1; linger_t = 0.0
    if order.size() >= nodes.size(): _evaluate()

func _evaluate() -> void:
    if _order_matches(): _win()
    else:
        feedback_label.text = String(config.get("fail",""))
        # keep correct prefix lit, gutter the rest → re-draw (anti-frustration, like v1)
        var keep := _correct_prefix_len()
        order = order.slice(0, keep)
        for n in nodes: n["lit"] = order.has(n["id"])
        clumsy = true
        flame_pos = _last_lit_pos()

func _gutter() -> void:
    gutters += 1; clumsy = true
    AudioDirector.play_sfx("gutter"); shake = 1.0
    feedback_label.text = String(config.get("gutter",""))
    if gutters >= 2 and not feedback_label.text.is_empty():
        feedback_label.text = String(config.get("father_hint", feedback_label.text))
    dragging = false; order.clear()
    for n in nodes: n["lit"] = false
    flame_pos = home_pos
    if gutters >= max_gutters: _win(true)   # floor grant
    else: breath = 0.55                      # re-bank at partial breath

func _win(forced := false) -> void:
    if resolved: return
    resolved = true
    solve_sweep = 0.001; flare = 1.0
    AudioDirector.play_sfx("lantern")
    feedback_label.text = String(config.get("success",""))
    var key := "on_win"
    if forced or clumsy or gutters > 0: key = "on_grind"
    if heard >= 1.0 and config.has("on_heard"): key = "on_heard"
    await get_tree().create_timer(1.5).timeout
    AudioDirector.play_sfx("confirm")
    _finish("win", config.get(key, {}))      # → Main._on_interaction_finished → GameState.apply_effects

# helpers: _order_matches / _correct_prefix_len (port v1 L185–200),
# _nearest_unlit_node, _last_lit_pos, _spawn_motes/_step_motes, _draw_* …

func _draw() -> void:
    if size == Vector2.ZERO: return
    var pulse := 0.5 + 0.5 * sin(t * 2.2)
    # 1) straight road guide (System C) — dashed dim blue, flares with `heard`
    _draw_straight_road(pulse)
    # 2) committed + live trail (draw_polyline, brightened by solve_sweep)
    _draw_trail()
    # 3) nodes (reuse v1 cold/lit art + bloom + reveal-driven hint text)
    _draw_nodes(pulse)
    # 4) ember (home) + 5) flame (glow+core scaled by breath, colored lerp(EMBER,AMBER,breath))
    _draw_flame()
    # 6) motes
    _draw_motes()
    # 7) breath gauge (bottom): amber bar width=breath, tint→EMBER<0.4, →BLOOD<0.15
    _draw_breath_gauge()
    # screen shake offset applied via position when shake>0 (set in _process or here)
```

**Signal flow (unchanged contract):** the only outward signal is `interaction_finished` emitted once by `InteractionBase._finish()`. `Main.gd` already listens (`Main.gd:306`) and routes flag-only effects through `GameState.apply_effects()` (`Main.gd:359`) — **no Main.gd or GameState change required.** `InteractionRegistry` already maps `"light_trace"` → this script (`InteractionRegistry.gd:8`).

**New SFX keys** (add to `AudioDirector.SFX`, `AudioDirector.gd:11`), day-one aliased to existing files:
```gdscript
"breath_in":     "res://assets/audio/sfx_lantern.mp3",
"drink":         "res://assets/audio/sfx_success.mp3",
"drink_off":     "res://assets/audio/sfx_fail.mp3",
"straight_warn": "res://assets/audio/sfx_fail.mp3",
"gutter":        "res://assets/audio/sfx_fail.mp3",
# "lantern","confirm" already exist
```

**Scope honesty:** one script, all canvas draws + tweens + one full-rect flare; no new scenes, no shaders required (glow is the existing layered `draw_circle` from v1 L239 and `LanternGlow.gd`). Reuses the project's palette, fonts, audio bus, and mount path. Realistically **~1–1.5 days** including tuning — and most of it is polish (motes, sweep, gauge), not architecture.

---

## 10. How this generalizes the interaction framework (raising the bar)

This redesign is deliberately the **template** the brief asks for. Four patterns it establishes that every future interaction in `scripts/interactions/` should copy:

1. **One verb, three fused systems.** A signature interaction = a single physical input (here: one press-drag-release) layered with (a) a *spatial* system, (b) a *deductive* system, and (c) a *thematic/resource* system. That's the bar: not "tap in order" but "do one expressive thing well." `PulseDecode` (tap-rhythm) and `WeightBridge` (drag-weight) should each find their own triple.

2. **Resource > timer.** The *breath* gauge proves a soft, diegetic pressure (a depleting in-world thing) reads better than a clock. Future interactions get a parallel: `pulse_decode`'s Warden-proximity bar and `weight_bridge`'s flood line are the *same idea* — a single rising/falling diegetic meter that converts thinking into tension. Standardize a tiny shared `DiegeticGauge` draw helper.

3. **Mechanic that teaches story, fired only when abused.** System C (the straight road) is the model for "the puzzle *is* the foreshadowing." Cheap to add (one distance check), pays off a core theme, and is opt-in (careful players never see the penalty). Every interaction should hide one such teaching moment.

4. **Data-driven everything, contract untouched.** All tuning lives in the chapter's `interaction` block (`breath`, `nodes[].frac`, thresholds); the only outward edge is `_finish(outcome, effects)`. Because flags flow through the existing `GameState.apply_effects()` / `complete_chapter()` path, **no new state API and no `Main.gd` growth** — new interactions are *new files + new data*, exactly as `InteractionRegistry` intends. This keeps `Main.gd` a router, not an engine (the cleanup `mechanics_design.md §4.4` already started).

**Net effect:** P1 stops being a throwaway "press 3 things" and becomes the chapter that *physically teaches the whole game* — read the living map, spend light carefully, never trust the straight road — using nothing but a canvas, a flame, and a fading breath.

---

### Files an engineer touches
- **Rewrite:** `/Users/parhamkharbasi/Documents/New project/scripts/interactions/LightTrace.gd` (per §9 sketch).
- **Edit data:** `/Users/parhamkharbasi/Documents/New project/data/chapters.json` → replace `prologue_01.interaction` with the §8 block.
- **Edit (additive):** `/Users/parhamkharbasi/Documents/New project/scripts/AudioDirector.gd` → add the new `SFX` keys (§9), aliased to existing mp3s for now.
- **No change needed:** `Main.gd`, `GameState.gd`, `InteractionBase.gd`, `InteractionRegistry.gd` — all contracts already support this.
