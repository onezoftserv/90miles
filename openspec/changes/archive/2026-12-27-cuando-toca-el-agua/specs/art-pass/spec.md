## MODIFIED Requirements

### Requirement: A shark's pass is seen
A crossing's shark pass SHALL be drawn from its warning to its end as one shark, on every peer, from the crossing's clock, its plan and the place it already sends: it comes up from astern, swims round off the side the pass names, draws back, rushes, and has its jaws on the hull it strikes at the instant of the strike; then it sinks away, comes round once more and goes. When the pass takes a swimmer it goes under before the strike and comes up with its jaws on them. A shark that is sent off turns at once and flees, sinking, and strikes nothing. It turns through its other view and never jumps from one place to another. The choreography SHALL hold for an animal of any length and any count of strike frames, both read from its frames. One whose prey changes on the way (a swimmer who gets out, a hull that sinks) swims over to the new one and is on time. In a row of boards its jaws are on the board that the strike took, though it was warned at another. Marks that hang on the pass's creature follow the shark that is seen, a blow lights it up, and one that is killed is gone from its pass and lies where it was seen. The tiger does not die with the small shark that stands for her: if it is killed before the strike she turns and flees as one that was sent off, and nothing is left on the water; after it she goes the way she goes. One who joins in the middle sees the middle; one who learns of it after it bit a swimmer is shown no strike. Solo it is the same.

#### Scenario: A lone rider's raft is struck
- **GIVEN** one offline player on a raft with a shark pass at 12 s on the east side
- **WHEN** the crossing runs to 18 s
- **THEN** one shark is seen from its first ripple to its last, its jaws are on the east side of the hull, as it is drawn, at 12 s, and in no frame does it leap

#### Scenario: At a swimmer
- **GIVEN** a solo player who bleeds in the water beside their raft as a pass strikes
- **WHEN** it strikes
- **THEN** the shark goes under, comes up beside them turned to them, and its jaws are on them at the strike

#### Scenario: Sent off
- **GIVEN** a solo rider who shoos the shark before it strikes
- **WHEN** it is shooed
- **THEN** it turns away from the hull and is out of sight within a second, and no bite is seen

#### Scenario: Killed before it strikes
- **GIVEN** a solo rider who kills the shark of a warned pass
- **WHEN** it dies
- **THEN** its body lies on the water where the shark was seen, and no other shark goes on with that pass

#### Scenario: Solo, the tiger's small shark is killed
- **GIVEN** a solo rider on the crossing on which the tiger comes after the raft
- **WHEN** they kill the shark of her pass before it strikes
- **THEN** she turns away and is out of sight within a second, no bite is seen and no body lies on the water

#### Scenario: The turn has passed to the next board
- **GIVEN** a pass warned at one board of a row, and a rock that hits that board before it strikes
- **WHEN** the shark strikes the next board
- **THEN** its jaws, its splash and its sound are at the board that lost integrity

#### Scenario: Host and client see the same strike
- **GIVEN** a host and a client on one crossing
- **WHEN** a pass comes and strikes
- **THEN** both see the same part of it at the same moment and one bite each, and one who learns of the pass only when it is over sees none
