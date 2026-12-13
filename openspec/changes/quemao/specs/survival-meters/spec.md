# Spec Delta

## ADDED Requirements

### Requirement: Sunburn from the sun
The host SHALL burn a player (the `SUNBURN` status, "Quemao") in any tick where their Calor stands at the sunstroke mark while they are in direct sun: the day phase, not shaded and not in the water, on land or on a deck at sea. The burn lasts the tuning's `sunburn_s` (720 s, one day of the clock) and then ends by itself; while the player stays at the mark in direct sun its time is held at full. Shade, water and the night never burn. Sábila ends the burn at once. Companions have no Calor and never burn. The rules are the same with exactly 1 player.

#### Scenario: Solo, a noon burns
- **GIVEN** one offline player at Calor 0 in direct sun at 10:00 on the sandbar
- **WHEN** 140 s pass
- **THEN** sunstroke has started and the player is burnt with a day of burn left

#### Scenario: Shade never burns
- **GIVEN** one player at Calor 100 in shade by day
- **WHEN** 10 s pass
- **THEN** they are not burnt

#### Scenario: The burn wears off
- **GIVEN** one player burnt by the sun
- **WHEN** a day of the clock passes out of the sun
- **THEN** the burn has ended by itself

#### Scenario: Sábila
- **GIVEN** one burnt player holding sábila at full health
- **WHEN** they use it
- **THEN** the burn ends and one sábila is spent

### Requirement: Burnt heat
While a player is burnt, a rise in Calor SHALL be the tuning's `sunburn_heat_rise_factor` (1.5) times what it would have been. A fall in Calor is unchanged, and the burn takes no health. With the `SOAKED` status both factors apply.

#### Scenario: Faster rise
- **GIVEN** one burnt player in direct midday sun
- **WHEN** 1 s passes
- **THEN** Calor rises by the plain rise times 1.5

#### Scenario: Same fall
- **GIVEN** one burnt player in shade by day at Calor 50
- **WHEN** 1 s passes
- **THEN** Calor falls by the ordinary rate and health is unchanged

#### Scenario: The next noon comes sooner
- **GIVEN** one player burnt the day before, at Calor 0 in direct sun at 10:00
- **WHEN** 90 s pass
- **THEN** sunstroke has started, where an unburnt player needs 134 s

### Requirement: A status started again keeps the longer time
When a timed status is started again while it is on, it SHALL keep the longer of the time it has left and the new time. A status's drain of health SHALL last only the seconds its own source gave it, even while the status goes on longer.

#### Scenario: A guao touch on a sun burn
- **GIVEN** one player burnt by the sun with 700 s left
- **WHEN** they touch a guao (a 20 s burn draining 10 health)
- **THEN** the burn still has about 700 s left, and after 30 s they have lost 10 health and lose no more

#### Scenario: The sun on a guao burn
- **GIVEN** one player with the guao's 20 s burn
- **WHEN** the sun burns them as well
- **THEN** the burn has a day left and its drain stops after the guao's 20 s

### Requirement: A burn's time on every peer
The host SHALL write the burn's time left to the player's synced `burn_left_s` whenever the status starts, ends or counts down, and every peer's "Quemao" row SHALL fill its bar to that time over the tuning's `sunburn_s`. A client never sets it.

#### Scenario: The bar empties
- **GIVEN** one offline player burnt by the sun 360 s ago, out of the sun since
- **WHEN** the HUD is drawn
- **THEN** the "Quemao" row shows with its bar half full

#### Scenario: A client sees it
- **GIVEN** a host and a client, the client's player burnt by the sun on the host
- **WHEN** the state reaches the client
- **THEN** the client's "Quemao" row shows with the host's time

### Requirement: A burn is said
When a player's burn starts, every peer SHALL put one of the `burnt` lines of the meter voices over that player in the quick-chat bubble, once per burn, unless the player cannot speak now. A burn already on says nothing more. Feedback only. Alone, the one player says it.

#### Scenario: Solo, said once
- **GIVEN** one offline player
- **WHEN** the sun burns them and they stay burnt for a minute
- **THEN** one `burnt` line was shown over them, once
