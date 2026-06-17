# Asset Prompt Pack — *Ashes of the Heartline* (Vertical Slice)

> **Source of truth:** `docs/visual_style_guide.md` (Gate 1 LOCKED 2026-06-17), `data/chapters.json`, `docs/story_bible.md`.
> **Slice scope (confirmed from `data/chapters.json`):** `prologue_01` "The Lantern Wakes", `prologue_02` "Eli's Last Message", `act1_01` "The Bridge of Names".
> **Target device:** iPhone portrait, `1170 x 2532` (≈9:16). Godot 4.6, `STRETCH_KEEP_ASPECT_COVERED`.
> Paste any single numbered block below into ChatGPT / GPT-image and it will work standalone (each one already carries its own style preamble). Generate in the order given.

---

## 1. HOW TO USE THIS PACK — the GPT-image consistency workflow

This game lives or dies on consistency. GPT-image does not remember between chats, so consistency is engineered by **you**, manually, every time. Follow this exact loop:

### Step A — Build the three character reference sheets FIRST
Before any panel, generate the three reference sheets in §3 (Noor, Eli, Static Warden). Generate each in its own fresh chat, iterate until it nails the silhouette + palette, then **download and keep each as a file**. These three images are your "character bible." Do not start panels until all three exist and you are happy with them.

### Step B — Attach the reference into every panel that features that character
For every per-asset prompt below that involves a named character, the GPT-image workflow is:
1. Open a chat, **attach the relevant character reference sheet image(s)** (Noor's sheet for Noor scenes, the Warden's sheet when a Warden appears, etc.).
2. Type: `Use the attached reference for the character's design, silhouette, costume, and palette. Keep them identical. New scene below:` then paste the asset prompt.
3. If two characters share a frame (e.g. opening-cinematic panels with Noor + Eli, or Noor + Warden), attach **both** sheets and say `Match both attached references.`

### Step C — Keep the STYLE PREAMBLE fixed and verbatim
Every prompt below already begins with one of the three locked preambles from §2. **Never paraphrase or trim the preamble** — that text is what holds the whole game to one look. If you regenerate, regenerate with the *identical* preamble text. Treat the preamble as code, not prose.

### Step D — Always request 9:16, then crop to true portrait
GPT-image is loose on aspect ratio. Always end with `Vertical 9:16 full-bleed composition.` Then **crop the result to exactly 1170 x 2532** (or proportional, e.g. 1024 x 2274) before it goes in the engine. Backgrounds must be full-bleed: **no border, no paper margin, no letterbox bars** baked in (comic *panels* are the one exception — a thin inked panel border is allowed there). If the model adds margins, re-run with `fill the entire frame edge to edge, no border, no paper margin.`

### Step E — Always forbid text/logo/UI
Every preamble ends with `No text, no logo, no UI, no watermark.` Keep it. If a generation sneaks in fake glyphs/letters, re-run and add `absolutely no letters, no runes, no readable symbols.` Story-relevant glyphs (Closed Eye, Split Road, Locked Door) must read as **abstract light-marks**, never as legible text.

### Step F — Keep lighting direction consistent across a panel sequence
For the opening cinematic (§5, panels OC-01…OC-08) and the transition panels (TR-01…TR-04), the warm amber key must come from a **consistent direction** so crossfades don't flicker. This pack fixes it: **amber key comes from frame-LEFT / lower-left, cold signal-blue intrudes from the upper-right / depth.** Each panel prompt restates this. If a panel comes back with the light flipped, re-run with `warm amber key light from the lower-left, cold blue from upper-right` appended.

### Step G — Deliver depth for parallax (panels + cinematics)
Motion-comic panels are stills the engine pans/zooms and layer-separates. Each panel below specifies **FG / MG / BG** bands and the intended **camera move**. When generating, you can either (a) generate the full composition and let the engine fake parallax, or (b) for hero panels, re-run the same prompt three times asking for "foreground elements only on transparent/black", "midground subject only", "background only" to get clean parallax plates. Always keep the **bottom ~30% darker and detail-light** (caption/dialogue safe zone).

