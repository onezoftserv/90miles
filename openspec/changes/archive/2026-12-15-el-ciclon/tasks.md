# Tasks

## 1. The hurricane in the sky

- [x] 1.1 `weather/huracan.tres` (trigger SCRIPTED, is_storm, warning 150 s, 240 s, followed by `brisa`, dark tint, rain, `fire_extinguish_s` 0, patrols in port, no direct sun, morale −15, `wind_push` (−1, 0), `exposed_damage_per_s` 0.5, `water_rise_tiles` 3, `water_rise_s` 120, `respawn_trigger` HURRICANE) and `HurricaneTuning` + `hurricane_tuning.tres` (surge times, refill factor 3, tie damage 25 and floor 5, smash leftovers, hand pit numbers, lines and hints, Spanish and English); verify: `test_el_ciclon.gd` reads both and the catalog lists the weather
- [x] 1.2 `WeatherCycle`: the pressure skips while any storm blows and rests when any storm starts (D3); verify: the existing squall-pressure tests pass and a new case shows the hurricane resting it
- [x] 1.3 `creatures/el_ciclon.tres` (BossKind.WEATHER, `boss_weather_id` huracan) and the spawner skipping a weather boss; verify: a unit case spawns the storm key's creatures and finds no body for the boss

## 2. The storm key

- [x] 2.1 `DuneKeyPainter` in `IslandGenerator.PAINTERS` (windward east beach 3–4, dune 2–3 behind it never within 4 of the water, lee beach 1–2, scrub, shallows 2–3); verify: `test_el_ciclon.gd` paints seeds 1, 2, 3, 7, 14, 40 with no failure and checks the bands
- [x] 2.2 POIs `casa_de_la_familia` (stands, shade 1, rows behind 3, anchor 5 from water, cups and coconuts DAILY), `casuarinas`, `campo_de_restos` (respawn HURRICANE) and chain `storm_family` (64×104, land 1,500–1,900, routes raft, tarp_sail, wreck 0.5, boss el_ciclon, flotsam_line, 6 driftwood) and `found_pages.tres` rows on `campo_de_restos` for the caulking recipe, the son's photo and the uncle's watch; verify: the contents test over the six seeds and the pages on a path with no reef; 200 seeds by hand with no fallback, recorded in design.md
- [x] 2.3 Island 5 fork: `journey.tres` stop 5 = reef_traps | storm_family (1, 1); verify: `test_journey`/`test_los_rumbos` read the new stop, the island 5 offers over seeds 0–300, and the tiger's rule never fires on the storm key
- [x] 2.4 Art: the house (48×48), the grove (48×48), the wreck field (48×32) as own-work sheets in the art fixes folder, built into `game/assets/art`, licence blocks in both licence files; verify: the art checks and art unit tests pass, and the house draws over its roofed cells

## 3. The storm's rules

