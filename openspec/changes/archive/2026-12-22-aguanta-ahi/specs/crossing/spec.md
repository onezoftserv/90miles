## ADDED Requirements

### Requirement: A tied rider's squall call
The squall's near call SHALL tell a rider who is tied down already to stay tied, once, for the line's time, where a loose rider is told to tie down. With exactly 1 player, offline, the same.

#### Scenario: Solo, already tied
- **GIVEN** one offline rider tied to a raft whose squall hits at 20 s
- **WHEN** the near call comes
- **THEN** the row reads "¡Ahí viene! No te sueltes."

## MODIFIED Requirements

### Requirement: Golpe de mar
A swell SHALL be called the tuning's lead (6 s; a lookout adds the vigía's lead) before it lands: the riders' HUD line names its side and a crest is drawn moving in from that side to the deck. While it is coming, a rider aboard and untied is offered a hold at the lashings (the shared deck's centre; a board's own middle, for its rider) above the other jobs in reach; they hold on while interact stays held within reach and let go when it comes up. While they hold on, their line says not to let go until it passes; letting go brings the call back. A rider tied down reads that they will hold as they are, and is not offered to untie from the call until the swell lands. When the swell lands, the host shoves the vessel the tuning's distance (2.5 tiles) away from the swell's side within the paddling limit; throws into the water every rider aboard who is neither tied down nor holding on (for at least the tuning's minimum); and takes the tuning's hit (12) from a shared vessel only if no rider aboard held on or was tied. On a board route each board whose rider did not hold on takes the board hit (8). The host sends who holds on and each landed swell's swept riders with the play state. Every number is data (`swell_tuning.tres`). Solo: one rider's own hold saves themselves and the raft. Party: each rider saves themselves, and one rider holding on or tied saves the raft; no rider needs another.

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

#### Scenario: Solo, told to keep holding
- **GIVEN** one offline rider at the lashings and a called swell
- **WHEN** they hold interact
- **THEN** the row reads "¡No te sueltes hasta que pase!" until the swell lands, or the call again if they let go

#### Scenario: Solo, tied, holds the key all the same
- **GIVEN** one offline rider tied down and a called swell
- **WHEN** they hold interact at the lashings
- **THEN** they stay tied, the swell passes over them and the raft takes no hit
