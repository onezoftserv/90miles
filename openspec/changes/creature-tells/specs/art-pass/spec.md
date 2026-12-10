# Spec Delta

## ADDED Requirements

### Requirement: Drawn creature tells
Every creature SHALL have a `Tell` look in `art_view` that draws, on every peer, from the creature's synced `windup` and state and nothing else. While `windup` is above 0 a creature that walks on land shows two claws rising over it, going from yellow to red and blinking in the last part; a creature that does not shows a fin that rises and then dips. While the creature's state is `GIVE_UP` it shows three dots, one after the other across the data's `give_up_s`, its sprite is paled, and its `give_up_sound_id` plays once if the creature is within half a screen of this peer's player (always, with no session). The tell SHALL never write the creature. One offline player sees all of it.

#### Scenario: Claws before a bite
- **GIVEN** a raid crab whose `windup` is 0.5, then 0.9, then 0
- **WHEN** the tell is drawn
- **THEN** it shows claws at half height, then blinking, then nothing, and the creature's position and `windup` are unchanged

#### Scenario: Give-up dots and sound
- **GIVEN** a land crab in `GIVE_UP` with a 1 s tell and the sound `compass_rattle`
- **WHEN** 0.05 s, 0.45 s and 0.85 s of it are drawn
- **THEN** one, two and three dots show, and the sound was played once

### Requirement: Ambient wildlife scatters before a threat
Islands and crossings SHALL show ambient wildlife from `wildlife_tuning.tres`, drawing only: on an island each kind stands on free cells of its terrains (no pick-up, palm, spawn, bench, site, sign or decor cell; a set gap apart; clear of the landing spawn), on the same cells on every peer; on a crossing the flying kinds keep station beside the vessel. A kind is out only in its day phases. The wildlife SHALL never be a session entity, be synced, block a step, be interacted with or change any meter, inventory or creature.
Each peer SHALL read the threats from the host-synced state: every creature whose data has `scare_radius_tiles`, a patrol boat's dinghy while its squad is out (the boat's radius), and a crossing's warned shark fins that were not shooed (the reef shark's radius). An animal inside a threat's radius SHALL wait its own short reaction time and then get away along the line from the threat through itself: a flyer lifts and fades, a burrower runs and digs in. It stays gone while a threat reaches its spot and returns after the kind's `return_s` of calm. A player coming close SHALL only make it sidestep, never scatter. One offline player sees the wildlife between them and a threat go off before the threat arrives.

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
