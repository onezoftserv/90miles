## ADDED Requirements

### Requirement: A kept trip opens its ways again
The host's kept trip SHALL remember which ways into the party had not been shut on purpose, beside the version that wrote it, in the same format. Going on with it SHALL open the ways hosting always opens and then the ones remembered, as the lobby shows. A way that cannot be opened is said in the lobby like any other that fails, and SHALL never stop the trip. A name this copy does not know, a value that is not a list of names, and a trip kept before this change open only what hosting opens. A copy with no platform always has its one way, so nothing changes there. The lone trip remembers no ways, and going on with it opens none.

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting in a copy with a platform, who opened the address and left the trip for later
- **WHEN** they go on with it
- **THEN** the lobby shows the address again, and a friend joins by it

#### Scenario: Shut on purpose
- **GIVEN** a host who opened the address, shut it again and left the trip for later
- **WHEN** they go on with it
- **THEN** the address is shut

#### Scenario: The port is taken
- **GIVEN** a kept trip that remembers the address, and its port taken by another program
- **WHEN** the host goes on with it in a copy with a platform
- **THEN** the lobby says the port could not be opened, the friend who comes through the platform takes their part back, and the trip starts

#### Scenario: A trip from before
- **GIVEN** a party's trip kept by a copy from before this change
- **WHEN** the host goes on with it
- **THEN** it opens as it did, with the ways hosting opens

#### Scenario: Solo
- **WHEN** one offline player puts their trip down and goes on with it
- **THEN** its file names no ways and none is opened
