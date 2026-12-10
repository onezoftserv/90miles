# Proposal: fire-anywhere

## Why

The redesign wants the night to be a trade on every island: light a fire (company for morale, the raid crabs stay out of its light, raw food cooks) against being seen where there are patrols, and against spending driftwood the raft needs (a mend is 1 driftwood and 1 rope). Today that trade exists only where a workbench stands. Since `inventory-hud` a fire site is placed only at a bench, and the reefs have none (`island-generator` decision 10 (a), which said a fire without a bench "belongs in its own crafting change"). So on islands 3 to 6 the fire counter of *la cangrejera* cannot be used at all (`island-threats` design, decision 8), and a lone player has no company at night. This is that crafting change: decision 10 (c).

## What Changes

- **A fire without a workbench, the *fogatica*.** A new recipe, `small_fire.tres`: 2 driftwood and 1 tinder, made on the cell the player stands on by holding interact, on beach, dune, rock, scrub or shingle; never in water and never within 1.5 tiles of a build site, a raft or another structure (so never on the raft's site). 12 s by friction, which also costs 10 energy; a carried lighter makes it in 1 s for one use, flint and steel in 10 s, and neither costs energy. The prompt is the ordinary interact prompt ("[E] Armar Fogatica") and shows only while the player carries the inputs and stands on ground that takes it; anything else in reach (a pick-up, a bench, a site, a fire) is pressed first.
- **It is the same fire.** The fogatica is the `Fire` structure: +5 morale to players within 5 tiles when lit, company at night within 5 tiles, raid crabs and land crabs stay out of its 5-tile light, smoke for patrols, put out with a 2 s hold. It burns 150 s, not 360 s, and leaves nothing when it goes out (no embers), so another can be made on the same cell.
- **Feeding.** Any lit fire in its last 60 s burns low and takes one driftwood from a player who holds it for 1 s ("[E] Echarle leña a la candela"), for 90 s more. A fire that is not low is put out by the same press, as today.
- **Squalls put fires out.** A fire under a weather whose data says so (the squall's `fire_extinguish_s`, 5 s) goes out after that long in it. `docs/GAME_DESIGN.md` §5 and the weather file already said this; no code did it.
- **Tinder on the reef.** `reef_traps.tres` lays 2 dry grass in the scrub (ambient, at least 12 tiles apart), so a lone player finds two fogaticas' tinder on every reef. The reef has no lighter; fire there is by friction unless one was carried from the coast cay.
- **The bench is unchanged.** The coast cay's workbench still lists "Fogata" (3 driftwood, 1 tinder, a site, 30 s, 360 s, embers) and the fogatica is never on the bench's list.

## Solo

Everything here is a one-player action. One offline player gathers 2 driftwood and 1 dry grass on a generated reef, holds interact 12 s and has a fire; feeds it alone; and the fire stops the lone player's night morale drain, which no teammate can. Tests run with exactly 1 player, offline (`test_fire_anywhere_solo.gd`), plus one host-and-client test (`test_fire_anywhere_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Fogatica inputs | 2 driftwood, 1 tinder | `recipes/small_fire.tres` |
| Friction hold, energy | 12 s, 10 energy | `time_s`, `ground_energy` |
| Burn | 150 s | `burn_s` |
| Low window | last 60 s | `crafting_tuning.tres` `fire_low_s` |
| Feed | 1 driftwood, 1 s hold, +90 s | `fire_feed_item_id`, `fire_feed_hold_s`, `fire_feed_s` |
| Reef dry grass | 2, in the scrub | `chains/reef_traps.tres` |
| Clear distance | 1.5 tiles | `SitePlacer.GROUND_CLEAR_PX` |

A solo reef holds 8 driftwood and a raft takes 6, so the first fogatica uses exactly the spare two; every feed after that, and a second fogatica, come out of the raft or its mends. A night is 300 s; a raid's warning and march end at most 174 s into it, so one fogatica lit at the warning outlasts the raid (150 s against 24 + 90), and one lit at dusk does not.

## Calls made without the owner (review after playing)

1. A second recipe (*fogatica*) and not a cheaper bench fire, so the coast cay's flow and its tests stay as they are.
2. Feeding only while the fire burns low, so the put-out press is never taken away from a player who carries driftwood and needs the fire out because a boat is coming.
3. The fogatica leaves no embers; the bench's fire still does.
4. Tinder as an ambient pick-up in the scrub, not a POI piece, so no POI's pieces move. Island hashes change (two pinned hashes re-recorded).
5. The squall rule is built because the design already states it; it also applies to the bench's fire.
6. Cooking is not built anywhere yet (`raw food names its cooked form` is data only), so nothing cooks at a fogatica either.
