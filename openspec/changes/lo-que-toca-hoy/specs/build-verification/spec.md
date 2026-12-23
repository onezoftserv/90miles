## ADDED Requirements

### Requirement: Ninety days ahead
The repository SHALL have one command that, from a date and a number of days, deals each day's trips as the game would, makes every island each could reach, checks that each has a way out, and plays the lone player's trip with the careful player of the run bot, as the daily kind with that day's oficio. It SHALL print one line a day and, first, the days on which an island had no way out or the player did not get past the first. A release SHALL be preceded by it for the next 90 days. A day found broken SHALL be dealt again by a line in the source before the release goes out, and that release SHALL raise the series. Everything runs offline with exactly 1 player.

#### Scenario: Solo, a bad Tuesday
- **GIVEN** a commit in which one date's second island has no way out
- **WHEN** the command looks 90 days ahead
- **THEN** that date comes first, with its number and the island, and no other day is changed by dealing it again
