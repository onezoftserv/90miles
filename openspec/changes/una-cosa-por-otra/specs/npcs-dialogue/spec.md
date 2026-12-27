## ADDED Requirements

### Requirement: Nobody trades a thing for the same thing
An offer that gives the very item the player holds out SHALL be dimmed in the trade window and SHALL say so in place of a price, and its pictures SHALL show no price either. Choosing it SHALL ask nobody and SHALL be answered in the window. The host SHALL refuse such an ask and take nothing. An offer that is sold out SHALL go on saying that. The words SHALL fit in one row, for every trader's every offer, in Spanish and English and at both sizes of letters. One offline player reads and is refused the same.

#### Scenario: Solo, rope in hand
- **GIVEN** one offline player who holds 5 ropes out to Ramón
- **WHEN** they choose his rope
- **THEN** the window says that it is the same thing, they still hold 5 ropes, and his fishing line can be bought with rope as before

#### Scenario: An ask from an older window
- **GIVEN** the same player
- **WHEN** an ask to pay for his rope with rope reaches the host
- **THEN** nothing is taken and nothing is given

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
