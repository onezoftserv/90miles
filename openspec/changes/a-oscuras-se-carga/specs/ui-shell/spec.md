## ADDED Requirements

### Requirement: A load stands still in the dark
In the running game, the island a crossing leads to SHALL be built once the travel fade covers the host's screen, while the riders wait out of play. This is the one thing that waits for a fade, and it SHALL wait 1 s at most, whatever becomes of the fade; a press that skips the fade skips the wait. With no window, the island SHALL load right after the frame in which the crossing ended, as before.

#### Scenario: Alone, landing
- **GIVEN** one offline player whose crossing ends
- **WHEN** the next island is built
- **THEN** the screen is already covered, and the island's line reads on that same fade

#### Scenario: A stuck fade
- **GIVEN** the same crossing's end with a fade that never advances
- **WHEN** a second has passed
- **THEN** the island is built all the same

#### Scenario: Leaving meanwhile
- **GIVEN** a solo player whose screen is getting dark
- **WHEN** the run is left for the title
- **THEN** no island is built

#### Scenario: The window closed meanwhile
- **GIVEN** a solo player whose raft has crossed with a rope in its crate, and whose screen is getting dark
- **WHEN** the game's window is closed, and the run is gone on with
- **THEN** the player is on the next island, with the raft and the rope

#### Scenario: A host who did not ride
- **GIVEN** a dead host whose party has just crossed
- **WHEN** the next island is due
- **THEN** the host's screen gets dark first, as a rider's does

### Requirement: A friend's screen waits in the dark for the island
On a client, the fade that ends a crossing SHALL stay covered from the moment it covers until the host's island arrives, and a press SHALL NOT clear it meanwhile. The fade's own safety time still clears it. Once the host is gone or the run is over it SHALL clear at once.

#### Scenario: A press while the host's screen gets dark
- **GIVEN** two players whose crossing has just ended, and a host whose screen takes its whole second to get dark
- **WHEN** the friend presses a key
- **THEN** the friend's screen stays dark until the next island is on it

#### Scenario: A newcomer in that moment
- **GIVEN** the same two players
- **WHEN** a third joins before the island is built
- **THEN** all three land on it together

## MODIFIED Requirements

### Requirement: Screen fade
The shell SHALL own one screen fade, drawn over the HUD and the screens and under the run menu, on this peer only. It is drawing only: it SHALL never pause or change the simulation, take input away from the game, or send anything to another peer, and the game is live under it. The game SHALL never wait more than 1 s for a fade, so that a stuck one can never hold a run, and only the host's trip to the next island waits at all, for the host's own ("A load stands still in the dark"); nobody waits for another peer's fade. Its times and colours are data (`game/resources/fade_tuning.tres`): 0.4 s out, 0.4 s in, a 1.5 s hold while a libreta line shows and 0.15 s otherwise. A key, button or mouse press later than 0.25 s into a travel or ending fade clears it within 0.2 s and still reaches the game (a friend's stays while the island is on its way, "A friend's screen waits in the dark for the island"). The screen SHALL never stay covered: 5 s after it stopped being clear the fade clears itself, whatever asked for it. The fade runs while the tree is paused. Other features drive it through `fade_out(colour, seconds)`, which covers the screen until `fade_in(seconds)` (asking again starts the 5 s anew), and `is_busy()`. Exactly 1 player, offline, gets every fade; nothing here needs a teammate.

#### Scenario: A threshold by itself
- **GIVEN** a clear screen
- **WHEN** a travel fade starts with no line
- **THEN** the screen is half covered at 0.2 s, covered at 0.4 s, clearing after 0.15 s more and clear 0.4 s after that

#### Scenario: A press skips it
- **GIVEN** a travel fade holding on its line
- **WHEN** the player presses any key
- **THEN** the line goes and the screen is clear 0.2 s later

#### Scenario: Never left covered
- **GIVEN** a feature that called `fade_out` with black and never calls `fade_in`
- **WHEN** 5 s pass
- **THEN** the screen is clear and the fade is not busy

#### Scenario: A held fade
- **GIVEN** `fade_out` with a night blue over 1 s
- **WHEN** 3 s pass and `fade_in` over 0.5 s is called
- **THEN** the screen was covered from 1 s on, a press did not skip it, and it is clear 0.5 s after the call

### Requirement: Fade around travel
This peer's own launch, the end of its own crossing and every island load (the next island, a restart after a capture, a release) SHALL fade to black and back; a crossing's end and the island loaded after it are one fade. The line the libreta writes for the island reached SHALL read on the covered screen under its day and mile header, in rows as even as its words allow, and the libreta card still shows it afterwards; an island that writes no line (island 1, an island restarted) holds only the short time, and a note about someone met is never a loading line. The island is loaded, the players are landed and the clock runs exactly as with no fade, on the same cells and with the same meters; after a crossing it is built once the host's screen is dark, and with no window in the same frame.

#### Scenario: Solo travel
- **GIVEN** one offline player whose crossing from the sandbar ends
- **WHEN** the coast cay loads
- **THEN** the fade to black that the crossing's end started is still the one running, it shows the libreta's line for island 2 under "Día 1 · Milla 20", and the screen is clear 0.4 + 1.5 + 0.4 s after it began

#### Scenario: The game does not wait
- **GIVEN** no window and the same solo crossing's end run three times: with the fade stepped by hand, running, and stuck covered
- **WHEN** the island has loaded and 30 ticks pass
- **THEN** the island loaded in the same frame each time, the player stands on the same cell with the same health, energy and thirst, the tree is not paused and the clock ran the same

#### Scenario: Solo launch
- **GIVEN** one offline player at their raft
- **WHEN** the raft launches
- **THEN** the crossing already runs, the screen fades to black with no line and is clear 0.95 s later

#### Scenario: No word alone on the last row
- **GIVEN** a solo landing whose line takes a row and one word more
- **WHEN** it reads on the covered screen
- **THEN** its two rows are about as long as each other
