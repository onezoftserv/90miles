# Design: agua-dulce

## Context

Water today (main 8edb713):

- Drinks: coconut +15 (2 uses), rain cup +25, well cup +30, still cup +40 (an item with no source), suero casero +35, seawater +10 then -30. Thirst drains 0.1/s, twice that in the day's direct sun, three times swimming, half at night; raft work adds 0.25/s.
- Reef islands 3-6 (chain `reef_traps`) hold a fixed stock: the palms' coconuts (solo 5, 4, 3, 2), the limestone cave's rain cups (refilled at dawn, solo 2, 2, 1, 1), and 2-3 plastic jugs, which are a material with no use but the sealed stash. There is no drinking spot (la-orilla D5).
- The rain catcher (`scenes/structures/rain_catcher.gd`) gives one rain cup once per squall after 30 s of rain. It needs a tarp, the same tarp as the toldo and the sail; the sandbar has one.
- The pot (`caldero.gd`) stands on any lit fire (fogatica, bench fire, the raft's tin stove) and cooks 2-3 ingredients. It comes from an eaten can, and cans come from the reef's tide cave, the bottle wreck, buried caches, domino boxes and Fefa.
- Fires: the fogatica (2 driftwood + 1 tinder) burns 150 s, the bench fire 360 s; a fire in its last 60 s is `low` and takes a driftwood for 90 s more. Only `lit` and `low` reach the clients; `burn_left_s` is the host's. The raft stove burns 240 s and relays `lit` and the pot through the raft (`Raft.receive_stove`).

Measured on main 8edb713 with the la-medida method (seeds 1-20, logs in project files `agua-dulce/baseline/`):

| Row | Wins | Losses |
|---|---|---|
| careful solo (attentive, sight 11) | 9/20 | thirst 10, drowning 1 |
| careful four | 6/20 | thirst 11, hunger 1, crab raid 1, stalled 1 |
| veteran solo (careful, top meta) | 8/20 | thirst 11, stalled 1 |
| veteran four | 12/20 | hunger 3, thirst 3, stalled 1, 1 unrecorded |
| novice solo | 0/20 | thirst 14, drowning 4, crab raid 1, shark 1 |
| novice four | 1/20 | thirst 16, drowning 2, hunger 1 |

Careful losses happen on island 5 or 6 after the raft broke at sea (`raft_in=0`): the stay to rebuild runs 700-1200 s, which at 0.1-0.2/s is 70-240 thirst, against 2-3 coconuts (30-45) and 1-2 rain cups (25-50).

## Goals / Non-Goals

**Goals:**

- A careful player who learns the techniques can make about one extra drink every 2-3 minutes on a late reef, paid for in time, sun, wood or a tarp; one who does not runs dry as today.
- Each technique has its own window: the sun (still) from dawn to dusk, the rain (catcher) in a squall, the fire (pot) at any hour, the night included. Together they cover the clock, alone none does.
- The island layouts and their hashes do not change (the nailon is laid after generation), so the measurement before and after compares the same islands.
- The careful run bot uses them and the table lands in the la-medida targets: careful 35-55%, veteran at most 65%, novice at most 15%.
- Solo first: every rule works with one offline player.

**Non-Goals:**

- No drinking spots or wells on the reefs; no refills at dawn for the new sources.
- No distilling at sea: the crossing's stove point keeps cooking only (the crossing is 150 s and thirst there is not what ends runs).
- No new drink item: both stills give the existing still cup.
- No fish juice, no canteen use of the jug, no ground craft of a catcher from a loose tarp (rejected below).
- No change to thirst rates, the reef stock, or the sandbar and coast cay.

## Decisions

**D1. Three techniques, one per part of the clock.** The still works only while the sun is up, the catcher only in rain, the pot at any hour but eats fire. A squall pauses the still and puts fires out but fills the catcher; night stops the still but is the pot's time. So a player who knows all three always has one working, and the choice of which to set up (and where to spend driftwood) is the decision. Alternative considered: one generous source (a still that works always): rejected, it removes the decision and makes thirst a chore.

**D2. The still: 1 plastic jug + 1 nailon, 3 s ground craft, a still cup per 150 s of sun, at most 2.** The sun is up 420 s a day (dawn 60, day 300, dusk 60), so a still left alone fills its 2 cups (80) every day and gives a third when emptied in time; 80 is worth 400 s of base thirst or 200 s in the midday sun. It counts sun with the climate's phase anything but NIGHT, no rain falling (`ClimateState.rain`) and no shade on its cell (`TerrainQuery.is_shaded`, read from the session's terrain); the count is kept through night, rain and shade, so nothing is lost, only paused. Cups wait in it until taken (2 at most), so a player must come back. First built for the day phase alone (300 s): the bot's long stays begin at a night landing and end at the next safe launch, and most of its stills gave no cup; dawn and dusk count too, as the still's own text says ("de noche, con lluvia o a la sombra no da na'"). Alternative considered: one cup per 12 in-game hours (ITEMS.md's old line, 360 s): too little to matter on a 700 s rebuild.

**D3. The nailon lies only on the reefs, by the landing, and tears when the still comes down.** One nailon on each journey island from island 3 (the reefs), on walkable land within 6 tiles of the landing and never within a tile of the raft's site, plus one per extra player, laid by a furnish step after everything else with its own dice (`NailonFinds`, like `FoodSpots` and `RouteFinds`), picked up at once like any beach find. Taking the still down gives the jug back, not the nailon, so a still is a commitment to one island and stills never pile up across the journey. First placed by the empty raft (within 3 tiles of its planks, with the planks' 2 s hold): the empty raft is 70-190 walking tiles from the landing on run seeds 1-3, nobody passes it on the 20-110 s stops of islands 3 to 5, and the bot found it 300-700 s into the long stays, so stills went up too late to drip and the know-how changed nothing (careful solo 14/20 with and without it). By the landing every player sees it on arrival, and the still becomes a choice about time and sun, not a treasure hunt. Alternatives considered: the nailon in the POI's loot (changes the reef layouts and their hash, and every bot seed); a nailon on every island (islands 1-2 are balanced and not where runs end); returning the nailon (one still carried the whole run makes thirst trivial).

