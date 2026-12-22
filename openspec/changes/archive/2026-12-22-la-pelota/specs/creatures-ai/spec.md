## ADDED Requirements

### Requirement: A weapon that is thrown
A landed hit with a thrown weapon that lands SHALL take one of it from the hand and lay it by what it hit, at the first place a player can stand on back towards the thrower. With no such place, or with nothing in reach, it SHALL stay in the hand. Its damage SHALL follow the thrower's THROWN_DAMAGE factor instead of the melee one. The host decides it and every peer sees it. Solo: one offline player throws and fetches it by the same rules.

#### Scenario: Thrown at a crab
- **GIVEN** a lone player with the old baseball in hand and a land crab five tiles off
- **WHEN** the player attacks
- **THEN** the crab is hurt, the hand is empty, and one ball lies on ground the player can stand on

#### Scenario: Over deep water
- **GIVEN** a target over deep water beyond the sand
- **WHEN** the ball hits it
- **THEN** the ball lies at the edge of the sand

#### Scenario: Nothing in reach
- **GIVEN** a lone player with the ball in hand and no creature within its reach
- **WHEN** the player attacks
- **THEN** the ball stays in the hand
