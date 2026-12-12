# Spec Delta

## ADDED Requirements

### Requirement: El Chino on the coast cay
El Chino SHALL stand on island 2, the coast cay, when the companion lot picks him (chance 0.6), on the nearest scrub cell a player can walk to from the landing, at most once a run. A spawn rule MAY name terrains to stand on, and then the NPC SHALL stand only on a cell of those terrains. The first talk SHALL play his greeting and joining lines and he SHALL join the party. His lines, spawn rule, skill, fear and ending roles SHALL be data (`resources/npcs/el_chino.tres`, `dialogue/el_chino_*.tres`).

#### Scenario: A lone balsero meets him
- **GIVEN** one offline player on the coast cay in a run whose lot picked him
- **WHEN** they talk to the man crouched in the scrub
- **THEN** they hear his greeting and his warning about fire, and he walks after them

### Requirement: El Chino fears a fire at night
A companion that fears fire SHALL be afraid, decided by the host each step, while it is night and a lit fire burns within its fear range (El Chino: 6 tiles). The companion state contract SHALL carry `afraid` (a bool; an answer without it is not afraid; any other type is no companion), synced to every peer. While afraid it SHALL carry its fear aura (El Chino: −0.1 Ánimo a second within 6 tiles, no company) in place of its own, its badge SHALL say the fire must go out, and a talk SHALL play its fear lines. By day, or with no lit fire in range, it SHALL NOT be afraid.

#### Scenario: A fire by night
- **GIVEN** one offline player at night with El Chino a tile away
- **WHEN** a fire burns two tiles off
- **THEN** he is afraid, the player's Ánimo sinks near him and his badge says "Apaguen esa candela"

#### Scenario: A fire by day
- **GIVEN** one offline player by day with El Chino beside a lit fire
- **WHEN** the host steps
- **THEN** he is not afraid

#### Scenario: The client sees the host's fear
- **GIVEN** a host and a client, and a fire lit on the host near El Chino at night
- **WHEN** the host steps
- **THEN** the client's badge shows his fear without the client deciding it
