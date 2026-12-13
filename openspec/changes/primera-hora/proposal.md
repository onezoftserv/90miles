# Proposal: primera-hora

## Why

The 2026-12-12 harsh review played the first hour and found the game saying things that are not true, or punishing the player for doing what it said:

- The goal row asks for wood ("Arma la balsa: 0/6 madera") while the raft site's first stage wants the tubes and a rope, so first-timers walk off for wood the stage does not take (finding F10).
- "Zarpar" by day, with the prompt's warning on screen, is a one-press trap: the boat skips its horizon warning, docks on the nearest loop point and lands soldiers faster than a run (F9). Brogue and DCSS ask before a known-deadly step.
- The boat's first-sighting line says "Agáchate y no respires", but by day the boat never sees a player on land; it watches the water and smoke. Players learn to crouch on open sand, a rule that fails at night (F8).
- The soldier's hint says "Corre más que él", but he chases at 6.5 tiles/s against a run of 6, and he reads tracks (systems finding 8).
- The vigilance clock runs while the row says "Espera la noche pa' zarpar", so a party that waits as told is swept and captured (F3). The second level's call, "Toda salida al mar será interceptada", is false: a launch out of the light still leaves.

## What Changes

- The goal row on a staged site follows the stage being worked, from the same missing items the site's prompt names.
- A launch a patrol boat would see is a warning on the first press ("Si zarpas ahora, te ve la lancha y viene." or, in the light, "Con la luz encima te ven y vienen. Espera."). A second press within 6 s is the launch it sees, with the spot as before. Nothing is spent either way.
- The boat's first lesson: "La lancha. De día vigila el agua: ni nades ni hagas humo."
- The soldier's hint: "No le ganas corriendo: piérdete de vista, métete en el agua o vete lejos antes de esconderte, que te sigue el rastro."
- The vigilance stay clock holds while a launch from the raft would wait for the dark (`LaunchSight.waits_for_dark`, the rule the row and the prompt already read). It counts at night and in a squall.
- The second level's call announces the search it brings: "Se procederá a registrar la costa."

## Solo

Works with exactly 1 player, offline: `test_primera_hora.gd` plays the sandbar through the shell (the row by stage, the two presses by day, the warning in the light, the stay clock by day, at night and in a squall, and the texts).

## Capabilities

- Modified: `ui-shell` ("Objective while building the raft"), `guardacostas-stealth` ("A seen launch is a spot", "Vigilance rises with the stay", "Telling the player the watch has tightened").
- Added: `guardacostas-stealth` ("The guard's lessons tell the real rules").

## Impact

- Code: `objective.gd`, `island_routes.gd`, `route_refusal.gd`, `launch_sight.gd`, `creature_spawner.gd`.
- Content: `hud_text.tres` (two refusal lines), `patrol_boat.tres` (first lesson, level-2 call), `shore_soldier.tres` (hint).
- Tests: `test_primera_hora.gd` (new); `test_objective.gd`, `test_launch_spot_solo.gd`, `test_launch_net.gd`, `test_fishing_boat_route_solo.gd`, `test_la_vigilancia_solo.gd`, `test_rutas_claras.gd` follow the new rules.
