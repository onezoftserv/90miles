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

### Requirement: Lobby
The lobby SHALL show four seats, the host first and marked, then the others in join order, with empty seats reading "Libre"; its heading counts who is aboard ("A bordo (2/4)"). Only the host can start ("Empezar viaje"), alone or with others; clients see that they wait for the host. The host's lobby shows its local addresses first, then how others join from the active backend ("Inviting from the lobby"). A lobby opened by "Otra vez" says "Otro viaje con el mismo grupo.". Solo never shows the lobby.

#### Scenario: Two players meet
- **GIVEN** a host named Yuni in the lobby
- **WHEN** a client named Papo joins
- **THEN** both lobbies read "A bordo (2/4)" over the seats Yuni (anfitrión), Papo, Libre and Libre, and only Yuni's has "Empezar viaje"

#### Scenario: Host on another port
- **GIVEN** a host that opened UDP port 7780
- **WHEN** its lobby shows
- **THEN** the host's LAN addresses show with ":7780", and the steps under "Desde otra casa" name port 7780

#### Scenario: A host alone
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** the lobby shows
- **THEN** it reads "A bordo (1/4)" with three seats "Libre" and "Empezar viaje" focused

#### Scenario: The rematch lobby
- **GIVEN** a host and a client on their run summaries
- **WHEN** the host picks "Otra vez"
- **THEN** both lobbies say "Otro viaje con el mismo grupo." and read "A bordo (2/4)" once the client is listed

#### Scenario: The host closes the lobby
- **GIVEN** a host's lobby with a joined client
- **WHEN** the host picks "Cerrar partida"
- **THEN** "¿Cerrar la partida? Los demás vuelven al inicio." shows with "Cancelar" focused; "Cancelar" keeps the lobby, and "Cerrar" returns the host to the title and the client to the host-lost screen

#### Scenario: A host alone closes at once
- **GIVEN** exactly 1 player hosting, with nobody joined
- **WHEN** they pick "Cerrar partida"
- **THEN** the title shows with no question asked and the game is offline

## ADDED Requirements

### Requirement: Pasting an invitation
The join screen SHALL take the whole message the host sent and keep only its address. "Pegar" reads what was copied, only when pressed, and leaves the focus on "Conectar"; with no address in it, the screen says so and keeps what was there.

#### Scenario: The invitation pasted whole
- **GIVEN** the host's invitation copied from a chat
- **WHEN** the player picks "Pegar"
- **THEN** the field shows only the host's address and port, and one press on "Conectar" tries it

### Requirement: Inviting from the lobby
With ENet, the host's lobby SHALL offer "Copiar invitación" beside its likeliest address, say that its addresses work in the same house and that Windows may ask about the network, and offer "Desde otra casa" ("Inviting from another house").

#### Scenario: The lobby's own invitation
- **GIVEN** a host whose likeliest address is 192.168.1.70 on port 7777
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds the game's version, how to join and that address

### Requirement: Inviting from another house
"Desde otra casa" in the host's lobby and "Invitar" in the host's run menu SHALL open a window with the steps for a friend in another house: the router's usual page, the UDP port the host opened and this computer's address, and the public address to look up and write. "Copiar invitación" copies a message with the version, how to join and that address, and keeps the address on this computer for next time. Solo and clients never see it.

#### Scenario: The invitation is copied
- **GIVEN** a host on UDP port 7780 who wrote a public address with no port
- **WHEN** they pick "Copiar invitación"
- **THEN** the message copied holds that address with port 7780, and the window says to send it

#### Scenario: An address that cannot work from outside
- **WHEN** the host writes 192.168.1.70, or one that is badly written
- **THEN** the window says why and nothing is copied

#### Scenario: A run already going
- **GIVEN** exactly 1 player hosting, in a run
- **WHEN** they open the run menu
- **THEN** "Invitar" is there and opens the same window, while a solo run's menu has no "Invitar"
