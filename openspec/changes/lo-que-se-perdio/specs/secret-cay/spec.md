## MODIFIED Requirements

### Requirement: Same chest for everyone
The host SHALL decide the opening and pick the note's entry once, and every peer SHALL show the chest open with that entry, including a peer whose player joins after it opened. A client never opens it itself. A solo player is their own host.

#### Scenario: Host and client see one opening
- **GIVEN** a host and a client next to the closed chest
- **WHEN** the client holds interact on it for 1 s
- **THEN** the chest is open on both peers with the same entry, and one note lies beside it

#### Scenario: A late joiner sees it open
- **GIVEN** a hosted cay run whose chest the host opened with entry `ni_el_norte`
- **WHEN** a client joins afterwards
- **THEN** the client's chest is open with entry `ni_el_norte`, and no second note appears

#### Scenario: A rejoined player sees it open
- **GIVEN** a client who dropped before the host opened the chest
- **WHEN** they rejoin while the party is on the cay
- **THEN** their chest is open with the host's entry, and no second note appears
