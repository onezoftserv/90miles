## ADDED Requirements

### Requirement: The lap ignores the tide
A patrol boat's loop SHALL be worked out from the island's ground as built, whatever the tide is at the time, on every peer and offline with 1 player.

#### Scenario: Low and high tide
- **WHEN** a loop is built from the ground with the tide in, and again from the same ground with the tide out
- **THEN** both are the loop of the ground as built

#### Scenario: Peers that arrived at different tides
- **WHEN** a client lands on the mangrove with the host, the tide turns, and another player joins
- **THEN** each patrol boat has the same loop on all three

### Requirement: Smoulder dice from the seed on every island
The lights' keeper SHALL stay in the session when the party travels, drop the last island's lights and smoke, and roll the new island's smouldering scrub from the run's seed and the island's number.

#### Scenario: One player travels
- **WHEN** 1 player with a flare burning travels to the second island
- **THEN** the same keeper stands in the session with no flare, and its dice are seeded from the run's seed and island 2
