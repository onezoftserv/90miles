## ADDED Requirements

### Requirement: A weapon's line names the key that hits
Ashore, the item line of a weapon SHALL name the key that hits ("[Espacio] Pegar", "[Space] Hit") for the device in use, after its use and before the give or drop key. At sea, where nobody swings, it does not. Solo the same.

#### Scenario: Solo, a weapon in hand
- **GIVEN** a solo player on an island with the machete in hand, on the keyboard
- **WHEN** the strip is drawn
- **THEN** the line reads "Machete · [Espacio] Pegar · [G] Soltar"

### Requirement: The crafting list says how long the work takes
The highlighted recipe's lines SHALL end, for work of 4 s or more, with how long it takes this player as they are now ("Toma 20 s", "Takes 20 s"): their tools, skill, wet hands and strength counted, as the work itself counts them. A fire or a rain catcher, built where the player stands, says it too; what is built in stages does not. Solo the same.

#### Scenario: Solo, rested and worn out
- **GIVEN** a solo player at the bench with "Torcer soga" highlighted
- **WHEN** they are rested, and then with no energy left
- **THEN** it says "Toma 20 s" and then "Toma 80 s"

#### Scenario: Solo, the first fire
- **GIVEN** a solo player at the bench whose list has just opened on "Fogata"
- **WHEN** they have no lighter, and then with one in the bag
- **THEN** it says "Toma 30 s" and then nothing about time

### Requirement: A long hold says its seconds
A prompt whose hold takes this player 4 s or more SHALL say them before the hold begins, rounded up, at the end of what it names ("[E] Armar Fogatica (12 s)"; in brackets already, "candado (suena, 8 s)"). They are the seconds the ring counts, tool and skill included, whoever sets them: the thing, a structure (a pot on the fire) or what is in the hand (a line, a net). They never cost the prompt one row more. A shorter hold says nothing. Solo the same.

#### Scenario: Solo, the fogatica
- **GIVEN** a solo player with driftwood and dry grass on clear sand
- **WHEN** the prompt offers the fogatica, and again with a lighter in the bag
- **THEN** it reads "[E] Armar Fogatica (12 s)" and then "[E] Armar Fogatica"

#### Scenario: Solo, the line in hand
- **GIVEN** a solo player with the fishing line in hand, standing by deep water
- **WHEN** the prompt offers to fish, and they hold interact
- **THEN** it reads "[E] Echar el cordel al agua (8 s)" and its ring fills over those seconds

### Requirement: Every window of rows names the keys that move it
The foot of every window whose rows are chosen with the arrows (a talk's choices, a trade, a set piece, a raft's locker) SHALL begin with those keys ("[↑/↓] Mover", "[↑/↓] Move"), as the crafting list's does, and fit its window in Spanish and English, at both sizes of letters and with every gamepad's names. The domino lock says what its arrows do on its own row. Solo the same.

#### Scenario: Solo, the first trade
- **GIVEN** exactly one player who has just met a trader
- **WHEN** the trade panel opens
- **THEN** its foot reads "[↑/↓] Mover  [E] Cambiar  [Esc] Salir"

## MODIFIED Requirements

### Requirement: Prompt placement
The prompt SHALL sit centred over its target at whole pixels, its bottom edge just above the target, or above the name tag when the target is a player. It is at most 240 px wide, plus a long hold's seconds, a longer line going on under itself, broken at its words, so no word of what a press does or costs is lost, and it stays inside x 4 to 636 and y 22 to 302 without covering the meters, the day phase, the teammate list, the secret-cay needle and note, or the strip and its lines. Solo the same.

#### Scenario: Over a downed teammate
- **GIVEN** a co-op player within 1 tile of a downed teammate whose name tag shows
- **WHEN** the prompt "[E] Arrastrar a Papo" is drawn
- **THEN** it sits above the tag and overlaps it nowhere

#### Scenario: At the edge of the view
- **GIVEN** a solo player at the island's west edge, where the camera stops, within 1 tile of driftwood near the view's left edge
- **WHEN** the prompt is drawn
- **THEN** its rect lies inside x 4 to 636 and y 22 to 302 and over no HUD panel

#### Scenario: Solo at the chair that ends the run
- **GIVEN** one offline player on the storm key at the family's open chair
- **WHEN** its prompt shows, in Spanish or English
- **THEN** every word of it reads, that it ends the journey included

#### Scenario: Solo at the lagoon
- **GIVEN** one offline player at the coast cay's lagoon
- **WHEN** the prompt shows
- **THEN** it reads "[E] Beber agua salobre", not the key alone

#### Scenario: Solo, a long hold with a long name
- **GIVEN** one offline player at the almendrón's shaft with nothing in hand, in English
- **WHEN** its prompt shows
- **THEN** its verb, what it names and its seconds stand on the row the first two take without them

### Requirement: Item card
While the card button (`item_card`) is held and the selected slot holds an item, the HUD SHALL show a card for that item: its picture in a slot of the strip's, and beside it its name and count and the weight of one unit, of the stack and the carry limit; then, under a thin rule, a tool's uses left; each of its uses with everything the use does (the loss of Calor of a cooling food included) and what the use asks for; what its capabilities let its holder do; its verbs as the tool in hand; what it adds to a fire; up to a data-set number of the things it goes into; how long it keeps when the item or its slot says so; what picking it up does; and what its tags draw. Releasing the button SHALL hide the card, unless it was a tap (under 0.35 s): then the card stays, the hint beside the strip saying "[V] Cerrar", until the button is pressed again, the player presses a key that acts, walks more than 24 px away, or a danger comes (a blow, a grip, a new alert on the notice row, a call at sea). With one press instead of holding chosen, the card stays until the next press, as it did. An empty slot has no card. The rows SHALL be built from the item's data and the game's tuning, never from text written per item, and every word SHALL exist in Spanish and English in `item_card_tuning.tres`.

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
- **WHEN** the button is released after a hold, or a screen or the pause menu takes the input
- **THEN** the card is hidden

#### Scenario: A use on a teammate, solo
- **GIVEN** exactly one player
- **WHEN** the card of an item with a use made on a teammate and another of the same kind on oneself shows
- **THEN** that use is not listed, and every other row is as in co-op

#### Scenario: A use for either, solo
- **GIVEN** exactly one player with aloe, whose one use works on a teammate or on oneself
- **WHEN** its card shows
- **THEN** the use is listed as one's own, with what it cures

#### Scenario: Solo, a tap
- **GIVEN** exactly one player with cocos in hand
- **WHEN** they tap the card button, read, and walk two steps
- **THEN** the card is on show from the tap until they walk away
