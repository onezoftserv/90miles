# Design: animo-tiers

## Decisions

**D1. The tier is derived, not synced.** `SurvivalMeters.animo_tier` is recomputed in the morale setter from the tier it had and the new morale (`AnimoTuning.next_tier`). The setter runs on the host (its own changes) and on a client (the synchronizer writing the property), so each peer has a tier with no new replicated property and `player.tscn` is untouched. A client that joins while the host's player sits inside a band (20 to 25, 50 to 55) may show the tier above for the veil until morale leaves the band; the phantoms follow the synced `hallucinating` flag, so they are right at once.

**D2. One flag for everything.** `hallucinating` = the tier's `phantoms` or the `HALLUCINATING` status. Forced visions set that status (already in the synced `status_flags`) for a host-side time (`vision_left_s`), so "why" also reaches every peer: the Ánimo row reads "Visiones" when the flag is on at a tier without phantoms.

**D3. Doses.** `take_vision_dose(doses_needed, seconds)` counts doses that fall within `dose_window_s` of each other. The mushroom's effect needs 1, rum's needs 2 (`EffectData.count`). `EffectApplier` rolls the effect's `chance` through `EffectApplier.roll`, which a test replaces.

**D4. The schedule is pure.** `Aparecidos.in_slot(run_seed, peer_id, slot, tuning)` seeds its dice with a hash of the three, as `IslandSeeds` and the raid's stream do, and returns the slot's phantom or null. `AparecidosView` asks for the phantom at its clock's time. One phantom at a time and 40 % empty slots keep it quiet: this is tiredness, not a haunted house.

**D5. Drawn in the HUD layer.** `AparecidosView` is a `Control` made by `RunHud.bind`, under the body marks. A figure's world point is fixed when it appears (the player's position plus the slot's offset) and mapped through `RunHud.world_to_hud`, so it stays put as the player walks toward it. Whether the spot is water is read from the body's own `TerrainQuery`; that is the only thing read from the world and nothing is written. The false arrow borrows `SiteArrow`'s two textures and `SiteArrow.place`; the false chip is the theme's `HudHorizon/boat_chip_outline`, the outline only, so a close look tells it from a real warning, which shows its colours.

**D6. The veil.** `AnimoVeil` is a full-screen rect after the sunstroke blur in `MetersHud`, with a `BackBufferCopy` before it so it reads the screen with the blur already drawn. Its two levels move at `veil_rate` per second: a tier change is a slow step, never a flash. With "Reducir destellos" the false marks do not blink and the teammate mark does not drift.

**D7. The mark is the Ánimo row's own label.** A new row would break the meters window's 86 px budget (`test_meters_rows.gd`), so the label reads the tier's word in place of "Ánimo". The row also shows while the body is seeing things, so forced visions at a resting Ánimo have a HUD cue.

**D8. Tone.** Figures are still, pale, featureless and far away; they do nothing and say nothing. No names, no faces, no text, no count of anything.

## Reference games

- **Don't Starve Together** (wiki pages *Sanity*, *Shadow Creatures*; our notes in `docs/REFERENCE_DST.md`, "Insanity tiers and hysteresis" and "Shadow creatures"). Borrowed, in our own words: trouble shows in steps long before it costs anything; the worst step turns on at one value and off at a higher one; the things seen are seen only by the player affected; some foods and states force the low-sanity view for a while whatever the meter says. Rejected: phantoms that attack or drain (Ánimo never takes health here), critters turning hostile, any resource dropped by a phantom, and a morale reward for reaching one (see proposal, call 2). No numbers, names, text or art are taken; our thresholds are our own Morale numbers.
- **Brogue CE**: hallucination there is a timed status that changes only what the affected player is shown and never the level itself. Borrowed: display-only, timed, and the same status whether it came from food or from the meter. (`reference/` is not cloned in this checkout, so no file or function name was read for this change; from memory it is the hallucination status and the cell-appearance drawing code. To be confirmed by whoever next has the clones.)
- **Shattered Pixel Dungeon** and **DCSS**: not read for the same reason. Nothing is borrowed from either beyond what `docs/` already records (overhead marks over allies, which the teammate mark follows).

## Risks

- A false patrol chip can make a player hide for nothing. That is the intended cost and it is small: 0.8 to 1.6 s, outline only, about one slot in eight.
- The Hundío energy drain is new pressure on a solo night. The floor (25) and the two-fire way out bound it; watch it in the first playtest.
