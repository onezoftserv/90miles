# Spec Delta

## ADDED Requirements

### Requirement: Papo joins by the wreck
Papo SHALL stand beside the launch on an island 3 or later that offers the `wreck_repair` route, at most once a run, on the same spot on every peer. The first talk SHALL play his greeting and joining lines to the player who talked, and he SHALL join the party: his standing figure goes on every peer and his body appears beside the spot on every peer, a joiner included. His lines, spawn rule, meters, skill, flask and ending roles SHALL be data (`resources/npcs/papo.tres`, `dialogue/papo_*.tres`). It works the same for one offline player.

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on island 3, a reef that offers the wreck
- **WHEN** they talk to Papo
- **THEN** they hear his greeting and his offer, and he walks after them

#### Scenario: No wreck, no Papo
- **GIVEN** a reef that does not offer the wreck
- **WHEN** it loads
- **THEN** Papo does not stand there

### Requirement: Companions follow, cross and land
The host SHALL walk a companion after the nearest living player on its island along the island's land grid. It wades the shallows, never enters deep water, stops within 2 tiles and has no collision. When a route starts, a companion within the route's boarding radius SHALL board if the vessel has room after the players: its seats count on a FIXED route, and a swimmers' route takes it only if it can swim. It SHALL land on the next island beside the first living rider of its route, and SHALL be lost if none lives. A route that takes the last living players off its island without it SHALL leave it behind. A client SHALL see its position and state as the host has them and never move it.

#### Scenario: Solo crossing with him
- **GIVEN** one offline player and Papo beside the repaired launch
- **WHEN** the player sails it and lands
- **THEN** Papo boarded with them and stands beside them on the next island

#### Scenario: Vieja has two seats
- **GIVEN** two players and Papo beside the turtle (capacity 2)
- **WHEN** the turtle carries them
- **THEN** Papo stays on the island

### Requirement: Papo's flask
Papo's thirst SHALL drain at the players' base rate ×1.5. At or under thirst 60 he takes a swig from his flask, at 0 thirst he loses health, and at 0 health he dies and lies where he fell. A player holding something his flask takes (rain, still or well water, a coconut, suero, rum) SHALL get a prompt to fill it, and the hold pours one unit in. While the flask holds a drink he keeps players near him company. While it is dry he sinks the Ánimo of every player within 6 tiles by 0.1 a second.

#### Scenario: A dry flask
- **GIVEN** one offline player beside Papo, whose flask is empty
- **WHEN** Ánimo is worked out
- **THEN** it sinks, and his badge says "El pomo vacío"

#### Scenario: A cup of rain
- **GIVEN** one offline player holding a cup of rain beside Papo with a dry flask
- **WHEN** they hold interact on him
- **THEN** the cup is gone and his flask is half full

### Requirement: Papo's skill
A raft built, fitted or mended by a player within 4 tiles of a living Papo SHALL take half its time, on the host and in every peer's progress ring. The wreck's bailing hold SHALL also take half its time while he stands within 4 tiles of the launch.

#### Scenario: A mend beside him
- **GIVEN** one offline player and Papo a tile away
- **WHEN** they mend the raft
- **THEN** it takes half the time it takes without him

## MODIFIED Requirements

### Requirement: The companion state contract
An NPC travelling with the party SHALL be a node in the group `party_companions`, inside the run's session, that answers `companion_state()` with a `CompanionState` or its dictionary form: `npc_id`, `health`, `max_health`, `thirst` (0 to 100), `has_meters`, `alive`, `statuses` (the ids of its active `CompanionStatusData`) and `flask` (0 to 1, or none for a companion with no flask; an answer without it has none). The host owns these values and a client holds what it was sent. An answer of the wrong shape (no id, a wrong type, a number that is not finite) SHALL count as no companion; numbers out of range SHALL be clamped. A node outside the session SHALL NOT count for that session's HUD. The starting state of an NPC SHALL come from its companion block (health at its cap, its initial statuses, a full flask if it has one), and an NPC without a companion block has none.

#### Scenario: The dictionary form
- **GIVEN** a node in the group that answers `{npc_id: dayana, health: 20, max_health: 80, thirst: 90}`
- **WHEN** it is read
- **THEN** it is a companion at 25 % health and 90 thirst, alive, with meters and no statuses

#### Scenario: A bad answer
- **GIVEN** a node in the group that answers a dictionary with no `npc_id`
- **WHEN** it is read
- **THEN** it is not a companion

### Requirement: What a companion needs
Each peer SHALL work out a companion's need from its state and the NPC's companion data, taking the first that holds:
- gone (not alive);
- must be carried (an active status with `carried_on_crossings`);
- a cure (an active status with cure items, named by the items' own names);
- water (it has meters and its thirst is at or under the tuning's line);
- hurt (it has meters and its health is at or under the tuning's percentage of its cap);
- a dry flask (it carries a flask and the flask is empty);
- else nothing.

The lines and both thresholds SHALL be data in `companion_badge_tuning.tres`, in Spanish and English.

#### Scenario: Thirst before wounds
- **GIVEN** a companion both thirsty and hurt, with no status
- **WHEN** the need is worked out
- **THEN** it is water

#### Scenario: A status an item cures
- **GIVEN** a companion with an active status cured by aloe
- **WHEN** the need is worked out
- **THEN** it is the cure, and the line names the aloe by its item name

#### Scenario: No meters
- **GIVEN** a companion whose data says it has no meters
- **WHEN** its thirst and health read 0
- **THEN** it needs nothing
