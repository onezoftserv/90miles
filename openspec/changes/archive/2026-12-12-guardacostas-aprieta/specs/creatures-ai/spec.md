# Spec Delta

## ADDED Requirements

### Requirement: Shore soldiers outpace a runner
A shore soldier chasing a player SHALL move at `soldier_chase_tiles_s` (6.5), faster than a run (6), straight at them while the line between them is ground it can stand on, and along a path otherwise. Running over open ground SHALL NOT break the chase. It captures after `capture_touch_s` (1 s) of unbroken touch within `capture_touch_tiles` (1). The numbers are in `patrol_boat.tres`. With exactly 1 player the same holds.

#### Scenario: Solo, running in the open
- **GIVEN** a run with exactly 1 player, offline, by day, and a soldier that has spotted them from 3 tiles behind on open sand
- **WHEN** the player runs straight away for 5 s
- **THEN** their lead is about 2 tiles after 2 s, the soldier never leaves its chase, and the player is a captive at about 5 s

#### Scenario: The touch
- **GIVEN** a soldier chasing a player half a tile away
- **WHEN** they stay within 1 tile for 1 s
- **THEN** the player is captured, and a touch broken after 0.5 s starts again from 0

### Requirement: Shore soldier sight lengths
A shore soldier's cone SHALL be `soldier_day_sight_tiles` (8) long and 120° wide by day, and `soldier_night_sight_tiles` (6) long and 60° wide in the phases its boat's searchlight is on. A chase by sight holds while the player is not hidden and within that length of the soldier, whatever its facing. These lengths replace the 6 and 5 tiles of guardacostas-capture. One player is seen by the same rule.

#### Scenario: By day
- **GIVEN** a soldier facing a player who stands in the open by day
- **WHEN** the player is 8 tiles ahead, and another time 8.1 tiles
- **THEN** the first is seen and the second is not

#### Scenario: At night
- **GIVEN** a soldier facing a player in the open at night
- **WHEN** the player stands 7 tiles ahead for 3 s, then 6 tiles ahead for 2 s
- **THEN** their spot meter stays at 0 at 7 tiles, and at 6 tiles they are spotted and chased

### Requirement: Breaking a shore soldier's sight
A chase by sight SHALL break only when the player is hidden, the weather disables sight, or they are past the soldier's sight length. The soldier then searches where it last saw them and finds any hidden player within `point_search_tiles` (3) of that place; a found player's hiding does not hide them from it while they stay within that distance. A player farther away when the search ends SHALL NOT be found. With exactly 1 player the same holds.

#### Scenario: Solo, hides and moves on
- **GIVEN** a run with exactly 1 player, offline, chased by a soldier 3 tiles behind
- **WHEN** the player crouches in scrub, then runs on to other scrub more than 3 tiles from there and crouches again before the soldier has searched the first place
- **THEN** the chase breaks at the first crouch, the soldier searches that place for 3 s, finds nobody, and the player is not captured

#### Scenario: Hides and stays
- **GIVEN** a lone player who hid from a chasing soldier and is still hidden 2.5 tiles from where it lost them
- **WHEN** the soldier finishes its search of that place
- **THEN** it finds them and chases them, and their hiding there does not break that chase
