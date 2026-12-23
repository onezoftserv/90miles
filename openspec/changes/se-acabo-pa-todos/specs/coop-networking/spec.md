## MODIFIED Requirements

### Requirement: Disconnect handling
If a client disconnects, its player SHALL stay in the world as downed for 90 s, then be removed from every peer; the host announces the removal with the player's last position so its inventory can be dropped there. Every peer, a client joining later included, SHALL know that the player is disconnected until it is removed or taken back. If the same player joins again before its 90 s are up (see "Player identity"), it takes back that same body, standing again unless its meters had it downed. When a dropped player's body still on the island is all that keeps the party from landing on the next island (escape-routes "Split parties"), its time left is cut to at most 30 s. A removed player who was alive counts as dead while they are away. In a run its host keeps ("A friend who leaves first") one who was on their feet and free comes back as themselves; anybody else joins as somebody new. One whose meters had died comes in as that same dead player, so leaving is no way back to life. The run summary counts a removed player as dead (they are not a survivor for the ending, and they earn no further Experiencia), and their row says that they went home ("Cause of death on the run summary"). A dropped player does not hold a place in the player cap. If the host disconnects, the session ends and clients see a "host lost" screen; migration is out of scope for v1. Solo has no client to drop and no host to lose, so none of this applies with one player.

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
- **GIVEN** a run nobody keeps, or one where the guard had Papo, whose client dropped and whose player was removed after 90 s
- **WHEN** Papo's client joins again
- **THEN** Papo joins as a new player at a spawn point, and the run summary still counts the removed player as dead

#### Scenario: Removed player in the summary
- **GIVEN** a co-op run in which Papo was removed after a disconnect
- **WHEN** every remaining player dies
- **THEN** the run summary lists Papo with the others, his row reads "Se desconectó", and nobody has survived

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

## ADDED Requirements

### Requirement: The host calls a run off
Before a host who gives a run up ("Abandonar viaje") goes, each client SHALL be told that the run is over, and the host SHALL wait at most 3 s for them to answer, as when it is left for later ("The host leaves a run for later"). The client's host-lost screen SHALL then read "Se acabó el viaje" and "Quien hospeda lo dio por terminado.", with no "Volver a entrar", and no sound of a fallen line. The client's part of that run SHALL NOT be kept, so their title does not speak of it. A client who never hears it loses the host as in a crash. When the host picks another way out while the word is on its way, the last one is what happens, on every screen, and each way out is told; when they close the window meanwhile, the run is given up all the same, for they have already told somebody so. A run that ends by itself meanwhile ends as any other. A host alone and a lone player have nobody to tell, and nothing waits.

#### Scenario: The friend's screen
- **GIVEN** a host and a client on the second island
- **WHEN** the host confirms "Abandonar"
- **THEN** the client reads "Se acabó el viaje" with "Volver" alone, and their title offers no run to go back to

#### Scenario: Hardly begun
- **GIVEN** a host and a client, both alive on the first island
- **WHEN** the host confirms "Abandonar"
- **THEN** the client reads the same, "Volver" goes to the title, and nothing is counted

#### Scenario: A friend who does not answer
- **GIVEN** a host and a client whose line is dead and has not fallen yet
- **WHEN** the host confirms "Abandonar"
- **THEN** the host's summary shows 3 s later at most

#### Scenario: Saved after all
- **GIVEN** a host who confirmed "Abandonar" and whose word is still on its way
- **WHEN** they confirm "Guardar y salir"
- **THEN** the run is kept, the host is at the title and the client reads "Viaje guardado"

#### Scenario: Given up after all
- **GIVEN** a host on the first island who confirmed "Guardar y salir" and whose word is still on its way
- **WHEN** they confirm "Abandonar"
- **THEN** the client reads "Se acabó el viaje" and the host's title offers no run to go on with

#### Scenario: The window closed while it is told
- **GIVEN** a host on the second island who confirmed "Abandonar" and whose word one client has heard and another has not
- **WHEN** the host closes the window
- **THEN** the run counts as given up for the host, and their next title offers it to nobody

#### Scenario: Nobody to tell
- **GIVEN** exactly 1 player, offline or hosting, on the second island
- **WHEN** they confirm "Abandonar"
- **THEN** their summary shows at once
