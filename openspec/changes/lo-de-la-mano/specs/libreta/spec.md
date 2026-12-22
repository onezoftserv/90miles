## MODIFIED Requirements

### Requirement: How to play on the first runs
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") right after the promise, naming the keys bound for walking, running, crouching to hide, picking up / opening / working and using the held item, and saying that swimming tires. Keys come from the input map, as the gamepad names them when a gamepad is plugged in. The page waits behind the promise, leaves after its reading time or on an interact press, never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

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
