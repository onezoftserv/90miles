# net-platform Specification

## Purpose
How 90 Millas reaches other players: one platform backend behind the `NetManager` autoload hosts, joins, leaves and reports joins from outside the game, with requests that may finish later, can be cancelled and fail with a reason. ENet is the default and only backend in v1; solo asks the backend for nothing.

## Requirements

### Requirement: Platform backend
The game SHALL reach other players only through one active platform backend, which hosts, joins, leaves its platform session and reports join requests from outside the game, and hands the game a multiplayer peer without ever setting one itself. ENet is the default and the only backend shipped: it hosts on a UDP port (7777 by default) and others join by IP. Solo uses no backend: it runs on the offline peer, asks the backend for nothing, and works even when the backend failed to start.

#### Scenario: ENet by default
- **GIVEN** a build with no platform feature tag
- **WHEN** the player hosts from the title
- **THEN** the session listens on UDP port 7777 over ENet, and a client joins it by IP

#### Scenario: Solo without a platform
- **GIVEN** exactly 1 player, offline, and a backend that failed to start and refuses to host and to join
- **WHEN** the player picks "Jugar a solas"
- **THEN** a run starts with one player on the offline peer, no network port is open, and the backend received no host, join or leave call

#### Scenario: Transport stays in the seam
- **GIVEN** the game's scripts under `res://scripts` and `res://scenes`
- **WHEN** the seam scan runs
- **THEN** no script outside `res://scripts/net/` names `ENetMultiplayerPeer` or a platform peer class, calls `NetPeers.create_server`, `NetPeers.create_client` or `NetPeers.bound_port`, or calls `IP.get_local_addresses`

### Requirement: Backend choice
The backend SHALL be chosen once at startup from `game/resources/net_backends.tres`: the first listed backend whose build feature tag is present, otherwise the table's default (ENet). A backend's script is loaded only when it is chosen, and an unreadable table or script falls back to ENet. Adding a backend is a new profile and script, with no edit to `NetManager` or gameplay. Solo is the same whichever backend is chosen.

#### Scenario: CI picks ENet
- **GIVEN** the shipped table and no platform feature tag
- **WHEN** the game starts
- **THEN** the active backend is ENet and it started with no failure

#### Scenario: A platform build picks its backend
- **GIVEN** a table with a profile tagged "steam"
- **WHEN** the backend is chosen once with "steam" present and once with it absent
- **THEN** the first choice is that profile and the second is ENet

### Requirement: Hosting and joining may finish later
A host or join request SHALL answer at once as ready (the peer is installed), pending, or failed. The run and its session are built only in the step that installs the host or client peer, never while the offline peer stands in for a pending request, and a run already on is ended before the peer changes. With 1 player, solo never waits on a request.

#### Scenario: A pending joiner is never the host
- **GIVEN** a backend that answers a join 5 frames after the request
- **WHEN** the player connects from the join screen
- **THEN** until the client peer is installed no island or session exists, no creature spawns and the player is in no roster, and afterwards the session runs as a client

#### Scenario: ENet answers at once
- **GIVEN** the ENet backend
- **WHEN** the player hosts, or connects to an address
- **THEN** the request is ready before it returns, with the server or connecting client peer installed

### Requirement: What a request changes
A host or join request refused before the backend is asked (the backend failed to start, or it refuses the target) SHALL change nothing; any other request first ends the current connection and cancels a pending one, so a failure from the backend leaves the game offline. A caller that needs the answer at once is told it succeeded only when the peer is installed, and a request still pending is cancelled for it. Solo makes no request, so none of this touches it.

#### Scenario: A refused target changes nothing
- **GIVEN** a host on ENet with its server open
- **WHEN** a join to a blank address is requested
- **THEN** the request fails as an invalid target and the host's server stays installed

#### Scenario: A backend failure leaves the game offline
- **GIVEN** a host on ENet with its server open, and another UDP port already taken
- **WHEN** it asks to host on the taken port
- **THEN** the request fails with "port unavailable", the first server is closed and the game is offline

#### Scenario: A caller that cannot wait
- **GIVEN** a backend that answers a host or a join 3 frames after the request
- **WHEN** hosting or joining is asked through a call that answers at once
- **THEN** the call does not report success, the request is cancelled, the game is offline, and the peer the backend delivers later is closed

### Requirement: Cancelling a pending request
Leaving, going solo or a new host or join request SHALL cancel a pending host or join request, make the backend leave its platform session, and return to the offline peer; a peer the backend delivers for a cancelled request is closed and never installed. With 1 player, going solo always cancels any request.

#### Scenario: Going solo during a pending join
- **GIVEN** exactly 1 player whose join is still waiting on the backend
- **WHEN** they go back and pick "Jugar a solas"
- **THEN** the solo run is on the offline peer, and a peer the backend delivers later is closed, not used

#### Scenario: Asking again
- **GIVEN** a pending host request
- **WHEN** host is requested again through NetManager
- **THEN** the first request is cancelled and only the second can install a peer

