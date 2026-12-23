## ADDED Requirements

### Requirement: The Saturdays ahead
The command that looks ninety days ahead ("Ninety days ahead") SHALL play each Saturday with its medida, and its line for that day SHALL name it. A Saturday on which the careful player does not get past the first island with it, and does without it, SHALL be told apart from a broken day: it is dealt another medida by a line in the source, before the release goes out, and that release raises the series. The card ("The card") SHALL hold the medidas of ten Saturdays and SHALL say when they moved. Everything runs offline with exactly 1 player.

#### Scenario: Solo, a Saturday too many
- **GIVEN** a commit in which one Saturday's medida ends the careful player's trip on the first island
- **WHEN** the command looks 90 days ahead
- **THEN** that date comes among the first with the medida's name, and with another one dealt the other Saturdays keep theirs
