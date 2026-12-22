## ADDED Requirements

### Requirement: Nothing covers what the player is saying
While the local player has a speech bubble, the coast guard's loudhailer window SHALL be placed clear of it, and the libreta's card SHALL move to the foot of the screen when the bubble reaches it and stay there until it leaves. Solo the same.

#### Scenario: Solo, the first sight of the coast guard
- **GIVEN** one offline player whose bubble names the patrol boat
- **WHEN** the boat hails and a libreta page shows
- **THEN** neither the hail's window nor the card overlaps the bubble

## MODIFIED Requirements

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. The heat lines name a roof or the water, and never a palm as shade. The lines are content (`game/resources/dialogue/meter_voices.tres`): at least three per meter and step, in Spanish with the spoken contractions and in English, some of them hints about what to do. The nth time a player says a step, the variant is (run seed + the player's look slot + n) modulo the number of variants, so the same line is never said twice running. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for it and it never changes the simulation. A solo player, offline, sees their own lines the same way.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the run seed picks, for the show time in the tuning

#### Scenario: Calor counts the other way
- **GIVEN** a host and a client, both on their feet
- **WHEN** the host raises the client's Calor to 60
- **THEN** the host and the client each show the same `heat_50` line over the client's player, and nothing over the host's

#### Scenario: Both steps at once
- **GIVEN** a player at full Salud
- **WHEN** one hit leaves them at 20
- **THEN** they say a `health_25` line and no `health_50` line

#### Scenario: Solo, thirst is what kills
- **GIVEN** one offline player whose thirst has just reached 0
- **WHEN** their Salud falls past 50 and past 25
- **THEN** they say `thirst_0` lines and no `health_50` or `health_25` line
