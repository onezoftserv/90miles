## ADDED Requirements

### Requirement: Heat at sea
On a crossing a player's spoken lines for Calor, a burn and sunstroke SHALL fit where they are: they may name the sun, the land ahead and an awning on the raft, and SHALL NOT send them to a roof, to a tree's shade, into the water, or to something eaten, drunk or put on, since nothing in the bag is used in the middle of a crossing; one that names a coconut or aloe says that it is for the shore. Each set has at least three ways, in Spanish and in English, said by turns. Ashore the usual lines are said. A speaker with their own set of lines keeps it. The same with exactly 1 player, offline.

#### Scenario: Solo, noon in the middle of a crossing
- **GIVEN** exactly 1 offline player on a raft with no awning, at noon
- **WHEN** their Calor rises past 50
- **THEN** their character says a line of the sea's own, and none that names a roof, a palm or a dip in the water

#### Scenario: Solo, burnt at sea
- **GIVEN** the same player, with aloe in the bag or without
- **WHEN** the sun burns them
- **THEN** the line does not send them to the shade, and if it names aloe it is for when they land

## MODIFIED Requirements

### Requirement: Spoken meter lines
When a living player's thirst, hunger, energy, Ánimo or Salud falls below 50 or below 25, or their Calor rises above 50 or above 75, their character SHALL say one short handwritten line in the speech bubble over their head. When their thirst or hunger reaches 0 they SHALL say a line that names it as what is killing them (at least two lines each), and while either is at 0 that line is said in place of any Salud line. Ashore the heat lines name a roof or the water, and never a palm as shade; on a crossing they follow "Heat at sea". The lines are content (`game/resources/dialogue/meter_voices.tres`): at least eight per meter and step, and for a sunstroke and a sun burn, and at least three for each other wound, cure and swim, in Spanish with the spoken contractions and in English, some of them hints about what to do. Each set of lines SHALL start a run where a run's worth of them in a row (four) is what the host's player has not read, in the order they are written, or read the longest ago when all were, by the host's profile; every joiner gets those places, and how many times each player has spoken from each set, with the state of the run. The nth time a player speaks from a set, the variant is (the set's start + the slot's distance + n) modulo the number of variants, a wound's set too, so the same line is never said twice running. The slot's distance is 0, a half, a quarter and three quarters of the number of variants, rounded down, for the look slots 0 to 3, so in a set of four variants or more friends who speak of the same thing at the same time, as many times each, do not say the same words; in a set of eight or more neither do they when one of them has spoken of it once more, which in a set of four to seven holds between the look slots 0 and 1 and between 2 and 3. In a set of fewer than four variants the distance is the look slot, and lines may meet. In a run with no such places the start is the run seed. Every peer works this out from the meters the host replicates and shows the line over the speaker, so teammates see it; nothing is sent for a line and it never changes the simulation. Each peer keeps the lines its screen showed, its own player's and the others', in its profile when the run ends, is given up or is replaced by a new one. A solo player, offline, sees their own lines the same way, by their own profile.

#### Scenario: A solo player gets thirsty
- **GIVEN** a solo run, offline, with exactly 1 player whose meters are full
- **WHEN** their thirst falls to 45
- **THEN** a bubble over their own head shows one of the `thirst_50` lines in Spanish, the one the set starts at, for the show time in the tuning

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

#### Scenario: Solo, many ways to be thirsty
- **GIVEN** a solo player, offline
- **WHEN** their thirst falls below 50 eight times in one run
- **THEN** they say eight different lines, and each step of the other meters has as many

#### Scenario: Solo, the next run goes on
- **GIVEN** a solo player, offline, who said the first four `thirst_50` lines in their first run
- **WHEN** their thirst falls below 50 in the next run
- **THEN** they say the fifth, and the first four come back only once all the others were said

#### Scenario: Solo, a run given up
- **GIVEN** a solo player, offline, who said the first two `thirst_50` lines
- **WHEN** they give the run up on its first island, start another and get thirsty
- **THEN** they say the third, and the run given up is not counted

#### Scenario: A guest, alone the next day
- **GIVEN** a player whose profile holds the second to the fifth `heat_50` lines, read as a guest
- **WHEN** they start a run of their own and the sun gets to them
- **THEN** the set starts at the sixth line

#### Scenario: A late joiner
- **GIVEN** a host whose player was burnt twice before a client joined
- **WHEN** the sun burns them again
- **THEN** both screens show the third line of the set

#### Scenario: Solo, burnt twice
- **GIVEN** one offline player
- **WHEN** the sun burns them, aloe cures it, and it burns them again
- **THEN** the second `burnt` line is not the first one

#### Scenario: One friend has it for the second time
- **GIVEN** two friends, one of whom has had a sunstroke before in this run
- **WHEN** both get one now
- **THEN** they say it in different words, and both screens show the same words over the same friend
