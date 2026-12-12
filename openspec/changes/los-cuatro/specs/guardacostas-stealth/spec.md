## MODIFIED Requirements

### Requirement: The sweep
At `vigil_sweep_level` each of the island's own boats SHALL, once, the first time it is on its lap and no squad is ashore on the island, land its squad with no alert (cause `sweep`, no last known position). The island's own boats are the ones its roll gave (one on the sandbar, one or two on a coast-chain island). The extra boats a bigger party brings (Patrol count: one more per 2 players) SHALL patrol, watch and raise alerts as the others do but SHALL NOT sweep, so a party meets the same sweeps on an island as one player would. A sweep's squad first searches up to `vigil_sweep_points` hiding places (scrub, mangrove), nearest its landing first and spaced twice `point_search_tiles` apart, then walks. With exactly 1 player there are no extra boats, so every boat sweeps once, as before.

#### Scenario: Solo, the sweep comes
- **GIVEN** a run with exactly 1 player, offline, a boat out of sight and a stay past the second threshold
- **WHEN** the boat comes onto its lap
- **THEN** it docks once with cause `sweep`, its squad of 3 steps ashore and its plan holds at most 6 hiding places to comb, all scrub or mangrove

#### Scenario: Solo on a coast cay with two boats
- **GIVEN** a run with exactly 1 player, offline, on a coast cay whose roll gave two boats
- **WHEN** the island is set up
- **THEN** both boats are the island's own and each will sweep once

#### Scenario: Four players on the sandbar
- **GIVEN** four living, connected players on the sandbar, which therefore has three boats, and a stay past the second threshold
- **WHEN** the vigilance has reached the sweep level and every boat has come round its lap
- **THEN** only the first boat, the sandbar's own, has swept; the two extra boats patrolled the whole time and never landed a squad with cause `sweep`
