## ADDED Requirements

### Requirement: Loot flies out of a kill
A killed creature's drops SHALL land a short way round its body, apart from each other, and every peer SHALL draw each drop flying there from the body.

#### Scenario: A crab killed
- **WHEN** a crab with one raw crab as loot is killed
- **THEN** the raw crab lies 10 px from where the crab died and every peer draws it flying there in 0.35 s

#### Scenario: Taken at once
- **WHEN** a thrown item is still in flight
- **THEN** it can already be taken

#### Scenario: Solo
- **WHEN** one player offline kills a crab
- **THEN** its meat flies out and lands the same way
