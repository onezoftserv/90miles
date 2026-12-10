# Spec Delta

## ADDED Requirements

### Requirement: Refining recipes
The workbench SHALL offer item recipes that turn gathered junk into raft parts, each a data file: *Torcer soga* (2 dry grass into 1 rope, 20 s), *Trenzar trapos* (2 rags into 1 rope, 15 s) and *Rajar madera dura* (1 hardwood into 2 driftwood, 15 s, with a blade that loses 1 use). Inputs and tool wear are taken only when the craft completes. Solo: one offline player makes each alone.

#### Scenario: Solo twists a rope
- **GIVEN** one offline player at a workbench with 2 dry grass and 80 energy
- **WHEN** they work "Torcer soga" for 19.5 s, and then 0.5 s more
- **THEN** after 19.5 s they still carry 2 dry grass and no rope; after 20 s they carry 1 rope, no dry grass and have 70 energy

#### Scenario: Solo lacks the grass
- **GIVEN** one offline player at a workbench with 1 dry grass
- **WHEN** they choose "Torcer soga"
- **THEN** nothing starts

#### Scenario: Solo splits hardwood
- **GIVEN** one offline player at a workbench with 1 hardwood
- **WHEN** they choose "Rajar madera dura" without a blade, and then with a knife
- **THEN** nothing starts the first time; the second time, after 15 s, they carry 2 driftwood, the knife has one use fewer and they have paid 15 energy

### Requirement: Refining costs energy
A workbench recipe with a work cost SHALL charge its energy for each second worked. With no energy the craft SHALL go on at the recipe's slow-work factor and cost no energy, so it always completes; a factor of 0 stops it. A workbench recipe with no work cost is timed exactly as before. Solo the same.

#### Scenario: Solo twists with no energy
- **GIVEN** one offline player at a workbench with 2 dry grass and 0 energy
- **WHEN** they work "Torcer soga"
- **THEN** the rope is made after 80 s, and their energy is still 0

#### Scenario: A recipe with no cost
- **GIVEN** a workbench recipe of 4 s with no work cost, and a player with 0 energy
- **WHEN** they work it
- **THEN** it completes after 4 s

### Requirement: Scavenging stays faster
Each recipe that makes rope SHALL take at least three times the longest rope harvest hold and at least two units of input, so a rope that lies on the island is always the quicker one.

#### Scenario: The shipped numbers
- **GIVEN** the shipped harvest holds (rope: 3 s off a trap, 4 s off a wreck) and the two rope recipes
- **WHEN** they are compared
- **THEN** each recipe takes 12 s or more and two units
