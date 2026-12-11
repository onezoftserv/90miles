## ADDED Requirements

### Requirement: A slot that gains hops
A strip slot that gains an item, or more of the item it holds, SHALL hop its icon (or its letters) 3 px up and back down over 0.2 s in whole pixels. A slot that loses, or that is shown for the first time after the strip is bound to a body, SHALL NOT hop.

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a second coconut
- **THEN** the coconut's slot hops

#### Scenario: Eating
- **WHEN** the player eats one of two coconuts
- **THEN** the slot does not hop
