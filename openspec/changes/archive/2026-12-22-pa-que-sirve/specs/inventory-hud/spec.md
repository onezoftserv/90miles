## ADDED Requirements

### Requirement: What raft work does
The raft's work list SHALL show, for the highlighted mend, fitting or tie, what it brings to the raft in lines of their own before what it asks for, read from the recipe's own numbers. A mend that would pass the raft's maximum says how much of it would be of use. A new fitting that uses existing stats needs no script change. The same with exactly 1 player, offline.

#### Scenario: Solo, a fitting
- **GIVEN** one offline player at the work list of a beached raft
- **WHEN** they highlight the defensas
- **THEN** the first line under the rows reads "Golpes de piedra: -25%", and what they cost follows

#### Scenario: Solo, a mend that is too much
- **GIVEN** one offline player at a raft at 83 of 100
- **WHEN** they highlight the mend
- **THEN** its line reads "Balsa +35 (+17 útil)"

### Requirement: Raft work done is said
When a mend, a fitting or the tie is finished, every peer SHALL say so on its notice row, with the integrity it added when it added any, and show the puff of a finished build. A tie finished after the storm came in says nothing. Alone, the one player sees both.

#### Scenario: Solo, the mend is done
- **GIVEN** one offline player mending a raft at 83 of 100
- **WHEN** the work is finished
- **THEN** the raft is at 100 and the notice row reads "Listo: Remiendo (Balsa +17)"

### Requirement: A launch says what work it loses
While a raft that can launch has an unfinished job with work done on it, its launch prompt SHALL say that the work would be lost. It never refuses the launch. A job with only materials in it adds no line, because they come back. The same with exactly 1 player, offline.

#### Scenario: Solo, half a mend
- **GIVEN** one offline player whose raft at 48 of 100 has a mend half worked
- **WHEN** they stand at the launch
- **THEN** the prompt adds "El arreglo a medias se pierde."
