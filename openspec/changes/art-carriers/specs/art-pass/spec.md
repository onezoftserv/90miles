## ADDED Requirements

### Requirement: Escape route carriers have their art

Each SIGHTING route's carrier SHALL be drawn from pixel art in the master palette by its sighting's look, never by placeholder shapes: the dolphin pod as three dolphins surfacing out of step, the fishing boat side-on under its lamp, and Vieja the turtle caught in a ghost net until she is freed and swimming after. The crossing's deck SHALL draw the vessel of its route: Vieja on a turtle route and the fishing boat from above on a fishing boat route, by the same whole, worn and breaking shares as the raft; it SHALL never draw the raft for them. On a dolphin route the pod SHALL be drawn beside the swimmers. Drawing only: nothing in the simulation reads it.

#### Scenario: Vieja on the beach and on the crossing
- **WHEN** one offline player finds Vieja still in the net
- **THEN** her sighting shows her caught; once freed it shows her swimming; once gone it shows nothing
- **AND** the turtle route's crossing draws Vieja as its deck, not the raft

#### Scenario: The fishing boat's crossing
- **WHEN** a fishing boat route's crossing starts
- **THEN** its deck draws the boat from above, bow north

### Requirement: The raft's locker and stove have their art

El cajón SHALL draw empty, some or full by how many of its slots hold something, and el fogón SHALL draw cold when out and a flickering flame while lit, both as pixel art standing bottom-centre on their origin.

#### Scenario: Filling the locker
- **WHEN** a locker of 2 slots gets one stack, then a second
- **THEN** it draws empty, then some, then full
