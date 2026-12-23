## MODIFIED Requirements

### Requirement: Crossing reef shark
The crossing's shark pass SHALL be resolved by a reef shark from `reef_shark.tres` through the `CrossingThreats` hook: it appears at the pass's warning, 5 s before the strike, and circles 1 tile off the side the pass names (crossing "Shooing the shark"). At the strike, unless a rider shooed it, it applies the crossing's choice (a swimmer who meets its strike conditions, else an intact vessel, else nobody) through `bite_swimmer` and `hit_vessel`, then circles for its circle time and leaves; a vessel strike lands 1 tile off the hit deck's (or board's) edge on the side the pass names, never on the planks. A shooed shark leaves at once and bites nothing. A shark put to sleep with bait from the hand before its strike SHALL bite and hit nothing either: its call and its shoo point go as for a shooed one, and it floats asleep where it is until its time is up. The crossing's numbers and "Shark pass event" scenarios are unchanged. With exactly 1 player, the lone player or their raft is the only target. (Adds the crossing tell to docs/BESTIARY.md "Reef shark".)

#### Scenario: Solo crossing shark
- GIVEN a 1-player raft crossing whose player swims at energy 15 beside an intact raft
- WHEN the shark pass comes
- THEN a reef shark creature appears, the player loses 25 health and bleeds, the raft keeps its integrity, and the shark is gone after its circle time

#### Scenario: Solo sees the fin before it bites
- **GIVEN** a 1-player raft crossing whose shark pass strikes at 30 s on the east side
- **WHEN** the crossing reaches 25 s
- **THEN** a reef shark circles 1 tile off the raft's east edge and has bitten and hit nothing yet

#### Scenario: Solo strike lands beside the raft, not on it
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 10 s on the east side, nobody in the water
- **WHEN** the shark strikes
- **THEN** the raft is at 80 and the reef shark circles 1 tile off the raft's east edge, level with its middle, not on the deck

#### Scenario: Solo shoos the reef shark
- **GIVEN** a 1-player raft crossing at integrity 100 whose reef shark circles the west side before a strike at 30 s
- **WHEN** the player holds interact on it for 1 s at 27 s
- **THEN** the shark leaves at once, the raft is at 100 at 30 s, and no reef shark is in the crossing after 28 s

#### Scenario: Solo puts the fin to sleep
- **GIVEN** exactly one offline player in the water, spent, with a sleepy bait in hand beside the fin of a pass that has not struck yet
- **WHEN** they give it the bait
- **THEN** the bait is spent, the fin is no longer called, it floats asleep, and at the strike nobody is bitten and the raft keeps its integrity
