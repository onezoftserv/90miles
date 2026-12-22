## MODIFIED Requirements

### Requirement: Workbench crafting list
Pressing interact when this peer's candidate is a workbench SHALL open the crafting list at the left edge, above the strip's lines (4,154 to 288,302; with large letters 304 px wide, up from y 290), clear of the meters and the centre; it does not pause and sends no craft request. The opening press reaches the host as an ordinary interact on the bench and changes nothing there. The list closes when the player leaves the bench's reach (1 tile and the slack), presses pause, has a choice sent, goes down, or a screen opens. Solo the same.

#### Scenario: Open and walk away
- **GIVEN** a solo player within 1 tile of the hut's workbench
- **WHEN** they press E and then walk 2 tiles away
- **THEN** the list opens on the press and closes when they leave reach, and the clock kept running

### Requirement: Crafting list contents
The list SHALL have two columns, the names at the left and the highlighted recipe's own at the right, past a thin rule. The names SHALL show every known workbench recipe and every known build-site recipe whose output is a structure, sorted by each recipe's list order from its recipe file (lower first), within one order what the player can make as the list opens first, and then by Spanish name; nothing changes place while it is open. The structures a new player needs first carry the lowest orders (the fire, the rain catcher, then the two ropes the raft needs), so the list opens with "Fogata" highlighted however many item recipes the bench offers; a recipe that sets no order sorts after them. The highlighted row lies on a blue bar. Its recipe's column opens with the picture and name of what it makes and lists each input and tag as carried/needed by name, each required tool as "Con qué <tool phrase>" and an optional speed-up tool as "Más rápido con: <tool>", the first item by Spanish name that has the capability. Each of these stands beside its picture in a slot of the strip's, lit for what is carried and dark for what is short, and a line with no picture stands under the others' words. The picture and name on top are left out where the lines need their room. Anything carried fewer times than needed is dimmed; the speed-up tool never is. An item recipe whose name is not that of what it makes ends with "Sale: <count> <item>". While recipes lie above or below the rows on show, the first or last row carries how many at its right end ("↑ 2", "↓ 5"). A workbench recipe missing anything is dimmed; a build-site row never is. The panel's last line names the keys that move the highlight and make the recipe, for the device in use ("[↑/↓] Mover  [E] Hacer"). Every recipe the lists offer SHALL have a picture, and its column SHALL fit whole in Spanish and English at both sizes of letters. Solo the same.

#### Scenario: The sandbar's list
- **GIVEN** a solo player at the hut's workbench carrying 3 driftwood and no tinder
- **WHEN** the list opens
- **THEN** it reads "Fogata", "Recogedor de lluvia", "Torcer soga", "Trenzar trapos" and after them the item recipes by Spanish name, and with "Fogata" highlighted it shows "3/3 Madera de la costa", a dimmed "0/1 Yesca" and "Más rápido con: Fosforera", and the "Fogata" row itself is not dimmed

#### Scenario: Partly carried
- **GIVEN** the same player carrying 2 driftwood instead
- **WHEN** "Fogata" is highlighted
- **THEN** "2/3 Madera de la costa" is dimmed

#### Scenario: A new item recipe never displaces the fire
- **GIVEN** a solo player at the hut's workbench and a known workbench recipe named "Anzuelo" that sets no list order
- **WHEN** the list opens
- **THEN** "Fogata" is the first row and highlighted, and "Anzuelo" comes after "Trenzar trapos"

#### Scenario: Long rows
- **GIVEN** a row longer than the names' column
- **WHEN** the list draws it
- **THEN** it ends in "…" and stays on one line

#### Scenario: A new recipe file
- **WHEN** a writer adds a workbench recipe `.tres`
- **THEN** the list shows it with no script change

#### Scenario: Solo, what can be made now
- **GIVEN** a solo player carrying one driftwood, one cloth and one dry grass
- **WHEN** the list opens
- **THEN** "Mechón" is the first row after the two ropes, and "Torcer soga" highlighted shows "Sale: 1 Soga"

### Requirement: Raft work list
Pressing interact at a built raft's work point with no job open SHALL open the raft's list where the crafting list opens: the raft's state line (and its fittings' lines in quiet gray when it has any) across both columns, then every known mend and fitting recipe by Spanish name, the mend first and highlighted while the raft is under its maximum, with carried/needed counts as on the workbench list. A row the raft cannot take now (at its maximum, a fitting it has) is dimmed, and choosing it shows a Spanish reason and sends nothing; another starts that job. Solo the same.

#### Scenario: Solo opens the raft's list on the coast cay
- **GIVEN** a solo player at the work point of a beached raft at 48 of 100 with no fittings, carrying 4 nails, 1 driftwood and 1 rope
- **WHEN** they press E
- **THEN** the list's head reads "Balsa 48/100", the mend is its first row and highlighted, "Clavazón", "Defensas" and "Toldo" follow in that order, and with "Clavazón" highlighted it shows "4/4 Clavos"

#### Scenario: A whole raft refuses a mend
- **GIVEN** a solo player at the work point of a raft at 100 of 100
- **WHEN** they choose "Remiendo"
- **THEN** "La balsa está entera." shows, nothing is sent and the list stays open

