## ADDED Requirements

### Requirement: Prey at bay never keeps the run bot ashore
Every policy of the run bot but the idle one SHALL step away from prey at bay only within the reach of its bite and 0.2 tiles more, for it comes after nobody. With its raft ready, no squall about and no boat that sees it, the bot SHALL put to sea all the same, though the animal can bite it. With exactly 1 player, offline, the same holds.

#### Scenario: An iguana two tiles from the raft
- **GIVEN** a careful bot alone, offline, beside its finished raft, with nothing at sea to wait for
- **WHEN** an iguana with no way out stands at bay 2.1 tiles from the raft
- **THEN** the raft puts to sea within a minute

#### Scenario: One in reach of the raft
- **GIVEN** the same bot, with the iguana 0.8 tiles from the raft
- **WHEN** the raft can go
- **THEN** it goes

#### Scenario: Nowhere to go yet
- **GIVEN** the same iguana and a bot that is waiting
- **WHEN** the bot is in reach of its bite
- **THEN** it steps back, and no farther than the bite and its margin
