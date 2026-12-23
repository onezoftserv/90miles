## MODIFIED Requirements

### Requirement: Host authority
All world state (meters, inventory, creature positions, weather, patrol state) SHALL live on the host. Clients send input intents; the host validates and applies them and runs every interaction. The host's state of each player (position, energy, movement state) reaches clients 20 times per second. Each client predicts its own player from its own intents and, when host state arrives, takes it and re-applies the intents the host has not processed yet. Other players are drawn between the host's states, a moment behind them (see "What the host moves is drawn by the host's clock"). The host's own player, and so the solo player, is simulated from its input on the same frame and is never predicted or corrected.

#### Scenario: Client claims an item it is not near
- GIVEN a client whose player is 10 tiles from a coconut
- WHEN it sends a pick-up intent for that coconut
- THEN the host rejects the intent and the coconut stays

#### Scenario: Own player responds at once
- **GIVEN** a client whose round trip to the host is 150 ms
- **WHEN** its player starts walking east
- **THEN** its own player moves on that same frame, before any answer from the host

#### Scenario: Correction from the host
- **GIVEN** a client's player that the host has moved somewhere the client did not predict
- **WHEN** the host's state for that player arrives
- **THEN** the client's player is at the host's position plus the movement of the intents the host has not processed yet, and once the host has processed all of them the client's player is exactly where the host has it

#### Scenario: Teammate drawn between host states
- **GIVEN** host states for a teammate at x = 0 tiles and, 50 ms later in the host's time, at x = 1 tile
- **WHEN** a client draws the teammate at the host's time 25 ms after the first
- **THEN** the teammate is drawn at x = 0.5 tiles

#### Scenario: Solo player moves without networking delay
- **GIVEN** a solo player and a player body with no session, on the same terrain with the same energy
- **WHEN** both get the same intents for 2 s
- **THEN** they end at the same position with the same energy

#### Scenario: Downed player is not predicted
- **GIVEN** a client whose own player is downed
- **WHEN** a teammate drags that player
- **THEN** the client draws its player where the host's state puts it and sends no movement intents

## ADDED Requirements

### Requirement: What the host moves is drawn by the host's clock
Every state of a player, a creature and a companion SHALL say at which of the host's physics steps it was true, and a client SHALL draw them all at one moment of the host's time, on every frame, between the states around it. That moment is behind the quickest state the line has brought lately by no more than the line needs for most states to be in hand: 0.075 s on an even line, never over 0.25 s. Past the newest state a drawn thing SHALL carry on along its way for up to 0.15 s and then hold, and an error SHALL be let go of over several frames. A step no walk explains (over 3 tiles, at over 20 tiles a second) SHALL be a jump, never a glide. What an animal does (its windup, a blow, a bark) SHALL show when it arrives and not wait. With one player nothing is drawn behind.

#### Scenario: A dog runs on a phone's line
- **GIVEN** a client on a line of 30 ms with 60 ms of jitter that loses 2 packets in 100, and a dog running at 5 tiles a second on the host
- **WHEN** the client draws it for 20 s
- **THEN** no frame moves it more than half again an even step, and none less than half of one

#### Scenario: Two states lost in a row
- **GIVEN** a dog running straight on the host and an even line that loses two of its states in a row
- **WHEN** the client draws it
- **THEN** it runs on at the same pace

#### Scenario: A landing
- **GIVEN** a teammate drawn on one beach
- **WHEN** the host sets them down 30 tiles away
- **THEN** the client draws them at the one place and then at the other, never on the way

#### Scenario: The host stood still
- **GIVEN** a host whose game froze for 3 s
- **WHEN** its states come again
- **THEN** what was moving goes on from where the client had it drawn, with no throw forth nor back

#### Scenario: The client's own line stood still
- **GIVEN** a client on an even line that holds everything back for a second and a half and then lets it all through at once
- **WHEN** the next few states come
- **THEN** everything is drawn 0.075 s behind again, not later for seconds

#### Scenario: A solo player's animals
- **GIVEN** a run with exactly one player
- **WHEN** an animal is moved
- **THEN** it is drawn where it is on that same frame

### Requirement: What stands still costs little
The host SHALL send a creature's and a companion's state 20 times a second while anything a client shows of it changes and for 0.4 s after, and twice a second at rest. A change SHALL go out at once. A patrol boat on its loop, which every peer runs from the boat's clock, SHALL count as resting while its heading, its light, its level and its calls stay as they are and the host's time runs at the clients' pace. With one player nothing is sent.

#### Scenario: A crab at rest is struck
- **GIVEN** a crab that has stood still for a minute
- **WHEN** a player strikes it
- **THEN** every client sees the blow without waiting for the next half second

#### Scenario: A patrol on its lap
- **GIVEN** a patrol boat with a clear sea on one side of its loop, by day
- **WHEN** it runs along that side for 10 s
- **THEN** it is sent twice a second, and 20 times a second only round a corner

#### Scenario: Somebody joins beside a crab at rest
- **GIVEN** a crab that walked away from where it was born and rests
- **WHEN** a player joins
- **THEN** their first frame shows the crab where it rests
