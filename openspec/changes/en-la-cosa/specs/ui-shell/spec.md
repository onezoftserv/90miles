## ADDED Requirements

### Requirement: A companion's death is told
When a companion of the party dies, ashore or on a crossing, the notice row SHALL say so once to every player in the run, by the companion's name, as an alert. It SHALL wait while that player could not read it: asleep, with a screen, an open talk or the crossing's black in front of them, away from the island, or with another alert on the row; of several, the first to die goes first. There SHALL be at least three ways to say it, and a player SHALL read the one they have not read before. None SHALL say how the companion died or laugh at the death; each SHALL end on something to do or to smile at (npcs-dialogue "Reírse de to'"). A player who joins later SHALL NOT be told of it. The badge does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, in the middle of the night
- **GIVEN** a lone player asleep while El Chino, sick, dies beside them
- **WHEN** they wake up
- **THEN** the notice row says that El Chino is gone, once

#### Scenario: Solo, lost on the crossing
- **GIVEN** a lone player whose raft broke and took Papo with it
- **WHEN** they stand on the next beach and the black is gone
- **THEN** the notice row says his name

#### Scenario: Two in one run
- **GIVEN** one offline player who has read that Papo died
- **WHEN** Tania dies too
- **THEN** the row says it in other words

#### Scenario: Somebody who was not here
- **GIVEN** a host whose companion died an hour ago
- **WHEN** a client joins the run
- **THEN** the client reads nothing about it
