## ADDED Requirements

### Requirement: Waiting for the dark
By dawn, day or dusk, while the island's raft is built and a patrol boat would see it launch (the same rule as the goal row's "Espera la noche pa' zarpar"), a player SHALL be able to lie down with the rest button on a shaded land cell and wait. In the siesta hours the siesta comes first. The wait gives nothing and takes nothing of its own: thirst, hunger, the weather, the patrols and every other clock run through the same seconds they would have run awake. It is refused, with a line saying why, in the sun, in the water, with thirst at or under `wait_thirst_min` (20), while a raid is warned or marching or a patrol squad is out, and while the island's hurricane is warned or blowing. It ends at nightfall; as soon as no boat would see the launch any more (a squall, fog, the guard busy elsewhere); when thirst comes down to `wait_thirst_min`; on a threat, the hurricane's warning, a hit, or the player's own press or move; and the player reads which, except for their own press. It needs no teammate: one offline player waits alone.

#### Scenario: Solo waits out the day
- **GIVEN** one offline player at 08:00 in shade with the raft built and a boat that would see it launch
- **WHEN** they press rest
- **THEN** the pace is 6 until night falls, and then they get up at the ordinary pace and read "Cayó la noche. ¡Pa' la balsa!"

#### Scenario: The sky clears the way
- **GIVEN** one offline player waiting for the dark
- **WHEN** a squall sends the patrol boats to port
- **THEN** they get up and read "Ya no hay quien te vea zarpar. ¡Arriba!"

#### Scenario: Nothing to wait for
- **GIVEN** one offline player at 08:00 in shade with no raft built
- **WHEN** they press rest
- **THEN** they stay on their feet and read "No es hora de siesta ni de dormir."

#### Scenario: Too thirsty to wait
- **GIVEN** one offline player waiting for the dark
- **WHEN** their thirst comes down to 20
- **THEN** they get up, before the thirst costs any health

## MODIFIED Requirements

### Requirement: La siesta
A player SHALL be able to lie down for a siesta with the rest button, on the ground of any island, when the clock reads 12:00 to 15:00 (`rest_tuning.tres` `siesta_start_s`, `siesta_end_s`), they stand on land on a shaded cell, their thirst is not empty and they are alive, on their feet and not a captive. The host decides; a refusal changes nothing and tells that player why in one line. While the siesta lasts the body lies still and the host gives back `siesta_energy_per_s` (0.4) energy per second, never past the starving cap, and takes `siesta_thirst_per_s` (0.1) thirst per second on top of the ordinary drain. It ends at once when the player presses anything or their intent moves, runs or interacts; when they lose more than `hit_epsilon` (0.25) health in one host step; when thirst is empty; when the clock leaves the siesta hours; and when they are downed, captured or leave the island. While the raft waits for the dark (survival-meters "Waiting for the dark") the end of the siesta hours does not get the player up: they stay down and wait. A siesta counts as resting for the faster pace (weather-daynight "The night goes faster while the party sleeps"), is refused while a raid is warned or marching or a patrol squad is out, and ends when one comes. It needs no teammate: one offline player takes a siesta alone.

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

#### Scenario: Three o'clock with the raft ready
- **GIVEN** one offline player in a siesta, the raft built and a patrol boat that would see it launch
- **WHEN** the clock reaches 15:00
- **THEN** they stay down, now waiting for the dark
