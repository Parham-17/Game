# Ashes of the Heartline — Main Menu & Start Flow Spec

Grounded in the actual `Main.gd` screen-router (each screen is a `_show_*()` that calls `_clear_content()` then rebuilds `content_root`, wrapped in `_transition()`), `UI.gd` (`eyebrow` / `display_label` / `body_label`, `_button()` variants, `make_bottom_scrim`), `GameState.gd` (JSON save at `user://…`, `flags`, `seen_intro`), and `AudioDirector.gd` (which has **no buses** — it sets `volume_db` directly on `music`, `ambience`, and per-SFX players).

## 0. Architectural decisions (read first)

- **Stay inside the router.** Add new `_show_*` methods to `Main.gd`; no new scenes, no `.tscn`. Reuse `_screen_margin()`, `_hairline()`, `_button()`, `_add_image_backdrop()`, `_add_lantern_glow()`, `_transition()`, `_fade_in()`. This keeps it solo-dev realistic.
- **No bus layout exists.** Do NOT bind Settings sliders to `AudioBus` volumes — that infra isn't in the project. Instead persist three 0.0–1.0 volumes + a mute in `GameState`, and add `AudioDirector.apply_volumes()` that recomputes the `volume_db` it already uses (`MUSIC_DB`, `AMBIENCE_DB`, `SFX_DB`) by adding `linear_to_db(volume)`. Settings sliders call `GameState.set_volume(...)` -> `AudioDirector.apply_volumes()` live.
- **`text_speed`** is a float multiplier persisted in GameState; `CinematicPlayer` and the beat `_fade_in()` read it so "Fast / Normal / Slow / Instant" actually changes reading pace.
- **Title is the new hub.** The current `_show_title` (Begin the Rain + Reset Fate) is replaced by a proper main menu. The old direct-to-map / direct-to-intro branch logic moves into NEW GAME and CONTINUE.

---

## 1. Screen: Main Menu — `_show_main_menu()`  (replaces `_show_title`)

**Purpose:** the real front door. Diegetic, cinematic, state-aware.

**Background & light** (identical recipe to current title, keeps the locked noir look):
- `_add_image_backdrop(TITLE_BACKDROP, 0.08, 0.0, 0.55, false)` — full-bleed `title_menu_bg.png`, overscanned, bottom scrim.
- `_add_lantern_glow(Vector2(0.13, 0.43), 150.0)` — the single warm amber key light, lower-left.

**Layout** (in a `_screen_margin()` -> bottom-aligned `VBoxContainer`, `separation 18`, `alignment = ALIGNMENT_END` — same as today so the title sits in the lower third over negative space):

```
[eyebrow]      A BRANCHING TRAGEDY
[display 60]   ASHES OF
               THE HEARTLINE          (UI.AMBER, Cinzel, \n preserved)
[body 24]      Noor carries the last living map…   (UI.MUTED)
[spacer 26]
--- diegetic buttons, full-width, in this order ---
[CONTINUE]     (only built when GameState.has_progress())   variant "primary"
[NEW GAME]     variant "primary"
[CHAPTERS]     (only built when GameState.has_started_chapters())
[SETTINGS]
[hairline]     (UI.AMBER @ 0.32 — separates the destructive action)
[RESET FATE]   variant "danger"   (only built when GameState.has_save())
```

