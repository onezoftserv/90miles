# Spec Delta

## ADDED Requirements

### Requirement: The tide is heard
Each peer SHALL play, from the island's tide it already holds: `tide_flood` once as the tide comes in and `tide_ebb` once as it goes out, placed at the tidal ground (band, cave chamber, mangrove rim, tide pools) nearest its player and not at all beyond hearing; `big_splash` once if its player stands in the cave's chamber as the tide comes in; `tide_surge` once as the king tide comes in, placed at its nearest flooded cell, and `tide_ebb` as it goes out; `tide_surge` once for each step of the last tide on the final bar, unplaced, the last step `tide_last_db` louder; and `tide_surge` once for each rise of the hurricane's surge, unplaced, and `tide_ebb` once when it falls to nothing. A tide first seen (a new island) only seeds. Every id SHALL be a one-shot of the standard sound bank.

#### Scenario: The tide turns
- **GIVEN** one player offline standing near the sandbar's band at low tide
- **WHEN** the clock passes the next turn, then the one after
- **THEN** `tide_flood` is played once from the band, then `tide_ebb` once

#### Scenario: Caught in the chamber
- **GIVEN** a solo player standing in the cave's chamber at low tide
- **WHEN** the tide comes in
- **THEN** `tide_flood` and `big_splash` are played

#### Scenario: The last tide
- **GIVEN** a solo player on the final bar
- **WHEN** the last tide takes its first step, then its last
- **THEN** `tide_surge` is played once at its bank level, then once `tide_last_db` louder

#### Scenario: Far inland
- **GIVEN** a solo player beyond the hearing distance of every tidal cell
- **WHEN** the tide turns
- **THEN** nothing is played

### Requirement: The tide cues never change the simulation
The tide cues SHALL write nothing to the session, its bodies or the tide keeper, add no synced property or RPC and draw no random number.

#### Scenario: Reading only
- **GIVEN** a solo player after the tide has turned
- **WHEN** the cues run three times
- **THEN** the tide, the ground's revision and the player's meters are what they were
