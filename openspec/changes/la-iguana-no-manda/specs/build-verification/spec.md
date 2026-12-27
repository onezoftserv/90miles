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

### Requirement: The run bot goes round what never leaves its place
Once a creature that keeps to its hole (a boa, a crocodile) has shown itself, the ways every policy of the run bot but the idle one walks SHALL go round it where there is another way. After 10 s of stepping back in one task from a creature that never leaves its place, the bot SHALL leave what it went for and not go for it again on that island, unless that is the raft, its site, or somebody who needs its help. An errand to a spot, and not to a thing, is not left for this. With exactly 1 player, offline, the same holds.

#### Scenario: A boa on the way
- **GIVEN** a careful bot alone, offline, eight tiles from a rope over open sand
- **WHEN** a boa rises half way there
- **THEN** the bot goes round it and has the rope within 20 s

#### Scenario: A boa beside the find
- **GIVEN** the same bot, with the rope on the boa's hole
- **WHEN** it has stepped back from it for 10 s
- **THEN** it leaves that rope and goes on with something else
