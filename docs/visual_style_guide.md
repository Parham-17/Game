# Visual Style Guide — *Ashes of the Heartline*

> The single source of truth for how every asset in this game must look. If an image
> doesn't obey this guide, it doesn't ship. Written to be specific enough that a person
> *or* a text-to-image model can follow it and get consistent results.

## 0. Locked rendering decision (Gate 1 — APPROVED 2026-06-17)

**Spine of the entire game = ultra-dark high-contrast noir ink ("Mode C").** Heavy black
(~65–75% of frame), one warm amber key light as the hero, sparse cold signal-blue as the
only other color, vast negative space. Used for **both backgrounds and comic panels**.

**Accent = ink-wash / sumi-e watercolor ("Mode D").** Reserved for *deliberate* painted
beats — memories, tender Eli moments — where softness and detail serve the story. Never the
default.

Rejected: the lush "Arcane-painterly" render (reads as generic AI concept art) and pure B&W
woodcut as a base. Canonical reference samples live in `assets/art/_style/` — `cmp_bg_C.png`
(background target) and `cmp_panel_C.png` (panel target).

### Production prompt formulas

**BACKGROUND / scene (Mode C — default):**
> `[scene description]. Rendered as extreme high-contrast noir ink: roughly 65–75% of the`
> `frame deep black, vast negative space, a single warm amber light source as the hero`
> `revealing only the key subject, everything else dissolving into ink darkness, one sparse`
> `cold signal-blue glint as the only other color; confident hand-inked detail; grim and`
> `poetic; lower third kept dark and quiet for on-screen text. Vertical full-bleed 9:16`
> `composition filling the entire frame edge to edge, no border, no paper margin. No text,`
> `no logo, no UI, no watermark.`

**COMIC PANEL (Mode C — stark, dread beats):** same as above; a thin inked panel border is
allowed; favor silhouette + backlight drama.

**INK-WASH ACCENT (Mode D — special beats only):**
> `[scene description]. Rendered as monochrome-leaning ink-wash / sumi-e watercolor: diluted`
> `ink washes, visible paper texture and water-bleed edges, expressive loose brush strokes,`
> `spotted blacks, restrained warm amber and sparse cold signal-blue tint, hand-painted`
> `graphic-novel feel, atmospheric. Vertical 9:16. No text, no logo, no UI, no watermark.`

**Production note:** the image models are loose on aspect ratio — request 9:16 and crop to
true portrait if needed; backgrounds must be full-bleed (no border/paper margin).

---

## 1. North star (read this first)

Noir **ink-wash** graphic-novel art: heavy spotted blacks and brush-ink line, in the
lineage of **Mike Mignola (*Hellboy*)** and ***Sin City***, staged with the cinematic
drama and painterly light of **Arcane**, carrying the tragic gothic grandeur of
**Bloodborne**. Every frame is mostly **black**, cut by a **single warm amber lantern
light** and the occasional cold **signal-blue** glow. The feeling is **grim but
poetic** — dread and grief through suggestion, shadow, and silence. Never gore, never
shock for its own sake.

The failure we are escaping: generic "dark digital painting" — soft, muddy, low-contrast,
over-rendered, no real blacks, no graphic shapes. If it looks like a default fantasy
concept-art render, it is wrong.

## 2. Ink technique (the look)

- **Spotted blacks first.** Compose in big shapes of solid black before any detail.
  Roughly **50–65% of every frame is pure or near-pure black**. Detail lives only where
  light touches.
- **Brush line, not airbrush.** Lines have weight variation — thick on shadow side, thin
  or broken on lit edges. Confident, slightly rough strokes. No smooth vector-clean edges.
- **Ink-wash for midtones.** Gradients are diluted-ink washes (think sumi-e / watercolor
  grayscale), not airbrushed blends. Visible paper/wash texture is good.
- **Texture & grain.** Subtle paper tooth, dry-brush scratch, and ink-pool edges. A faint
  print/halftone or stipple in mid-greys is welcome. Avoid clean digital smoothness.
- **Negative space is a tool.** Let blacks swallow non-essential areas. Empty, quiet
  regions create dread and give the eye rest.

## 3. Lighting model

- **One warm key.** The brass lantern (or an equivalent in-world source) is the dominant
  warm light — amber, pooled, falling off fast into black. It defines the focal point of
  almost every frame.
- **Cold accent.** Signal-blue light is the *only* cold source — static, glyphs, the
  Heartline veins, the Wardens' mask cracks. Used **sparingly** (accent, not fill) so it
  reads as eerie and unnatural against the warm.
- **Chiaroscuro.** Hard light-to-dark transitions. Forms emerge from black; we rarely see
  a fully lit object. Rim-light edges in amber or blue; bury the rest.
- **Black rain** reads as **fine diagonal ink streaks**, not dots — sparse, directional,
  catching the amber where it crosses light.

## 4. Palette (strict)