- [x] 3.1 `HurricaneKeeper`: warns at the landing on the host, sets `huracan_avisado` / `huracan_paso`, starts and ends the storm's host work; furnished by the island when the chain's boss is a weather boss; verify: the solo test lands and sees the warning at 0 s, the storm at 150 s and the trade wind at 390 s
- [x] 3.2 `GridTerrain.is_sheltered` (roof, or a pit not under water) and `StormExposure.push` (the climate carries the weather's push and harm), added in `PlayerBody.advance` on the host and in the owner's prediction; verify: unit cases for the push (east 3, west 5, standing 1 west, none in a pit, none when downed) and the net test's prediction check
- [x] 3.3 The harm: the meters' context flag and rate, `DeathCause` `hurricane` ("el ciclón"), death lines, one-liners and notice; verify: solo 60 s in the open costs 30 with cause `hurricane`; in and out of the house costs only the open seconds
- [x] 3.4 The surge in `TideKeeper` (level from the weather's elapsed time, rings up and down, the band under water while it stands, host douse, sweep and unstick); verify: solo at 120 s every land cell within 3 of the water is shallows and a fire there is out; at the end each is its own ground; a pick-up on ring 1 is gone on host and client
- [x] 3.5 What breaks at the start: stills and catchers taken away, the raft smashed or, tied, damaged (floor 5), the locker's stacks and 2 driftwood + 1 rope left, a fresh build site; verify: the solo test with a tied and an untied raft and a still
- [x] 3.6 The tie: `RecipeData.OutputKind.VESSEL_TIE` (appended), `raft_amarrar.tres` (2 rope, 3 s), offered only before the storm comes in and while untied, `Raft.tied` in the raft's state for clients and joiners; verify: solo ties through the job; a client sees the tie; the job is not offered on a reef
- [x] 3.7 The sea closed: `IslandRoutes` refuses launch, hail and boarding while the hurricane is warned or blowing (reason `sea_closed`), every peer's prompt says so; verify: solo launch refused at 30 s, raft unchanged, sails after the storm
- [x] 3.8 After it: `SandbarIsland` refills SQUALL pick-ups at the end of any storm and HURRICANE pick-ups at three times their count (top-up or new); verify: the wreck field holds 9 driftwood, 3 rope, 3 tubes after the storm
- [x] 3.9 The hand-dug pit: `RecipeData.only_in_weather` and `ground_bare_hands`, `hueco_a_mano.tres` and its scene `hueco_a_mano.tscn` (the shovel pit's script; beach or dune, no tool, nothing in hand, 12 s, 10 energy, "[E] Cavar Hueco a mano"); verify: solo digs one while warned; none offered on the sandbar or after the storm

## 4. The family and the telling

- [x] 4.1 Rosita: `npcs/rosita.tres`, her spawn rule (storm_family, casa_de_la_familia, the door cell), `dialogue/rosita_talk.tres` by flags and weather, a slot look; verify: solo talks before the storm and hears the warning; her lines pass the speech checks (Spanish and English, no digits, four rows, contractions)
- [x] 4.2 `HurricaneWatch` (lines at the warning, start and end; "Ciclón m:ss" in the weather window while warned) and `StormBar` ("El ciclón", share of time left); verify: solo HUD at 30 s reads "Ciclón 2:00" and said the warning once; 60 s into the storm the bar is three quarters full
- [x] 4.3 The rough-sea line on a refused launch in the route prompt; verify: the solo test reads it

## 5. The run bot and the checks

- [x] 5.1 Bot: tie the raft when it has or can get 2 rope, walk to the house or dig by hand, wait out the storm, rebuild a smashed raft; `--heading=storm_family+main`; verify: a storm-key heading run of seeds 1–10 crosses island 5 alive on most seeds and `test_run_bot.gd` passes (re-pin if the fork moves its seed)
- [x] 5.2 `test_el_ciclon_solo.gd` (1 player, offline, through the shell: the warning and Rosita, a hand-dug pit, the push, the harm, the surge, a tied and an untied raft, the refused launch, the aftermath, the house) and `test_el_ciclon_net.gd` (host and client: the same storm and surge, a client's push predicted, the harm on the host, the tie seen, a joiner mid-storm); verify: both pass
- [x] 5.3 Bands: seeds 1–40 solo (careful, no-still, veteran, novice) and 1–20 four with `--heading=storm_family+main` and `--heading=main`; record in design.md, tune the harm or the warning if out of band
- [x] 5.4 Docs: `docs/ISLANDS.md` §7 "Built as", `docs/BESTIARY.md` hurricane row, `docs/GAME_DESIGN.md` hurricane row, `TASKS.md`; verify: they name what shipped
- [x] 5.5 Import twice, smoke run, the affected unit tests and `openspec validate el-ciclon`; verify: all clean
- [x] 5.6 The hurricane in the album and the libreta (D21): a sight line, an apunte, seen when it blows, written from shelter; the raft's hint dropped (the raft needs none); the solo recipe check re-pinned for the hand pit and the tie; verify: `test_apuntes`, `test_el_album`, `test_crafting_solo`, `test_rutas_claras` and `test_el_ciclon_solo` pass

## Workflow follow-up

- Archive after merge with `/opsx:archive el-ciclon`.
