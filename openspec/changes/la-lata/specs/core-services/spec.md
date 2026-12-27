## MODIFIED Requirements

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger and Ánimo SHALL be the lower of the arrival's and the last ones, but for what "The lost work is given back" gives. Energy SHALL be, with the same exception, the lower of the last one and the arrival's plus what lying down has given since: a rest is paid in hours, thirst and hunger, and the hours stay spent, and the thirst and hunger too but for that same exception, while what a meal gave goes as the meal comes back. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. A companion that asked to stay and was talked round SHALL stay talked round, for the Ánimo that it cost stays spent; one that nobody insisted with asks again. Nothing else gained on the island SHALL be kept, but for what the tin gave that had been left in it on another trip (`endings-progression`, "The tin"). A heavy find that came beside the raft is something the player brought: while it is not used up it SHALL lie beside the raft site again, and one of the island's own SHALL not stand in for one that was.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

#### Scenario: Solo, out of the tin
- **GIVEN** a solo player who landed with 1 rope, opened the tin of another trip, took a flare out of it, and found a second rope
- **WHEN** they close the game and go on
- **THEN** they stand on the shore with 1 rope and the flare, and the tin is empty

#### Scenario: Solo, closed after a night's sleep
- **GIVEN** a solo player who landed with 20 energy and slept it back to 85
- **WHEN** they close the game and go on
- **THEN** they stand on the shore the same morning with 85 energy

#### Scenario: Solo, closed after a meal
- **GIVEN** a solo player who landed with 20 energy and ate on the island up to 50
- **WHEN** they close the game and go on
- **THEN** they stand on the shore with 20 energy, and the food is on the island again

#### Scenario: Put down, not lost
- **GIVEN** a solo player who brought 3 ropes and laid them on the ground
- **WHEN** they close the game and go on
- **THEN** the 3 ropes are in the bag

#### Scenario: Caught
- **GIVEN** a solo player whom a patrol has just caught
- **WHEN** they close the game and go on
- **THEN** the capture goes on

#### Scenario: A heavy find that sailed
- **GIVEN** a solo player whose outboard motor rode with the raft to this island
- **WHEN** they close the game and go on
- **THEN** the motor lies beside the raft site, once

#### Scenario: A heavy find used up
- **GIVEN** a solo player who used up the motor they brought
- **WHEN** they close the game and go on
- **THEN** no motor comes back

#### Scenario: Solo, a yes paid for
- **GIVEN** a solo player on the last island who has insisted with Tomás and lost 20 Ánimo for it
- **WHEN** they close the game and go on
- **THEN** the Ánimo stays lost, he does not ask to stay again, and the raft's launch prompt names nobody
