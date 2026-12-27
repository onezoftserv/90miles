## MODIFIED Requirements

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos, Ambiente and Música buses, under the levels the player gave them, by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis (with "Reducir destellos" on, for as long as they are down: "Which arrow is which"), and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on), over whatever is written there (a speech bubble, the interact prompt, a window of the HUD, a friend's name) and never on it while there is room above. It SHALL stand over their figure as it is drawn: over one who is dragged that is behind whoever drags them, and not over the place the host has for them. The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke (what a player on the ground reads to get up is the goal row's, "A player on the ground is told what gets them up"). Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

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
- **THEN** the cue is over and their pointer is drawn at its own size, unless they are still down and "Reducir destellos" is on

#### Scenario: The view rests first
- **GIVEN** two players in co-op
- **WHEN** the local player dies
- **THEN** the view stays on their own body for the hold, and then follows the teammate

#### Scenario: The client's side
- **GIVEN** a host and a client
- **WHEN** the host player goes down on the host
- **THEN** the client's buses duck and the client's HUD runs the cue for the host player

#### Scenario: The mark keeps off the words
- **GIVEN** a downed teammate in view beside the local player, whose speech bubble stands where the chevron would
- **WHEN** the cue runs
- **THEN** the chevron is drawn over the bubble and touches no word of it

#### Scenario: The mark goes with the figure
- **GIVEN** a downed teammate in view, drawn a body's length behind whoever drags them
- **WHEN** the cue runs
- **THEN** the chevron is drawn over the figure on the sand and not over whoever drags it

#### Scenario: The mark keeps off a name
- **GIVEN** a downed teammate in view right under a friend who stands beside them with their name over their head
- **WHEN** the cue runs
- **THEN** the chevron touches no letter of the name