### Step H — Iterate cheap, lock, move on
Generate 3-4 variations per asset, pick the one with the strongest **black silhouette read at thumbnail size** (squint test — the main shape must read instantly), lock it, name it per §4, drop it in `assets/art/`.

---

## 2. THE THREE FIXED STYLE PREAMBLE BLOCKS

Copy verbatim. These are transcribed from `docs/visual_style_guide.md §0` (the locked Gate-1 formulas). Pick the one matching the asset's MODE tag.

### PREAMBLE — BACKGROUND mode (Mode C) — the default for all scene backgrounds
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light is the hero, revealing only the key subject, everything else dissolving into ink darkness. One sparse cold signal-blue glint as the only other color. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Lower third kept dark and quiet for on-screen text. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.
```

### PREAMBLE — COMIC PANEL mode (Mode C) — for motion-comic + transition panels
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. A single warm amber key light against near-black ink shadow; one sparse cold signal-blue accent only. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.
```

### PREAMBLE — INK-WASH ACCENT mode (Mode D) — special emotional / memory beats ONLY
```
Rendered as monochrome-leaning ink-wash / sumi-e watercolor: diluted ink washes, visible paper texture and water-bleed edges, expressive loose brush strokes, spotted blacks, restrained warm amber and sparse cold signal-blue tint, hand-painted graphic-novel feel, atmospheric and tender. Grim but poetic, never gory. Vertical 9:16 composition. No text, no logo, no UI, no watermark.
```

### NEGATIVE-guidance line (append to any prompt if the model drifts)
```
Avoid: soft even digital-painting render with no true blacks; low-contrast grey murk; bright or saturated fantasy color; teal-and-orange blockbuster grading; clean sci-fi surfaces, neon, holograms, glossy tech; cute or chibi proportions, anime gloss, photorealism; busy frames with no dominant black shape or focal light; visible gore or wounds; any readable text, letters, runes, logos, watermarks, or UI.
```

### Strict palette (for reference — bake these values into your mental model)
| Name | Hex | Use | Budget |
|---|---|---|---|
| Ink | `#070608` | shadow fields, line, dominant value | 55-65% |
| Coal | `#15171C` | near-black structure | ~10% |
| Amber | `#E8BC6A` | lantern key light, focal warmth | 8-12% |
| Ember | `#C8741E` | deeper warm, firelight cores | ~3% |
| Parchment | `#D8CDBB` | bone/paper, faces in light, the map | 5-8% |
| Signal blue | `#3E6E9E` | static, glyphs, Heartline veins, Warden cracks (accent only) | 3-5% |
| Blood | `#7A2A24` | true-tragedy beats only | <1% |

> Rule: warm and cold never split the frame 50/50. Amber dominates the focal area; blue is a thin cold intrusion; everything else is black.

---

## 3. CHARACTER REFERENCE-SHEET PROMPTS (generate these FIRST)

Each is fully self-contained (carries its own preamble). Generate in a fresh chat, iterate to lock, download. Reference sheets are an exception to "full-bleed": a flat near-black backdrop is fine so the figure pops for later compositing.

### CHAR-NOOR — Noor reference sheet  · MODE C (background-mode preamble)
> **File when locked:** `assets/art/_style/ref_noor.png`
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light against near-black ink shadow; one sparse cold signal-blue accent only. Confident hand-inked detail and visible brush texture. Grim and poetic, never gory. No text, no logo, no UI, no watermark.

CHARACTER REFERENCE SHEET for NOOR, the protagonist of a dark gothic narrative game. Three views of the SAME young woman on a flat near-black ink backdrop: a full-body front-3/4 standing pose on the left, a back view in the center (her signature read — hood up, lantern arm raised), and a head-and-shoulders close-up on the right with her face revealed in amber light.

Noor is a young courier, late teens / early twenties, lean and weary but determined, guarded. She wears a worn HOODED coat heavy and rain-soaked, practical boots, a small leather satchel across the body. Her signature object and only major light source is an old BRASS LANTERN held in one hand — inside it a faint living paper map glows with thin amber-and-blue veins of light. Silhouette must read instantly as HOOD + LANTERN ARM. Face mostly in shadow, parchment-toned skin highlight only where the amber catches it; tired eyes. The amber lantern is the warm key; a single thin cold signal-blue glint reflects in the brass. Everything not touched by light dissolves into deep ink black.

