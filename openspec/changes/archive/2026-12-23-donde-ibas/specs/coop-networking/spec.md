## MODIFIED Requirements

### Requirement: Intent delivery
Each intent message a client sends SHALL carry its newest movement intent and the intents before it that the host has not acknowledged, equal ones in a row told once: up to 16 such runs, and all of them once the host has acknowledged nothing new for 0.1 s and until it has what was walked meanwhile. A client SHALL keep every unacknowledged intent, up to 150 (2.5 s); its player stands still while there is room for no more, and is told so as with a silent host. After 10 s of that while the host is heard and hears them, the client gives those intents up and goes on from where the host has its player. The message SHALL NOT depend on ordered or reliable delivery. The host SHALL apply each intent once, the first time it arrives, and ignore older and repeated ones, and those made before the player was last set down on an island; a message that is not whole or holds an invalid intent is dropped whole. The host's own player, and so the solo player, sends one intent per frame and applies it on that frame, with no copies.

#### Scenario: A lost message costs no movement
- **GIVEN** a client walking east whose host has acknowledged nothing for its last 3 frames
- **WHEN** the messages of 2 of those frames are lost and the third arrives
- **THEN** the host moves the player for all 3 frames, and once the host's state arrives the client's player is exactly where the host has it, with no correction

#### Scenario: The line is cut for two seconds
- **GIVEN** a client whose player walks on, turning, while nothing passes either way for just under 2 s
- **WHEN** the line is back
- **THEN** the host walks the player along every step taken in the cut, and the client's player is never moved by the host's states

#### Scenario: Only the way to the host is dead
- **GIVEN** a client that hears the host while nothing of its own gets there
- **WHEN** its player has walked for 2.5 s
- **THEN** the player stands still, their notice row says the signal is gone, and when the host has their steps they are where it has them and walk on

#### Scenario: Only the way to the host is cut for a second
- **GIVEN** a client on a stick that turns all the time, which hears the host while nothing of its own gets there for a second
- **WHEN** the way is back
- **THEN** the host walks the player along every step taken, and the client's player is never moved by the host's states

#### Scenario: The raft lands during a cut
- **GIVEN** a client whose player walks on the raft's deck while its line is cut, and a host that sets the party down on the next island meanwhile
- **WHEN** the line is back
- **THEN** the player stands on their landing cell until the client has landed too, however many steps it made before, and then walks its own steps on the island

#### Scenario: A repeated intent is applied once
- **GIVEN** a host that has applied a client's intents up to number 40
- **WHEN** a message arrives carrying intents 38 to 42
- **THEN** the host applies 41 and 42 once each and nothing else, and the rate limits are charged for those two only

#### Scenario: Messages arrive out of order
- **GIVEN** a host that has applied a client's intents up to number 9, and a client that sends a message carrying intents 10 to 12 and then one carrying 10 to 13
- **WHEN** the second arrives before the first
- **THEN** the host applies 10, 11, 12 and 13 once each and ignores the first message when it comes

#### Scenario: Solo player sends one intent a frame
- **GIVEN** a solo player, offline, walking east for 60 frames
- **WHEN** each frame's input is made
- **THEN** each intent is applied once, on the frame it was made, and no intent is ever sent or applied twice

### Requirement: Per-peer rate limits
The host SHALL limit each client to 90 intents per second with a burst of 150, and to 1 s of simulated movement per second of real time with 2.5 s of slack, each intent counting at least one 1/60 s frame and at most 0.1 s. An intent counts once, when the host first applies it; repeats of it cost nothing. Every player, solo included, gets 3 quick-chat phrases in a burst, then one every 2 s. Over-limit messages are dropped. The host's own (solo) player's intents are never limited.

#### Scenario: Client claims extra time
- **GIVEN** a client whose player is walking east
- **WHEN** it sends, within 1 s, 60 intents that each claim 0.1 s
- **THEN** the host moves that player at most 14 tiles (3.5 s of walking at 4 tiles/s)

#### Scenario: Client after a host hitch
- **GIVEN** a client walking east whose host has been sending states every frame
- **WHEN** one host frame lasts 1 s, so the client's 60 intents of that second arrive together
- **THEN** the host applies all 60 and the client's player is not corrected

#### Scenario: Jitter after a hitch
- **GIVEN** a client walking east whose host has just had a 1 s frame and applied the backlog
- **WHEN** the client walks on for 30 s at one intent per 1/60 s frame, with arrivals up to 20 ms early or late
- **THEN** the host applies every intent

#### Scenario: Solo player during a long frame
- **GIVEN** a solo player walking east
- **WHEN** 120 frames of input are stepped at once
- **THEN** all 120 are applied and the player walked 8 tiles

#### Scenario: Quick-chat spam
- **GIVEN** a player who has not used quick chat
- **WHEN** they pick 5 phrases at once
- **THEN** 3 bubbles are shown and the next phrase is accepted 2 s later
