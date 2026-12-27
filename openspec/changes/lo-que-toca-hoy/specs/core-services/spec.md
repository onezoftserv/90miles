## ADDED Requirements

### Requirement: The daily kept in a file of its own
The lone player's daily, counted or repeated, SHALL be kept in a file apart from their other run's, by the same rules ("The solo run kept in a file", "Going on undoes nothing"): starting, leaving, ending or losing one SHALL never touch the other. What is kept SHALL also hold the sittings, the series it was dealt with and its mark, if it has one ("One try counts"). When a counted daily ends, its result SHALL be in the profile before its file goes, so that no blackout loses both; while the profile can't be saved the file SHALL stay. A counted trip whose file can't be written SHALL not start, and spends nothing. A file whose sittings are fewer than the profile remembers SHALL still be gone on with, counted as one more than the larger. While another copy of the game plays it, the daily SHALL be neither started, repeated nor gone on with. It is a solo rule, offline.

#### Scenario: Solo, two trips at once
- **GIVEN** one offline player with an ordinary run left on island 4
- **WHEN** they play the day's trip to its end
- **THEN** the title still offers "Seguir el viaje", island 4, as they left it

#### Scenario: Solo, the light goes at the worst moment
- **GIVEN** a counted daily whose player has just died
- **WHEN** the program is killed at any point between the death and the summary
- **THEN** opening the game again shows either the result, or the trip on its last island with one more sitting, and never a day with neither

#### Scenario: Solo, an older copy of the file
- **GIVEN** a profile that remembers 3 sittings and a kept file with 2, all a power cut left
- **WHEN** the player goes on with the trip
- **THEN** it is their sitting number 4

### Requirement: The days in the profile
The profile SHALL keep the last 100 dailies a player started alone, each by its date: the trip's own name, whether it is under way or ended, when it began, its sittings, its mark, its count ("The count of a trip") and what is needed to say again the line it ended with. It SHALL hold no text in any language. When two copies of the game save one profile, an ended day SHALL win over one under way, and of two under way the larger number of sittings. A copy of the game that knows nothing of dailies SHALL carry them untouched, and none of this SHALL make it set the profile aside. The profile stays on the player's computer; the same with exactly 1 player, offline.

#### Scenario: Solo, an old copy in between
- **GIVEN** a profile with five days in it
- **WHEN** a version of the game from before the daily opens it, plays a run and saves, and the new one opens it again
- **THEN** the five days are there

#### Scenario: Solo, two windows
- **GIVEN** two copies of the game open on one computer, and the day's trip ended in the first
- **WHEN** the second, which had read the profile before, saves something of its own
- **THEN** the day is still ended, with its result
