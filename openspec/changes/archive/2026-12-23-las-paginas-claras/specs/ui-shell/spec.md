## MODIFIED Requirements

### Requirement: A chosen keepsake's button is whole
On the Recuerdos page every keepsake's button SHALL show its whole name, in Spanish and in English, with no letter cut by the button's edge. One that can come has a check box at its right end, ticked when it is chosen; one still closed has none.

#### Scenario: Solo, the longest name chosen
- **GIVEN** one offline player who has opened every keepsake
- **WHEN** they choose the Medalla de la Caridad
- **THEN** the button reads "Medalla de la Caridad" whole, and its box is ticked

## ADDED Requirements

### Requirement: What was won waits with a badge
A keepsake opened or an ending read for the first time SHALL carry a badge on the Recuerdos page until that side of the page has been shown, across sessions. Its button there, the button that turns to its side and the title's "Recuerdos" show the badge, and the side opens with the focus on the first thing that has one; with none, on the first that is open. The badge has a shape and a sign, not only a colour. Two copies of the game on one profile agree on it.

#### Scenario: Solo, a medal won yesterday
- **GIVEN** one offline player whose last run opened the Medalla de la Caridad and who then closed the game
- **WHEN** they open the game and then Recuerdos
- **THEN** the title's "Recuerdos" has the badge, the page opens on the medal with its badge, and the next time neither has one

#### Scenario: A new ending
- **GIVEN** a player who read *Solo* for the first time
- **WHEN** Recuerdos opens
- **THEN** "Finales" has the badge, and pressing it opens on *Solo*

### Requirement: The Recuerdos page can be read at a glance
What is closed on the Recuerdos page (a keepsake, an ending, a boost out of reach) SHALL be a pale row whose letters contrast with it at least 4.5 to 1. A focused boost SHALL say its price, how many points are missing when the bank does not reach, or, with every rank bought, what giving one back returns. "−" is out while the player owns no rank, and the focus never stays on it then. With every boost bought the points line says so.

#### Scenario: Solo, one point short
- **GIVEN** one offline player with 1 point and Soga at 2
- **WHEN** they focus Soga
- **THEN** the page reads "Cuesta 2 puntos. Te falta uno."

#### Scenario: Everything bought
- **GIVEN** a player who owns every rank with 12 points banked
- **WHEN** the page opens
- **THEN** it reads "Puntos: 12. Ya lo compraste todo."

### Requirement: A long list shows its bar
Every list of the shell that holds more than its frame shows SHALL have the kit's scroll bar at its right, at least 6 px wide and clear of the text.

#### Scenario: Solo, a long summary
- **GIVEN** one offline player whose summary does not fit its frame
- **WHEN** it shows
- **THEN** the bar stands at the right of the list
