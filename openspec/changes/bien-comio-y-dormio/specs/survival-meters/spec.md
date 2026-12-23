## ADDED Requirements

### Requirement: Food turns into health
A living player's health SHALL come back for the food in them, on the host. **On their feet:** ashore and out of the water, with hunger and thirst both at or above 50 (`mend_hunger_at`, `mend_thirst_at`) and nothing on their body still taking health (bleeding, a poison, a burn's drain, a loss spread over time) and not out in the hurricane, they SHALL gain 0.1 health a second (`mend_health_per_s`), whatever they are doing. **Lying down:** in a siesta or asleep at night they SHALL gain 0.2 health a second more (`rest_tuning.tres` `heal_health_per_s`), thirsty or not, while their hunger is above 20 (`heal_hunger_min`). Each point of health gained either way SHALL cost 0.25 hunger (`heal_hunger_per_point`) on top of the ordinary drain, and healing SHALL never take hunger below 20 while resting. Neither gives anything past the player's maximum health, and at full health neither costs anything. Nothing comes back at sea, in the water, or to a player who is down, in a last stand or dead; waiting for the dark ("Waiting for the dark") adds nothing of its own, and a day in the family's bed keeps its own rule. Every number is data. No teammate is needed: the same holds for one offline player.

#### Scenario: Solo, well fed
- **GIVEN** one offline player ashore at 40 health with hunger and thirst full
- **WHEN** 60 s pass
- **THEN** health is 46

#### Scenario: Solo, thirsty
- **GIVEN** one offline player ashore at 40 health with hunger full and thirst at 45
- **WHEN** 60 s pass
- **THEN** health is still 40

#### Scenario: Solo, bleeding
- **GIVEN** one offline player ashore at 40 health, fed and watered, who bleeds
- **WHEN** 10 s pass, the bleeding is stopped and 10 more pass
- **THEN** health was 39 when it stopped and is 40 at the end

#### Scenario: Solo, half a night by the fire
- **GIVEN** one offline player at 30 health and thirst 45 asleep by a lit fire
- **WHEN** 150 s of the night pass
- **THEN** health is 60, and the sleep has cost them 7.5 hunger more than lying awake

#### Scenario: Solo, an empty stomach
- **GIVEN** one offline player at 40 health and hunger 20
- **WHEN** they sleep by a lit fire for 60 s
- **THEN** health is still 40

#### Scenario: Solo, back in shape before the next night
- **GIVEN** one offline player at 30 health with hunger 60 at noon in the shade
- **WHEN** they take a siesta to three o'clock, eat one cooked fish and sleep half the night by a fire
- **THEN** health is 85 or more and they are not hungry

## MODIFIED Requirements

### Requirement: Health and downed state
Health SHALL drop from attacks, thirst and poison, and SHALL come back with food and rest ("Food turns into health"). At 0 a player with another living player in the run is downed for 90 s plus their downed-timer bonuses: immobile, draggable, and still losing thirst and hunger. Giving water (a cup whose item revives) brings them up at 30 health. If the timer ends, the player dies (permadeath for the run). A player with no other living player (a one-player run, or the last one alive) is not downed: they get a last stand instead.

#### Scenario: Revive
- GIVEN a downed player with 40 s left
- WHEN a teammate uses a rain cup on them
- THEN the player stands with health 30 and thirst +25

#### Scenario: Nobody comes
- **GIVEN** a co-op player whose health just reached 0
- **WHEN** 90 s pass without a revive
- **THEN** the player is dead

#### Scenario: Solo
- **GIVEN** a solo player on run 1 with no downed-timer bonus, on land
- **WHEN** their health reaches 0
- **THEN** they are not downed but in a last stand, alive after 11.9 s and dead after 12 s

#### Scenario: Last one alive
- **GIVEN** a co-op player with no downed-timer bonus whose only teammate has died, on land
- **WHEN** their health reaches 0
- **THEN** they are in a 12 s last stand, without a 90 s downed timer

#### Scenario: Experiencia lengthens the downed timer
- **GIVEN** a co-op player with 10 s of downed-timer bonus
- **WHEN** their health reaches 0
- **THEN** they are downed for 100 s

#### Scenario: Poison
- **GIVEN** a player with health 100
- **WHEN** they are poisoned
- **THEN** health is 90 after 15 s and 80 after 30 s

### Requirement: Sleeping the night
A player SHALL be able to lie down to sleep with the rest button during the night phase, on land, within `sleep_fire_radius_tiles` (5) of a lit fire or on a cell under the island's roof (the layout's hut cells), with thirst not empty, while no raid is warned or marching and no patrol squad is out. The host counts the seconds of that night each player sleeps. A sleeper wakes at once on their own press or intent, on a hit, on an empty thirst, when no lit fire is in reach and no roof is overhead, when they carry what feeds a fire and the last lit fires in reach turn low with no roof overhead (once each time they lie down), and with every other sleeper when a raid is warned or a patrol squad lands. When the night phase ends every sleeper gets up, and each player who slept at least `full_night_s` (150 s) of that night receives the full night's energy (`SurvivalMeters.sleep_night`, `sleep_energy` 50), once; a player who slept less receives none of it (the health of "Food turns into health" comes second by second and waits for no dawn). Waking and sleeping again in the same night keeps the seconds already slept. A rule that speaks of the party holds for a party of one: one offline player sleeps by their own fire.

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
