## ADDED Requirements

### Requirement: Whether a body is at sea is asked of the crossings
Asking whether a body stands on the sea of a crossing SHALL go through the crossings alone and never through the other nodes of the session. A crossing SHALL count from when it joins the session, also before it has its plan, until it ends or is freed.

#### Scenario: Setting off (1 player)
- **WHEN** the only player's crossing has joined the session and its plan has not come yet
- **THEN** whoever stands on its sea is at sea, and whoever is on the island is not

#### Scenario: Across (1 player)
- **WHEN** that crossing ends
- **THEN** nobody is at sea on it
