## ADDED Requirements

### Requirement: Saving a run does not hold the game
While a run is played, the save made every few seconds, or at once after a wound or a capture, SHALL do the disk's part away from the game's own thread. It SHALL hold the run as it stood when the save began. Reading, leaving, ending or reporting the run SHALL wait for a save on its way, so nothing older is ever written over something newer. It works the same solo and for a co-op host.

#### Scenario: The last word
- **WHEN** a solo player leaves the run while a save is on its way
- **THEN** the file holds the run as it was left, marked as closed

#### Scenario: A run that ends
- **WHEN** a run ends while a save is on its way
- **THEN** no file of that run remains
