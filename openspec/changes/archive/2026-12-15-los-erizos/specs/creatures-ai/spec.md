# Spec Delta

## ADDED Requirements

### Requirement: Static hazard: the urchin field
Fields of sea urchins SHALL lie in the reef islands' shallows. A field SHALL never move. A player who stands or wades within its reach SHALL take its damage and bleed, once per bristle (its retreat time); a player swimming over it SHALL NOT. A field SHALL be visible and named on first sight, and SHALL break when struck down to 0 health. Solo alternative: none needed; one player walks round, swims over or wears sandals.

#### Scenario: Solo, barefoot and with sandals
- **GIVEN** exactly one offline player on a reef island with an urchin field in the shallows
- **WHEN** they step on it barefoot
- **THEN** they lose health and bleed
- **WHEN** they put on tire sandals and step on it again after its bristle
- **THEN** nothing happens

#### Scenario: Standing in it
- **WHEN** a barefoot player stays on a field
- **THEN** they are pricked once, then again only after its bristle ends

### Requirement: Worn gear negates a creature
A creature's ITEM_WORN → NEGATE counter SHALL stop its harm to a player who wears a named item (or an item with a named tag). Carried and not worn, the item SHALL NOT.

#### Scenario: Sandals in the bag
- **GIVEN** a player carrying tire sandals without wearing them
- **WHEN** they step on an urchin field
- **THEN** they are pricked
