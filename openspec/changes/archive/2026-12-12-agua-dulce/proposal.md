# Proposal: agua-dulce

## Why

Thirst ends almost every careful run, and it ends them the same way. On main 8edb713 the careful run bot (attentive, `--sight=11`, seeds 1-20) wins 9 of 20 solo and 6 of 20 in four, and 21 of its 25 losses are thirst, nearly all on island 5 or 6 after a raft broke at sea: rebuilding takes 700-1200 s on a reef that holds 2-3 coconuts and one rain cup, so once the raft breaks the run is decided by arithmetic, not by anything the player does. The reefs keep no drinking spot on purpose (la-orilla D5: thirst is the late pressure), but a careful player has no lever at all: every source of water on a reef is a fixed stock.

## What Changes

Three ways to make fresh water, each with its own window and its own price, so a player who learns them can hold out on a late reef and one who does not still runs dry. None is a spring.

- **El destilador (solar still).** A new ground craft: one plastic jug and one *nailon* (a plastic sheet), held in hand, set up in 3 s on open ground. While the sun is up (dawn, day and dusk), in the sun and with no rain, it drips one still cup (+40) per 150 s of sun, holding at most 2 until taken; night and rain pause it. Taken down (2 s, only when empty) it gives the jug back; the nailon tears. The nailon lies only on the reefs, one by each island's landing from island 3 (one more per extra player), so islands 1 and 2 are unchanged.
- **El alambique (distilling in the pot).** With the pot (the empty can's `caldero`) standing empty on a lit fire, the raft's tin stove included, a player with a plastic jug in hand holds 10 s to distil one still cup; it burns 60 s of the fire's time (a fogatica's 150 s gives two, and each driftwood fed gives about one more). The fire's smoke, the squall that puts it out and the wood it eats (the raft's wood) are the price.
- **The rain catcher catches the whole squall.** One rain cup per 30 s of continuous rain, holding up to 3, instead of one per squall. The squall is announced 90 s ahead ("Viene agua"), so a player carrying the packed catcher can be ready for it; the tarp it needs is the toldo's and the sail's too.
- **The character says how.** Three spoken lines through the meter voices' bubble: thirsty with a nailon and a jug and no still up ("Con el nailon y un pomo el sol me da agua"), thirsty at a lit fire with the pot and a jug, and the squall's warning with the packed catcher in the bag. Item texts for the jug, the nailon, the still cup, the pot and the catcher say the same.
- **The run bot learns them.** The careful bot picks up the nailon, sets a still on every island it has the parts for and takes it down when the launch is ready, distils when it has a pot, a fire and wood to spare, and drinks from them; the novice does not know them; `--water=0|1` turns the know-how off or on. The table is measured again on main after #185 (design.md D11); the re-tune to the la-medida targets (careful 35-55%, veteran at most 65%, novice at most 15%) is the follow-up change `la-sequia`, because #185 moved the baseline by more than this change does.

## Capabilities

### New Capabilities

None.

### Modified Capabilities

- `crafting-inventory`: MODIFIED "Water structures" (the catcher fills through the squall; the still's yield is per second of sun while the sun is up), MODIFIED "The pot" (a plastic jug in hand at an empty pot distils), ADDED "The solar still", ADDED "Taking the still down", ADDED "Distilling seawater".
- `island-generation`: ADDED "The nailon at the landing".
- `ui-shell`: ADDED "Spoken water know-how".

## Impact

- Data: new `items/nailon.tres`, `recipes/destilador.tres`; `crafting_tuning.tres` (`still_sun_s`, `still_max_cups`, `rain_max_cups` and the nailon's island, count and distance, replacing the unused `still_cup_every_game_hours`); `caldero.tres` (`distil_item_id`, `distil_cup_id`, `distil_hold_s`, `distil_burn_s`); texts of `plastic_jug`, `still_cup`, `caldero`, `rain_catcher`, `rain_catcher_kit`; `dialogue/meter_voices.tres` (three states); `hud_text.tres` (the distil prompt).
- Code: a new structure `scenes/structures/destilador.tscn` and script (`SolarStill`, beside the rain catcher's), `rain_catcher.gd` (cups per 30 s up to the cap), `caldero.gd` (the distil prompt and hold, and its `hot` flag), `fire.gd` and `raft_stove.gd` (`burn_off`; the stove relays `hot` through `raft.gd`), a furnish step that lays the nailon (`NailonFinds`, like `FoodSpots`, after everything else), `meter_voices.gd` (the three keys), structure art (`StructureArt`, `StructureArtData`, `structure_look.gd`) and the art tools' recipes for the still's sheet and the nailon's icon.
- Test tooling: `tests/helpers/run_bot.gd` (stills, the pot, the catcher kit as drink sources and tasks).
- Tests: new solo tests for the still, distilling, the catcher's cups and the lines; `test_rain_catcher.gd` re-pinned (no longer once per squall).
- Docs: `GAME_DESIGN.md` §4 (thirst restores) and §6 (core recipes), `ITEMS.md` (water table, plastic jug, tarp, nailon), `ISLANDS.md` (the reef's nailon).
- No new autoload. Solo: every rule works with exactly 1 player, offline; the nailon count is 1 for one player.
