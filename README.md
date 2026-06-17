# Ashes of the Heartline

A dark cinematic branching narrative puzzle game for iPhone.

## Current Build

This repository contains the first Godot vertical slice scaffold:

- Godot 4 project setup in `project.godot`
- Main scene in `scenes/Main.tscn`
- Data-driven chapter/map flow in `data/chapters.json`
- Persistent fate tracking in `scripts/GameState.gd`
- Story database loader in `scripts/StoryDatabase.gd`
- Clickable living map prototype in `scripts/MapView.gd`
- Title, map, chapter, and choice-log UI in `scripts/Main.gd`

The current version has a data-driven story flow, generated title/prologue art, and the first two puzzle types.

## Current Art

- `assets/art/prologue_01_background.png` is the first generated background asset.
- It is used on the Prologue 1 chapter screen.
- `assets/art/prologue_02_background.png` is used on the Prologue 2 chapter screen.
- `assets/art/act1_01_bridge_of_names.png` is used on the first Mercy route chapter.
- `assets/art/act1_02_house_without_doors.png` is used on the first Survival route chapter.
- `assets/art/act1_05_funeral_market.png` is used on the first Truth route chapter.
- `assets/art/title_key_art.png` is the approved gothic title key art.
- `scripts/RainOverlay.gd` adds lightweight animated rain and signal lines over cinematic scenes.
- Source prompts are documented in `docs/asset_prompts.md`.
- Current UI standards are documented in `docs/ui_direction.md`.

## How To Open

1. Install Godot 4.x from `https://godotengine.org/download`.
2. Open Godot.
3. Choose `Import`.
4. Select this folder and open `project.godot`.
5. Run the project.

For iPhone export later, we will need macOS, Xcode, Godot iOS export templates, an Apple Developer account for App Store distribution, and real device testing.

## Game Pillars

1. Dark cinematic tragedy.
2. Simple controls, thoughtful missions.
3. A branching map that changes fate.
4. Choices with emotional and mechanical consequences.
5. AI-generated 2D art used as premium cinematic assets.
