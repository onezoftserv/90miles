## MODIFIED Requirements

### Requirement: Hurricane boss
On the storm key (`storm_family`) the hurricane SHALL be the island's boss, a scripted storm run by the host on the one sky, the same for 1 to 4 players. When the party lands, the host warns the hurricane (`huracan`): it comes in after its warning (150 s), blows for its duration (240 s) and is followed by the trade wind (180 s), then calm. Every peer reads the warning and the storm from the synced weather (the weather sync carries the warning and the time left), so a client and a joiner, even one who joins mid-storm, see the same storm. The hurricane is never rolled and never comes on another island. While it is warned or blowing no other weather starts.

While it blows:
- **The dark.** The island is as dark as night under the storm's tint, whatever the clock says; the fire's pool and a player's own sight still light it.
- **The wind** pushes every exposed player downwind (player-movement "The hurricane's wind").
- **The harm.** Every exposed player loses health (survival-meters "The hurricane's harm").
- **The surge.** The sea climbs the island's land by rings, a ring being the land cells at the same Chebyshev distance from the island's built water: ring 1 at 40 s, ring 2 at 80 s and ring 3 at 120 s into the storm ("water rises 3 tiles over 2 minutes"), and goes back down, ring 3 at 180 s, ring 2 at 210 s and ring 1 at 240 s, when the storm ends. A flooded cell is shallows on every peer for movement and drawing while it is under; a player on it wades or swims, a pit on it shelters no one, a lit fire on it goes out and a pick-up lying on it is swept away (gone, on every peer) unless it floats (a tied bundle, a cooler), which stays where it lies. When the water goes down the cell is the ground it was (the tide band follows the tide again).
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
- **THEN** the rope is gone and the bundle is there

## ADDED Requirements

### Requirement: What the storm leaves is uncovered
What the hurricane leaves on ground its surge covers SHALL be laid as the water leaves that ground, ring by ring, and drawn on each screen, and offered to that screen's own player, once the water's edge has passed it. What it leaves farther in SHALL be laid from the surge's first fall on, each find as soon as no player has its place in view, and at the latest as the storm passes, when one that is still in view is seen dropped there by the last gust. Nothing is laid twice for one storm, also where a player has taken it before the storm is over. What the island lays while the surge stands over its place (a run gone on with, a friend who joins) SHALL be drawn and offered in the same way, once the water's edge has passed it, and never on the standing sea. What a player sets down, lays from their hands or lets fall where the water's edge still is SHALL be seen at once, and so SHALL every pick-up of an island they land on next. The same with exactly 1 player, offline.

#### Scenario: Solo on the beach as the sea goes down
- **GIVEN** one offline player in sight of a beach whose driftwood they had taken
- **WHEN** the surge's last ring runs back into the sea
- **THEN** the driftwood that comes back there is first seen as the water's edge passes it, and no prompt names it before

#### Scenario: Solo in the house
- **GIVEN** one offline player under the family's roof, who had taken the dry grass beyond their view
- **WHEN** the surge has begun to fall
- **THEN** the grass is there again before the storm is over, and nobody saw it come

#### Scenario: Taken before the storm is over
- **GIVEN** one offline player who takes a piece of driftwood that the falling sea has just uncovered
- **WHEN** the storm passes
- **THEN** no second one is laid there

#### Scenario: Solo goes on in mid-storm
- **GIVEN** one offline player who put the run away with the surge at its third ring
- **WHEN** they go on with it
- **THEN** nothing is seen lying on the flooded beach, and what lies there is seen ring by ring as the sea leaves it

#### Scenario: A friend joins in mid-storm
- **GIVEN** a host on the storm key with the surge at its third ring
- **WHEN** a friend joins and their share of the island is laid
- **THEN** neither screen shows any of it lying on the sea

#### Scenario: Solo lays a torch on wet sand
- **GIVEN** one offline player on sand that the surge has just left, with the water's edge still drawn over it
- **WHEN** they lay a torch or a snare there
- **THEN** it is seen going down from their hands, and they can take it up again
