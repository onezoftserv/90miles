# Design: el-ciclon

## Context

See proposal.md for why. The islands thread has made islands 3 and 4 forks (`el-manglar`, `el-faro`, `la-piedra`) and island 6 the final bar (`las-noventa-millas`); island 5 is still always the reef with the tiger. The data has waited for the hurricane a long time: `WeatherData` carries unread fields made for it (`wind_push`, `exposed_damage_per_s`, `water_rise_tiles`, `water_rise_s`, `floods_island`, `destroy_flags`, `respawn_trigger`), `DataEnums` has `ChainFamily.STORM`, `LayoutRule.DUNE_KEY`, `Terrain.DUNE` (walkable, drawn), `TerrainFeature.DUNE_RIDGE` and `RespawnTrigger.HURRICANE`, `CreatureData.BossKind.WEATHER` with `boss_weather_id`, and `PoiData.Feature.STORM_SHELTER`. None of them is read today.

What the game already does that this change leans on:
- The sky (`WorldSky`, `WeatherCycle`) warns a weather (`warn_weather`: `pending`, `pending_in_s`), starts it, counts its `current_left_s` down and follows it with `followed_by_weather_id`. The host sends `weather`, `weather_left_s`, `pending` and `pending_in_s` to every client in the sky's state, a joiner included, and a client counts them down between messages. A weather is one data file in `resources/weather/` (the catalog lists the folder).
- A squall puts out fires (`fire_extinguish_s`, `Fire._rained_out`), sends patrols home (`patrols_in_port`), soaks players (`rain`), and its end lays again every pick-up whose respawn is `SQUALL` (`SandbarIsland._refill`).
- The final bar's flood (`TideKeeper` flood mode) already turns land to shallows by rings (`rings_of`, Chebyshev distance to the built water), puts out fires there and keeps creatures' grids in step.
- The shovel-oar's pit (`hueco`, la-pala) shades its cell on every peer through `GridTerrain.structure_shade`; a roofed cell (`GridTerrain.shaded`, from a POI's `shade_tiles` or a hut glyph) keeps rain off.
- The raft's jobs (mends and fittings) are recipes chosen at its work point, fed and worked by anyone, with the raft's state sent by the host (`Raft.receive_state`).
- A structure is taken down on the host with a puff of dust (`CoopSession.show_kill`) and `queue_free`; the session's spawner removes every client's copy.

`docs/ISLANDS.md` §7 describes the storm key and the hurricane night; `docs/BESTIARY.md` "Weather as a threat" names the hurricane as a boss with no body.

## Goals / Non-Goals

**Goals:**
- A generated storm key, valid for any run seed, offered at island 5 beside the reef.
- The hurricane as the island's boss: warned at the landing, survived by sheltering, the same storm on every peer and for a joiner, and winnable alone.
- A storm that changes what the party does: get the raft tied, get under a roof or into the sand, wait it out, gather what it throws up.
- Bands held with the storm key always taken.

