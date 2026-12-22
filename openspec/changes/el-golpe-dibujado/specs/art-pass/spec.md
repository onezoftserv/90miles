# Spec delta: art-pass

## ADDED Requirements

### Requirement: The big swell's crest
The big swell SHALL be drawn as a breaking wave the whole height of the sea in view, foam behind it and its dark face the way it goes, with no gap along its lip. Its lip SHALL be at the deck's near side as the swell lands. After that it rolls on the same way under the vessel and dies away within two seconds. Drawing only: when it lands and whom it throws are the crossing's. With exactly 1 player, offline, it is the same.

#### Scenario: One comes from the west at a lone rider
- **GIVEN** one offline player on a raft and a swell called from the west
- **WHEN** it comes, lands and passes
- **THEN** a wave facing east reaches the deck's west side as the raft is shoved, goes on under the deck thinner and thinner, and is gone

### Requirement: The cut trail
The trail cut through the mangrove SHALL be drawn as one path of trodden mud with cut stems along it: a cut cell's mud reaches a side only where the next cell on that side is cut too. Every peer draws the same path. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: A lone player finds the way back
- **GIVEN** one offline player who cut a trail with a corner in it through the mangrove
- **WHEN** they look at it
- **THEN** it is one path that turns the corner and stops at its two ends