### Requirement: Join timeout
A backend's profile SHALL be able to set a join timeout: a join that has not reached the host and agreed on the version in that time fails and the game goes offline. ENet sets 10 s, and 10 minutes for an answer to "Toc, toc", which waits for the host to paste it and which "Volver" ends at any time. When the host's socket never answered, the reason is timed out, or the one the backend gives for that kind of address; when it answered and never said its version, the copies differ. Solo has no join to time out.

#### Scenario: A join nobody answers
- **GIVEN** the ENet backend and nobody at the address
- **WHEN** 10 s pass
- **THEN** the join fails as timed out, the game is offline, and the join screen says nobody answered and what to check

#### Scenario: A host from before versions met
- **GIVEN** a host whose copy never says its version
- **WHEN** 10 s pass
- **THEN** the join screen says the two copies are not the same

#### Scenario: Waiting for the host to paste
- **GIVEN** a friend who sent their "Toc, toc"
- **WHEN** a minute passes and the host has not pasted it yet
- **THEN** the friend is still waiting, and comes in when the host pastes it

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown, join dropped, a house's address, no answer from outside or nobody called back). Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it; one with no reason shows "No se pudo conectar.". Solo cannot fail this way.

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

### Requirement: Join requests from outside the game
An invite, a platform "join game" or a launch argument SHALL start joining at once when the player is on the title, settings, credits, or a join screen with no join under way; otherwise the latest request is kept and taken the next time the title shows, and a lobby or a run is never interrupted. ENet reads the launch argument `--connect=<address[:port]>`, port 7777 by default. With 1 player, a request from outside never ends a solo run.

#### Scenario: Launch argument joins
- **GIVEN** the game started with `-- --connect=127.0.0.1:7780`
- **WHEN** the title shows
- **THEN** the join screen shows "127.0.0.1:7780" with "Conectando…" and the run is built as a client

#### Scenario: Request during a solo run
- **GIVEN** exactly 1 player in a solo run
- **WHEN** a join request from outside the game arrives
- **THEN** the run goes on offline with no backend call, and after "Volver al inicio" the join starts

#### Scenario: Request on the title
- **GIVEN** the title screen
- **WHEN** a join request from outside the game arrives
- **THEN** the join screen opens already connecting, showing the request's label

### Requirement: Every backend keeps the session contract
Every backend's peers SHALL keep the contract the session relies on: the host is peer 1; a client gets an id of 2 or more, new on every connection, so a reconnect is a new peer and reclaiming by player identity works; the host's `disconnect_peer` closes that client; the host closing reaches every client as a lost host. NetManager keeps the server relay off for every backend. The session's four-player cap stays the authority. Solo is exactly the offline peer, so none of this applies to it.

#### Scenario: Two peers through a backend
- **GIVEN** two multiplayer branches using the same backend
- **WHEN** one hosts and the other joins it
- **THEN** the host is peer 1 and the client is 2 or more

#### Scenario: The relay stays off
- **GIVEN** the ENet backend or a slower one
- **WHEN** NetManager installs a host or client peer it answered with
- **THEN** the server relay is off

#### Scenario: A reconnect is a new peer
- **GIVEN** a connected client
- **WHEN** it closes and joins again
- **THEN** it gets an id it did not have before

#### Scenario: The host closing is a lost host
- **GIVEN** a connected client
- **WHEN** the host closes its peer
- **THEN** the client reports the host as lost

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
- **GIVEN** exactly 1 player who picks "Jugar a solas"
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

### Requirement: Opening the router's port
On the word of whoever hosts, or of a friend who answers with "Toc, toc", the ENet backend SHALL ask that house's router over UPnP to let in the one UDP port the game uses there, and no other, without stopping the game while it answers. The router is looked for through this computer's home network first, whatever other networks it has. It is opened for two hours and renewed while the game goes on, or for good on a router that knows no other way. An outside port that another computer has SHALL be left to it and the next ones tried. A router without a public address opens nothing. A public address the router tells SHALL be kept even when it opens nothing. The port SHALL be closed when the player says so, leaves the session or quits the game, even when the router was still answering. Solo, and players who did not ask, never speak to the router.

#### Scenario: Closed with the game, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting with the port open in the router
- **WHEN** they leave the game
- **THEN** the router no longer lets the port in

#### Scenario: Closed before the router answered
- **WHEN** the host opens and closes at once
- **THEN** nothing is left open once the router has answered

#### Scenario: A port already taken
- **GIVEN** another computer of the house has 7780 and 7781 open
- **WHEN** a host on port 7780 opens the game
- **THEN** the router lets 7782 in to the host's 7780, and the others keep theirs

#### Scenario: A computer with a VPN on
- **GIVEN** a computer whose other traffic goes through a VPN and whose home network is 192.168.1.x
- **WHEN** the host asks the router
- **THEN** it is looked for on the home network

