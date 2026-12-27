## ADDED Requirements

### Requirement: One party, several ways in
In a copy with a platform behind it, whoever hosts SHALL play over one peer that joins several server peers, one for each way in: `&"address"`, and the platform's own. To the session it is one party. Each friend has one number whichever way they came by; a message to one goes by their way and a message to all goes by every way, in the transfer mode it was sent with. A way can be added or taken out at any moment.

- The peer SHALL stay connected with no way in at all, until the party is closed on purpose.
- Arrivals and departures SHALL be told once each, in the order they happened, at the end of the peer's next poll, and never inside another call.
- A way that stops by itself SHALL be noticed at the next poll: its people leave as when their line drops, the way is taken out and is said to be lost, and the others go on.
- Nothing of a way taken out SHALL be kept, so a closed peer of a platform cannot go on answering.
- Whoever brings a number that somebody has by another way, or whose departure has not been told yet, SHALL be turned away.
- A packet with nothing in it, and a packet from a number that did not come by that way, SHALL be dropped, and what waits behind them in the same frame still arrives. Whoever leaves takes their waiting packets with them.
- To refuse new connections SHALL reach every way, and one added later.

The plain copy and the phone SHALL go on with ENet's own peer, and solo with the offline peer.

#### Scenario: Exactly 1 player hosting, with every way shut
- **GIVEN** exactly 1 player hosting through two ways
- **WHEN** both are taken out, and later one is added again
- **THEN** the peer was connected all along, the session heard of no lost server, and a friend can come in by the new one

#### Scenario: Two friends, two ways
- **GIVEN** Yuni hosting, Papo in by one way and Dayana by the other
- **WHEN** Yuni's game sends a message to all, one to Papo, and one to all but Papo
- **THEN** each arrives once at whoever it was for, reliable or not as it was sent

#### Scenario: A way that dies
- **GIVEN** the same party in a run
- **WHEN** the peer of Papo's way closes by itself
- **THEN** within one poll Papo is told as gone and his body waits like any dropped player's, the way is said to be lost, and Dayana plays on

#### Scenario: Back by the other way
- **GIVEN** Papo dropped, his body still waiting
- **WHEN** he joins by the other way
- **THEN** he takes his body back

#### Scenario: An empty packet
- **GIVEN** a way that delivers an empty packet and then two messages in one frame
- **WHEN** the party is polled once
- **THEN** both messages are read in that poll

#### Scenario: The same number twice
- **GIVEN** a friend in by one way
- **WHEN** somebody arrives by the other with the same number, and packets with it
- **THEN** they are hung up on, none of their packets is read, and the friend stays

#### Scenario: Gone and back out of the same port
- **GIVEN** a friend by address whose line was cut without a goodbye
- **WHEN** they come back out of the same port before the host has dropped the old line
- **THEN** the session hears first that the old number left and then that the new one came

#### Scenario: Solo
- **WHEN** one offline player plays a run in a copy with a platform
- **THEN** the peer is the offline one, no way was opened, and the backend received no host, join or leave call

### Requirement: The ways of a party
The host's information (`NetHostInfo`) SHALL have one row for each way in: its state (closed, opening, open or failed), the reason when it failed, and for the address its port and addresses. It SHALL say when a row changes. The plain copy has one row, the address, open from the moment it hosts, and `open_way` and `close_way` do nothing there. In a copy with a platform, hosting SHALL open the platform's own way, or the address when the platform did not start, and SHALL succeed whatever becomes of either: a way that cannot be opened is a failed row, and the party goes on. A platform that did not start SHALL not keep that copy from hosting or joining by address; only a join through the platform fails, with that reason.

#### Scenario: Exactly 1 player hosting, the platform is there
- **GIVEN** a copy with a platform that starts
- **WHEN** exactly 1 player hosts
- **THEN** the platform's row is open, or opening until it answers, the address's is closed, and nothing listens on the game's UDP port

#### Scenario: The platform did not start
- **GIVEN** a copy whose platform answers "not available" at the start
- **WHEN** its player hosts
- **THEN** the address's row is open, the platform's is failed with that reason, and a friend joins by address

#### Scenario: The port is taken
- **GIVEN** a party with the platform's way open and UDP port 7777 taken by another program
- **WHEN** the host opens the address
- **THEN** its row is failed with the port-unavailable reason and that port, nobody is dropped, and opening it again once the port is free works

#### Scenario: The platform answers late
- **GIVEN** a platform whose way takes five seconds to open
- **WHEN** the player leaves for the title after two
- **THEN** the answer that comes later opens nothing

#### Scenario: The plain copy
- **WHEN** a player hosts in a copy with no platform
- **THEN** there is one row, the peer is ENet's own, and the port and the addresses read as before

### Requirement: Shutting a way in
Shutting the way by address SHALL first stop what hangs on it, the calls to other houses and the port open in the router, and then close the socket. Whoever came by it SHALL leave at the next poll as an ordinary departure: in a run their body waits as any dropped player's does, and they can take it back by a way that is open. Everybody else plays on, and the address can be opened again. The router SHALL be asked to close also when it was still answering.

#### Scenario: Shut with somebody in it
- **GIVEN** a run with Papo in by address and Robertico by the platform
- **WHEN** the host shuts the address
- **THEN** Papo's body lies down and waits, Robertico notices nothing, and Papo can come back through the platform

