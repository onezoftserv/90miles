## ADDED Requirements

### Requirement: The other balseros' camp
A standing NPC with a balseros file SHALL be a group: the one who talks, and one or two mates drawn from the file's looks, the number and the looks drawn from the run seed and the island. *Los otros balseros* (`otros_balseros`) SHALL camp from island 2 to island 5 on the islands where the set piece `balseros_camp` rolls (50%, its own dice, never at run seed 0), always on the coast cay's fishing village, on at most two islands a run and never on the last. They stand on the beach or the dune by a palm, the mates within 4 tiles, beside a pile of what they have: 2 inner tubes, 2 coconuts and 2 driftwood. The first time they see a visible player within 8 tiles they call out, once an island. The camp is the same for one offline player as for four.

#### Scenario: Solo meets the camp
- **GIVEN** one offline player landing on an island where the camp rolls
- **WHEN** the island's people are stood
- **THEN** the talker stands on the sand with one or two mates and their pile, and can be talked to and traded with

#### Scenario: The village always has them
- **GIVEN** a run whose coast cay is the fishing village
- **WHEN** the party lands there
- **THEN** the camp stands whatever its roll

#### Scenario: No camp on the first or the last island
- **GIVEN** any run seed
- **WHEN** the party stands on island 1 or the last one
- **THEN** no camp stands there

### Requirement: The other balseros compete
By day, every 45 s, one mate SHALL walk to the nearest coconut on a palm or piece of driftwood the island laid, within 24 tiles, take one unit if it is still there, and carry it to the pile. They SHALL take at most 3 units of each a stay, never a palm's last coconut, never from the last 3 of an item lying for each player of the party, never a thing a player laid down, and never one within 3 tiles of a living player.

#### Scenario: A mate takes driftwood
- **GIVEN** one offline player far from a piece of driftwood the island laid, by day
- **WHEN** a mate's walk reaches it
- **THEN** that pick-up has one unit less and, once the mate is back, the pile one more

#### Scenario: What a player laid down is the player's
- **GIVEN** one offline player who dropped driftwood on the sand
- **WHEN** the mates look for driftwood
- **THEN** they never take it

#### Scenario: Standing by it keeps it
- **GIVEN** one offline player standing within 3 tiles of a piece of driftwood
- **WHEN** a mate reaches it
- **THEN** the mate goes back with nothing

### Requirement: Helping the other balseros
Their favour SHALL ask for 2 rope to lash their raft and pay an inner tube and 10 Ánimo to the player who hands them over, once a run. Done, their prices drop to a friend's.

#### Scenario: Solo gives the rope
- **GIVEN** one offline player who has met them and carries 2 rope
- **WHEN** the player talks to them again
- **THEN** the rope goes, the player has an inner tube and 10 more Ánimo, and the favour is done for the run

### Requirement: Robbing the other balseros
A 2 s hold on the pile SHALL give the robber everything in it (what does not fit lies at the pile), take 20 Ánimo from every living player on the island and set the run flag `balseros_robados`. The pile holds the starting goods less what the party bought plus what the mates brought. From then on the group SHALL NOT trade, ask or take a favour, or chat; its talk says it remembers. On a later island it keeps no pile in sight and calls the party thieves when it sees them.

#### Scenario: Solo robs them
- **GIVEN** one offline player beside the untouched pile
- **WHEN** the player holds *Robarles* for 2 s
- **THEN** the player has the 2 inner tubes, 2 coconuts and 2 driftwood, has lost 20 Ánimo, and the pile is gone

#### Scenario: What was bought is not robbed twice
- **GIVEN** one offline player who bought one of the two inner tubes
- **WHEN** the player robs the pile
- **THEN** it gives one inner tube

#### Scenario: They remember on the next island
- **GIVEN** one offline player who robbed them on one island
- **WHEN** the player meets them on a later one
- **THEN** there is no pile, they call the player a thief, and a talk opens no trade
