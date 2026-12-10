## ADDED Requirements

### Requirement: Libreta page
The run menu's "Libreta" SHALL open a paper page inside the 640×360 view with this player's libreta so far (the promise, then every line written, oldest first, each under its "Día n · Milla m" header) and the route: the journey's miles as a track to scale with one mark per stop labelled with its miles, each act's name beside its stretch, land at the far end, and the party marked on the stop it stands on or between two stops during a crossing. The page SHALL be read-only and local: it reads what this peer holds, sends nothing and changes nothing. It follows the run while open. It closes with the menu's back action (Esc, the gamepad back button) or "Volver", returning to the menu with "Libreta" focused; up and down scroll the lines. In a solo run the run stays frozen under it; in co-op the run goes on. The secret cay is never a mark. With exactly 1 player, offline, the page is the same.

#### Scenario: A solo player opens it
- **GIVEN** a solo run, offline, with exactly 1 player on island 1, and the run menu open
- **WHEN** the player picks "Libreta"
- **THEN** a paper page shows that player's promise under "Día 1 · Milla 0", the route reads "Milla 0 de 90" with stop 1 marked as the party's and five stops ahead, and the run stays frozen

#### Scenario: Lines so far
- **GIVEN** a solo player, offline, with exactly 1 player, who has reached island 3
- **WHEN** the page opens
- **THEN** it shows the promise and the lines of islands 2 and 3 under their headers, and the route marks stops 1 and 2 as reached and stop 3 as the party's, labelled "Milla 20"

#### Scenario: The route names the acts and land
- **GIVEN** the shipped journey
- **WHEN** the page opens
- **THEN** the route labels six stops "Milla 0", "Milla 6", "Milla 20", "Milla 35", "Milla 50" and "Milla 66", names "La costa", "El arrecife" and "La corriente" beside their stretches, and ends on "Milla 90 · Tierra"

#### Scenario: At sea
- **GIVEN** a player halfway through the crossing that leaves island 3
- **WHEN** the page is open
- **THEN** it reads "Milla 28 de 90" and "En el mar", and the party's mark stands between stops 3 and 4

#### Scenario: Back to the menu
- **GIVEN** a solo run with the page open
- **WHEN** the player presses Esc or the gamepad back button
- **THEN** the page closes, the menu shows with "Libreta" focused and the run is still frozen

#### Scenario: It changes nothing
- **GIVEN** a solo player, offline, with exactly 1 player, on island 2
- **WHEN** the page is opened and closed
- **THEN** the libreta holds the same entries, no card shows, and nothing of the run or the profile has changed

#### Scenario: Co-op
- **GIVEN** a host and a client on island 2, each with the page open
- **WHEN** the host closes it and the party reaches island 3
- **THEN** each page showed its own player's promise and the same route, nothing paused, and the client's open page now reads "Milla 20 de 90"
