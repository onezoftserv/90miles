## MODIFIED Requirements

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
- **WHEN** the card of an item with a use made on a teammate and another of the same kind on oneself shows
- **THEN** that use is not listed, and every other row is as in co-op

#### Scenario: A use for either, solo
- **GIVEN** exactly one player with aloe, whose one use works on a teammate or on oneself
- **WHEN** its card shows
- **THEN** the use is listed as one's own, with what it cures

## ADDED Requirements

### Requirement: The card shows its words whole
The item's description SHALL take the rows the card's other rows leave, up to the tuning's limits, and every shipped item's card SHALL show whole in Spanish and English. A line wider than the card SHALL break at its words, indented, and only a single word wider than a row is cut. When there is no room, the description gives way first.

#### Scenario: Solo, an unknown fruit
- **GIVEN** exactly one player, offline, holding a fruit nobody has named
- **WHEN** its card shows
- **THEN** the note reads "Ni idea de qué es: comida o veneno" whole, on two rows

#### Scenario: No room
- **GIVEN** a card whose numbers fill every row
- **WHEN** it is built
- **THEN** the numbers show and the description does not
