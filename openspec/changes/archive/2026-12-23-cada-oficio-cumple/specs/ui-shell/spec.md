## MODIFIED Requirements

### Requirement: Apuntes
While this peer's own player is in play, on their feet, and either standing still or moving crouched or crawling, a creature within sight (9 tiles; 18 for the patrol boat) that is not on to anyone SHALL count as watched: its synced brain state is none of its note's aware or away states, a kind that stirs is calm, and for the patrol boat and its soldiers the player's own open eye is shut. A thin line SHALL fill over a watched creature. After 10 unbroken seconds of watching a kind, its handwritten entry (one per creature kind, Spanish and English) SHALL be written in this peer's libreta as one more line, shown as any line is, once per kind a run; a frame in which the kind is not watched starts its count again. Notes last the run and are never sent to another peer. A note SHALL be "in use" when written while fewer than 3 are; the libreta page SHALL list every note under the lines with what it gives and a mark while in use. What a note says and what it marks SHALL be the creature's own states: the border guard is marked while he walks straight to a point and while he searches it, never on his round; the night crab is marked while it is about to pinch someone and while it chases, never while it only goes for food on the ground. A press on the page SHALL put it in use or take it out, a fourth taking the place of the one longest in use. With exactly one player, offline, all of this is the same.

#### Scenario: Solo, ten seconds of watching a crab
- **GIVEN** exactly one offline player standing still 3 tiles from a crab that wanders
- **WHEN** 10 s pass
- **THEN** the libreta holds the crab's entry ("El cangrejo de noche va pa' la comida que dejaste tirá…"), the note is in use, and further watching writes nothing more

#### Scenario: A break starts the count again
- **GIVEN** a player who has watched a crab for 6 s
- **WHEN** they walk upright for a moment, then stand still again for 6 s
- **THEN** nothing is written yet; 4 s later it is

#### Scenario: The patrol with the eye open
- **GIVEN** a player standing still 3 tiles from a border guard, with their open eye showing
- **WHEN** 10 s pass
- **THEN** nothing is written; with the eye shut for 10 s the guard's entry is

#### Scenario: The page chooses which three
- **GIVEN** a player with four notes, the first three in use
- **WHEN** they press the fourth on the libreta page
- **THEN** it is in use and the first is not, and the heading reads "Apuntes · 3 de 3 en uso"

#### Scenario: Solo, the guard walks to the fire
- **GIVEN** one offline player with the guard's note in use, and a guard who has lost them 10 tiles off
- **WHEN** he walks to that place, searches it and goes back to his round
- **THEN** he is marked from his first step to the end of the search, and not after

#### Scenario: Solo, the crab and the bag
- **GIVEN** one offline player at night with raw fish in the bag, 6 tiles from a crab
- **WHEN** they stay there, then lay food on the ground, then stand beside the crab
- **THEN** the crab wanders, then goes for the food, and is marked only once it raises its claws at them

### Requirement: Oficio and look from the summary
A lone player's run summary SHALL have the buttons "Tu oficio" and "Tu pinta" beside "Recuerdos", which open the oficio window ("Choosing a background") and the look window over it, one at a time. The oficio window opens on an oficio this run opened, else on the saved one. Picking one leaves the focus on "Otra vez"; closing either window with nothing picked gives it back to its button. A party's summary has neither: its lobby does. In every oficio window an oficio that has landed on this install SHALL carry a little flag, and the focused one SHALL say how many runs, once any run has landed.

#### Scenario: Solo, the hat just won
- **GIVEN** a lone player whose run won a hat
- **WHEN** they press "Tu pinta", put it on, press "Volver" and then "Otra vez"
- **THEN** the new run starts with the hat on, with no title in between

#### Scenario: Which ones have landed
- **GIVEN** an install that landed twice as a Pescador and never as a Músico
- **WHEN** the oficio window opens
- **THEN** the Pescador has a flag and reads "Con este oficio ya llegaron 2 viajes tuyos.", and the Músico reads "Este todavía no ha visto la Yuma."

#### Scenario: A party of two
- **GIVEN** a host and a client on their summaries
- **WHEN** they look at the buttons
- **THEN** neither has "Tu oficio" or "Tu pinta", and the lobby after "Otra vez" has both rows
