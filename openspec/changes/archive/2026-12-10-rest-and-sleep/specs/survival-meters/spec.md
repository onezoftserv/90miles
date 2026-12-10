# Spec Delta

## ADDED Requirements

### Requirement: La siesta
A player SHALL be able to lie down for a siesta with the rest button, on the ground of any island, when the clock reads 12:00 to 15:00 (`rest_tuning.tres` `siesta_start_s`, `siesta_end_s`), they stand on land on a shaded cell, their thirst is not empty and they are alive, on their feet and not a captive. The host decides; a refusal changes nothing and tells that player why in one line. While the siesta lasts the body lies still and the host gives back `siesta_energy_per_s` (0.4) energy per second, never past the starving cap, and takes `siesta_thirst_per_s` (0.1) thirst per second on top of the ordinary drain. It ends at once when the player presses anything or their intent moves, runs or interacts; when they lose more than `hit_epsilon` (0.25) health in one host step; when thirst is empty; when the clock leaves the siesta hours; and when they are downed, captured or leave the island. Nothing about a siesta changes how fast time runs. It needs no teammate: one offline player takes a siesta alone.

#### Scenario: Solo siesta in shade
- **GIVEN** one offline player at 12:40 on a shaded beach cell with energy 20 and thirst 80
- **WHEN** they press rest and 30 s pass
- **THEN** they are still in a siesta, energy is 32 and thirst is 74 (3 from the shade's drain and 3 from the siesta)

#### Scenario: Refused in the sun
- **GIVEN** one offline player at 12:40 on an unshaded cell
- **WHEN** they press rest
- **THEN** they stay on their feet and read "Al sol no hay siesta: busca sombra."

#### Scenario: A hit ends it and a slow drain does not
- **GIVEN** one offline player in a siesta who is bleeding
- **WHEN** 5 s pass and then something takes 5 health at once
- **THEN** they are still resting after the 5 s and on their feet the step after the hit

#### Scenario: Three o'clock
- **GIVEN** one offline player in a siesta
- **WHEN** the clock reaches 15:00
- **THEN** they get up and read "Se acabó la siesta."

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell under the island's roof (the layout's hut cells), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, and with every other sleeper when a raid is warned or a patrol squad lands. When the night phase ends every sleeper gets up, and each player who slept at least `full_night_s` (150 s) of that night receives the full night's energy (`SurvivalMeters.sleep_night`, `sleep_energy` 50), once; a player who slept less receives nothing. Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

#### Scenario: Solo full night
- **GIVEN** one offline player with energy 10 asleep by a lit fire for 150 s of the night
- **WHEN** dawn begins
- **THEN** they get up, energy is 60 and they read "Amaneció. Dormiste la noche entera."

#### Scenario: Too little sleep
- **GIVEN** the same player asleep for 140 s of the night
- **WHEN** dawn begins
- **THEN** they get up and energy is still 10

#### Scenario: No bed
- **GIVEN** one offline player at night 6 tiles from the only lit fire, not under a roof
- **WHEN** they press rest
- **THEN** they stay up and read "Sin candela ni techo no se duerme."; on a hut cell the same press lies them down

#### Scenario: The fire dies
- **GIVEN** one offline player asleep by a fire, not under a roof
- **WHEN** the fire goes out
- **THEN** they wake and read "Se apagó la candela y te despertaste."

#### Scenario: A raid wakes the sleeper
- **GIVEN** one offline player asleep by a fire
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read "¡Arriba to' el mundo, que viene algo!", and cannot lie down again until the raid is over
