> v2. The second of the ten changes of the challenges (`docs/v2/README.md` has the order). After `las-medidas`, which it is a file of, and after `soltar-no-es-llevar`, whose rule it borrows. If `veintiseis-palmas` is not in yet, its part of this (the hotel with no patrol and no hour) goes as a box in that change. Written on 2026-12-23 against main at `7106203d`; check the file names again before starting.

## Why

The guard fades as you go north: two islands of six have a boat on most trips, and from the third one on hardly any. Putting one on every island is the oldest idea of the plan, one line of data, and on its own it is a bore. A boat sees every raft that leaves by day, so more boats means more lying in the shade until dark. The bot tried it: the same landings, six minutes more of waiting.

So the medida has the other half of the country in it: there is a national operation, and there is no fuel for it. Once a day, by daylight, the boats run dry. The loudspeaker says at what time, because outages come with a schedule, and for two hours of the clock there is a launch adrift in the bay and nobody to see you go. The day stops being a wait and becomes an appointment: is the raft ready by half past four?

## What Changes

- **A patrol on nearly every island:** always on the mangrove, the reef, the rocky key, the lighthouse and the storm key, besides the first two, which always have one. The half-built hotel is a storm key and has its own. On the shipwreck, the last bar, the all-inclusive hotel of island 2 and the secret cay there is none; on the shipwreck and on the last island the row says why: the fuel does not stretch that far.
- **Once a day they run out.** At an hour between ten in the morning and three in the afternoon (on the first day later, between four and six, when a raft built in a hurry can be up), every boat of the island coughs for 20 seconds and stops where it is. For a minute (two hours of the clock) nobody afloat sees anything: not a launch, not a swimmer, not a fire. Then the fuel comes, and they clap.
- **You know the hour beforehand.** The loudspeaker says it at dawn and as you land, the strip of the day has it marked with a little drum, and the goal row counts what is left beside a can of fuel. It is the same hour for everybody with that run number.
- **Whoever is let go is not carried on.** When Rodríguez lets a party off it is on the same island: more arrests would mean more free rides.
- **Whoever is lying down waiting for the dark** gets up when the engine dies, and so does whoever lay down for a siesta with the raft already built.
- **Caridad's pupil has been transferred**: one line of hers changes for the length of these trips, because the launch does come round her cay.
- **Solo:** all of it, offline. The hour is worked out from the run's number and the clock, and nothing is asked of a second person.

## Capabilities

### Modified Capabilities

- `medidas`: ADDED "Operativo nacional", "The day's fuel", "The hour is told".

## Impact

- New: `game/resources/medidas/operativo.tres`, `game/scripts/stealth/combustible.gd` (the hour and the tank: a pure function of the run's number, the day and the clock), `game/resources/combustible_tuning.tres` and its class, two sounds (an engine that coughs, a handful of people clapping), two drawings for the window (a fuel drum lying down for the strip, the game's can of fuel for the goal row) and the crews of a dry patrol boat and a dry jet-ski (`docs/v2/art/operativo-nacional.md`).
- Changed: `scripts/ai/patrol_route.gd` (one state more: a boat with a dry tank) and the four that read its states (`scripts/stealth/patrol_view.gd`, `scripts/audio/patrol_swell.gd`, `scripts/world/chapuzon.gd`, the danger music), `scripts/stealth/launch_sight.gd` (`seen_in`: nobody sees), `scripts/ai/creature_spawner.gd` (the clock of the stay holds), `scripts/stealth/patrol_forecast.gd` (Tania's), `scripts/ui/objective.gd`, `scenes/ui/day_strip_view.gd`, `scripts/world/rest_keeper.gd` (one end more to the wait and to the siesta), `scripts/run/run_kind.gd` (`carries_on`), `resources/dialogue/caridad_talk.tres` (one line), `scripts/routes/island_routes.gd` (the first press with a friend missing), `scenes/ui/interact_prompt.gd` (the hint), `scenes/ui/objective_row.gd` (its picture), `scenes/creatures/patrol_look.gd` (the three calls, the crew of a dry boat, its cough seen), `scripts/art/guardacostas_art.gd` and `scripts/data/patrol_data.gd` (the frames of a dry hull), `scripts/run/album_keeper.gd` (a dry boat is not the first one seen), `scripts/world/humareda.gd` (its row waits in the gap), `resources/hud_text.tres`, `tests/helpers/run_bot.gd`.
- Values over held files: the third spawn rule of `resources/creatures/patrol_boat.tres` (its chain families and its chance).
- A run without this medida changes in nothing.
- Documents: `docs/GAME_DESIGN.md` §9 and §14, `docs/ISLANDS.md`, `docs/CONTENT_MANIFEST.md`, `docs/JOKES.md`, `docs/v2/daily-seeds-challenges.md`.
- About 900 lines: 310 of code, 420 of tests, 170 of texts, data and documents. One pull request.
