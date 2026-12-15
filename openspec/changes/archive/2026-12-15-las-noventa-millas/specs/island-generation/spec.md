## ADDED Requirements

### Requirement: The final bar painter
The `TIDAL_SANDBAR` layout rule SHALL be painted by `FinalBarPainter`: the reef's landmass steps (`ReefRingPainter.land_of`) with the chain's numbers make the land; every land cell is the chain's shore terrain (beach); water within the chain's shallows width of the land (rolled from `shallows_width_tiles` by the bands dice, Chebyshev) is shallows and the rest deep. It paints no interior, no rock, no plants and no lee. Integer maths only. An attempt whose spine is cut too short paints nothing and is rerolled, as for every painter.

#### Scenario: A bar of sand in shallow flats
- **GIVEN** `final_sandbar` and seeds 1 to 200
- **WHEN** each island is generated
- **THEN** every island generates within the attempts, its terrain holds only deep water, shallows and beach, every water cell within 6 tiles of the sand is shallows, and its land count is within the chain's `land_cells`

### Requirement: Final approach contents
The `final_sandbar` chain (family final, band final, the run's last slot) SHALL hold: the flotsam on the sand `resaca_del_banco` (always: six pieces of driftwood, nothing else, never refilled); the piling `el_pilote` (chance 0.5, an offshore POI carrying a sign); the raft as its only way off (the raft, the raft under sail and the raft on the Gulf Stream, all guaranteed); no palms, no drinking water, no shade and no creatures. Its land is submerged at high tide and its time limit is 360 s (weather-daynight "The last tide"). Its build site holds two inner tubes, six ropes and six pieces of driftwood, each up to what the party's raft needs, when the party lands with no raft ("A kit for a landing with no raft").

#### Scenario: What the bar holds
- **GIVEN** `final_sandbar` and seeds 1 to 40
- **WHEN** each island is generated
- **THEN** each has exactly six driftwood pick-ups on beach cells and no other pick-up, no palm, no shaded cell, no drinking spot, the raft, the sail and the Gulf Stream as its only routes, and about half carry the piling (between 10 and 30 of 40)

### Requirement: Offshore POIs
A POI with the `OFFSHORE` placement SHALL anchor on a shallows cell whose Chebyshev distance to the nearest land cell is the POI's `offshore_tiles` (6 by default), reachable by the generator's walk (which crosses shallows and never deep water).

#### Scenario: The piling stands six tiles off
- **GIVEN** a final bar that carries the piling
- **WHEN** its POIs are placed
- **THEN** the piling's anchor is a shallows cell exactly 6 tiles (Chebyshev) from the nearest sand

### Requirement: A POI's sign
A POI whose data has a sign (`sign_es`, with `sign_en` and `sign_look`) SHALL put an island sign on its anchor: the layout gives the anchor cell a glyph of its own, standing for the anchor's ground, and an `IslandSignData` with the POI's lines and look; the island's text writes it in a `sign` line and reads it back. An island with no such POI writes no sign line, so its text and hash are unchanged.

#### Scenario: The piling's board is read
- **GIVEN** a final bar with the piling
- **WHEN** the layout is built and written to text and read back
- **THEN** it has one sign on the piling's anchor with the board's lines and the look `pilote`, and the text round-trips with the same hash

#### Scenario: Other chains keep their hash
- **GIVEN** the reef, the lighthouse, the mangrove and the rocky key at their test seeds
- **WHEN** they are generated
- **THEN** none writes a sign line from a POI

### Requirement: A kit for a landing with no raft
A chain SHALL be able to name a kit (`ChainData.raftless_kit`) that its island's build site holds when the party lands there with no raft at all and no landing salvage (after a swim, a carrier's ride or a release). The host puts it in the site as deposits, never past what the site asks. Every chain's kit is empty but the final bar's.

#### Scenario: Solo swims to the bar and still builds a raft
- **GIVEN** a solo player, offline, landing on a final bar with no raft
- **WHEN** the player brings the bar's six pieces of driftwood to the site
- **THEN** the site is finished and a raft stands on it
