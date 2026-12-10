# Spec Delta

## ADDED Requirements

### Requirement: Item card
While the card button (`item_card`) is held and the selected slot holds an item, the HUD SHALL show a card for that item: its name and count; the weight of one unit, of the stack and the carry limit; a tool's uses left; each of its uses with everything the use does (the loss of Calor of a cooling food included) and what the use asks for; what its capabilities let its holder do; its verbs as the tool in hand; what it adds to a fire; up to a data-set number of the things it goes into; how long it keeps when the item or its slot says so; what picking it up does; and what its tags draw. Releasing the button SHALL hide the card. An empty slot has no card. The rows SHALL be built from the item's data and the game's tuning, never from text written per item, and every word SHALL exist in Spanish and English in `item_card_tuning.tres`.

#### Scenario: A stack of cocos
- **GIVEN** one offline player with 3 cocos in the selected slot
- **WHEN** they hold the card button
- **THEN** the card reads "Coco x3", the weight of one, of the three and the limit of 30, and a drink row with "Sed +15" and "Calor -20" that says it asks for something to open the coconut

#### Scenario: A tool in hand
- **GIVEN** a machete with 12 of its uses left
- **WHEN** its card shows
- **THEN** it says how many uses are left, what the machete is good for, and that in the hand it knocks coconuts down and harvests faster

#### Scenario: Letting go
- **GIVEN** a card on show
- **WHEN** the button is released, or a screen or the pause menu takes the input
- **THEN** the card is hidden

#### Scenario: A use on a teammate, solo
- **GIVEN** exactly one player
- **WHEN** the card of an item with a use made on a teammate shows
- **THEN** that use is not listed, and every other row is as in co-op

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. Fields the simulation does not read (worn slots, passive modifiers, cooking results at the time of this change) SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

#### Scenario: An item that never spoils
- **GIVEN** an item whose spoilage field is 0 or missing
- **WHEN** its card shows
- **THEN** there is no spoilage row

#### Scenario: A stack with freshness left
- **GIVEN** an item that keeps 240 s in a slot with 90 s left
- **WHEN** its card shows
- **THEN** an orange row says 90 s are left of 4 min

### Requirement: The card fits the HUD
The card SHALL be a HUD window of the window kit, centred above the notice row, inside the 640×360 view at any number of rows up to its limit, and SHALL NOT overlap the meters window, the clock, the notice row, the item line or the slots. The interact prompt SHALL keep clear of it as of any HUD window. While the selected slot holds an item, a hint beside the strip SHALL name the card button for the last device used. The card SHALL NOT change the inventory, the meters or anything the host owns.

#### Scenario: The tallest card
- **GIVEN** a card with the most rows the tuning allows
- **WHEN** it is placed
- **THEN** its rect is inside the view and touches none of the meters window, the clock, the notice row, the item line or the slots

#### Scenario: The hint follows the device
- **GIVEN** a selected slot that holds an item
- **WHEN** the last device used is the keyboard
- **THEN** the hint reads "[V] Ficha" with the key the action is bound to
