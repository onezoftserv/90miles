# Proposal: la-moto

## Why

`docs/BESTIARY.md` #34 lists the jet-ski patrol (la moto) for the coast chain, by day, and `docs/CONTENT_MANIFEST.md` still has `jet_ski` unticked. Today the coast cay's only patrol is the launch, whose lap and searchlight make night the dangerous time; by day the water is safe once the launch has passed. The jet-ski gives the day its own threat at sea: a fast, loud boat on a short loop that hunts swimmers, so the bestiary's counter ("stay out of open water at midday") becomes a real choice.

## What Changes

- **A new patrol creature, `jet_ski` ("La moto").** Coast chain, 60 % of runs, rolled from its own dice. Speed 8 tiles/s, a 90 s loop (10 s horizon warning, 40 s lap, 3 tiles off the hull), no searchlight, spots a swimmer in open water within 10 tiles (2 s spot time), chases at its own speed and hauls the swimmer aboard, which is the capture (`la_captura` with Rodríguez, as the launch's haul). It has no squad, so on land it never spots anyone. A diver breaks its chase, as with the launch.
- **Day duty.** A patrol whose data names `active_phases` is on duty only in those phases; off duty it stays in port exactly as in a squall (out of sight, no light, sees no launch, no motor cue, not counted by Tania's forecast). The jet-ski works by day only.
- **Its own dice stream.** `PatrolData.dice_stream` names a patrol's own stream (run seed, island, name). The launch keeps the island's patrol stream, so adding the jet-ski never changes which launches a run gets or where they are.
- **A patrol may have no searchlight.** The content check asks for a cone and range only when `searchlight_phases` is not empty.
- **Its own hull.** `PatrolData.hull_frames` draws the patrol with its own sprite (two riders on a jet-ski) instead of the launch.
- **Its apunte** in the libreta (seen, chased, away), as the launch has.

## Solo

Every rule holds with one player, and the jet-ski is winnable alone: it is on a short loop, loud before it is in sight, sees nobody on land and loses a diver. `test_la_moto_solo.gd` drives one offline player through the real shell on the real coast cay (spotted and hauled; a dive breaks the chase; a whole lap on the beach unseen; in port all night).

## Capabilities

- Modified: `guardacostas-stealth` ("Patrol data").
- Added: `guardacostas-stealth` ("The jet-ski patrol", "A patrol on duty by phase").

## Impact

- Data: `game/resources/creatures/jet_ski.tres`, `PatrolData.dice_stream`, `PatrolData.hull_frames`, an apunte in `apuntes.tres`.
- Art: `tools/art/fixes/creatures/jet_ski.png` hand layer, `jet_ski` sheet in `creature_sheets.json`, `game/assets/art/creatures/jet_ski.png` and `jet_ski_frames.tres`.
- Code: `PatrolRoute.on_duty` (tick, `launch_seen`), `LaunchSight`, `PatrolForecast`, `PatrolCues`, `CreatureSpawner._patrol_dice` / `own_patrol_stream`, `PatrolLook` (own hull), `ContentValidator._check_patrol`.
- Docs: `docs/BESTIARY.md`, `docs/CONTENT_MANIFEST.md`, `TASKS.md`.
