## MODIFIED Requirements

### Requirement: Join timeout
A backend's profile SHALL be able to set a join timeout: a join that has not reached the host and agreed on the version in that time fails and the game goes offline. ENet sets 10 s. When the host's socket never answered, the reason is timed out, or the one the backend gives for that kind of address; when it answered and never said its version, the copies differ. Solo has no join to time out.

#### Scenario: A join nobody answers
- **GIVEN** the ENet backend and nobody at the address
- **WHEN** 10 s pass
- **THEN** the join fails as timed out, the game is offline, and the join screen says nobody answered and what to check

#### Scenario: A host from before versions met
- **GIVEN** a host whose copy never says its version
- **WHEN** 10 s pass
- **THEN** the join screen says the two copies are not the same

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown, join dropped, a house's address or no answer from outside). Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it; one with no reason shows "No se pudo conectar.". Solo cannot fail this way.

#### Scenario: ENet wording kept
- **GIVEN** UDP port 7777 already taken on the machine
- **WHEN** the player picks "Hospedar partida"
- **THEN** the title stays and its panel says port 7777 could not be opened and to close the other game

#### Scenario: Full session
- **GIVEN** a backend that refuses a join because the session is full
- **WHEN** the player joins
- **THEN** the join screen says "La partida está llena." and the game is offline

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
- **THEN** the join screen says the host has to open UDP port 7780 on their router and let the game through on Windows
