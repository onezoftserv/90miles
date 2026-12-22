## MODIFIED Requirements

### Requirement: A kit for a landing with no raft
A chain SHALL be able to name a kit (`ChainData.raftless_kit`) that its island's build site holds when the party lands there with no raft standing: after a swim, a carrier's ride, a release or a raft broken at sea, and on top of the salvage when the landing took the raft apart (each item up to the larger of the two). The host puts it in the site as deposits, never past what the site asks. Every chain's kit is empty but the final bar's.

#### Scenario: Solo swims to the bar and still builds a raft
- **GIVEN** a solo player, offline, landing on a final bar with no raft
- **WHEN** the player brings the bar's six pieces of driftwood to the site
- **THEN** the site is finished and a raft stands on it

#### Scenario: Solo, the landing takes the raft apart on the bar
- **GIVEN** a solo player, offline, whose raft ends its crossing to the final bar at 20 and is worn to 0 by the landing
- **WHEN** the player reaches the site
- **THEN** the raft's inputs are all in, no work is done, and the player can finish it alone though the bar holds no rope
