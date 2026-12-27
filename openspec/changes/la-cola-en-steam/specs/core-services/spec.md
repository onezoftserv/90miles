## ADDED Requirements

### Requirement: Steam keeps the day's tables
The copy of the game made for Steam SHALL answer what "Where a store's table plugs in" asks from Steam's own score tables: two for each date that somebody plays, one of those who go alone and one of the groups', highest first, with one entry for each account. It SHALL ask Steam one thing at a time, SHALL take an answer only as the answer to what was asked, and SHALL always ask it to keep the better of two results. A name SHALL be shown as the player has it on Steam, cut and cleaned as any name from outside, and as «Alguien» / "Somebody" when Steam does not say it within 2 seconds; people the player has blocked are left out. No name and no account SHALL be written in the log. With Steam closed, offline or absent the copy SHALL be like one without a store. The same with exactly 1 player.

#### Scenario: Solo, a day like any other
- **GIVEN** exactly 1 player with Steam open, and two friends who already played today
- **WHEN** they set out, die at mile 52 and look at the page
- **THEN** Steam has one entry of theirs, with mile 52 and its details in the place of the 0, and the line shows the three

#### Scenario: Solo, offline
- **GIVEN** exactly 1 player in the Steam copy with no connection
- **WHEN** they open the page of the day, play and come back to it
- **THEN** they see their own line, as in a copy without a store, and nothing waited

#### Scenario: Solo, only looking
- **GIVEN** exactly 1 player on a day when nobody has played
- **WHEN** they open the page and close it
- **THEN** no table was made

#### Scenario: Solo, two things asked at once
- **GIVEN** the page asking for the friends' list while the player presses "Salir solo"
- **WHEN** Steam answers one and then the other
- **THEN** neither answer is taken for the other, and the question about the player's own entry went first

#### Scenario: A name full of signs
- **GIVEN** a friend whose Steam name holds markup, pictures and letters the game cannot draw
- **WHEN** the line shows them
- **THEN** the name is plain text with the letters that can be drawn, or "Alguien" with none left, and the row keeps its height

### Requirement: What Steam cannot say is not a no
The copy for Steam SHALL say that a table holds nothing of the player's only when Steam says that there is no such table, or when two different questions came back empty, with a line to Steam's servers before and after them. An answer that did not come, or that Steam says went wrong, SHALL count as "it could not say", and no question SHALL be sent behind one that has not come until it comes or 30 seconds pass. What a table holds of the account that is in SHALL end a day here only when the profile has that account as its owner's. The same with exactly 1 player.

#### Scenario: Solo, an empty answer that was false
- **GIVEN** exactly 1 player whose table holds mile 40 from their laptop, and a Steam that answers the first question with an empty list
- **WHEN** their desktop computer has mile 60 of a second try waiting to be sent
- **THEN** the second question finds the row, mile 60 is not sent and is not asked about again

#### Scenario: Solo, a late answer
- **GIVEN** exactly 1 player whose question about the friends was given up after 5 seconds
- **WHEN** its answer comes, empty, while the game wants to know the player's own entry
- **THEN** it is not taken for that answer, and nothing is sent because of it

#### Scenario: Solo, the first of the day
- **GIVEN** exactly 1 player with internet on a day when nobody has played yet
- **WHEN** they press "Salir solo"
- **THEN** Steam's answer that there is no such table is a "there is none", and the trip starts without waiting the 3 seconds

#### Scenario: Solo, a brother who already went
- **GIVEN** a computer whose profile is its owner's, and a brother who played today on his own laptop and is in with his account, refused here
- **WHEN** exactly 1 player presses "Salir solo"
- **THEN** the trip starts, and the brother's result does not end the owner's day

#### Scenario: Three friends
- **GIVEN** a host and two guests, all in Steam copies, who began the day's trip together
- **WHEN** it ends
- **THEN** each copy sends its own player's entry to the groups' table

## MODIFIED Requirements

### Requirement: What goes to a table
With a table ready, a counted daily SHALL send a 0 when it starts and its count with its details when it ends, to the table of its series, its date and its trip, one entry for each player of a party that started it. A result SHALL be sent only after the table has said that it holds no result of this player's for that trip; if it could not say, or says that there is nothing at all where this copy already sent the 0, nothing is sent. A trip repeated, gone along on, joined halfway, finished another day or on another series, or with no result SHALL send nothing at its end. A result that could not be sent SHALL wait in the profile and SHALL be sent by the same rule the next time the table is ready: today's first, then the newest, no more than 6 of other days in 10 minutes, and one that fails holds up none behind it. One that went, or that found another there, SHALL not be asked about again. A result SHALL go only with the store account that was in when its trip began. One begun with none SHALL go with the one that is in; on Steam, only if the profile has that account as its owner's ("Another account of the store"), and not while the question about it has no answer. A result more than 7 days old SHALL no longer be sent to Steam, nor asked about again. A lone player's trip follows all of it with exactly 1 player.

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

#### Scenario: Solo, a brother
- **GIVEN** a trip that exactly 1 player finished with Steam closed, on a computer whose profile already has their account
- **WHEN** their brother opens the game with his, and says that the logros are not his
- **THEN** the result is not sent under his name, and it goes the next time that its owner's account is in

#### Scenario: Solo, two weeks without internet
- **GIVEN** exactly 1 player who finished a day's trip offline and gets a connection 14 days later
- **WHEN** they open the game with Steam
- **THEN** that result stays in their profile and goes to no table, and today's goes as any other
