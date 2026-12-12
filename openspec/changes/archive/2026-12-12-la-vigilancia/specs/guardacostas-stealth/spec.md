# Spec Delta

## ADDED Requirements

### Requirement: Vigilance rises with the stay
Each island SHALL have a vigilance level that rises with the party's stay there while a raft is on its beach (`CreatureWorld.stay_s`, every island, the first included): level 1 at the patrol data's first `vigil_after_s`, level 2 at the second. No level rises inside the landing grace. The host decides it; each patrol boat carries it as its synced `vigilance`. With exactly 1 player the same holds.

#### Scenario: Solo, a long stay
- **GIVEN** a run with exactly 1 player, offline, on an island with one patrol boat and a raft on the beach
- **WHEN** the stay reaches the first threshold, then the second
- **THEN** the boat's vigilance is 1, then 2, and it was 0 before the first

#### Scenario: Building is not waiting
- **GIVEN** a solo player on the first island with no raft built
- **WHEN** time passes
- **THEN** the stay does not grow; once a raft is on the beach it grows with time

#### Scenario: Just landed
- **GIVEN** an island reached by a crossing, with a stay past both thresholds
- **WHEN** less than `landing_squad_grace_s` has passed since the landing
- **THEN** the vigilance is 0

### Requirement: What each vigilance level changes
At each level the boat SHALL use its patrol data's per-level numbers: a shorter away stretch (`vigil_away_cut_s`, never under 10 s away), a longer searchlight reach (`vigil_range_add_tiles`), a longer squad search (`vigil_search_add_s`) and a faster spot fill (`vigil_spot_fill_mult`). A boat away past the shorter period starts its horizon warning at once.

#### Scenario: The launch is seen from farther
- **GIVEN** a solo player at night and a boat in its lap whose beam points at a launch 11.5 tiles away
- **WHEN** the vigilance goes from 0 to 1
- **THEN** the launch is not seen at 0 (reach 10 tiles) and is seen at 1 (reach 12 tiles)

#### Scenario: Never unannounced
- **GIVEN** a boat 170 s into its 180 s period, out of sight
- **WHEN** the vigilance rises to 2 (a 130 s period)
- **THEN** the boat is on the horizon with its warning starting, not in its lap

### Requirement: The sweep
At `vigil_sweep_level` each boat SHALL, once, the first time it is on its lap and no squad is ashore on the island, land its squad with no alert (cause `sweep`, no last known position). That squad first searches up to `vigil_sweep_points` hiding places (scrub, mangrove), nearest its landing first and spaced twice `point_search_tiles` apart, then walks. With exactly 1 player the same holds.

#### Scenario: Solo, the sweep comes
- **GIVEN** a run with exactly 1 player, offline, a boat out of sight and a stay past the second threshold
- **WHEN** the boat comes onto its lap
- **THEN** it docks once with cause `sweep`, its squad of 3 steps ashore and its plan holds at most 6 hiding places to comb, all scrub or mangrove

### Requirement: Telling the player the watch has tightened
The first time a boat is in sight at a higher level, its loudhailer SHALL call that level's line from `vigil_lines_es` or `vigil_lines_en` (formal Spanish, an official notice). The horizon chip SHALL show one lit pip per level under it, as the landing warning's pips. Both read only synced state and never change the simulation.

#### Scenario: The line and the pips
- **GIVEN** a solo player and a boat out of sight when the vigilance reaches 1
- **WHEN** the boat comes into sight, and later is on the horizon at level 2
- **THEN** the level 1 line is shown once when it comes into sight, and the horizon chip shows two lit pips

### Requirement: Vigilance on every peer
A client SHALL derive a boat's period and searchlight reach from its synced `vigilance` and its PatrolData, so its launch warning, its drawn cone and its loop clock agree with the host's. A client never decides the level.

#### Scenario: Host and client
- **GIVEN** a host and one client on the sandbar, the host's party past the second threshold
- **WHEN** the host's boat reaches vigilance 2
- **THEN** the client's copy shows vigilance 2, the same period as the host's and a 14-tile reach