**Button wiring:**
- **CONTINUE** -> `_transition(_show_map)`. Shown only if `GameState.has_progress()` (see §6). This resumes with prior `fate`, `unlocked_chapters`, `completed_chapters`, `decisions` already in memory (loaded in `_ready()`); the map renders the player's real world state.
- **NEW GAME** -> `_on_new_game()` (see §2). If a save with progress exists, this routes through a confirm dialog so the player can't nuke a run by reflex.
- **CHAPTERS** -> `_transition(_show_chapter_select)` (§4). Shown only if `GameState.has_started_chapters()` (at least one chapter started or completed beyond the default unlock).
- **SETTINGS** -> `_transition(_show_settings)` (§5).
- **RESET FATE** -> `_show_reset_confirm()` (§3). Shown only if `GameState.has_save()` (there's nothing to reset on a clean install).

**First-launch state:** clean install -> only NEW GAME and SETTINGS show. Menu reads as a calm, deliberate opening, not a cluttered form.

**Transition in:** when arriving from `_ready()`, call `_show_main_menu()` directly (no fade — same as today). From any sub-screen, return via `_transition(_show_main_menu)`.

---

## 2. NEW GAME flow — `_on_new_game()`

This is the core "real game" requirement: **NEW GAME -> opening cinematic -> map/first chapter.**

```gdscript
func _on_new_game() -> void:
    if GameState.has_progress():
        _show_new_game_confirm()   # guard existing run
    else:
        _begin_new_game()

func _begin_new_game() -> void:
    GameState.reset_game()         # wipes fate/unlocks/decisions, keeps STARTING_CHAPTER unlocked
    _transition(_play_intro)       # existing cinematic player

func _show_new_game_confirm() -> void:
    # Reuse the §3 confirm modal pattern, copy:
    #   eyebrow "BEGIN AGAIN"
    #   display "Start a new thread?"
    #   body    "Your current journey through Veyr will be unwritten. This cannot be undone."
    #   [Begin Anew] (danger) -> _begin_new_game()
    #   [Keep My Path]        -> _transition(_show_main_menu)
```

- `_play_intro()` already sets `GameState.flags["seen_intro"] = true`, saves, plays `INTRO_PANELS` via `CinematicPlayer`, and on `finished` does `_transition(_show_map)`. **Leave it as is.** NEW GAME therefore lands on the map with `prologue_01` unlocked and pulsing — the player's first chapter is one tap away, satisfying "then the map/first chapter."
- **Settings should not reset on New Game.** `GameState.reset_game()` must preserve audio/text settings (see §6) — a player's volume preference survives starting over.

---

## 3. RESET (with confirm) — `_show_reset_confirm()`

Replaces the current one-tap `Reset Fate`. Same destructive action, now gated.

**Layout** (ink `ColorRect` bg + `_screen_margin()` -> `VBoxContainer`, bottom-aligned):
```
[eyebrow]    A CLEAN SLATE
[display 40] Reset Fate?            (UI.AMBER)
[hairline]
[body 25]    Every road you chose, every name you spoke, every chapter you opened
             will be returned to the dark. Noor begins again at the first lamp.  (UI.PARCHMENT)
[spacer]
[Erase Everything] (danger) -> GameState.reset_game(); _transition(_show_main_menu)
[Go Back]                   -> _transition(_show_main_menu)
```

- Implemented as a normal router screen (not a popup) for consistency with the existing architecture — no Godot `AcceptDialog`, keeps the theme.
- After reset, the menu rebuilds and CONTINUE / CHAPTERS / RESET vanish automatically (they're gated on the now-empty state), reinforcing that the wipe happened.

---

## 4. Screen: Chapters — `_show_chapter_select()`

A revisitable list of started/completed chapters, distinct from the spatial `MapView` (the map is for *progressing*; this list is for *revisiting* finished beats).

**Background:** ink `ColorRect` (clean, readable list) + faint `_add_lantern_glow(Vector2(0.85, 0.12), 110.0)` top-right for warmth.

**Layout:** `_screen_margin()` -> `ScrollContainer` -> `VBoxContainer` (`separation 14`):
```
[eyebrow]    THE ROADS BEHIND
[display 40] Chapters
[body 21]    Return to a road already walked.   (UI.MUTED)
[hairline]

  for each chapter in StoryDatabase.get_chapters_in_order():
    if GameState.is_chapter_completed(id) OR (is_chapter_unlocked(id) and id != current frontier):
        --- row (VBox, separation 4) ---
        [body 24]  "{number}   {title}"          PARCHMENT if completed else AMBER
        [body 20]  "{act}  ·  {Completed | Available}"   UI.MUTED   (reuse _chapter_status)
        whole row is a left-aligned Button -> _transition(_show_chapter_preview.bind(id))
    # Veiled/locked chapters are NOT listed here (no spoilers); they only exist as "?" nodes on the map.

[hairline]
[Return]  -> _transition(_show_main_menu)
```

- Reuses the existing `_show_chapter_preview(id)` (Enter Chapter / Return to Map) so revisiting flows into the same chapter machinery — zero new chapter code.
- **Decision note:** completed chapters are replayable but their *choice is already recorded* in `GameState.decisions` and `complete_chapter()` early-returns if already completed, so a replay won't double-apply fate. Surface this with a one-line `body_label` "Already chosen — this revisit will not rewrite fate." on the preview when `is_chapter_completed(id)` (small `_show_chapter_preview` tweak).

---

## 5. Screen: Settings — `_show_settings()`

Diegetic settings, bound to the **real** audio path (no buses).

**Background:** ink `ColorRect` + `_add_lantern_glow(Vector2(0.5, 0.10), 120.0)`.

**Layout:** `_screen_margin()` -> `ScrollContainer` -> `VBoxContainer` (`separation 22`):

```
[eyebrow]    THE LANTERN'S KEEP
[display 40] Settings
[hairline]

--- SOUND group ---
[eyebrow]  SOUND
  row: [body 22 "Music"]      + HSlider(0..1, step .05) value = GameState.settings.music_volume
  row: [body 22 "Ambience"]   + HSlider …                       .ambience_volume
  row: [body 22 "Effects"]    + HSlider …                       .sfx_volume
  row: [body 22 "Mute all"]   + CheckButton                     .muted

--- READING group ---
[eyebrow]  READING
  [body 22 "Text speed"]
  4 segmented diegetic buttons (HBox, variant "active" on the selected one — reuse _button "active"):
     [Slow] [Normal] [Fast] [Instant]   -> GameState.set_text_speed(2.0 / 1.0 / 0.5 / 0.0)

--- COMFORT group ---
[eyebrow]  BEFORE YOU GO ON
  [body 21]  "Ashes of the Heartline deals with loss, the harm done to children, and grief.
              It is grim but never graphic. Tend to yourself as you walk."   (UI.MUTED — static content note)

[hairline]
[Restore Defaults] -> GameState.reset_settings(); AudioDirector.apply_volumes(); _transition(_show_settings)
[Return]           -> _transition(_show_main_menu)
```

**Slider binding (live, on `value_changed`):**
```gdscript
music_slider.value_changed.connect(func(v):
    GameState.set_volume("music", v)     # writes settings + saves (debounced) 
    AudioDirector.apply_volumes())       # recomputes music/ambience volume_db now
```
- `AudioDirector.apply_volumes()` reads `GameState.settings` and re-derives the per-player `volume_db` from its existing base constants:
  `music.volume_db   = MUSIC_DB    + linear_to_db(maxf(v, 0.0001))` (and `SILENT_DB` when muted or v≈0). Same for `ambience`. SFX volume is stored on the director and applied in `play_sfx` (`SFX_DB + linear_to_db(sfx_volume)`).
- **Text speed** is consumed by:
  - `CinematicPlayer`: multiply each panel `duration` and caption-fade interval by `text_speed` (Instant = 0 -> auto-advance disabled, manual tap only).
  - `Main._fade_in()` / beat reveals: scale the `0.45` fade by `text_speed` (Instant -> set `modulate.a = 1.0` immediately, skip the tween).
- **Audio audition:** moving the Effects slider plays a quiet `AudioDirector.play_sfx("confirm")` on release so the player hears the level. Music/Ambience are audible live because the theme is already playing on the menu.

---

## 6. New-Game-vs-Continue logic (the gating rules)

All gating reads from `GameState`. Definitions (see `gamestate_additions`):

- **`has_save()`** — a save file exists on disk (something to RESET). False on clean install.
- **`has_progress()`** — the player has *meaningfully advanced*: `flags.get("seen_intro", false)` is true OR `completed_chapters` is non-empty OR there's a non-default unlock/decision. Drives **CONTINUE** and the **NEW GAME confirm guard**.
- **`has_started_chapters()`** — at least one chapter is completed, or unlocked beyond the default `STARTING_CHAPTER`. Drives **CHAPTERS** visibility.

| State | CONTINUE | NEW GAME | CHAPTERS | RESET |
|---|---|---|---|---|
| Clean install | hidden | shown, no confirm | hidden | hidden |
| Saw intro, on prologue_01, nothing completed | shown (resumes map) | shown, **confirm** | hidden (only default unlock) | shown |
| Mid-run (chapters completed) | shown | shown, **confirm** | shown | shown |

- **CONTINUE** never re-plays the intro; it goes straight to `_show_map` with loaded state.
- **NEW GAME** when `has_progress()` is true always confirms first (§2).
- **The map "Title" button** (`Main.gd` line 185-187) should now read **"Menu"** and route to `_show_main_menu`, and the standalone "Begin the Rain"/"Reset Fate" pair is gone.

---

## 7. Transitions & polish

- Every screen change uses the existing `_transition(next)` (fade through ink, 0.16 / 0.24). Menu -> intro, intro -> map, menu -> settings, etc.
- **Music continuity:** `play_music("theme")` runs on the menu (as today). NEW GAME/CONTINUE go to `_show_map` which already calls `stop_music()` — keep that. Settings/Chapters/Reset are menu siblings, so theme keeps playing under them (don't stop it).
- **Back-navigation contract:** every sub-screen has a single bottom diegetic button returning to `_show_main_menu` (Settings/Chapters/Reset) — predictable, one route home.
- **Save timing:** settings persist on a short debounce (slider drags fire often). Provide `GameState.save_settings()` called on slider `drag_ended` / button press, not every `value_changed`, to avoid disk thrash.

---

## 8. Minimal `Main.gd` change list (so it stays small)

1. Rename/replace `_show_title()` -> `_show_main_menu()`; build the gated button stack from §1.
2. Add `_on_new_game()`, `_begin_new_game()`, `_show_new_game_confirm()`, `_show_reset_confirm()`, `_show_chapter_select()`, `_show_settings()`.
3. Add small private helpers reused by Settings: `_settings_slider_row(label, key)` and `_settings_segment(label, value)` — both built from `UI.body_label` + `HSlider`/`Button`, themed by the global theme.
4. `_ready()`: after `GameState.load_game()` add `AudioDirector.apply_volumes()` so saved volumes apply before the theme fades in; then `_show_main_menu()`.
5. In `_show_map`, change the "Title" button label/route to "Menu" -> `_show_main_menu`.
6. In `_show_chapter_preview`, add the "already chosen" note when `is_chapter_completed`.


## GameState additions

## GameState.gd additions

All additive — preserves existing `fate` / `unlocked_chapters` / `completed_chapters` / `decisions` / `flags` and the JSON save schema.

### New persisted state

```gdscript
# Defaults chosen to match AudioDirector's existing base levels (full = unattenuated).
const DEFAULT_SETTINGS := {
    "music_volume": 0.8,      # 0.0..1.0 linear; AudioDirector adds linear_to_db() onto MUSIC_DB
    "ambience_volume": 0.8,   # onto AMBIENCE_DB
    "sfx_volume": 0.9,        # onto SFX_DB
    "muted": false,           # master mute -> all channels to SILENT_DB
    "text_speed": 1.0,        # multiplier: Slow 2.0 / Normal 1.0 / Fast 0.5 / Instant 0.0
}

var settings: Dictionary = DEFAULT_SETTINGS.duplicate(true)
```

### Save/Continue/progress API

```gdscript
# True if a save file physically exists (drives RESET visibility).
func has_save() -> bool                          # return FileAccess.file_exists(SAVE_PATH)

# True if the player has meaningfully advanced (drives CONTINUE + NEW GAME confirm).
# seen_intro OR any completed chapter OR any decision OR unlocks beyond STARTING_CHAPTER.
func has_progress() -> bool

# True if at least one chapter is completed OR unlocked beyond the default
# STARTING_CHAPTER (drives the CHAPTERS list visibility).
func has_started_chapters() -> bool
```

### Settings API

```gdscript
# key in {"music","ambience","sfx"} -> writes settings.<key>_volume, clamps 0..1, schedules save.
func set_volume(channel: String, value: float) -> void

func set_muted(value: bool) -> void              # writes settings.muted, schedules save

func set_text_speed(value: float) -> void        # writes settings.text_speed (>=0), schedules save

func get_text_speed() -> float                    # return float(settings.get("text_speed", 1.0))

func reset_settings() -> void                     # settings = DEFAULT_SETTINGS.duplicate(true); save_settings()

func save_settings() -> void                      # debounced disk write (calls save_game so one file holds everything)
```

### Persistence wiring

- **`save_game()`**: add `"settings": settings` to the serialized `data` dictionary.
- **`load_game()`**: after parsing, merge persisted settings over defaults so missing keys stay valid:
  ```gdscript
  settings = DEFAULT_SETTINGS.duplicate(true)
  var saved: Dictionary = parsed.get("settings", {})
  for k in DEFAULT_SETTINGS.keys():
      if saved.has(k):
          settings[k] = saved[k]
  ```
- **`reset_game()`**: do NOT clear `settings` — preserve the player's audio/text prefs across a New Game. (Keep the existing fate/unlocks/decisions/flags wipe; just leave `settings` untouched, then `save_game()`.)

### Method signature summary

```gdscript
func has_save() -> bool
func has_progress() -> bool
func has_started_chapters() -> bool
func set_volume(channel: String, value: float) -> void
func set_muted(value: bool) -> void
func set_text_speed(value: float) -> void
func get_text_speed() -> float
func reset_settings() -> void
func save_settings() -> void
```

---

## AudioDirector.gd additions (required for Settings to bind — no bus layout exists)

```gdscript
var _sfx_volume := 1.0   # cached linear sfx scalar, set by apply_volumes()

# Reads GameState.settings and recomputes the volume_db this director already uses.
# Called: once in Main._ready() after load_game(), and on every Settings slider change.
func apply_volumes() -> void:
    var s: Dictionary = GameState.settings
    var muted: bool = bool(s.get("muted", false))
    _sfx_volume = float(s.get("sfx_volume", 1.0))
    var mv := float(s.get("music_volume", 1.0))
    var av := float(s.get("ambience_volume", 1.0))
    music.volume_db    = SILENT_DB if (muted or mv <= 0.001) else MUSIC_DB + linear_to_db(mv)
    ambience.volume_db = SILENT_DB if (muted or av <= 0.001) else AMBIENCE_DB + linear_to_db(av)

# helper used by play_music/play_ambience targets and by apply_volumes
func _scaled_db(base_db: float, vol: float, muted: bool) -> float:
    return SILENT_DB if (muted or vol <= 0.001) else base_db + linear_to_db(vol)
```

- `play_sfx()`: change the default level to honor settings —
  `volume_db := SILENT_DB if GameState.settings.get("muted") else SFX_DB + linear_to_db(_sfx_volume)`.
- `_play_channel()` fades to a **settings-aware target** instead of the raw `MUSIC_DB`/`AMBIENCE_DB` — compute the target via `_scaled_db(base, vol, muted)` so a track that starts after the menu still respects the saved volume. `apply_volumes()` covers the already-playing case for live slider drags.

