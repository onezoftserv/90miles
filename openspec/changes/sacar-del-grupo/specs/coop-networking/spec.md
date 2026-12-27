## MODIFIED Requirements

### Requirement: Disconnect handling
If a client disconnects, its player SHALL stay in the world as downed for 90 s, then be removed from every peer; the host announces the removal with the player's last position so its inventory can be dropped there. Every peer, a client joining later included, SHALL know that the player is disconnected until it is removed or taken back. If the same player joins again before its 90 s are up (see "Player identity"), it takes back that same body, standing again unless its meters had it downed. When a dropped player's body still on the island is all that keeps the party from landing on the next island (escape-routes "Split parties"), its time left is cut to at most 30 s. A removed player who was alive counts as dead while they are away. In a run its host keeps ("A friend who leaves first") one who was on their feet and free comes back as themselves; anybody else joins as somebody new. One whose meters had died comes in as that same dead player, so leaving is no way back to life. The run summary counts a removed player as dead (they are not a survivor for the ending, and they earn no further Experiencia), and their row says that they went home ("Cause of death on the run summary"). A dropped player does not hold a place in the player cap. If the host disconnects, the session ends and clients see a "host lost" screen; migration is out of scope for v1. Somebody whom the host puts out, connected or dropped, does not wait: they leave at once and nothing of this paragraph is theirs ("Somebody put out of the group"). Solo has no client to drop and no host to lose, so none of this applies with one player.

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

### Requirement: Somebody put out of the group
Only the host SHALL put a player out, and only its own game decides it: no message from a client asks for it. The host's own player cannot be put out, nor anybody once the run is over or while a capture plays.

The host SHALL tell that player's game first, in a message of its own, before any other peer hears of it. That game counts what the run was worth while its player still stands, and then hangs up by itself; the host closes the line after 2 s if it has not. The host never closes it right after the message, because the reason would be lost with the line. In those 2 s nothing they send is answered, and an "Otra vez" does not take them along.

In a run their body SHALL leave every peer at once, standing, down, dead, asleep or captive, and their place in the party is free at once. In a lobby their name leaves it. They SHALL NOT be counted as dead, nor as lost to a bad line: they are in no summary, in no list of the removed, and the run's file does not name them. What the party waits for is asked again without them, so the run may go on, land or end there. What they had put into the raft stays in it, and the raft gets no cheaper. A player left alone in a run in which somebody was put out SHALL NOT be taken for one who played it alone, also when the run is left and gone on with another day. Solo and a host alone have nobody to put out.

#### Scenario: Out of a run
- **GIVEN** a host with Yuni and Papo on the sandbar
- **WHEN** the host puts Yuni out
- **THEN** her body is gone from the host's game and from Papo's, both read that she is no longer in the party, her game hangs up by itself, and a new player can come in

#### Scenario: One who does not hang up
- **GIVEN** a friend whose game stopped answering
- **WHEN** the host puts them out
- **THEN** their body leaves at once, and the host closes their line 2 s later

#### Scenario: Their line had dropped
- **GIVEN** Yuni's body lying there with 60 s of her 90 left, holding the others back from landing
- **WHEN** the host puts her out
- **THEN** the body goes at once and the party lands on the next island

#### Scenario: Not among the dead
- **GIVEN** a run Yuni was put out of
- **WHEN** it ends, that day or gone on with another
- **THEN** no summary lists her

#### Scenario: The last one standing
- **GIVEN** a dead host and Yuni alone still up
- **WHEN** the host puts her out
- **THEN** the run ends with its summary, and the host is on it as dead

#### Scenario: "Otra vez" within the 2 s
- **GIVEN** a run that ended because its last player standing was put out and has not hung up yet
- **WHEN** the host picks "Otra vez"
- **THEN** the new lobby does not list them, and their game is not in it

#### Scenario: Exactly 1 player left
- **GIVEN** a host who put out the only other player and goes on alone
- **WHEN** their player dies on the next island
- **THEN** the run ends as any host's does, and no cross of theirs is kept as that of somebody who played alone

#### Scenario: Exactly 1 player, offline
- **GIVEN** exactly 1 player in a solo run
- **WHEN** the game is asked to put them out
- **THEN** nothing happens and the run goes on

### Requirement: What somebody put out was carrying
What a player who is put out was carrying SHALL stay with the party, whole stacks with their uses and their freshness, worn things too, except their keepsakes, which go with them. Nothing is there twice.

- **On the island** it is laid at their feet, as things set down are. Over deep water, or aboard the guard's boat, there is no ground under them, and it is as with nobody beside them.
- **At sea or waiting on the next shore** it goes into the bags of those with them who are alive, connected and not taken by the guard, as far as it fits, whoever hosts first and then in the order of the players. From a deck that still floats, the rest goes over the side, as what a rider throws does (crossing "What the sea takes"). A sealed bundle nobody can take is opened and shared out the same way.
- **With nobody like that beside them** it is laid at the feet of whoever hosts, or of the first living player, on the island; with nobody on the island it goes over the side.

What nobody could take and no sea received is lost. The secret's pieces never are (secret-cay "A leaver's secret items"). A companion who was crossing with them alone SHALL cross with whoever hosts from then on, or with the first living player if the host is dead, and not die for it. Somebody already taken by the guard has nothing left to lay. A player alone never leaves anything this way.

