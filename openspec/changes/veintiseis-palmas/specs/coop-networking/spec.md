## ADDED Requirements

### Requirement: The hotel on every peer
The host alone SHALL decide whom the guard sees, calls and walks out, what goes back and when the raft is free, and SHALL send the hotel's state on each change: what the guard is doing (his round, standing, walking somebody out, on his way back) and since which second of the island's clock, the second his round last set off, whom he has called and until when, whom he walks, how many times he has walked each player out, whether the man of the boats is busy with somebody, and whether the raft is hooked. Between two changes nothing is sent: every peer works out from the clock where everybody stands, lights the lantern and plays the show. What the guard, the man of the boats or the chambermaid says aloud goes as a line's id with its number to whoever is on that island at that moment; the singer's words come from the clock, as the show does. A joiner, or a player who comes back, SHALL get the state and no line. What a client asks for (to unhook, a press on somebody) the host checks: living, on their feet, free, within reach, and possible now. A client's place and way of moving are the ones the host stepped, never the ones it says. A called or walked player who drops from the game is forgotten, and is not called for what they did before when they come back. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client is called and gets away
- **GIVEN** a host and a client in different places of the hotel
- **WHEN** the guard sees the client at the rim of the pool, and the client dives 3 s later and is still under water when the 6 s are up
- **THEN** both peers saw the mark over the client fill, close its eye and go, both read what he said, and he goes on on both from the same cell

#### Scenario: Somebody joins while he walks one out
- **GIVEN** a host alone, 2 s into the black screen
- **WHEN** a client joins
- **THEN** they see no guard on the paving, then the host and the guard at the stop, and read only what is said from then on

#### Scenario: Solo sends nothing
- **GIVEN** exactly one offline player
- **WHEN** they are called, walked out, come back and free the raft
- **THEN** everything applies and nothing was sent to anyone
