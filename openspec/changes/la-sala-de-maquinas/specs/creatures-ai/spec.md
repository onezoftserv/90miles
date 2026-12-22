## ADDED Requirements

### Requirement: A call to the engine room
Each dive that counts in the freighter's engine room SHALL call the reef's tiger shark: the middle of the room becomes her post, with a home range of 10 tiles, for the rest of the stay. With nobody to hunt she swims there at once, if the water she keeps to joins it; whoever she is already after comes first. A dive too short to count calls nobody. Everything else of her machine stays: she keeps two tiles off land and off bulkheads, so nobody against a wall of the room or on the catwalk is circled, and anybody over the engine is. Only the host runs it; one offline player is the host.

#### Scenario: Solo, the iron rings
- **GIVEN** one offline player, and the tiger shark 20 tiles out to sea
- **WHEN** a dive counts and the player leaves the water
- **THEN** within 20 s she is in the engine room, and for the next minute she stays round it

#### Scenario: Hugging the wall
- **GIVEN** the tiger shark called, and a swimmer in the deep water right under a bulkhead of the room
- **WHEN** 40 s pass
- **THEN** she has not circled them; and once they swim out over the engine she circles and strikes

#### Scenario: Already hunting
- **GIVEN** the tiger shark circling somebody
- **WHEN** a dive counts
- **THEN** she goes on circling them, and the engine room is her post from then on
