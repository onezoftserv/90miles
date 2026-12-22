## ADDED Requirements

### Requirement: What people asked, in the libreta
Ashore, the libreta page SHALL show "Lo que te pidieron" ("What they asked of you") under the ways off, with one line for each thing this peer's player was asked and can still do here. An open favour whose offer this player heard is listed, in its step's journal text, while the NPC stands on this island or travels with the party and the island has what it asks for; a step that asks for one item ends with have/need. A favour taken by hand (one with no reminding lines) is listed once the player has met the NPC and carries what it wants. A companion's status that things cure is listed with have/need of each. Done favours and those of someone left behind are not listed, and with nothing to list the block is absent. It reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, the wood for the trap
- **GIVEN** one offline player whom Ramón asked for 2 driftwood and who carries 1
- **WHEN** they open the libreta
- **THEN** it reads "Llévale a Ramón 2 de madera de la costa. 1/2."

#### Scenario: Done, and the next one
- **GIVEN** that player after handing him the wood
- **WHEN** they open the libreta
- **THEN** the wood is gone and his four traps are listed, 0/4

#### Scenario: Dayana's ankle
- **GIVEN** one offline player with Dayana limping along and nothing for her ankle
- **WHEN** they open the libreta
- **THEN** it reads "Dayana (tobillo partido): 0/1 Sábila, 0/1 Trapo." until she is splinted

#### Scenario: Only whoever was asked
- **GIVEN** a host and a client whose player Ramón asked for his traps (with 1 player it is that player)
- **WHEN** both open the libreta
- **THEN** the client's lists them and the host's does not

#### Scenario: Solo, left for later
- **GIVEN** one offline player whom Ramón asked for wood, who leaves the run for later
- **WHEN** they go on with it
- **THEN** the libreta still lists what he asked
