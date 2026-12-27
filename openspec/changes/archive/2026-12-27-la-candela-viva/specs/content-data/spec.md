## MODIFIED Requirements

### Requirement: A generator's words and switches
A generator's data SHALL also hold:
- `words`: the name its HUD text keys are made from (`start_<words>`, `<words>_no_fuel`, `stop_<words>`, `fix_<words>` for its prompts; `<words>_fuel_left`, `<words>_started`, `<words>_empty`, `<words>_cut`, `<words>_fixed` for its lines), `generator` by default (the resort's), `farol` for the buoy's lamp;
- `stoppable` (true by default): false burns till its fuel is gone and offers nothing while it burns;
- `fuel_in_hand` (false by default): true offers a start with a dry tank only to a player holding the fuel item in hand;
- `night_flag` (none by default): the run flag the host sets the first moment it burns in a lit phase;
- its look: `exhaust` (true by default: puffs while running, black smoke when cut), `lamp_offset` (where its lamp glows, from its cell's centre), `exhaust_at` (where its smoke leaves), and `engine` with `engine_at` (the part of its building's picture that shakes while it runs, and that part's corner; none by default).

The content check SHALL report a generator whose words name no start prompt or no empty line; one that can be stopped whose words name no stop prompt or no fuel-left line; one whose start is offered to a player with no fuel whose words name no needs-fuel prompt; and one an apagón can cut whose words name no fix prompt, cut line or fixed line. A generator with no apagón piece is valid. A running generator whose words have no fuel-left line names itself in its prompt by its label alone. Solo: data only.

#### Scenario: The lamp's words
- **GIVEN** the buoy mast's lamp data
- **WHEN** the content check runs
- **THEN** it reports nothing, and the lamp's start prompt reads from `start_farol`

#### Scenario: A lamp with no words
- **GIVEN** a generator whose words name no start prompt in the HUD text
- **WHEN** the content check runs
- **THEN** it reports the generator
