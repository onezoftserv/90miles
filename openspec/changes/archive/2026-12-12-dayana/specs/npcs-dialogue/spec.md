# Spec Delta

## ADDED Requirements

### Requirement: The companion lot
Which companions stand in a run SHALL be planned once from the run seed (sha256 of the seed and the NPC id, never the engine's random numbers), the same on every peer and after a restart. A companion takes part through its first ON_GENERATE spawn rule when that rule names no route. Each one SHALL roll its rule's chance and stand on one island of its rule's range. When none rolls, the one whose draw came nearest its chance SHALL stand anyway, and at most 3 SHALL stand. A companion whose rule names a route (Papo) is not in the lot. It works the same for one offline player.

#### Scenario: Every run meets someone
- **GIVEN** any run seed
- **WHEN** the lot is planned
- **THEN** between 1 and 3 companions stand, each on one island of its range

#### Scenario: The same seed, the same plan
- **GIVEN** two plans of the same run seed
- **WHEN** they are compared
- **THEN** they are equal

### Requirement: Dayana on a reef cay
Dayana SHALL stand on the reef cay of islands 3 to 5 that the lot picks for her (chance 0.6), a few tiles from the landing, at most once a run. The first talk SHALL play her greeting and joining lines and she SHALL join the party with her broken ankle. Her lines, spawn rule, status, skill and ending roles SHALL be data (`resources/npcs/dayana.tres`, `dialogue/dayana_*.tres`).

#### Scenario: A lone balsero meets her
- **GIVEN** one offline player on the reef cay the lot picked for her
- **WHEN** they talk to Dayana
- **THEN** they hear her greeting and her deal, and she limps after them

### Requirement: Companion statuses
A companion's active statuses SHALL be synced from the host to every peer. While a status slows it, it SHALL walk at its walk factor times the status's and never run. While a status has it carried on crossings, a swimmers' route SHALL NOT take it. While a status turns its skills off, its skills SHALL NOT work. A player holding one of a status's cure items SHALL get a prompt to cure it, and the hold SHALL take one of each of its cure items from that player and clear the status, or take nothing and say what is missing when one is not carried.

#### Scenario: Aloe alone
- **GIVEN** one offline player holding an aloe and no rag, beside Dayana with her ankle broken
- **WHEN** they hold interact on her
- **THEN** nothing is taken and she says she needs a rag too

#### Scenario: The splint
- **GIVEN** one offline player holding an aloe and carrying a rag, beside Dayana with her ankle broken
- **WHEN** they hold interact on her
- **THEN** both are taken, the ankle is cured on every peer and she walks and runs again

#### Scenario: No swim with a broken ankle
- **GIVEN** Dayana with her ankle broken beside a player who starts a swim
- **WHEN** the route starts
- **THEN** she stays, and with no other player on the island she is left behind

### Requirement: Dayana heals the resting party
A player resting (siesta or night sleep) within 6 tiles of a living Dayana SHALL gain health at her HEAL_PER_NIGHT (30) divided by the full night's length per second of rest, so a full night beside her gives 30. A player resting out of her reach SHALL gain nothing from her. Every peer SHALL read her reach from the synced body.

#### Scenario: A night beside her
- **GIVEN** one offline player asleep by a fire with Dayana a tile away
- **WHEN** ten seconds of the night pass
- **THEN** they have gained a fifteenth of 30 health per ten seconds of a 150-second night
