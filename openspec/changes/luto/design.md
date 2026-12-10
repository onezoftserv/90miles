# Design: luto

## Decisions

- **D1 State.** Two fields on `SurvivalMeters`: `morale_ceiling` (100 at rest; the morale setter clamps to it, and lowering it takes morale down at once) and, host only, `luto_marks` (the island number of each death carried). `Luto` (`game/scripts/animo/luto.gd`) is the pure rule: `ceiling`, `weigh`, `carries`, `can_lift`, `lift`. A mark lifts only on an island with a higher number.
- **D2 Who decides.** `AnimoPlaces` on the host hears each body's `died`, applies `MoraleEvent.ALLY_DIED` and `Luto.weigh` to everyone alive, and on a completed hold at a `RitePoint` checks `can_hold_rite` again, takes the wood, lifts, adds the Ánimo and logs the rite. Clients never decide: a client's own `interacted` on its copy of a point does nothing.
- **D3 What is sent.** Three reliable host-to-client messages on the keeper (the same path on every peer, as `BuriedCaches`): `receive_luto(peer, marks)` so each HUD has the ceiling and each prompt knows whether the rite is offered; `receive_rite(point, form)` so the cross or the flower shows everywhere and a tended memorial changes its aura id; `receive_line(pool)` to each peer in the rite, which writes its own libreta line. A joiner gets the rites held and every weight after its island has loaded. With 1 player nothing is sent.
- **D4 The rite's place.** `RitePoint` is an `Interactable` under the keeper. The shore's is on a free sand cell with water beside it, picked from the layout's seed on every peer; a reef with no such cell has none and the rite waits for the next island. A memorial's sits 12 px beside the set piece so both the look and the rite can be reached. Its prompt verb follows what the player carries (`prompt_id_for`), and `usable_by` hides it from anyone it offers nothing.
- **D5 The libreta.** Lines live in their own dialogue, `duelo_lines.tres` (pools `luto_rite`, `memorial_rite`), read through `DeathLines` and written with `LibretaKeeper.note`, once per pool per island, picked from the run seed and the player's slot so teammates read different lines. `libreta_lines.tres` is untouched; its existing `mourning` arrival lines still open the next island.
- **D6 The HUD.** `AnimoVeil` names the weight on the Ánimo row's label at a resting tier ("De luto"; a lower tier's own name wins), and `MetersHud.row_shown` keeps the row on show while a ceiling is lowered. No new row, no number.

## Reference games

- **Don't Starve Together** (wiki pages *Sanity*, *Ghost Characters*, *Telltale Heart*; our notes in `docs/REFERENCE_DST.md`, "Sanity" and "Portal revival and the max-health penalty", and the DST study's "Luto" row). Borrowed, in our own words: a teammate's death takes a slice off the top of the survivors' gauge, and a deliberate act gives it back. Rejected: the penalty stacking without limit, lifting it by reviving (our dead stay dead), ghosts who haunt, and its numbers.
- **Shattered Pixel Dungeon**, **Brogue CE**, **DCSS**: single-character games with no party to mourn; nothing borrowed. `reference/` is not cloned in this checkout, so nothing was read.

## Risks

- -30 at once plus a 15-point ceiling can drop a tired survivor a tier at the worst moment. That is the intent of the existing -30; the ceiling itself (85) is above every tier threshold.
- The rite is quiet and could be missed. The arrival's mourning line, the "De luto" label and the flowers on the shore point at it; a hint line is a follow-up if playtests show it is missed.
- A party of two that loses one becomes solo with a weight no teammate can share: the shore's rite still works for one.
