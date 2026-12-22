## MODIFIED Requirements

### Requirement: Death moment
When a player goes down or dies in front of a peer, that peer SHALL lower its Efectos, Ambiente and Música buses, under the levels the player gave them, by the tuning's amount for the fall and the hold and then bring them back; the Master bus (the volume setting) is not touched, and the buses are put back when the run's HUD goes. For a teammate who went down, a "go get them" cue SHALL run for the tuning's time: their off-screen pointer is drawn larger, through the teammate pointers' own emphasis, and while they are in view a chevron in the alert colour is drawn over them (bobbing; steady with reduce flashes on). The cue ends when they stand or die. In co-op the local player's view SHALL rest on their own body for the tuning's time after they die before they watch a teammate; a body that died while its player was away is watched from at once. The moment has no word, no count and no joke. Solo there is no teammate: the duck is the same, no cue is drawn, and the death goes to the run summary as before.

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

## ADDED Requirements

### Requirement: Sound window
Ajustes SHALL open a "Sonido" window, from the title and inside a run, with "General" (the volume Ajustes also shows), "Música", "Ambiente" and "Efectos", each 0 to 100 % in steps of 10. A step is saved and heard at once, on this computer only. A step button at its end is off and hands the focus to the other one of its row. Esc and "Volver" return to Ajustes.

#### Scenario: Quieter music
- **GIVEN** exactly 1 player on the title, offline
- **WHEN** they open Ajustes, "Sonido" and step "Música" down three times
- **THEN** the title's music is quieter at once, "General" is as it was, and the next launch keeps 70 %

#### Scenario: The same volume in both windows
- **WHEN** the player lowers "General" and goes back
- **THEN** Ajustes shows the new "Volumen"
