## MODIFIED Requirements

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell under the island's roof (the layout's hut cells), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, when they carry what feeds a fire and the last lit fires in reach turn low with no roof overhead (once each time they lie down), and with every other sleeper when a raid is warned or a patrol squad lands. When the night phase ends every sleeper gets up, and each player who slept at least `full_night_s` (150 s) of that night receives the full night's energy (`SurvivalMeters.sleep_night`, `sleep_energy` 50), once; a player who slept less receives nothing. Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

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

## ADDED Requirements

### Requirement: What a night's sleep pays is said
Each peer SHALL know how many seconds of the night its own player has slept: the host tells it when the player lies down, gets up or joins, and the clock adds the rest. Hours in these lines are the game's (30 s each); hours slept round down and hours missing round up, so no line promises a pay that dawn does not give. While the player sleeps the screen says how many hours of the needed ones are behind them, that they have slept enough, or that the night left is too short for it. A waking by a dead or dying fire adds the hours missing while the night still has room for them, and a dawn that pays nothing says how many hours were slept of how many. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, the hours count over closed eyes
- **GIVEN** one offline player who lay down by a fire at nightfall
- **WHEN** 60 s of the night pass asleep
- **THEN** the screen says "Llevas 2 h de sueño de 5"

#### Scenario: Short of a full night
- **GIVEN** one offline player who has slept 70 s of the night
- **WHEN** dawn begins
- **THEN** they read "Amaneció, y casi no pegaste un ojo: 2 h de 5."

#### Scenario: A client's own count
- **GIVEN** a host and one client asleep by a fire
- **WHEN** the client's player gets up
- **THEN** the client knows the same seconds slept as the host counted
