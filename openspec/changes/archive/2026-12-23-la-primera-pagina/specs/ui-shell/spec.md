## MODIFIED Requirements

### Requirement: Ánimo mark
The meters window's Ánimo row SHALL keep the label "Ánimo" whatever the shown player's state, adding no row. The shown player's mark is the tier's word below the resting tier ("Bajón", "Hundío"; "Low", "Sunk" in English), "Visiones" ("Visions") while visions are forced at a tier that has none of its own, or the mourning word while a death holds Ánimo under its ceiling, and none otherwise; the words come from `animo_tuning.tres` and `duelo_tuning.tres`. When the local player's own mark comes or changes to another word, the notice row SHALL say it once as news ("Ánimo: Bajón"); for forced visions, which the sun, a mushroom or the rum bring with Ánimo as high as it goes, it says what they do instead ("'Tás viendo visiones: no to' lo que ves 'tá ahí."); a mark that lifts says nothing, and a watched teammate's mark is not said. The row SHALL show while that player is hallucinating even when morale is at rest. A solo player's HUD shows the same.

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
- **THEN** the row shows reading "Ánimo", the notice row reads "'Tás viendo visiones: no to' lo que ves 'tá ahí.", and the window has gained that row and no other

### Requirement: Leaving a run for later
"Guardar y salir" SHALL ask first, saying where the run goes on and what is lost, with "Cancelar" focused. Confirming keeps the run and shows the title. While anybody in the run is at sea, caught or fallen, the menu SHALL say why not and ask nothing; at sea it adds that on land it can be done ("En alta mar no hay dónde parar. En tierra sí."). When the file can't be written the run SHALL go on and a notice say so.

#### Scenario: Solo leaves
- **GIVEN** a solo run, offline, with exactly 1 player on an island
- **WHEN** they pick "Guardar y salir" twice
- **THEN** the title shows with "Seguir el viaje" focused

#### Scenario: At sea
- **GIVEN** a solo player crossing on a raft
- **WHEN** they pick "Guardar y salir"
- **THEN** the menu says there is nowhere to stop on the open sea, that on land there is, and stays open

#### Scenario: A teammate down
- **GIVEN** a host with a client whose player lies downed
- **WHEN** the host picks "Guardar y salir"
- **THEN** the menu says somebody is down and stays open
