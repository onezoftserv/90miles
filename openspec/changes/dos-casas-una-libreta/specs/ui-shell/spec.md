## ADDED Requirements

### Requirement: The account in the settings
In the copy made for Steam, while it knows whose account is in, the Ajustes opened from the title SHALL have a box «Lo guardado aquí es de mi cuenta de Steam» / "What's saved here belongs to my Steam account": on for an account that the profile knows as its owner's, off for one it was told is not, and off while the title's question has no answer. Turning it on or off SHALL count as that answer from then on ("Another account of the store"), and going back to the title SHALL join, or ask what there is to ask, also when this start has asked already. Turning it off SHALL take nothing apart that was joined, neither here nor on Steam. In the Ajustes of a run, in every other copy, with Steam closed, and with exactly 1 player offline, the box is not there and the rest of the window stands as it did.

#### Scenario: Solo, answered too fast
- **GIVEN** one player who picked "Dejarlas aparte" without reading, with 6 runs here and 14 on Steam
- **WHEN** they tick the box in Ajustes, go back to the title and pick "Juntarlas"
- **THEN** there are 20 runs

#### Scenario: Solo, no store
- **GIVEN** one offline player in a copy with no store
- **WHEN** they open Ajustes
- **THEN** there is no such box, and every row is where it was

### Requirement: A day begun on another computer
When the profile says that a date's trip began on another computer and is under way there, and its file is not here, the page of the day SHALL say it and start nothing on that date: one row more for the tables of "The page of the day" and "The month's page". A party's keeps the words it has, that it stayed at the host's place, also when the host was this player.

| Where | Español | English |
| --- | --- | --- |
| The page, on that date | Lo empezaste en otra computadora: allá lo sigues. | You started it on another computer. Continue it there. |
| The button on the title | El de hoy lo empezaste en otra computadora. | You started today's on another computer. |
| The month, three dots | 13 de marzo. A medias, en tu otra computadora. | March 13. Unfinished, on your other computer. |

One of another day SHALL not stand above today's on the page, and starting today's SHALL ask nothing about it and close nothing. When a store's table turns out to hold a result of that date, the day SHALL be ended here with it ("The try on another computer") and the page SHALL say so without being opened again. The same with exactly 1 player, offline.

#### Scenario: Solo, yesterday's on the laptop
- **GIVEN** one player who left yesterday's trip on island 2 of the laptop
- **WHEN** they pick "Salir solo" on the desktop
- **THEN** nothing is asked, today's begins, and yesterday's can still be finished on the laptop

#### Scenario: Solo, it ended meanwhile
- **GIVEN** one player whose desktop believes that today's is under way on the laptop, where they died at mile 40 an hour ago with internet
- **WHEN** they open the page of the day on the desktop
- **THEN** as soon as the table answers the page says mile 40 and offers to repeat it
