## ADDED Requirements

### Requirement: Saturday's medida
On a date that is a Saturday the day's trips, the lone player's and the party's, SHALL have one medida, the same in both and for everybody whose copy has the same series. The date SHALL deal it from those whose file says they are for Saturdays, shuffled again each time all have come, and never the same on two Saturdays running. On the other six days the trips SHALL have none. Nobody SHALL be able to add another, change it or take it off, and it SHALL hold whether or not the player has opened the medidas. The trip that counts SHALL give its stamp as any trip that counts does ("The rubber stamp"); the trip repeated for the love of it SHALL have the same medida and give none. The number that orders the results SHALL not change by it. A medida SHALL be for Saturdays only when the careful run bot, alone, on numbers 1 to 40, lands with it at least half of the numbers it lands without it. With exactly 1 player, offline, the date is enough.

#### Scenario: Solo, a Saturday
- **GIVEN** two offline players with the same series on Saturday 13 March 2027, one of whom has never seen the list of medidas
- **WHEN** both start the day's trip
- **THEN** both have the same medida, and whoever lands has its stamp

#### Scenario: Solo, a Tuesday
- **GIVEN** one offline player on a Tuesday
- **WHEN** they start the day's trip
- **THEN** it has none

#### Scenario: Solo, all of them
- **GIVEN** a deck of seven and one offline player who plays seven Saturdays from the first of a round
- **WHEN** the medidas are listed
- **THEN** each came once, and the eighth Saturday's is not the seventh's

#### Scenario: Solo, once more for the love of it
- **GIVEN** one offline player whose counted Saturday ended on island 3
- **WHEN** they repeat it and land
- **THEN** the medida was in force, and no stamp is given

#### Scenario: With friends
- **GIVEN** a party of three in the lobby of a Saturday's trip
- **WHEN** they read it
- **THEN** each lobby has a row with the medida's name and plain line, and no button to change it
