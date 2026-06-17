# Story Audit — *Ashes of the Heartline* (Vertical Slice + Arc)

Scope confirmed from `data/chapters.json`: the slice is **`prologue_01` "The Lantern Wakes"**, **`prologue_02` "Eli's Last Message"**, and **`act1_01` "The Bridge of Names"** (the mercy-primary node `prologue_02` unlocks via `take_refugee_bridge`). Everything below cites chapter/scene/choice ids from the actual data and bible.

---

## PART A — Plot holes, logic gaps, pacing problems (each with a fix)

### A1. The slice's three choice-paths don't converge — picking non-mercy in P2 skips the polished chapter entirely
**Problem.** `prologue_02` choices unlock divergent nodes: `take_refugee_bridge → act1_01`, `take_silent_house → act1_02`, `take_funeral_market → act1_05`. The slice's *fully polished* chapter is `act1_01`. A player who picks Survival or Truth in P2 never sees it; they land in `act1_02`/`act1_05` (lower-polish per `production_plan.md`). The very first real branch can route the player away from the best content.
**Fix (data-only).** For the slice, make all three P2 choices unlock `act1_01` while still writing their distinct fate/flags, OR gate the alternates behind a `slice_locked: true` flag and show them as "Veiled" on the map. Recommended: keep `act1_01` as the shared next node for the slice and let the *flags* (which route Noor "intended") change the opening beat of `act1_01` — same chapter, three different first lines. This is the cheapest way to make the branch feel real without tripling polished content.

### A2. `prologue_01` puzzle solution contradicts its own prompt (an unsolvable-by-logic puzzle)
**Problem.** The `prologue_01` puzzle prompt says: *"Place the three memories in the order Eli hid them before the night he vanished."* The `correct_order` is `["glass_bird","blue_thread","tin_star"]`. Nothing in the item `description`s encodes a hideable order — `glass_bird` is "the toy Eli broke," `blue_thread` is the bond between siblings, `tin_star` is the *father's* badge (not Eli's at all). There is no diegetic clue chain, so the "correct" order is arbitrary; the player brute-forces it. With `failure` resetting the whole selection (`Main.gd:368`), arbitrary + punishing = frustrating opener.
**Fix.** Re-anchor the order to an in-fiction logic the beats actually teach. Rewrite the prompt to *"Wake the lantern the way Father taught you to read a map: start, thread, destination."* Then order = **tin_star (the badge = how to begin), blue_thread (the line you follow), glass_bird (where Eli is, fragile, at the end)**. Update `correct_order` and the item descriptions so the solution is *derivable* from the fiction, not memorized. (See Tone notes T2 for the rewritten lines.)

### A3. P2 fiction says "the tower is speaking through Eli," but the slice never plants that Eli is *inside* the system
**Problem.** `prologue_02` success text: *"Eli is not calling from the tower. The tower is speaking through him."* This is the core tragedy reveal (bible "Core Tragedy" / `act2_05` "installed"). Dropped here in P2, it lands as noise — the player has had ~13 minutes and doesn't yet know Eli is a *living anchor*, so the line means nothing. It also pre-spoils the Act 2 gut-punch.
**Fix.** Demote the P2 success line to ambiguity: *"The static folds into words — but the voice keeps choosing them a half-second early, like something is reading Eli's mouth from the inside."* Plant unease, not the answer. Reserve the explicit "the tower speaks through him" for `act1_03`/`act1_06`/`act2_05` where the bible already escalates it.

