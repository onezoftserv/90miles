## MODIFIED Requirements

### Requirement: Final approach contents
The `final_sandbar` chain (family final, band final, the run's last slot) SHALL hold: the flotsam on the sand `resaca_del_banco` (always: six pieces of driftwood, nothing else at Experiencia level 0, never refilled; at a level the party's rope lies beside it, endings-progression "Experiencia levels"); the piling `el_pilote` (chance 0.5, an offshore POI carrying a sign); the raft as its only way off (the raft, the raft under sail and the raft on the Gulf Stream, all guaranteed); no palms, no drinking water, no shade and no creatures. Its land is submerged at high tide and its time limit is 360 s (weather-daynight "The last tide"). Its build site holds two inner tubes, six ropes and six pieces of driftwood, each up to what the party's raft needs, when the party lands with no raft ("A kit for a landing with no raft").

#### Scenario: What the bar holds
- **GIVEN** `final_sandbar` and seeds 1 to 40
- **WHEN** each island is generated
- **THEN** each has exactly six driftwood pick-ups on beach cells and no other pick-up, no palm, no shaded cell, no drinking spot, the raft, the sail and the Gulf Stream as its only routes, and about half carry the piling (between 10 and 30 of 40)
