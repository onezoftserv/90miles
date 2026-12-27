## MODIFIED Requirements

### Requirement: How to play on the first runs
On a profile's first two runs, the libreta card SHALL show a "Cómo se juega" page ("How to play") right after the promise, naming the keys bound for walking, running, crouching to hide, picking up / opening / working, using the held item, hitting and sleeping, and saying that swimming tires. On a phone's glass it names no button for running and says that one runs past the ring (phone-play "Words for a phone"). Keys come from the input map, by the names the controls page gives them ("Mayús", "Espacio") and as the gamepad names them when a gamepad is plugged in. Each is drawn as a key, as on every sign of a run, and no key is broken in two by the end of a row. The page waits behind the promise, leaves only once its whole reading time has passed on show, whatever is pressed (its time stands still while a sign's note, a window, the run menu, its map or a danger covers it), never pauses, and shows on that peer only. From a profile's third run it no longer shows. With exactly 1 player, offline, it shows the same. The page sits at the foot of the screen, where it covers no speech bubble over the player.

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
