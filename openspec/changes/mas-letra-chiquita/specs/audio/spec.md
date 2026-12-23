## MODIFIED Requirements

### Requirement: What to dodge is heard coming
On the crossing its player rides, each peer SHALL hear a waterspout from its call until it passes, and a rock that the vessel runs into if nobody paddles from the moment it is on the sea: each a loop that grows as it comes, from the side it bears down on. The rock's SHALL stop as soon as the vessel is clear of it and return if it is not. On a crossing by a heading with `neblina` ("Through the fog" of `crossing`) every rock SHALL be heard so in its turn, the one that lands first, also one that will pass, until it has gone by. Floating sticks SHALL have no warning sound.

#### Scenario: Solo, a rock ahead
- **GIVEN** one offline player on a raft with a rock on its course four seconds away
- **WHEN** they paddle clear of it
- **THEN** the water breaking on it was heard from its side, and stops as they clear it

#### Scenario: A rock that misses
- **WHEN** a rock comes down a lane the vessel is not in
- **THEN** nothing is heard of it

#### Scenario: Solo, one that misses in the fog
- **GIVEN** one offline player on a crossing by a heading with `neblina`
- **WHEN** a rock comes down 4 tiles to the left of the raft
- **THEN** it is heard from the left as it comes, and stops once it has gone by
