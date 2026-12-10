# Design: la-promesa

## Decisions

- **D1 State on the meters.** `SurvivalMeters` gains `health_max` (the Salud setter clamps to it; lowering it takes Salud down at once; `health_max_changed`), `promise` (`Promise.NONE`, `OWED`, `KEPT`; `promise_made`, `promise_kept`) and, host only, `promise_health`. `make_promise(cost, rise_health, floor_max)` and `can_promise` are the rule. The start value comes from `SurvivalTuning.max_health`; a tuning built by hand (0) keeps the full bar, so no existing test's tuning changes.
- **D2 When it is kept.** Two places in the meters, both host only. `_on_health_empty`: after a free revive, a player with `solo` set (a run of one, or the last one alive; `PlayerBody` derives it each tick) keeps the promise at once. `tick`: when the downed (or last stand) timer ends, a promise still owed stands the player up in place of `_die`. A teammate's `revive()` does not touch it.
- **D3 What is sent.** Two more properties on the player's synchronizer (`SurvivalMeters:health_max`, `SurvivalMeters:promise`), so a client, a late joiner and a rejoiner all have them with the player, on an island or at sea, with no message of our own. `health_max` only ever goes down and Salud is never above it on the host, so the order the two arrive in does not matter.
- **D4 The place.** `PromesaTuning` (`game/scripts/animo/promesa_tuning.gd`, `game/resources/promesa_tuning.tres`) names the set piece. `AnimoPlaces.stand` adds a `PromisePoint` (an `Interactable`, like `RitePoint`) at the tuning's offset from that piece, on every peer at the same path. `usable_by` asks `AnimoPlaces.can_promise`; the host's `_on_promise` checks again and calls `make_promise`. A client's own `interacted` does nothing. Its priority is the default, like the rite point's, so drag, revive and a pick-up at the same spot still win by rank or by distance.
- **D5 HUD.** `PromiseMark` (`game/scenes/ui/promise_mark.gd`) is a child of the Salud bar's box, made by `MetersHud`: it draws the dark part from the lowered maximum to the bar's end and the candle. It follows whatever meters the HUD shows, so a spectator sees the watched teammate's. `PromiseMark.announce` puts the local player's two lines on the notice row, from the synced state.
- **D6 Sound.** The made and kept cues are ids in the tuning; both reuse the existing `use_done`. An id the sound bank lacks is silent (`PromiseMark.play_cue` checks first).

## Reference games

- **Don't Starve Together** (wiki pages *Meat Effigy*, *Life Giving Amulet*, *Health*; our notes in `docs/REFERENCE_DST.md`, "Self-revival: Meat Effigy and Life Giving Amulet" and "Portal revival and the max-health penalty"; the DST study's "La promesa" row). Borrowed, in our own words: a self-revive is bought in advance with a piece of your health bar, belongs to one player and works once. Rejected: building it from materials, a ghost pressing a button to come back (our dead stay dead, so it must fire before death), more than one at a time, and its numbers.
- **Shattered Pixel Dungeon**: a carried item that brings the hero back once at a cost is a known roguelike idea (the ankh). Borrowed: once, and weaker than not dying. `reference/` is not cloned in this checkout, so no file was read; to be confirmed by whoever next has the clones (the ankh item and the hero's death handling).
- **Brogue CE**, **DCSS**: extra lives exist as rare finds; nothing else borrowed. Not read, for the same reason.

## Risks

- 80 maximum Salud for the rest of the run is a real cost on a long journey; 15 Salud on getting up can be lost again in seconds. Both are data; watch them in the first playtest.
- The Virgencita is on about half the islands from the second on, so some runs never offer the promise.
- The run bot does not make promises; its numbers are unchanged by this.
