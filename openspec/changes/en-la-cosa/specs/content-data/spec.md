## ADDED Requirements

### Requirement: The landed-together condition
Content SHALL be able to ask whether the actor has reached Florida with an NPC before: the condition kind `LANDED_WITH` holds when in at least `amount` (1 when it says less) finished runs before this one the actor's party landed with the NPC `ref_id` ashore beside them, as their own profile counted it and the host checked it. `negate` turns it round. The kind goes after the existing ones, so content saved before keeps its meaning. Solo: read the same with one player.

#### Scenario: Solo, one landing
- **GIVEN** one offline player whose profile counts one landing with Papo
- **WHEN** `LANDED_WITH` is checked for Papo with an amount of 1, and with an amount of 2
- **THEN** it holds for the first and not for the second

#### Scenario: A claim that is not checked by anybody else
- **GIVEN** a client that says it landed 100000 times with Papo and three with somebody who does not exist
- **WHEN** the host takes what its profile brings
- **THEN** Papo's count is the most the host allows and the other is dropped

#### Scenario: Older content keeps its kinds
- **GIVEN** the shipped content
- **WHEN** it loads with the new kind added
- **THEN** every condition saved before reads the same kind as before
