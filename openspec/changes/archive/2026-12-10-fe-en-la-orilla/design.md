# Design: fe-en-la-orilla

## Decisions

- **D1 One small rule class.** `FalseShore` (`game/scripts/crossing/false_shore.gd`), one per `Crossing` (`crossing.fe`), with `FeTuning` (`game/scripts/crossing/fe_tuning.gd`, `game/resources/fe_tuning.tres`). It answers: is this the last crossing (`is_final`: asked once of the session's island keeper by method name, the way `Crossing.launch` finds it; a session with no keeper has none), the window (`window`, from the plan's length), the side (`side`, from the plan's length rounded to a tenth of a second, which every peer has from the plan), who sees the false lights (`believes`), whether the vessel follows them (`off_course`) and what that does to the clock (`pace`).
- **D2 The cost is the clock.** `Crossing.advance` already multiplies its step by the sail's pace; it now also multiplies by `fe.pace(self)`, and a client's own extrapolation does the same, so the hazards and the strip stay smooth between the host's one-second resyncs. Only a vessel with integrity counts (swimmers and boards keep to the line). The loss is bounded by the window: at most the window's length times (1 / pace − 1).
- **D3 Nothing is sent.** No field in the plan, the play state or the snapshot. Whether a rider sees the false lights is read on that rider's own peer from their synced Ánimo and `hallucinating`. The flicker reads the view's own clock, so peers need not agree on it.
- **D4 The view.** `FalseShoreView` (`game/scenes/crossing/false_shore_view.gd`), a drawing node the crossing adds in `setup`, in the `art_view` group like the hazards: the shore line and steady lights at lane 0, the flickering ones at the false lane, both slid by the vessel's lateral position like every lane and kept inside the sea; the caret; and the off-course line as a label under the true shore. It shows only to that crossing's riders.
- **D5 No new beat kind.** The window is not a `CrossingBeat`: beats are rolled, sent and validated, and another change is editing them now. The lights are a property of the last crossing, not an event in its plan.

## Reference games

- **Don't Starve Together** (wiki pages *Sanity* and *Enlightenment*; our notes in `docs/REFERENCE_DST.md`, "Sanity"; the DST study's "Fe en la orilla" row). Borrowed, in our own words: in one special place the usual meter turns round, and being high on it is what brings the visions. Rejected: creatures that attack because of it, a second meter, and its numbers.
- **Brogue CE**: hallucination redraws what the player sees without changing the world, and the player has to reason about what is real. Borrowed: the deception is drawing only, and the tell is readable (steady against flickering). `reference/` is not cloned in this checkout, so no file was read; from memory this is the hallucination status and how monsters are displayed under it. To be confirmed by whoever next has the clones.
- **Shattered Pixel Dungeon**, **DCSS**: nothing borrowed; not read.

## Risks

- A solo player with nobody to doubt the lights may lose the full 24 s on a crossing where water is already short. The line after 6 s is the guard; watch it in the first playtest.
- The run bot never paddles toward lights; it only loses time if a dodge leaves it 2 tiles off on that side inside the window. With the lights switched off in data (`from_share` past 1) the bot's seed 1 run is identical to the run with them on, so this change does not move the bot. When this was written seed 1 lost to thirst on island 6 in the shared checkout, before the last crossing and with or without this change; the merge session has to find which change does that.
- `is_final` trusts each peer's own island history. A peer whose history lags would draw no lights and extrapolate a clock the host corrects every second.
