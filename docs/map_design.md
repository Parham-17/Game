

# NOOR'S LANTERN-MAP — "The Living Map" Redesign

> Source-of-truth pass over `data/chapters.json`, `docs/story_bible.md`, `docs/visual_style_guide.md`, `docs/mechanics_design.md`, `scripts/MapView.gd`, `scripts/ui/UI.gd`. The current `MapView.gd` draws abstract amber rings + grey hairlines on a flat `#05060A` panel (Main.gd:161). That reads as a flowchart, not a map. This replaces it with a diegetic object: **the paper inside Father's brass lantern-map — an aged hand-inked chart of Veyr that the chapter nodes sit *on*, with living ink routes that redraw themselves as Noor chooses.**

---

## 1. The core idea — it is a *prop*, not a UI screen

The map is not a level-select grid. It is **the single most important object Noor carries** (story_bible §Noor: "her father's brass lantern-map"; Main.gd intro caption 06: "She has her father's map, a lantern, and the whole drowned city between her and him"). When the player opens the map, they are looking at the *paper unrolled inside the lantern's glass*, lit from within by the same one warm amber key light that defines every frame of the game (visual_style_guide §3).

Three things must be true for it to feel real:

1. **It is hand-made and old.** Father drew it. It has fold creases, water stains, a torn lower-right corner, pin-holes, smudged thumb-marks where it's been gripped in the rain. The cartography is *ink* — the same weighted brush line as the rest of the game (style §2), not vector strokes.
2. **It is alive.** The Heartline ran on memory and signal; the map is a relic of that system, so it *redraws itself*. Roads are not printed — they are drawn in **blue signal-ink** that crawls into existence when a route unlocks, and **burns amber** along the road Noor actually walked. Prologue_01's own success text states this literally: *"The paper map opens like a wound, drawing the first road in blue fire."* The map design must pay that line off.
3. **It only shows what Noor knows.** The unknown city is swallowed by ink darkness and black-rain wash. `MapView._visible_chapter_ids()` already gates this — we keep that logic and make the *veiling* tactile (smoke, fold-shadow, water-bleed) instead of a grey `?` disc.

**Orientation note (critical for layout).** In `chapters.json`, y grows *downward*: `prologue_01` is at y=0.94 (bottom) and `finale_02` at y=0.03 (top). So the journey climbs the page: **bottom = the East Gutter where Noor starts; top = the Heartline core / the tower where Eli is.** The map is read like an ascent out of the drowned outskirts up into the cruel bright center. Keep that — it gives the vertical phone a natural "up toward him" pull.

---

## 2. The cartography of Veyr (what the paper actually depicts)

The background art (deliverable **b**) is a top-down/oblique ink chart of the drowned gothic city. Real story locations pulled from `chapters.json` anchor the regions so node positions land on believable geography. Reading **bottom → top** (start → Heartline):

| Map band (y) | Region on the paper | Anchored to chapters (location field) |
|---|---|---|
| **y ≈ 0.84–0.94 — bottom: the East Gutter** | A cramped warren of flooded tenement blocks and alleys, lowest and most drowned; ink is densest/wettest here. Noor's home block + the stairwell. | `prologue_01` "Noor's apartment, East Gutter District"; `prologue_02` "stairwell beneath Noor's home"; `act1_04` "broken signal tower **above** East Gutter" |
| **y ≈ 0.45–0.72 — Act 1: the Drowned Streets** | Canals and a great bridge spanning the flood; a sunken station; market arches; a condemned shifting block; a drowned schoolyard under a cracked chapel bell; a clock stall under a dead billboard; the sealed inner district gate as a wall across the page. | `act1_01` Saint Orra's Bridge; `act1_05` funeral market beneath the flooded station; `act1_02` condemned block; `act1_03` drowned schoolyard + chapel bell; `act1_06` clock stall; `act1_07` "the sealed gate to the inner districts" |
| **y ≈ 0.16–0.36 — Act 2: the City That Remembers** | Denser, older, "brighter and crueler" inner city (act1_07 beat): a glass chapel, the canal flood-engines, a wired nursery, a watchmaker's attic, the Black Archive, the Saint-of-Wires shrine, a cemetery, a hospital-tower. Streets straighten into civic grids. | act2_01 chapel of glass; act2_02 canal engines; act2_03 nursery; act2_04 watchmaker attic; act2_05 municipal archive; act2_06 signal-saint shrine; act2_07 cemetery; act2_08 hospital tower |
| **y ≈ 0.02–0.22 — top: the Heartline & the towers** | The skyline of cathedral-like signal towers (style §7), an observatory dome, a buried central rail, a final relay, and — dead center top — the **Heartline core**, rendered as a faint heart-shaped cathedral-machine where the blue veins all converge. | act2_09 observatory; act3_* roofline/tunnel/rail/final relay; `finale_01` "the Heartline core"; `finale_02` "the city after the final choice" |

