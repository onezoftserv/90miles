## ADDED Requirements

### Requirement: What the guard calls out is read whole
The arrow to the raft, the arrows and names of the other players and the smoke inland SHALL keep clear of every call window on show, by the same rule they follow for a speech bubble. A call window SHALL be placed clear of every speech bubble on show, whoever is speaking, where the view has room for both. The same holds for exactly 1 player, offline.

#### Scenario: A call beside somebody who speaks
- **GIVEN** exactly 1 player, offline, somebody on the island who is speaking, and a soldier beside them
- **WHEN** the soldier calls out
- **THEN** neither the call nor the line covers any of the other

#### Scenario: The arrow to the raft
- **GIVEN** exactly 1 player, offline, and a call at the view's edge
- **WHEN** the arrow to the raft would be drawn over it
- **THEN** it waits until the call is gone
