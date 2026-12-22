## ADDED Requirements

### Requirement: Going on puts things back where they were
Going on with a run SHALL count as still the player's: what a landing laid round a raft that came apart, raw food on a drying rack or a fire's sticks, and a set pot with what is in it. A stack that finds no room in the bag SHALL be laid at the player's feet and stay theirs. A run kept before SHALL still load. The same holds with exactly 1 player, offline.

#### Scenario: The cajón round a broken raft
- **GIVEN** a solo player whose raft came apart on landing, its cajón's machete lying by the site
- **WHEN** they close the game before picking it up and go on
- **THEN** there is one machete, lying or in the bag

#### Scenario: No room
- **GIVEN** a solo player with more stacks still theirs than the bag has slots
- **WHEN** they go on with the run
- **THEN** the rest lie at their feet, and are still theirs the next time

#### Scenario: Fish on the line
- **GIVEN** a solo player who brought 2 raw fish and hung them on a rack
- **WHEN** they close the game and go on
- **THEN** the 2 fish are in the bag

### Requirement: Going on gives back nothing gone
Of the stew that crossed on the raft's stove, only what is still about SHALL come back, and a carrier that brought the party and has left the shore SHALL not be there again. The same holds with exactly 1 player, offline.

#### Scenario: A stew eaten
- **GIVEN** a solo player who cooked and ate the 2 fish that crossed in the stove's pot
- **WHEN** they close the game and go on
- **THEN** the pot is on the stove and empty

#### Scenario: The car that left
- **GIVEN** a solo player who left in the almendrón that brought them
- **WHEN** they close the game at sea and go on
- **THEN** no car floats off that shore
