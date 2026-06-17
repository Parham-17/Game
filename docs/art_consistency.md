# Background Consistency Audit — *Ashes of the Heartline*

**Scope:** every `background` PNG on disk + every chapter `visual_prompt` in `data/chapters.json`, judged against the locked **Mode-C noir ink-wash** spine in `docs/visual_style_guide.md §0` and the reference comp `assets/art/_style/cmp_bg_C.png`.

---

## A. What actually exists on disk (and its verdict)

Only **5** chapters out of 24 currently ship a `background` PNG. The rest reference `visual_prompt` text only (no image generated yet). Here is every real background file, viewed and classified.

| Asset file (absolute) | Chapter / `chapters.json` slot | Verdict |
|---|---|---|
| `/Users/parhamkharbasi/Documents/New project/assets/art/prologue_01_background.png` | `prologue_01.background` | **ON-STYLE** ✅ |
| `/Users/parhamkharbasi/Documents/New project/assets/art/prologue_02_background.png` | `prologue_02.background` | **ON-STYLE** ✅ |
| `/Users/parhamkharbasi/Documents/New project/assets/art/act1_01_bridge_of_names.png` | `act1_01.background` | **ON-STYLE** ✅ |
| `/Users/parhamkharbasi/Documents/New project/assets/art/act1_02_house_without_doors.png` | `act1_02.background` | **OFF-STYLE** ❌ regenerate |
| `/Users/parhamkharbasi/Documents/New project/assets/art/act1_05_funeral_market.png` | `act1_05.background` | **OFF-STYLE** ❌ regenerate |

**Title / menu (not chapter backgrounds, but audited because they set first impression):**

| Asset file | Engine reference | Verdict |
|---|---|---|
| `/Users/parhamkharbasi/Documents/New project/assets/art/title_menu_bg.png` | **LIVE** — `Main.gd:7` `TITLE_BACKDROP` | **ON-STYLE** ✅ |
| `/Users/parhamkharbasi/Documents/New project/assets/art/title_key_art.png` | not referenced by engine | **OFF-STYLE** ❌ stray (see §D) |
| `/Users/parhamkharbasi/Documents/New project/assets/art/title_key_art_candidate_gothic.png` | not referenced (byte-identical to `title_key_art.png`) | **OFF-STYLE** ❌ stray (see §D) |

**Opening cinematic intro panels** (`Main.gd:10–15`, `assets/art/cinematic/intro_01..06.png`): spot-checked `intro_01`, `intro_04`, `intro_06` — all **ON-STYLE** ✅ (heavy black, amber-lantern hero, blue accent, Mignola line). They legitimately carry the thin inked panel border allowed by **COMIC PANEL mode**. Minor note: `intro_04`/`intro_06` show a faint cream paper edge; tolerable for a bordered panel, but if any future panel is reused full-screen, re-crop to kill the margin. These are panels, not backgrounds, so they are outside the strict full-bleed rule.

---

## B. Why the two chapter backgrounds are OFF-STYLE (concrete diagnosis)

Both `act1_02_house_without_doors.png` and `act1_05_funeral_market.png` are textbook hits on the style guide's **§8 anti-slop list** and **§1 "failure we are escaping"**:

- **No true blacks / no dominant black shape.** The frame is a uniform muddy brown-grey murk. The guide demands ~55–75% pure ink black (`#070608`) and silhouette-first staging. These have neither — every corner is filled with rendered detail.
- **No single amber hero light.** `act1_02` has a lantern but it is one of *many* warm point-sources scattered through the corridor; `act1_05` is a field of dozens of equal candle-flames. The guide requires **one warm key** that defines the focal point, everything else falling off fast into black.
- **Over-rendered "digital painting."** Soft airbrushed gradients, photoreal wet-stone textures, no weighted brush-ink line, no spotted blacks, no visible paper/ink-wash grain. This is the exact "generic dark concept-art render" the locked decision rejected.
- **Busy, low-contrast, no negative space.** Both frames are wall-to-wall stuff; there is no quiet ink field for dread or for the lower-third text safe zone.
- **Blue is absent / wrong.** Cold signal-blue is meant to be a sparse 3–5% eerie intrusion. It is missing here, so the palette reads as monochrome sepia rather than ink-black + amber + a cold-blue glint.

