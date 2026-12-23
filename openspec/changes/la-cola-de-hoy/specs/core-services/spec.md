## ADDED Requirements

### Requirement: Where a store's table plugs in
The game SHALL have one place where a store's score table is asked, and it SHALL do only this: say the present time by the store's clock, say by a short sum whose entries these are, say whether a result that waits may go and whether what it holds of that account is this profile's, open the table of a series, a date and one of the two trips, read the player's own entry, send one, read the friends' and read those around the player's. A copy with no store SHALL have one that answers nothing, and the game SHALL be whole with it. No screen, trip or save SHALL wait for an answer to go on, but for the 3 seconds of "The try on another computer". "There is none" and "it could not say" SHALL be two answers. Looking at the page SHALL make no table; sending does. What a table answers SHALL be taken as somebody's word: names shown as plain text of at most 24 letters, and a row left out when its details do not lead to its number. Tests, bots and recordings SHALL reach no store. The same with exactly 1 player.

#### Scenario: Solo, no store
- **GIVEN** one offline player in a copy with no store
- **WHEN** they play the day's trip and look at the page
- **THEN** nothing was asked of anybody and nothing is waiting

#### Scenario: Solo, a table that never answers
- **GIVEN** one player in a store's copy whose table never answers
- **WHEN** they open the page, play and come back to it
- **THEN** the page showed at once with their own line, and the result is in their profile, waiting

#### Scenario: Solo, a row that does not add up
- **GIVEN** a friend's row whose number says a landing and whose details say that it did not land
- **WHEN** the line is shown
- **THEN** that row is not in it

### Requirement: What goes to a table
With a table ready, a counted daily SHALL send a 0 when it starts and its count with its details when it ends, to the table of its series, its date and its trip, one entry for each player of a party that started it. A result SHALL be sent only after the table has said that it holds no result of this player's for that trip; if it could not say, or says that there is nothing at all where this copy already sent the 0, nothing is sent. A trip repeated, gone along on, joined halfway, finished another day or on another series, or with no result SHALL send nothing at its end. A result that could not be sent SHALL wait in the profile and SHALL be sent by the same rule the next time the table is ready: today's first, then the newest, no more than 6 of other days in 10 minutes, and one that fails holds up none behind it. One that went, or that found another there, SHALL not be asked about again. A result SHALL go only with the store account that was in when its trip began, and one begun with none SHALL go with the one that is in. A lone player's trip follows all of it with exactly 1 player.

#### Scenario: Solo, a landing without a connection
- **GIVEN** one player in a store's copy who sets out with a connection and lands without one
- **WHEN** they open the game the next day with it
- **THEN** the result goes to the table of the day of the trip, in the place of the 0

#### Scenario: Solo, the result was already there
- **GIVEN** one player whose table holds a result of that day from another computer
- **WHEN** a result that was waiting could be sent
- **THEN** it is not

#### Scenario: Solo, two people on one computer
- **GIVEN** one player whose result waits because there was no connection
- **WHEN** her brother opens the game with his own store account
- **THEN** nothing of hers goes up under his name, and it goes when she comes back

#### Scenario: Three friends, one halfway
- **GIVEN** a party's counted trip begun by two players and joined by a third on island 3, all in a store's copy
- **WHEN** it lands
- **THEN** two entries go up, each sent by its player's own game, and the third sends none

### Requirement: The try on another computer
With a table ready, starting the lone player's counted daily SHALL first ask it for the player's own entry of that trip, for at most 3 seconds: the one exception to "One try counts", which asks only this computer. A party's trip SHALL wait for no table: the host knows of each player only what their own copy tells it (coop-networking "Whoever already went"). If it holds a result, the day SHALL be ended here too, with that result, and can only be repeated; the text to share SHALL then have no line about the death, since a table does not say what it was. If it holds a 0 and this computer knows nothing of the trip, the page SHALL say «Lo empezaste en otra computadora: allá lo sigues.» / "You started it on another computer. Continue it there." and start nothing. In neither case SHALL a trip of another day have been closed. If it does not answer, or the account that is in is somebody else's, the trip SHALL start. With exactly 1 player and no store there is nothing to ask.

#### Scenario: Solo, from the laptop to the desktop
- **GIVEN** one player who died at mile 27 on their laptop
- **WHEN** they press "Salir solo" on their desktop computer with the same store account
- **THEN** no trip starts, and the page says mile 27 and offers to repeat it

#### Scenario: Solo, the store is down
- **GIVEN** one player whose store gives no answer
- **WHEN** they press "Salir solo"
- **THEN** within 3 seconds they are on the sandbar
