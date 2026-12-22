## ADDED Requirements

### Requirement: A bloom called early
With a navigator aboard, a jellyfish bloom SHALL be called on every rider's crossing HUD from about 10 tiles before it comes in at the north edge until it does: ahead, to the left or to the right of the vessel as it steers. Without one it is seen when it comes in. Solo: the lone player may be the navigator.

#### Scenario: Solo, a Maestro
- **GIVEN** one offline Maestro on a calm crossing with a bloom due
- **WHEN** it is less than 10 tiles from coming in on the raft's course
- **THEN** the HUD says there are jellyfish ahead

#### Scenario: Nobody can read the water
- **WHEN** no navigator is aboard
- **THEN** nothing is called
