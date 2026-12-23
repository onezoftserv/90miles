## MODIFIED Requirements

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger and Ánimo SHALL be the lower of the arrival's and the last ones. Energy SHALL be what it was when the game closed: a rest is paid in hours, thirst and hunger, and those stay spent. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. Nothing else gained on the island SHALL be kept.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

#### Scenario: Solo, closed after a night's sleep
- **GIVEN** a solo player who landed with 20 energy and slept it back to 85
- **WHEN** they close the game and go on
- **THEN** they stand on the shore the same morning with 85 energy

#### Scenario: Put down, not lost
- **GIVEN** a solo player who brought 3 ropes and laid them on the ground
- **WHEN** they close the game and go on
- **THEN** the 3 ropes are in the bag

#### Scenario: Caught
- **GIVEN** a solo player whom a patrol has just caught
- **WHEN** they close the game and go on
- **THEN** the capture goes on
