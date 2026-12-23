## ADDED Requirements

### Requirement: News on the summary's buttons
A button of the run summary SHALL have the "!" badge while something new waits behind it: "Recuerdos" while the profile holds something won and not looked at, or its points buy a boost, or the raft's page has opened and sold nothing yet; "Tu oficio" and "Tu pinta" after a run that opened an oficio or a look, until that window has been opened from this summary. Each reads this install's own profile; nothing is sent. Under "Para el próximo viaje" the summary SHALL leave out a level that was 0 and is 0, and the heading with it when no line is left.

#### Scenario: Solo, a new keepsake
- **GIVEN** exactly one player offline whose run opened a keepsake
- **WHEN** the summary shows
- **THEN** "Recuerdos" has the badge, and loses it when the player comes back from that page with no points that buy anything

#### Scenario: Solo, the hard oficio
- **GIVEN** exactly one player offline whose first landing opened *El Recomendado*
- **WHEN** the summary shows, and the player opens "Tu oficio" and closes it
- **THEN** the button had the badge before and has none after

#### Scenario: Landing at level 0
- **GIVEN** a player at level 0 who lands
- **WHEN** the summary shows
- **THEN** no line speaks of the level
