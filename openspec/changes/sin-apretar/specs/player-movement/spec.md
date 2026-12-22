## ADDED Requirements

### Requirement: One press instead of a hold
With "Un toque en vez de mantener la tecla" a press of interact SHALL stay held after the key comes up for as long as what it began goes on: a timed hold still filling, a staged site with work left, a paddle, the hold-on point before a swell, a fish on the line, a downed teammate dragged or a heavy find carried. It lets go with the next press, which does nothing else; when the player walks after standing still at the work, except while dragging or carrying; and when the work ends, a window opens or the player falls. While something grips the player one press gets loose as steady tapping does. It shapes only this peer's own intents, so the host's rules, times and costs are the same. Keeping the key down works as without it. The keys that use an item, hand one over, show its card and open the quick chat take one press as well. With 1 player it works offline.

#### Scenario: The raft by one press
- **GIVEN** exactly 1 player with the option on at the raft's site, the stage's inputs in
- **WHEN** they press interact once and let go
- **THEN** the work goes on until they press again, walk away or the stage is done

#### Scenario: A quick press stays a quick press
- **GIVEN** the option on and two things to pick up
- **WHEN** the player taps interact twice
- **THEN** both are picked up

#### Scenario: Option off
- **GIVEN** the option off
- **WHEN** the player lets go of interact
- **THEN** the work stops at once

### Requirement: Crouch and run by one press
With "Agacharse y correr con un toque" a press of crouch SHALL duck the player until the next press, and a press of run SHALL make them run until the next press or until they have stood still for 0.5 s. A dive begun by one press lasts until the next press or the end of the air, and the next dive takes a press of its own. Walking into the water while ducked does not dive.

#### Scenario: Past the guard
- **GIVEN** exactly 1 player with the option on
- **WHEN** they press crouch once and walk
- **THEN** they walk crouched until they press it again

#### Scenario: Out of air
- **GIVEN** a player diving by one press
- **WHEN** the air runs out
- **THEN** they come up, and one press dives again
