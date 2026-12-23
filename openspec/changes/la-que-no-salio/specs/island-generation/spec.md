## ADDED Requirements

### Requirement: Something left far inland
On the journey's islands 3 and 4 (`inland_pieces_tuning.tres`: `islands`), generated from the reef, mangrove, rocky key or lighthouse chain, one set piece SHALL stand far from the landing, on every peer with no message. Which one SHALL come from the tuning's pieces shuffled by the run seed, one an island in that order, so a run never holds the same one twice while others are left; ground without `room` for a `wide` piece SHALL take the last piece dealt instead. Its cell SHALL come from dice of the island's own rows, among the cells whose walk from the first landing cell is between `walk_share` of the walk to the island's farthest ground (0.5 to 0.85) and within `walk_tiles` (28 to 55), with the ground of `room` round it (else `small_room`), 6 tiles clear of the island's places, out of the reach of a boat's keeper (`kept_routes`: more than 19 tiles from El Viejo's skiff), 4 of its creatures' posts and 2 of everything else that stands; with none so far, the farthest that is clear. The cell SHALL count among the island's taken cells. No terrain, place, pick-up or route of the island SHALL move for it. Run seed 0 stands none.

Each piece SHALL be a set piece with three choices, named with what they give, of which one is taken: *La que no salió* (a tarp and a rope; 4 nails, a chismosa and a rope; or 2 inner tubes and 2 ropes), *La maleta de la suegra* (3 cans; 2 suero casero; or 3 aloe and 2 rags) and *La cápsula del tiempo* (2 flares; a lighter and 2 torches; or +15 Ánimo to every player within 6 tiles). With any of them come the two coconuts tied to the rag's pole. What is given SHALL lie on the ground before it. A choice closes it for the run.

#### Scenario: Solo, the walk pays
- **GIVEN** one offline player on island 3 of a run whose number deals the raft that never left
- **WHEN** they walk to it, press interact and choose "La vela"
- **THEN** a tarp, a rope and two coconuts lie before it, it stands in pieces without its sail, and it can't be chosen from again

#### Scenario: Two islands, two things
- **GIVEN** the runs 1 to 200
- **WHEN** islands 3 and 4 are dealt
- **THEN** the two pieces are never the same, and each of the three comes in more than a quarter of the runs on each island

#### Scenario: No room for a raft
- **GIVEN** a mangrove island where the run's number deals the raft that never left
- **WHEN** the island loads
- **THEN** the run's third piece stands there

#### Scenario: Nothing else moves
- **GIVEN** any island of those chains
- **WHEN** it is made
- **THEN** its text and its hash are what they were before this change

#### Scenario: Two players
- **GIVEN** a host and a client on the same island
- **WHEN** the client chooses the children's letters with the host beside them
- **THEN** both gain 15 Ánimo, and both see the capsule open without its letters, as does a player who joins later