Consistent costume and proportions across all three views so this sheet can be reused as a character reference. Vertical 9:16 sheet layout.
```

### CHAR-ELI — Eli reference sheet  · MODE D (ink-wash accent preamble)
> **File when locked:** `assets/art/_style/ref_eli.png`
> *Eli is the one place blue becomes tender. Render in the ink-wash register so he reads softer than the world around him.*
```
Rendered as monochrome-leaning ink-wash / sumi-e watercolor: diluted ink washes, visible paper texture and water-bleed edges, expressive loose brush strokes, spotted blacks, restrained warm amber and sparse cold signal-blue tint, hand-painted graphic-novel feel, atmospheric and tender. Grim but poetic, never gory. No text, no logo, no UI, no watermark.

CHARACTER REFERENCE SHEET for ELI, a fragile young boy, the protagonist's little brother, on a flat near-black backdrop. Two views of the SAME child: a full-body suspended/floating pose on the left, and a head-and-shoulders close-up on the right.

Eli is rendered almost ENTIRELY in cold tender signal-blue light, as a living anchor suspended and haloed in soft glow — not menacing, but sad and exhausted, innocent. Rainwater droplets float around him as if time has stopped. Faint cable-like threads of pale blue light trail around his arms and wrists, connecting him to something unseen. Soft sad eyes, gentle face. A barely-there warm amber rim from below is the only warmth, so he reads as the one tender place blue lives in this world. Loose ink-wash bleed at the edges of the glow.

Consistent design and proportions across both views so this sheet can be reused as a character reference. Vertical 9:16 sheet layout.
```

### CHAR-WARDEN — Static Warden reference sheet  · MODE C (background-mode preamble)
> **File when locked:** `assets/art/_style/ref_warden.png`
> *Dread by restraint. Read as a shape + a mask-glint, never fully detailed.*
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first. A single warm amber key light against near-black ink shadow; one sparse cold signal-blue accent only. Confident hand-inked detail and visible brush texture. Grim and poetic, never gory. No text, no logo, no UI, no watermark.

CHARACTER REFERENCE SHEET for a STATIC WARDEN, the blind hunter enemy of a dark gothic game, on a flat near-black ink backdrop. Two views of the SAME figure: a full-body standing silhouette on the left, and a head/mask close-up on the right.

The Warden is tall, thin, and unnervingly still — read primarily as a BLACK SILHOUETTE. It wears a torn black raincoat wrapped and tangled in broken signal wires that trail off it like loose nerves. Its face is hidden behind a CRACKED PORCELAIN MASK, blank and elegant, with thin cold signal-blue light leaking from the cracks and from where eyes should be. It is blind — it tilts its head as if listening. Elegant, wrong, motionless. Almost no detail anywhere except the mask cracks and a few wet wire highlights; the rest is pure ink black. A faint warm amber edge defines one shoulder so it doesn't vanish entirely. Dread by restraint, never gory.

Consistent design and proportions across both views so this sheet can be reused as a character reference. Vertical 9:16 sheet layout.
```

---

## 4. NAMING CONVENTION

Match the existing `assets/art/` folder so generated PNGs drop straight in and the engine finds them via the `background` paths already in `data/chapters.json` and the hard-coded title path in `scripts/Main.gd`.

**Rules**
- All lowercase, `snake_case`, `.png` only.
- Backgrounds: filename = the exact tail of the `background` field in `chapters.json` (do NOT rename these — the engine loads them by that path).
- Final export: **1170 x 2532** (or proportional 9:16 crop). Drop the `.png` into `assets/art/`; Godot regenerates the `.png.import` sidecar on next import.
- Reference sheets, style comps, and variants live in `assets/art/_style/` (matches existing `cmp_bg_C.png`, `style_01_*`, etc.).
- Motion-comic + transition panels: new namespace `cine_*` / `trans_*` (no engine slot wired yet — these feed the opening cinematic / transition system).

**Locked filenames for this slice**