**D4. Distilling in the pot: an empty pot on a hot fire, a jug in hand, hold 10 s, the fire loses 60 s, one still cup.** Seawater is everywhere, so the price is the fire: a fresh fogatica (150 s) gives two cups, and each driftwood fed to a low fire (90 s) gives about one more. A fire is "hot" while it has more than the distil's burn left; the pot keeps that as its own flag (`Caldero.hot`), set by the host from the fire's seconds and sent with the pot's other state (the fire's pot synchronizer; the stove's relay through the raft gets a fifth value), so every peer's prompt and the host's check agree. The fire and the stove take the seconds through a small method each (`burn_off`), so the fire's `low` and the stove's push follow. The jug stays in hand: it only holds the seawater while it boils. The smoke (patrols), the squall (puts fires out) and the driftwood (the raft's wood) are the costs. Alternatives considered: any lit fire, taking what is left (the last seconds of a dying fire become a free cup); a new "alambique" structure (more art and another thing to carry, where the pot already is the thing that boils).

**D5. The rain catcher fills through the squall: 1 cup per 30 s of rain, at most 3.** A squall lasts 120 s and is announced 90 s ahead ("Viene agua"), so a catcher up in time gives 3 rain cups (75) instead of 1. The count restarts when the rain stops; cups wait in it. The tarp stays the price: the toldo and the sail want it too. Alternative considered: no change, since the catcher already exists: with one cup per squall nobody would ever choose it over the toldo.

**D6. Both stills give the existing still cup (+40).** It already has an icon, a revive use and a place in ITEMS.md; only its text changes ("Agua de mar destilá..."). Alternative: two items (solar and fire): no gameplay difference worth a second icon.

**D7. The character says how, once.** MeterVoices already speaks the meters through the bubble with special water keys before the normal steps (`swim_first`, `winded`). Three more keys: `still_hint` (thirst under 50 with a nailon and a jug and no still up on the island), `distil_hint` (thirst under 50 within 3 tiles of a lit fire with the pot and a jug in the bag) and `rain_hint` (the squall's warning with the packed catcher in the bag; a tarp alone makes no catcher on a reef, which has no bench). Each once per island, the rain line once per warning, quiet while another line shows. Item texts say the same so the libreta teaches it too. Lines in the Cuban voice (pa', na', 'tá); the spoken lines are the character's.

**D8. The careful bot learns the still and the pot, the novice neither.** The careful bot (ATTENTIVE) picks up nailons and jugs, sets a still on a sunny free cell near the raft site on every island where it carries both (one per agent), empties it while it works or waits for the dark, and takes it down for its jug only when the launch's leader finds everything else ready (taking it down as soon as the raft was fit left the jug in the bag through whole days of waiting for the dark). It distils at a lit fire with the pot when it has wood to spare after the raft's needs, and as the last resort when nothing to drink is left. Stills and pots count as drink sources in `_feed`. It does not build the catcher: the kit is a bench craft on the first islands, which the bot's crafting does not model. `--water=0|1` turns the know-how off or on for any policy, and every run prints a `RUNBOT water` line with the stills, cups and the thirst each kind of item gave. The novice's first run knows none of it, as a newcomer would not; the spoken lines are for them.

**D9. Numbers are data.** `crafting_tuning.tres`: `still_sun_s` 150, `still_max_cups` 2, `rain_max_cups` 3 (`rain_fill_s` 30 stays), the nailon's `nailon_item_id`, `nailon_from_island` 3, `nailon_per_extra_player` 1, `nailon_within_tiles` 6 (from the landing; no hold); the unused `still_cup_every_game_hours` goes. `caldero.tres` (CalderoTable): `distil_item_id` plastic_jug, `distil_cup_id` still_cup, `distil_hold_s` 10, `distil_burn_s` 60. The recipe `destilador.tres` holds the inputs, the 3 s and the take-down (2 s, returns the jug).

