## ADDED Requirements

### Requirement: The fire says what it can take
While the prompt is on a lit fire or a lit raft's stove, on its sticks or on its pot, it SHALL add at most one row. With raw food still roasting it says it is not done. With bare sticks and no pot, and nothing in hand that goes on the fire, it names the first thing in the bag that roasts, else the pot, as what to take in hand. With the pot on and nothing in hand that goes in it, it names the first food of the bag that does; with none, how many things a dish takes; once there are enough, that the hand has to be empty, if it is not. A fire that is out adds nothing, and an unnamed plant is never named. The row reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, the fish in the bag
- **GIVEN** one offline player at a lit fire with a knife in hand and raw fish in the bag
- **WHEN** they look at the fire
- **THEN** under its own verb the prompt reads "Pa' la candela, cógelo en la mano: Pescado crudo", and with the fish in hand it does not

#### Scenario: Solo, taken off too soon
- **GIVEN** a raw fish on the sticks
- **WHEN** a player looks at it before it is done
- **THEN** the prompt adds "Todavía le falta candela."

#### Scenario: Solo, a knife over a full enough pot
- **GIVEN** a pot with 2 raw fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the prompt adds "Pa' cocinar, con la mano vacía."
