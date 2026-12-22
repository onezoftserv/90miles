## ADDED Requirements

### Requirement: The party's daily kept by its host
The party's trip of the day, counted or repeated, SHALL be kept on the host's computer in a file apart from the party's other run, from the lone player's run and from the lone player's daily, by the rules of "The party's run kept by its host" and "The daily kept in a file of its own". Guests SHALL keep only their day in their own profile. The sittings SHALL be the host's and be told with the result. A party's day whose trip has no file on this computer SHALL be closed with no result when its day turns, the one exception to the mile 0 of "One try counts". When two copies of the game save one profile, a day closed with no result SHALL give way to the same trip under way or with a result (the one exception to "The days in the profile"). Going on with it SHALL be offered on the page of the day and not by "Hospedar partida", whose own kept run stays as it was. The same with exactly 1 player hosting.

#### Scenario: Four files
- **GIVEN** a player with a lone run, a party's run, the lone trip of the day and the party's, all left halfway
- **WHEN** they go on with the party's trip of the day and it ends
- **THEN** the other three are still offered where they were

#### Scenario: One player hosting
- **GIVEN** exactly 1 player, who hosted yesterday's party trip and left it on island 3 with Papo
- **WHEN** they go on with it, alone, today
- **THEN** the trip goes on from that shore, one more sitting, marked as finished another day
