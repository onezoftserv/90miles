## ADDED Requirements

### Requirement: A new phone brings the player's memories along
On Android the game SHALL let the phone's own backup keep its files, so that a copy installed on another phone of the same player, or again on the same one, starts with their name, settings, profile and the run they left. "Tus datos" SHALL say that the phone may do this.

#### Scenario: Alone, on a new phone
- **GIVEN** exactly 1 player who left a run halfway, on a phone with the backup turned on
- **WHEN** the game is installed on their next phone and opened, with no network
- **THEN** it knows their name and the title offers the run they left

#### Scenario: A phone with no backup
- **GIVEN** a phone whose backup is off
- **WHEN** the player plays
- **THEN** their files stay on that phone alone, as before

## MODIFIED Requirements

### Requirement: What the game knows of a player
A phone's copy SHALL say, from its credits and with no network, what it keeps on the phone and that the phone's own backup may take it along, what leaves it when playing with others and to whom, what a report carries, which permissions it has, and where to ask, in Spanish and English. The same text SHALL stand in `docs/release/privacy.md`. The copy SHALL ask for no permission that the text does not name, and SHALL call no web address.

#### Scenario: Alone with no network
- **GIVEN** exactly 1 player on a phone with no network
- **WHEN** they open the credits and tap "Tus datos"
- **THEN** they read all of it, and the phone's back gesture leaves them in the credits

#### Scenario: A computer
- **WHEN** the credits open on Windows
- **THEN** they are as they were, with only "Volver" at their foot
