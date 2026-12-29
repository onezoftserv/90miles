## ADDED Requirements

### Requirement: The run bot's party goes to the family's bed together
With friends, a careful run bot SHALL set out for the family's bed only when every friend who can act lies in the bed already or is worn enough for it too. Otherwise it SHALL go on with its own work, the raft included. After a hit wakes it in the bed, it SHALL leave the bed alone for as long as after a refusal. With exactly 1 player, offline, nobody waits: the bot SHALL go whenever it is worn enough.

#### Scenario: One worn friend of four
- **GIVEN** four careful bots after the hurricane, one of them hungry and three rested
- **WHEN** the hungry one chooses what to do
- **THEN** it does not go to the bed

#### Scenario: Everybody is worn
- **GIVEN** four careful bots after the hurricane, all worn, one of them in the bed already
- **WHEN** another one chooses what to do
- **THEN** it goes to the bed

#### Scenario: A hit in the bed
- **GIVEN** one bot alone, offline, worn, that a hit just woke in the bed
- **WHEN** it chooses what to do
- **THEN** it does not go back to the bed until 30 s have passed

#### Scenario: One player
- **GIVEN** one bot alone, offline, worn after the hurricane
- **WHEN** it chooses what to do
- **THEN** it goes to the bed
