## MODIFIED Requirements

### Requirement: Bottle with a note
A vessel's crossing plan MAY hold one bottle: a flotsam beat whose piece is the bottle, added by the host by the bottle tuning's chance (more with each ramp stage) in a gap that keeps the pacing's minimum, without a draw from the crossing's own generator; the paced roll never draws it (its flotsam weight is 0). A run finds at most the tuning's count (1): the host removes the bottle from a plan rolled after that. It SHALL remove it from the final crossing's plan too, whose riders have no next island for the note to speak of. The bottle drifts, is drawn and is taken as any flotsam piece (a rider aboard within reach holding the grab hold, or a swimmer's touch) and its prompt names it, but it is not an item: nothing is added to an inventory. When it is taken the host records the rider, tells every recipient with the play state, and the run owes the party a wreck on the next island. On the taker's own peer the note inside opens in the sign-note card, in the game's language, and stays open until they close it; when it closes, that peer's libreta writes one line for the find. Every rider's crossing line says a bottle was fished out. Solo: one offline rider takes it, reads it and nothing is sent.

#### Scenario: Solo fishes it out and reads it
- **GIVEN** a solo run offline and a crossing whose plan holds a bottle
- **WHEN** the rider takes it
- **THEN** their inventory is unchanged, the sign-note card shows the note, and after they close it the libreta holds the line of the find

#### Scenario: Rare and reachable
- **GIVEN** 200 raft plans rolled from seeds 0 to 199
- **WHEN** their beats are read
- **THEN** between 5 and 60 hold a bottle, none holds two, and each bottle lies in a flotsam lane

#### Scenario: One a run
- **GIVEN** a run that has found its bottle
- **WHEN** the host rolls a plan that would hold one
- **THEN** the plan it sends holds none

#### Scenario: Solo, none on the last crossing
- **GIVEN** a solo player leaving the journey's last island on a seed whose dice put a bottle in the plan
- **WHEN** the crossing starts
- **THEN** its plan holds no bottle, and every other beat is where the dice put it
