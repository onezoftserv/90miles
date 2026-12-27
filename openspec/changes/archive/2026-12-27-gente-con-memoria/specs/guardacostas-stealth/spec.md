## ADDED Requirements

### Requirement: Caught on the first cay
A whole-party capture on the first island of the journey whose check fails, on a visit that no capture began, SHALL play an outcome of its own in `la_captura`: Rodríguez finds no box for somebody caught before leaving and says that they go by the station and are left back on that same cay (the notice after it is the station's, with its bread), in the singular or the plural, in two ways that take turns as in "A capture told in other words". It has every effect of the plain return (the island restarts, the fire sources go, the station feeds them) and SHALL NOT name a cay before. A party that a cutter catches at sea after leaving the first island is not on it: the run flag `captura_en_el_mar`, which the host sets or clears as each capture scene begins, keeps the plain return for them. The pleas and the releases that can be heard on the first island SHALL NOT name a cay before either. Solo: one player hears it in the singular.

#### Scenario: Solo, caught before leaving
- **GIVEN** a lone offline player with no background on the first island
- **WHEN** a soldier captures them
- **THEN** Rodríguez says that they go by the station and that he leaves them back on that same cay, and the island restarts without their lighter

#### Scenario: Solo, on the second island
- **GIVEN** the same player on the second island
- **WHEN** a soldier captures them
- **THEN** they are sent back to the cay they came from, in the words that say so

#### Scenario: Caught on the water
- **GIVEN** a lone player whose raft left the first island and was caught by a cutter
- **WHEN** the scene plays with the check failing
- **THEN** they are sent back to the cay they came from

### Requirement: The act before the goodbye
In every outcome of `la_captura` that sends the party back (the plain one, the first cay's, the car's, the dinghy's and the spent favour's, in all their ways), the outcome's formal act SHALL be read before Rodríguez says that he is off to port, and that goodbye SHALL be the last line of the scene. An outcome that lets the party stay or go on keeps its act last. The same with 1 player.

#### Scenario: Solo, the last word
- **GIVEN** a lone offline player whose check fails
- **WHEN** the scene is played to its end
- **THEN** the act of the return is read next to last and the goodbye is the last line
