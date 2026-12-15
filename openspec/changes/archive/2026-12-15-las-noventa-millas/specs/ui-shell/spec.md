## ADDED Requirements

### Requirement: Telling the last tide
On an island that floods (weather-daynight "The last tide") the HUD SHALL tell the tide: the tide mark beside the clock shows the water rising, one pip lit for each step still to come and the arrow and pips orange once the last step is next; when a step comes, this peer's own player says the step's line in a bubble only this peer sees (or, with no standing player of its own, the notice row shows the step's hint), once per step; while a step holds the weather window shows its hint. On such an island the norte's lines are not said (the norte's effects still apply). Every peer reads its own keeper; nothing is sent for it. With exactly 1 player offline the same.

#### Scenario: Solo hears the tide rise
- **GIVEN** a solo player on a final bar
- **WHEN** the first step floods ring 1
- **THEN** the player's bubble says the first step's line once, the weather window shows the first step's hint and the tide mark lights two pips

#### Scenario: The norte keeps quiet on the bar
- **GIVEN** a solo player on a final bar whose norte level rises to 1
- **WHEN** the HUD reads it
- **THEN** no norte line is said

## MODIFIED Requirements

### Requirement: Journey row
The HUD SHALL show the run's progress in one thin dark row at (152,20) to (380,30): on the left the words "Milla %d de %d" ("Mile %d of %d"), the miles from Cuba of the island the party stands on and the journey's total (`Journey.mile_at`, `Journey.total_miles`); on the right a track of the whole journey, to scale, with one pip per stop at its mile (cream once reached, sun yellow and taller for the island the party stands on, dark ahead) and a green land mark at the far end. The island is the island keeper's current index, the same on every peer. During a crossing the miles advance with that crossing's progress (`Journey.mile_between`), the island left counts as reached and a sun-yellow marker stands on the track at the miles sailed. A crossing to or from an off-graph island (the secret cay) is no leg of the journey: the row keeps the mile of the island left from its start to its end and the marker rests on that island's pip. The row is hidden while a sign note is open, while a paper card shows in its place and while a screen is over the run. A journey of other stops and miles is a data edit (`journey.tres`). Drawing only: it reads what the peer already holds and sends nothing. With exactly 1 player, offline, it reads the local run.

#### Scenario: The sandbar
- **GIVEN** a solo run, offline, with exactly 1 player on island 1
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 0 de 90", its first pip is the current one and the other five are ahead

#### Scenario: The first reef
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90", pips 1 and 2 are reached, pip 3 is the current one and pips 4 to 6 are ahead

#### Scenario: The last island
- **GIVEN** a solo run, offline, with exactly 1 player who has reached island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 70 de 90", pips 1 to 5 are reached and pip 6 is the current one

#### Scenario: Halfway through a crossing
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through the crossing that leaves island 3
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 28 de 90", pip 3 is reached, no pip is the current one, and the marker stands between pips 3 and 4

#### Scenario: The final crossing
- **GIVEN** a solo player, offline, with exactly 1 player, at the end of the crossing that leaves island 6
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 90 de 90"

#### Scenario: Every peer reads the same miles
- **GIVEN** a host and a client on island 4
- **WHEN** both HUDs are drawn
- **THEN** both rows read "Milla 35 de 90" with the same pips

#### Scenario: Every peer reads the same crossing
- **GIVEN** a host and a client riding the crossing that leaves island 1, 18 s into a 40 s crossing
- **WHEN** both HUDs are drawn
- **THEN** both rows are at sea, read the same mile to within 1, and show island 1 as reached

#### Scenario: A crossing to the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, halfway through a crossing from island 3 to the secret cay
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 20 de 90" and the marker rests on pip 3

#### Scenario: A crossing from the secret cay
- **GIVEN** a solo player, offline, with exactly 1 player, who reached the secret cay from island 2 and is halfway through the crossing that leaves it
- **WHEN** the HUD is drawn
- **THEN** the row reads "Milla 6 de 90", and on arrival on island 3 it reads "Milla 20 de 90"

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
- **THEN** the route labels six stops "Milla 0", "Milla 6", "Milla 20", "Milla 35", "Milla 52" and "Milla 70", names "La costa", "Los cayos" and "La corriente" beside their stretches, and ends on "Milla 90 · Tierra"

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