**Landmarks the art must include** (so nodes sit on *something*, not on blank paper): the great bridge with broken saint statues (style §7), three or four cathedral signal-tower silhouettes on the upper skyline, the canal network as inked waterways, the sealed inner-gate wall as a horizontal fortification roughly mid-page, and the Heartline core as the gravitational top-center landmark. A faint inked **compass rose** and a **lantern-shaped cartouche** (empty — text added in engine) sell "this is a real chart."

---

## 3. How the route graph maps onto the paper (the real branch structure)

From `chapters.json` unlock edges, the graph is a lattice that **fans into three vertical lanes and re-converges at act gates**. The lanes are not arbitrary — they track the fate that *opens* each road:

- **Left lane (low x ≈ 0.24–0.38) = the Mercy road.** mercy-primary chapters: act1_01 Bridge, act1_03 Girl Under the Bell, act2_01 chapel, act2_04, act2_07, act3_03.
- **Center lane (x ≈ 0.50) = the spine / Truth & neutral.** prologue_01/02, act1_06, act1_07 gate, act2_02, act2_05 archive, act2_09, act3_05 final relay, finale.
- **Right lane (high x ≈ 0.62–0.76) = the Survival road.** act1_04 First Tower, act1_05 market, act2_03, act2_06 shrine, act2_08 Second Tower, act3_02.

The prologue funnels through the center (P1→P2 straight up), then **P2 explodes into three**: `take_refugee_bridge`→act1_01 (mercy, left), `take_silent_house`→act1_02 (survival, center-ish), `take_funeral_market`→act1_05 (truth, right). Act 1 weaves across lanes and necks down at **act1_07 The District Gate** (center, y=0.45) — the first convergence the player will *see* the map redraw around. Act 2 fans again and necks at **act2_09 / act3 entry**, and everything converges to the **act3_05 final relay → finale_01 → finale_02** stem at top-center. This braided-then-pinched shape is what makes the "living map redraws itself" legible: the player watches roads to lanes they abandoned go cold while their lane stays lit.

---

## 4. Node states (replacing the four cases in `_draw_nodes`)

Every node is a **wax-seal / inked stamp pressed onto the paper**, not a glowing UI dot. There are five visual states. Current code already computes `unlocked` / `completed` / `veiled` (MapView.gd:73–76); we add **chosen-path** (a completed node whose choice is on the route Noor walked) and **current** (the single node that is the live frontier).

