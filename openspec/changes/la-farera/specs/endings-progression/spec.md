## ADDED Requirements

### Requirement: Caridad in the ending
Every ending scene SHALL give Caridad a line among its credits while the run flag `caridad_lamp` is set, whether or not anyone met her this run: in *Todos* she puts the lamp out at dawn because the whole raft passed; in *Los que llegamos* she leaves it burning in case someone is still out; in *Solo* she watches one light cross; in *Devuelto* she lights it again the next night; in *El Niño* she tells the lamp a child passed. Her credits line comes before El Chino's narration in *Todos* (NPCs fill a slot in id order). While `caridad_carta` is also set, the scenes of a landing SHALL add the letter's line after hers: read aloud at Octavio's grave when `caridad_verdad` is set, kept by a neighbour of the house where he lived otherwise; *Devuelto* says the letter came back dry in its plastic. Without `caridad_lamp` no line of hers shows. Solo: the same lines; *Solo* is the scene a lone survivor gets.

#### Scenario: Todos with the lamp lit
- **GIVEN** a run that ends in *Todos* with `caridad_lamp` set and El Chino arrived
- **WHEN** the scene's pages are built
- **THEN** Caridad's *Todos* line is a page of the credits, before El Chino's

#### Scenario: Never met, still there
- **GIVEN** one offline player whose run ends in *Solo* with `caridad_lamp` set and no companion
- **WHEN** the scene's pages are built
- **THEN** Caridad's *Solo* line is one of the pages

#### Scenario: The letter, told or not
- **GIVEN** a run that ends in *Los que llegamos* with `caridad_lamp` and `caridad_carta` set
- **WHEN** the scene's pages are built, once with `caridad_verdad` set and once without
- **THEN** the first has the grave's letter line after her line, and the second the neighbour's

#### Scenario: No lamp, no Caridad
- **GIVEN** a run that ends in *Devuelto* without `caridad_lamp`
- **WHEN** the scene's pages are built
- **THEN** no page is Caridad's
