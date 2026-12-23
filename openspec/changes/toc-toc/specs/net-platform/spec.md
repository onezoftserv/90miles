## ADDED Requirements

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

## MODIFIED Requirements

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
