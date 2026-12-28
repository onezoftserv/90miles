## MODIFIED Requirements

### Requirement: Hurricane boss
On the storm key (`storm_family`) the hurricane SHALL be the island's boss, a scripted storm run by the host on the one sky, the same for 1 to 4 players. When the party lands, the host warns the hurricane (`huracan`): it comes in after its warning (150 s), blows for its duration (240 s) and is followed by the trade wind (180 s), then calm. Every peer reads the warning and the storm from the synced weather (the weather sync carries the warning and the time left), so a client and a joiner, even one who joins mid-storm, see the same storm. The hurricane is never rolled and never comes on another island. While it is warned or blowing no other weather starts.

While it blows:
- **The dark.** The island is as dark as night under the storm's tint, whatever the clock says; the fire's pool and a player's own sight still light it.
- **The wind** pushes every exposed player downwind (player-movement "The hurricane's wind").
- **The harm.** Every exposed player loses health (survival-meters "The hurricane's harm").
- **The surge.** The sea climbs the island's land by rings, a ring being the land cells at the same Chebyshev distance from the island's built water: ring 1 at 40 s, ring 2 at 80 s and ring 3 at 120 s into the storm ("water rises 3 tiles over 2 minutes"), and goes back down, ring 3 at 180 s, ring 2 at 210 s and ring 1 at 240 s, when the storm ends. A flooded cell is shallows on every peer for movement and drawing while it is under; a player on it wades or swims, a pit on it shelters no one, a lit fire on it goes out and a pick-up that lay on it as it flooded is swept away (gone, on every peer) four seconds later, or as the water goes down if that is sooner, unless it floats (a tied bundle, a cooler), which stays where it lies. Until the edge of the sea has got to it and it has gone under (art-pass "The sea takes what it reaches") it can be picked up. When the water goes down the cell is the ground it was (the tide band follows the tide again).
- **What breaks.** When it comes in, every lit fire goes out (roofed or not), the host tears away every solar still and rain catcher (gone, on every peer, what they held with them), and smashes a raft that is not tied down (escape-routes "Tying the raft down"); a tied raft loses the hurricane's damage to a tied raft. Things lying on the ground stay unless the surge reaches them.
- **Shelter.** A player standing on a roofed cell (the family's house) or in a pit that is not under water is sheltered: no wind, no harm.

By the time it passes (the trade wind comes in), the host has laid again every pick-up of the island that refills after a squall, as a squall's end does, and every pick-up that refills after the hurricane (the wreck field's) at three times its laid count, each once and none before the surge's first fall ("What the storm leaves is uncovered"). The sea is closed to launches from the landing until the hurricane has passed (escape-routes "The sea closed by the hurricane"). A run that reaches the storm key again by a restart of the island gets its hurricane again. With exactly 1 player, offline, the lone player is warned, shelters, and waits it out the same way; nothing needs a teammate.

#### Scenario: Sheltered behind the dune
- **GIVEN** the hurricane night has started with players standing in pits dug in the dune
- **WHEN** 2 minutes pass
- **THEN** the water has risen 3 tiles and those players have taken no damage

#### Scenario: Solo waits the hurricane out in a pit
- **GIVEN** one offline player who has just landed on the storm key
- **WHEN** they dig a pit in the dune and stand in it from 140 s after the landing until the hurricane has passed
- **THEN** the hurricane came in 150 s after the landing and blew 240 s; their health never fell from the storm; the trade wind followed; and the wreck field lies laid at three times its count

#### Scenario: Out in the open
- **GIVEN** one offline player standing on open scrub when the hurricane comes in
- **WHEN** the storm blows
- **THEN** they are pushed downwind and lose health every second they stay exposed, and a player who stays out the whole storm from full health dies of *el ciclón*

#### Scenario: The surge climbs and falls
- **GIVEN** the hurricane blowing on the storm key
- **WHEN** 120 s have passed, and later when the storm ends
- **THEN** at 120 s every land cell within 3 tiles of the built water is shallows and a fire lit on one of them is out; at the end every one of them is its own ground again

