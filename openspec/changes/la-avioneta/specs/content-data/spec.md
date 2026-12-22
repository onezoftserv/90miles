## ADDED Requirements

### Requirement: The patrol plane's data
The plane SHALL be data: its set piece (where, how often), its tuning (`avioneta_tuning.tres`: when, how it flies and sees, what it drops for one player and for each extra one, its flags, drawing and sound), the American cutter's tuning (`cutter_us_tuning.tres`, a `CutterTuning` with its own lines, flags and scene) and the two items it drops, which no other spawn draws.

#### Scenario: The data agrees
- **WHEN** the plane's and both cutters' tunings are loaded
- **THEN** the plane's flag is one of the American cutter's radio flags and none of Rodríguez's, both cutters' windows are as long, and every item it drops exists and fits one pick-up for four players
