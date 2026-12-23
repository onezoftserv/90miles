## ADDED Requirements

### Requirement: A run's windows take the finger
On a phone, a tap on a choice of a window open in a run (a trade, an answer, a set piece, the locker, the domino lock, the night sky, the crafting list) SHALL light it, and a tap on the lit choice SHALL do what the interact button does with it. A finger that moves away before it lifts SHALL do nothing. On a computer these windows SHALL look and work as before.

#### Scenario: Taking from the locker
- **WHEN** a player alone taps the row of the ropes, and taps it again
- **THEN** the first tap lights the row and the second puts the ropes in the bag

### Requirement: Cards go on with a tap
On a phone, a tap on a talk's or the capture's card SHALL go on as interact does, and a tap on a note SHALL close it. A window SHALL take no tap in its first 0.4 seconds.

#### Scenario: Tapping through a talk
- **WHEN** the last line of a talk gives way to a question under a tapping finger
- **THEN** that tap answers nothing

### Requirement: Choices a finger can tell apart
On a phone, a choice of such a window SHALL be at least 17 of the picture's pixels high, and 28 where the window has the room. The names of the crafting list SHALL be 24 high and SHALL be pulled with the finger, keeping one lit on show.

#### Scenario: A long list
- **WHEN** a player pulls the crafting list up by two rows
- **THEN** the next two names come up from below, and nothing is made
