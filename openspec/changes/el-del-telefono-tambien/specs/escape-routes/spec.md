## ADDED Requirements

### Requirement: A friend at their phone is ashore too
When a launch would leave ashore a living, free friend whose phone has said that they left the game for a moment, the prompt SHALL name them and the first press SHALL only warn, as with a friend who is playing. A friend whose line fell and said nothing SHALL ask for no second press. Solo: there is no friend to leave, and the first press goes.

#### Scenario: A message in the middle of a launch
- **GIVEN** Yuni and chela beside a built raft, and Papo 20 tiles away, whose phone has said that he is in another app
- **WHEN** Yuni holds the launch
- **THEN** the prompt names Papo, the raft stays and Yuni reads that he stays
- **AND** a second press within 6 s leaves without him

#### Scenario: A line that fell
- **GIVEN** the same, but Papo's line fell and his game said nothing
- **THEN** the prompt does not name him, and the first press goes

#### Scenario: Solo goes at once
- **GIVEN** exactly 1 player, offline, beside a built raft that nobody watches
- **WHEN** they hold the launch
- **THEN** the raft leaves at the first press
