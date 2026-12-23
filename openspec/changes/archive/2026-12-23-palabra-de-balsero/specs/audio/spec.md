## MODIFIED Requirements

### Requirement: A lost signal is heard
- When a teammate goes silent or is given up as disconnected, every other peer SHALL hear `signal_gone` once, however far away they are, from their side. Both, one after the other, SHALL be one loss.
- While the whole party rests and the world runs faster, a silence SHALL be the same `PlayerNet.SILENCE_S` real seconds as by day.
- When that teammate is heard again, or takes their kept place again, `signal_back` SHALL be heard once. When they are taken out of the run instead, nothing SHALL be heard.
- A guest whose host goes silent, or whose own way to the host is dead (their player stands still for it), SHALL hear the same two, with the notice that says so. Both sounds SHALL have a caption.
- A teammate who was away already when a peer joined SHALL NOT be heard to go.

#### Scenario: Solo, no line to lose
- **GIVEN** one offline player
- **WHEN** time passes
- **THEN** neither sound is heard

#### Scenario: Gone and back
- **GIVEN** two players
- **WHEN** one goes silent, is given up, and joins again within the time their place is kept
- **THEN** the other hears `signal_gone` once and then `signal_back` once

#### Scenario: A night slept fast
- **GIVEN** a party asleep, the night many times as fast, and a dead friend whose line is fine
- **WHEN** one of their signs of life is lost on the way now and then
- **THEN** neither sound is heard

#### Scenario: The host goes silent
- **GIVEN** a guest
- **WHEN** nothing comes from the host for a while, and then it does
- **THEN** the guest hears `signal_gone` once and then `signal_back` once

#### Scenario: Only the guest's own way is dead
- **GIVEN** a guest who hears the host, and whose steps do not arrive
- **WHEN** their player stands still and the notice says that the signal is cut
- **THEN** they hear `signal_gone` once, and `signal_back` once when their steps arrive again

## ADDED Requirements

### Requirement: A living carrier dives
When the vessel that gives out at sea is alive (La Vieja), the riders SHALL hear her dive, with the splash that goes with it, and not the crash that "The vessel is heard" gives a vessel that comes apart. The words written for a vessel that breaks SHALL be true on every other one.

#### Scenario: Solo, on the turtle
- **GIVEN** one offline player crossing on La Vieja
- **WHEN** her strength runs out
- **THEN** they hear a big splash, and nothing says that a raft broke up