**Non-Goals:**
- Lightning, flying debris that strikes, a storm that follows the party to sea (`docs/ISLANDS.md` lists them as ideas; each is a change of its own).
- A hurricane anywhere but the storm key, or rolled by chance.
- Wind on items lying on the ground beyond what the surge takes (things blown across the island would need a sim of their own).
- The shipwreck reef (built elsewhere; it joins island 5's pool with one line).
- A quest for the family (no thread has one planned; Rosita is a voice of the island).

## Reference games

- **Don't Starve: Shipwrecked**, wiki "Hurricane Season": a season that builds with gusts and rain, peaks in storms that knock the player around, and then calms. **Borrowed:** a storm with a long, told build-up, a peak that changes how the player moves, and a calm after it in which the sea opens. **Rejected:** a whole season (ours is one night on one island, a boss), lightning strikes and the tree-felling gusts.
- **Don't Starve: Shipwrecked**, wiki "Wind" (strong winds): wind slows a player walking into it and speeds one walking with it, and blows light items about. **Borrowed:** the push added to the player's own walk, so walking into it is slower and with it faster. **Rejected:** items blowing about (Non-Goals) and windproof gear.
- **Don't Starve Together**, wiki "Sandstorm": a storm that darkens and slows the open desert, with shelter as the answer. **Borrowed:** shelter as the counter rather than gear. **Rejected:** the goggles.
- **DCSS**, `spl-vortex.cc` (`WindSystem`, `_airtight`): the polar vortex's wind reaches only cells open to it; walls make a lee. **Borrowed:** the hurricane reaches a player only where the sky is open: a roof or a pit is the lee. **Changed:** our lee is a cell rule (roofed or a dry pit), not a flow around walls, so every peer can read it from the synced ground with no flow field.
- **Shattered Pixel Dungeon**, `actors/blobs/StormCloud.java` (`evolve`): a storm cloud turns the floor under it to water and puts out fire there. **Borrowed:** the surge's flooded cells are water to every rule and a fire on them goes out.
- **Shattered Pixel Dungeon**, `items/wands/WandOfBlastWave.java` (`throwChar`): a push stops at the first blocked cell and does not move a rooted character. **Borrowed:** the wind's push goes through the body's own collision, so walls stop it, and it skips a downed, captive or dragged body. **Rejected:** collision damage (the harm is the exposure).
- **Brogue CE**, `Globals.c` (`FLOOD_TRAP`, `DF_FLOOD`, `FLOOD_WATER_SHALLOW`: "knee-deep water drains slowly"): flood water that rises over the floor and drains back. **Borrowed:** the surge rises by rings and goes back down, the ground being what it was. 
- **Brogue CE**, `Time.c` (`applyGradualTileEffectsToCreature`): deep water makes the player drop an item that floats away. **Rejected** for what a player carries (the surge never takes from a pack); **borrowed** for things lying on a flooded cell, which the water takes.

## Decisions

### D1. The hurricane is a weather, the island's boss is its proxy

`weather/huracan.tres` is a `WeatherData` state like the squall: trigger `SCRIPTED` (never in the phase roll, never from the pressure), `is_storm`, warning 150 s, duration 240 s, followed by the trade wind (`brisa`, 180 s, which fills a sail), a dark tint, rain, fires out at once (`fire_extinguish_s` 0), patrols in port, no direct sun, morale −15 at the start, and the fields made for it: `wind_push` (−1, 0) tiles a second, `exposed_damage_per_s` 0.5, `water_rise_tiles` 3, `water_rise_s` 120, `respawn_trigger` HURRICANE (`floods_island`, "all land becomes shallows", stays off: the surge takes three rings, D4). The storm key's chain names `el_ciclon` as its boss; `creatures/el_ciclon.tres` is a `BossKind.WEATHER` creature with `boss_weather_id = huracan` and no body (never spawned: the spawner skips a weather boss). Why a weather and not a creature: the sky already syncs a warned and a running weather to every peer and to a joiner, counts it down on clients and stops the phase rolls while one is warned or running; a hurricane built on it needs no new message. The numbers the weather fields do not hold (the surge's fall, the refill's factor, the tie, the smash, the hand pit) live in `hurricane_tuning.tres` (`HurricaneTuning`).

### D2. Who warns it

`HurricaneKeeper`, a session child the island furnishes when its chain's boss is a weather boss (the storm key only), warns the hurricane on the host as the party's island is furnished (the landing): `WeatherCycle.warn_weather(huracan)`. It also sets the run flags `huracan_avisado` at the warning and `huracan_paso` when the trade wind comes in (run flags mirror to clients; Rosita's talk reads them), and does the host's work at the storm's start and end (D7, D8, D10). A squall running at the landing blows on under the warning and gives way to the hurricane when it comes in (a pending weather already holds the running one's clock, `WeatherCycle.advance`). A restart of the island furnishes it again, so the hurricane comes again. The keeper goes with the island's other furniture at the crossing.

### D3. The pressure rests through it

`WeatherCycle._advance_pressure` skips while the current weather `is_storm` (it skipped only the squall), and `_start` rests the pressure for any storm (it rested only the squall). With the squall the only storm until now this changes nothing for any other island; on the storm key no squall can come during the warning (a pending weather stops the pressure already), the storm or the 180 s of open sky after it.

### D4. The surge is read, not sent

`TideKeeper` gains a surge mode on the storm key: the level of the sea (0 to 3 rings) is a pure function of the hurricane's elapsed time, `HurricaneTuning.surge_level(elapsed)`: ring 1 at 40 s, 2 at 80 s, 3 at 120 s, then down: 2 at 180 s, 1 at 210 s, 0 at 240 s (the end). Every peer reads the elapsed time from its synced weather (`duration_s − current_left_s` while the hurricane blows) and puts its live ground at that level: a land cell whose ring (`rings_of`, from las-noventa-millas) is at or under the level reads as shallows; one above it that was under goes back to its built ground. While the level is above 0 the tide band is under water whatever the day's tide; at 0 the band follows the tide again. The host, at each rise, puts out a lit fire on the newly flooded cells (`_douse`), takes away every pick-up lying there (freed; the spawner removes it on every client) and moves a creature off a cell it cannot use (`_unstick`). Why read rather than sent like the final bar's flood: the hurricane's clock is already on every peer (the sky's state) and a joiner gets it in its join state; a second clock would only drift from it. The final bar floods on the island's own clock because its time limit is the island's, not a weather's.

### D5. The wind

`StormExposure.push(climate, terrain, cell, out_in_it)` (pure, static) is the weather's `wind_push` in tiles a second when the body is exposed, else zero; WorldSky writes the push and the harm rate into the `ClimateState` with the rest of the weather, so only the hurricane pushes. A body is out in it (`PlayerBody.storm_out_in_it`) unless it is downed (and so dragged), a captive, taken, dead, gone or riding a crossing; it is exposed when it is out in it and its cell shelters nobody (D6). `PlayerBody.advance` adds it to the movement step's velocity before it moves, on whichever peer simulates the body: the host for every body, and a client for its own predicted player. The client reads the same synced weather, the same layout roofs and the same synced pits, so its prediction stays with the host's. The push goes through the body's own collision (`_move`), so a wall stops it; water does not (a player's own walk can wade in too), so a player out in the open drifts west and, given time, into the lee water, where the push goes on and a swimmer (3 tiles a second) still makes headway east at 2. The push is not scaled by the player's speed (the wind does not tire). At 1 tile a second against a walk of 4: east 3, west 5, standing 1 west.

### D6. Shelter: a roof or a dry pit

`GridTerrain.is_sheltered(cell)`: a roofed cell (`shaded`), or a cell a pit shades (`structure_shade`) whose ground is not water on the live grid (a pit the surge has reached shelters no one). The family's house is a standing POI with `shade_tiles` 1 (a 3×3 roofed room) whose anchor is at least 5 tiles from the water, so every roofed cell is at least 4 tiles from it, beyond the surge. The painter keeps the dune at least 4 tiles from the water (D11), so a pit dug in the dune stays dry. A pit on the beach is the player's gamble: it shelters until the sea reaches it. Shelter stops both the wind and the harm.

### D7. The harm

The host gives each body's meters the weather's harm rate when the body is exposed (`MeterContext.storm_harm_per_s` from `StormExposure.harm_per_s`, the same rule as the wind), else 0; `SurvivalMeters` takes `exposed_damage_per_s` × delta from health while it is set, with the cause `hurricane` (`DeathCause` gains it, label "el ciclón"), and the death lines, one-liners and notice name it. At 0.5 a second: 30 s in the open cost 15, a whole storm in the open from full health kills (120). Rosita takes no harm (NPCs have no health from the weather).

### D8. What breaks when it comes in

At the hurricane's start the host:
- **Fires:** nothing new: `fire_extinguish_s` 0 puts out every lit fire on its first tick in the storm (`Fire._rained_out`), roofed or not. Simpler than a roof exception for fires, and a fire in a wooden house in a hurricane is no shelter's business.
- **Stills and catchers:** every `SolarStill` and `RainCatcher` in the session is taken away with the dust puff (`show_kill`, `queue_free`), what it held with it. Nothing is returned.
- **The raft (D9):** a tied raft loses 25 integrity (never below 5: a tied raft is never smashed); an untied one is smashed: freed with its fittings, its locker's stacks and 2 driftwood and 1 rope thrown on its cells (the surge may take them within 40 s), and the island puts a fresh build site where it stood, as after a launch. Boats of other routes and build sites in progress are left alone (the storm key's routes are the raft, the sail and Papo's boat, which is a wreck already).
- Things lying on the ground stay where they are, unless the surge reaches them (D4).

### D9. Tying the raft down is a raft job

`raft_amarrar.tres`: "Amarrar la balsa", 2 rope, 3 s of work, a new recipe output kind `VESSEL_TIE` (appended to `RecipeData.OutputKind`, so every saved kind keeps its number). The raft offers it at its work point only on an island whose hurricane has not come in yet (the keeper says so) and only while it is not tied; anyone can feed and work it, as a mend. When it is done the host sets `Raft.tied`, which travels in the raft's state (`receive_state`, `send_state_to` for a joiner). A tied raft stays tied until it sails. The tie closes `HurricaneKeeper.TIE_CLOSE_S` (2 s) before the storm comes in, and a tie finished after the close holds nothing: each client counts the warning down on its own sky, so the tied state has reached every client before the storm does, and no client sees a raft smashed that its host kept. Why a job rather than a new hold at the raft: the raft's own hold launches it, a second hold on the same body would fight it for the prompt, and the job already has the feeding, the sharing, the sync and the run bot's mend logic.

### D10. The sea is closed until it passes

`IslandRoutes` refuses a launch, a hail and a boarding on the host while the island's hurricane is warned or blowing, with the reason `sea_closed` ("La mar 'tá muy picá. Hasta que no pase el ciclón no sale na'."), spending nothing; every peer's route prompt shows it while it holds. Nothing else about the routes changes: once the trade wind blows, the raft and the sail launch as anywhere, and the trade wind fills the sail.

### D11. The painter

`DuneKeyPainter` (`LayoutRule.DUNE_KEY` in `IslandGenerator.PAINTERS`): the reef's land (`ReefRingPainter.land_of` with the chain's numbers, no extra) on a tall grid (64×104) makes a long, low key; the windward coast is the east one (the lee is west, as the wind blows west). Bands by integer distance from the water, as la-piedra paints its cliffs: the east coast's land within 3–4 cells of the water is beach, the next 2–3 cells dune (a ridge along the key), a beach rim 1–2 cells deep everywhere else round the coast (the lee shore and the key's ends), the rest scrub. Shallows 2–3 wide, then deep. A dune cell is never within 4 tiles of the water (the windward beach is at least 3 deep and the dune starts behind it; a cell that would break the rule turns to scrub). Accepted like every island (walk times, attempts, the fallback). Measured on 200 seeds at index 5: 203 attempts, no fallback, 1,501–1,900 land cells; the house, the grove, the wreck field and the flotsam stand on all 200, the sea-grape tree on 44 and Papo's wreck route rolls on 53. The house's loot lies within 3 tiles of its anchor (`within_tiles` 3, as the keeper's house): within 1, the 3×3 roof and the standing anchor left no free cell and the generation failed.

### D12. The chain and its POIs

`storm_family` (family STORM, `layout_rule` DUNE_KEY, late band, `boss_id` el_ciclon), the same island at any index (no growth row, no shape deal). POIs:
- `casa_de_la_familia` (signature, stands, `shade_tiles` 1, `rows_behind` 3, `anchor_min_water_tiles` 5, on scrub on the lee side, features STORM_SHELTER, SHADE, BED): 2 rain cups and 2 coconuts the family shares, laid again each dawn; Rosita stands at its door.
- `casuarinas` (on scrub): 2 hardwood and 3 dry grass, laid again after a squall.
- `campo_de_restos` (on the windward beach, the wreck field): 3 driftwood, 1 rope, 1 inner tube, respawn HURRICANE (laid again when it passes, at three times their count).
- The reef's `flotsam_line` on the beach (the solar charger's page, from island 3, while Yunior travels). The reef's empty raft (`balsa_vacia`) cannot stand here: its anchor is rock, which the key has none of, and giving it beach would move every reef's layout. The pages that lie beside it on a reef (the caulking recipe, Ramón's son's photo from island 4, Yunior's uncle's watch from island 4 while he travels) get a second row each in `found_pages.tres` on `campo_de_restos`; rows of one item share its islands and one load lays an item once (`FoundPages.due`), so nothing doubles and a path of mangrove, lighthouse or rock, and the storm key still finds all three by island 5.
- 6 driftwood on the windward beach, back after a squall.
- Routes: the raft and the sail always; the wreck route (Papo's boat) rolled at half. No palm grove, no fresh water other than the house's cups and the rain.

### D13. After it passes

When the trade wind comes in, the host lays again every pick-up whose respawn is `SQUALL` (as a squall's end does: the hurricane is a storm too, and its rain filled what the squall's would) and every one whose respawn is `HURRICANE` at three times its laid count: one taken is laid anew at that count, one still lying is topped up to it. On the storm key that is 9 driftwood, 3 rope and 3 tubes on the wreck field, enough with the beach's driftwood for a lone player to build a new raft if theirs was smashed. `SandbarIsland._on_weather_changed` reads the end of any storm whose `respawn_trigger` it knows, not only the squall's.

### D14. The family

Rosita (`npcs/rosita.tres`, a spawn rule naming `storm_family` and `casa_de_la_familia`, standing on the house's door cell), the grandmother of a Cuban family that stayed on the key in 2015 and never left (they fish, they mend nets, a grandson went on to Miami and sends nothing). Her talk (`dialogue/rosita_talk.tres`) picks its lines by the run flags and the weather: before the storm she warns it, says to get into her house or dig into the dune and to tie the raft down; during it she calls the party in; after it she talks of the family and the key. No quest, no trade, no real people, no invented quotes. Her look is a slot look in the existing NPC art (an old woman in a house dress and a scarf); no new sheet.

### D15. The telling

`HurricaneWatch` (a HUD piece, local, like the final bar's `FloodWatch`): this peer's player says a line when the hurricane is warned (at the landing), when it comes in and when it passes; the weather window reads "Ciclón m:ss" while it is warned (after the squall forecast, before the norte), and the weather's own name, "Ciclón", while it blows. `StormBar` draws BossBar's bar under the top rows while it blows: "El ciclón", the share of its time left, and under it the sea's way: "Sube el mar: lejos de la orilla" until the surge starts to fall at 180 s, then "Baja el mar... aguanta" (`HurricaneTuning.sea_rising`). A refused launch shows the rough-sea line. Drawing only.

### D16. The fork

`journey.tres` stop 5 holds `reef_traps` and `storm_family`, weights 1 and 1, two offered (with two in the pool `offers` deals both at any seed; seed 0 keeps the reef first). The shipwreck reef is built elsewhere (the owner moved it out of this thread on 2026-12-14) and joins the same stop with one more option and the same `offered`; the tests here read island 5's pool for the storm key, never an exact list, so a third chain breaks nothing. The tiger's spawn rule names the reef family at island 5, so it never comes to the storm key; the storm key's boss is the hurricane. Island 6 stays the final bar. `IslandShapes` deals the reef's shape card at island 5 as before (the storm key takes none).

### D17. The run bot

`RunBot` reads the island's `HurricaneKeeper` while the sea is closed. The careful bot (the attentive policy: the careful and veteran lanes) ties the raft first thing while the ties are open, with 2 rope carried or fetched (one bot at a time, through the same job as a mend), sets no still while the hurricane is warned or blowing (it would be taken), and sets out for shelter when the storm is nearer than its walk to the nearest roof plus 20 s, or 40 s at the latest: the family's roof, or, when the roof is farther than the time left, a pit by hand on the nearest dune cell with no water within 3 tiles (12 s, 10 energy). The novice and the rusher make for the nearest roof only once it blows, at a run (they go when they see it come). In shelter every bot stands still and eats and drinks only what it carries, where it stands. When the trade wind comes in it goes on as on any island: a tied raft is mended, a smashed one built again from the wreck field and the beach. Its walk aims each stride at the next waypoint less the wind's push, so the push does not hold it a few pixels short of a waypoint (it did: a scaled stride and the push cancelled). The lanes read the storm key with `--heading=storm_family+main` and the reef with `--heading=main`.

### D18. The hand-dug pit

`hueco_a_mano.tres` ("Hueco a mano"): a ground recipe with no tool and nothing in hand (a new `RecipeData.ground_bare_hands`: offered only to an empty hand, and sorted with the recipes that ask something of the hand), on beach or dune, 12 s, 10 energy, prompt "[E] Cavar Hueco a mano", making the same pit as the shovel's: its scene `structures/hueco_a_mano.tscn` is a pit node with the shovel pit's own script (`hueco.gd`), so the shade, the hiding, the stash and the shelter are the same code. (A `RecipeData.structure_id` field was planned; a scene of its own needs no new field.) A new `RecipeData.only_in_weather` (ids) offers a recipe only while one of those weathers is warned or blowing (the player's `ClimateState` gains `pending_weather_id`, written by the sky with the rest of the weather); the hand pit lists `huracan`. Data, not code: a later storm that wants pits lists itself.

### D19. Co-op and the joiner

Everything a peer needs comes from state it already gets: the weather (sky state: the warning, the storm and the time left), the pits (spawned structures that shade on every peer), the roofs (the layout), the flags (run flags), the raft's tie (the raft's state, one new field). The surge and the wind are read on each peer from those. No new RPC; one new field in the raft's state. The harm, the destruction, the refill and the refusal are host work whose results reach clients the usual way.

### D20. Solo

The lone player is warned at the landing, hears Rosita, ties the raft alone (the job), walks to the house or digs a pit alone, and waits the storm out; the harm and the wind are the same; nothing needs a teammate. The solo test walks it through the shell.

### D21. The album and the libreta

Every creature kind has a sight line (the album) and a handwritten apunte (the libreta), and the hurricane is a creature kind (`el_ciclon`, a weather boss) with no body, so the album's "within sight" and the apuntes' "watched unseen" cannot reach it. Calls: the album sees it the first time ever it blows on the player's island (from shelter too: nobody misses a hurricane), with its own sight line; the libreta writes it after the table's 10 s of watching it, still or crouched, from a sheltered cell (a roof or a dry pit), never from the open (out there the player is fighting the wind, not taking notes). The keeper carries the chain's `boss_id` so both read the kind without naming the storm key. The album's own sources (el-album: SPD `journal/Bestiary.java` `setSeen`, Brogue CE `Monsters.c` `monsterDetails`, DCSS `describe.cc` `get_monster_db_desc`, DST wiki "Scrapbook") all keep monsters met in person; none keeps a weather, so seeing it when it blows and writing it from shelter are ours.

## Numbers

| What | Value | Why |
|---|---|---|
| Warning | 150 s from the landing | Long enough to find 2 rope (4 lie on the key), tie the raft (3 s) and reach the house from the far end (28 s) or dig a pit (12 s); the squall's 60 s would make it a race nobody wins blind. |
| Storm | 240 s | Four minutes of dark: long enough to feel the night, short against a 40–60 minute run. |
| Trade wind after | 180 s | The squall's, so the sail works the same. |
| Wind | 1 tile/s west | A quarter of a walk: you can fight it, but standing still you lose the island in half a minute. |
| Harm | 0.5 health/s exposed | 30 s out costs 15; the whole storm out (120) kills from full. |
| Surge | rings 1–3 at 40/80/120 s, down at 180/210/240 s | "Water rises 3 tiles over 2 minutes" (`docs/ISLANDS.md` §7); the fall mirrors it faster. |
| Tied raft | −25 integrity, floor 5 | Tying is worth it, not free. |
| Smashed raft | 2 driftwood + 1 rope left | Something to start again with. |
| Wreck field | ×3 after it | The storm throws up what it took. |
| Hand pit | 12 s, 10 energy | Slower than the shovel (8 s, 5) but within anyone's reach. |
| Least stay | about 390 s | Warning plus storm; the sail wants the 180 s after. |

## Risks / Trade-offs

- **A party that ignores every warning loses its raft and a lot of health.** That is the boss. Rosita, the landing line, the window's countdown and the refused launch all say it; the wreck field gives a raft back.
- **The client's prediction under the wind.** It adds the same push from the same synced inputs; the movement sync's reconciliation covers the rest. The net test checks it.
- **Island 5 offers two now, so a run meets the tiger half as often.** The tiger stays on its reef; bands decide whether the storm key path is too easy without it (tune the harm or the warning, not the tiger).
- **A squall at the landing** blows on under the warning (D2): its end refill is then the hurricane's. Rare and harmless.
- **The surge reads the weather's time left**, which a client counts down between host messages: a cell may flood a fraction of a second apart on two peers. The same as every other weather-timed drawing.

## Bands

Measured 2026-12-14 in a frozen tree of this change with the run bot's storm rules (049d801a, on the rocky key, the final bar and main 0018651c). G = `--heading=storm_family+main` (island 5 is the storm key), M = `--heading=main` (island 5 is the reef); the same seeds on both, compared seed by seed with a sign test on the seeds whose result differs. Careful = attentive with `--sight=11`.

| Lane | Storm key (G) | Reef (M) | Only G / only M | p | Band |
|---|---|---|---|---|---|
| Careful, solo, seeds 1–40 | 20/40 (50%) | 26/40 (65%) | 2 / 8 | 0.11 | 35–55% |
| No still (`--water=0`), solo, seeds 1–40 | 20/40 | 19/40 | 5 / 4 | 1.00 | — |
| Veteran (`--meta=0`), solo, seeds 1–40 | 23/40 (58%) | 26/40 (65%) | 3 / 6 | 0.51 | ≤ 65% |
| Careful, four, seeds 1–20 | 9/20 | 9/20 | 2 / 2 | 1.00 | — |
| Novice, solo, seeds 1–20 | 0/20 | — | — | — | ≤ 15% |

- The storm key's path is inside every band. The careful lane's gap to the reef (six seeds) is not beyond chance (p 0.11) and does not show in the no-still, veteran or four-player lanes, so neither the harm nor the warning is tuned.
- Where G's careful runs end: 14 of its 20 losses are thirst (2 on the storm key itself, after stays of 815 and 830 s through the hurricane; 6 on the bar; the rest on islands 1 to 4), 5 are drownings on the last crossing from the bar, 1 a raid crab. No careful run died to the hurricane (before the bot's storm rules, 3 of seeds 1–4 did).
- The reef path's careful lane (65%) is over its band as much as before this change: main's own level since the el-recado bot (#238), left for the next difficulty pass.