#### Scenario: Nothing goes on calling
- **GIVEN** the address open, the port open in the router and a friend's house being called
- **WHEN** the host shuts the address
- **THEN** no more packets are sent to that house, the router is asked to close the port, and no error is logged

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting with the address open and nobody else aboard
- **WHEN** they shut it and open it again
- **THEN** a friend joins at the same port, and the run or the lobby never stopped

### Requirement: What the game asks of a friend's line
The game SHALL ask the backend, and never the peer, how late a friend's line is, to be patient with the lines while a phone has stopped the game, and to send at once what was just said. Each way answers for its own people, and one that does not know answers no delay and does nothing. By address the three SHALL do what they did, whether the host has one way or several.

#### Scenario: A swing at the ball
- **GIVEN** a host with two ways and a friend by address on a slow line
- **WHEN** the friend swings at a pitch
- **THEN** the swing is judged with that line's round trip taken off, as with one way

#### Scenario: The host's phone rings
- **GIVEN** a host on a phone with a friend aboard, and the friend's own game
- **WHEN** the host's phone stops the game
- **THEN** the friend's window says so at once, and the lines of both ends are stretched until as long again after it is back

#### Scenario: Exactly 1 player
- **WHEN** one offline player bats, or their phone rings
- **THEN** the delay is none, and nothing is sent

### Requirement: What the platform hears of the party
While hosting, the game SHALL tell the backend how the party stands each time one of these changes, and only then: seats taken, seats in all, the island they are on (0 in the lobby), the day (0 in the lobby), and the kind and date of the trip (0 and 0 when the game does not tell kinds apart). A friend who dropped, or whose phone took them away, does not take a seat until they are back. ENet does nothing with it.

#### Scenario: From the lobby to the second island
- **GIVEN** Yuni hosting in a copy with a platform
- **WHEN** Papo joins, the trip begins, a day passes and they land on the second island
- **THEN** the backend was told five times, the lobby included, and the last says 2 of 4, island 2, day 2

#### Scenario: A friend's phone rings
- **GIVEN** Yuni and Papo in a run, in a copy with a platform
- **WHEN** Papo's phone stops his game, and lets it go on by the same line
- **THEN** the backend is told 1 of 4, and then 2 of 4

#### Scenario: Exactly 1 player
- **WHEN** one offline player plays a run
- **THEN** the backend is told nothing

## MODIFIED Requirements

### Requirement: Join timeout
A backend's profile SHALL be able to set a join timeout: a join that has not reached the host in that time fails and the game goes offline. ENet sets 10 s, and 10 minutes for an answer to "Toc, toc", which waits for the host to paste it and which "Volver" ends at any time. A copy with a platform SHALL give each target the limit of its own way. From the moment the host's computer answers, whatever was left of that limit, the host SHALL have 10 s to agree on the version. When the host's socket never answered, the reason is timed out, or the one the backend gives for that kind of target; when it answered and never said its version, the copies differ. Until the versions agree nothing else ends a join on the friend's side; the host hangs up on whoever says no version in 10 s.

Once they agree, the host SHALL have 10 s to ask the friend's game who is playing, and 10 s more from the answer to let them in. When it does neither, the friend's game SHALL hang up by itself: somebody who was joining reads the line of a join that dropped, and somebody who was following an "Otra vez" sees what they see when the host goes away. That count stands still while the host has said it is on the phone. Solo has no join to time out.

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

#### Scenario: A host that freezes after "Toc, toc"
- **GIVEN** a friend waiting with "Toc, toc" whose join reaches the host after three minutes
- **WHEN** the host's game answers the line and says nothing more for 10 s
- **THEN** the join ends there, and not when the ten minutes do

#### Scenario: A host that never lets anybody in
- **GIVEN** a friend on the join screen whose game and the host's agreed on the version
- **WHEN** 10 s pass and the host's game has asked nothing, or has asked and 10 s pass after the answer
- **THEN** the join screen says that the connection was cut before getting in, keeps the address, and "Conectar" tries again

#### Scenario: Hosting after a join, exactly 1 player
- **GIVEN** a player whose last join failed and who now hosts, alone
- **WHEN** somebody connects and says no version for 10 s
- **THEN** the host hangs up on them

### Requirement: Failure reasons
Every failed host or join SHALL carry one reason (unreachable, timed out, full, not found, platform unavailable, not signed in, no privilege, port unavailable, host left, invalid target, unsupported, version differs, build differs, name unknown, join dropped, a house's address, no answer from outside, nobody called back, put out, or no answer from whoever sent the invitation). A way in that failed carries one too, and one that stopped by itself is lost. Screens show the reason's line from `net_backends.tres`, Spanish first with English beside it; one with no reason shows "No se pudo conectar.". Solo cannot fail this way. The two new lines:

| Reason | Español | English |
| --- | --- | --- |
| `NO_ANSWER_INVITED`: nobody answered a join that is not by address | Quien hospeda no contesta. Mira si la partida sigue abierta y pide otra invitación. | The host is not answering. Check that the game is still open and ask for another invitation. |
| `WAY_LOST`: a way in stopped by itself | Una de las entradas se cerró sola. | One of the ways in closed by itself. |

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

#### Scenario: An invitation nobody answers
- **GIVEN** a copy with a platform and a target of the platform's
- **WHEN** the join times out
- **THEN** the join screen says that whoever hosts does not answer, and nothing about an address, Windows or a router
