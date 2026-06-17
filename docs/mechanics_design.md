# Mechanics Design — Signature Interactions for the Vertical Slice

> **Design law (from `docs/visual_style_guide.md` and the creative direction):** one signature, *hands-on, diegetic* interaction per chapter; desktop-first input (mouse) that maps cleanly to iPhone touch later; honest solo-dev scope; one warm amber light, sparse signal-blue, heavy black. Everything below **extends the existing data-driven puzzle system** (`Main.gd` dispatch on `puzzle.type` → `_add_sequence_puzzle`/`_add_match_pairs_puzzle`) into a generalized **`interaction` block** that dispatches to small scenes in `scripts/interactions/`. Win/fail write to `GameState` `fate`/`flags` via the *existing* `_apply_effects()` contract.

The three slice chapters are confirmed from `data/chapters.json`: **`prologue_01`** (currently `puzzle.type:"sequence"`), **`prologue_02`** (currently `"match_pairs"`), **`act1_01`** (currently `"sequence"`). Each gets a bespoke diegetic interaction that *replaces* the abstract puzzle while keeping the same narrative function and the same downstream `choices`.

---

## 0. The shared interaction contract (read first)

Every interaction is a small `Control` scene under `scripts/interactions/` that:
1. is handed its config `Dictionary` (the chapter's `interaction` block) plus a reference to `GameState`,
2. runs entirely in-frame (it's mounted into `Main.gd`'s `content_root`, same as today's puzzle UI),
3. emits **one** signal `interaction_finished(result: Dictionary)` where `result = { "outcome": "win"|"fail"|"partial", "effects": { ... } }`,
4. `Main.gd` merges `result.effects` into the chapter's chosen-choice effects (or applies them immediately) through the *unchanged* `GameState._apply_effects()` path.

This means **no new GameState API is required** — interactions speak the same `fate`/`flags`/`unlock` language the choices already speak.

---

## 1. PROLOGUE 1 — Interaction: **"Wake the Lantern"** (light-tracing)

**Diegetic premise.** The lantern is dark; the living map is folded shut. Noor must *thread the amber light* through three of Eli's/Father's memory-objects in the order Father taught her to read a road (fixes story audit A2: the order is now derivable, not arbitrary). This replaces the abstract "pick items in order" list.

**Player fantasy.** *You coax a dead lantern back to life by dragging its single warm flame along the path your father taught you — start, thread, destination — and the map opens like a wound.*

**Moment-to-moment input (desktop → touch).**
- Three memory-objects sit in heavy black, each a small parchment/blue glint (style-bible compliant). The lantern flame is a draggable amber node.
- **Desktop:** press-and-hold on the flame, drag it onto an object; it "drinks" the light (object warms amber, hum SFX), flame returns. Repeat for the next object. Release between objects.
- **iPhone:** identical — touch-drag the flame to each object in sequence. (Single continuous drag also accepted: drag-through-all-three in one stroke = same check.)
- A faint amber **trail** persists showing the order chosen, so the player can read their own attempt before committing.
- A small **"Light it"** confirm appears once all three are touched.

**Win state.** Order matches `solution` (tin_star → blue_thread → glass_bird). Lantern flares, map unfolds (existing `success` text), signal-blue veins draw the first road. Writes nothing punitive; sets `flags.lantern_awake=true`. Player proceeds to P1's existing neutral fate choice.

**Fail state.** Wrong order: the flame *gutters* — the touched objects go cold one by one (amber → ink), short SFX, screen darkens a beat. **Consequence:** instead of a hard reset, the *first* correct-position object stays lit (partial-credit memory), so each attempt teaches the path (anti-frustration, per `production_plan.md` "understandable without tutorial walls"). After a 3rd failed full attempt, auto-grant `flags.lantern_awake=true` but set `flags.lantern_woke_clumsily=true` (a tiny future-readable scar; supports proposal P1's lantern-cost arc). No fate change on fail — P1 is the teaching chapter.

**JSON schema (in `chapters.json`, replacing the `puzzle` block for `prologue_01`):**
```json
"interaction": {
  "type": "light_trace",
  "scene": "res://scripts/interactions/LightTrace.tscn",
  "title": "Wake the Lantern",
  "prompt": "Wake it the way Father taught you to read any road — where you begin, the line you follow, where it ends.",
  "success": "The lantern exhales. The paper map opens like a wound, drawing the first road in blue fire.",
  "fail": "The flame gutters. One by one the memories go cold in your hands.",
  "nodes": [
    { "id": "tin_star",   "label": "Tin Star",   "hint": "'Always know where you start.'" },
    { "id": "blue_thread","label": "Blue Thread", "hint": "So the dark couldn't take him quietly." },
    { "id": "glass_bird", "label": "Glass Bird",  "hint": "The last thing of his you still have." }
  ],
  "solution": ["tin_star", "blue_thread", "glass_bird"],
  "max_attempts": 3,
  "on_win":  { "flags": { "lantern_awake": true } },
  "on_grind": { "flags": { "lantern_awake": true, "lantern_woke_clumsily": true } }
}
```

**Godot scene/script sketch — `scripts/interactions/LightTrace.gd` + `LightTrace.tscn`:**
```
LightTrace (Control)              # root, fills content_root
├─ NodesLayer (Control)          # holds the 3 MemoryNode TextureButtons (amber glint)
│   └─ MemoryNode * 3            # TextureButton; .node_id; lit/cold states
├─ Flame (TextureRect + drag)    # the draggable amber light; _gui_input handles press/drag/release
├─ TrailLine (Line2D)            # amber polyline showing chosen order
├─ ConfirmButton (Button)        # "Light it", hidden until 3 touched
└─ HumPlayer (AudioStreamPlayer) # lantern hum / gutter SFX
```
Signals & flow:
- `Flame._gui_input` → on release over a `MemoryNode`, append `node.node_id` to `current_order`, warm the node, redraw `TrailLine`.
- `ConfirmButton.pressed` → `_check()`: compare `current_order` to `config.solution`.
  - match → play hum, emit `interaction_finished({"outcome":"win","effects": config.on_win})`.
  - mismatch → `attempts += 1`; gutter SFX; keep correctly-placed prefix; if `attempts >= max_attempts` emit win-with-`on_grind`.
- Exposes `signal interaction_finished(result: Dictionary)`.

**Scope honesty.** One Line2D, three TextureButtons, drag math = an afternoon. Reuses existing amber/blue palette and `Main.gd` mount pattern.

---

## 2. PROLOGUE 2 — Interaction: **"Decode the Pulse"** (rhythm-tap binding)

**Diegetic premise.** Eli's voice arrives as broken pulses in the static; the living map burns matching glyphs. Noor must *tap back* the rhythm she hears against the correct glyph — but every pulse she taps is a memory spoken aloud, and the Wardens climb toward it (fixes story audit A4: this *teaches* the Warden-rule through play; and A9: real failure logic). Replaces the id-equality `match_pairs`.

**Player fantasy.** *You listen to your missing brother's voice stutter through dead static and tap it back into shape — knowing that every beat you answer pulls the blind hunters one step closer up the stairwell.*

**Moment-to-moment input (desktop → touch).**
- Three glyphs glow faint signal-blue on the wet wall (the `right` side). A pulse plays (audio + a visual blip: `short-short-long` etc.).
- **Desktop:** the player **taps the rhythm** by clicking a single "answer" pad in time (click-click-hold for `short-short-long`), then clicks the glyph they believe it matches. Click duration = pulse length (tap vs press-hold).
- **iPhone:** identical with finger taps/holds — this is *the* interaction that justifies touch.
- A **Warden proximity bar** (thin blue, climbing from screen bottom) advances on every *wrong* binding (you spoke a memory the hunter heard). Three wrong = they arrive.

**Win state.** All three pulses correctly bound to glyphs. Existing `success` (reworded per audit T3 — no spoiler). `flags.decoded_eli_message=true`. Proceeds to P2's existing route choices (`take_refugee_bridge` etc.).

**Fail state.** A wrong binding advances the Warden bar + plays the climbing SFX (existing `failure` flavor "Something below starts climbing faster"). If the bar fills (3 wrong): the Warden reaches the landing — **consequence:** Noor must dim the lantern to hide, auto-setting `flags.eli_signal_weakened=true` (the same flag `act1_02`'s survival choice uses — narratively consistent) and `flags.warden_heard_noor=true`. The chapter still completes (no hard game-over in the slice), but the player has *paid*. This makes the Warden rule learnable and gives failure real, non-fatal teeth.

**JSON schema (replacing `prologue_02`'s `puzzle`):**
```json
"interaction": {
  "type": "pulse_decode",
  "scene": "res://scripts/interactions/PulseDecode.tscn",
  "title": "Decode Eli's Message",
  "prompt": "Tap the pulse back into the glyph that holds it. Tap softly — the hunters hear what you answer.",
  "success": "The static folds into words. They arrive a breath before his voice does, as if something already knows what he'll say.",
  "fail": "You answer wrong, and the railing below stops ringing. Something has started to climb.",
  "pulses": [
    { "id": "stay_away",  "rhythm": ["s","s","l"], "glyph": "Closed Eye",   "meaning": "Stay away" },
    { "id": "three_roads","rhythm": ["l","s","s"], "glyph": "Split Road",    "meaning": "Three roads" },
    { "id": "mother_door","rhythm": ["s","l","s"], "glyph": "Locked Door",   "meaning": "Mother is hidden" }
  ],
  "warden_tolerance": 3,
  "on_win":  { "flags": { "decoded_eli_message": true } },
  "on_caught": { "flags": { "eli_signal_weakened": true, "warden_heard_noor": true } }
}
```

**Godot scene/script sketch — `scripts/interactions/PulseDecode.gd`:**
```
PulseDecode (Control)
├─ GlyphRow (HBoxContainer)        # 3 GlyphButton (signal-blue), .pulse_id
├─ AnswerPad (TouchButton)         # press-hold timed input; emits rhythm[]
├─ PulsePlayer (AudioStreamPlayer) # plays the target rhythm on demand
├─ WardenBar (TextureProgress)     # blue fill, climbs on wrong binding
└─ ReplayButton (Button)           # re-hear current pulse
```
Signals & flow:
- `AnswerPad` measures press durations → builds `tapped_rhythm` (`"s"`/`"l"` by threshold ~250ms).
- Player clicks a `GlyphButton`; `_bind(glyph_id, tapped_rhythm)`:
  - if `tapped_rhythm == pulse_for(glyph_id).rhythm` → mark solved, blue glyph locks warm.
  - else → `wrong += 1`; advance `WardenBar`; if `wrong >= warden_tolerance` → emit `interaction_finished({"outcome":"fail","effects":config.on_caught})`.
- All three solved → emit `{"outcome":"win","effects":config.on_win}`.

**Scope honesty.** Hardest of the three (timing input), but it's one TouchButton measuring press length + a progress bar. No audio-analysis — *we* author the rhythm; the player matches it. Half a day.

---

## 3. ACT 1.1 — Interaction: **"The Bridge Keeps Count"** (drag-to-place under collapse pressure)

**Diegetic premise.** Saint Orra's bridge only holds people whose names are remembered; the stones "keep count." Noor physically places refugees onto bridge stones in an order that distributes remembered-name "weight" so the span holds — and **the last person she can't fit becomes the moral choice** (fixes story audit A5: the interaction *produces* the choice instead of sitting beside it). Replaces the abstract crossing-order `sequence`.

**Player fantasy.** *You decide, with your hands, who the drowning bridge will carry — arranging the remembered and the forgotten across cracking stone while the water rises, knowing one person won't make it across on your order alone.*

**Moment-to-moment input (desktop → touch).**
- A vertical bridge of ~5 stone slots glows faint amber name-plaques. Three refugee tokens (`family_three`, `wounded_guard`, `forgotten_woman`) sit at the near end; each has a "remembered-name weight."
- **Desktop:** drag a refugee token onto a stone slot. Lit (remembered) slots can bear more; placing a low-weight person (the `forgotten_woman`, no papers) on a stressed stone makes it crack (blue fracture line + SFX). A thin **flood line** rises slowly on a timer — gentle pressure, not twitch.
- **iPhone:** drag-drop tokens with finger; same.
- The solved arrangement = the bridge stabilizes for *two* of the three; the **third token can't be safely placed**, and dragging it forward opens the consequence choice.

**Win/branch state (this is the key design move).** When the stable order is achieved (`family_three` steadies center, `wounded_guard` braced beside, leaving `forgotten_woman` un-placeable safely), the existing `act1_01` `choices` are presented **as the act of placing the last person**:
- Drag the forgotten woman across anyway → `carry_the_old_woman` (`fate.mercy:2`, `flags.saved_forgotten_woman:true`).
- Stop and turn to the guard instead → `question_the_guard` (`fate.truth`).
- Cross alone, leave them → `cross_first` (`fate.survival:2`, `flags.bridge_abandoned_refugees:true`).

So the *interaction* is the logic-of-weight puzzle; its *resolution* is the irreversible moral choice the bible wants. One screen, mechanics and drama fused.

**Fail state.** If the player mis-distributes weight and a stone cracks fully before the stable order is found, a refugee slips (no gore — the plaque simply goes dark, audit T4 wording). **Consequence:** that token is lost and `flags.bridge_lost_someone=true`; the chapter continues to the choice with one fewer option-giver. Failure is *narrative*, not a restart.

**JSON schema (replacing `act1_01`'s `puzzle`; note `choices` stays as-is and is referenced by `binds_choice`):**
```json
"interaction": {
  "type": "weight_bridge",
  "scene": "res://scripts/interactions/WeightBridge.tscn",
  "title": "The Bridge Keeps Count",
  "prompt": "Place them where the stone still remembers a name. It will not hold everyone.",
  "success": "The plaques glow beneath the rain. The bridge accepts the order, but the old stones keep count.",
  "fail": "A name goes dark under your hand. The stone forgets it was ever asked to hold.",
  "slots": 5,
  "flood_seconds": 45,
  "tokens": [
    { "id": "family_three",   "label": "Family of Three", "weight": 3, "note": "They remember each other." },
    { "id": "wounded_guard",  "label": "Wounded Guard",   "weight": 2, "note": "Heavy, but a name still holds him." },
    { "id": "forgotten_woman","label": "Forgotten Woman", "weight": 1, "note": "No papers. Only the name she whispers." }
  ],
  "stable_order": ["family_three", "wounded_guard", "forgotten_woman"],
  "binds_choice": true,
  "on_fail": { "flags": { "bridge_lost_someone": true } }
}
```
`binds_choice:true` tells `Main.gd` to surface the chapter's existing `choices` *as the final placement gesture* rather than as a separate button screen.

**Godot scene/script sketch — `scripts/interactions/WeightBridge.gd`:**
```
WeightBridge (Control)
├─ BridgeColumn (VBoxContainer)    # 5 StoneSlot (Control, Area2D drop target)
│   └─ StoneSlot * N               # .lit weight capacity; cracks via shader/Line2D
├─ TokenTray (HBoxContainer)       # 3 RefugeeToken (draggable, .weight)
├─ FloodLine (ColorRect, tween up) # slow rising water = soft timer
├─ ChoiceLayer (Control)           # 3 choice affordances, shown when stable
└─ StressPlayer (AudioStreamPlayer)
```
Signals & flow:
- `RefugeeToken` uses Godot drag-and-drop (`_get_drag_data` / `StoneSlot._can_drop_data` / `_drop_data`).
- On each drop, `_recompute_stress()`: sum placed weights vs lit-slot capacity; crack overloaded stones; if a stone fully cracks → `_lose_token()` (`on_fail` flags), emit nothing yet.
- When placement reaches `stable_order` for the first two → reveal `ChoiceLayer`; each affordance maps to one existing `choices[i]`.
- Player commits → emit `interaction_finished({"outcome":"win","effects": chosen_choice.effects})` — `Main.gd` then calls `GameState.complete_chapter(active_chapter_id, choice.id, effects)` exactly as today.

**Scope honesty.** Godot's built-in drag-and-drop does the heavy lifting; "weight vs capacity" is integer math; flood timer is one tween. The clever part (interaction = choice) is pure data wiring, not new tech. ~One day.

---

## 4. The generalized **Interaction Framework** (supersedes the `puzzle` block)

### 4.1 Goal
Replace the hard-coded `puzzle.type` switch in `Main.gd` (`_add_puzzle` → `_add_sequence_puzzle`/`_add_match_pairs_puzzle`, lines 303–474, ~170 lines of UI built imperatively inside the screen controller) with a **registry that loads a small interaction scene by type**. New interactions become new files in `scripts/interactions/`, not new branches in `Main.gd`.

### 4.2 Data: one block, backward compatible
A chapter carries an `interaction` block (schema per type above). For migration, keep reading the legacy `puzzle` block: if a chapter has `puzzle` but no `interaction`, wrap it as `{ "type": puzzle.type, "scene": "res://scripts/interactions/Legacy<Type>.tscn", ...puzzle }`. This lets the existing `sequence`/`match_pairs` chapters keep working while new chapters use bespoke scenes — nothing in `data/chapters.json` breaks on day one.

### 4.3 Routing: a thin registry + StoryDatabase accessor
Add to **`StoryDatabase.gd`** a parallel accessor (mirrors `get_choice`):
```gdscript
func get_interaction(chapter_id: String) -> Dictionary:
    var ch := get_chapter(chapter_id)
    if ch.has("interaction"):
        return ch["interaction"]
    # legacy fallback: adapt old puzzle block
    if ch.has("puzzle"):
        var p: Dictionary = ch["puzzle"].duplicate(true)
        p["scene"] = "res://scripts/interactions/Legacy_%s.tscn" % p.get("type","sequence")
        return p
    return {}
```

Add a tiny registry autoload **`InteractionRegistry.gd`** (type → scene path), so even the `scene` field is optional:
```gdscript
const TYPES := {
    "light_trace":  "res://scripts/interactions/LightTrace.tscn",
    "pulse_decode": "res://scripts/interactions/PulseDecode.tscn",
    "weight_bridge":"res://scripts/interactions/WeightBridge.tscn",
    "sequence":     "res://scripts/interactions/Legacy_sequence.tscn",
    "match_pairs":  "res://scripts/interactions/Legacy_match_pairs.tscn",
}
func scene_for(cfg: Dictionary) -> PackedScene:
    var path := String(cfg.get("scene", TYPES.get(cfg.get("type",""), "")))
    return load(path) if not path.is_empty() else null
```

### 4.4 Main.gd: delete the puzzle UI, mount a scene instead
In `Main.gd._show_chapter_beat()`, the last-beat branch currently does `_add_puzzle(card_box, puzzle)` (line 260). Replace with:
```gdscript
var cfg := StoryDatabase.get_interaction(active_chapter_id)
if not cfg.is_empty() and not active_interaction_done:
    var scene := InteractionRegistry.scene_for(cfg)
    if scene:
        var node := scene.instantiate()
        node.setup(cfg, GameState)                      # standard entry point
        node.interaction_finished.connect(_on_interaction_finished)
        content_root.add_child(node)
        return
# else / after finish: show choices exactly as today
_add_choice_buttons(box, chapter)
```
And the single handler that all interactions funnel through:
```gdscript
func _on_interaction_finished(result: Dictionary) -> void:
    active_interaction_done = true
    var effects: Dictionary = result.get("effects", {})
    if result.get("binds_choice", false):
        # weight_bridge case: effects already are the chosen choice's effects
        var choice_id := String(result.get("choice_id",""))
        GameState.complete_chapter(active_chapter_id, choice_id, effects)
        _show_map()
    else:
        # light_trace / pulse_decode: apply interaction flags, then let chapter choices run
        GameState._apply_effects(effects)   # or a new public apply_effects() wrapper
        _show_chapter_beat()
```
This **removes ~170 lines** of puzzle UI from `Main.gd` and replaces the `match`/`_add_*_puzzle`/`_check_*`/`_select_*` cluster with one mount-and-listen path. `Main.gd` goes back to being a screen *router*, not a puzzle engine.

### 4.5 The interaction base contract (one tiny base script)
**`scripts/interactions/InteractionBase.gd`** (every interaction `extends` it):
```gdscript
class_name InteractionBase
extends Control
signal interaction_finished(result: Dictionary)
var config: Dictionary
var state                                  # ref to GameState (read flags for fate-aware variants)
func setup(cfg: Dictionary, game_state) -> void:
    config = cfg; state = game_state; _build()
func _build() -> void: pass                # subclass builds its UI from config
func _finish(outcome: String, effects: Dictionary, choice_id := "") -> void:
    interaction_finished.emit({ "outcome": outcome, "effects": effects,
        "binds_choice": config.get("binds_choice", false), "choice_id": choice_id })
```

### 4.6 Why this is the right scope for a solo dev
- **No GameState changes** beyond optionally exposing `apply_effects()` publicly — win/fail still flow through the proven `_apply_effects()`/`complete_chapter()` contract (`GameState.gd:44,121`).
- **Backward compatible** — legacy `sequence`/`match_pairs` chapters keep running via the fallback, so the rest of `chapters.json` (Acts 1.2–Finale) isn't blocked on this refactor.
- **Additive growth** — every future signature interaction (the circuit-routing in `act1_04`, pipe-routing in `act2_02`, mirror-paths in `act2_01`, memory-locks in `finale_01`) is a new file in `scripts/interactions/` + a `type` registry entry + a data block. The story graph in `data/chapters.json` already names a unique mechanic per chapter; this framework is exactly how those get built without `Main.gd` ever growing again.
- **Style-bible safe** — interactions reuse the locked amber/signal-blue/ink palette and the existing `RainOverlay`/`SignalBackdrop` so they read as the same game.

### 4.7 Migration checklist (hand to Integration/QA)
1. Add `InteractionBase.gd`, `InteractionRegistry.gd` (autoload), `StoryDatabase.get_interaction()`.
2. Build `LightTrace`, `PulseDecode`, `WeightBridge` scenes + scripts in `scripts/interactions/`.
3. Build `Legacy_sequence`/`Legacy_match_pairs` by lifting the existing `Main.gd` puzzle UI into two `InteractionBase` subclasses (also fixes audit **A9**: give `Legacy_match_pairs` a real `solution` map instead of id-equality).
4. Swap the `_add_puzzle` call site in `Main.gd._show_chapter_beat()` for the mount path; delete the old puzzle methods.
5. Update `prologue_01`/`prologue_02`/`act1_01` `chapters.json` blocks from `puzzle` → `interaction` per schemas above.
6. Address audit **A8** in the same pass: persist interaction outcomes through flags (already the design) so map round-trips don't lose progress.