#### Scenario: On the sandbar
- **GIVEN** Yuni with 3 ropes, a knife with 4 uses left, a fish half spoiled, a belt she wears and a keepsake
- **WHEN** the host puts her out
- **THEN** the ropes, the knife with 4 uses, the fish as it was and the belt lie where she stood, and the keepsake does not

#### Scenario: On the raft
- **GIVEN** a host, Papo and Yuni on one raft, Papo with room for two stacks and Yuni with five, and the host's bag full
- **WHEN** the host puts Yuni out
- **THEN** Papo has two of them, three float astern, and what floats can be fished out

#### Scenario: Marisol crossed with her
- **GIVEN** Marisol crossing with Yuni alone, the host on the same sea
- **WHEN** the host puts Yuni out and the party lands
- **THEN** Marisol lands alive beside the host

#### Scenario: Alone at sea, the others still ashore
- **GIVEN** Yuni alone on a raft and the host on the island
- **WHEN** the host puts her out
- **THEN** what she carried lies at the host's feet

#### Scenario: Exactly 1 player left with it
- **GIVEN** a host alone on the island with what Yuni left at their feet
- **WHEN** they pick it up and sail on alone
- **THEN** it is theirs, as anything found is

### Requirement: Refused for the rest of the party
Somebody put out SHALL be refused by the host's game until whoever hosts goes back to the title, "Otra vez" after "Otra vez" included. They are known by the player id they play under and by the key they proved to be theirs ("Player identity"), either being enough; a way in that knows an account adds it. What a client only claimed and did not prove SHALL NOT be written down, or somebody could get a friend of yours refused in their name. The id and the key of the host's own computer are never refused.

The refusal SHALL come before anything else about that request: before the question, before a body or a part of a kept run is given back, and also when the party is full. It is asked again when the answer to the question arrives and when an old connection is about to be taken over, for somebody put out in between. The joining screen says why, and the host's says once for each person that they knocked, however often they do.

| When | Español | English |
| --- | --- | --- |
| The friend, on the join screen | Quien hospeda te sacó del grupo, y no puedes volver a entrar en esta partida. | The host removed you from the party, and you can't come back into this game. |
| Whoever hosts: in the lobby, on the invitation window or on the notice row of the run | %s quiso volver a entrar, pero ya no está en el grupo. | %s tried to come back in, but is no longer in the party. |

Another evening is another party: they come in as anybody does. Solo has no way in, so nobody is refused.

#### Scenario: Straight back
- **GIVEN** Yuni put out of a run a minute ago
- **WHEN** her game joins again from the same install, twice
- **THEN** both times her join screen says that the host put her out, no body is given back to her, and the host reads one line

#### Scenario: After "Otra vez"
- **GIVEN** Yuni put out in the first run of the evening
- **WHEN** the host picks "Otra vez" twice and she tries to join the third lobby
- **THEN** she is refused

#### Scenario: The same evening, another party
- **GIVEN** Yuni put out, and a host who goes back to the title and hosts again
- **WHEN** she joins
- **THEN** she comes in as a new player

#### Scenario: In Papo's name
- **GIVEN** somebody who came in with Papo's id and a signature that did not check, and was put out
- **WHEN** Papo himself joins
- **THEN** he comes in as Papo

#### Scenario: Two windows of one computer
- **GIVEN** a host and a second copy of the game from the same install, which the host puts out
- **WHEN** that copy joins again
- **THEN** it comes in as a new player, and the host keeps playing as before

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting, who put out the only other one
- **WHEN** they go on alone and the other knocks again
- **THEN** the host reads one line, stays alone and nothing of the run changes

### Requirement: Somebody put out of a kept trip
In a run its host keeps, whoever is put out SHALL leave its file the moment they leave the run: their part, their bag, their id and their name. What they had brought to the island counts from then on as brought by the host, so what they left there is not lost if the run is left for later on that same island.

In the lobby of a run gone on with, a player of that run who is put out SHALL lose their part when the run begins, and not before: their name goes from the line of those missing at once, and as the run begins the things of their bag, their keepsakes apart, lie at the feet of whoever hosts. If the run is not begun, the file stays as it was. Their part is given back to nobody, on that evening or on another. Solo runs hold nobody else's part, and nothing of this touches their file.

#### Scenario: Gone on with another day
- **GIVEN** Yuni put out of a kept run on island 2, where she had arrived with 3 ropes, and the host leaving the run for later on that island
- **WHEN** the host goes on with it another day and Yuni joins
- **THEN** the lobby lists nobody as missing, the 3 ropes are in the host's bag or at their feet, and she comes in as a new player

#### Scenario: Out of the lobby of a kept trip
- **GIVEN** a run kept with Papo and Yuni, gone on with, and both in the lobby
- **WHEN** the host puts Yuni out and starts
- **THEN** the lobby never says that Yuni is missing, and the run begins with Papo's part his and the things of Yuni's bag at the host's feet

#### Scenario: The host thinks better of it
- **GIVEN** that same lobby with Yuni put out
- **WHEN** the host closes the game without starting and goes on with the run another day
- **THEN** Yuni's part is in it, and she can take it

#### Scenario: Exactly 1 player goes on with it
- **GIVEN** exactly 1 player hosting that run, once Yuni was put out and nobody else is in it
- **WHEN** they start it alone, leave it for later and go on with it again
- **THEN** they stand on the shore with their own part and what she left them