| Asset | Filename | Engine reference |
|---|---|---|
| Prologue 1 background | `assets/art/prologue_01_background.png` | `chapters.json` → `prologue_01.background` (exists) |
| Prologue 2 background | `assets/art/prologue_02_background.png` | `chapters.json` → `prologue_02.background` (exists) |
| Act 1.1 background | `assets/art/act1_01_bridge_of_names.png` | `chapters.json` → `act1_01.background` (exists) |
| Title key art | `assets/art/title_key_art.png` | `Main.gd:527` hard-coded (exists) |
| World-map background | `assets/art/world_map_background.png` | new slot for `MapView` backdrop (not yet wired) |
| Char ref — Noor | `assets/art/_style/ref_noor.png` | reference only |
| Char ref — Eli | `assets/art/_style/ref_eli.png` | reference only |
| Char ref — Warden | `assets/art/_style/ref_warden.png` | reference only |
| Opening cinematic panels | `assets/art/cine_open_01.png` … `cine_open_08.png` | motion-comic sequence |
| Transition panels | `assets/art/trans_p2_to_act1_01.png` … `_04.png` | prologue→act bridge |

> Parallax plates (optional, §1 Step G): suffix the panel name, e.g. `cine_open_03_fg.png`, `cine_open_03_mg.png`, `cine_open_03_bg.png`.

---

## 5. PER-ASSET PROMPTS — vertical slice

Each block is numbered, named, tagged with its MODE, and self-contained. Generate backgrounds with **no characters** (the engine overlays UI/text; characters live in panels). Reminder: lower ~30% stays dark for the text/UI safe zone.

---

### BG-01 · Prologue 1 background — "The Lantern Wakes" · MODE C (background)
> **File:** `assets/art/prologue_01_background.png` · **Scene:** Noor's apartment, East Gutter District. The lantern wakes on the night the district loses power. **No characters.**
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light is the hero, revealing only the key subject, everything else dissolving into ink darkness. One sparse cold signal-blue glint as the only other color. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Lower third kept dark and quiet for on-screen text. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.

SCENE: the interior of a ruined apartment room during black rain, the night the district lost power. On a worn wooden table sits an old BRASS LANTERN burning with no oil — its warm amber glow is the single hero light, pooling on the table and falling off fast into pure black. Beside it a LIVING PAPER MAP unfolds by itself, drawing its first road in faint blue veins of light (the one cold signal-blue accent). A cracked window at the back lets through thin diagonal streaks of black rain and the distant cold silhouette of gothic signal towers. Wet, peeling walls swallowed by ink shadow. Three small childhood objects rest near the lantern in the amber pool — a tiny glass bird, a coil of blue thread, a tin star badge. Lonely, intimate, grieving. No people in frame.
```

---

### BG-02 · Prologue 2 background — "Eli's Last Message" · MODE C (background)
> **File:** `assets/art/prologue_02_background.png` · **Scene:** the stairwell beneath Noor's home; Wardens climbing from below. **No characters in clear view — only an implied threat.**
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light is the hero, revealing only the key subject, everything else dissolving into ink darkness. One sparse cold signal-blue glint as the only other color. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Lower third kept dark and quiet for on-screen text. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.

SCENE: a narrow concrete stairwell inside a gothic post-apocalyptic apartment block, looking DOWN the spiraling steps into deeper black. Black rain leaks through cracks in the ceiling as fine diagonal ink streaks, beading on wet walls. A warm amber lantern glow enters from the upper-left and pools on the top steps and railing, falling off fast into total ink darkness below. On the wet wall, three abstract cold signal-blue glyph-marks burn faintly — a closed-eye shape, a split-road fork, a locked-door square — reading as light-marks, NOT readable letters. Scattered debris and small lost family objects on the steps. At the very bottom of the stairs, near-total black, a single faint cold-blue glint hints at something climbing up unseen. Lonely, dramatic, dread building from below. No clearly visible figures.
```

---