**D10. Reference games** (ideas only, nothing copied):

- Brogue CE `src/brogue/Items.c` `populateItems`: food is guaranteed by depth, the generator forcing a ration when `rogue.foodSpawned` falls behind a curve, because deeper levels take more turns. Borrowed: late supply must match the time a late island takes; ours is a renewable trickle a player works for rather than a guaranteed drop.
- DCSS `crawl-ref/source/zot.cc` (`decr_zot_clock`, `incr_zot_clock`, `bezotting_level_in`): a per-branch clock that punishes lingering and warns in tiers. Kept: thirst stays the late clock; the techniques slow it, never stop it (a still makes about 80 a day against 30-60 lost).
- SPD `items/Waterskin.java` (drinks only what is needed) and `levels/features/HighGrass.java` (dew from trampled grass): a small renewable trickle banked for later. Borrowed: stills hold their cups until taken, so the water is banked, and a player must come back for it.
- DST wiki: "Drying Rack" (works over time in daylight, rain stops it) gave the still's rule; "Watering Can" (refilled only at a fresh source) is why the jug alone is not water; "Rain" and the Rain Gauge (rain that is announced) gave the catcher a forecast to plan for; "Campfire" and "Fuel" (fuel counted in seconds per item) gave distilling its price in fire seconds. Rejected from DST: purifying salt water with a dedicated desalinator structure (one more thing to build where the pot exists).

**D11. Measured after #185; the re-tune is its own change.** While this change was built, #185 (la-jefa-avisa) removed El Tigre's silent 25 off a raft launched near her, which had been most of the late game's difficulty. Measured on main 5b5a644 with this change (la-medida method, seeds 1-20; logs in project files `agua-dulce/measure/`, the 8edb713 baseline in `agua-dulce/baseline-8edb713/`):

| Row | Wins | Losses | Water |
|---|---|---|---|
| careful solo, know-how | 17/20 | drowning 2, unrecorded 1 (a raft broken on the last crossing) | 81 stills, 22 cups taken; thirst per run: coconut 262, still cup 35, rain cup 34 |
| careful solo, `--water=0` | 15/20 | drowning 2, thirst 2, land crab 1 | coconut 259, rain cup 31 |
| careful four, know-how | 6/20 | thirst 8, hunger 3, crab raid 1, drowning 1, stalled 1 | 150 stills, 53 cups |
| veteran solo, know-how | 14/20 | thirst 4, moray 1, unrecorded 1 | 70 stills, 28 cups |
| novice solo | 0/20 | thirst 16, hunger 1, land crab 1, drowning 1, reef shark 1 | — |

The techniques do what they are for: a careful player who knows them has no thirst death left in these seeds (2 without), and the bot drinks about one still cup a run, more on long stays. They cannot bring a careful solo player back into 35-55%: that row is over it with or without them, and four players are under it (6/20). Thinning the late reefs alone was tried with this change's bot (`--set=res://resources/party_tuning.tres:thin_per_stage=`): 0.25 gave careful solo 29/40, 0.3 gave 12-14/20, 0.35 gave 12/20 and veteran solo 15/20, because the last reef reaches its 1-unit floor and a careful player's water is about 77% coconuts carried from the first islands (252 of 327 thirst a run at 0.35); 0.3 with a full share per extra player (`consumable_per_extra_player` 1.0) gave careful four 7/20. So the re-tune to the targets is the follow-up change `la-sequia` (coconuts that keep about two days, so the reefs' own water and these techniques carry the late game, and a party's full share), measured with this change's bot.

## Risks / Trade-offs

- [The bot overshoots the careful target (over 55%)] → it does after #185 with or without this change (D11); the late game's own numbers are tuned in `la-sequia`. `still_sun_s`, `distil_burn_s` and the nailon count stay the knobs for the techniques themselves.
- [Four players get four nailons and four stills] → nailon per extra player can go to 0 if the four-player row overshoots; four players also drink four times as much, so per head it is the same as solo.
- [Distilling turns a cheap fire into endless water] → each cup costs 60 s of fire and a 10 s hold, the fire raises smoke, a squall puts it out, and the reef holds 8 driftwood that the raft also needs (rebuild 9 driftwood); feeding is only possible when low.
- [The still on a shaded cell never works and the player does not know why] → the item text says "al sol", the line says "el sol me da agua", and the still's look shows drops only while it counts.
- [A client sees the distil prompt the host refuses] → the `hot` flag is the host's, sent with the pot; the host checks the seconds again when the hold ends and does nothing if the fire cooled meanwhile (nothing is spent).
- [Re-pinned rain catcher tests] → the old "once per squall" test is replaced by the spec's "whole squall fills three" scenario; structure-sync tests keep working since `cups` is still the synced value.

## Migration Plan

No save data holds the still or the nailon. The tuning field `still_cup_every_game_hours` is read nowhere; removing it from the script and the `.tres` is safe. Rollback is reverting the PR.

## Open Questions

None left open here. The re-tune to the la-medida targets after #185 is the follow-up change `la-sequia` (D11).