#### Scenario: Solo asks nothing
- **WHEN** one offline player plays a run
- **THEN** no router is asked anything

### Requirement: What is sent of a player is in the stamp
The stamp two copies compare SHALL include every value the player's scene synchronizes, by its synchronizer, its name, its order and how it is sent, and the form of the steps a client packs. Solo compares nothing.

#### Scenario: A copy from the source meets a build from before a change
- **GIVEN** a build whose player sends its bag with the rest and a source copy whose player sends it apart, with the same messages and content names
- **WHEN** they connect
- **THEN** the client is told that the builds differ, and the host's party never sees it

#### Scenario: Only numbers changed
- **GIVEN** two copies that differ in a creature's health
- **WHEN** they compare stamps
- **THEN** the stamps are the same

### Requirement: The host hears who could not come in
On a host, NetManager SHALL emit `turned_away(reason, who)` when a copy whose version or content differs knocks (`who` is its version, at most 16 characters) and when a player is refused because the party is full (`who` is their cleaned name). Nothing more is sent over the network for it.

#### Scenario: An older copy
- **GIVEN** one player hosting version 0.1.900
- **WHEN** a copy of version 0.1.850 connects
- **THEN** `turned_away` carries VERSION_DIFFERS and "0.1.850", and the copy joins nothing

### Requirement: An address typed with commas
`NetPeers.read_address` SHALL read a text made only of digits, dots, commas, colons and semicolons with its commas as dots and its semicolons as colons. Any other text is read as typed.

#### Scenario: A Spanish number pad
- **WHEN** a player types "192,168,1,20:7780"
- **THEN** the game joins 192.168.1.20 on port 7780

### Requirement: Both ends call
A friend whom no router lets in SHALL still be able to join when the host's game and theirs send to each other at the same time. The friend's game opens one UDP port, sends small packets from it to every address the host gave, and listens. The host's game, once it has the friend's message, sends the same from the port it listens on, several times a second for the first minutes and then every few seconds while the session lasts. Until the friend is in, in every turn of two minutes of the clock both ends SHALL go quiet once, long enough for a router to forget a stranger, and then the host's SHALL call before the friend's; whoever has just copied or pasted a message calls at once whatever the clock says. The first packet that carries the friend's own secret tells the friend's game which address and port really reach the host, and it joins there from the same port. Packets without that secret SHALL be ignored, and no packet of this kind SHALL reach the session. Coming back to the same game after a lost connection uses the same port and needs no new message, for as long as the player's body waits and however many tries it takes; the host SHALL drop the old connection from that port in silence when the new one arrives. Solo and games in one house send none.

#### Scenario: Two shut routers, exactly 1 player hosting
- **GIVEN** exactly 1 player hosting behind a router with no port open, and a friend behind another
- **WHEN** the host's game has the friend's message
- **THEN** the friend is in the lobby within seconds, and no router was changed

#### Scenario: The host's port is changed on the way
- **GIVEN** a host whose company gives the game another port outside, and a friend whose router opened one
- **WHEN** the host's packet arrives from a port nobody announced
- **THEN** the friend joins at that port

#### Scenario: A router that answers strangers
- **GIVEN** a host whose router answers the friend's first packets, remembers them, and so gives the host's own calls another port
- **WHEN** both have gone quiet for more than 30 seconds and the host's game calls first
- **THEN** the call keeps its port and the friend gets in within that turn or the next

#### Scenario: Somebody else's packet
- **WHEN** a packet arrives at the friend's port without the friend's secret
- **THEN** nothing is joined

#### Scenario: Coming back
- **GIVEN** a friend who came in this way and lost the connection
- **WHEN** they press "Volver a entrar" within 90 seconds
- **THEN** they are in again without sending anything

#### Scenario: A cut with no goodbye
- **GIVEN** a friend whose network goes for five seconds while the host still counts them in
- **WHEN** they press "Volver a entrar" too soon, and "Conectar" once the network is back
- **THEN** both go by the port the host calls at, and they are in and stay in

#### Scenario: Solo calls nobody
- **WHEN** one offline player plays a run
- **THEN** nothing is sent

### Requirement: What a message says about a house
An invitation for another house SHALL carry the public IPv4 in plain figures, as before, and, when the host's computer has IPv6 addresses that work outside, one word that holds them. The friend's answer SHALL be one word that holds their public address, IPv6 addresses, port and secret. A word with an address that is not one house's on the internet is read as no word. The words use only capital letters, figures and one hyphen, so no chat turns part of them into a picture, are read across the blanks and line breaks a program may have put inside, and end in a check that tells a word cut short or changed. A text with anything around the word is read for the word.

#### Scenario: Pasted with the chat around it
- **GIVEN** the friend's message with a name, an hour and other words around it
- **WHEN** the host pastes it
- **THEN** the addresses, the port and the secret are read whole

#### Scenario: Cut short
- **WHEN** the last letters of the word are missing
- **THEN** it is read as no word at all