#### Scenario: A joiner during the storm
- **GIVEN** a host and a client on the storm key, 100 s into the hurricane, and a second client joining
- **WHEN** the joiner's island loads
- **THEN** it reads the hurricane blowing with the host's time left, its ground floods the rings the host's has, and it is pushed and sheltered by the same rules

#### Scenario: Never on another island
- **GIVEN** a run on a reef, a lighthouse key or the final bar
- **WHEN** the party lands and stays there
- **THEN** no hurricane is warned or blows

#### Scenario: Solo, a bundle on the first ring
- **GIVEN** one offline player who left a rope and a tied bundle on the storm key's first ring
- **WHEN** the surge floods it
- **THEN** the rope is gone within four seconds and the bundle is there

#### Scenario: Solo, in time
- **GIVEN** one offline player beside a rope on the first ring as the surge floods it
- **WHEN** they pick the rope up before the edge of the sea has got to it
- **THEN** the rope is theirs and the sea takes nothing from them

### Requirement: The king tide
On about one run in four, decided by the run seed, the sandbar SHALL be under a king tide for the party's stay: each day from 15:00 to 03:00 (half of the day) every sand cell more than one tile from a palm, the hut, the bench, the raft's site, the chest, a drinking spot or a tide pool SHALL be shallow water on every peer, and the low tide SHALL not uncover the shore in that time. As it comes in, what lies on the flooded sand (pick-ups, a pit's stash) SHALL wash away, each pick-up as the edge of the water gets to it (art-pass "The sea takes what it reaches") and all of them for good four seconds after 15:00, except what floats (a tied bundle, a cooler), which stays where it lies. Each player ashore SHALL hear it coming once before each king tide, after any screen that is over the run, in words that are true at that hour: the first time on an island the full moon was last night, and from the second on the tide comes again (`marea_viva_again`), with no word of last night; whoever is dead or down reads only that it comes (ui-shell "The clocks of the shore on show"). Any other island and any other run SHALL be unchanged.

#### Scenario: A lone player keeps their things by the palms
- **GIVEN** one offline player on a king-tide run on the sandbar, with a rope left on open sand and another by a palm
- **WHEN** the king tide comes in at 15:00
- **THEN** the open sand is water, the rope on it has gone under as the edge got to it and is gone, and the rope by the palm is still there

#### Scenario: The sand comes back
- **GIVEN** the same island under the king tide
- **WHEN** 03:00 comes
- **THEN** the ground is as it was built

#### Scenario: Solo, the moon was last night
- **GIVEN** one offline player on that island, early in the afternoon
- **WHEN** the king tide is about to come in
- **THEN** they say that the moon was full last night and that what is loose on the sand goes up by the palms

#### Scenario: Solo, already at sea
- **GIVEN** the same player on a raft that left the sandbar before midday
- **WHEN** the king tide is about to come in there
- **THEN** they say nothing of it

#### Scenario: Solo, the second day of it
- **GIVEN** the same player, still on that island the next morning
- **WHEN** the king tide is about to come in again
- **THEN** they say that it comes again, that things go up by the palms, and nothing of last night's moon

### Requirement: Tide pools follow the tide
Each time the tide turns low and no king tide holds the water in, each tide pool not already holding its catch SHALL roll `pool_catch_chance` (0.2) and, on a hit, hold one raw crab to pick up. When the tide turns high, every catch left in a pool SHALL be taken back: it goes down in its pool (art-pass "The sea takes what it reaches") and is gone four seconds after the turn. A crab that a player set down in a pool is not a catch and stays.

#### Scenario: A lone player at low tide
- **GIVEN** one offline player on the sandbar, and every pool's roll a hit
- **WHEN** the tide turns low
- **THEN** each pool holds one raw crab, and when the tide turns high the ones not picked up go down in their pools, in steps, and are gone

#### Scenario: The king tide
- **GIVEN** a king-tide run's sandbar while the flood is in
- **WHEN** the clock's low tide comes
- **THEN** no pool holds a catch
