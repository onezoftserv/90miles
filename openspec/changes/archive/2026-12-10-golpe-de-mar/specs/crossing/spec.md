# Spec Delta

## ADDED Requirements

### Requirement: Swell beats in the plan
The crossing plan SHALL know a beat kind SWELL that names the side it comes from (west or east) and rides no lane. The host's roll adds swells to a vessel's plan by the swell tuning's chance (more with each ramp stage, at most the tuning's count a crossing), each in the middle of a gap between two beats that leaves the pacing's minimum gap on both sides, not before the calm start plus the swell's warning, not from a squall's hit to the end of its blow, and not after the reef line. A route whose riders swim gets none. The roll takes no draw from the crossing's own generator: the beats a seed rolled before are unchanged. A swell travels in the plan like any beat; a client refuses one with a lane or a side that is not 0 or 1.

#### Scenario: Plans keep their pacing
- **GIVEN** 60 raft plans rolled from seeds 0 to 59
- **WHEN** their beats are read
- **THEN** no plan has more than one swell, between a fifth and four fifths have one, no two beats are closer than the minimum gap, and no swell falls in the calm start or a squall's blow

#### Scenario: Swimmers meet none
- **GIVEN** plans rolled for a swimmers' route
- **WHEN** their beats are read
- **THEN** none is a swell

### Requirement: Golpe de mar
A swell SHALL be called the tuning's lead (6 s; a lookout adds the vigía's lead) before it lands: the riders' HUD line names its side and a crest is drawn moving in from that side to the deck. While it is coming, a rider aboard and untied is offered a hold at the lashings (the shared deck's centre; a board's own middle, for its rider) above the other jobs in reach; they hold on while interact stays held within reach and let go when it comes up. When the swell lands, the host shoves the vessel the tuning's distance (2.5 tiles) away from the swell's side within the paddling limit; throws into the water every rider aboard who is neither tied down nor holding on (for at least the tuning's minimum); and takes the tuning's hit (12) from a shared vessel only if no rider aboard held on or was tied. On a board route each board whose rider did not hold on takes the board hit (8). The host sends who holds on and each landed swell's swept riders with the play state. Every number is data (`swell_tuning.tres`). Solo: one rider's own hold saves themselves and the raft. Party: each rider saves themselves, and one rider holding on or tied saves the raft; no rider needs another.

#### Scenario: Solo holds on
- **GIVEN** one offline rider at the lashings on a raft at 100 and a swell from the west landing at 20 s
- **WHEN** they hold interact from 18 s until it has landed
- **THEN** they are aboard, the raft is at 100 and it has been shoved east

#### Scenario: Solo does not
- **GIVEN** the same raft and a swell from the east
- **WHEN** the rider does nothing
- **THEN** they are in the water, the raft is at 88 and it has been shoved west

#### Scenario: Letting go early does not count
- **GIVEN** a rider who held on from 16 s and let go at 18 s
- **WHEN** the swell lands at 20 s
- **THEN** they are in the water and the raft took the hit

#### Scenario: A tied rider is safe
- **GIVEN** one rider tied down
- **WHEN** the swell lands
- **THEN** they are still tied, the raft took no hit and it has been shoved

#### Scenario: One hand saves the raft
- **GIVEN** two riders, one holding on at the lashings and one at the paddle
- **WHEN** the swell lands
- **THEN** the first is aboard, the second is in the water and the raft took no hit

#### Scenario: Boards
- **GIVEN** two riders on boards, one holding on
- **WHEN** the swell lands
- **THEN** the other rider is in the water and only their board took the board hit
