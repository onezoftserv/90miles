# Spec Delta

## MODIFIED Requirements

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "el turbión se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. Fields the simulation does not read (cooking results at the time of this change) SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

#### Scenario: An item that never spoils
- **GIVEN** an item whose spoilage field is 0 or missing
- **WHEN** its card shows
- **THEN** there is no spoilage row

#### Scenario: A stack with freshness left
- **GIVEN** an item that keeps 240 s in a slot with 90 s left
- **WHEN** its card shows
- **THEN** an orange row says 90 s are left of 4 min

#### Scenario: The hat in the bag and on the head
- **GIVEN** a yarey hat in a slot, not worn
- **WHEN** its card shows
- **THEN** a dim row reads "Puesto: calor -30%, el turbión se lo lleva", and once the hat is worn the same row is plain

## ADDED Requirements

### Requirement: The strip marks worn gear
A strip slot holding a worn item SHALL show a small green mark, and the selected item's use verb SHALL read "Quitarse" for a worn item's Ponerse use. Both follow the host's state on a client. Solo alternative: none needed.

#### Scenario: Solo puts the fins on
- **GIVEN** 1 player, offline, with fins selected
- **WHEN** they use them
- **THEN** their slot shows the worn mark and the verb reads "Quitarse"

### Requirement: The player minds what the weather takes
When a weather is warned that would knock off something the local player wears, the player SHALL say so once ("Viene el turbión: o me quito el sombrero de yarey o se lo lleva el viento."); when the weather takes it they SHALL say that too ("¡Mi sombrero de yarey! Se lo llevó el turbión pa'l mar."). The lines go in a bubble only that player's peer sees, or on the notice row when the player cannot speak, never while a screen is over the run, and write nothing to the run. Solo alternative: none needed; the watch reads the local player.

#### Scenario: Solo warned and robbed by a squall
- **GIVEN** 1 player, offline, wearing the yarey hat
- **WHEN** a squall is warned, then falls
- **THEN** they say the warning once, and after the squall takes the hat they say it was taken

#### Scenario: A client hears it from its own player
- **GIVEN** a client whose player wears the yarey hat
- **WHEN** the host's sky warns a squall and it falls
- **THEN** the client's player says the warning and then the loss, and the hat is gone from the client's inventory