**a. Veiled (locked, not yet knowable)** — replaces the grey `?` disc.
The paper here is *unfinished*: no stamp, just a **fold-shadow + black-rain wash + a curl of ink-smoke** hiding that part of the chart. A barely-visible blue **water-mark ring** hints something will resolve. No label, no "?". The unknown should feel withheld, not gamified. (Keeps `_visible_chapter_ids()` so far-future nodes don't even appear.)

**b. Available (unlocked, unvisited) — the frontier.**
A **wax seal in the lane's fate color** (mercy amber-brown, truth signal-blue, survival ember-red, neutral bone) pressed into the paper, ringed by a hand-inked brush circle. A slow amber **lantern-glow breathes** under it (reuse the `_glow` falloff already in MapView.gd:100, and the same living-flame language as `LightTrace._draw_glow`). This is the only place the warm key light pools on the map — the eye goes straight to "where can I go." A short inked **tick of road** reaches toward it from the last node, *un-inked at the far end*, as if the map is mid-drawing it.

**c. Current (the single live objective).**
Same as Available but the breathing glow is brighter and a tiny **brass lantern icon / Noor's pin** sits on it — "you are here." Only ever one. If multiple are unlocked (a fan-out), the most recently unlocked is Current; the rest are plain Available.

**d. Completed, off-path.**
A **spent, cooled wax seal**: dark fill, thin desaturated ink ring, no glow. The road into it is inked but **cold** (faint blue-grey, the way an old printed road looks). It reads as "a place you've been / could have gone, now history."

**e. Chosen-path (completed AND its choice continues Noor's actual walked line).**
The seal core holds a **small steady amber ember** (like the completed state in current code, MapView.gd:89, but warmer) and the **road leaving it burns amber** (see §5). This is the visible "thread" of the journey — string of warm beads climbing the dark page. It is how the player reads *their own story* at a glance: a single amber lifeline from the bottom Gutter up toward Eli, with cold branch-stubs peeling off where they chose otherwise.

**Labels.** Keep `map_label` (e.g. "P1", "1.1") in **Cinzel** (`UI.display_font()`), but render it as if **hand-lettered into the chart**: parchment color on chosen/completed, warm amber on available, hidden on veiled. Small letter-spaced, with a soft ink shadow so it sits *in* the paper. The full title only appears in the existing chapter-preview screen (Main.gd `_show_chapter_preview`) — the map stays uncluttered, like a real chart with terse marginalia.

---

## 5. Routes — the "living, redrawing" ink (replacing `_draw_paths`)

This is the heart of the redesign. Routes are **drawn ink that knows the story**, in three render tiers:

- **Un-inked / latent route** (edge to a still-veiled node): not drawn at all, OR a single dotted pin-prick trail vanishing into the fold-shadow — "the map hasn't decided this road exists yet."
- **Cold inked route** (edge between known nodes Noor did *not* travel): a thin, slightly broken **blue-grey ink line** with hand-drawn wobble (not a straight `draw_line`). These are the roads-not-taken — present, legible, but lifeless. Color ≈ `Color(0.30,0.36,0.46, ~0.30)`, matching the current locked-path tone but given brush texture.
- **Amber living route** (the road Noor actually walked — chosen-path → chosen-path): the hero. A **warm amber ink line that animates as if being drawn**, with a faint blue under-vein (the signal-ink the map is made of) bleeding at the edges. Two-pass like the current code (MapView.gd:57–58): a wide low-alpha amber halo + a crisp bright amber core, but **textured and curved**, and with a **traveling glint** — a small amber spark that runs along the route on a loop (using the existing `t` accumulator) so the road looks like it's still being inked / still humming with signal.

**The "redraw" moment (the payoff).** When the player completes a chapter and returns to the map (Main.gd already calls `_show_map` after `complete_chapter`), the newly-walked edge should **animate from un-inked → blue signal-ink crawling along the path → settling into warm amber**, over ~0.8–1.2s, while any sibling edges (other choices from that node) **fade from drawable to cold blue-grey** ("the map forgets the roads you refused" — echoes act3_01's "the living map begins removing routes Noor refused to understand"). This single transition is what makes the whole thing read as *the living map that redraws itself*, and it costs only a per-edge animation timestamp (see node_render_spec §C).

**Curvature.** Real ink roads bend. Each edge should be a gentle quadratic/Catmull curve, not a straight segment, with 1–2px hand-wobble derived from a hash of the edge ids (deterministic, so it never jitters frame-to-frame). Routes should also **route around** big landmarks where possible (the bridge, the gate wall) rather than crossing them — even a fixed mid-control-point per edge sells this cheaply.

---

## 6. Surfacing fate (Mercy / Truth / Survival) on the map itself

The header already prints `Mercy x / Truth y / Survival z` and the `fate_label()` ("Protector / Witness / Survivor") via Main.gd:152–157. The map should *visually corroborate* that number so fate feels spatial, not just a stat:

- **Lane tint = fate.** Because the three vertical lanes ARE the three fates (§3), a player whose amber lifeline hugs the **left** is literally watching themselves become the Protector; the **right** lane is the Survivor's ruthless straight climb; the **center/weave** is the Witness chasing truth. The dominant fate is the lane the warm thread spends the most length in.
- **Marginalia mark.** In a corner cartouche, stamp a small inked **fate sigil** matching `GameState.dominant_fate()` — a cupped-hands/lantern glyph for Mercy, an open-eye glyph for Truth, a blade/road glyph for Survival — inked darker as that fate's score rises. Tiny, diegetic, in the map's own ink. (Reuse `UI.SIGNAL_BLUE` / `UI.AMBER` / an ember-red for the three.)
- **Route tint inheritance.** A walked edge's amber can be subtly **biased toward its fate hue** (mercy=pure warm amber, truth=amber with a cold-blue under-vein, survival=amber with an ember/blood-warm edge) so the lifeline itself encodes *how* each step was earned. Keep it subtle — amber still dominates (style §4: "warm and cold never split the frame 50/50").

---

## 7. Legend / how the player learns to read it

A real chart has a key. Put a tiny **inked legend in the lower-left margin** (over the darkest, quietest band — style §5 bottom-30% safe zone), drawn as if Father annotated it:

- a lit wax seal → *"a road you may take"*
- a cooled seal → *"a place behind you"*
- amber line → *"the way you came"*
- blue line → *"a road you let go"*
- smoke/fold → *"not yet known"*

Three glyph + one-word entries max, hand-lettered small. It should look like part of the prop, discoverable, never a tutorial popup. The first time the map opens (after the intro, Main.gd `_show_map`), the legend can fade in last with a one-line whisper in the existing eyebrow style ("Route memory" is already the header eyebrow — keep it).

---

## 8. How it should FEEL (tactile checklist)

- **Lantern-lit, not screen-lit.** The whole paper sits under a soft amber vignette that's brightest near the Current node — as if the lantern's flame is behind the page. Edges of the paper fall into ink-black (style §3 chiaroscuro). The existing `LanternGlow` node and `make_bottom_scrim` are the right tools.
- **Wet.** Faint sparse diagonal **black-rain ink streaks** drift over the map (reuse `RainOverlay.gd`), and a couple of **water-bleed stains** soften the ink near the drowned lower bands. The paper looks rained-on because Noor reads it in the rain.
- **Held.** A subtle fold-crease shadow runs down the center and across a third; the torn lower-right corner and a thumb-smudge near the bottom (where the hand grips) say "this has been carried." A very slow, tiny parallax/breathing on the paper (±2px, sine on `t`) makes it feel like it's resting in her hands, not pinned to glass.
- **Quiet.** Vast negative space (style §1). Most of the page is dark ink and unknown city. The few warm seals and the single amber lifeline carry all the meaning. Resist filling it.
- **Earned brightness.** Early game the map is mostly dark smoke with one amber seal at the bottom; by the finale a bright amber thread climbs the whole page into the Heartline core. The map *visibly fills with the player's story* — that arc is the emotional reward.

This turns level-select into the game's thesis made physical: every road saves something and buries something else, and the paper remembers both.



## Paper-map generation prompt

```


An aged, hand-drawn paper cartography map of a drowned gothic city, seen from a high oblique top-down angle, rendered as extreme high-contrast noir ink on old parchment. Vertical portrait orientation. The entire image is one weathered, rain-soaked map sheet that FILLS THE WHOLE FRAME and bleeds completely off all four edges — absolutely no border, no frame, no white or cream paper margin, no torn-page-on-a-desk look; the parchment IS the full background, edge to edge to edge.

The city: at the BOTTOM of the map, a low cramped warren of flooded tenement blocks and narrow alleys, the wettest and most ink-dark region. Rising toward the MIDDLE, wide inked canals and floodwater, a great stone bridge spanning the water flanked by broken cathedral saint statues, a sunken station, market arches, and a long fortified wall cutting across the map like a sealed inner gate. Toward the TOP, an older denser inner city of civic grids and then a skyline of tall cathedral-like signal towers and a domed observatory; dead center at the very top, a faint heart-shaped cathedral-machine where thin glowing veins of cold signal-blue ink all converge — the heart of the city.

Rendering: heavy spotted blacks and weighted brush-ink linework in the lineage of Mike Mignola and Sin City, staged with cinematic chiaroscuro; roughly 65 to 75 percent of the frame is deep ink-black and shadow, with vast quiet negative space. A single warm amber lantern light glows softly from within the paper near the lower-middle, pooling warm light over the chart and falling off fast into near-black at the upper corners and edges. The inked roads and waterways are drawn in confident hand-inked brush line; the deepest veins toward the top glow a sparse cold signal-blue as the only other color. Visible aged-paper texture: fold creases, faint water stains and ink bleeds, a thumb-smudge near the bottom, a torn and darkened lower-right corner, pin-holes. Sparse fine diagonal black-rain ink streaks drift across the whole sheet. Include a small faint inked compass rose and an empty inked cartouche in one corner.

Limited strict palette: ink black, warm amber lantern glow, bone-parchment, and sparse cold signal-blue accent only. Grim, poetic, tragic, atmospheric, never gory. Leave the map regions relatively open and uncluttered with generous dark breathing room so small node markers and route lines can be drawn on top later in-engine. Keep the lower third darker and quieter. No real readable place-name text, no labels, no legend text, no numbers, no logo, no UI, no watermark, no characters. Full-bleed vertical portrait, filling the entire frame to all four edges.


```

## Node render spec



# MapView.gd rendering spec — drawing the living lantern-map over the paper

Target file: `scripts/MapView.gd` (a `Control` drawn in immediate mode via `_draw`, mounted by `Main.gd._show_map()` inside a 24px MarginContainer at `custom_minimum_size = (1, 1500)`). Reuse `UI.gd` palette + `UI.display_font()` for all color/type. Coordinates come from each chapter's `map_position {x,y}` mapped to `get_size()` exactly as the existing `_chapter_positions()` does (keep that fn). Keep `_visible_chapter_ids()` and `get_outgoing_chapter_ids()` for gating. y grows downward (P1 bottom @0.94 → finale top @0.03).

## A. Paper background (new — currently Main.gd uses a flat ColorRect `#05060A` panel)
In `Main.gd._show_map()`, replace the dark PanelContainer fill with the parchment art:
- Add a `TextureRect` of `res://assets/art/lantern_map_bg.png` BEHIND the MapView, `STRETCH_KEEP_ASPECT_COVERED`, overscanned ~26px on every side (copy the pattern in `Main.gd._add_image_backdrop`, lines 601–613) so no paper edge/hairline shows.
- Over it: a `LanternGlow` (reuse `scripts/ui/LanternGlow.gd`) positioned near the current/frontier node so the warm key light pools where the player should look; and a faint `RainOverlay` (`scripts/RainOverlay.gd`) with low alpha for the wet-in-the-rain feel. MapView itself draws only nodes/routes/legend on top (transparent background — drop `_draw_fog`'s heavy bands or soften them to a top-only smoke wash).

## B. Palette constants (add at top of MapView.gd, sourced from UI.gd)
```gdscript
const FATE_MERCY    := UI.AMBER                       # warm
const FATE_TRUTH    := UI.SIGNAL_BLUE                 # cold
const FATE_SURVIVAL := Color(0.66, 0.30, 0.26, 1.0)   # ember/blood-warm (matches current _path_color survival)
const FATE_NEUTRAL  := UI.PARCHMENT
const ROUTE_COLD    := Color(0.30, 0.36, 0.46, 0.30)  # roads not taken
const ROUTE_WARM    := UI.AMBER                        # the walked lifeline
const SEAL_FILL_COLD := Color(0.10, 0.09, 0.08, 0.95)
```
Helper `_fate_color(path: String) -> Color` = the existing `_path_color()` but returning the constants above.

## C. Per-node + per-edge state model (extend, don't replace, existing logic)
For each chapter compute (reusing `GameState`):
- `unlocked = GameState.is_chapter_unlocked(id)`, `completed = GameState.is_chapter_completed(id)`, `veiled = not unlocked and not completed` (as today, MapView.gd:73–76).
- `on_path = completed and GameState.decisions.has(id)` — i.e. this completed node is part of the walked line.
- `is_current` — the single live frontier: the unlocked, NOT-completed node that is the deepest-reached. Cheap heuristic: among unlocked-and-not-completed ids, pick the one whose `map_position.y` is smallest (highest up = furthest along); only that one gets the lantern pin + brightest breath.

For each edge `from_id → to_id` (via `get_outgoing_chapter_ids`), classify:
- **walked (amber):** `GameState.is_chapter_completed(from_id)` AND the chosen choice in `GameState.decisions[from_id]` actually unlocks `to_id`. Resolve with `StoryDatabase.get_choice(from_id, GameState.decisions[from_id])` and check its `effects.unlock` contains `to_id`. This is the precise "did Noor walk THIS road" test (the current code only checks completed/unlocked, so it lights ALL outgoing edges — fix that here).
- **cold (blue-grey):** both endpoints known but not walked.
- **latent:** `to_id` veiled → draw nothing (or a faint dotted stub into the fold-shadow).

Edge fate color = `_fate_color(to_chapter.primary_path)` for tint biasing (§F).

Persistence: nothing new needed — `GameState.decisions` + `completed_chapters` already survive save/load (GameState.gd:75–119), so the map redraws identically on round-trip.

## D. Drawing routes (`_draw_paths` rewrite)
Draw order: latent → cold → walked (walked on top so the lifeline always reads). For each visible edge:
- Build a **curved** polyline, not `draw_line`. Use a quadratic Bézier: control point = midpoint + perpendicular offset, where offset magnitude/sign comes from a deterministic hash of `from_id+to_id` (so wobble is stable). Sample ~16 points into a `PackedVector2Array`, draw with `draw_polyline(pts, color, width, true)`.
- **Cold edge:** `draw_polyline(pts, ROUTE_COLD, 2.0, true)`, optionally drawn as 2–3 short dashes for a hand-broken look.
- **Walked edge:** two passes like current code (MapView.gd:57–58) but on the curve — wide halo `Color(amber, 0.16)` width ~10, then crisp core `Color(amber, 0.78)` width ~3. Add a faint blue under-vein pass first (`Color(SIGNAL_BLUE, 0.12)`, width ~5) so the road looks made of signal-ink bleeding under the amber.
- **Traveling glint:** sample the curve at `f = fposmod(t * 0.25 + edge_phase, 1.0)` and draw a small `draw_circle(pt, 4, amber)` + tiny glow so the lifeline looks like it's still being inked/humming. `edge_phase` = hash-derived so glints on parallel edges don't sync.
- **Redraw animation (the payoff):** keep a `var _edge_anim := {}` dict `edge_key -> elapsed`. When `set_chapters` / a `GameState.state_changed` refresh detects a newly-walked edge (compare against a cached set), start its timer at 0. While `elapsed < ~1.0`: draw the walked edge progressively — first reveal the blue under-vein along `0..f` of the curve (signal-ink crawling), then cross-fade the amber core in as `elapsed` passes ~0.5. Sibling edges from the same `from` node that are now cold get a one-shot fade from drawable→`ROUTE_COLD` over the same window ("the map forgets refused roads", echoing act3_01). Connect to `GameState.state_changed` in `_ready` to trigger refresh.

## E. Drawing nodes (`_draw_nodes` rewrite) — wax-seal language
`pulse := 0.5 + 0.5*sin(t*2.4)` (keep). For each visible node at `pos`:
- **veiled:** NO `?` disc. Draw a soft dark smoke blob (2–3 stacked low-alpha `draw_circle` of `Color(0.04,0.05,0.07, ~0.5)`, radius ~NODE_R) + a barely-there blue water-mark `draw_arc(pos, NODE_R*0.8, 0, TAU, 40, Color(SIGNAL_BLUE, 0.10), 1.0)`. No label.
- **completed off-path:** spent seal — `draw_circle(pos, NODE_R, SEAL_FILL_COLD)`, thin desaturated ink ring `draw_arc(pos, NODE_R, 0, TAU, 64, Color(0.45,0.42,0.40,0.5), 2.0)`. No glow.
- **chosen-path (on_path):** spent seal fill + a steady warm ember core `draw_circle(pos, NODE_R*0.30, Color(AMBER, 0.9))` + warm ink ring in amber. (Same skeleton as current completed branch, MapView.gd:85–89, just warmer + only for on-path.)
- **available (unlocked, not completed):** breathing lantern glow via existing `_glow(pos, NODE_R*(1.7+0.25*pulse), AMBER, 0.05+0.05*pulse)` (MapView.gd:100–104) + wax seal filled in the node's `_fate_color(primary_path)` darkened ~50% + bright amber brush ring `draw_arc(..., Color(0.95,0.78,0.45, 0.85+0.15*pulse), 3.0)`.
- **current (the one frontier):** same as available but brighter breath AND draw a small brass-lantern/pin glyph above the seal (a tiny filled teardrop + amber dot, or reuse the flame look from `LightTrace._draw` lines 234–237). Only ever rendered for the single `is_current` node.

Optionally render the seal as a stamped **stroked ring with a short inked tick toward the parent node** (un-inked at the far end for available) to reinforce "the map is mid-drawing this road."

## F. Labels
Keep `map_label` (MapView.gd:96). Render with `UI.display_font()` at size ~34, letter-spaced feel, with `draw_string` after a 1px dark `draw_string` shadow offset for legibility on parchment:
- on_path/completed → `UI.PARCHMENT`
- available/current → `Color(0.96,0.84,0.55)` (warm)
- veiled → skip entirely.
Do NOT draw chapter titles here — titles live in `Main.gd._show_chapter_preview`. Keep the map terse.

## G. Legend + fate sigil (new, in MapView `_draw`, lower-left over dark band)
After nodes, draw a tiny inked legend block anchored bottom-left (within ~`Vector2(40, size.y-220)`): 4 rows, each a 12px sample glyph + a one-word `draw_string` in `UI.MUTED`/parchment small: lit-seal="open", cooled-seal="behind", amber-line="walked", blue-line="let go". Keep alpha low so it reads as marginalia.
Fate sigil: read `GameState.dominant_fate()`; draw a small glyph in a corner cartouche tinted `_fate_color(dominant)`, alpha scaled by `GameState.fate[dominant]` (more ink as the fate deepens). Mercy=cupped-hands/lantern, Truth=open-eye, Survival=blade — even simple 4–6 segment `draw_polyline` glyphs read fine at this size.

## H. Input / hit-testing (keep, minor tweak)
Keep `_gui_input` + `_select_node_at` (MapView.gd:23–27, 106–115) and `TAP_RADIUS`. Only allow selecting `GameState.is_chapter_unlocked(id)` nodes (already enforced, line 113) — veiled smoke is non-interactive. The `chapter_selected` signal → `Main.gd` `_show_chapter_preview` path is unchanged.

## I. Performance / scope
~26 chapters, ~40 edges, immediate-mode `_draw` every frame is already what the file does. Curves = 16-sample polylines (cheap). The redraw animation is a handful of per-edge floats. No shaders required; everything uses `draw_circle`/`draw_arc`/`draw_polyline`/`draw_string` already imported. Deterministic hashing for wobble/glint-phase: `var h := hash(from_id + "->" + to_id); var wob := (float(h % 1000)/1000.0 - 0.5)`. Connect `GameState.state_changed` in `_ready()` to `queue_redraw` + diff the walked-edge set for animation triggers.

