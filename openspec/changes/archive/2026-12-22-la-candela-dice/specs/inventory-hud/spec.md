## MODIFIED Requirements

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "la turbonada se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. An item that roasts SHALL have a row with the seconds it takes and what it becomes ("Candela 20 s: Pescado asado"), and one that dries a row with what the sun makes of it. Fields the simulation does not read SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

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
- **THEN** a dim row reads "Puesto: calor -30%, la turbonada se lo lleva", and once the hat is worn the same row is plain

#### Scenario: A raw fish, solo
- **GIVEN** exactly one player with a raw fish selected
- **WHEN** its card shows
- **THEN** it reads "Candela 20 s: Pescado asado" and "Tendido al sol: Pescao salao"
