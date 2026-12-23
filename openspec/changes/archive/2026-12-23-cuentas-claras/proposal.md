## Why

The second look at what a player sees between runs (sixteen runs played, 2026-12-22) read every line the way a player does, one run after another. Some of them were wrong, or said too little:

- **Advice that fails.** "Set off with two pieces of driftwood in your bag" said *jaba*, which in this game is the tied bundle, and wood tied in a bundle does not mend a raft.
- **Claims the run cannot back.** "The carrying was done by others", said of whoever pointed most, with nothing looking at who carried. A joke told a player who had eaten well that there was nothing to eat.
- **A libreta that does not say who.** "Can't swim. And she drinks for two", read after the run, or in the next one, about one of six people.
- **Lines that decide who the player is.** "Llegó parado", "el bicho lo mató": the Spanish took every player for a man.
- **The bottle told five times in nine runs in the same words**, three of them in a row.

## What Changes

- The driftwood tip says the pieces go loose, not tied up; two more tips call the bag what the bag's screen calls it.
- Every line the libreta writes about somebody carries their name, or introduces them ("a nurse on the reef").
- The nickname for pointing jokes about the finger and leaves everybody else's work out of it.
- The jokes on a death or a landing, the tips, the sea's level names and the medal's hint are the same whoever plays.
- The bottle is written down in three ways, the one read longest ago last.

## Impact

- Specs: `libreta`, `crossing`, `endings-progression` (one requirement each).
- Text: `death_tips.tres`, `death_one_liners.tres`, `survivor_one_liners.tres`, `libreta_lines.tres`, six `*_libreta.tres`, `nombretes.tres`, `experiencia_tuning.tres`, `medalla_caridad.tres`, `bottle_tuning.tres`. Ids stay as they are, so what a profile has read is still read.
- Code: `BottleTuning.found_ways`, `BotellaKeeper._note_found`. Nothing in the simulation changes and nothing new is sent.
