## ADDED Requirements

### Requirement: The bale
The game SHALL have a bale (`fardo`, "Fardo"): a bundle wrapped in black plastic and tape whose contents are never named, that stacks 1, weighs 5 and has no use. It is found only adrift on a crossing (crossing "The bale adrift"), never laid as a pick-up by a chain, POI or layout, never in a trader's goods and never worth anything in a trade but to its owners (npcs-dialogue "The bale's owners: rob or trade"). It can be dropped and picked up again like any item. A solo player carries it alone.

#### Scenario: Solo carries the bale
- **GIVEN** one offline player with an empty bag who took the bale at sea
- **WHEN** their bag is read
- **THEN** it holds one bale and weighs 5

#### Scenario: Only adrift
- **GIVEN** the game's content
- **WHEN** every chain, POI, layout and trader is read for where a bale is laid or sold
- **THEN** none lays or sells it, and the bale's tuning floats it
