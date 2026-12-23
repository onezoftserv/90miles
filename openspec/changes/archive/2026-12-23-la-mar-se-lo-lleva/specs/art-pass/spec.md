## MODIFIED Requirements

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds go along beside the vessel, each in its own way ("The gulls fly each their own way"). A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), a crossing's warned shark fins that were not shooed (the reef shark's radius), a waterspout on the crossing's sea (4 tiles) and a squall's blow, which comes from windward and reaches every one. An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and fades, a burrower runs and digs in. It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. The sea over an animal's spot on an island (the king tide, a storm's surge) SHALL be such a threat to that animal alone, on each peer by its own ground. A player coming close SHALL only make it sidestep, never scatter. One offline player sees the wildlife between them and a threat go off before the threat arrives.

#### Scenario: Solo, the raid comes
- **GIVEN** one offline player on an island with a small sand crab between them and a raid crab that marches at 3 tiles/s and scares 7 tiles
- **WHEN** the raid crab walks toward them
- **THEN** the sand crab runs away from the raid crab and digs in at least 1.5 s before the raid crab reaches its spot

#### Scenario: Only what is inside the radius
- **GIVEN** one offline player's island and a raid crab put down among the wildlife
- **WHEN** a second passes
- **THEN** exactly the animals that are out and within 7 tiles of it have scattered, each away from it; a land crab thief, whose file scares nothing, scatters none

#### Scenario: Solo crossing
- **GIVEN** one offline rider on a raft with a shark pass at 20 s
- **WHEN** the fin is warned
- **THEN** gulls flying beside the raft peel off away from the fin before the pass strikes; no meter and no integrity changed

#### Scenario: A player is not a threat
- **GIVEN** a shore gull and a player who walks up to it
- **WHEN** 2 s pass
- **THEN** the gull stepped aside, did not scatter, and returns to its spot when the player leaves

#### Scenario: A lone rider's gulls and the storm
- **GIVEN** one offline rider on a raft with its gulls, a waterspout coming down a lane beside them and a squall later
- **WHEN** the spout comes within 4 tiles of a gull, and when the squall blows
- **THEN** that gull goes off away from the spout and the others stay, and the blow sweeps all of them off to leeward

#### Scenario: The sea comes over a gull's sand
- **GIVEN** one offline player on the sandbar on a king-tide run, gulls and small crabs on the open sand
- **WHEN** the king tide comes in
- **THEN** within a few seconds none is seen on the water, and after dusk they come back to the dry sand

### Requirement: Trees and plants on the ground
Grounds SHALL carry trees, shrubs and low plants of their own kind (red mangroves on prop roots in the mangrove, almácigo and mahogany in the hammock, sea grape, guano palm, hibiscus and buttonwood in the scrub, boulders and tufts on the rock), placed by the layout's hash on the island as it was built. They are drawing only: they block nothing, hide nobody, give nothing and burn nothing. None SHALL stand on a cell the island was drawn with, and no piece higher than its cell SHALL stand where it would cover one, up to three rows behind it. The tide SHALL not move them; a piece no higher than its cell, except in the mangrove, SHALL not be drawn while its cell is under water and SHALL be again once it is dry. A trail cut through a cell SHALL clear it.

#### Scenario: The mangrove has mangroves
- **GIVEN** the mangrove, the lighthouse key, the storm key and the reef built for one offline player
- **WHEN** their ground is worked out twice
- **THEN** both times give the same pieces, between 2 and 10 tall ones for every hundred green cells, each on its own ground, none on or in front of a structure, a creature's place, a plant or an item of the layout

#### Scenario: The tide comes in
- **GIVEN** the same mangrove with some of its cells flooded
- **WHEN** the ground is drawn again, or for a player who joins then
- **THEN** the trees are the same

#### Scenario: The machete
- **GIVEN** a solo player who cuts a trail through a cell with a tree
- **WHEN** the cell is cut
- **THEN** that tree is gone and no other

#### Scenario: Grass under the king tide
- **GIVEN** one offline player on the sandbar on a king-tide run
- **WHEN** the king tide comes in, and then dusk comes
- **THEN** no low tuft is drawn on the water and the taller plants stand out of it, and at dusk every plant is where it was