By contrast the three ON-STYLE backgrounds and `title_menu_bg.png` match `cmp_bg_C.png`: a wall of black, one amber lantern carving out the subject, a sparse blue glint, hard hand-inked edges, full-bleed to all four edges.

---

## C. The `visual_prompt` text problem (root cause, fix this too)

The PNGs are inconsistent because the **source prompts in `data/chapters.json` are inconsistent**. **Every single** `visual_prompt` field still ends in the old formula **"…painterly realism, no text, no UI"** (and several say "detailed props / dense emotional details"). That phrasing is what *produces* the muddy over-rendered look. The three chapters that came out on-style did so despite their prompt text, not because of it — they were regenerated with the locked preamble from `docs/asset_prompts.md`.

**Rule:** the words **"painterly realism," "detailed," "dense details," "cinematic 2D mobile game background"** are now banned from generation. Any time a background is (re)generated, drive it from the **template in `prompt_template`**, not from the raw `visual_prompt` string. The `visual_prompt` fields should eventually be rewritten to the new template, but for image generation the per-asset prompts in `per_asset_prompts_markdown` supersede them.

---

## D. The stray title key-art files

`title_key_art.png` and `title_key_art_candidate_gothic.png` are byte-identical (2,480,599 bytes each) and both OFF-STYLE (lush Bloodborne-painterly street, soft murk, no graphic black). The engine does **not** load them — `Main.gd:7` uses `title_menu_bg.png`, which is on-style. So they are dead weight, not a live inconsistency. Recommendation: move both to `assets/art/_legacy/` to prevent anyone re-wiring them later. No regeneration prompt is needed because the live menu background is already correct; a fresh hero key-art is optional and, if wanted, should use `KEY-01` in `docs/asset_prompts.md` (already on-spec).

---

## E. The 8 consistency rules that keep ALL backgrounds matching

1. **One spine, no exceptions.** Every *background* uses **Mode C** (noir ink). **Mode D** (ink-wash) is only for deliberate tender/memory *beats* — never a chapter background. Backgrounds in this game = Mode C, full stop.
2. **Black is the majority.** 55–75% of every frame is pure/near-pure ink black (`#070608`). Compose big black shapes first; detail only where light lands.
3. **One warm amber hero light.** Exactly one dominant amber key (the lantern or an in-world equivalent), pooled and falling off fast. Never multiple equal warm sources, never an evenly-lit scene.
4. **Blue is a sparse cold intrusion (3–5%).** Cold signal-blue only — glyphs, static, tower glow, Heartline veins. Warm and cold never split the frame 50/50; amber owns the focal area.
5. **Ink, not airbrush.** Weighted hand-inked brush line, spotted blacks, visible paper/wash grain. No soft photoreal gradients, no glossy surfaces, no "concept-art" render.
6. **Full-bleed, portrait, no frame.** Fills the entire 9:16 frame edge-to-edge — **no border, no paper/cream margin, no letterbox bars** baked in. (Comic *panels* may keep a thin inked border; backgrounds may not.) Final crop **1170 × 2532**.
7. **Lower ~30% stays dark and quiet.** Reserved for on-screen text/UI and the engine's vignette+rain pass. No critical detail there; don't bake heavy rain into the very bottom band.
8. **No baked text/logo/UI.** Story glyphs (Closed Eye, Split Road, Locked Door, name-plaques) render as **abstract light-marks**, never legible letters or runes.

**Generation hygiene:** keep the preamble verbatim (treat it as code), generate 3–4 variants, pick the one that wins the thumbnail squint test (strongest black silhouette read), then crop full-bleed and drop into `assets/art/` under the exact existing filename so Godot finds it via the `background` path.

---

## F. Bottom line

- **2 chapter backgrounds need regeneration:** `act1_02_house_without_doors.png`, `act1_05_funeral_market.png`. Ready-to-paste prompts are in `per_asset_prompts_markdown`.
- **2 stray title files** (`title_key_art.png`, `title_key_art_candidate_gothic.png`) are off-style but unused — archive them, no regen required.
- **19 chapters have no background image yet** and **all carry off-spec "painterly realism" `visual_prompt` text.** When the user gets to them, generate from the template — never from the raw `visual_prompt`. To make that turnkey, `per_asset_prompts_markdown` also includes ready prompts for the highest-priority not-yet-generated backgrounds so they are born on-style.

