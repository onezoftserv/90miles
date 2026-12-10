# Spec Delta

## ADDED Requirements

### Requirement: Stirred in steps
A creature's data SHALL be able to give it stir rules (`stir`): a radius, a gain per second for a player walking, running or swimming inside it that falls to nothing at the radius, a gain for a noise on the world's bus that reaches it, and a drain. A creature without them is stirred by nothing. The host SHALL keep one meter per such creature, filled only by players it sees moving (a crouch, a crawl, a float, a dive and standing still add nothing) and never by anything a client reports, and SHALL sync the step the meter stands at (calm, rustle, alert, swarm), which every peer draws on the creature. A brain MAY put its creature past stirring: the crab nest is stirred only while quiet.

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

### Requirement: A swarm calls creatures or draws the patrol
At a full meter a stirred creature SHALL swarm for its data's `swarm_s`: it brings `swarm_count` creatures of `swarm_creature_id` out beside it, going for whoever stirred it, and raises a noise of `swarm_noise_tiles` on the world's bus, which a patrol boat answers by its own noise rule. Raiders it called SHALL be called home when the swarm ends and removed once home. A swarm's noise SHALL NOT stir another creature. Solo: every part works with one offline player; nothing here asks for a teammate.

#### Scenario: Solo brings the nest's crabs out
- **GIVEN** one offline player who ran beside a crab nest until it swarmed
- **WHEN** the swarm starts
- **THEN** two raid crabs are out, released, going for that player, with the nest as their home; after the swarm's time they walk home and are removed

#### Scenario: Solo sets a gull colony off
- **GIVEN** one offline player running beside a gull colony
- **WHEN** it swarms
- **THEN** one noise of 12 tiles is raised at the colony, at least as wide as the radius at which the patrol boat answers a noise, and two gulls are up; a second swarm does not add gulls beyond two

#### Scenario: The fisherman's dog and a horn
- **GIVEN** a tied fisherman's dog and one offline player far from it
- **WHEN** a noise of 6 tiles is made two tiles from the dog
- **THEN** the dog barks (its swarm noise goes out) and calls nothing; another dog's bark beside it does not set it off

### Requirement: Posts rolled per island
The host SHALL place the creatures of `creature_posts.tres` on an island after it is built, each row rolled once from a stream seeded with the run seed and the island's layout id, on a free land cell of the row's terrain, walked at least the row's distance from the landing and clear of everything that stands on the island. No row places anything on the first island of a run. The island generator and its layout hash are unchanged.

#### Scenario: One run, one answer
- **GIVEN** the sandbar as the third island of a run
- **WHEN** its posts are rolled twice for the same run seed
- **THEN** both rolls give the same creatures on the same cells; over 40 run seeds each of the gull colony, the fisherman's dog and the stray dog is there for some and not for all

#### Scenario: The first island
- **GIVEN** the first island of any run
- **WHEN** its posts are rolled
- **THEN** there are none
