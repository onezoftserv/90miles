## ADDED Requirements

### Requirement: Nobody follows the party to another island

An NPC placed on an island SHALL stand on that island only, known by its number and its layout together: the secret cay, which keeps the number of the island it was reached from, SHALL NOT stand that island's NPCs. This holds on every peer, for a player who joins later and for a run gone on with, and the same with one player offline.

#### Scenario: A lone player reaches the cay
- **GIVEN** one player offline on an island with NPCs
- **WHEN** they leave it for the secret cay
- **THEN** none of those NPCs stands on the cay

#### Scenario: A player joins on the cay
- **GIVEN** a host and a client on the secret cay
- **WHEN** another player joins
- **THEN** none of the three sees an NPC of the island left

### Requirement: A favour that would give nothing

The host SHALL refuse a favour whose only effect is to teach or lend a recipe the buyer already knows for good, before anything is taken and without using up its stock; the trader says so and the buyer's panel dims the row. The same with one player offline.

#### Scenario: The lashing is already known
- **GIVEN** a player, alone or with a team, who has learned `raft_amarre`
- **WHEN** they ask Tito for "Te tiro un cabo"
- **THEN** nothing leaves their hand, the one in stock is not sold, and Tito says they know it already

#### Scenario: The lashing is not known
- **GIVEN** a player who does not know `raft_amarre`
- **WHEN** they pay for "Te tiro un cabo"
- **THEN** they are lent it as before