## Prompt template

```
REUSABLE GPT-IMAGE BACKGROUND TEMPLATE — "Ashes of the Heartline" (Mode C, locked).
Paste verbatim into ChatGPT / GPT image. Replace ONLY the [SCENE] slot. Keep everything else identical every time — this preamble is what holds all backgrounds to one look. Do NOT add the words "painterly", "realism", "detailed", or "comic panel/page".

---

Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: [SCENE]

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.

(If the result drifts, re-run and append: "Avoid soft even digital-painting render with no true blacks; avoid low-contrast grey or brown murk; avoid multiple equal light sources; avoid bright or saturated fantasy color and teal-and-orange grading; avoid clean glossy or photoreal surfaces; avoid busy frames with no dominant black shape; avoid any border, frame, or paper margin. Fill the entire frame edge to edge.")
```

## Per-asset prompts

# Ready-to-paste background prompts (GPT image)

Each block already contains the locked template; only the SCENE line changes. Generate 3–4 variants, pick the strongest black-silhouette thumbnail read, crop FULL-BLEED to **1170 × 2532**, and save under the **exact filename shown** so Godot loads it via the `background` path in `data/chapters.json`. Backgrounds carry **no border and no characters** (distant faceless silhouettes only where noted).

---

## PRIORITY 1 — REGENERATE (off-style PNGs already on disk)

### 1. `assets/art/act1_02_house_without_doors.png`  ·  chapter `act1_02` "The House Without Doors"
> Replaces the muddy over-rendered corridor. Goal: a wall of black, ONE amber lantern glow low, a single blind-hunter silhouette far down the hall as a cold-blue glint.

```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: a long abandoned apartment corridor with NO visible doors, peeling wallpaper half-swallowed in ink black, the perspective receding straight down the hall into total darkness. A single warm amber lantern glow sits low in the near-right foreground, carving a small pool of light out of the black and lighting a few fine diagonal black-rain streaks; the rest of the corridor collapses into deep ink shadow. Far down the hall, at the vanishing point, the tall thin BLACK SILHOUETTE of a blind Static Warden stands unnaturally still, marked only by a faint cold signal-blue glint leaking from its cracked mask — the single cold accent. Wet floor catches one broken amber reflection. Vast negative black space; gothic dread by restraint.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

### 2. `assets/art/act1_05_funeral_market.png`  ·  chapter `act1_05` "The Funeral Market"
> Replaces the busy sepia bazaar (dozens of equal flames). Goal: huge black iron vault, ONE amber stall-lantern hero, masked merchants as silhouettes, a single cold-blue charm glint.

```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: an underground funeral market inside a flooded gothic train station, a vast black iron-vaulted ceiling swallowing the top of the frame in ink shadow. ONE warm amber lantern hangs over a single merchant stall in the midground as the hero light, pooling on a draped table of hanging memory-charms and falling off fast into black; a few faceless masked merchant SILHOUETTES stand dark and still around it. Black floodwater fills the foreground, catching one amber reflection. From the far depth, a single hanging charm gives off a thin cold signal-blue glint — the only other color. Black rain drips as fine diagonal ink streaks from the iron ceiling. Sorrowful, hushed, sacred-grim; most of the market lost in deep negative black.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

---

## PRIORITY 2 — GENERATE ON-STYLE FROM BIRTH (chapters with off-spec `visual_prompt`, no PNG yet)

These slots have no image on disk but their `visual_prompt` in `chapters.json` still says "painterly realism." Use these instead so the next backgrounds ship consistent. Filenames follow the established `actX_NN_short_slug.png` convention; if you prefer, mirror them back into the chapter's `background` field.

