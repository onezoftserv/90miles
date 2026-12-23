## ADDED Requirements

### Requirement: No find lies in the raft's site
A find that the map of a drawn island (the sandbar, the coast cay, the secret cay, and their other faces) puts on the ground the picture of the raft's site covers SHALL be laid beside it, on the nearest free land at least a tile away from that ground and not north of where it lay (there the words over whoever works at the site would cover it), at the water's edge when it lay there, the same on every peer. When there is no such land within twelve steps it SHALL stay where the map put it. The map, the seeds and every other find do not change, and a generated island lays its finds by its own rules. On every island a salt crust or the old net ("Salt crusts and the old net") that the dice put on that ground, a tile from it or on a find laid beside it SHALL lie on the nearest cell its own rules allow instead, so whoever comes to work at the raft is offered the raft. The same with exactly 1 player, offline.

#### Scenario: Solo on the sandbar
- **GIVEN** exactly one player offline on the sandbar, whose map draws a board and a rope where the raft goes up
- **WHEN** the island is built
- **THEN** neither lies in the site, both lie on free sand within a few steps of it, and all the island's finds are there

#### Scenario: Solo, salt by the last raft
- **GIVEN** exactly one player offline on a final sandbar whose dice put a salt crust beside the raft's site
- **WHEN** they stand at the site
- **THEN** the words over them offer the raft, and the crust lies farther along the water
