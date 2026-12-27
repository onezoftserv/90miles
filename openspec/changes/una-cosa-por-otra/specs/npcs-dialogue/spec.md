## ADDED Requirements

### Requirement: Nobody trades a thing for the same thing
An offer that gives the very item the player holds out SHALL be dimmed in the trade window and SHALL say so in place of a price. Choosing it SHALL ask nobody and SHALL be answered in the window. The host SHALL refuse such an ask and take nothing. An offer that is sold out SHALL go on saying that. The words SHALL fit in one row, for every trader's every offer, in Spanish and English and at both sizes of letters. One offline player reads and is refused the same.

#### Scenario: Solo, rope in hand
- **GIVEN** one offline player who holds 5 ropes out to Ramón
- **WHEN** they choose his rope
- **THEN** the window says that it is the same thing, they still hold 5 ropes, and his fishing line can be bought with rope as before

#### Scenario: An ask from an older window
- **GIVEN** the same player
- **WHEN** an ask to pay for his rope with rope reaches the host
- **THEN** nothing is taken and nothing is given
