## ADDED Requirements

### Requirement: The American cutter
A crossing that is not the final one, launched while a run flag the American cutter's tuning lists is set, SHALL meet the American cutter in place of any other: one cutter beat, in the same window and with the same sweep, chase and ram, that names whose it is, so every peer shows its own hull and lines from the plan alone. The launch SHALL spend the flag. A party it takes SHALL play its own capture scene. Solo: the same with one rider.

#### Scenario: Solo, called in by the plane
- **GIVEN** one offline player whose run holds `avioneta_aviso` and `lancha_seis_aviso`
- **WHEN** they launch the raft
- **THEN** the plan holds one cutter beat, the American one's, the crossing opens with its line, and neither flag is set any more

#### Scenario: Tied down under its beam
- **GIVEN** one offline player tied down on the raft as its beam sweeps
- **WHEN** the sweep ends
- **THEN** it passes without seeing them, as Rodríguez's does

#### Scenario: A malformed beat
- **WHEN** a client reads a cutter beat whose side is none of the three of either cutter
- **THEN** the beat is refused