### BG-03 · Act 1.1 background — "The Bridge of Names" · MODE C (background)
> **File:** `assets/art/act1_01_bridge_of_names.png` · **Scene:** Saint Orra's Bridge — a flooded gothic bridge that only holds remembered names. Refugees as distant silhouettes are OK (background extras, not hero characters).
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light is the hero, revealing only the key subject, everything else dissolving into ink darkness. One sparse cold signal-blue glint as the only other color. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Lower third kept dark and quiet for on-screen text. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.

SCENE: a flooded gothic stone bridge at night, Saint Orra's Bridge, receding into fog and black rain. The bridge is the vertical spine of the composition, leading the eye from the dark lower foreground up toward a distant cold signal-blue signal tower on the horizon. A few small huddled refugee SILHOUETTES carry tiny amber lanterns along the bridge — distant, faceless, dark shapes only. Broken saint statues lean from the railings, half-swallowed in ink shadow. Name-plaques set into the wet stone glow with faint warm amber light (abstract glowing marks, not readable text). Black water below catches a single amber reflection. Black rain as fine diagonal ink streaks. Tragic, processional, sorrowful. Keep the lower third dark and quiet.
```

---

### KEY-01 · Title key art · MODE C (background)
> **File:** `assets/art/title_key_art.png` · Used behind the title screen (`Main.gd`). Title text is added by the engine — leave generous dark space, especially the **lower 40%** where "ASHES OF THE HEARTLINE" and buttons sit. **Attach `ref_noor.png`** and prepend the line from §1 Step B.
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber lantern key light is the hero, revealing only the key subject, everything else dissolving into ink darkness. One sparse cold signal-blue glint as the only other color. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.

TITLE KEY ART: NOOR, a young hooded courier (match the attached reference), seen from BEHIND and slightly below, standing small in the upper-center of the frame, facing away into the dark. She holds her brass LANTERN raised — its warm amber light is the single hero glow, carving her hood-and-lantern silhouette out of the black and lighting fine diagonal black rain around her. Before her, a vast drowned gothic city of cathedral-like signal towers recedes into ink fog, one distant tower crowned with a thin cold signal-blue glow (the only other color). Flooded streets below catch a single broken amber reflection. The ENTIRE lower 40% of the frame is near-pure black negative space and empty wet ground — reserved for the title and menu, no detail there. Epic, lonely, tragic, poster-grade.
```

---

### MAP-01 · World-map background · MODE C (background)
> **File:** `assets/art/world_map_background.png` · Backdrop for `MapView` (the "Living Map" route screen). The engine draws path nodes/lines on top, so this is a **texture, not a finished map** — keep it readable and uncluttered, lower-center quiet for node overlay.
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, vast negative space, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro. A single warm amber key light against near-black ink shadow; one sparse cold signal-blue accent only. Confident hand-inked detail and visible brush texture; black rain as fine diagonal ink streaks. Grim and poetic, never gory. Vertical full-bleed 9:16 composition filling the entire frame edge to edge, no border, no paper margin. No text, no logo, no UI, no watermark.

SCENE: the surface of an old LIVING PAPER MAP of a drowned gothic city, seen as if unrolled across the whole tall frame — burned and water-stained parchment edges fading into ink black at the borders. Faint hand-inked coastline of flooded canals and broken bridges, suggested districts (a chapel district, a market district, an archive district) and a tall central signal tower near the top, all drawn loose and atmospheric, NOT labeled. Thin glowing routes run through the map like blood vessels: most a faint warm amber, a few veins a cold signal-blue. Soft amber lantern light grazes from the lower-left so the parchment texture reads; the rest dissolves into ink. Keep the composition open and uncluttered — empty parchment and black space across the middle and lower bands so glowing path-nodes can be drawn on top later. Mysterious, fragile, sacred. No readable text, no icons.
```

---

## 6. OPENING CINEMATIC — motion-comic panel sequence (~8 panels)

> **MODE C (comic panel)** for all eight. Story = **the fall of the Heartline and Eli taken** (from `docs/story_bible.md`: the Heartline runs on memory-resonant children; Eli is one; the towers collapse into permanent black rain; Wardens are born from damaged towers). **Panel OC-05 is MODE D (ink-wash)** — the tender memory beat where the blue first claims Eli.
>
> **Fixed lighting for the whole sequence (§1 Step F):** warm amber key from lower-LEFT, cold signal-blue from upper-RIGHT / depth. Restated in every panel.
> **Attach** `ref_eli.png` to panels with Eli (OC-04, OC-05, OC-07), `ref_warden.png` to panels with Wardens (OC-06, OC-08), `ref_noor.png` to OC-08.
> Each panel notes **CAMERA** (the engine's intended Ken-Burns move) and **PARALLAX** (FG/MG/BG bands).

### OC-01 · "The city that ran on memory" · MODE C (panel)
> **File:** `assets/art/cine_open_01.png` · **CAMERA:** very slow push-IN. · **PARALLAX:** FG = dark broken rooftop edge / wire; MG = the Heartline tower; BG = city skyline + sky.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — ESTABLISHING: the drowned gothic city of Veyr under a heavy night sky, before the fall. A single colossal cathedral-like SIGNAL TOWER (the Heartline) rises in the midground, its upper reaches haloed with a steady cold signal-blue glow from the upper-right. Warm amber window-lights flicker low across the dark city from the lower-left. A dark broken rooftop and a sagging signal wire frame the lower foreground. Vast and quiet, the calm before catastrophe.
```

