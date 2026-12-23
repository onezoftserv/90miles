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
The copy for Steam SHALL say that a table holds nothing of the player's only when two different questions came back empty with a line to Steam's servers before and after them. An answer that did not come SHALL count as "it could not say", and no question SHALL be sent behind it until it comes or 30 seconds pass. A result begun with no Steam SHALL go only with an account that the profile has as its owner's, or with the first one there ever was; never with one the player said was not theirs, and not while that question has no answer. A result more than 7 days old SHALL no longer be sent. The same with exactly 1 player.

#### Scenario: Solo, an empty answer that was false
- **GIVEN** exactly 1 player whose table holds mile 40 from their laptop, and a Steam that answers the first question with an empty list
- **WHEN** their desktop computer has mile 60 of a second try waiting to be sent
- **THEN** the second question finds the row, mile 60 is not sent and is not asked about again

#### Scenario: Solo, a late answer
- **GIVEN** exactly 1 player whose question about the friends was given up after 5 seconds
- **WHEN** its answer comes, empty, while the game wants to know the player's own entry
- **THEN** it is not taken for that answer, and nothing is sent because of it

#### Scenario: Solo, a brother
- **GIVEN** a trip that exactly 1 player finished with Steam closed, on a computer whose profile already has their account
- **WHEN** their brother opens the game with his, and says that the keepsakes are not his
- **THEN** the result is not sent under his name, and it goes the next time that its owner's account is in

#### Scenario: Three friends
- **GIVEN** a host and two guests, all in Steam copies, who began the day's trip together
- **WHEN** it ends
- **THEN** each copy sends its own player's entry to the groups' table
