## MODIFIED Requirements

### Requirement: Join timeout
A backend's profile SHALL be able to set a join timeout: a join that has not reached the host and agreed on the version in that time fails and the game goes offline. ENet sets 10 s. When the host's socket never answered, the reason is timed out; when it answered and never said its version, the copies differ. Solo has no join to time out.

#### Scenario: A join nobody answers
- **GIVEN** the ENet backend and nobody at the address
- **WHEN** 10 s pass
- **THEN** the join fails as timed out, the game is offline, and the join screen says nobody answered and what to check

#### Scenario: A host from before versions met
- **GIVEN** a host whose copy never says its version
- **WHEN** 10 s pass
- **THEN** the join screen says the two copies are not the same

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown or join dropped). Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it, never text from the platform; a failure with no reason shows "No se pudo conectar.". Solo cannot fail this way.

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

## ADDED Requirements

### Requirement: Versions meet before the session
Two copies of the game SHALL compare their version number and a stamp of their network messages and content names as soon as they connect, before any message of the session. When either differs the client leaves with the reason, naming both numbers if the numbers differ, and the host's party never sees it. Solo compares nothing.

#### Scenario: Another version
- **GIVEN** a host on version 0.2 and a client on 0.1
- **WHEN** the client joins
- **THEN** its join screen names 0.1 and 0.2 and says they have to be the same, and the host's lobby lists nobody new

#### Scenario: The same copy
- **GIVEN** a host and a client of the same copy
- **WHEN** the client joins
- **THEN** it reaches the lobby as before

#### Scenario: Alone
- **GIVEN** exactly 1 player who picks "Jugar solo"
- **WHEN** the run starts
- **THEN** no port is opened and no version is compared
