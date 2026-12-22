## ADDED Requirements

### Requirement: Things that float by
A crossing SHALL show one thing floating by, two when it lasts at least 90 s, drawn from a table in data (`sea_sights.tres`: a picture, and a line in both languages). Each passes 8 to 9.5 tiles to one side of the vessel's straight course at the speed of the sea's other pieces, cannot be taken and hits nothing. None comes abreast in the crossing's first or last 15 s, within 25 s of another, or from 12 s before to 6 s after any beat but a rock, debris or flotsam; with no such time left, fewer pass. They come from the run's seed and the island left on dice of their own, so every peer sees the same ones, no plan changes and nothing is sent; none comes twice in the first five crossings of a run. One rider, the same on every peer, says its line 3 s before it comes abreast, unless a danger has the line row, they are already speaking, or they are not aboard and on their feet. With exactly 1 player, offline, the same.

#### Scenario: Solo, an empty raft goes by
- **GIVEN** one offline rider on a 70 s raft crossing with no beats
- **WHEN** it runs to its end
- **THEN** one thing has passed far off the raft's side, the rider has said its line once and the raft is untouched

#### Scenario: Solo, under a fin
- **GIVEN** one offline rider and a fin called as a sight comes near
- **WHEN** the sight passes
- **THEN** nobody remarks on it

#### Scenario: Host and client
- **GIVEN** the same plan, run seed and island on two peers
- **WHEN** each works out what floats by
- **THEN** both have the same things at the same times on the same sides, with the same speaker
