## MODIFIED Requirements

### Requirement: Reclaiming a player
A join request SHALL reclaim a player only when it is proven to come from a player who is still in the world ("Player identity"), or comes by Steam from the account noted beside that player ("The account of whoever comes by Steam"): one who dropped, or one whose old connection the host still holds (a client that crashed and came back before the host noticed; the host closes the old connection first). The host's own player is never reclaimed. Otherwise the client joins as a new player: no id, no key, a signature that does not check, an id that belongs to another key or to another account, or the host's id (a host and a client started from the same install). Solo has nobody to reclaim.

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

#### Scenario: From the other computer
- **GIVEN** Papo came by Steam on his PC, and his client dropped 20 s ago
- **WHEN** he joins by Steam from his Deck, where the game has another id and another key
- **THEN** he takes back the same body

### Requirement: Coming back to the party's run
A run gone on with SHALL begin with whoever is in the lobby, the host alone included. A player proven to be one of its players ("Player identity"), or who comes by Steam from the account noted in that player's part ("The account of whoever comes by Steam"), who joins at the start or later, SHALL take back that player's part on the shore of the island the party is on. The dead SHALL come back dead, and whether they have already returned once in the run is kept. The part of somebody who has not come SHALL wait in the file, and they are not counted as dead, unless they had died or been taken out of the run before it was left ("A friend who leaves first"). A host dead in the run SHALL not start it until somebody alive has joined.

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

### Requirement: The account of whoever comes by Steam
The host SHALL know the Steam account of whoever comes by Steam from their line, never from what their game says. Nobody has one by address. It SHALL be noted beside the player for as long as the party lasts, and in their part of the party's kept run; the part of a player who has only come by address has none. The game never shows it, never writes it in its log and never sends it to another player in a message of its own; in Steam's lobby, whoever is inside can see which accounts are there, as in any lobby of Steam's. The kept run keeps its format number, and an older copy does not look at it.

By Steam the account settles who somebody is:

- An account noted beside a player who dropped, whose old line the host still holds, or whose part waits in a kept run, is that player, whatever id and key it brings, those of a copy that cannot save its key included, and whatever its answer to the host's question is worth. The first two come in also when the party is full, which asks nothing of an id that is not in it.
- An id noted with another account belongs to nobody else, however good the answer: whoever brings it is a new player.
- With nothing noted beside the id, the key decides ("Player identity"), and the account is noted from then on.

By address the key decides, as before, and an account already noted stays. The host's own account is nobody else's player. Whoever comes by Steam is asked the host's question like anybody, so that the key is noted too and tomorrow they can come by address.

When whoever hosts puts somebody out, their account SHALL be refused with their id and their key ("Refused for the rest of the party"), also from another computer. Solo has no account beside anybody.

#### Scenario: Another account with his id and his key
- **GIVEN** Papo playing, noted with his account, and somebody with another account who has his settings file
- **WHEN** they join by Steam with his id and a good answer
- **THEN** they are a new player and Papo plays on

#### Scenario: By address yesterday, by Steam today
- **GIVEN** a kept run with Papo in it, who has only come by address
- **WHEN** he joins it by Steam from the same install
- **THEN** he has his part, his account is noted in it, and next week his Deck gets it too

#### Scenario: By Steam yesterday, by address today
- **GIVEN** a kept run in which Papo is noted with his account
- **WHEN** he joins it by address from the same install
- **THEN** he has his part, and the account noted is still his

#### Scenario: Put out, and back from the other computer
- **GIVEN** Papo, who came by Steam on his PC and was put out
- **WHEN** he joins by Steam from his Deck
- **THEN** he reads that whoever hosts put him out, and the host reads once that he tried

#### Scenario: Exactly 1 player hosting
- **GIVEN** exactly 1 player hosting by Steam, alone all evening
- **WHEN** they leave the run for later and go on with it
- **THEN** their own part is theirs, and the file holds no account

#### Scenario: Solo
- **WHEN** one offline player leaves a run for later in the Steam copy
- **THEN** their file is as in every copy
