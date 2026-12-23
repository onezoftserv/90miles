## MODIFIED Requirements

### Requirement: Versions meet before the session
Two copies of the game SHALL compare their version number and a stamp of their network messages and content names as soon as they connect, before any message of the session. Each SHALL also say which older releases it may meet, and two copies whose numbers differ SHALL play together when either names the other, whatever their stamps. When neither does, or the numbers are the same and the stamps differ, the client leaves with the reason, naming both numbers if the numbers differ, and the host's party never sees it. A copy SHALL skip what it does not know in the other's hello, up to 4096 bytes. Solo compares nothing.

#### Scenario: Another version
- **GIVEN** a host on version 0.2 and a client on 0.1, and neither names the other
- **WHEN** the client joins
- **THEN** its join screen names 0.1 and 0.2 and says they have to be the same, and the host's lobby lists nobody new

#### Scenario: A newer copy that names the older
- **GIVEN** a host on build 0.1.950 that names 0.1.900, and a client on build 0.1.900 that names nobody
- **WHEN** the client joins, or the 0.1.900 hosts and the 0.1.950 joins
- **THEN** it reaches the lobby

#### Scenario: The same copy
- **GIVEN** a host and a client of the same copy
- **WHEN** the client joins
- **THEN** it reaches the lobby as before

#### Scenario: Alone
- **GIVEN** exactly 1 player who picks "Jugar solo"
- **WHEN** the run starts
- **THEN** no port is opened and no version is compared

### Requirement: A copy from the source meets its builds
A copy run from the source, whose version has two numbers, SHALL be let in by a build whose version starts with them, and the other way round, when the stamp of messages and content names is the same. Two builds SHALL still have the same version, unless one names the other. The source SHALL name no older release: a release is written into the one build that was tried with it.

#### Scenario: The owner hosts from the source
- **GIVEN** a host run from the source on 0.1 and a client on build 0.1.863 with the same messages and content
- **WHEN** the client joins
- **THEN** it reaches the lobby

#### Scenario: Two builds
- **GIVEN** a host on 0.1.863 and a client on 0.1.864, and neither names the other
- **WHEN** the client joins
- **THEN** its join screen names both versions
