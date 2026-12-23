## ADDED Requirements

### Requirement: A shout in other words
Each thing the people ashore shout over their heads (the other balseros' camps, the smugglers, the fisheries inspector, the informer, the committee, the boatman) SHALL have at least two ways, and at least three when it can be heard in any run, each telling the player the same: who shouts, what they want, and what follows. Each peer SHALL show the way its own player has not read, in the file's order, and then the one read longest ago, as the profile keeps it; the host's message SHALL not say which. A shout in several lines SHALL go on in the way it started. A quarrel SHALL be one way of its own length, and once it is over the next one SHALL start. A shout called while a peer's player is away from the island shows no window there, and SHALL not count as read.

A companion's call whose lines take turns SHALL pick its line by the same rule. With no profile the plain words come, in the file's order. Words only: when they shout, how often and what they do next do not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, the camp on another run
- **GIVEN** a lone player who read "¡Eh, familia! ¡Pa'cá, pa'cá!" on an earlier run
- **WHEN** a camp of the other balseros sees them again
- **THEN** it calls them over in other words

#### Scenario: Solo, the informer's two warnings
- **GIVEN** a lone player whose informer opened with the pencil he has sharpened
- **WHEN** the second warning comes
- **THEN** it is the one that belongs to it, and not the plain one

#### Scenario: Solo, waiting beside the motor
- **GIVEN** a lone player who stays beside the three with the washing-machine motor until they vote again
- **WHEN** they go on arguing
- **THEN** they quarrel about something else

#### Scenario: Two players, one camp
- **GIVEN** a host who has met the camp in three runs and a client in their first
- **WHEN** the camp hails them
- **THEN** each reads a way their own profile does not hold, and nothing about it is sent between them

#### Scenario: Solo, launched before the last warning
- **GIVEN** a lone player who puts to sea after the informer saw them, on their first run
- **WHEN** he shouts his warnings at an empty beach
- **THEN** the next run's informer still warns them in the plain words
