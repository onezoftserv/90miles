# Spec Delta

## ADDED Requirements

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos and Ambiente buses by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis, and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on). The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke. Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

#### Scenario: A solo death ducks the mix
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** the player dies
- **THEN** the Efectos bus drops to the duck level, holds, and is back at 0 dB after the hold and the fade, and no cue is drawn

#### Scenario: Go get them
- **GIVEN** two players, one of them the local player
- **WHEN** the other goes down
- **THEN** the cue runs for them, their pointer is emphasised while they are out of view, and the local view is not held

#### Scenario: The cue ends
- **GIVEN** a cue running for a downed teammate
- **WHEN** they stand up, or the cue's time passes
- **THEN** the cue is over and their pointer is drawn at its own size

#### Scenario: The view rests first
- **GIVEN** two players in co-op
- **WHEN** the local player dies
- **THEN** the view stays on their own body for the hold, and then follows the teammate

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host player goes down on the host
- **THEN** the client's buses duck and the client's HUD runs the cue for the host player

### Requirement: Heat haze steps
The HUD SHALL show the watched player's Calor on the screen before sunstroke: at each step of the tuning (shares of the sunstroke level, three of them) a warm wash reaches further in from the screen's edges with more alpha, its inner edge shimmering slowly. The alpha moves at the tuning's rate, never in one frame; with "Reducir destellos" on the wash holds still. It is hidden while the player has sunstroke, is dead, or a full screen is up. It is a layer of its own under the HUD's windows and SHALL NOT change the Ánimo veil or the sunstroke blur. Drawing only; solo it is the one player's own Calor.

#### Scenario: A solo player heats up
- **GIVEN** a solo run, offline, with exactly 1 player
- **WHEN** their Calor passes each step
- **THEN** the haze's step rises by one each time and its alpha eases to that step's, each stronger than the last

#### Scenario: Reduce flashes
- **GIVEN** "Reducir destellos" on and Calor past the last step
- **WHEN** time passes
- **THEN** the wash shows and nothing in it moves

#### Scenario: Sunstroke takes over
- **GIVEN** the haze at its last step
- **WHEN** the player gets sunstroke
- **THEN** the haze fades out and the blur shows

### Requirement: Leak count by the raft chip
At sea, while the raft chip shows the viewer's vessel, the HUD SHALL draw one water drop per open leak of that vessel in a row right of the chip, at most the tuning's count, off every HUD window; none while no leak is open or no chip shows. Drawing only; solo it is the one player's raft.

#### Scenario: Two leaks alone at sea
- **GIVEN** a solo raft crossing, offline, with exactly 1 player
- **WHEN** two leaks are open
- **THEN** two drops show right of the raft chip, on its row, and the raft's integrity is what the leaks alone make it

#### Scenario: A leak is plugged
- **GIVEN** two drops by the chip
- **WHEN** one leak is plugged
- **THEN** one drop shows
