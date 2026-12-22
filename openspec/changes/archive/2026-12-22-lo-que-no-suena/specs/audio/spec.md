# Spec Delta

## ADDED Requirements

### Requirement: What was silent is heard
Each peer SHALL play, from state it already holds: `whale_blow` as the sperm whale turns to BREATHE; `remora_suck` as the remora turns to CLING; `snake_hiss` as the boa turns to RISE and as the iguana's windup starts; `dog_growl` as a feral dog turns to GROWL and `dog_bark` as it turns to DART; `mosquito_whine` as the mosquitoes or the jejenes turn to BITE; all placed as creature cues are. A patrol SHALL be heard on the loop its `PatrolData.motor_sound_id` names (the jet-ski on `jetski_motor`, the boats and the cutter on `patrol_motor`), at the loudest level of the patrols on that loop, and silent once none is near. `gofast_motor` SHALL play, placed at the smugglers' figure, when they come ashore, when they put out, and when they leave for good while ashore. On the crossing its player rides, `line_bite` SHALL play once as a fish takes the stern line, `line_snap` once as the line parts and `hit_fish` once as a fish is landed. A first look only seeds. Every one-shot id SHALL be a one-shot of the standard sound bank and `jetski_motor` a loop on the effects bus.

#### Scenario: The whale blows
- **GIVEN** one player offline with the sperm whale beside them
- **WHEN** the whale turns to BREATHE
- **THEN** `whale_blow` is played once from its side

#### Scenario: The jet-ski whines
- **GIVEN** one player offline and the jet-ski coming over the horizon
- **WHEN** the run's cues are read
- **THEN** the `jetski_motor` loop is asked for the jet-ski's swell level, and once it is gone for 0

#### Scenario: A fish on the stern line
- **GIVEN** a solo rider on a raft whose stern line is out
- **WHEN** a fish bites, and the rider reels through its runs until the line parts
- **THEN** `line_bite` is played once, then `line_snap` once

#### Scenario: The go-fast boat
- **GIVEN** a solo player hidden near the smugglers' beach by day
- **WHEN** night falls, day comes, and night falls again, and then seen, they rob and leave
- **THEN** `gofast_motor` is played four times

### Requirement: The cues of what was silent never change the simulation
The cues of this change SHALL write nothing to the session, its bodies, creatures, crossings or keepers, add no synced property or RPC and draw no random number.

#### Scenario: Reading only, alone
- **GIVEN** exactly 1 offline player in a run where these cues play
- **WHEN** the cues read the creatures, the patrols and the crossing
- **THEN** none of them, nor the player, is changed by it, and nothing is sent to other peers
