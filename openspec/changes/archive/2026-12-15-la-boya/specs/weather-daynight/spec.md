# Spec Delta

## ADDED Requirements

### Requirement: The last tide on a variant
An island whose chain is submerged at high tide SHALL flood by rings whatever its ground: on the buoy the sea climbs the deck from its rim as it climbs the bar from its edge, so the rim goes under at the first step (180 s), all but the middle at the second (270 s), and the whole deck at the last (360 s), when the raft leaves. A variant MAY carry its own lines and weather-window hints for the steps. Where it carries them, each player says the variant's line and the weather window shows the variant's hint at each step, and otherwise the tuning's. With exactly 1 player, offline, the same steps come at the same times and are said by that player.

#### Scenario: Solo, the deck floods
- **GIVEN** exactly one offline player on a pinned buoy
- **WHEN** 180 s, then 270 s, then 360 s pass on the host's clock from the landing
- **THEN** the deck's rim reads as shallows after the first step, every deck cell but the middle after the second, and at the last the raft leaves with the player on board

#### Scenario: The buoy's own lines
- **GIVEN** a buoy's first flood step
- **WHEN** it comes
- **THEN** the player's line and the weather window's hint are the buoy's (about the swell over the deck), not the bar's
