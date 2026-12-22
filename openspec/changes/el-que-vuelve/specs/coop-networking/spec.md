## ADDED Requirements

### Requirement: A dead friend comes back once
A player who is dead while others play on SHALL be alive again when the party lands on its next island, by a crossing or by a release after a capture, once a run. They land with the others, with 30 health, thirst, hunger, energy and morale at 50, no status, and nothing in the bag but keepsakes and the pieces of the secret, as after a capture. What they had learned stays theirs. The living put down the death they carried for them. A player who dies again stays dead. Nobody comes back by a restart on the previous island, at the end of the journey, or when the whole party is dead or returned. A player who is disconnected at the landing stays dead and may come back at a later one. The host decides; every peer is told with the landing. With exactly 1 player nobody plays on, so a death ends the run.

#### Scenario: The next island
- **GIVEN** Yuni and Papo in a run, and Papo died on the first island
- **WHEN** Yuni's crossing ends and the party lands on the second
- **THEN** on both screens Papo stands on the shore with 30 health and an empty bag, and controls his own body again

#### Scenario: Only once
- **GIVEN** Papo came back on the second island and died there
- **WHEN** Yuni lands on the third
- **THEN** Papo is still dead

#### Scenario: The secret is the party's
- **GIVEN** Papo died with a rope and the broken compass in his bag
- **WHEN** he comes back
- **THEN** he has the compass and not the rope

#### Scenario: Nothing after the last crossing
- **GIVEN** Papo died on the last island and had never come back
- **WHEN** Yuni lands in Florida
- **THEN** the run ends with Papo dead

#### Scenario: Kept with the run
- **GIVEN** a run left for later in which Papo had come back once and died again
- **WHEN** it is gone on with and the party lands on the next island
- **THEN** Papo is still dead

#### Scenario: One player
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the run is over and nobody comes back

## MODIFIED Requirements

### Requirement: Disconnect handling
If a client disconnects, its player SHALL stay in the world as downed for 90 s, then be removed from every peer; the host announces the removal with the player's last position so its inventory can be dropped there. Every peer, a client joining later included, SHALL know that the player is disconnected until it is removed or taken back. If the same player joins again before its 90 s are up (see "Player identity"), it takes back that same body, standing again unless its meters had it downed. When a dropped player's body still on the island is all that keeps the party from landing on the next island (escape-routes "Split parties"), its time left is cut to at most 30 s. A removed player who was alive counts as dead for the rest of the run and joins as somebody new if they come again; one whose meters had died comes in as that same dead player, so leaving is no way back to life. The run summary counts a removed player as dead: it lists them as dead, they are not a survivor for the ending, and they earn no further Experiencia. A dropped player does not hold a place in the player cap. If the host disconnects, the session ends and clients see a "host lost" screen; migration is out of scope for v1. Solo has no client to drop and no host to lose, so none of this applies with one player.

#### Scenario: Client drops
- **GIVEN** a client's player on the island
- **WHEN** that client disconnects
- **THEN** the player stays in the world downed for 90 s, then is removed from every peer, and the removal is announced with the player's last position so its inventory can be dropped there

#### Scenario: Every peer knows who dropped
- **GIVEN** a host and two clients, Dayana and Papo, on the sandbar
- **WHEN** Papo's client disconnects
- **THEN** the host and Dayana's client both hold Papo's player as disconnected, and a third client that joins during Papo's 90 s holds it as disconnected too

#### Scenario: Rejoin within 90 s
- **GIVEN** Papo's player at health 60 and thirst 40, standing on the beach, and Papo's client drops
- **WHEN** Papo's client joins again 20 s later from the same install
- **THEN** Papo controls the same body again, standing where it lay, with health 60 and thirst 40, and every other player sees that body come back as Papo's and no longer disconnected

#### Scenario: The hold is cut when it alone keeps the party waiting
- **GIVEN** a 2-player run where the host's crossing has ended and they wait, and the client's player is on the sandbar
- **WHEN** the client disconnects
- **THEN** the client's player is removed 30 s later, not 90 s, and counts as dead

#### Scenario: Reconnect into a full session
- **GIVEN** a session with four players
- **WHEN** one client drops and a client from another install connects before the 90 s are up
- **THEN** it joins as a new player while the dropped player is still downed in the world

#### Scenario: Rejoin after removal
- **GIVEN** Papo's client dropped and his player was removed after 90 s
- **WHEN** Papo's client joins again
- **THEN** Papo joins as a new player at a spawn point, and the run summary still lists the removed player as dead

#### Scenario: Removed player in the summary
- **GIVEN** a co-op run in which Papo was removed after a disconnect
- **WHEN** every remaining player dies
- **THEN** the run summary lists Papo as dead along with the others

#### Scenario: Host drops
- **GIVEN** a session with a host and a client
- **WHEN** the host disconnects
- **THEN** the client's session ends and it shows the "host lost" screen

#### Scenario: Solo run stays closed
- **GIVEN** a solo run, offline
- **WHEN** another game tries to join it mid-run
- **THEN** there is no port to reach, and the solo player keeps playing alone

#### Scenario: The dead who leave come back dead
- **GIVEN** Papo died, his client dropped and his player was removed after 90 s
- **WHEN** Papo's client joins again
- **THEN** he watches, dead of the same cause and listed once, and lands alive with the others on the next island if he had not come back before

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player who joins with the id and secret of one of its players, at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead, and whether they have already returned once in the run is kept. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead. A host dead in the run SHALL not start it until somebody alive has joined.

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
- **WHEN** somebody joins with Papo's id and another secret
- **THEN** they are a new player and Papo's part still waits

### Requirement: Staying is everyone's word
The host SHALL decide a stay. A player's hold on the chair gives their word, and the run ends only once every living player of the run has given it and still keeps it, so no player is ever kept there by the others. The host SHALL take a word back from a player who walks more than 5 tiles away, goes down, is caught, leaves, drops or dies. A downed or dropped living player holds the stay until they are up again or gone. Every peer SHALL hear each word given or taken back (who wants to stay, and how many have still to sit), and the end, from the host alone. A player who was away when the others stayed SHALL get the same ending when they come back. Solo: the one player's word is everyone's, and nothing is sent.

#### Scenario: One word of two
- **GIVEN** a host and a client on the storm key with the chair open
- **WHEN** the client's player sits
- **THEN** the run goes on, the client reads that one has still to sit, and the host reads who wants to stay

#### Scenario: Walking away
- **GIVEN** the client's player has given their word
- **WHEN** they walk more than 5 tiles from the chair before the host's player sits
- **THEN** the word is taken back on both peers, and the host's player sitting ends nothing

#### Scenario: Both sit
- **GIVEN** both players by the chair
- **WHEN** both have held it to the end
- **THEN** the run ends on both peers with *Los que se quedan*

#### Scenario: Dead and away
- **GIVEN** the client's player is dead and their game has lost the connection
- **WHEN** the host's player sits, and the client connects again
- **THEN** the run ends on the client too, with *Los que se quedan*
