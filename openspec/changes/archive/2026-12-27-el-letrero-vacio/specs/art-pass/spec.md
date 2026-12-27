## ADDED Requirements

### Requirement: What a crab says stands over its name
What a dead friend says as a crab SHALL stand over the name the crab wears, with a load on its back or without, so that both can be read and it is seen whose words they are. With exactly 1 player there is no such crab, and what signs and the coast guard say stays where it was.

#### Scenario: Two friends dead, and one tells a joke
- **GIVEN** three players, two of them dead and walking as crabs side by side
- **WHEN** one of the crabs tells a joke
- **THEN** its words are over its own name, and the living read both

## MODIFIED Requirements

### Requirement: A bubble keeps its side and its shape
A speech bubble SHALL choose its side (over its speaker or under them) and the width of its rows while it opens, in its first quarter of a second, and keep both for as long as it shows. For whatever comes near it later it moves by the pixels it needs on its own side. It SHALL change side only when part of it has been out of the picture or behind a window of the HUD for half a second and all of it can be read on the other side; it is then there at once, and does not cross its speaker. When it cannot be read whole there either, and can in wider and fewer rows (up to 256 px) on one of the two sides, it SHALL take those rows, at once and for as long as it shows. The rule holds for exactly 1 player, offline, and each peer decides it for its own screen.

#### Scenario: Solo at sea, the crossing's line comes and goes
- **GIVEN** a solo rider, offline, whose line hangs under them because the crossing's bar and its line are over the raft
- **WHEN** the crossing's line goes, and another comes
- **THEN** the bubble stays under the rider in the same rows until it ends

#### Scenario: Solo walks out of the picture's reach
- **GIVEN** a solo player whose bubble is over them
- **WHEN** they walk to where its rows are cut by the picture's top for longer than half a second
- **THEN** the bubble is under them from one frame to the next, and stays there

#### Scenario: Solo at sea, a line of two rows comes down with large letters
- **GIVEN** a solo rider, offline, with large letters, whose line of three rows is over them, and a prompt under them
- **WHEN** the crossing's line comes with two rows and covers the first of the three
- **THEN** within a little more than half a second the rider's line is whole in fewer rows, and keeps them until it ends
