## ADDED Requirements

### Requirement: A slot that gains hops
A strip slot that gains an item, or more of the item it holds, SHALL hop its icon (or its letters) 3 px up and back down over 0.2 s in whole pixels. A slot that loses, or that is shown for the first time after the strip is bound to a body, SHALL NOT hop.

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a second coconut
- **THEN** the coconut's slot hops

#### Scenario: Eating
- **WHEN** the player eats one of two coconuts
- **THEN** the slot does not hop

### Requirement: A chosen slot hops
A strip slot that becomes the selected one and holds an item SHALL hop its icon once, the same hop as a gain. Choosing an empty slot SHALL not hop, and the slot left behind SHALL stay down.

#### Scenario: Solo, picking the knife
- **WHEN** one player offline moves the selection from the coconut to the knife
- **THEN** the knife's icon hops once and the coconut's stays still
