## MODIFIED Requirements

### Requirement: What to dodge is heard coming
On the crossing its player rides, each peer SHALL hear a waterspout from its call until it passes, and a rock that the vessel runs into if nobody paddles from the moment it is on the sea: each a loop that grows as it comes, from the side it bears down on. The rock's SHALL stop as soon as the vessel is clear of it and return if it is not. On a crossing by a heading with `neblina` ("Through the fog" of `crossing`) every rock SHALL be heard so in its turn, the one that lands first, also one that will pass, until it has gone by. In a squall the rock's loop SHALL start at `rock_from_squall`, louder than at any other time (`rock_from`), for the rain and the wind would cover it.

Floating sticks that the vessel runs into if nobody paddles SHALL be heard once for each lot (`sticks_ahead_id`), from their side, for each rider with a deck under them: as they come onto the sea (`hazard_lead_s`; by a heading with `neblina`, as they come into the clear round and are called), or later as she is steered into their way, but not in the last `sticks_least_s`. Sticks that will pass by, and a mat of sargassum, SHALL NOT be heard so. Whoever joins the crossing SHALL NOT be told of sticks that are on the sea already.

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

#### Scenario: Solo, a rock in a squall
- **GIVEN** one offline player on a raft in a squall, with a rock on its course
- **WHEN** it comes onto the sea
- **THEN** the water breaking on it starts at `rock_from_squall`, and is as loud at the last as out of a squall

#### Scenario: Solo, sticks ahead
- **GIVEN** one offline player on a raft with floating sticks on its course
- **WHEN** the sticks come onto the sea, and nobody paddles
- **THEN** `palos_cerca` is heard once from their side, and five seconds later `hit_palos` as they strike

#### Scenario: Solo, sticks in another lane
- **GIVEN** one offline player on a raft and sticks that come down four tiles to its side
- **WHEN** they go by
- **THEN** nothing is heard of them, unless the player paddles into their way with time to paddle out again

#### Scenario: A host and a guest
- **GIVEN** a host and a guest on one raft with sticks on its course
- **WHEN** they come onto the sea
- **THEN** each hears `palos_cerca` once
