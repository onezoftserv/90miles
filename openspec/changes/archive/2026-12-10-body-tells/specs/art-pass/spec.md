# Spec Delta

## ADDED Requirements

### Requirement: Meter idles
A player drawn in the standing pose SHALL show their worst need on their body, picked on every peer from the meters it already has: Sed, Hambre, Energía and Ánimo under their lines and Calor over its share of the sunstroke level (all in `body_tell_tuning.tres`), the deepest past its line winning. Each need has its own marks over the figure (hand at the throat, hands on the belly, hands on the knees, a fanning hand, a sunk figure under a sagging line). A need on show holds for the tuning's time before another replaces it and goes at once when it is met. A body that moves, crouches, swims, is downed, on a last stand or dead shows none. It is drawing only: no meter, position or message changes. Solo, the one player's own body shows it the same way.

#### Scenario: A solo player is parched
- **GIVEN** a solo run, offline, with exactly 1 player standing still
- **WHEN** their Sed falls under the line
- **THEN** a hand is drawn at their throat, inside the figure, and their position and Sed are unchanged

#### Scenario: The worst need wins
- **GIVEN** a standing player under both the Sed and the Hambre lines
- **WHEN** Hambre is further past its line than Sed
- **THEN** the hungry marks show, after the hold if the parched ones were on show

#### Scenario: Walking hides it
- **GIVEN** a standing player showing a need
- **WHEN** they walk
- **THEN** no need is drawn and the sprite is at the walking pose's own offset

#### Scenario: A teammate's need over the network
- **GIVEN** a host and a client
- **WHEN** the host player's Sed falls under the line on the host
- **THEN** the client draws the hand at the throat on the host player's body, and no message was added for it

### Requirement: The fall
A player drawn on their feet who goes down or dies SHALL fall: for the tuning's fall time their standing frame turns over the feet toward the side they last faced, then the lying frame is drawn and holds still for the tuning's hold. A body first seen lying, one that goes down in the water and one being dragged do not fall, and a downed body that dies does not fall again. Drawing only. Solo, the one player's death falls the same way.

#### Scenario: A solo death falls
- **GIVEN** a solo run, offline, with exactly 1 player on their feet
- **WHEN** they die
- **THEN** the figure turns for the fall time, then the dead frame shows with no turn and lies still for the hold

#### Scenario: A late view does not replay it
- **GIVEN** a teammate already downed
- **WHEN** a peer first draws them
- **THEN** they are drawn lying at once
