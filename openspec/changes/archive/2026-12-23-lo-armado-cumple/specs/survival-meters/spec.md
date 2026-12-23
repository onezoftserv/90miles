## MODIFIED Requirements

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell with a roof overhead (the layout's hut cells, or any roof the terrain has: the freighter's rooms), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, when they carry what feeds a fire and the last lit fires in reach turn low with no roof overhead (once each time they lie down), and with every other sleeper when a raid is warned or a patrol squad lands. When the night phase ends every sleeper gets up, and each player who slept at least `full_night_s` (150 s) of that night receives the full night's energy (`SurvivalMeters.sleep_night`, `sleep_energy` 50), once; a player who slept less receives none of it (the health of "Food turns into health" comes second by second and waits for no dawn). Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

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
- **THEN** they stay up and read "Sin candela ni techo no se duerme. La fogatica lleva 2 madera, 1 yesca."; on a hut cell the same press lies them down

#### Scenario: The fire dies
- **GIVEN** one offline player asleep by a fire, not under a roof
- **WHEN** the fire goes out
- **THEN** they wake and read "Se apagó la candela y te despertaste."

#### Scenario: A raid wakes the sleeper
- **GIVEN** one offline player asleep by a fire
- **WHEN** the island's raid is warned
- **THEN** they wake at once, read "¡Arriba to' el mundo, que viene algo!", and cannot lie down again until the raid is over

#### Scenario: Solo, woken to feed the fire
- **GIVEN** one offline player asleep beside a small fire, not under a roof, with one driftwood in the bag
- **WHEN** the fire starts to burn low
- **THEN** they wake while it is still lit and read "La candela se apaga. Échale leña y sigue durmiendo." with the sleep still missing; if they feed it and lie down again, dawn pays the full night's energy

#### Scenario: Solo, a cabin for a bed
- **GIVEN** one offline player at night in a room of the freighter with no fire near
- **WHEN** they press rest
- **THEN** they lie down; out on the reef's sand the same press is refused for want of fire or roof
