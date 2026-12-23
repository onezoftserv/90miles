## MODIFIED Requirements

### Requirement: How to play on the first runs
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") right after the promise, naming the keys bound for walking, running, crouching to hide, picking up / opening / working, using the held item and hitting, and saying that swimming tires. Keys come from the input map, by the names the controls page gives them ("Mayús", "Espacio") and as the gamepad names them when a gamepad is plugged in. Each is drawn as a key, as on every sign of a run, and no key is broken in two by the end of a row. The page waits behind the promise, leaves only once its whole reading time has passed on show, whatever is pressed (its time stands still while a sign's note, a window, the run menu, its map or a danger covers it), never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

#### Scenario: Solo first run
- **GIVEN** a solo run, offline, with exactly 1 player, on a profile with no runs
- **WHEN** the promise page is dismissed
- **THEN** the card shows "Cómo se juega" with "[W][A][S][D]: caminar." and the run goes on under it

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
- **THEN** the page is still there with the time it had left, and it says "[Espacio]: pegar."

## ADDED Requirements

### Requirement: The page and the chart read clean
The libreta's page SHALL show no part of a row that its scrolled list cuts, neither at its head nor at its foot. On the route, the names of islands ahead SHALL be faded and still easy to read, no border of the sea runs through a stop's name, and the water reaches both shores. On the map a bench or a sign that a roof, the raft or another mark would cover SHALL stand beside it, clear of it, and the legend's pictures stand on the line of their words.

#### Scenario: Solo, the page at any place of its list
- **GIVEN** exactly 1 player, offline, with a page longer than its window
- **WHEN** they scroll it to any place
- **THEN** every row on show is whole

#### Scenario: Solo, the first island's map
- **GIVEN** exactly 1 player, offline, on the sandbar, whose bench stands at the hut's door
- **WHEN** they open the map
- **THEN** the bench is drawn beside the hut, and what no other mark covers stands on its own place