### OC-02 · "It was never electricity. It was children." · MODE C (panel)
> **File:** `assets/art/cine_open_02.png` · **CAMERA:** slow pan UP the tower interior. · **PARALLAX:** FG = foreground cables/struts; MG = the rows of small suspended shapes; BG = blue glow void.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — REVEAL: the dark cathedral interior of the Heartline core. Rising into the upper-right glow, a vertical column of small CHILD-SHAPED SILHOUETTES suspended in faint cold signal-blue light, each haloed and connected by thin pale cable-threads — read as distant, reverent, tragic shapes, NOT detailed, never gory. Heavy black cables and brass struts cross the foreground in silhouette. A faint warm amber glint from the lower-left catches one strut. Sacred and horrifying at once. Suggestion, not shock.
```

### OC-03 · "The signal demanded more than they could give." · MODE C (panel)
> **File:** `assets/art/cine_open_03.png` · **CAMERA:** slow push-IN toward the cracking machine. · **PARALLAX:** FG = brass relay rim; MG = the overloading heart-machine; BG = blue-white flare.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — TENSION: a huge heart-shaped signal machine at the tower's core, brass and cable, beginning to OVERLOAD. Hairline cold signal-blue fractures spider across its black surface, leaking sharp blue light from the upper-right; the blue is brighter and more violent than anywhere else in the film. A warm amber relay rim glints in the lower-left foreground. Cables strain. Stillness about to break. Negative black space pressing in.
```

### OC-04 · "Eli heard it call his name." · MODE C (panel)  ·  **attach `ref_eli.png`**
> **File:** `assets/art/cine_open_04.png` · **CAMERA:** slow push-IN on Eli. · **PARALLAX:** FG = doorframe / dark edge; MG = small Eli figure; BG = blue light spilling toward him.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — REACTION: a small fragile boy, ELI (match the attached reference), stands tiny and alone at the lower-left of a vast black doorway, lit faintly warm amber from a home behind him on the lower-left. From the upper-right, a cold signal-blue light spills across the floor toward him like reaching water, beginning to touch his feet and turn the warm to cold. He looks up toward the unseen call, small and unafraid in a way that breaks the heart. A dark doorframe edges the foreground. Quiet dread.
```

### OC-05 · "The blue took him gently. That was the cruelty." · **MODE D (ink-wash)**  ·  **attach `ref_eli.png`**
> **File:** `assets/art/cine_open_05.png` · The deliberate emotional/memory beat — switch to the ink-wash register. · **CAMERA:** almost still, the faintest slow drift up. · **PARALLAX:** FG = floating rain droplets; MG = Eli rising; BG = soft wash glow.
```
Rendered as monochrome-leaning ink-wash / sumi-e watercolor: diluted ink washes, visible paper texture and water-bleed edges, expressive loose brush strokes, spotted blacks, restrained warm amber and sparse cold signal-blue tint, hand-painted graphic-novel feel, atmospheric and tender. Grim but poetic, never gory. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — MEMORY / TENDER BEAT: ELI (match the attached reference) lifted gently off the ground, suspended and haloed in soft cold signal-blue ink-wash light, arms loose, eyes calm and tired, rainwater droplets floating frozen around him as if time has stopped. Faint pale-blue cable-threads drift from his wrists. A last warm amber wash glows low from the lower-left, losing the fight against the blue. Loose watercolor bleed and visible paper grain at the edges. Unbearably soft and sad — the moment a child is taken without a struggle. Never gory.
```

### OC-06 · "The towers broke. The Wardens woke." · MODE C (panel)  ·  **attach `ref_warden.png`**
> **File:** `assets/art/cine_open_06.png` · **CAMERA:** slow pan RIGHT across the collapse. · **PARALLAX:** FG = falling debris/wire; MG = the rising Warden silhouettes; BG = collapsing tower.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — CATASTROPHE: the great signal tower fracturing and collapsing in the background, raining black debris and snapped wires across the frame. In the midground, two or three tall thin STATIC WARDENS (match the attached reference) rise from the ruin — black silhouettes in torn raincoats tangled in broken wires, cracked porcelain masks leaking cold signal-blue light from the upper-right. They stand unnaturally still amid the chaos. A warm amber fire-glow burns low at the lower-left. Birth of the hunters. Dread by restraint, never gory.
```

