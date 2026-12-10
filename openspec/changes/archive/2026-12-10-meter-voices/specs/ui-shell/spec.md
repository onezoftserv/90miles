# Spec Delta

## ADDED Requirements

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. The lines are content (`game/resources/dialogue/meter_voices.tres`): at least three per meter and step, in Spanish with the spoken contractions and in English, some of them hints about what to do. The nth time a player says a step, the variant is (run seed + the player's look slot + n) modulo the number of variants, so the same line is never said twice running. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for it and it never changes the simulation. A solo player, offline, sees their own lines the same way.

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

### Requirement: Spoken meter lines never spam
A step SHALL be said once and not again until the meter has climbed at least the re-arm margin above it. At least the cooldown SHALL pass between any two lines of one player, and at least the repeat time before the same player says the same step again; a step that falls due meanwhile waits and is said afterwards only if the meter is still below it, the lowest step first. A player who is downed, in a last stand, hidden, already under a speech bubble, or whose HUD shows a full screen says no line until that ends; a dead player says none. A meter already below a step when the player is first seen is not spoken about. The steps, the margin, both times, the settle time, the show time and the wrap width are data (`game/resources/meter_voice_tuning.tres`). Solo, the rule is the same.

#### Scenario: Wobbling around a step
- **GIVEN** a player who has just said a `thirst_50` line
- **WHEN** their thirst moves between 49 and 51 for several minutes
- **THEN** they say nothing more about thirst

#### Scenario: A second meter inside the cooldown
- **GIVEN** a solo player, offline, who said a thirst line 5 s ago
- **WHEN** their hunger falls below 50
- **THEN** nothing is said until 20 s have passed since the thirst line, and then the `hunger_50` line is said once

#### Scenario: A joiner who arrives thirsty
- **GIVEN** a player whose thirst is 40 when a peer first sees them
- **WHEN** nothing changes
- **THEN** no line is said for thirst below 50; one is said if thirst later falls below 25
