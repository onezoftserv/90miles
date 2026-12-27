## MODIFIED Requirements

### Requirement: Companions work beside you
While a build moves on near a companion whose skill makes that build faster, the companion SHALL be drawn stepped up to it, at most 20 pixels, with its hands at work, on every peer. The raft, and a job on it, is near from anywhere along its picture, and the companion steps up to the nearest side of it, not along it and not onto it, and is turned to where the hands of whoever works there are turned. A mend, a fitting and a fire go on by themselves, so while whoever began one holds something else beside it, the companion stays at it. It stops within a second of the build stopping. A companion whose skill does nothing for the build, or reaches nobody who works at it, SHALL not be drawn working.

#### Scenario: Solo, Papo at the raft
- **GIVEN** one offline player with Papo and Dayana beside the raft site, its materials in
- **WHEN** the player holds the work
- **THEN** Papo steps up and works with his hands, Dayana does not, and Papo steps back when the player lets go

#### Scenario: Solo, at the far end
- **GIVEN** one offline player who builds the raft from its far end, five tiles from the cell it is built from, with Papo beside them
- **WHEN** the player holds the work
- **THEN** Papo steps up to that end, turned to it, and works with his hands

#### Scenario: Solo, the player's hands elsewhere
- **GIVEN** one offline player who began a mend of the raft, with Papo beside it
- **WHEN** they hold interact on something else within reach while the mend goes on
- **THEN** Papo stays at the mend, and it goes on twice as fast as without him

#### Scenario: Solo, too far from who works
- **GIVEN** one offline player who builds the raft from one end, and Papo beside its other end, farther off than his skill reaches
- **WHEN** the player holds the work
- **THEN** the work goes no faster for him, and he stands with free hands