### OC-07 · "And the rain began, and never stopped." · MODE C (panel)
> **File:** `assets/art/cine_open_07.png` · **CAMERA:** slow push-OUT / pull-back to wide. · **PARALLAX:** FG = drowned street + a single floating child's toy; MG = flooded ruins; BG = dead tower in rain.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — AFTERMATH / WIDE: the drowned gothic city under heavy permanent black rain, dense fine diagonal ink streaks across the whole frame. The dead signal tower stands broken and unlit against the upper-right, a last cold signal-blue ember guttering at its crown. Flooded black streets stretch out, one low warm amber window-glow surviving in the lower-left. In the foreground floats a single small child's paper boat or glass-bird toy, catching a faint amber glint — the only intimate detail. Grief made into weather. Empty, vast, quiet.
```

### OC-08 · "One courier still had a lantern. And a brother to find." · MODE C (panel)  ·  **attach `ref_noor.png`**
> **File:** `assets/art/cine_open_08.png` · Hands off to gameplay. · **CAMERA:** slow push-IN settling on Noor. · **PARALLAX:** FG = dark doorway/arch; MG = Noor + lantern; BG = rain + distant tower.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — HERO INTRODUCTION: NOOR (match the attached reference), a young hooded courier seen 3/4 from behind, standing in a dark broken doorway in the lower-left, her brass LANTERN raised as the single warm amber key light carving her hood-and-lantern silhouette out of the black. Ahead of her the drowned city and the distant dead tower sit under black rain, with one cold signal-blue glint far in the upper-right depth. A dark stone arch frames the foreground. She is small against the ruin but resolved. The lower band stays dark and quiet.
```

---

## 7. PROLOGUE → ACT 1 TRANSITION PANELS (~4 panels)