### A4. The Static Wardens' rule is stated in `act1_02`/bible but never *taught* before the player can break it
**Problem.** Bible + `act1_02` flag `knows_warden_memory_rule` establish that Wardens track *spoken memory, names, emotional echoes* — not sound. But in the slice, P2 (`prologue_02`) already has Wardens climbing ("The Wardens hear memory," beat 2) before the rule is anywhere demonstrated. The player can't reason about the threat because the threat's one rule is unestablished.
**Fix.** Use P2's audio-symbol puzzle to *teach the rule by consequence*: each wrong glyph-bind in `Decode Eli's Message` should narrate the Warden climbing *because Noor's decoding spoke a memory aloud* (the existing `failure` text "Something below starts climbing faster" already gestures at this — make it explicit that *naming* is what draws them). Then the rule is learned through the failure state, before Act 1 asks Noor to weaponize it.

### A5. `act1_01` "Bridge of Names" puzzle logic and the moral choices are decoupled
**Problem.** The `Bridge Remembers` puzzle has a fixed `correct_order` `["family_three","wounded_guard","forgotten_woman"]` (the family steadies the bridge first, etc.). But the *choices* (`carry_the_old_woman`, `question_the_guard`, `cross_first`) are separate and don't reference the order the player just solved. So the player solves a logic puzzle about who crosses safely, then makes a moral choice as if the puzzle never happened. The mechanic and the drama are two unrelated screens.
**Fix.** Make the puzzle *produce* the choice. The order you place people in should determine who is still on the bridge when it starts to fail — i.e., the last person in the sequence is the one Noor must personally decide about. Tie the solved order to which consequence choices are even *offered*. (Mechanics doc DOC 2 specifies the diegetic version of this.)

### A6. `prologue_01` `comfort_mother` sets `mother_knows_truth:false`, but P2 then hides Mother with no payoff in the slice
**Problem.** P1 choice `comfort_mother` writes `flags.mother_knows_truth=false`; P2 beat 2 and glyph `mother_door` ("Mother is hidden") foreground Mother. But within the slice (ending at `act1_01`) the mother thread never resolves or pays off — it's a Chekhov's gun left loaded with no Act 1 trigger. New players feel a dropped thread.
**Fix (slice scope).** Either (a) pay a *small* beat in `act1_01`: a line where the bridge "remembers" a name Noor didn't speak — Mother's — confirming she made it out, with the tone shaded by `mother_knows_truth`; or (b) explicitly defer with a single closing line in `act1_01` ("She tells herself Mother is behind her, in the dark, safe. She has to.") so the absence reads as deliberate dread, not a forgotten subplot.

### A7. Fate weighting makes "Survival" the path of least resistance in the slice
**Problem.** Counting fate deltas across the slice: P1 each choice = +1; P2 each = +1; `act1_01` mercy choice `carry_the_old_woman` = **+2 mercy**, `question_the_guard` = **+1 truth** (note: only +1, the lone truth-light reward in the chapter), `cross_first` = **+2 survival**. Truth is under-rewarded relative to its higher *cost* (bible: "emotional damage and fewer simple choices"). A player optimizing will drift Survival; a player chasing the secret "Fourth Path" (bible — *requires balanced fate*) gets no signal that balance is even possible this early.
**Fix.** Normalize `act1_01`: bump `question_the_guard` to `truth:2` to match the other +2 stakes, OR make the slice's fate spread deliberately even (all +1) so the slice doesn't pre-bias the long arc before the player understands the tracks. Document the intended fate economy so later chapters stay consistent.

### A8. Engine bug: a chapter's effects can never re-apply, and puzzle-solved state isn't saved
**Problem.** `GameState.complete_chapter()` (`scripts/GameState.gd:45`) early-returns if `completed_chapters.has(chapter_id)`. Combined with `Main.gd` holding puzzle progress only in transient vars (`active_puzzle_solved`, etc.), a player who returns to the map mid-chapter loses puzzle progress, and a completed chapter can never re-fire its effects. For a "choices feel irreversible" game this is *mostly* desirable — but it silently means **replays/branch-exploration are impossible without `Reset Fate`**, which contradicts the bible's multi-ending design.
**Fix.** Keep completion idempotent (good for irreversibility) but separate it from *interaction* state: persist per-chapter interaction outcomes to `GameState.flags` as they resolve (the Mechanics doc routes win/fail through flags precisely so this is durable), and add an explicit "replay from node" affordance later. Flag this for the Integration/QA agent.

### A9. Engine bug: the `match_pairs` puzzle has no real wrong-answer logic
**Problem.** `Main.gd:_check_match_pair` (line 460) accepts a pair when `active_match_left_id == active_match_right_id`. Because left and right buttons both carry the *same* `pair.id`, the only way to fail is to select two buttons whose ids differ — but the UI mirrors the same ids on both columns. The `prologue_02` decode and `act1_05` deduction therefore can't really be gotten *wrong* by reasoning; failure is near-impossible. The puzzles read as logic but are matching-by-id.
**Fix.** Either (a) introduce decoy/foil entries so wrong bindings are possible, or (b) supersede with the interaction framework (DOC 2), where binding correctness is checked against an explicit `solution` map, not id-equality. Note for Integration/QA.

---

## PART B — Bigger improvement opportunities (PROPOSALS — require user approval)

> These exceed bug-fixing; they're structural/stakes/character bets. All are reversible and scoped.

### PROPOSAL P1 — Make the brass lantern a *cost meter*, not just a prop
The bible gives the lantern as Noor's signature and Eli's voice channel; `act1_02` already floats "smother the lantern → Eli's voice fades" (`eli_signal_weakened`). **Propose** formalizing this across the game: the lantern's amber light is the only thing keeping Eli's voice intelligible, but light is exactly what Wardens and towers read. Every chapter becomes a tension between *keeping the light* (Eli stays with you, danger rises) and *dimming it* (safety, but Eli's voice — and eventually his memory of Noor — erodes, feeding the `eli_signal_weakened`/Mara forgetting motif). This gives the slice's three chapters a single escalating through-line and makes the visual style guide's "one warm key light" *mechanically* sacred. Slice cost: one shared `lantern_charge`/`eli_clarity` flag readable by interactions.

### PROPOSAL P2 — Re-frame the opening so the tragedy question is seeded in minute one
Currently P1 opens on power loss + lantern. **Propose** opening on a *false* domestic calm that the rain interrupts — Noor mid-courier-routine, Eli's absence already a wound (his empty place at the table, the blue thread still tied to a chair). The player should feel Eli is *gone*, not "kidnapped offscreen," before the lantern wakes. This makes "save Eli" personal in 30 seconds and sets up the bible's cruelest reveal (he's *alive and suffering*) to land harder. Pure writing + one prop in the existing `prologue_01_background`.

### PROPOSAL P3 — Give Wardens a "name-debt" economy that pays into the finale
Bible: Wardens track names/memory; finale `finale_01` uses memories as locks. **Propose** that every name Noor *speaks aloud* to solve a puzzle (e.g., `act1_01` Bridge of Names literally runs on spoken names) is recorded as a "spoken name" set in flags. In the finale's memory-lock, names Noor spoke earlier are the ones the tower can use *against* her, and names she protected (`protected_eli_name`, the P2 `mother_door` discretion) become keys. This turns the slice's puzzles into long-range setups and gives the bible's "emotional echoes" rule teeth. Slice cost: append to a `spoken_names` array flag — no new systems.

### PROPOSAL P4 — Introduce Mara's "rewind erases a memory" mechanic as a slice teaser
Mara (`act2_04`) is the game's thesis character (cost of repairing tragedy) but doesn't appear until Act 2. **Propose** a 20-second non-interactive cameo or a single memory-object on the `act1_01` bridge that *rewinds* when touched, costing one line of Noor's narration permanently (the line is replaced by "[a memory you used to have]"). This plants the game's central moral mechanic — *fixing the past costs the past* — inside the slice, so the finale's stakes aren't a surprise. Optional; flag-gated.

### PROPOSAL P5 — Name the slice's emotional spine: "the straight road"
P1 beat 2 has Eli warn *"do not follow the straight road."* **Propose** elevating this to the slice's motif and the player's first real theme: the straight road = Survival (fast, isolating, the bridge `cross_first`); the crooked roads = Mercy/Truth (slow, costly, human). Echo the phrase at each of the three slice chapters so by `act1_01` the player understands the whole fate system through one repeated line of a missing child's voice. Writing-only.

---

## PART C — Dialogue & tone notes ("grim but poetic": suggestion over exposition, no gore)

**General rule (from the style bible's "grim but poetic, never gory"):** state the *image*, withhold the *explanation*. Let the player's dread do the work. Never name a feeling the scene already creates. Cut any line that explains a mechanic ("The Wardens follow spoken memories") — dramatize it instead.

### T1 — `prologue_01` beat 1 ("The power dies before the screaming stops.")
The headline is strong; the body over-explains ("burning without oil" tells us it's magic). Trim to suggestion:
> Body: *"The East Gutter goes dark one window at a time, like the city is closing its eyes. On the table, Father's lantern is already lit. No one lit it."*
"No one lit it" is grimmer and more poetic than "burning without oil."

### T2 — `prologue_01` puzzle prompt (fixes A2's logic *and* tone)
> Prompt: *"Wake it the way Father taught you to read any road — where you begin, the line you follow, where it ends."*
> Items reframed: **tin_star** = *"His badge. 'Always know where you start,' he said."* / **blue_thread** = *"The thread you tied to Eli's wrist so the dark couldn't take him quietly."* / **glass_bird** = *"The toy he broke the night he stopped being afraid of thunder. The last thing of his you still have."*
Now the order is *felt*, not memorized, and every item is a small grief.

### T3 — `prologue_02` success line (fixes A3's spoiler)
Replace *"The tower is speaking through him"* with:
> *"The static folds into words. They're Eli's words — but they arrive a breath before his voice does, as if something else already knows what he'll say."*
Dread by timing, not exposition.

### T4 — `act1_01` beat 1 ("The bridge asks for names, not money.")
Good headline. The body's *"The forgotten fall through the stones into the flood below"* edges toward on-the-nose. Keep it gentler and crueler:
> *"Speak a name someone still keeps, and the stone holds you. Speak nothing, and the stone forgets it was ever asked to."*
Implies the fall without showing the drowning — no gore, more dread.

### T5 — Warden description, anywhere they appear
Per the style bible (Warden = "read as a shape and a mask-glint, never fully detailed"), match the prose to the art: never describe a Warden's body or violence. Use *absence* — "the railing stops ringing," "the rain bends around something you can't look at directly." Suggestion over sight.

### T6 — Choice labels: keep them verbs of *character*, not outcomes
Current labels are mostly good (`Lie to Mother`, `Carry the Forgotten Woman`). Watch ones that leak the result: `silence_the_lantern`'s description "Eli's voice cuts out" pre-announces the cost. Prefer the choice be a *gesture* and let the consequence reveal itself: label *"Pinch out the flame"*, description *"It will be quiet. It will be dark."* — let the player discover what the dark took.

### T7 — Overall: trim every line that contains a system word
Sweep the slice for "fate," "route," "puzzle," "memory resonance," "living anchor," "signal system" in player-facing text (the `production_plan.md` "Slice Quality Bar" explicitly forbids exposing internal design labels). The fiction already has poetic substitutes — *the straight road, the Little Saint, installed, the bridge keeps count*. Use those.

---

## Summary of must-fix-for-slice (vs. nice-to-have)
- **Must fix (data/code):** A1 (branch routes away from polished content), A2 (unsolvable-by-logic opener puzzle), A5 (puzzle/choice decoupled), A8–A9 (engine: idempotency + match_pairs has no failure state).
- **Should fix (writing):** A3, A4, A6, T1–T7.
- **Tune:** A7 (fate economy).
- **Propose to user:** P1–P5.
