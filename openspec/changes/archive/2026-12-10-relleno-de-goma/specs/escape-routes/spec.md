# Spec Delta

## ADDED Requirements

### Requirement: Rubber padding
The raft SHALL take a fitting made of one spare inner tube: `raft_relleno.tres`, 1 inner tube and 1 rope, 12 s of work at the raft (half for a background with the building skill), which raises the raft's maximum and its integrity by 15, once per raft, and rides with the raft like every fitting. The tube is consumed: it can no longer be worn. One offline player fits it alone.

#### Scenario: Solo pads the raft
- **GIVEN** one offline player at their built raft (100/100) carrying 1 inner tube and 1 rope
- **WHEN** they choose "Relleno de goma" and work 12 s
- **THEN** the raft reads 115/115, the tube and the rope are gone, and the tube floats nobody
