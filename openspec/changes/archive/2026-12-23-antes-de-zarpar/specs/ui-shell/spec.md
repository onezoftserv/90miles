## ADDED Requirements

### Requirement: Oficio and look from the summary
A lone player's run summary SHALL have the buttons "Tu oficio" and "Tu pinta" beside "Recuerdos", which open the oficio window ("Choosing a background") and the look window over it, one at a time. The oficio window opens on an oficio this run opened, else on the saved one. Picking one leaves the focus on "Otra vez"; closing either window with nothing picked gives it back to its button. A party's summary has neither: its lobby does. In every oficio window an oficio that has landed on this install SHALL carry a little flag, and the focused one SHALL say how many times, once any run has landed.

#### Scenario: Solo, the hat just won
- **GIVEN** a lone player whose run won a hat
- **WHEN** they press "Tu pinta", put it on, press "Volver" and then "Otra vez"
- **THEN** the new run starts with the hat on, with no title in between

#### Scenario: Which ones have landed
- **GIVEN** an install that landed twice as a Pescador and never as a Músico
- **WHEN** the oficio window opens
- **THEN** the Pescador has a flag and reads "Con este oficio ya llegaste 2 veces.", and the Músico reads "Este todavía no ha visto la Yuma."

#### Scenario: A party of two
- **GIVEN** a host and a client on their summaries
- **WHEN** they look at the buttons
- **THEN** neither has "Tu oficio" or "Tu pinta", and the lobby after "Otra vez" has both rows
