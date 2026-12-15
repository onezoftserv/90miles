## ADDED Requirements

### Requirement: The king tide
On about one run in four, decided by the run seed, the sandbar SHALL be under a king tide for the party's stay: each day from midday to dusk (half of the day) every sand cell more than one tile from a palm, the hut, the bench, the raft's site, the chest, a drinking spot or a tide pool SHALL be shallow water on every peer, and the low tide SHALL not uncover the shore in that time. As it comes in, what lies on the flooded sand (pick-ups, a pit's stash) SHALL wash away. Each player SHALL hear it coming once before each king tide. Any other island and any other run SHALL be unchanged.

#### Scenario: A lone player keeps their things by the palms
- **GIVEN** one offline player on a king-tide run on the sandbar, with a rope left on open sand and another by a palm
- **WHEN** the king tide comes in at midday
- **THEN** the open sand is water, the rope on it is gone and the rope by the palm is still there

#### Scenario: The sand comes back
- **GIVEN** the same island under the king tide
- **WHEN** dusk comes
- **THEN** the ground is as it was built
