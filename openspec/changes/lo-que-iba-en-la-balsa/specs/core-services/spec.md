## ADDED Requirements

### Requirement: Going on keeps what came with a raft
Going on with a run SHALL count as still the player's the cloth or the empty cooler left by a bundle of a raft's cajón that has been opened, as long as one is still about. What a raft smashed by the hurricane left, and nobody has picked up, SHALL lie by the raft site again and SHALL NOT count as the player's. A run kept before SHALL still load. The same holds with exactly 1 player, offline.

#### Scenario: A jaba of a broken raft
- **GIVEN** a solo player whose raft came apart on landing, or was smashed by the hurricane later, with a jaba and a cooler in its cajón
- **WHEN** they close the game and go on, once or twice
- **THEN** what was tied up in them, the cloth and the empty cooler are there, each once

#### Scenario: What the storm left
- **GIVEN** a solo player whose raft the hurricane smashed, its driftwood and rope lying by the site
- **WHEN** they close the game and go on
- **THEN** as much driftwood and rope lie there again

#### Scenario: A rope already used
- **GIVEN** a solo player who landed with 1 rope, used it, and lost the raft to the hurricane, which left 1 rope
- **WHEN** they close the game without picking it up and go on
- **THEN** there is no rope in the bag and the storm's rope lies by the site
