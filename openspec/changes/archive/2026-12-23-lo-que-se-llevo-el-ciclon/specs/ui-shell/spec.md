## ADDED Requirements
### Requirement: The hurricane says what it took
When the hurricane comes in, each player on the island SHALL read on the notice row, as soon as it is free, that it took a raft that was not tied down, that its remains lie on the shore and that the sea is coming for them, or how many points it shook off a tied one; and that it tore up the stills and rain catchers, if any stood.

#### Scenario: Solo, an untied raft
- **GIVEN** one offline player with an untied raft and a solar still on the storm key
- **WHEN** the hurricane comes in
- **THEN** they read that it took the raft because it was not tied, and then that it tore up what was making water

#### Scenario: Solo, a tied raft
- **GIVEN** one offline player whose tied raft has 60 points
- **WHEN** the hurricane comes in
- **THEN** they read that it shook 25 off it and that it held

### Requirement: The raft's list opens on the tie
While the hurricane is on its way and the raft can still be tied down, the raft's list SHALL open on the tie, before the mend.

#### Scenario: Solo, a worn raft before the storm
- **GIVEN** one offline player with an untied raft of 60 points and the hurricane warned
- **WHEN** they open the raft's list
- **THEN** the tie is highlighted, with the rope it needs
