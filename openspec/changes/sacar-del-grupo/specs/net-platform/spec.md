## MODIFIED Requirements

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown, join dropped, a house's address, no answer from outside, nobody called back or put out). Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it; one with no reason shows "No se pudo conectar.". Solo cannot fail this way.

#### Scenario: ENet wording kept
- **GIVEN** UDP port 7777 already taken on the machine
- **WHEN** the player picks "Hospedar partida"
- **THEN** the title stays and its panel says port 7777 could not be opened and to close the other game

#### Scenario: Full session
- **GIVEN** a backend that refuses a join because the session is full
- **WHEN** the player joins
- **THEN** the join screen says "La partida está llena: ya van cuatro. Cuando alguien se baje, prueba otra vez." and the game is offline

#### Scenario: Every reason has a line
- **GIVEN** the shipped table
- **WHEN** each reason other than none and cancelled is looked up
- **THEN** it has a non-empty Spanish line and an English line

#### Scenario: Lost before getting in
- **GIVEN** a client still on "Conectando…"
- **WHEN** the host goes away
- **THEN** the join screen says the connection was cut and "Conectar" tries again

#### Scenario: The house's address from another house
- **GIVEN** a host's address such as 192.168.0.20 and a player whose computer is on no network like it
- **WHEN** the join times out
- **THEN** the join screen says that address only works inside the host's house and which invitation to ask for

#### Scenario: A public address with the router closed
- **WHEN** a join to a public address on port 7780 times out
- **THEN** the join screen says that, with the game open and today's invitation, it is the router or the Windows of the host's house, and that there is "Toc, toc", or UDP port 7780 for the host to open by hand

#### Scenario: Nobody called back
- **GIVEN** a friend waiting with "Toc, toc"
- **WHEN** the wait ends and the host's game never called
- **THEN** the line says that ten minutes went by and the message is no good now, to ask the router before the next one if the host had pasted it and both addresses are today's, and that between some houses it cannot be done

#### Scenario: Put out of the group
- **GIVEN** somebody whom this host put out earlier in the evening
- **WHEN** they join again
- **THEN** the join screen says that whoever hosts put them out and that they cannot come back into this game, and the game is offline

#### Scenario: Exactly 1 player, offline
- **GIVEN** exactly 1 player who plays alone
- **WHEN** their run starts
- **THEN** no reason is set and no line of the table shows
