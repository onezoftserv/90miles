## MODIFIED Requirements

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news ("Ánimo: Bajón"); a mark that lifts says nothing, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

#### Scenario: Solo label
- **GIVEN** one offline player's HUD
- **WHEN** morale is 40, then 10, then 100
- **THEN** the Ánimo row's label reads "Ánimo" each time, and the mark is "Bajón", "Hundío" and none

#### Scenario: Solo mark on the notice row
- **GIVEN** one offline player's run HUD, the notice row empty
- **WHEN** morale drops to 40
- **THEN** the notice row reads "Ánimo: Bajón" as news, and the Ánimo row still reads "Ánimo"

#### Scenario: Forced visions at rest
- **GIVEN** one offline player at morale 100 whose Ánimo row is hidden
- **WHEN** visions are forced
- **THEN** the row shows reading "Ánimo", the notice row reads "Ánimo: Visiones", and the window has gained that row and no other
