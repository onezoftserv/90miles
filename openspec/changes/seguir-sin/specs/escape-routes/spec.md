## ADDED Requirements

### Requirement: Going on without waiting
When at least one player waits alive on the next shore and every living player still on the island reads "En la luna" (ui-shell "Teammate state word"), any of those who wait MAY ask the host to go on. It SHALL NOT be offered while one of those ashore has no signal, is disconnected, or is on a route, nor while a call is already on. The host SHALL then call the ones ashore for 30 s, counted by each one's own copy of the game from when the call shows there. Any key, button, touch or real move of the mouse of theirs, in any window, SHALL stop the call for everybody; a mouse nudged by a table is nobody. Only when the copy of every called player has said that nobody answered SHALL the party go on: each called player lands with the rest, alive, with what they carry and their meters as they were, and every living companion still on the island comes too, but one who asked to stay there. From the journey's last island there is nowhere to land, so the run SHALL end there for everybody as when the last friend crosses, and whoever was carried over arrived too, by the way off of a friend who waited. Nobody else can say it for them, and a word that comes sooner than the time allows is not believed. With no word from them 8 s past the time, or when what allowed the call is no longer so, the call SHALL end with nothing changed. Solo: nobody waits, so nothing is offered, asked or sent.

#### Scenario: Nobody answers
- **GIVEN** Yuni and chela on the next shore, and Papo ashore reading "En la luna" with 2 rope and thirst 41
- **WHEN** chela asks to go on and nobody touches Papo's computer for 30 s
- **THEN** the three land on the next island, Papo alive with his 2 rope and his thirst

#### Scenario: He was only at the door
- **GIVEN** the same call
- **WHEN** Papo presses any key at second 29
- **THEN** the call ends on every screen, Papo is still on the island, and there is no more offer

#### Scenario: A friend with a bad line
- **GIVEN** the same call, and Papo's line cut for 8 s at second 20
- **WHEN** Papo presses a key at second 25
- **THEN** he is not taken along: the call ends when his line is back

#### Scenario: A line that does not come back
- **GIVEN** the same call and no word from Papo's copy
- **WHEN** 38 s have passed on the host
- **THEN** the call ends and Papo is where he was

#### Scenario: Alone
- **GIVEN** exactly one player, offline, who has touched nothing for an hour
- **WHEN** the island is looked at
- **THEN** nobody is called and nobody is moved

#### Scenario: From the last island
- **GIVEN** two players on the journey's last island, one of whom crossed, and Tomás, who has asked to stay there
- **WHEN** the other asks to go on and nobody answers
- **THEN** both screens show the run's summary under "Llegaste", with the same ending, and it says that Tomás stayed

## MODIFIED Requirements

