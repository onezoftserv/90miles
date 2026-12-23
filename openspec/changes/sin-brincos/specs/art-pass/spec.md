## MODIFIED Requirements

### Requirement: Creature motion on every peer
A creature SHALL count as moving while its drawn position changed within the last 0.15 s, so a moving creature plays one steady animation on the host and on clients alike, a late state of the host's included. A solo player sees the same.

#### Scenario: A client's crab scuttles steadily
- **GIVEN** a client whose drawing of a walking crab stands still for 0.1 s at a time, waiting for a late state
- **WHEN** it draws 60 frames a second for 1 s
- **THEN** the crab plays `move` on every frame, and `idle` once 0.15 s pass with no new position
