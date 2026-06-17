# Production Plan

## Engine

Godot 4.x, 2D, GDScript.

Reasoning:

- Free and open source.
- Good fit for data-driven 2D narrative games.
- Easier than Unity for this scope.
- iOS export path exists through Xcode.
- Avoids 3D modeling requirements.

## Visual Method

Use AI-generated 2D cinematic assets, then animate with:

- Parallax layers.
- Rain overlays.
- Fog particles.
- Light flicker.
- Character portrait fades.
- Camera shake for signal events.
- Simple UI motion.

This gives a cinematic feel without building a full 3D pipeline.

## Current Production Strategy

Do not build the whole game breadth-first.

The current story graph is a design reference, not an implementation target. The next phase is a final-quality vertical slice so the story, visuals, UI, pacing, and puzzle feel can be judged early. If the tone or story needs to change, we should find that out before producing more chapters.

## Vertical Slice Milestone

Goal: a 15-20 minute slice that looks and feels close to the final game.

Included:

- Title screen.
- Living map.
- Prologue 1 and Prologue 2.
- One fully polished first route: Act 1.1, The Bridge of Names.
- Visible but lower-polish proof of alternate route choices.
- Final-quality UI direction for title, map, chapter preview, chapter text, choices, and puzzle surfaces.
- First-pass cinematic motion: rain, fog, light flicker, and scene transitions.
- First-pass sound hooks: rain, lantern hum, pulse/glyph feedback, choice confirmation.
- Fate tracking.
- Save/load.
- Approved generated art direction for the title and first chapters.

Not included yet:

- Final iOS export.
- Full Act 1.
- Full sound design.
- App Store setup.
- Complete 3-4 hour content set.

## Build Order

1. Lock final-quality slice scope.
2. Polish title screen with approved key art.
3. Polish map reveal and chapter preview.
4. Polish Prologue 1: art, writing pass, sequence puzzle feel, transition into P2.
5. Polish Prologue 2: art, writing pass, match-pairs puzzle feel, route choice moment.
6. Polish Act 1.1: art, writing pass, bridge-order puzzle, consequence choice.
7. Add first-pass sound hooks and haptics markers.
8. QA the slice on iPhone aspect ratio.
9. Review with the user for story, vibe, visuals, and pacing changes.
10. Only then expand Act 1.

## Chapter Runtime Target

Each chapter should take 4-8 minutes.

The game should not make chapters artificially long. Depth comes from:

- More chapters.
- Route-exclusive chapters.
- Optional memory chapters.
- Different final mission states.
- Replayable endings.

## Current Technical Status

The first scaffold is data-driven. Each chapter in `data/chapters.json` contains:

- Map position.
- Act/title/location.
- Mission objective.
- Gameplay mechanic.
- Visual prompt.
- Narrative beats.
- Choices and effects.

This lets us expand the story without rewriting the scene flow.

## First Vertical Slice Upgrade

Implemented after the first editor run:

- Prologue 1 generated background imported into `assets/art/prologue_01_background.png`.
- Prologue 2 generated background imported into `assets/art/prologue_02_background.png`.
- Act 1.1 generated background imported into `assets/art/act1_01_bridge_of_names.png`.
- Act 1.2 generated background imported into `assets/art/act1_02_house_without_doors.png`.
- Act 1.5 generated background imported into `assets/art/act1_05_funeral_market.png`.
- Chapter screens can display cinematic background art.
- Title screen uses the approved gothic key art at `assets/art/title_key_art.png`.
- Cinematic scenes now support a lightweight animated rain/static overlay.
- Prologue 1 now includes a sequence puzzle before the fate choice appears.
- Prologue 2 now includes a match-pairs pulse/glyph puzzle before route selection.
- Act 1.1 now includes a crossing-order sequence puzzle before its consequence choices.
- Act 1.2 now includes a stealth-order sequence puzzle before its consequence choices.
- Act 1.5 now includes a deduction match-pairs puzzle before its consequence choices.
- Puzzle data lives in `data/chapters.json`, so later chapters can reuse the same puzzle renderer with different items.
- The map now reveals only known and near-future nodes instead of exposing the full story graph immediately.
- Map nodes now open a chapter preview card before entering the chapter.

## Slice Quality Bar

Before adding more chapters, the slice must demonstrate:

- The title screen feels like the final game identity, not a placeholder.
- The map feels mysterious and intentional, not like a level select debug view.
- Chapter text is paced cinematically and does not expose internal design labels.
- Puzzles require thought but are understandable without tutorial text walls.
- Choices feel emotional and irreversible.
- The approved gothic tragedy vibe is consistent across every screen.
- The user can reasonably judge whether the story, tone, and visual direction should continue.
