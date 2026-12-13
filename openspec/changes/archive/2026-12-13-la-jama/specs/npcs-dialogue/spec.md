## MODIFIED Requirements

### Requirement: The companion state contract
An NPC travelling with the party SHALL be a node in the group `party_companions`, inside the run's session, that answers `companion_state()` with a `CompanionState` or its dictionary form: `npc_id`, `health`, `max_health`, `thirst` (0 to 100), `hunger` (0 to 100; an answer without it reads full), `has_meters`, `alive`, `statuses` (the ids of its active `CompanionStatusData`) and `flask` (0 to 1, or none for a companion with no flask; an answer without it has none). The host owns these values and a client holds what it was sent. An answer of the wrong shape (no id, a wrong type, a number that is not finite) SHALL count as no companion; numbers out of range SHALL be clamped. A node outside the session SHALL NOT count for that session's HUD. The starting state of an NPC SHALL come from its companion block (health at its cap, hunger at its `start_hunger`, its initial statuses, a full flask if it has one), and an NPC without a companion block has none.

#### Scenario: The dictionary form
- **GIVEN** a node in the group that answers `{npc_id: dayana, health: 20, max_health: 80, thirst: 90}`
- **WHEN** it is read
- **THEN** it is a companion at 25 % health, 90 thirst and full hunger, alive, with meters and no statuses

#### Scenario: A bad answer
- **GIVEN** a node in the group that answers a dictionary with no `npc_id`
- **WHEN** it is read
- **THEN** it is not a companion

#### Scenario: The hunger key
- **GIVEN** a node in the group that answers `{npc_id: papo, hunger: 140}`
- **WHEN** it is read
- **THEN** its hunger reads 100

### Requirement: What a companion needs
Each peer SHALL work out a companion's need from its state and the NPC's companion data, taking the first that holds:
- gone (not alive);
- must be carried (an active status with `carried_on_crossings`);
- a cure (an active status with cure items, named by the items' own names);
- water (it has meters and its thirst is at or under the tuning's line);
- food (it has meters and its hunger is at or under the tuning's hunger line);
- hurt (it has meters and its health is at or under the tuning's percentage of its cap);
- a dry flask (it carries a flask and the flask is empty);
- else nothing.

The lines and the thresholds SHALL be data in `companion_badge_tuning.tres`, in Spanish and English.

#### Scenario: Thirst before wounds
- **GIVEN** a companion both thirsty and hurt, with no status
- **WHEN** the need is worked out
- **THEN** it is water

#### Scenario: Hunger between thirst and wounds
- **GIVEN** a companion hungry and hurt, with full thirst and no status
- **WHEN** the need is worked out
- **THEN** it is food, and the line reads "Tiene hambre"

#### Scenario: A status an item cures
- **GIVEN** a companion with an active status cured by aloe
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe by its item name

#### Scenario: No meters
- **GIVEN** a companion whose data says it has no meters
- **WHEN** its thirst, hunger and health read 0
- **THEN** it needs nothing

## ADDED Requirements

### Requirement: A companion's hunger
The host SHALL drain the hunger of a companion with meters, while it stands on an island with the party, at the players' base hunger rate times its block's share of a ration (`consumption_mult`: Marisol ×1.25, Tomás ×0.75, the others ×1); aboard a crossing it waits, as its thirst does. It starts at its block's `start_hunger` (100). Solo: the same with one offline player.

#### Scenario: Half an hour with no food
- **GIVEN** one offline player and Papo at full hunger on an island
- **WHEN** 2,000 s pass and nobody feeds him
- **THEN** his hunger is 0 and he starts to lose health

#### Scenario: Marisol eats for two
- **GIVEN** Marisol and Papo at full hunger
- **WHEN** 400 s pass on the island
- **THEN** Marisol's hunger is 75 and Papo's 80

### Requirement: Starving costs health
At 0 hunger a companion SHALL lose its block's `starved_health_per_s` (0.1) each second and heal nothing; with hunger and thirst above 0 it heals as before, and at 0 health it dies as before. Solo: the same.

#### Scenario: Starving heals nothing
- **GIVEN** a companion at 0 hunger and full thirst, at 50 health
- **WHEN** 10 s pass
- **THEN** its health is 49

### Requirement: Feeding a companion
A player holding food at a living companion's talk point SHALL get the prompt "Darle de comer a <name>" ("Feed <name>"), unless a cure or its pill is in hand; what its flask takes (a coconut) is drink, never food. The hold SHALL, on the host, take one unit from the held slot and raise the companion's hunger by the hunger it gives a player, capped at 100; the companion says a `fed` line and nothing else of the food applies to it. Solo: a lone player feeds from their own bag.

#### Scenario: A cooked fish for Papo
- **GIVEN** one offline player holding a cooked fish beside Papo at hunger 20
- **WHEN** they hold interact on him
- **THEN** the fish is gone, his hunger is 55 and he says a fed line

#### Scenario: The prompt
- **GIVEN** a player holding a cooked fish beside El Chino
- **WHEN** the prompt shows
- **THEN** it reads "Darle de comer a El Chino"

#### Scenario: A coconut is drink
- **GIVEN** Papo at hunger 20 with a full flask
- **WHEN** one offline player holds a coconut out to him
- **THEN** the coconut stays in the bag, his hunger stays 20 and he says his flask is full

### Requirement: What a companion will not eat
A companion SHALL take nothing and say a line when it is fed: at or over its block's `fed_full_at` (90) hunger, a `food_full` line; food that is spoiled (podrido), an unknown plant the party has not named, or food whose use can poison or hurt (an `APPLY_STATUS` effect, or a `METER_ADD` that lowers health: raw fish, raw crab), a `food_refused` line. Solo: the same.

#### Scenario: Full
- **GIVEN** Dayana at hunger 95
- **WHEN** one offline player holds a cooked fish out to her
- **THEN** the fish stays in the bag and she says she is full

#### Scenario: Raw fish
- **GIVEN** Papo at hunger 10
- **WHEN** a player holds a raw fish out to him
- **THEN** the fish stays in the bag and he turns it down

#### Scenario: An unknown plant
- **GIVEN** a hungry companion and a player holding a noni the party has not named
- **WHEN** they hold it out
- **THEN** it stays in the bag and the companion turns it down

### Requirement: A hungry companion says so
At hunger at or under the badge tuning's `hunger_need_at` (30), a companion's need SHALL be food ("Tiene hambre"), and the host SHALL have it call out one of its `hungry` lines over its head, on every peer, once each time its hunger falls through that line; a talk while it is hungry plays its `hungry` lines. Each of the eight companions SHALL have its own `hungry` (2 lines), `fed` (2), `food_full` (1) and `food_refused` (1) lines in Spanish and English. Solo: the same.

#### Scenario: The call
- **GIVEN** one offline player and Tomás at hunger 30.5
- **WHEN** his hunger falls under 30
- **THEN** he calls out a hungry line over his head once, and his badge reads "Tiene hambre"

#### Scenario: Every companion has its lines
- **GIVEN** the eight companions' talk files
- **WHEN** their states are read
- **THEN** each has hungry, fed, food_full and food_refused lines in both languages
