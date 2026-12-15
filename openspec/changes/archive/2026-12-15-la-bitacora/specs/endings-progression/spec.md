## ADDED Requirements

### Requirement: Run log
Each install SHALL keep its last 8 runs, newest first, in its profile: run number, islands reached, days, whether the party landed, and how the run ended. The Recuerdos page SHALL show the last 4. A malformed entry in the file SHALL be dropped, not shown. Solo and co-op log the same way; nothing is synced between peers.

#### Scenario: Solo run logged
- GIVEN exactly one player offline
- WHEN a run that reached island 3 on day 2 ends with the player drowned
- THEN the Recuerdos page's Bitácora shows that run first, with island 3, day 2 and the cause

#### Scenario: Log bound
- GIVEN a profile with 8 logged runs
- WHEN another run ends
- THEN the profile still holds 8, and the oldest is gone
