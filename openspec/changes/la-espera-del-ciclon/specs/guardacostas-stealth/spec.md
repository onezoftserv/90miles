## MODIFIED Requirements

### Requirement: Vigilance rises with the stay
Each island SHALL have a vigilance level that rises with the party's stay there while a raft is on its beach (`CreatureWorld.stay_s`, every island, the first included): level 1 at the patrol data's first `vigil_after_s`, level 2 at the second. The stay holds while a launch from the raft would wait for the dark (a boat would see it and its searchlight is off in this phase, the rule the objective row reads), so waiting as the row says is not counted; at night and in a squall it runs. It holds as well while the island's hurricane is warned or blowing (weather-daynight "Hurricane boss"), when nothing can leave. No level rises inside the landing grace. The host decides it; each patrol boat carries it as its synced `vigilance`. With exactly 1 player the same holds.

#### Scenario: Solo, a long stay
- **GIVEN** a run with exactly 1 player, offline, on an island with one patrol boat and a raft on the beach
- **WHEN** the stay reaches the first threshold, then the second
- **THEN** the boat's vigilance is 1, then 2, and it was 0 before the first

#### Scenario: Building is not waiting
- **GIVEN** a solo player on the first island with no raft built
- **WHEN** time passes
- **THEN** the stay does not grow; once a raft is on the beach it grows with time at night

#### Scenario: Waiting for the dark is not waiting
- **GIVEN** a solo player on the sandbar at 14:00 in calm weather with the raft built and the row reading "Espera la noche pa' zarpar"
- **WHEN** 5 s pass, then 5 s at night, then 5 s at 14:00 in a squall
- **THEN** the stay does not grow by day, and grows 5 s at night and 5 s in the squall

#### Scenario: Just landed
- **GIVEN** an island reached by a crossing, with a stay past both thresholds
- **WHEN** less than `landing_squad_grace_s` has passed since the landing
- **THEN** the vigilance is 0

#### Scenario: Solo waits out the hurricane
- **GIVEN** a solo player, offline, just landed on the storm key with the raft on its beach
- **WHEN** the hurricane is warned, blows and passes
- **THEN** the stay is 0 when it has passed and grows from then on