### Requirement: Split parties
When a route takes a subset of the party, the island SHALL remain active for the others; the next island waits until all living players arrive, die or are carried over ("Going on without waiting"). Because a session runs one live level (coop-networking, decided 2026-11-05), riders whose crossing has ended wait on the next island's shore instead of playing it: they are out of play (hidden, not hurt by anything, their meters frozen), they do not count as company or as a teammate who could revive someone, and they see who is still playing, a disconnected one marked as such. A rider whom the patrol's cutter rammed on the way reached no shore: their line says that the patrol has them. When no living player is left on the island (each has died, been removed, left by a route or been carried over) and no crossing is still running (a crossing whose every rider has died runs no longer: it goes with the island it left, and no peer's game keeps it), the host SHALL load the next island for every peer: the waiting and arriving players land on its landing cells, within 5 tiles of each other, with the health and energy they had, and can survive there. A dropped player who is still on the island keeps it open until removed, but once such dropped players are all that keep waiting riders from landing, each is removed within 30 s (coop-networking "Disconnect handling"); with no rider waiting, the full 90 s hold. A dropped rider still in a crossing holds the load until that crossing ends. A removed player counts as dead; a waiting rider who drops and rejoins stays a waiting rider. A client never loads an island on its own. With exactly 1 player there is no wait: the next island loads as soon as the player's crossing ends, and if they die in the crossing the run ends as a death.

#### Scenario: Half the party leaves
- GIVEN two of four players leave by a route
- WHEN those two arrive on the next island
- THEN they wait on its shore out of play, the previous island stays active for the other two, and the next island loads for everyone when those two arrive or die, with the waiting two on its beach

#### Scenario: The one who stayed dies
- GIVEN a 2-player run where the first player's crossing has ended and the second is still on the sandbar
- WHEN the second player dies
- THEN the coast cay loads on both peers and the first player stands on its first landing cell with the health and energy their crossing left them

#### Scenario: A crossing still running holds the load
- GIVEN a 2-player run where the first player's crossing has ended and the second is still on the sandbar or in a crossing
- WHEN the host checks the party
- THEN the sandbar stays the live island on both peers, and the coast cay loads when the second player's crossing ends, or they die or are removed

#### Scenario: A waiting rider drops and rejoins
- GIVEN a 2-player run where the second player's crossing has ended and they drop
- WHEN they rejoin with the same identity before the first player leaves or dies
- THEN they are still a waiting rider under their new peer, on the host and on their own screen, and they land with the rest when the coast cay loads

#### Scenario: A removed player counts as dead
- GIVEN a 2-player run where the first player's crossing has ended and the second drops on the sandbar
- WHEN the second player's time runs out, 30 s after the drop, and they are removed
- THEN the coast cay loads for the first player alone, and the removed player counts as dead

#### Scenario: A dropped player back within the short hold plays on
- GIVEN a 2-player run where the first player's crossing has ended and the second drops on the sandbar
- WHEN the second player rejoins with the same identity 20 s after the drop
- THEN they take their body back on the sandbar and play on, the sandbar stays the live island, and the first player still waits

#### Scenario: A dropped rider in a crossing holds the load
- GIVEN a 2-player run where the first player's crossing has ended and the second is in a crossing
- WHEN the second player's client drops before that crossing ends
- THEN the sandbar stays the live island until the crossing ends, and then the coast cay loads with both players on it

#### Scenario: Nobody waiting keeps the full hold
- GIVEN a 2-player run on the sandbar where the host's player is dead and nobody has left by a route
- WHEN the client drops
- THEN the run stays open and the client's player is removed only after the full 90 s

#### Scenario: On the last island the short hold ends the run
- GIVEN a 2-player run on the coast cay, which names no next island, where the first player's crossing has ended and the second drops there
- WHEN 30 s pass without the second player rejoining
- THEN the second player is removed and counts as dead, and the run is over

#### Scenario: The waiting line marks a dropped teammate
- GIVEN a 2-player run where the first player's crossing has ended and the second, Papo, drops on the sandbar
- WHEN the first player looks at their waiting line
- THEN it reads "En la orilla. Esperando a: Papo (desconectado)"

#### Scenario: A solo player never waits
- GIVEN a 1-player run, offline, whose crossing ends
- WHEN the crossing ends
- THEN the coast cay loads at once for the one player, with no wait and no other player needed

#### Scenario: The one at sea dies
- **GIVEN** a 2-player run where the second player's crossing has ended and the first is alone in a crossing of their own
- **WHEN** the first player dies at sea
- **THEN** the coast cay loads, the second player plays on there, and the game follows no crossing

#### Scenario: Solo, dying at sea
- **GIVEN** exactly one offline player, in a crossing
- **WHEN** they die at sea
- **THEN** the run ends, and the next one starts ashore with no crossing under way

#### Scenario: Rammed on the way
- **GIVEN** a 2-player run where the cutter rammed the first player's raft while the second, Papo, is free on the island
- **WHEN** the first player looks at their waiting line
- **THEN** it reads "Te tiene la patrulla. Esperando a: Papo"
