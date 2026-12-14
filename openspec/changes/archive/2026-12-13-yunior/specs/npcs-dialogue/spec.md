## MODIFIED Requirements

### Requirement: The companion lot
Which companions stand in a run SHALL be planned once from the run seed (sha256 of the seed and the NPC id, never the engine's random numbers), the same on every peer and after a restart. A companion takes part through its first ON_GENERATE spawn rule when that rule names no route. Each one SHALL roll its rule's chance and stand on one island of its rule's range. When none rolls, the one whose draw came nearest its chance SHALL stand anyway, and at most 3 SHALL stand. A companion whose rule names a route (Papo) is not in the lot. A companion whose rule has its own roll (`own_roll`: Yunior) is not in the lot either and does not count toward its 3: it SHALL roll its own chance from the run seed with the lot's draws and stand on one island of its range, or on none. It works the same for one offline player.

#### Scenario: Every run meets someone
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** between 1 and 3 companions stand, each on one island of its range

#### Scenario: The same seed, the same plan
- **GIVEN** two plans of the same run seed
- **WHEN** they are compared
- **THEN** they are equal

#### Scenario: Yunior rolls apart
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** Yunior is not in it, and his own roll stands him on one island of 2 to 5 or on none, the same for the same seed

## ADDED Requirements

### Requirement: Yunior hides on a cay
Yunior (`resources/npcs/yunior.tres`, age 12) SHALL stand alone on the island of 2 to 5 that his own roll picks (chance 0.4), on a scrub or dune cell a player can walk to from the landing, at most once a run. His lines, rule, needs, fear and ending roles SHALL be data (`resources/npcs/yunior.tres`, `dialogue/yunior_*.tres`), and his NPC SHALL name *El Niño* as its arrival ending.

#### Scenario: Found hiding
- **GIVEN** one offline player on the island Yunior's roll picked
- **WHEN** the island loads
- **THEN** Yunior stands on a scrub or dune cell of it, and on no other island of the run

### Requirement: Yunior joins when fed
A talk with Yunior's standing figure SHALL play his greeting on a player's first talk and then: with nothing to eat in hand, his ask for food, and he stays; with food he will not eat in hand (raw or poisonous, rotten, an unknown plant), his refusal, and he stays, the food kept. While a player holds food at his figure, the prompt SHALL read "Darle de comer a Yunior" ("Feed Yunior"). With food he eats in hand, the host SHALL take one from the held slot and he SHALL join the party with his hunger raised by the food's gain, saying his joining line. Solo: a lone player feeds him from their own bag.

#### Scenario: Hungry, he asks
- **GIVEN** one offline player with nothing in hand beside Yunior
- **WHEN** they talk to him
- **THEN** he greets them, asks for food and does not join

#### Scenario: A cooked fish
- **GIVEN** one offline player holding a cooked fish beside Yunior, who starts at hunger 15
- **WHEN** they hold interact on him
- **THEN** the fish is gone, he joins at hunger 50 and says his joining line

#### Scenario: A raw fish
- **GIVEN** one offline player holding a raw fish beside Yunior
- **WHEN** they hold interact on him
- **THEN** the fish stays in the bag, he says he will not eat it and does not join

### Requirement: Yunior follows his first feeder
A companion whose follow mode is FIRST_FEEDER SHALL walk after the player who fed it first while that player is alive and on the island, and after the nearest player otherwise. When its feeder is dead or off the island, the next player to feed it SHALL become its feeder. Solo: the lone player is his feeder.

#### Scenario: Two players
- **GIVEN** a host and a client, and the client's player fed Yunior first
- **WHEN** the host's player stands nearer him than the client's
- **THEN** he walks after the client's player

### Requirement: Yunior's needs
Yunior SHALL eat half rations (hunger at the players' rate ×0.5) and start at hunger 15, with 60 health and a flask of 40. He SHALL take no seat on any vessel, so he rides any vessel the riders fit on, a full turtle included. A swimmers' route longer than 12 tiles SHALL leave him behind, and he says so as it leaves. Left behind, every living player SHALL lose 20 morale.

#### Scenario: He fits anywhere
- **GIVEN** the turtle (two seats) with two players riding it
- **WHEN** the boarding rule is asked about Yunior
- **THEN** he may ride, and a companion who takes a seat may not

#### Scenario: Too far to swim
- **GIVEN** the binoculars-and-swim route, longer than 12 tiles of swimming
- **WHEN** the boarding rule is asked about Yunior
- **THEN** he may not ride it and refuses it

### Requirement: Sharks scare Yunior
A companion with panic creatures SHALL, on the host, when a living creature of its list comes within its panic range while it stands ashore, cost every living player its panic morale and call out its `shark_panic` line, once per creature per landing. Yunior: reef sharks and El Tigre within 6 tiles, −10 morale. Solo: the lone player loses the morale.

#### Scenario: A reef shark in the shallows
- **GIVEN** one offline player with Yunior on a reef cay
- **WHEN** a reef shark comes within 6 tiles of him, and stays
- **THEN** the player's morale falls by 10 once and he shouts

### Requirement: Yunior in the endings
When Yunior arrives, *El Niño* SHALL be the ending (los-finales' order). Lost, his phone SHALL lie on the empty chair in *Los que llegamos*, and *Solo* SHALL show the last trace he left (its `last_wall` slot: the scene's own `loss` slot reads only the scene's lines).

#### Scenario: He made it
- **GIVEN** a run whose fates say Yunior arrived
- **WHEN** the ending is picked
- **THEN** it is *El Niño*

#### Scenario: Lost on the way
- **GIVEN** a run whose fates say Yunior died and another companion arrived
- **WHEN** *Los que llegamos* is read
- **THEN** its empty chair holds his phone, set in the sun to charge
