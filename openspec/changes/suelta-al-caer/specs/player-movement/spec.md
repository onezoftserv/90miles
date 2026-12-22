# player-movement

## MODIFIED Requirements

### Requirement: One press instead of a hold
With "Un toque en vez de mantener la tecla" a press of interact SHALL stay held after the key comes up for as long as what it began goes on: a timed hold still filling, a staged site with work left, a paddle, the hold-on point before a swell, a fish on the line, a downed teammate dragged or a heavy find carried. It lets go with the next press, which does nothing else; when the player walks after standing still at the work, except while dragging or carrying; and when the work ends, a line parts, a window opens or the player falls. When work that lasts as long as the button (a stage, a paddle, a drag, a carry, a fish) ends by itself with the player standing, a press in the next 0.3 s SHALL begin nothing: it was on its way to let go. While something grips the player one press gets loose as steady tapping does. It shapes only this peer's own intents, so the host's rules, times and costs are the same. Keeping the key down works as without it. The keys that use an item, hand one over, show its card and open the quick chat take one press as well. With 1 player it works offline.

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

#### Scenario: A press that came late
- **GIVEN** exactly 1 player with the option on, reeling a fish by one press
- **WHEN** the fish comes aboard and they press interact 0.1 s later, and again a second later
- **THEN** the first press starts nothing and the second begins what the prompt says

#### Scenario: The line parts
- **GIVEN** exactly 1 player with the option on, reeling a fish by one press
- **WHEN** the line parts
- **THEN** the press is over and the line is not cast again by itself

## ADDED Requirements

### Requirement: Going down lets go
A player who goes down, or whose client drops, SHALL let go at once of whatever their press held: the hold is cancelled on the host and a teammate they were dragging can be taken by the next player. With exactly 1 player nobody is dragged, and a last stand cancels the hold the same way.

#### Scenario: Whoever drags drops
- **GIVEN** three players, Dayana dragging Papo by one press
- **WHEN** Dayana's client disconnects
- **THEN** Papo lies where he was, and the host can drag him at once

#### Scenario: Solo
- **GIVEN** exactly 1 player halfway through a hold
- **WHEN** they fall into their last stand
- **THEN** the hold is over and gives nothing
