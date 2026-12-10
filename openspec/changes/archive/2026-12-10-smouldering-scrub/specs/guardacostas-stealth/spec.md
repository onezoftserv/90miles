# Spec Delta

## ADDED Requirements

### Requirement: Smouldering scrub
At midday, under a weather at least as hot as `min_heat_mult` that does not put fires out, from island `first_island_index` on, the host SHALL roll every `check_every_s` seconds for a patch of scrub to start smoking: `chance_near_fire` when a fire has been lit on this island this stay, `chance_random` otherwise; at most `max_per_day` a day and never while one smokes. The patch starts in a cell of the tuning's terrain at least `player_min_tiles` from every living player, preferring cells within `near_fire_tiles` of where a fire burned and then cells within `player_max_tiles` of a player; with no such cell nothing starts. For `window_s` it smoulders and is nothing to a patrol. Any player who holds interact on it for `stamp_hold_s` puts it out. Not put out, it flares: for `smoke_s` it is smoke as a lit fire's is, read by the patrol's smoke trigger and the squad's search exactly as a fire, and then burns out. A weather that puts fires out ends it after that weather's `fire_extinguish_s`. The patch, its prompt and its two looks are shown on every peer; only the host starts, flares and ends it. A lone player stamps it out alone.

#### Scenario: Solo stamps it out in time
- **GIVEN** one offline player on island 3 and a patch that started 40 s ago
- **WHEN** they hold interact on it for 2 s
- **THEN** the patch is gone and no smoke was raised for a patrol

#### Scenario: Left alone it draws the patrol
- **GIVEN** a patch 5 tiles from the sea, by day, and a patrol boat in sight
- **WHEN** 45 s pass with nobody stamping it
- **THEN** it has flared, it is a smoke source, and the boat's smoke rule alerts on it once this lap

#### Scenario: Never two, one a day
- **GIVEN** a tuning whose odds are 1 and a patch smoking
- **WHEN** more rolls come due, and after it is stamped out, the rest of that midday
- **THEN** no second patch starts that day; the next day one does

#### Scenario: A squall puts it out
- **GIVEN** a flared patch
- **WHEN** a squall falls on it for 5 s
- **THEN** it is out and is no smoke source

#### Scenario: Not at night, in the wet or on the first island
- **GIVEN** odds of 1
- **WHEN** it is not midday, or a squall blows, or the party is on island 1
- **THEN** nothing starts
