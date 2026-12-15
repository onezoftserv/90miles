## ADDED Requirements

### Requirement: Hazards you step on
A hazard that never moves SHALL hurt a player who walks onto it barefoot: its damage, then its contact effects when it has any (the fire ants' venom) or bleeding when it has none (urchins, the stingray). A player wearing an item its worn-item counter names (tire sandals) SHALL be spared, and so SHALL a player who crouches or crawls onto a hazard with a crouching counter (the stingray). A spared player stays spared only while they stay on it.

#### Scenario: A lone player steps on fire ants
- **GIVEN** one offline player, barefoot, on the coast cay
- **WHEN** they walk onto an ant mound on the dune
- **THEN** they lose a little health and are poisoned for a while, and do not bleed

#### Scenario: A lone player shuffles past a stingray
- **GIVEN** one offline player, barefoot, in a reef's shallows
- **WHEN** they crouch onto the buried stingray
- **THEN** nothing happens
- **AND** when they step off and walk back onto it, they are hurt and bleed
