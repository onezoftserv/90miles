## ADDED Requirements

### Requirement: The oficio the day deals
In a daily, and in a daily played again, the date SHALL deal each player's oficio, the same for everybody who plays that day, and what a player has saved for their own runs SHALL be neither used nor changed (the one exception to ui-shell "Choosing a background"). The deck SHALL hold every oficio whose file allows it and that needs no landing to be opened, and SHALL be shuffled again each time it has gone round, so that a lone player never gets the same one two days running and plays them all in one round. In a group each player SHALL have a different one: the day's four go to those who start in the order of their seats, whichever seats those are, so every party of the same size has the same ones that day; whoever comes in later gets the first of the four that nobody has, neither in the trip nor in the part that waits for somebody who left ("A friend who leaves first"), and with the four taken, that of somebody who is not there; whoever comes back to their part finds their own oficio in it. The host SHALL deal when a player appears, with the oficio's kit and skills; an ask for another is answered with the one dealt. A trip that was put down goes on with the oficio it had. An oficio SHALL be out of the deck while a careful player lands with it less than half as often as with the middle one. A clave and a normal run deal nothing.

#### Scenario: Solo, today's card
- **GIVEN** one offline player who has the Médico saved, on a day whose card is the Músico
- **WHEN** the daily starts
- **THEN** they are a Músico with the Músico's kit and skills, and their next normal run is a Médico's

#### Scenario: Solo, two rounds of it
- **GIVEN** a deck of six and one offline player who plays every day of two whole rounds, twelve days from the first card of a shuffle
- **WHEN** the oficios are listed
- **THEN** each came out twice, and never on two days running

#### Scenario: Four friends
- **GIVEN** a group of four on one day
- **WHEN** the trip starts
- **THEN** the four have different oficios, and none is El Recomendado even if one of them has opened him

#### Scenario: A guest who wants another
- **GIVEN** a party of two whose guest asks to be a Médico
- **WHEN** the daily starts
- **THEN** the host answers with the day's second card, and the guest plays that

#### Scenario: Two who sit apart
- **GIVEN** a party of two in seats 0 and 2, because the guest had seat 2 another evening, and another party of two in seats 0 and 1
- **WHEN** both start the same day's trip
- **THEN** both have the same two oficios

#### Scenario: Somebody comes in later
- **GIVEN** a party of three whose second player left on island 2, alive, on their feet and free, so that their part waits for them
- **WHEN** a friend joins on island 3, and the one who left comes back on island 4
- **THEN** the friend has the day's fourth oficio, and the one who left has the one they had
