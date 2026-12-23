## ADDED Requirements

### Requirement: A rope for a raft too loose to leave
A chain SHALL be able to name a loose-raft kit (`ChainData.loose_raft_kit`): when the party's raft lands there standing but under the line at which a launch is refused, the host lays the kit on the land nearest the raft, one pick-up per item. Every chain's kit is empty but the final bar's, which is one rope, so that with the bar's driftwood the raft can be mended once and launched. A raft that can launch finds no kit. With exactly 1 player, offline, the lone player finds the same rope.

#### Scenario: Solo lands on the bar with a raft that would be refused
- **GIVEN** a solo player, offline, whose raft lands on a final bar at under 30 integrity and above 0
- **WHEN** the island is loaded
- **THEN** the raft stands, one rope lies on the bar with its driftwood, and one mend takes the raft past the refusal line

#### Scenario: Solo lands on the bar with a raft that can leave
- **GIVEN** a solo player, offline, whose raft lands on a final bar at 30 integrity or more
- **WHEN** the island is loaded
- **THEN** no rope lies on the bar
