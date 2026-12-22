## ADDED Requirements

### Requirement: The libreta says how to leave
Ashore, the libreta page SHALL open with "Pa' salir de aquí" ("The ways off"), before the promise. Its first line is the raft's: every input of the whole build as have/need by name, counting what is laid down and what this player carries, or, once nothing is missing, the objective row's line; an island with no raft has none. Under it goes the hint of each other way off found on this island, in the order found, for as long as the party is on the island. While the island offers one that has a hint and has not been found, a last line says that there is another way and to look, read the signs and ask, naming nothing. At sea the section is absent. A player who joins gets the ways off already found, with no notice shown for them. The page reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: What the raft still takes, solo
- **GIVEN** one offline player on the sandbar with 2 inner tubes laid down and 2 driftwood in the bag
- **WHEN** they open the libreta
- **THEN** its first line reads "La balsa: 2/6 Madera de la costa, 2/2 Cámara, 0/3 Soga."

#### Scenario: A hint is kept
- **GIVEN** one offline player who found another way off and let its notice go
- **WHEN** they open the libreta
- **THEN** that way's hint is there

#### Scenario: A joiner reads what the party found
- **GIVEN** a host whose party has found a way off this island
- **WHEN** a friend joins and opens the libreta
- **THEN** the hint is there, and the friend saw no notice for it

## MODIFIED Requirements

### Requirement: The album on the libreta page
The libreta page SHALL list, after the notes, every creature kind this install has met with its name and line, killed kinds marked, and then one line with how many kinds are still to be met, naming none.

#### Scenario: A kind met
- **WHEN** the libreta page opens and the album has seen the land crab
- **THEN** the land crab's row shows its name and its sight line, and the heading counts 1 of all kinds

#### Scenario: A kind never met
- **WHEN** some kinds have never been seen on this install
- **THEN** one line says how many, with neither their names nor their lines, and there is none once all have been met

#### Scenario: Solo
- **WHEN** one player plays offline
- **THEN** the album shows on the libreta page as above
