## ADDED Requirements

### Requirement: Nobody trades a thing for the same thing
An offer that gives the very item the player holds out SHALL be dimmed in the trade window and SHALL say so in place of a price, and its pictures SHALL show no price either. Choosing it SHALL ask nobody and SHALL be answered in the window. The host SHALL refuse such an ask and take nothing. An offer that is sold out SHALL go on saying that. For a plant the party has not named, the offer of that plant SHALL be priced and sold as any other. The words SHALL fit in one row, for every trader's every offer, in Spanish and English and at both sizes of letters. One offline player reads and is refused the same.

#### Scenario: Solo, rope in hand
- **GIVEN** one offline player who holds 5 ropes out to Ramón
- **WHEN** they choose his rope
- **THEN** the window says that it is the same thing, they still hold 5 ropes, and his fishing line can be bought with rope as before

#### Scenario: An ask from an older window
- **GIVEN** the same player
- **WHEN** an ask to pay for his rope with rope reaches the host
- **THEN** nothing is taken and nothing is given

#### Scenario: Solo, an unnamed mushroom in hand
- **GIVEN** one offline player who holds beach mushrooms that nobody has named out to Ramón, who sells them
- **WHEN** the window opens, and they then buy his
- **THEN** no row says that it is the same thing, he sells it at its price, and it has its name from then on

### Requirement: One of a thing is not named in the plural
A price of one unit of the held item SHALL be told without naming it ("con 1 basta" / "one will do"), and the gift of one unit SHALL name the item as the top of the window does. A price of two or more SHALL count the item as before. One offline player reads the same.

#### Scenario: Solo, a coin in hand
- **GIVEN** one offline player who holds one coin out to Ramón, wary, whose rope costs one coin and whose fishing line costs two
- **WHEN** the window opens
- **THEN** the rope's row says that one will do, and the fishing line's says "2 coins"

#### Scenario: Solo, a gift of rope
- **GIVEN** the same player with rope in hand
- **WHEN** they read the gift's row
- **THEN** it says "Rope x1", not "ropes x1"

### Requirement: The worth stays in sight beside a long name
Where a row of the trade window would run past its room (the window's width for what is offered, the pictures for the prices and the gift), the item's name SHALL be cut with "…" and what the item is worth, or how many of it, SHALL show whole, in Spanish and English and at both sizes of letters. One offline player reads the same.

#### Scenario: Solo, a drink with a long name
- **GIVEN** one offline player in English with the homemade rehydration drink in hand
- **WHEN** a trade window opens
- **THEN** its first row ends in "(worth 2)" and the gift's in "x1"