#### Scenario: A fitting it already has
- **GIVEN** a solo player at the work point of a raft with a toldo
- **WHEN** they choose "Toldo"
- **THEN** "La balsa ya lo tiene." shows, nothing is sent and the list stays open

#### Scenario: A client starts a mend
- **GIVEN** a host and a client, the client's player at the work point of a beached raft at 50 of 100
- **WHEN** the client chooses "Remiendo"
- **THEN** the host opens the mend on the raft and both peers show it

### Requirement: Rows stay put under the pointer
The crafting list and the raft's list SHALL show what the highlighted recipe asks for in a column of its own, so moving the highlight (by the pointer, the keys or the wheel) never moves a row that is on show and every line of the panel over the keys can hold a name; a highlight on a row out of the panel still scrolls it into view. Solo the same.

#### Scenario: Pointing at a longer recipe
- **GIVEN** a solo player at the hut's workbench, with one listed recipe that has five detail lines and the rest fewer
- **WHEN** the pointer moves onto each row on show, bottom first
- **THEN** each row it points at is highlighted and stays under the pointer, no row moves, and with the long recipe highlighted all five of its lines show

### Requirement: Key labels follow the device
Every key the HUD shows SHALL be read from the input map for the device the local player used last: keyboard and mouse ("[E]", "[F]") or gamepad ("[A]", "[X]"). A gamepad counts as used on a button press or a stick or trigger pushed past its action's deadzone; a key press or a mouse button switches back. Keys read as the player's keyboard layout prints them, Escape as "Esc" and the arrow keys as their arrows. Solo the same.

#### Scenario: Picking up a gamepad
- **GIVEN** a solo player whose prompt reads "[E] Recoger Coco"
- **WHEN** they press a gamepad button
- **THEN** the prompt reads "[A] Recoger Coco" and the selected item's line shows "[X]"

#### Scenario: A drifting stick
- **GIVEN** a solo player on the keyboard with a gamepad plugged in whose left stick rests at 0.1
- **WHEN** the HUD is drawn
- **THEN** the labels stay "[E]" and "[F]"

### Requirement: Item card
While the card button (`item_card`) is held and the selected slot holds an item, the HUD SHALL show a card for that item: its picture in a slot of the strip's, and beside it its name and count and the weight of one unit, of the stack and the carry limit; then, under a thin rule, a tool's uses left; each of its uses with everything the use does (the loss of Calor of a cooling food included) and what the use asks for; what its capabilities let its holder do; its verbs as the tool in hand; what it adds to a fire; up to a data-set number of the things it goes into; how long it keeps when the item or its slot says so; what picking it up does; and what its tags draw. Releasing the button SHALL hide the card. An empty slot has no card. The rows SHALL be built from the item's data and the game's tuning, never from text written per item, and every word SHALL exist in Spanish and English in `item_card_tuning.tres`.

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

### Requirement: The raft's prompt shows its state
A built raft's launch prompt SHALL add a line with its integrity and maximum as this peer has them ("Balsa 90/120"), then, when it has fittings, their Spanish names in fitted order, whole, on two lines at most; names that do not fit become a count ("+4"). The raft's list shows the same lines at its head. These lines are in quiet gray, and what to do and what to mind stay in white. Below half its maximum it adds the raft's warning line, which never refuses a launch. Solo the same.

#### Scenario: Solo at a worn raft
- **GIVEN** a solo player beside the coast cay's beached raft at 48 of 100 with no fittings
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa", its lines read "Balsa 48/100" and the raft's warning line, and holding E for 1 s still launches the raft

#### Scenario: A fitted raft
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón and a toldo
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Toldo", and no warning line shows

#### Scenario: Four fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo and the tarp sail
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120" and "Clavazón · Defensas · Toldo · Vela de lona"

#### Scenario: Five fittings wrap whole
- **GIVEN** a solo player beside a beached raft at 90 of 120 with the clavazón, the defensas, a toldo, the tarp sail and the lantern
- **WHEN** the HUD is drawn
- **THEN** its lines read "Balsa 90/120", "Clavazón · Defensas · Toldo · Vela de lona" and "Farol"

#### Scenario: Nine fittings end on a count
- **GIVEN** the same raft with all nine fittings, the locker first
- **WHEN** the HUD is drawn or the raft's list opens
- **THEN** the fittings read "Cajón · Clavazón · Defensas · Farol" and "Fogón de lata · Relleno de goma · +3"

### Requirement: The card shows its words whole
The item's description SHALL take the rows the card's other rows leave, up to the tuning's limits, in quiet gray, and every shipped item's card SHALL show whole in Spanish and English. A line wider than the card SHALL break at its words, indented, and only a single word wider than a row is cut. When there is no room, the description gives way first.

#### Scenario: Solo, an unknown fruit
- **GIVEN** exactly one player, offline, holding a fruit nobody has named
- **WHEN** its card shows
- **THEN** the note reads "Ni idea de qué es: comida o veneno" whole

#### Scenario: No room
- **GIVEN** a card whose numbers fill every row
- **WHEN** it is built
- **THEN** the numbers show and the description does not
