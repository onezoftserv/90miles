## ADDED Requirements

### Requirement: The bale adrift
A vessel's crossing SHALL meet the bale (set piece 10 of `docs/ISLANDS.md`, `the_bale`) when the set piece's own dice say so for the run seed and the island the crossing leaves (one crossing in twenty; never at run seed 0), from the first crossing on, at most once a run, never on the final crossing and never on a route whose riders swim. The host adds it to the plan, before the cutter's, the Strait's and the tiger's passes, as one flotsam beat whose piece is the bale, in the middle of an open gap (the pacing's minimum gap on both sides, outside the calm start, a squall's blow and the reef line), on a flotsam lane, both from its own dice; the passes after it may clear it as they clear any lane beat. A crossing whose sent plan carries the bale marks the run (`set_piece:the_bale:adrift`), and no later crossing of the run meets it. As it comes on the sea every rider reads «Viene un fardo flotando, envuelto en nailon negro... Eso tiene dueño.» for 3.5 s. A solo crossing meets it the same way.

#### Scenario: Solo meets the bale
- **GIVEN** one offline player launching a raft from island 2 on a run whose dice give the bale to that crossing
- **WHEN** the crossing's plan is made
- **THEN** it holds one flotsam beat of the bale in an open gap, the run is marked as having met it, and when the beat comes on the sea the player reads the bale's line

#### Scenario: Never on the final crossing
- **GIVEN** a run whose dice would give the bale to every crossing
- **WHEN** the final crossing's plan is made
- **THEN** it holds no bale

#### Scenario: Once a run
- **GIVEN** a run that met the bale on the crossing from island 2
- **WHEN** the crossing from island 3 is made with dice that would give it again
- **THEN** that plan holds no bale

#### Scenario: Not at run seed 0
- **GIVEN** a run at seed 0
- **WHEN** any crossing's plan is made
- **THEN** it holds no bale

### Requirement: Taking the bale
A rider aboard within reach SHALL take the bale with the grab hold every flotsam piece has; a swimmer's touch, which takes every other piece, does not take it. Taken, the bale goes into the taker's bag (with no free slot or over the weight limit it stays in the sea and can still be taken), the host sets the run flag `set_piece:the_bale:agarrado`, and every rider reads «¡Subieron el fardo! El dueño lo va a venir a buscar.» for 3.5 s. Left to drift past, nothing happens and nothing is said. A solo rider takes or leaves it alone.

#### Scenario: Solo takes the bale
- **GIVEN** one offline player aboard a raft with the bale passing within reach
- **WHEN** they hold interact on it for the grab hold
- **THEN** they carry the bale, the run flag `set_piece:the_bale:agarrado` is set and they read the taken line

#### Scenario: A swimmer brushes past it
- **GIVEN** one offline player swimming beside the raft as the bale passes through them
- **WHEN** they touch it
- **THEN** it stays in the sea and the run flag is not set

#### Scenario: Left behind
- **GIVEN** one offline player aboard who does nothing as the bale passes
- **WHEN** it drifts past the raft
- **THEN** their bag is unchanged, the run flag is not set and no line is shown

#### Scenario: No room for it
- **GIVEN** one offline player aboard whose bag is 26 of 30 heavy, with the bale passing within reach
- **WHEN** they hold interact on it
- **THEN** it stays in the sea and the run flag is not set