| Name | Hex | Use | Budget |
|---|---|---|---|
| Ink | `#070608` | Shadow fields, line, the dominant value | ~55–65% |
| Coal | `#15171C` | Near-black structure, subtle separation in shadow | ~10% |
| Amber | `#E8BC6A` | Lantern key light, focal warmth | ~8–12% |
| Ember | `#C8741E` | Deeper warm, firelight cores, accents | ~3% |
| Parchment | `#D8CDBB` | Bone/paper neutrals, faces in light, the map | ~5–8% |
| Signal blue | `#3E6E9E` | Static, glyphs, Heartline veins, Warden cracks (accent only) | ~3–5% |
| Blood | `#7A2A24` | Extremely rare — only true tragedy beats | <1% |

Rule of thumb: **warm and cold never split the frame 50/50.** Amber dominates the focal
area; blue is a thin, cold intrusion. Everything else is black.

## 5. Composition & staging (portrait mobile)

- **Vertical 9:16 always.** Compose for a tall phone screen.
- **Silhouette-first.** The main shape must read instantly as a black silhouette at
  thumbnail size before any detail is added.
- **Focal light low-center to lower-third.** Keep the key subject and its amber light in
  the middle-to-lower band — the **bottom ~30% is a text/UI safe zone** and will sit under
  a gradient scrim, so don't put critical detail there.
- **Depth in 3 bands** for parallax: clear **foreground** (often a dark framing element —
  an arch, a railing, a figure's shoulder), **midground** (the subject + key light),
  **background** (towers, fog, rain). Keep the bands separable.
- **Letterbox-friendly.** Leave a little air top and bottom; key action survives a 16:9
  or 2.39:1 crop for cinematics.
- **One idea per frame.** One light, one subject, one feeling.

## 6. Character design language

All characters read in **ink silhouette** first.

- **Noor** (protagonist) — young courier, **hooded worn coat**, practical boots, small
  satchel, always the **brass lantern** as her signature shape and light source. Silhouette
  = hood + lantern arm. Guarded, weary, determined. Usually seen from behind or 3/4, lit
  warm against black. Face mostly in shadow; parchment highlight when revealed.
- **Eli** (brother) — fragile boy, rendered almost entirely in **cold signal-blue**,
  suspended/haloed in light as a living anchor. Soft, sad, exhausted. He is the one place
  blue becomes tender instead of menacing. Floating rain, faint cable-light around limbs.
- **Static Warden** (enemy) — tall, thin, **black silhouette** in a torn raincoat wrapped
  in broken wires; **cracked porcelain mask** with cold-blue light leaking from the cracks.
  Elegant, wrong, still. Read as a shape and a mask-glint, never fully detailed. Dread by
  restraint.

## 7. Environment motifs

Drowned gothic Veyr: flooded cobbled streets and canals, **cathedral-like signal towers**
on the skyline, broken **saint statues**, glowing **name-plaques** on wet stone, **brass
relays** and rotating dials, snapped **signal wires**, candles in bowls, hanging memory
charms. Always wet, always raining, always one warm light somewhere in the dark.

## 8. AVOID (project-specific anti-slop list)

- Soft, even, "digital painting" rendering with no true blacks.
- Low-contrast grey murk; everything dim instead of *contrasty*.
- Bright or saturated fantasy color; teal-and-orange blockbuster grading.
- Clean sci-fi surfaces, neon, holograms, glossy tech.
- Cute/chibi proportions; anime gloss; photorealism.
- Busy frames with no dominant black shape or focal light.
- Visible gore, wounds, or shock imagery — tragedy is implied, not splattered.
- Any readable text, logos, watermarks, or UI baked into the art.

## 9. Motion-comic panel guidance

Stills are framed so the engine can move them:

- **Deliver depth.** Frame with a clear foreground/midground/background so we can split 2–3
  parallax layers (or generate layers separately). Avoid everything on one flat plane.
- **Leave pan/zoom room.** Slightly wider than the final framing, with the focal point
  off-center, so a slow Ken Burns push/pan reveals or settles on it.
- **Consistent light direction** across a panel sequence so crossfades don't flicker.
- **Hold one emotion per panel.** Sequences read like a graphic novel: establishing →
  detail → reaction. The motion is slow and heavy, never frantic.
- **Bottom safe zone** for caption/dialogue text; keep that band darker and detail-light.

## 10. The reusable style preamble (paste into every generation prompt)

```
Noir ink-wash graphic-novel illustration in the style of Mike Mignola (Hellboy) and Sin City,
staged with the cinematic drama of Arcane and the tragic gothic mood of Bloodborne. Heavy
spotted blacks and weighted brush-ink linework; high-contrast chiaroscuro; a single warm amber
lantern key light against near-black ink shadow; restrained cold signal-blue glow as accent
only; limited palette of ink black, amber, bone/parchment, and sparse cold blue; visible hand-
inked brush texture and dramatic negative space; black rain as fine diagonal ink streaks; grim,
poetic, tragic, atmospheric, never gory. Vertical portrait composition for a mobile game.
No text, no logo, no UI, no watermark.
```
