## ADDED Requirements

### Requirement: The dark lighthouse in the ending
While `faro_prendido` is set, an ending's credits SHALL say that the lamp burned with nobody to tend it: one line for the four landings, one for *Devuelto*. While `caridad_carta_hallada` is set they SHALL say where the letter went, with or without the lamp: laid on Octavio's grave in a landing, back in Cuba in *Devuelto*. None of the lines of "Caridad in the ending" shows for these two flags. Solo: the same lines.

#### Scenario: Solo lands with both
- **GIVEN** one offline player whose run ends in *Solo* with `faro_prendido` and `caridad_carta_hallada` set
- **WHEN** the scene's pages are built
- **THEN** the unkept lamp's line and the found letter's line are pages of it, and no line has Caridad doing anything

#### Scenario: Returned
- **GIVEN** a run that ends in *Devuelto* with both flags set
- **WHEN** the scene's pages are built
- **THEN** *Devuelto*'s own two lines show, and the landings' do not
