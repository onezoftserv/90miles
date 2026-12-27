## ADDED Requirements

### Requirement: The lost work is given back
Whoever goes on with a run SHALL have at least the tuning's share (`work_back_share`, 0.85) of the thirst, hunger and energy that they had when the island last began for them, as they landed or as they last went on, and each companion of theirs of its thirst and hunger, because what they built on the island is lost with it. Health, Ánimo, wounds and hours SHALL give nothing back, and whoever lay dying when the run was left SHALL get nothing. The same alone, offline, and for each player of a party's run.

#### Scenario: Solo, left with the raft half built
- **GIVEN** a solo player, offline, who landed with 100 thirst, hunger and energy and worked down to 36, 60 and 11
- **WHEN** they save, leave and go on
- **THEN** they stand on the shore with 85 of each, the raft unbuilt and the clock where it was

#### Scenario: Solo, left again and again
- **GIVEN** the same player, who has gone on once with 85 thirst
- **WHEN** they leave the same island once more, dry
- **THEN** they go on with 72, less each time

#### Scenario: Solo, closed in a last stand
- **GIVEN** a solo player in a last stand with no thirst left
- **WHEN** they close the game and go on
- **THEN** they are in the same last stand, as dry as they were

## MODIFIED Requirements

### Requirement: Going on undoes nothing
A run gone on with SHALL begin its island again from the shore. Of what the player brought to the island, only what they still have SHALL come back; health, thirst, hunger and Ánimo SHALL be the lower of the arrival's and the last ones, but for what "The lost work is given back" gives. Energy SHALL be, with the same exception, the lower of the last one and the arrival's plus what lying down has given since: a rest is paid in hours, thirst and hunger, and the hours stay spent, and the thirst and hunger too but for that same exception, while what a meal gave goes as the meal comes back. Wounds, deaths of companions, a capture, the day and the hour SHALL stay as they were. Nothing else gained on the island SHALL be kept. A heavy find that came beside the raft is something the player brought: while it is not used up it SHALL lie beside the raft site again, and one of the island's own SHALL not stand in for one that was.

#### Scenario: A bad stay
- **GIVEN** a solo player who landed with 80 health, 2 coconuts and 3 ropes
- **WHEN** they eat a coconut, fall to 30 health, find a rope, close the game and go on
- **THEN** they stand on the same island's shore with 30 health, 1 coconut and 3 ropes, no earlier than when they closed it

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
