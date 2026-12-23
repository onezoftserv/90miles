## MODIFIED Requirements

### Requirement: Stirred in steps
A creature's data SHALL be able to give it stir rules (`stir`): a radius, a gain per second for a player walking, running or swimming inside it that falls to nothing at the radius, a gain for a noise on the world's bus that reaches it, and a drain. The gain of a player who moves SHALL be multiplied by how much noise that player makes (NOISE_RADIUS, the Ex-militar's half). A creature without them is stirred by nothing. The host SHALL keep one meter per such creature, filled only by players it sees moving (a crouch, a crawl, a float, a dive and standing still add nothing) and never by anything a client reports, and SHALL sync the step the meter stands at (calm, rustle, alert, swarm), which every peer draws on the creature. A brain MAY put its creature past stirring: the crab nest is stirred only while quiet.

#### Scenario: Solo runs beside the crab nest
- **GIVEN** one offline player beside a quiet crab nest by day
- **WHEN** they run back and forth one tile from it
- **THEN** the nest shows rustle, then alert, then swarm, in that order, within 6 s

#### Scenario: Solo crouches past
- **GIVEN** one offline player one tile from a quiet crab nest
- **WHEN** they move crouched beside it for 20 s
- **THEN** its meter is still 0 and nothing comes out

#### Scenario: Solo walks straight past
- **GIVEN** one offline player walking a straight line that passes one tile from the nest
- **WHEN** they have passed
- **THEN** the nest never got past rustle and nothing came out

#### Scenario: Left alone it settles
- **GIVEN** a crab nest that one offline player ran past until it rustled
- **WHEN** the player stands still for 6 s
- **THEN** the nest is calm again

#### Scenario: A kicked-in nest
- **GIVEN** a crab nest one offline player has just kicked in
- **WHEN** they run beside it for 4 s
- **THEN** it stays calm and nothing comes out

#### Scenario: Noise during a swarm is not saved up
- **GIVEN** one offline player who set off a crab nest and struck the crabs beside it
- **WHEN** they walk away and the swarm ends
- **THEN** the meter starts again from 0 and the nest does not swarm again

#### Scenario: Solo, the Ex-militar's steps
- **GIVEN** one offline Ex-militar and, in another run, one offline Pescador, each beside a gull colony, a crab nest and a tied dog
- **WHEN** they run back and forth one tile from it
- **THEN** it takes the Ex-militar at least twice as long to set it off
