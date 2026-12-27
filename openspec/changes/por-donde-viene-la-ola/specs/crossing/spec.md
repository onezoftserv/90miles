## ADDED Requirements

### Requirement: A guest's sea never steps back
On a guest the crossing's clock SHALL NOT go back for a small difference: while it is ahead of what the host last told by less than 0.25 s (data of the drawing, not of the rules), it SHALL stand still for as long as it is ahead, and go on with the host's. A larger difference SHALL be taken at once, as before, and so SHALL the clock of whoever joins. What struck the vessel in a frame SHALL be looked for after that frame's clock has moved, so what lies against the hull is drawn there until it breaks or goes round, on a guest as on the host. The host's own clock, and a solo player's, do not change.

#### Scenario: A word that comes a little late
- **GIVEN** a guest whose crossing clock reads 20.10 s
- **WHEN** the host's state arrives with 20.02 s
- **THEN** the guest's clock reads 20.10 s, stands there for 0.08 s and goes on

#### Scenario: Far off
- **GIVEN** a guest whose clock reads 20 s
- **WHEN** the host's state arrives with 19 s, or with 21 s
- **THEN** the guest's clock reads what the host's says

#### Scenario: Driftwood on a guest's screen
- **GIVEN** a host and a guest on a raft, and driftwood in the raft's lane
- **WHEN** it strikes
- **THEN** in every frame on the guest's screen it lies at the hull, whole or in two, and in none it is gone or under the planks

#### Scenario: Solo
- **GIVEN** a 1-player crossing, offline
- **WHEN** it runs
- **THEN** its clock is its own and nothing waits

## MODIFIED Requirements

### Requirement: Golpe de mar
A swell SHALL be called the tuning's lead (6 s; a lookout adds the vigía's lead) before it lands: the riders' HUD line names its side and a crest is drawn moving in from that side to the deck. While it is coming, a rider aboard and untied is offered a hold at the lashings (the shared deck's centre; a board's own middle, for its rider) above the other jobs in reach; they hold on while interact stays held within reach and let go when it comes up. While they hold on, their line says not to let go until it passes; letting go brings the call back. A rider tied down reads that they will hold as they are, and is not offered to untie from the call until the swell lands. When the swell lands, the host shoves the vessel the tuning's distance (2.5 tiles) away from the swell's side within the paddling limit; throws into the water, over the side the swell runs to, every rider aboard who is neither tied down nor holding on (for at least the tuning's minimum); and takes the tuning's hit (12, less the run's Experiencia level's share as every hit on the shared raft) from a shared vessel only if no rider aboard held on or was tied. On a board route each board whose rider did not hold on takes the board hit (8), and that rider goes in on the lee side of their own board. Whoever swims there already does not change the side. A vessel that the swell broke has no side to go over: its riders drop where they stand. The host sends who holds on and each landed swell's swept riders with the play state. Every number is data (`swell_tuning.tres`). Solo: one rider's own hold saves themselves and the raft. Party: each rider saves themselves, and one rider holding on or tied saves the raft; no rider needs another.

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

#### Scenario: Solo, eased by Experiencia
- **GIVEN** one offline rider on a raft at 100, at Experiencia level 8 (40 % less to every hit), who does nothing
- **WHEN** the swell lands
- **THEN** the raft is at 92.8

#### Scenario: Solo, thrown the way it runs
- **GIVEN** one offline rider on the west half of a raft, not holding on, and a swell from the west
- **WHEN** it lands
- **THEN** they are in the water past the raft's east side, at the height they stood; from the east it is the west side

#### Scenario: Two at once
- **GIVEN** two riders, one of them swimming at the raft's east side, the other on deck not holding on
- **WHEN** a swell from the west lands
- **THEN** the second goes in on the east side too, a head's width beside the first

### Requirement: The cutter's sprite
The cutter SHALL be drawn from a sprite sheet made by the art pipeline (`tools/art`). Its frames are side-on, with the bow toward the vessel, so the hull is mirrored on the east side:
- while called, its lamp blinks lit and dark;
- in the sweep, its lamp is lit;
- in the chase, its siren flashes;
- as it leaves, it trails its wake, its bow turned the way it goes.

It SHALL come in from beyond the picture's edge on its side from the frame it is called, and SHALL leave from where it lies, the sweep's place or beside the vessel after a lost chase, gathering way until no part of it is in the picture: never there, and never gone, in one frame.

Each frame is picked from the cutter's phase and the crossing clock, so every peer shows the same frame. The rows under its water line are cut like the deck's. The searchlight SHALL still be drawn in code under the hull: a cone from the sheet's lens pixel to the beam's lane, then the band down the sea. Solo the same.

#### Scenario: Solo, the cutter sweeps
- **GIVEN** one offline player on a crossing whose cutter comes from the east
- **WHEN** its sweep begins
- **THEN** the cutter's sprite shows mirrored at the east edge with its lamp lit, and the beam starts at its lens

#### Scenario: Solo, it comes and goes
- **GIVEN** one offline player on a crossing whose cutter comes from the east
- **WHEN** it is called, sweeps and passes without seeing them
- **THEN** its bow comes in over the picture's east edge, it lies at the side for the sweep, and it turns and leaves over the same edge

#### Scenario: Solo, a lost chase
- **GIVEN** one offline player whom the cutter chases and loses in the dark
- **WHEN** the chase ends
- **THEN** it leaves from beside the vessel, where the chase had brought it

### Requirement: The fisherman's boat
On a crossing whose plan holds a fisherman beat, every peer SHALL see his boat: from 8 s (data) before the beat it comes from beyond the picture's west edge, unlit; from the beat it holds ahead of the vessel with his line on it; when his last page comes up it lets go and leaves over the picture's east edge within 6 s (data). Its place SHALL be worked out from the plan and the crossing clock, so nothing is sent. It is drawing only. Solo: one offline player sees the same.

#### Scenario: Solo, he comes, tows and leaves
- **GIVEN** one offline player on a Strait with the fisherman's beat
- **WHEN** the crossing reaches the beat
- **THEN** his boat lies ahead of the deck with a line from its stern to the vessel
- **AND** by the reef line it is gone

#### Scenario: Without him
- **GIVEN** a crossing with no fisherman beat
- **WHEN** it runs
- **THEN** no boat is drawn
