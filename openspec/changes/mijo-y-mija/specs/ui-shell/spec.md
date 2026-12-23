## ADDED Requirements

### Requirement: The game speaks to who the player is
Each screen SHALL read its texts for its own player: a woman when their body, or before a run the look picked in the seat they sit in, is a woman's. A change of body in "Tu pinta" SHALL change the words at once, and changing it back SHALL change them back. It works the same with exactly 1 player, offline.

Whoever gave no name SHALL be shown as "Balsera" when she is a woman and "Balsero" when he is a man, with the same number, on every screen; the name in the settings and in the party's list stays "Balsero". Where a run writes down somebody who is no longer there (a kept co-op run, a guest's own part of one, a player removed after a drop), it keeps the name as it was shown. A name somebody wrote stays as it is.

In the run's summary, each player's nickname and the line of how they arrived or were lost SHALL be in that player's form, and the title of the ending where only one arrived SHALL be in the form of the one who did.

The window where a trade is picked, and the endings kept in "Recuerdos", SHALL draw the player's own seat's look when they picked none.

#### Scenario: Solo, there and back
- **GIVEN** exactly one offline player with no name of their own, in the title's Ajustes
- **WHEN** they pick a woman in "Tu pinta", and later a man
- **THEN** the name reads "Balsera", and later "Balsero"

#### Scenario: A man and a woman in one raft
- **GIVEN** a run with a man and a woman
- **WHEN** her character says she is soaked
- **THEN** both screens read it in her form

#### Scenario: The only one who arrived
- **GIVEN** a run where only a woman landed
- **WHEN** the summary opens on a man's screen
- **THEN** the ending is called "Sola"

### Requirement: Labels for everybody
The menus SHALL name no player in one gender. The title's row for one player reads "Jugar a solas" (it was "Jugar solo" where other requirements quote it), and whoever hosts is "quien hospeda" (it was "el anfitrión"). A teammate's state word reads "Murió" (it was "Muerto" where other requirements quote it), "Sin conexión" (it was "Desconectado"), "Cayó" (it was "Caído"), and "Preso" or "Presa" in that teammate's own form. The radio contest offers its prize to "the first raft that calls in" (it was "the first balsero who calls").

#### Scenario: The title
- **WHEN** the title screen opens in Spanish
- **THEN** its row for one player reads "Jugar a solas"

#### Scenario: A teammate's state
- **GIVEN** a run with a man and a woman
- **WHEN** she is downed, and later the coast guard has her
- **THEN** his crew list reads "Cayó", and later "Presa"