> **MODE C (comic panel).** Bridges the end of `prologue_02` (Noor flees the stairwell, chooses the refugee route after decoding Eli's message) into the start of `act1_01` "The Bridge of Names." Same fixed lighting (amber lower-left, blue upper-right). **Attach `ref_noor.png` to all four.** TR-03 is the moment the route choice resolves toward Saint Orra's Bridge.

### TR-01 · "She ran before the stairwell could finish his name." · MODE C (panel)  ·  **attach `ref_noor.png`**
> **File:** `assets/art/trans_p2_to_act1_01.png` · **CAMERA:** quick-feel slow pan following motion DOWN-LEFT. · **PARALLAX:** FG = railing/steps; MG = Noor mid-stride; BG = blue glyph wall.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL: NOOR (match the attached reference) mid-stride, fleeing down a narrow concrete stairwell, her brass lantern swinging and trailing a warm amber smear of light from the lower-left. Behind her on the wet wall, faint cold signal-blue glyph-marks (a closed-eye, a split-road) glow from the upper-right, already fading. Her hood snaps with motion; her face is in shadow, set hard. Black rain streaks through ceiling cracks. Urgency carved in ink. Lower band dark.
```

### TR-02 · "The map drew three roads. She chose the one with people on it." · MODE C (panel)  ·  **attach `ref_noor.png`**
> **File:** `assets/art/trans_p2_to_act1_02.png` · **CAMERA:** slow push-IN on the glowing map in her hands. · **PARALLAX:** FG = her hands + lantern map; MG = her face/hood; BG = black.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — DETAIL / CLOSE: NOOR's hands (match the attached reference) cup the open brass lantern, the LIVING PAPER MAP unfolded inside it. Three glowing roads branch across the parchment — two faint warm amber, one a brighter chosen line. Her hood and shadowed jaw fill the upper-left in silhouette, downlit by the amber glow from below; a thin cold signal-blue reflection sits in the brass from the upper-right. Rain beads on the lantern glass. Intimate decision beat. Mostly black around the glow.
```

### TR-03 · "The road led to a bridge of the remembered and the forgotten." · MODE C (panel)  ·  **attach `ref_noor.png`**
> **File:** `assets/art/trans_p2_to_act1_03.png` · **CAMERA:** slow pan UP from street to bridge. · **PARALLAX:** FG = Noor's shoulder/back; MG = the bridge rising; BG = signal tower + rain.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — TRANSITION / ARRIVAL: over NOOR's dark shoulder (match the attached reference) in the lower-left foreground, the great flooded gothic SAINT ORRA'S BRIDGE rises ahead through black rain, leaning broken saint statues along its rails, faint warm amber name-plaques glowing in the wet stone. A distant cold signal-blue signal tower waits on the horizon in the upper-right. Her raised lantern throws warm amber across the near rail from the lower-left. The threshold between prologue and journey. Lower band dark for caption.
```

### TR-04 · "Every name the bridge forgot, it dropped into the flood." · MODE C (panel)  ·  **attach `ref_noor.png`**
> **File:** `assets/art/trans_p2_to_act1_04.png` · Final transition beat; settles into Act 1.1 gameplay. **CAMERA:** very slow push-IN, hold. · **PARALLAX:** FG = bridge edge + black water; MG = huddled refugee silhouettes; BG = tower + fog.
```
Rendered as a stark high-contrast noir ink comic panel in the style of Mike Mignola (Hellboy) and Sin City, with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame deep black, heavy spotted blacks and weighted brush-ink linework, hard chiaroscuro, silhouette-first staging with dramatic backlight. Warm amber key light from the lower-left against near-black ink shadow; one cold signal-blue accent from the upper-right depth. Visible hand-inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks. Grim, poetic, tragic, never gory. A thin inked panel border is allowed. Bottom band kept darker and detail-light for caption text. Vertical 9:16 composition. No text, no logo, no UI, no watermark.

PANEL — MOOD / SETTLE: a wider tragic view of Saint Orra's Bridge crowded with small huddled REFUGEE SILHOUETTES carrying tiny amber lanterns, dark faceless shapes inching across in the black rain. Faint warm amber name-plaques glow underfoot from the lower-left; the black flood below swallows the bridge's edge in the foreground, one amber reflection breaking on the water. A distant cold signal-blue tower glows in the upper-right fog. Sorrowful, processional, the weight of choosing who is remembered. Keep the lower third dark and quiet for on-screen text.
```

---

### Production reminders (pin these)
- Generate **CHAR-NOOR / CHAR-ELI / CHAR-WARDEN first**, lock, download — they gate everything else.
- Backgrounds (BG-01..03, KEY-01, MAP-01): **no hero characters in frame** (distant silhouette extras OK on the bridge). The engine overlays UI and adds an animated rain pass + lower vignette, so do not bake heavy rain into the very bottom band.
- Panels & cinematic: keep amber key **lower-left**, blue accent **upper-right** across the whole run so crossfades don't flicker.
- Crop every final to **1170 x 2532** (or proportional 9:16). Backgrounds full-bleed; panels may keep a thin inked border.
- File names are LOCKED in §4 — the three slice backgrounds and the title art must keep their exact existing names or the engine won't find them.