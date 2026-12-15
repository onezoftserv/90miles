# Spec Delta

## ADDED Requirements

### Requirement: Marisol under the palm
Marisol SHALL stand on island 1, the sandbar, when the companion lot picks her (chance 0.25), on the free dry cell nearest the island's last palm that a player can walk to; an island with no palm SHALL use the landing rule. The first talk SHALL play her greeting and joining lines and she SHALL join the party. Her thirst SHALL drain at 1.5 times the players' rate. Her lines, rule, needs and ending roles SHALL be data (`npcs/marisol.tres`).

#### Scenario: A lone balsera meets her
- **GIVEN** one offline player on the sandbar in a run whose lot picked her
- **WHEN** they talk to the woman under the palm
- **THEN** they hear her greeting and her warning that she cannot swim, and she walks after them

### Requirement: Marisol rides only what floats under her
A companion SHALL refuse a route whose vessel is not on its list, or a swimmers' route when it cannot swim; Marisol's list SHALL be the raft, the boat and the car. When a launch leaves a companion that stands within the boarding radius because it refuses that vessel, every peer SHALL see it call out its `refuse_vessel` line, and the launch prompt SHALL name it as staying.

#### Scenario: The dolphins
- **GIVEN** one offline player with Marisol beside them
- **WHEN** they launch on the dolphins
- **THEN** she calls out that she will not ride them, and she stays

### Requirement: A broken vessel and a companion who cannot swim
When a companion that cannot swim, or must be carried, lands from a crossing whose vessel broke, the host SHALL count what could hold it up: a broken raft's inner tubes that no rider clung to, and each living rider wearing a float of their own. Companions of that crossing SHALL take them one each in the order they joined; one left with none SHALL drown at sea.

#### Scenario: One tube to spare
- **GIVEN** a lone player and Marisol on a raft that broke with one inner tube left over
- **WHEN** the next island loads
- **THEN** she lands beside the player

#### Scenario: Nothing left
- **GIVEN** a lone player and Marisol on a raft that broke with no tube left over and no float worn
- **WHEN** the next island loads
- **THEN** she is dead, and her ending role is the one for a lost companion

### Requirement: The captain softens toward Marisol
A whole-party capture scene SHALL open, once a run, with the captain softening when Marisol travels with the party (`companion_marisol_alive`): he sees she is pregnant, she speaks, and he releases the party at the next island with nothing taken, writing in formal Spanish that the boat was empty. It SHALL set `captura_previa` and `captura_marisol`, and a later capture SHALL play as before.

#### Scenario: The first capture with her
- **GIVEN** one offline player with Marisol caught by a squad
- **WHEN** the scene plays
- **THEN** the captain lets them go, the party lands on the next island and Marisol stands there with them

#### Scenario: The second capture
- **GIVEN** a party that was let go once for Marisol
- **WHEN** it is caught again
- **THEN** the scene opens with the captain remembering them and plays its check

### Requirement: Companions go with a capture's outcome
When a capture's outcome moves the whole party (a release at the next island or a restart on the previous one), every living companion on the island SHALL go with it and land beside the first living player, instead of being left behind.

#### Scenario: Released together
- **GIVEN** a host and a client whose party has a companion, caught by a squad and released
- **WHEN** the next island loads on both peers
- **THEN** the companion's body stands there on both peers

### Requirement: Leaving Marisol behind
When the party leaves behind a companion whose block has a `left_behind_morale`, every living player's morale SHALL change by it once; Marisol's is -15.

#### Scenario: The lone player leaves her
- **GIVEN** one offline player at 80 morale with Marisol
- **WHEN** they launch on a route that leaves her
- **THEN** their morale is 65
