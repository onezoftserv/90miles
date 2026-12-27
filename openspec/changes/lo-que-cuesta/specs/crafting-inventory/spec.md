## MODIFIED Requirements

### Requirement: An effect's limit
An effect that names a limit SHALL fire at most once a day, once a run, or once per reader, as its limit says, for each player it lands on: the host keeps the claims in the run's record and skips the effect for a player who already claimed it within the limit, while the effects beside it still apply. A gain that finds no room at all in its meter is not claimed: the day's one is still theirs when there is room for it. An effect with no limit always fires. What a player has already had SHALL reach every peer with their meters, so the row and the card of a client leave it out as the host's do, and it is kept with a saved run as the claims are: going on gives back both as they were on arrival, so what is promised is what is given. A lone player's effects are limited the same way.

#### Scenario: Solo, a limited effect waits for the next day
- **GIVEN** one offline player and an item whose use gives 5 morale limited to once a day
- **WHEN** they use two of it on day 1 and one on day 2
- **THEN** they gain 5 morale on day 1 and 5 on day 2

#### Scenario: Solo, a treat on a full Ánimo
- **GIVEN** one offline player with 100 morale who drinks the day's first milordo
- **WHEN** their morale has fallen to 80 and they drink another the same day
- **THEN** the second gives the Ánimo that the first had no room for

#### Scenario: Solo, going on with a kept run
- **GIVEN** one offline player who had a milordo today after coming ashore, and closed the game
- **WHEN** they go on with the run and look at another
- **THEN** its row says "Ánimo +3", and drinking it gives that

#### Scenario: A client's line after the milordo
- **GIVEN** a host and a client whose player drank a milordo today
- **WHEN** the client reads the line of a second one
- **THEN** it says "Sed +20" and no Ánimo, and the next day it says "Ánimo +3" again
