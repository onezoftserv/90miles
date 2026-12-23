## MODIFIED Requirements

### Requirement: The promise
When a run starts, each player SHALL see on their own HUD a cream paper card (the sign note's look, as wide as its words and the sign note's 240 px at most, centred; under the objective row with its top at y 44 ashore, in the sign note's place while that player rides a crossing) under the header "Día 1 · Milla 0" with that run's promise: three or four short handwritten sentences in the second person saying who the balsero left on the shore and what they promised, ending "Son noventa millas." The promise SHALL be picked from the `promise` pool of `game/resources/dialogue/libreta_lines.tres` as (run seed + the player's look slot) modulo the pool's size, so the same seed gives the same promise and the players of one co-op run each get a different one. The pool SHALL hold 16 promises, each with its answer for the landing. The card SHALL never pause, hold or block play: it leaves by itself after its reading time (1 s plus 1 s per 15 characters), an interact press with nothing else to do dismisses it and still reaches the game (a press on what the prompt names, or that a note, a window or the run menu takes, leaves it), and it waits, its time standing still, while a sign's note, the run menu or its map is open, a window lies over it or a danger is called at sea. The promise is not one of the libreta's island lines.

#### Scenario: Solo run opens on the promise
- GIVEN a 1-player offline run with run seed 3
- WHEN the run starts
- THEN the card shows the promise of seed 3 for that player's slot under "Día 1 · Milla 0", the tree is not paused and the HUD takes input

#### Scenario: Solo, the same seed again
- GIVEN a 1-player offline run with run seed 11 that is abandoned
- WHEN a new 1-player run starts with seed 11
- THEN it opens on the same promise

#### Scenario: Four slots, four promises
- GIVEN one run seed
- WHEN the promise is picked for slots 0, 1, 2 and 3 (with 1 player, slot 0 alone is drawn)
- THEN the four promises are different

#### Scenario: Solo, a press on something
- **GIVEN** a solo player on their first island beside a palm with the promise showing
- **WHEN** they press interact on the palm, and later with nothing in reach
- **THEN** the promise stays after the first press and leaves with the second

#### Scenario: Solo, a sign read under the page
- **GIVEN** a solo player with the promise showing
- **WHEN** they read a sign and close its note with interact
- **THEN** the promise comes back with the time it had left

#### Scenario: A client's run menu
- **GIVEN** a client with the promise showing, in a run no menu pauses
- **WHEN** they open the run menu, wait, and pick "Seguir" with the gamepad's A
- **THEN** the promise comes back with the time it had left

### Requirement: How to play on the first runs
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") right after the promise, naming the keys bound for walking, running, crouching to hide, picking up / opening / working, using the held item and hitting, and saying that swimming tires. Keys come from the input map, by the names the controls page gives them ("Mayús", "Espacio") and as the gamepad names them when a gamepad is plugged in. The page waits behind the promise, leaves only once its whole reading time has passed on show, whatever is pressed (its time stands still while a sign's note, a window, the run menu, its map or a danger covers it), never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

#### Scenario: Solo first run
- **GIVEN** a solo run, offline, with exactly 1 player, on a profile with no runs
- **WHEN** the promise page is dismissed
- **THEN** the card shows "Cómo se juega" with "WASD: caminar." and the run goes on under it

#### Scenario: A third run
- **GIVEN** a profile that has played two runs
- **WHEN** a solo run starts and the promise page is dismissed
- **THEN** no page follows

#### Scenario: Solo, a line said under the page
- **GIVEN** a solo player on their first run with the page showing
- **WHEN** their balsero says a line of two rows
- **THEN** the bubble and the page do not overlap

#### Scenario: Solo, the keys are not lost to the first sign
- **GIVEN** a solo player on their first run with the page showing
- **WHEN** they press interact, read a sign and close its note
- **THEN** the page is still there with the time it had left, and it says "Espacio: pegar."
