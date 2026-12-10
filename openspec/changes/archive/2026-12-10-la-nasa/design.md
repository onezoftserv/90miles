# Design: la-nasa

## Shape

- `Nasa` (`scenes/structures/nasa.gd/.tscn`): states EMPTY, BAITED, FULL, ROBBED; `bait_id`, `catch_id`, `catch_count` synced with `SitePlacer.state_sync`; the host's `advance` watches the bait and the dawn; `settle` rolls the row (`Nasa.roll` is replaceable in tests). It draws itself.
- `NasaRow` (`scripts/crafting/nasa_row.gd`) and `FoodTuning.nasa_rows`, `nasa_row(bait_id)` (first match, else the row with no bait).
- `FoodPoint`: the trap's interact point (priority 1, so the trap is pressed before the bait lying in it).
- `recipes/nasa.tres` with `ground_in_hand_ids = [rope]`; made by `Crafter.make_on_ground` and spawned on every peer by `CoopSession.spawn_structure`, like the fogatica.

## Decisions

1. **The bait is a real pick-up.** `CoopSession.spawn_pickup` at the trap's cell. Everything that steals food (`CreatureWorld.food_pickups`, `NightThief`, `NightRaid`), the fire's light and the pick-up's replication then apply with no change to any AI file. The trap only asks "does my bait still lie there?".
2. **Dawn is read from the climate.** The trap polls `ClimateState.phase` in its own `advance` and settles on the step from night to dawn; a trap baited at 5 a.m. has not had its 60 s and waits for the next night.
3. **Rows are data, first match wins**, with one row for "any other food", so a new food needs no row and a new bait needs no script.
4. **Rotten bait is better.** It gives the podrido stack a use and ties the trap to `salpreso`.
5. **The host decides everything**; clients see the four synced fields and work out their own prompt from them and from what is in their hand.

## Reference games

`reference/` is not cloned in this checkout; nothing was read from the three roguelikes' sources. No code, data table, number, name or text is copied.

- **Don't Starve Together** (wiki page *Trap*, and *Bait* as its section, in our own words): a placed trap that small creatures walk into, more surely when food is set in it, and that is checked later. Borrowed: place, bait, come back. Changed: ours settles once, at dawn, from a table keyed by the bait; it is not sprung by a creature walking over it. Borrowed from the study's row: creatures of the night can take the bait. The study names `components/trap.lua`; it was not opened.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: their traps are hazards for the player, not tools the player sets for food. Borrowed: nothing. Checking is open (tasks 4.2).

## Risks

- With no crab on the island the trap is a sure catch for a rope; the rows' odds (0.6 to 0.9) are the only gamble then.
- The bait pick-up shows its own name under the trap's prompt on a peer that stands exactly between them; the trap's priority keeps the press on the trap.
