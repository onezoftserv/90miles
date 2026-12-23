## ADDED Requirements

### Requirement: The hunt is heard
- While something watches this peer's own player (`spot_shown` above 0) and they are neither in cover nor captive, the loop `eye_fill` SHALL be held at a level that grows with the eye, and be silent otherwise.
- As this peer's own player goes into cover while a soldier is ashore or a patrol boat is in sight, `hidden` SHALL be heard, no oftener than every `hidden_gap_s`.
- `lost_them` SHALL be heard once `lost_after_s` have passed with no guard chasing anybody after one did, unless somebody was caught.
- Every peer near SHALL hear `guard_grab` as a player is captured and `guard_free` as one gets free, from where they are.
- The sounds of this requirement SHALL write nothing to the session, add no synced property or RPC, draw none of the game's random numbers, and be the same solo and offline.

#### Scenario: Solo, a chase that is lost
- **GIVEN** one offline player and a soldier searching
- **WHEN** he chases them, and then loses them for good
- **THEN** `guard_whistle` is heard once and, after `lost_after_s`, `lost_them` once

#### Scenario: Solo, caught
- **GIVEN** one offline player chased by a soldier
- **WHEN** he catches them
- **THEN** `guard_grab` is heard once and `lost_them` is not

### Requirement: A creature's state can be a loop
- A creature's data SHALL be able to name a loop of the bank for a state of its brain (`state_loop_ids`). While any such creature is in that state within hearing, the loop SHALL be held at the level and side of the nearest, and be silent when there is none.
- A key `FROM>TO` in `state_sound_ids` SHALL be heard only as the state turns from the one to the other, and before a key that names only the state it turns to.

#### Scenario: Solo, the raid comes nearer
- **GIVEN** one offline player and a raid crab marching 18 tiles away
- **WHEN** another marches 2 tiles away
- **THEN** the one loop `crabs_march` is louder than before

### Requirement: Every animal has a voice of its own
No creature SHALL play `compass_rattle`, and none that moves near a player SHALL be mute. A strike that a brain does in one tick SHALL be heard from the state it leaves the creature in. A thief listed in `robbers` SHALL be heard with its own sound in place of `robbed`. A bird colony at rest SHALL be heard by day from where it stands.

#### Scenario: Solo, the shark
- **GIVEN** one offline player with a reef shark circling
- **WHEN** its fin rises and it strikes
- **THEN** `fin_rise` and then `shark_lunge` are heard

## MODIFIED Requirements

### Requirement: Loudhailer
Each time a patrol boat calls out (each new loudhailer line shown over it), every peer SHALL play one sound once: `patrol_alert` while the boat is on alert, and `patrol_calm` for any other call. The first state a peer sees of a boat plays nothing. The cutter of a crossing keeps `loudhailer`.

#### Scenario: Solo alert
- **GIVEN** a solo player, offline, spotted by a patrol boat's searchlight
- **WHEN** the boat calls out its alert
- **THEN** `patrol_alert` plays once
