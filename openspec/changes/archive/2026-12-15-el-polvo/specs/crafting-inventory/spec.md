## ADDED Requirements

### Requirement: A finished build puffs and lands
Where a build finishes, a ring of dust SHALL open and fade within about half a second, and the new structure's look SHALL land squashed and spring back to its own size, without scaling the structure. A client SHALL draw it only when it saw the build under way.

#### Scenario: Solo rain catcher
- **WHEN** one player offline finishes a rain catcher
- **THEN** dust puffs where it was built and the catcher lands with a squash, back to its size within the puff's life

#### Scenario: A late joiner
- **WHEN** a client joins after a fire was built
- **THEN** it sees the fire with no puff

### Requirement: Taking a structure apart puffs and throws
Taking a structure apart SHALL draw a puff of dust where it stood on every peer, and what does not fit in the bag SHALL land 10 px out of it, drawn flying there.

#### Scenario: Solo, a full bag
- **WHEN** one player offline with no room takes a rain catcher apart
- **THEN** a puff shows where it stood and the kit lands 10 px from there
