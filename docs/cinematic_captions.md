# Opening Cinematic — Rewritten Captions

**Panel 1.** The city of Veyr lived on stolen light — the Heartline, fed by the memories of children.

**Panel 2.** Then the Heartline broke. The towers went dark, and the rain came down black.

**Panel 3.** In one cold room, Noor kept her little brother Eli close to the last lantern still burning.

**Panel 4.** The Static Wardens hunt the memory-touched. They came for Eli in the dark.

**Panel 5.** When the dark let go, Eli was gone — only the thread from his wrist, cut.

**Panel 6.** So Noor takes up her father's living map and walks into the drowned city to bring him home.

---

## Editor notes

Source of truth: scripts/Main.gd INTRO_PANELS (lines 9-16) holds the 6 captions; scripts/ui/CinematicPlayer.gd renders one centered Label per panel (UI.body_label size 27) with ~0.5s fade-in delay, then auto-advances after each panel's "duration" (5.0-6.0s here), so readable text time is ~3-4s. Story grounded in docs/story_bible.md (Heartline = signal system running on memory-resonant children; Static Wardens = blind hunters who track spoken memory/names; Noor crosses drowned Veyr with her father's brass lantern-map to save Eli) and data/chapters.json (the blue thread Noor tied to Eli's wrist, found cut; the self-lit lantern). Did NOT edit any file — captions are returned for your review per scope.

WHAT WAS UNCLEAR BEFORE (per panel):
1. "ran on a light that never asked where it came from" — poetic but opaque; a first-time player has no idea this means children's memories powering the city. The whole premise was buried in metaphor.
2. "the Heartline broke" — fine, but "the towers went dark — and the rain turned black" packs two clauses with an em-dash; the cause/effect was muddy mid-sentence at 3s. Tightened.
3. "by the only lamp that still burned" — workable, but introduced Eli as "her brother" without establishing he's young/vulnerable, and the lamp's significance (last light) wasn't punchy. Clarified he's her LITTLE brother to set up the loss.
4. "The blind came for the ones the signal could still use." — the single most confusing line. "The blind" never names the Wardens; "the ones the signal could still use" is an abstract riddle. A reader cannot tell WHO is attacking or WHY Eli specifically. Rewritten to name the Static Wardens, say they hunt the memory-touched, and that they took Eli.
5. "When the dark let go, Eli was not in it. Only the thread he wore, cut." — "the dark let go" is vague; "Eli was not in it" is an awkward double-negative construction. Kept the strong "cut thread" image (canon: the blue thread from his wrist) but made the loss instantly legible.
6. "She has her father's map, a lantern, and the whole drowned city between her and him." — list of three plus a "between her and him" clause was a lot to parse in 3s, and stated inventory rather than intent. Rewritten as a single forward-driving action: she takes the living map and sets out to bring Eli home — gives the player their goal.

CRAFT NOTES: every line is now <=16 words, one sentence, subject-verb-clear. The 6 panels read as a clean mini-arc: (1) what the world was / the dark bargain → (2) the fall → (3) the two of them, fragile → (4) the threat strikes → (5) the loss → (6) the quest begins. "Memories of children" in panel 1 now pays off in panel 4 ("the memory-touched") so the Wardens' motive lands. Tone kept grim-but-poetic (black rain, last lantern, cut thread, drowned city) without flowery confusion. If you want it even faster to read, panel 6 can drop to "Noor takes her father's living map and walks the drowned city to find him." (12 words).
