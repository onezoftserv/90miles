## MODIFIED Requirements

### Requirement: Join screen
The join screen SHALL take a host's IP or name with an optional `:port` (default 7777). A blank or badly written address or a port outside 1 to 65535 is refused with a message and nothing connects. While connecting it shows "Conectando…", the address cannot be edited and "Volver" has the focus. On failure it shows the reason's line, keeps the address and focuses "Conectar"; "Volver" cancels a join under way and returns to the title. Solo never shows this screen.

#### Scenario: Bad port
- **WHEN** the player enters "192.168.1.20:99999" and picks "Conectar"
- **THEN** the screen says the port is invalid and no connection starts

#### Scenario: A number missing
- **WHEN** the player enters "192.168.1" and picks "Conectar"
- **THEN** the screen says how an IP is written and no connection starts

#### Scenario: Nobody there
- **GIVEN** no host at the address
- **WHEN** the connection attempt fails
- **THEN** the screen says nobody answered, the address stays and the player can try again

#### Scenario: A name nobody knows
- **WHEN** the player enters a name the network does not know
- **THEN** the game keeps running while it is looked up, and the screen asks for the host's IP

#### Scenario: Volver cancels a join under way
- **GIVEN** a join still waiting on the backend
- **WHEN** the player picks "Volver"
- **THEN** the title shows, the game is offline, and no session starts later

## ADDED Requirements

### Requirement: The address to give a friend
A host's lobby SHALL name the one address a friend on the same network most likely needs ("Para unirse: 192.168.1.70"), with its port when it is not 7777 and a "Copiar" button that puts it on the clipboard as the join screen takes it. Up to two other addresses follow under it, those of virtual adapters last. With no network it says that nobody can join. Solo never shows the lobby.

#### Scenario: A virtual adapter
- **GIVEN** a computer with a Wi-Fi address 192.168.1.70 and a virtual machine's 172.20.0.1
- **WHEN** its player hosts
- **THEN** the lobby says "Para unirse: 192.168.1.70" and lists the other below

#### Scenario: Another port
- **GIVEN** a host that opened port 7780
- **WHEN** the lobby shows
- **THEN** the address reads "192.168.1.70:7780", and "Copiar" copies exactly that

#### Scenario: A host alone with no network
- **GIVEN** exactly 1 player hosting on a computer with no network
- **WHEN** the lobby shows
- **THEN** it says nobody can join, and "Empezar viaje" still starts the run