### 3. `assets/art/act1_03_girl_under_bell.png`  ·  `act1_03` "The Girl Under the Bell"
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: a flooded gothic schoolyard at night beneath a colossal cracked chapel BELL hanging huge and black in the upper frame, its rim catching a thin cold signal-blue gleam. Below, black floodwater fills the ground; a small low warm amber lantern glow rests at the water's edge as the hero light, throwing one broken reflection. Faint cold-blue memory-echoes ripple as thin rings around a few puddles — the only other color. Broken gothic ruins dissolve into deep ink shadow at the edges. Quiet, sorrowful, magical-tragic; vast black negative space around the bell.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

### 4. `assets/art/act1_04_first_tower.png`  ·  `act1_04` "The First Tower"
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: the interior of a ruined gothic signal tower above a flooded district. Heavy black machinery — exposed wires, brass relays, rotating dials — looms in silhouette, mostly swallowed by ink black. A single warm amber lantern glow sits low on a relay panel as the hero light, catching the brass and a few diagonal black-rain streaks before falling into darkness. A thin thread of cold signal-blue electricity arcs across one snapped wire in the depth — the only other color. Distant rooftop silhouettes watch from the far black. Vast negative space; grim industrial-gothic dread.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

### 5. `assets/art/act1_06_man_who_sold_tomorrow.png`  ·  `act1_06` "The Man Who Sold Tomorrow"
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: a dark wet street clock-stall beneath a dead broken billboard, the whole upper frame lost in ink black. Old pocket watches hang down like fruit from the stall, only their nearest edges catching a single warm amber lantern glow that pools low as the hero light over rain-soaked papers. The seller is a faceless dark SILHOUETTE behind the stall. A thin cold signal-blue reflection glints off one watch face in the shadow — the only other color. Black rain as fine diagonal ink streaks. Noir, mysterious, tragic; deep negative black around the small pool of amber.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

### 6. `assets/art/act1_07_district_gate.png`  ·  `act1_07` "The District Gate"
```
Rendered as extreme high-contrast noir ink in the style of Mike Mignola (Hellboy) and Sin City, staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne: roughly 65-75% of the frame is deep ink black, with vast quiet negative space, heavy spotted blacks, and weighted hand-inked brush linework with hard chiaroscuro. A SINGLE warm amber lantern key light is the hero of the frame — it pools on the focal subject and falls off fast into pure black, and it is the only dominant light; everything else dissolves into ink darkness. Exactly ONE sparse, cold signal-blue glint as the only other color, used as a thin eerie accent, never as fill — warm and cold never split the frame 50/50. Visible brush texture and ink-wash grain; black rain reads as fine diagonal ink streaks. Grim and poetic, never gory. Keep the lower third dark, empty, and detail-light for on-screen text. No people unless the scene says so; any figures are distant faceless dark silhouettes only.

SCENE: a massive sealed gothic city GATE rising the full height of the frame, its towering doors carved with wires and faint name-marks, most of the stone lost in ink black. A single warm amber lantern glow is held low before the gate as the hero light, pooling on the wet ground and a few diagonal black-rain streaks. Set into the center of the doors, a cold signal-blue static lock glows faintly — the single cold accent. A few small huddled refugee and guard SILHOUETTES wait dark and faceless at the gate's base. Vast negative black space; high-stakes, processional, grim.

Vertical portrait 9:16 composition that fills the ENTIRE frame edge to edge and bleeds off all four edges — absolutely no border, no frame, no paper or cream margin, no letterbox bars, no vignette ring. No text, no logo, no UI, no watermark, no letters, no runes, no readable symbols.
```

---

> **Act 2, Act 3, and Finale chapters** (`act2_01`…`finale_02`) also carry the old "painterly realism" `visual_prompt` text but have no PNG yet. When you reach them, build each prompt by dropping its scene into the `prompt_template` SCENE slot — do not paste the raw `chapters.json` `visual_prompt`. Reminder per the engine notes in `docs/asset_prompts.md`: backgrounds get an animated rain pass + lower vignette added in-engine, so keep heavy rain out of the very bottom band and leave the lower third quiet.

> **Stray title files** `assets/art/title_key_art.png` and `assets/art/title_key_art_candidate_gothic.png` are off-style and unused (the live menu uses `title_menu_bg.png`, already on-style). No regeneration prompt needed — just move them to `assets/art/_legacy/`. If a dedicated hero key-art is ever wanted, use the on-spec `KEY-01` block in `docs/asset_prompts.md`.
