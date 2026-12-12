# Tasks: agua-dulce

## 1. Data

- [x] 1.1 Add `items/nailon.tres` (material, Spanish and English name and text) and its 16x16 icon through `tools/art` (hand icon in `fixes/items/`, manifest entry); verify `test_items` and `python3 -I -m unittest discover -s tools/art -p 'test_*.py'` pass
- [x] 1.2 Add `recipes/destilador.tres` (ground craft, 1 plastic jug + 1 nailon, 3 s, structure output, still cup, kit's ground, take-down 2 s returning the jug); verify `test_crafting_content` and `test_recipes` load it
- [x] 1.3 `CraftingTuning`: add `still_sun_s`, `still_max_cups`, `rain_max_cups`, `nailon_item_id`, `nailon_from_island`, `nailon_per_extra_player`, `nailon_within_tiles`; remove `still_cup_every_game_hours` from the script and `crafting_tuning.tres`; verify with `grep -rn still_cup_every_game_hours game` (nothing) and the import
- [x] 1.4 `CalderoTable`: add `distil_item_id`, `distil_cup_id`, `distil_hold_s`, `distil_burn_s` and set them in `caldero.tres`; verify by the distil tests (4.x)
- [x] 1.5 Texts: plastic jug, still cup, pot, rain catcher and its kit say the new uses; the HUD's distil prompt (`caldero_distil`) and the still's take prompt; verify `test_hud_text` and the item text tests

## 2. The solar still

- [x] 2.1 `scenes/structures/destilador.tscn` + `destilador.gd` (`SolarStill`): sun counted while the sun is up (dawn, day, dusk), no rain, unshaded cell (session terrain), a cup per `still_sun_s` up to `still_max_cups`, synced `cups`, take on press, `Dismantle.attach` with `can_dismantle` empty only; verify with `test_agua_dulce_solo.gd` (spec scenarios: sets up and drinks solo, night/rain/shade, dawn and dusk, two at most)
- [x] 2.2 Still look: drawn by the still itself like the drying rack (`_draw`: two stones, the jug in its pit, the sheet, a drop while it drips and a mark per cup), no sheet or structure art kind; verify `test_art_sim_invariance` and the still tests
- [x] 2.3 Taking it down returns the jug only; verify by a solo test in `test_agua_dulce_solo.gd`

## 3. The nailon on the reefs

- [x] 3.1 `scripts/crafting/nailon_finds.gd` (`NailonFinds.furnish`): islands from `nailon_from_island`, 1 + per extra player, walkable land within `nailon_within_tiles` of the landing and clear of the raft's site, own dice, called from `SandbarIsland.place_pickups`; verify with `test_agua_dulce_solo.gd` (solo: island 3 for seeds 1-5 and islands 4-6 for seeds 1-2 exactly 1 by the landing, islands 1-2 none, four players 4 on 4 cells, nothing else moves), `test_harvest_holds` and `test_reef_growth` unchanged

## 4. Distilling in the pot

- [x] 4.1 `Caldero`: `hot` (host-set from the fire's seconds, in `sync_for`), `PROMPT_DISTIL` with the jug in hand at an empty pot on a hot fire, `point_hold` the table's 10 s, `distil()` on the host (fire `burn_off`, still cup to the player or by the fire); verify with `test_agua_dulce_solo.gd` (spec scenarios: two cups from a fogatica, a fire too low, a full pot, a fire that cooled during the hold)
- [x] 4.2 `Fire.burn_off` and `RaftStove.burn_off`; the stove relays `hot` through `Raft.receive_stove`; verify `test_el_cajon_net`, `test_fogon_a_bordo*` and a stove distil case in `test_agua_dulce_solo.gd`

## 5. The rain catcher

- [x] 5.1 `RainCatcher.advance`: a cup per `rain_fill_s` of rain while under `rain_max_cups`, the count restarting when rain stops; re-pin `test_rain_catcher.gd` to the spec (one at 30, three at 90, room after taking); verify `test_rain_catcher`, `test_structure_sync`, `test_structure_sync_net`

## 6. Spoken know-how

- [x] 6.1 `MeterVoices`: keys `still_hint`, `distil_hint`, `rain_hint` (once per island; rain once per warning) and their lines in `dialogue/meter_voices.tres` in the Cuban voice; verify with `test_agua_dulce_solo.gd` (solo still line once, no line with a still up, the distil line at a fire with the pot, a warning with a kit gives the rain line once per warning)

## 7. Run bot

- [x] 7.1 Careful (ATTENTIVE) learns the still and the pot: picks up nailons and jugs, sets a still on a sunny free cell on every island it has the parts for, empties stills while it waits, takes its still down when the launch is ready, distils at a hot fire with spare wood, counts stills and pots as drink sources; novice does not; `--water=0|1` and a `RUNBOT water` line with the thirst each item gave; update the bot's doc comment; verify by a solo bot run on a reef seed that logs a still built and a cup drunk (`--events`)
- [x] 7.2 Re-measure on main after #185 (seeds 1-20): careful solo with and without the know-how, careful four, veteran solo, novice solo; record the table in `design.md` and the logs in project files `agua-dulce/`. Tuning to the la-medida targets moves to the follow-up change `la-sequia` (design.md D11)

## 8. Docs and checks

- [x] 8.1 Docs: `GAME_DESIGN.md` (thirst restores, core recipes), `ITEMS.md` (water table, plastic jug, nailon, tarp), `ISLANDS.md` (the reef's nailon); `TASKS.md` ticks; verify by reading the diffs
- [x] 8.2 Import twice clean, smoke run, the new and touched GUT scripts, the art tool tests, the four-process co-op whole run (party 4, seed 1); verify all pass locally (the full suite runs in CI)

## Workflow follow-up

- Open the PR, merge when CI is green (the owner's standing rule), then archive the change with `/opsx:archive`.
