## MODIFIED Requirements

### Requirement: Player identity
Each install SHALL keep a random player id and a private key of its own, made on first launch and kept across launches. The game SHALL send the key to nobody (a phone's own backup takes it along with the rest: phone-play). A client's join request carries the id and the public half of the key, and the client proves that the key is its own by signing a question the host has just made up ("Join request"). What is signed SHALL name what it is for, the question, the player's id and their public half. So what a host keeps of a player opens no other party, nor the same one twice.

For the run, and in the party's kept run, the host SHALL remember which player each id belongs to and a hash of that player's public half. It SHALL never send a player's id to anybody.

An install from before SHALL gain a key and keep its id, and its old secret SHALL be sent to nobody. An install whose key cannot be read SHALL get a new id with its new key. One whose key cannot be saved SHALL join as somebody new for as long as the game is open, and what is theirs waits. Two copies of the game opened at once on a computer with no key yet SHALL end up with the same id and the same key.

Solo sends no join request, is asked nothing and signs nothing; its one player is always the host's own.

#### Scenario: The id is kept
- **GIVEN** a fresh install that is launched, closed and launched again
- **WHEN** it joins a session
- **THEN** it presents the same player id and the same public half both times

#### Scenario: An install from before
- **GIVEN** a settings file with a player id and a secret and no key
- **WHEN** the game is opened, closed and opened again
- **THEN** the id is the one it had and the key is the same both times

#### Scenario: A disk that keeps nothing
- **GIVEN** a settings file with a player id and no key, on a disk that is full
- **WHEN** that player joins a party that keeps their part
- **THEN** they come in as a new player, get their body back if the line drops that evening, and their part waits for the day the disk has room

#### Scenario: A host who tries to pass for a friend
- **GIVEN** Papo has played at Marta's, and Marta kept everything his game sent
- **WHEN** Marta joins Yuni's party with Papo's id, his public half and the signature he gave her
- **THEN** she comes in as a new player, and what Papo has at Yuni's waits for Papo

#### Scenario: Two windows at the first launch
- **GIVEN** two copies of the game opened at once on a computer with no settings file
- **WHEN** both have saved
- **THEN** both play under the id and the key the file holds

#### Scenario: Exactly 1 player, offline
- **GIVEN** one player who plays alone
- **WHEN** their run starts
- **THEN** nothing was asked nor signed, and their settings file has an id and a key

### Requirement: Reclaiming a player
A join request SHALL reclaim a player only when it is proven to come from a player who is still in the world ("Player identity"): one who dropped, or one whose old connection the host still holds (a client that crashed and came back before the host noticed; the host closes the old connection first). The host's own player is never reclaimed. Otherwise the client joins as a new player: no id, no key, a signature that does not check, an id that belongs to another key, or the host's id (a host and a client started from the same install). Solo has nobody to reclaim.

#### Scenario: Someone else's id
- **GIVEN** Papo's client dropped and his player lies downed
- **WHEN** another client joins presenting Papo's id with a key of its own
- **THEN** it joins as a new player and Papo's body stays downed, waiting for Papo

#### Scenario: Someone else's id while he plays
- **GIVEN** Papo is playing
- **WHEN** another client joins with Papo's id and his public half and answers with a signature that is not his
- **THEN** it joins as a new player, and Papo's connection and his body are left alone

#### Scenario: Back before the host noticed
- **GIVEN** Papo's client crashed and the host still holds his old connection
- **WHEN** Papo's client joins again from the same install
- **THEN** the host closes the old connection and Papo takes back the same body

#### Scenario: The host's id
- **GIVEN** a host and a client started from the same install
- **WHEN** the client joins presenting the host's id and signing with the same key
- **THEN** it joins as a new player and the host keeps its own player

#### Scenario: Rejoin during a crossing
- **GIVEN** Papo is a rider on a raft crossing when his client drops
- **WHEN** he rejoins within 90 s
- **THEN** the host keeps him as the same rider: his state on the raft, his own climb point, a teammate's pull handle on him, and his entry in the crossing's result

#### Scenario: Rejoin after leaving by a route
- **GIVEN** Papo left the island by a route and his client drops
- **WHEN** he rejoins within 90 s
- **THEN** he still counts as gone by that route, so the run can end without him

### Requirement: Join request
A joining client's player SHALL spawn when the host has settled who is asking, not when the client connects. To a join request that brings an id and a public half, the host SHALL answer with one question, 32 random bytes made for it. A good answer brings the client in as the player of that id, unless the id is known by another key. That, a wrong answer, or a request that brings no id or no public half (which is asked nothing) brings it in as a guest: a new player under the name they typed, whom the host will not know again. Neither side is told. Whether the party is full SHALL be looked at after the answer when the id is of somebody still in it, because they come in all the same; anybody else is told at once that it is full, and asked nothing.

While its question is out a client is in no list, a second request from it SHALL be ignored, and a look picked meanwhile SHALL be kept for its player. A question serves once and is forgotten when its client goes. An answer nobody asked for SHALL be ignored.

A peer that has not asked to join within 10 s of connecting, or has not answered within 10 s of being asked, is disconnected, and its slot is free again. A client SHALL answer one question for each join request it sends, and only the host's: once it is in, it answers none.

The host's start of the run spawns only players it has settled, and only they are told of it: whoever is still being asked hears it as they are let in. Solo has no joiners: its one player spawns at once.

#### Scenario: A peer that never asks to join
- **GIVEN** a host in a run
- **WHEN** a peer connects and sends no join request for 10 s
- **THEN** the host disconnects it, no player spawned for it, and another client can take the slot

#### Scenario: A peer that is asked and never answers
- **GIVEN** a host in a run and a peer that sent its join request
- **WHEN** 10 s have passed since the question and it has not answered
- **THEN** the host disconnects it, no player spawned for it, and nothing of it is remembered

#### Scenario: A signature from another day
- **GIVEN** a client that answers with the signature Papo gave this same host the last time he came in
- **WHEN** the host checks it
- **THEN** the client is a guest

#### Scenario: Asked again in the middle of the run
- **GIVEN** a friend who is in the party
- **WHEN** the host's game asks them another question
- **THEN** their game answers nothing

#### Scenario: Asked twice at once
- **GIVEN** a client whose join request reaches the host twice in a row
- **WHEN** the host reads both
- **THEN** it asks one question, and the client comes in once

#### Scenario: The host starts while a friend is being asked
- **GIVEN** a host in the lobby and Papo's answer on its way
- **WHEN** the host picks "Empezar viaje"
- **THEN** nothing changes on Papo's screen until his answer arrives, and then he comes into the run under way, as any joiner does

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting, with nobody at the door
- **WHEN** they pick "Empezar viaje"
- **THEN** their player spawns at once and nobody was asked anything

#### Scenario: Solo spawns at once
- **GIVEN** a player who starts a solo run, offline
- **WHEN** the session starts
- **THEN** their player spawns at once, with no join request and no wait

### Requirement: Finishing a takeover
When a client proves to be a player whose old connection the host still holds ("Reclaiming a player"), the host SHALL finish the takeover only after it has read every packet that arrived with that client's answer ("Join request"). Until then the old connection still plays that player, and from the answer on nothing new is sent to it. The host then closes the old connection first, and the new one takes back the player. No packet from either connection logs an error on the host. Solo has nobody to take over.

#### Scenario: A second copy while the first still sends
- **GIVEN** Papo's game is connected in the run and still sends his moves every frame
- **WHEN** a second copy of his game, from the same install, joins
- **THEN** the host closes the first copy's connection, the second copy takes back the same body, and the host's log has no error

#### Scenario: A repeated join request during the takeover
- **GIVEN** Papo's game is connected and still sending
- **WHEN** a second copy of his game sends its join request twice before the host has finished taking over
- **THEN** the second request is ignored: the second copy takes back the body once and stays connected

#### Scenario: A second copy in the lobby
- **GIVEN** Papo's game is in the lobby and still connected
- **WHEN** a second copy of his game joins the lobby
- **THEN** the host closes the first copy's connection, the roster lists Papo once, under the second copy, and the host's log has no error

#### Scenario: Solo has nobody to take over
- **GIVEN** one player plays offline
- **WHEN** a join request reaches the session
- **THEN** it is ignored, nothing is taken over, and the player keeps their own body

### Requirement: Rematch with the same party
A co-op host's rematch SHALL start a new run with every client still connected, on the connections they already have. The host opens a new lobby. Each connected client ends its run, sends its join request again with the same name and player id, and answers a new question, so the host knows each player as before and nothing about who proved what is carried over. Nobody reconnects and the port stays open. A client still on its summary joins the new lobby the same way, behind it, and tells the host once that its player is reading and once when they are done (endings-progression "Rematch from a co-op summary"); the host takes either only from a player in its lobby. Solo has no rematch: its "Otra vez" starts a solo run at once (endings-progression "Restart from the summary").

#### Scenario: Two players again
- **GIVEN** a host Yuni and a client Papo, both on their run summaries
- **WHEN** Yuni picks "Otra vez"
- **THEN** once Papo picks "Al bote", both lobbies list Yuni (hospeda) and Papo, Papo's client opened no new connection, and the host knows Papo by the same player id as in the run that ended

#### Scenario: An answer to the lobby before
- **GIVEN** a client whose answer was on its way when the host picked "Otra vez"
- **WHEN** that answer reaches the new lobby
- **THEN** it is ignored, and the client comes in by the request it makes for the new lobby

#### Scenario: A client still in its run
- **GIVEN** a host whose run has ended and a client whose summary has not shown yet
- **WHEN** the host picks "Otra vez"
- **THEN** the client's run ends and its lobby shows, as everyone's does

#### Scenario: The host starts at once
- **GIVEN** a host who picks "Otra vez" and then "Empezar viaje" before a client's join request has arrived
- **WHEN** that join request arrives
- **THEN** the client joins the new run under way with its HUD, as any joiner does

#### Scenario: A client that never asks again
- **GIVEN** a host who picked "Otra vez"
- **WHEN** a connected client sends no join request for 10 s
- **THEN** the host disconnects it, as it does any peer that never asks to join

#### Scenario: Solo again
- **GIVEN** exactly 1 player, offline, whose run has ended
- **WHEN** they pick "Otra vez"
- **THEN** a solo run starts at once with no lobby, and nothing is sent over the network

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player proven to be one of its players ("Player identity"), who joins at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead, and whether they have already returned once in the run is kept. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead. A host dead in the run SHALL not start it until somebody alive has joined.

#### Scenario: One of two comes back
- **GIVEN** a run kept with Papo and Yeny in it
- **WHEN** the host goes on with Papo, and Yeny joins an hour later
- **THEN** each has the health, bag, oficio and skills they left with

#### Scenario: Dead before the pause
- **GIVEN** a run kept in which Papo had died
- **WHEN** Papo joins it
- **THEN** he watches, dead of the same cause, and the summary lists him once

#### Scenario: Someone else's id
- **GIVEN** a run kept with Papo in it
- **WHEN** somebody joins with Papo's id and another key
- **THEN** they are a new player and Papo's part still waits

#### Scenario: Someone else's id, of a dead player who left
- **GIVEN** a run its host keeps, in which Papo died and which he left more than 90 s ago
- **WHEN** somebody joins with Papo's id and another key
- **THEN** they are a new player, and Papo's part still waits for Papo, dead as he was

#### Scenario: A companion who crossed without the host
- **GIVEN** a run kept after Marisol crossed with Papo alone and landed
- **WHEN** the host goes on with it, with or without Papo
- **THEN** Marisol stands alive on the shore with the party

## ADDED Requirements

### Requirement: A party's run kept before the keys
A party's run kept by a version of the game from before the keys SHALL still open, with every player's part whole. It does not say how to know its players, so each part SHALL belong to the first client that brings its player's id and proves a key for it, and be theirs alone from then on, in the file too once they have been given it. The part of whoever has not come goes on waiting in the same way, for as many evenings as it takes. The host's own part SHALL be the host's, as in any run gone on with. A lone player's run SHALL open as before.

#### Scenario: The first evening after the update
- **GIVEN** a party's run kept by the version before, with Papo in it, and everybody's game updated since
- **WHEN** the host goes on with it and Papo joins
- **THEN** he has his own part, and the lobby lists nobody as missing

#### Scenario: Taken once
- **GIVEN** that same run, which Papo came back to, and the host leaving it for later
- **WHEN** on another day somebody joins with Papo's id and another key
- **THEN** they are a new player, and Papo's part waits for Papo

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting who goes on with a run kept by the version before, with nobody else coming
- **WHEN** they start it, leave it for later and go on with it again
- **THEN** they stand on the shore of the same island with their part, and their friends' parts still wait
