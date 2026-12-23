## MODIFIED Requirements

### Requirement: Poison and burns drain health
While a player is poisoned or burnt by an item (crafting-inventory "Harm from items"), the host SHALL take the effect's health evenly over its time, every tick, so the loss is a drain and not a hit. Like bleeding, it never takes the last point: at 1 health or less it takes nothing, so it never downs or kills and names no cause of death. Starting it again while it is on starts its time again; a cure ends it and its drain at once; when its time is up it ends on its own. A loss of health spread over time, or a meter drain made faster, whose cause is poison (the manchineel, the lionfish's spines) SHALL be the POISON status while it runs: the status and its time start with it, and a cure ends it with everything it was still doing. Unlike a status's own drain it keeps the numbers and the death of its item (the manchineel can kill). A loss or a faster drain with any other cause (rotten food's health, taken over 20 s) is no poison and no cure of poison touches it. Solo the same, offline.

#### Scenario: Poison at low health
- **GIVEN** a solo player, offline, at 5 health
- **WHEN** they are poisoned by canned meat and 40 s pass
- **THEN** they have 1 health and are neither down nor dead

#### Scenario: The guao's burn
- **GIVEN** a solo player at 100 health
- **WHEN** they pick up a guao and 10 s pass
- **THEN** they are burnt and have 95 health; sábila ends the burn

#### Scenario: Solo, the noni ends the manchineel
- **GIVEN** a solo player, offline, at 100 health who ate a manchineel 6 s ago
- **WHEN** they eat a noni
- **THEN** no more health is owed, their thirst drains as before and they are not poisoned

#### Scenario: Solo, the noni and the lionfish
- **GIVEN** a solo player, offline, with every meter full who brushed a lionfish
- **WHEN** they eat a noni
- **THEN** it is not refused: the poison and its thirst end

### Requirement: Sting and poison time on every peer
The host SHALL keep each player's sting time left, poison time left, and the time the latest dose of poison left when it started, in plain meter properties synced like the other meters, each set to 0 when its status ends. Clients only read them. The time of a manchineel's poison or a lionfish's venom is poison time like any other. A late joiner gets them with the rest of the player's state. With exactly 1 player, offline, the properties are the host's own and nothing is sent.

#### Scenario: A client reads the poison time
- **GIVEN** a host and a client, the client's player poisoned on the host by a 40 s dose 20 s ago
- **WHEN** the client's game reads its own player's poison time and its length
- **THEN** it reads 20 s of 40 s, to within one sync interval

#### Scenario: Solo poison until cured
- **GIVEN** a 1-player run, offline, whose player is poisoned with no time given
- **WHEN** the game reads the poison time
- **THEN** it reads 0, and the poison lasts until cured

#### Scenario: A client eats a manchineel
- **GIVEN** a host and a client whose player eats a manchineel
- **WHEN** the client's HUD and the host's copy of a poisoned teammate are read
- **THEN** "Envenenao" shows with its 60 s on the client's own screen, a teammate's poison is on their body on every screen, and both end when the host lands the noni
