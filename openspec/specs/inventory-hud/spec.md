# inventory-hud Specification

## Purpose
What the local player sees and presses to manage what they carry during a run: the inventory strip and its selection, using the selected item, the workbench crafting list, the interact prompt with its hold ring, and the crouch and hidden cues, on keyboard, mouse and gamepad, solo and co-op.

## Requirements

### Requirement: Inventory strip
During a run the HUD SHALL show the local player's inventory as one row of 26×26 px slots, one per inventory slot (12, and those that worn gear adds: 14 with the military belt, crafting-inventory "Gear that adds slots"), 2 px apart, centred in the bottom band of the 640×360 view with a 4 px bottom margin, on one thin dark window, each slot that holds something a lit, recessed well and each free slot a dark hollow with a thin frame. Slots are numbered from 1 on screen: screen slot n is inventory slot n − 1. The selected item's line and the refusal line sit above the row and the weight to its right, all on thin HUD windows as wide as their words, clear of the meters, the day phase, the teammate list and the centre.

#### Scenario: Solo strip at 640×360
- **GIVEN** a solo run on the sandbar
- **WHEN** the HUD is drawn
- **THEN** 12 slots of 26×26 px sit in one row from x 153 to 487 and y 330 to 356, inside the view and overlapping neither the meters panel nor the day phase

#### Scenario: Co-op strip beside the teammates
- **GIVEN** a host with one client
- **WHEN** each peer draws its HUD
- **THEN** each shows its own player's strip in the bottom band and its teammate list top-right, and the two do not overlap

#### Scenario: Screen slot 1 is inventory slot 0
- **GIVEN** a solo player with an empty inventory next to a coconut
- **WHEN** they pick it up
- **THEN** inventory slot 0 holds it and the strip draws it in screen slot 1, the slot key 1 selects

#### Scenario: The strip's window
- **GIVEN** a solo run, offline, with exactly 1 player on the sandbar
- **WHEN** the HUD is drawn
- **THEN** the strip's window lies inside y 329 to 358, below the selected item's line and left of the weight, and every slot keeps its 26×26 rect, lit when it holds something and dark when it is free

### Requirement: Slot contents
Each slot SHALL show its item's 16×16 icon with its top-left at (5,4) or, while it has none, the first three letters of its Spanish name. Bottom-right, in small 3×5 digits outlined in dark, it shows a stack's count above 1 or the uses left of an item with more than 1 use, in orange on the last use. A slot whose item has a use that the use button would refuse right now is dimmed, never hidden. Top-left, on the selected slot only and while the last device used is the keyboard, it shows the slot's key in the same digits. No digit pixel lies inside the icon's square. With "Grande" the picture's top-left is at (2,1), the count is drawn in the same digits at twice their size with their last pixel at (23,23), over the picture's lower right corner, and the key stays small over its upper left one. A slot is lit sea blue while it holds something and dark while it is free, told apart by lightness and not by hue alone. The selected slot has a sun-yellow ring with an orange inner ring, lit or dark. The weight reads "Peso <carried>/<limit>" with a decimal comma. Solo the same.

#### Scenario: A stack, a tool and an empty slot
- **GIVEN** a solo player on the keyboard holding 3 coco in screen slot 1, which is selected, and a knife with 39 uses left in screen slot 2, with screen slot 3 empty
- **WHEN** the strip is drawn
- **THEN** slot 1 shows the coconut's icon with 3 bottom-right and "1" top-left, slot 2 shows the knife's icon with 39 and no key, slot 3 is dark and shows nothing, and the weight reads "Peso 2,5/30"

#### Scenario: No slot keys on a gamepad
- **GIVEN** the same player after pressing a gamepad button
- **WHEN** the strip is drawn
- **THEN** no slot shows a key

#### Scenario: The key follows the selection
- **GIVEN** a solo player, offline, on the keyboard with screen slot 1 selected
- **WHEN** they press 4
- **THEN** screen slot 4 shows "4" top-left and no other slot shows a key

#### Scenario: Digits clear of the icon
- **GIVEN** a solo player, offline, with "Normal" letters, on the keyboard holding a full stack of 40 in the selected slot
- **WHEN** the strip is drawn
- **THEN** neither the count's nor the key's digit pixels lie inside the icon's 16×16 square, and the icon's black outline stands at 5:1 or more against the well

#### Scenario: A stack with large letters
- **GIVEN** a solo player, offline, with "Grande", holding a full stack of 40
- **WHEN** the strip is drawn
- **THEN** the 40 is twice as large as with "Normal", inside the slot, and most of the picture is still seen

#### Scenario: The last use
- **GIVEN** a solo player, offline, holding a knife with 1 use left and a lighter with 20
- **WHEN** the strip is drawn
- **THEN** the knife's slot shows "1" in orange bottom-right and the lighter's shows "20" in cream

#### Scenario: Refused now, dimmed
- **GIVEN** a solo player, offline, on the raft crossing, holding a rain cup and driftwood
- **WHEN** the strip is drawn
- **THEN** the rain cup's slot is dimmed with its icon still shown, and the driftwood's slot, which has no use, is not dimmed

#### Scenario: A blade makes the coconut usable
- **GIVEN** a solo player, offline, with thirst 50, holding a coconut and nothing that opens coconuts, its slot dimmed
- **WHEN** they pick up a knife
- **THEN** the coconut's slot is no longer dimmed

### Requirement: The selected item's line
The line above the strip SHALL read the selected item's Spanish name and, when it has a use, the use key and verb, with the teammate's name when the use goes to one. The line's window is as wide as its words, over the strip's middle. A line longer than the strip's 334 px, less the window's margins, is shortened by cutting the teammate's name first, then the item's name, each cut ending in "…", and never wraps onto the strip. Solo the same.

#### Scenario: Name, key and verb
- **GIVEN** a solo player on the keyboard with screen slot 1 selected and holding coco
- **WHEN** the strip is drawn
- **THEN** the line reads "Coco · [F] Beber · [G] Soltar" (suelta-algo); with driftwood selected it reads "Madera de la costa · [G] Soltar"

#### Scenario: The longest line
- **GIVEN** a co-op player with a rain cup selected, 0.5 tiles from a downed teammate whose name has 16 characters
- **WHEN** the strip is drawn
- **THEN** the line fits in 41 characters on one line, keeps "Vaso de agua de lluvia · [F] Beber:" whole and ends the teammate's cut name with "…"

### Requirement: Strip follows the host
The strip SHALL show the inventory the host holds for the local player and redraw each time it reaches this peer; it never changes the inventory itself. A solo player's strip changes on the frame their inventory does. A player who rejoins and takes back their body gets that body's strip, prompt and use button. While the local player has left the island and is out of play, the strip, its lines and the prompt are hidden; in solo the run then ends.

#### Scenario: A client's strip after a pick-up
- **GIVEN** a host and a client whose player stands next to driftwood
- **WHEN** the client presses interact and the host's inventory state for that player arrives
- **THEN** the client's strip shows 1 driftwood in screen slot 1, and before it arrives the client's strip is unchanged

#### Scenario: Solo pick-up shows at once
- **GIVEN** a solo player with an empty inventory next to a coconut on the ground
- **WHEN** they press interact
- **THEN** screen slot 1 shows the coconut on the same frame

#### Scenario: A gull takes the coconut
- **GIVEN** a solo player holding one coconut and nothing else that is food, within a gull's reach
- **WHEN** the gull steals it
- **THEN** that slot is empty on the same frame and stays selected if it was

#### Scenario: A rejoined client
- **GIVEN** a client holding driftwood that drops and joins again within 90 s with the same identity
- **WHEN** it takes back its body
- **THEN** its strip shows the driftwood, its prompt follows that body and its use button acts for it

#### Scenario: Gone by raft
- **GIVEN** a co-op player whose raft has arrived while a teammate stays on the island
- **WHEN** their HUD is drawn
- **THEN** it shows no strip and no prompt

### Requirement: Selecting a slot with the keyboard and mouse
The number row SHALL select screen slots by key position: 1 to 9 pick slots 1 to 9, 0 slot 10, - slot 11 and = slot 12. The mouse wheel, wherever the pointer is, moves the selection to the next (down) or previous (up) slot that holds an item, wrapping round; with every slot empty it stays. A left click on a slot selects it. The selection belongs to this peer, is never sent to the host, and stays on its slot when that slot empties. Solo the same.

#### Scenario: Number keys
- **GIVEN** a solo player with screen slot 1 selected
- **WHEN** they press 0
- **THEN** screen slot 10 is selected, even if it is empty

#### Scenario: Wheel skips empty slots
- **GIVEN** a solo player holding items in screen slots 1 and 4 only, with slot 1 selected
- **WHEN** they roll the wheel down once, then once more
- **THEN** slot 4 is selected, then slot 1 again

#### Scenario: Wheel over the strip
- **GIVEN** the same player with the pointer resting over the strip
- **WHEN** they roll the wheel down
- **THEN** the selection moves exactly as it does with the pointer over the world

#### Scenario: The last coconut
- **GIVEN** a solo player with screen slot 2 selected holding their only coconut and a knife
- **WHEN** they drink the coconut
- **THEN** slot 2 is empty and still selected

### Requirement: Selecting a slot with a gamepad
On a gamepad, D-pad right and left SHALL move the selection to the next and previous slot that holds an item, wrapping round, as the mouse wheel does, so every slot that holds an item is reachable without a keyboard. Solo the same.

#### Scenario: D-pad cycling
- **GIVEN** a solo player on a gamepad holding items in screen slots 2, 5 and 9, with slot 9 selected
- **WHEN** they press D-pad right
- **THEN** slot 2 is selected

### Requirement: Selection is not holding
The selection SHALL never change what a creature counts as the item a player holds, nor which items a recipe, a use or a theft reads: held food stays the first food slot (creatures-ai), whichever slot is selected, and a tool a recipe or a use asks for works from any slot. The selection decides one thing beyond the use button: the item in the selected slot is the tool in hand for the interact verb (player-movement "The tool in hand"). Solo the same.

#### Scenario: A gull and a selected knife
- **GIVEN** a solo player holding a coconut in screen slot 3 and a knife in screen slot 1, with slot 1 selected
- **WHEN** a gull swoops on held food
- **THEN** it takes the coconut, exactly as it would with slot 3 selected

#### Scenario: Solo, the selection is the hand
- **GIVEN** one offline player carrying a coconut and a machete
- **WHEN** they select the machete, and then the coconut
- **THEN** the machete is in hand after the first and the coconut after the second, on the next frame the strip shows

### Requirement: Using the selected item
The use button (F, gamepad X) SHALL use the selected slot's item: holding it for that use's time (`time_s`; at 0 the press is enough) asks the host to apply the use. Letting go earlier, changing the selection, the slot's item changing or the player going down cancels it, and nothing is sent. A ring on the selected slot shows the hold. The host applies the use and the strip shows the result when the inventory arrives. In solo the player is their own host.

#### Scenario: Solo drinks a coconut
- **GIVEN** a solo player with thirst 50 holding a knife and a coconut, the coconut selected
- **WHEN** they hold F for 2 s
- **THEN** thirst is 65, hunger is 5 higher, the coconut is gone and the knife has one use less

#### Scenario: Letting go early
- **GIVEN** a solo player holding a knife and a coconut, the coconut selected
- **WHEN** they hold F for 1.5 s and let go
- **THEN** nothing is used, and holding again starts from 0 s

#### Scenario: A client drinks through the host
- **GIVEN** a host and a client whose player holds a rain cup, selected, with thirst 50
- **WHEN** the client holds F for 1 s
- **THEN** the host sets that player's thirst to 75 and removes the cup, and the client's strip then shows the slot empty

### Requirement: Which use the button picks
The use button SHALL send the item's first use, on the player themself, with three exceptions read from the item's data: during a solo last stand, or downed with nobody left standing (survival-meters "Nobody left standing"), it sends the item's first use that revives; in co-op, when a teammate who is downed and not dead is within 1 tile and the item has a use that revives others, it sends that use on the nearest such teammate, and the selected item's line adds their name ("[F] Beber: Papo"); and when a condition of the first use does not hold (no blade for a coconut), it sends the item's first later use on oneself that would go through now (the coconut cracked on a rock), with that use's own hold time and effect line. When no later use would go through, the first use stays the plan, so the refusal still names what is missing. When the use it needs does not exist the item counts as having no use. When a player comes to lie on the ground with nobody who could help, on land, the strip SHALL select once the first slot whose item would stand them up now, unless the selected one would.

#### Scenario: Solo last stand
- **GIVEN** a solo player in a last stand holding a rain cup, selected
- **WHEN** they hold F for 1 s
- **THEN** they stand at 30 health and the cup is gone

#### Scenario: Reviving a teammate
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a downed teammate
- **WHEN** they hold F for 1 s
- **THEN** the teammate stands at 30 health with thirst 25 higher and the cup is gone; with no downed teammate in reach the player drinks it instead

#### Scenario: Solo coconut with no knife
- **GIVEN** a solo player at thirst 40 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's third use (crack it, 6 s) on the player themself, and not refused

#### Scenario: Solo coconut with no knife and no thirst
- **GIVEN** a solo player at thirst 100 holding a coconut and no blade, the coconut selected
- **WHEN** the plan is read
- **THEN** it is the coconut's first use, refused for the missing blade

#### Scenario: A dead teammate is skipped
- **GIVEN** a co-op player holding a rain cup, selected, 0.5 tiles from a dead teammate and 3 tiles from anyone downed
- **WHEN** they hold F for 1 s
- **THEN** they drink it themself

#### Scenario: The hand goes to the cup
- **GIVEN** a solo player, offline, with driftwood selected and a rain cup in the third slot
- **WHEN** their last stand begins
- **THEN** the third slot is selected, so the use button stands them up; if they pick another slot after that, it stays picked

#### Scenario: A friend stands, the hand stays
- **GIVEN** a downed co-op player with a rain cup and a teammate standing
- **THEN** the selected slot does not change and their own cup is refused

### Requirement: Refused uses
Before sending, the HUD SHALL check the use against the state this peer sees, by the rules the host applies, and on failure show a reason for 2 s, and 0.05 s more for each glyph past 30, above the selected item's line and send nothing. Reasons: an empty slot, no use, down with somebody standing who could help, on a crossing, a target out of reach or not usable, a failed condition (naming the missing tool), and a light that would go nowhere (a flare that would fall in the water or be one too many, a lamp set down in the water). A slot dimmed because its light would go nowhere brightens as soon as the player stands or faces where it would. The host still decides and, where its state differs, refuses and changes nothing. Solo the same.

#### Scenario: No blade for the coconut
- **GIVEN** a solo player at thirst 100 holding a coconut and no item that opens coconuts, the coconut selected
- **WHEN** they press F
- **THEN** "Te falta con qué abrir el coco." shows, nothing is sent and the coconut stays

#### Scenario: Empty slot
- **GIVEN** a solo player with an empty slot selected
- **WHEN** they press F
- **THEN** "No tienes na' ahí." shows and nothing is sent

#### Scenario: On the crossing
- **GIVEN** a solo player on the raft crossing holding a rain cup, selected
- **WHEN** the strip is drawn and they press F
- **THEN** the selected item's line shows no "[F]", "En plena travesía no se puede." shows, nothing is sent and the cup stays

#### Scenario: Forged use
- **GIVEN** a client that sends a use for a slot it has nothing in
- **WHEN** the host receives it
- **THEN** nothing changes

#### Scenario: A long reason alone
- **GIVEN** a solo player told a reason of 80 glyphs
- **WHEN** 3 s pass
- **THEN** it still shows, and an alert that waited took its place no later than 2 s in, had there been one

#### Scenario: Solo, a flare from the water to the sand
- **GIVEN** one offline player swimming, facing the open sea, with a flare and a chismosa in the bag, both slots dimmed
- **WHEN** they come ashore
- **THEN** neither slot is dimmed, though nothing in the bag or the meters changed

### Requirement: Workbench crafting list
Pressing interact when this peer's candidate is a workbench SHALL open the crafting list at the left edge, above the strip's lines (4,154 to 288,302; with large letters 304 px wide, up from y 290), clear of the meters and the centre; it does not pause and sends no craft request. The opening press reaches the host as an ordinary interact on the bench and changes nothing there. The list closes when the player leaves the bench's reach (1 tile and the slack), presses pause, has a choice sent, goes down, or a screen opens. Solo the same.

#### Scenario: Open and walk away
- **GIVEN** a solo player within 1 tile of the hut's workbench
- **WHEN** they press E and then walk 2 tiles away
- **THEN** the list opens on the press and closes when they leave reach, and the clock kept running

### Requirement: Crafting list contents
The list SHALL have two columns, the names at the left and the highlighted recipe's own at the right, past a thin rule. The names SHALL show every known workbench recipe and every known build-site recipe whose output is a structure, sorted by each recipe's list order from its recipe file (lower first), within one order what the player can make as the list opens first, and then by Spanish name; nothing changes place while it is open. The structures a new player needs first carry the lowest orders (the fire, the rain catcher, then the two ropes the raft needs), so the list opens with "Fogata" highlighted however many item recipes the bench offers; a recipe that sets no order sorts after them. The highlighted row lies on a blue bar. Its recipe's column opens with the picture and name of what it makes and lists each input and tag as carried/needed by name, each required tool as "Con qué <tool phrase>" and an optional speed-up tool as "Más rápido con: <tool>", the first item by Spanish name that has the capability. Each of these stands beside its picture in a slot of the strip's, lit for what is carried and dark for what is short, and a line with no picture stands under the others' words. The picture and name on top are left out where the lines need their room. Anything carried fewer times than needed is dimmed; the speed-up tool never is. An item recipe whose name is not that of what it makes ends with "Sale: <count> <item>". While recipes lie above or below the rows on show, the first or last row carries how many at its right end ("↑ 2", "↓ 5"). A workbench recipe missing anything is dimmed; a build-site row is dimmed with none of its materials in the bag, or while its site lies unfinished ("Choosing a recipe"). The panel's last line names the keys that move the highlight and make the recipe, for the device in use ("[↑/↓] Mover  [E] Hacer"). Every recipe the lists offer SHALL have a picture, and its column SHALL fit whole in Spanish and English at both sizes of letters. Solo the same.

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

### Requirement: Choosing a recipe
The list's highlight SHALL move with the up and down arrows, D-pad up and down, the mouse wheel and the pointer; interact (E, gamepad A) or a click chooses the highlighted row. Choosing sends the craft request for that recipe and bench to the host, which starts the craft or places the site, and closes the list. At the bench a row is dimmed exactly when choosing it now would be refused: an item recipe missing an input or a tool, a build-site recipe with none of its materials in the player's bag, and a build-site recipe whose site is still unfinished on the island. A build with some of its materials carried is not dimmed: its site takes them bit by bit. A dimmed row at the bench is refused on this peer with a Spanish reason: nothing is sent and the list stays open. Solo the same.

#### Scenario: Missing materials
- **GIVEN** a solo player at a workbench missing one input of a workbench recipe
- **WHEN** they choose that recipe
- **THEN** "Te faltan materiales." shows, nothing is sent, nothing is consumed and the list stays open

#### Scenario: Solo places a fire site
- **GIVEN** a solo player at the hut's workbench with 1 driftwood in the bag, standing on the centre of a free land cell that is not the bench's
- **WHEN** they open the list, highlight "Fogata" and press E
- **THEN** the list closes, an empty fire site lies on their cell and the prompt reads "[E] Construir Fogata"

#### Scenario: Solo, nothing for a fire
- **GIVEN** a solo player at the hut's workbench with an empty bag
- **WHEN** they open the list and choose "Fogata", and then "Recogedor de lluvia"
- **THEN** both rows are dimmed, "Te faltan materiales." shows each time, no site appears and the list stays open with what each one takes in sight

#### Scenario: A client places a site
- **GIVEN** a host and a client at the workbench, the client with 1 driftwood in the bag
- **WHEN** the client chooses "Recogedor de lluvia"
- **THEN** the host places the site, and both peers show it at the same place

#### Scenario: A second fire site
- **GIVEN** a solo player who placed a fire site and has not finished it
- **WHEN** they choose "Fogata" again
- **THEN** its row was dimmed, "Eso ya está en obra." shows, no craft request is sent, no second site appears and the list stays open

### Requirement: Interact prompt
While the local player can act and holds no interact press, the HUD SHALL show one prompt over the interactable that the interaction picker would choose for them now (among the enabled ones within 1 tile that they may use, the highest interact priority, then the nearest; player-movement "Interaction"), as the interact key, a verb and a target: "[E] Recoger Coco". It shows nothing with no candidate in reach, while the player is down or out of play, while the crafting list is open or while a screen is shown. While the player walks, another interactable SHALL have been the picker's choice for 0.2 s before the prompt goes to it, as long as the one it names could still be used; a player who stands still, a prompt with nothing to name and one whose interactable is out of reach change at once. A press goes to the picker's choice of that moment, and the prompt names it from the same frame. This peer computes it; the host still decides. Solo the same.

#### Scenario: Nearest one wins
- **GIVEN** a solo player 0.5 tiles from a coconut and 0.9 tiles from a palm
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, over the coconut: "[E] Recoger Coco"

#### Scenario: Out of reach
- **GIVEN** a solo player 2 tiles from every interactable
- **WHEN** the HUD is drawn
- **THEN** no prompt shows

#### Scenario: A client's prompt
- **GIVEN** a client whose player stands within 1 tile of the raft site
- **WHEN** the client draws its HUD
- **THEN** it shows "[E] Construir Balsa" over the site without waiting for the host

#### Scenario: The perched gull's shoo shows over its palm
- **GIVEN** a solo player at the foot of a nest palm whose gull is perched there
- **WHEN** the HUD is drawn
- **THEN** one prompt shows, the gull's shoo ("[E] Espantar …"), and not "[E] Trepar la mata de coco"

#### Scenario: Solo, walking past two things
- **GIVEN** a solo player who walks between a pick-up and a palm, the nearer of the two another at every step
- **WHEN** neither is the nearest for 0.2 s together
- **THEN** the prompt keeps naming the one it named
- **AND** when the player presses interact, it names the one that the press goes to

### Requirement: Prompt placement
The prompt SHALL sit centred over its target at whole pixels, its bottom edge just above the target, or above the name tag when the target is a player, unless somebody else is drawn there ("The prompt never covers a player"). Over a raft or the site of one it SHALL stand over the raft's picture, over the awning or the flag it carries too, so the raft and what has been put in it are seen while the words are read. Where the windows at the top leave no room for all of it over the awning it stands over the deck, and where there is none there either, just above the target. It stands still while somebody works on the raft. It is at most 240 px wide, plus a long hold's seconds, a longer line going on under itself, broken at its words, so no word of what a press does or costs is lost, and it stays inside x 4 to 636 and y 22 to 302 without covering the meters, the day phase, the teammate list, the secret-cay needle and note, or the strip and its lines. Solo the same.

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

#### Scenario: Solo at the side of the raft's site
- **GIVEN** one offline player who has put a rope and a board in the raft's site and walks up to it from its west side
- **WHEN** the prompt says what is still missing
- **THEN** it stands over the site's stakes, and the rope and the board are in plain sight under it

#### Scenario: Solo, a raft with an awning
- **GIVEN** one offline player beside a beached raft with its awning up and no page open
- **WHEN** the prompt offers to fit something to it, or to set sail
- **THEN** the words stand over the awning, and the awning and the deck are both in sight

#### Scenario: A friend is building
- **GIVEN** two players at the raft's site, one of them holding the button to build it
- **WHEN** the other stands beside it and reads the prompt
- **THEN** the prompt does not move with the blows

#### Scenario: No room over the raft
- **GIVEN** a solo player at the raft's site with a page of the libreta open over it
- **WHEN** the prompt shows
- **THEN** it stands just above the target or under the page, as any prompt does, and covers no window

### Requirement: Prompt verbs and targets
A prompt's verb, and its target where no content name applies, SHALL come from the HUD text file under the prompt id the interactable sets; the target is the content name where one exists: the item lying there, the site's recipe, the item a structure yields, the creature, the player to drag or pull. The name of an item lying there that begins with an article SHALL read with that article in small letters, as in the middle of a sentence ("Recoger una botella con papeles", "Pick up the songbook"); every other name keeps its capital. An interactable that hides what it holds names only itself; one with no prompt id shows the key alone. Solo the same.

#### Scenario: The sandbar's prompts
- **GIVEN** a solo player on the sandbar
- **WHEN** they stand within reach of each kind of interactable in turn
- **THEN** the prompts read "Recoger <item name>", "Trepar la mata de coco (Energía -5)", "Fabricar en el banco", "Construir Balsa", "Apagar la fogata", "Tomar Vaso de agua de lluvia", "Zarpar en la balsa" and "Espantar Gaviota"

#### Scenario: A bare palm
- **GIVEN** a solo player within 1 tile of a palm with no coconuts left
- **WHEN** the HUD is drawn and they hold E for the climb
- **THEN** the prompt reads "[E] Trepar la mata de coco" and under it "Ya no le quedan cocos.", and the climb gives nothing and costs nothing

#### Scenario: A concealed thing
- **GIVEN** an interactable whose scene marks it as hiding what it holds, with an item inside
- **WHEN** a solo player stands within reach
- **THEN** the prompt shows its own verb and label and never the item's name

#### Scenario: Solo, a paper on the sand
- **GIVEN** a solo player, offline, beside a songbook lying on the sand
- **WHEN** its prompt is drawn in Spanish, and then in English
- **THEN** it reads "[E] Recoger el cancionero", and then "[E] Pick up the songbook"

### Requirement: Hold ring
For a candidate with a hold time above 0, a 10 px ring left of the prompt's key SHALL fill from the moment this peer's interact press starts on it until the hold time has passed. Until release the prompt and ring stay on that target even when another comes nearer, and empty once it is beyond reach and the slack, as the host's hold does, or once the target can no longer be used by this player (the rope that is too far, the tie that is done, the lashing once a swell is called); what the hold would have done at its end is then not done either, unless a thing they could not use is theirs again by then ("What stopped being theirs is not done"). A hold that is seen through SHALL end with its finish also when the work uses the target up in that same step (a trap that is laid, a fire that is made, a chest that is open, the stern line that goes out); the prompt then goes with it, and on a client's screen with the host's answer, and does not stand over nothing until release. Instant interactions show no ring. On a client the ring is timed by its own press and may fill first. In solo the ring and the hold run on the same frames.

#### Scenario: Climbing a palm
- **GIVEN** a solo player within 1 tile of a palm with a 2 s climb
- **WHEN** they hold E for 1 s
- **THEN** the ring is half full; at 2 s it is full and a coconut is in their inventory

#### Scenario: Letting go
- **GIVEN** a solo player whose ring over a palm is half full
- **WHEN** they let go
- **THEN** the ring is empty and no coconut was taken

#### Scenario: Something nearer mid-climb
- **GIVEN** a solo player holding E on a palm, the ring half full
- **WHEN** a pick-up lands nearer to them than the palm
- **THEN** the prompt stays on the palm, the ring keeps filling and the coconut arrives at 2 s

#### Scenario: Solo, the rope that came too near the deck
- **GIVEN** a solo player who holds interact on a rope in the water, the ring half full
- **WHEN** the rope is no longer where it can be hauled from
- **THEN** the ring is gone in that frame

#### Scenario: Solo, a swell is called while they untie
- **GIVEN** a solo rider tied down who has held interact on the lashing for half a second
- **WHEN** a swell is called and they keep the key down
- **THEN** the ring is gone, and a second later they are still tied

#### Scenario: Solo, a trap laid
- **GIVEN** a solo player who holds interact to set a snare on the sand
- **WHEN** the hold is up and the snare lies there
- **THEN** the ring stands full for its moment, as with any hold seen through, and the prompt is gone though the key is still down

### Requirement: Build site prompt
A build site's prompt SHALL add lines from the site's state as this peer has it: while inputs are missing, one line per missing input or tag as "<Spanish name> x<count>", the first headed "Falta:", and ending "(traes N)" ("(you have N)") when the local player carries N of it, so they know a press puts it in, that end of the line whole on the next row when the prompt has no room for it; once every input is in, the shared build progress as a bar with a percentage. A staged build first adds the stage line, "Etapa 2/4: Armar el piso"; its "Falta:" lines name what that stage still needs and its bar shows that stage's own progress. While the local player has no energy for a build that costs energy (the work then goes on slowly), a line reads "Sin fuerzas: come o descansa." Deposited items, deposited tags and progress reach every peer, later joiners included, so every peer reads the same state. Solo the same.

#### Scenario: The raft site
- **GIVEN** a solo player next to the raft site holding 2 driftwood, with nothing deposited
- **WHEN** they press E
- **THEN** the lines under the prompt read "Etapa 1/4: Amarrar las cámaras", "Falta: Cámara x2" and "Soga x1"

#### Scenario: Solo, one of the two tubes
- **GIVEN** one offline player at the raft's site with nothing in it, carrying 1 inner tube and no rope
- **WHEN** they read the prompt
- **THEN** its lines read "Falta: Cámara x2 (traes 1)" and "Soga x1"; in English, "Needs: Inner tube x2 (you have 1)" and "Rope x1"

#### Scenario: Solo, the large letters
- **GIVEN** the letters set to large and one offline player carrying 12 driftwood at a site that lacks 4
- **WHEN** they read the prompt
- **THEN** "Falta: Madera de la costa x4" is one row and "(traes 12)" the next, whole

#### Scenario: A fire site on a client
- **GIVEN** a host and a client next to a fire site placed at the bench, with nothing deposited
- **WHEN** the host's player deposits 3 driftwood, then 1 dry grass, then works the site
- **THEN** the client's prompt reads "Falta: Madera de la costa x3" and "Yesca x1", then "Falta: Yesca x1" alone, then shows the bar rising

#### Scenario: Progress seen by a client
- **GIVEN** a host holding interact on a raft site with every input in and 45 of its 120 s of work done, and a client next to it
- **WHEN** the client draws the prompt
- **THEN** its lines read "Etapa 2/4: Armar el piso" and the bar at 50 %

#### Scenario: A joiner mid-build
- **GIVEN** a host who deposited everything into a fire site and worked it to 50 %
- **WHEN** a client joins and stands next to it
- **THEN** the client's prompt shows the bar at 50 % and no "Falta:" line

#### Scenario: Solo out of strength
- **GIVEN** a solo player at energy 0 next to a raft site with every input in
- **WHEN** the HUD is drawn
- **THEN** the lines under the prompt include "Sin fuerzas: come o descansa."

### Requirement: Crouch cue
While a player's movement state is crouch, their body SHALL be drawn in the crouch pose of art-pass's "Crouch pose" requirement, its full 32×32 frames with the feet line where it was and the head lower, and otherwise in the pose art-pass's "Player poses" requirement gives its state (crawling also uses the crouch pose); while they are also hidden, the hidden mark shows over the crouch pose's head anchor. Every peer draws it from the state the host replicates, so teammates see it too. A solo player sees their own body lowered.

#### Scenario: Solo crouch
- **GIVEN** a solo player walking on sand
- **WHEN** they hold C
- **THEN** their body is drawn in the crouch pose at its full 32×32 frame size with its feet line unchanged, and in the walk pose again when they let go

#### Scenario: A teammate crouches
- **GIVEN** a host and a client
- **WHEN** the client's player crouches
- **THEN** the host draws that player in the crouch pose

#### Scenario: Solo crouch in brush
- **GIVEN** a solo player standing on a brush tile
- **WHEN** they hold C until hidden
- **THEN** their body is drawn in the crouch pose and the hidden mark shows over the crouch pose's head anchor, lower than it would sit over the standing pose

### Requirement: Hidden mark
While a player's stealth state is hidden, a small closed-eye mark SHALL show over their head on every peer, drawn by the HUD so the night tint and the Suave filter do not touch it, and it goes when they are no longer hidden. A submerged (diving) player does not get it. A solo player sees it over their own body.

#### Scenario: Solo in the brush
- **GIVEN** a solo player on a brush tile
- **WHEN** they hold C
- **THEN** the mark shows over them, and it goes when they step onto sand

#### Scenario: At night
- **GIVEN** a solo player hidden in brush at Noche with the Suave filter on
- **WHEN** the HUD is drawn
- **THEN** the mark has the same colours as by day

#### Scenario: The client sees the host hide
- **GIVEN** a host and a client
- **WHEN** the host's player crouches in brush
- **THEN** the client shows the mark over the host's player

### Requirement: Inputs do not collide
The actions this capability adds SHALL share no key, mouse button or gamepad button with any other action the project defines (the engine's built-in `ui_*` focus actions aside): use F and gamepad X; slots 1-9, 0, - and =; next and previous slot the mouse wheel and D-pad right and left; list up and down the arrow keys and D-pad up and down. No HUD slot or row takes keyboard or gamepad focus. Typing in a text field selects no slot and uses nothing. Solo the same.

#### Scenario: The input map
- **WHEN** the actions defined in the project's input map are read
- **THEN** no key, mouse button or gamepad button is bound to two of them

#### Scenario: D-pad with the list open
- **GIVEN** a solo player on a gamepad with the list open
- **WHEN** they press D-pad down and then A
- **THEN** the highlight moves one row and the highlighted recipe is chosen, and no slot or row button took focus

### Requirement: Screens take input first
While the pause menu, the run summary or the host-lost screen is shown, the strip, the use button, the prompt, the crafting list and the sign note SHALL ignore input, and they hide once the local body is gone. While the crafting list or a sign note is open, interact acts on it only, the player's intent carries no interact press, and the use button does nothing. The same holds for every window of the HUD that takes interact (a talk, a trade, a choice, a set piece, the locker, the night sky, the dominoes): when one opens as another closes, or two are open at once, the interact press and the use button stay held until the last has closed and interact is released. The pause button first closes an open list or note; in solo it pauses only on the next press, and in co-op it does nothing else.

#### Scenario: Paused
- **GIVEN** a solo player with the pause menu open
- **WHEN** they press 3 and F
- **THEN** the selection does not change and nothing is used

#### Scenario: Run summary
- **GIVEN** a solo player whose crossing ended and whose run summary shows
- **WHEN** they press 3, F and E
- **THEN** nothing changes and no request is sent

#### Scenario: Host lost
- **GIVEN** a client whose host went away
- **WHEN** the host-lost screen shows
- **THEN** no strip or prompt shows and the HUD reads no freed body

#### Scenario: Interact goes to the list
- **GIVEN** a solo player with the list open and driftwood on the ground within reach
- **WHEN** they press E
- **THEN** the highlighted recipe is chosen and the driftwood stays on the ground

#### Scenario: Use while the list is open
- **GIVEN** a solo player with the list open and a rain cup selected
- **WHEN** they hold F for 1 s
- **THEN** nothing is used and the list stays open

#### Scenario: Esc closes before it pauses
- **GIVEN** a solo player with the crafting list open
- **WHEN** they press Esc once, then again
- **THEN** the first press closes the list and does not pause, and the second opens the pause menu

#### Scenario: Esc in co-op
- **GIVEN** a host and a client, the client with the crafting list open
- **WHEN** the client presses Esc
- **THEN** the list closes, nothing pauses and no pause menu shows

#### Scenario: Esc closes the note before it pauses
- **GIVEN** a solo player with a sign note open
- **WHEN** they press Esc once, then again
- **THEN** the first press closes the note and does not pause, and the second opens the pause menu

#### Scenario: Use while the note is open
- **GIVEN** a solo player with a sign note open and a rain cup selected
- **WHEN** they hold F for 1 s
- **THEN** nothing is used and the note stays open

#### Scenario: A panel opens as a talk ends
- **GIVEN** a solo player whose talk with a trader opened the trade panel, with driftwood on the ground within reach
- **WHEN** they release interact and press it once
- **THEN** the panel's row is chosen and the driftwood stays on the ground

#### Scenario: A talk answers a choice
- **GIVEN** a solo player who has just picked a row of the choice panel
- **WHEN** the talk that answers is on screen
- **THEN** no interact prompt shows, the intent carries no interact press and F uses nothing

#### Scenario: One of two windows closes
- **GIVEN** a solo player with a choice panel open and a talk over it
- **WHEN** the talk closes and interact is released
- **THEN** interact still acts on the choice panel alone and F uses nothing

#### Scenario: The last window closes
- **GIVEN** a solo player whose only open window closes
- **WHEN** they release interact and press it on driftwood within reach
- **THEN** they pick it up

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

### Requirement: HUD text is data
Every player-facing word the HUD adds (use verbs per use action, prompt verbs and labels, tag and tool names, refusal lines, the weight label) SHALL come from one HUD text file, Spanish first with English beside it, shown in the session's language; item, recipe and creature names come from their content files. No HUD script holds player-facing text. Solo the same.

#### Scenario: Rewording a refusal
- **WHEN** a writer changes "No tienes na' ahí." in the HUD text file
- **THEN** the HUD shows the new line with no script change

#### Scenario: English
- **GIVEN** a solo player whose session language is English, next to driftwood
- **WHEN** the prompt shows
- **THEN** it reads "[E] Pick up Driftwood"

### Requirement: A solo run is playable from the HUD
With exactly one offline player, the default keys and nothing but this HUD, the sandbar with its creatures SHALL be finishable: pick up the knife, climb a palm, drink its coconut, place and build a fire from the workbench, gather and deposit the raft's inputs, work the raft and launch it. Nothing on that path needs a second player, a network port or a debug command.

#### Scenario: The sandbar from inputs alone
- **GIVEN** a solo run on the sandbar, creatures on, driven only by the named input actions
- **WHEN** the player takes that path
- **THEN** the raft launches with that player aboard and their thirst never reached 0

### Requirement: Sign note
Pressing interact at a flavour sign SHALL open a sign note on this peer's HUD only; it does not pause, and the press reaches the host as an ordinary interact that changes nothing. The note is a light card with dark text (contrast 7:1 or more), as wide as its words and 240 px at most, centred under the day phase, fitted to its text: the sign's line in the game's language, word-wrapped to at most 8 lines, then "[E] Cerrar" with the device's key. Solo the same.

#### Scenario: A solo player reads the radio and walks away
- GIVEN one offline player within 1 tile of the coast cay's dead radio, language Spanish
- WHEN they press E, then walk 2 tiles away
- THEN a note opens on the press showing the radio's Spanish line wrapped to the card and "[E] Cerrar", it closes when they leave reach, and the clock kept running

### Requirement: Closing the sign note
An open sign note SHALL close when the player presses interact or pause, leaves the sign's reach (1 tile and the slack), goes down or leaves, or a screen opens. A press while it is open only closes it; it never acts on another sign or thing in reach. Solo the same.

#### Scenario: E closes the note
- GIVEN a solo player with a sign note open
- WHEN they press E
- THEN the note closes and nothing is picked up or climbed

#### Scenario: English and the gamepad
- GIVEN a solo player in English who last used a gamepad, beside the crossed sticks
- WHEN they press A
- THEN the note shows the sticks' English line and "[A] Close"

#### Scenario: Every line fits
- GIVEN every sign in every island layout, in Spanish and in English
- WHEN each line is wrapped to the card
- THEN it takes at most 8 lines and no line is wider than the card's inner width

#### Scenario: Only the reader sees it
- GIVEN a host and a client, the host beside a wall slogan
- WHEN the host presses E
- THEN the host's HUD shows the note and the client's HUD shows no note

### Requirement: Launch warning
While a launch from a built vessel would be seen by a patrol (guardacostas-stealth "Launch in view"), its launch prompt SHALL add warning lines from the HUD text file, each within one line of the prompt: by day "De día te ve la lancha." and "Sal de noche o con turbonada.", at night "La luz te 'tá alumbrando." Each peer works it out from the phase, the weather and the boats' synced state. The warning never refuses: holding still asks the host, which decides. Solo the same.

#### Scenario: Solo by day
- **GIVEN** a solo player beside a built raft on the sandbar at 14:00 in calm weather
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa" and its lines include "De día te ve la lancha." and "Sal de noche o con turbonada."

#### Scenario: Solo at night, out of the light
- **GIVEN** a solo player beside a built raft on the sandbar at 22:00, no searchlight on them
- **WHEN** the HUD is drawn
- **THEN** no warning line shows

#### Scenario: A client sees the warning
- **GIVEN** a host and a client beside a built raft on the sandbar at 14:00 in calm weather
- **WHEN** the client draws its HUD
- **THEN** its launch prompt shows the day warning, as the host's does

### Requirement: Effect line
While the selected item has a use, the row above its line (the refusal row) SHALL say what the use the button would send does. The text is built from that use's effects by the rules the host applies:
- signed meter changes ("Sed +15");
- a meal's energy;
- a change over time ("Salud -50 en 60 s");
- statuses cured ("Cura sangrado y quemadura");
- a revive ("Levanta").

Gains of one meter at once (not a meal) are said together ("Ánimo +10"), and a gain for the players nearby that lands only under a condition (the botija's 5 more with a Músico among them) is said only while the condition holds now, read over the players near the one who would use it, as the host reads it (la-botija). One outcome of a roll SHALL read as a chance, a gain as much as a harm ("A veces Salud +30"), a meal with its energy ("A veces Hambre +10 y Energía +10"), and is never added up with what is sure. Visions are said too, with the doses they take when it is more than one ("2 seguíos: visiones"). A gain whose limit the player has used up (once a day) is not said until it can be had again; one for the players nearby is said while any of them can still have it. Kinds the host does not apply are left out. A line longer than the row SHALL say first the harm the use may do ("A veces veneno", "Sometimes poison"), so what the row cuts is never the risk. After the harm comes what it takes from a meter, at once or over time, then what it cures, and what it gives last. A refusal replaces the row for its own time ("Refused uses"). Solo the same.

#### Scenario: A coconut's line, solo
- **GIVEN** a solo player, offline, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 · Hambre +5 · Energía +10 · Calor -20"

#### Scenario: Waste shows before use
- **GIVEN** a solo player at thirst 94, hunger 50 and energy 50, holding a knife and a coconut, the coconut selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Sed +15 (cabían 6) · Hambre +5 · Energía +10 · Calor -20"

#### Scenario: Sábila's line
- **GIVEN** a solo player at 90 health with sábila selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Cura quemadura, sangrado y picada · Salud +5", in the order of sábila's effects (its heal added by `bleeding-and-sabila`)

#### Scenario: A drain over time
- **GIVEN** a solo player with manzanillo selected
- **WHEN** the strip is drawn
- **THEN** the row reads "Salud -50 en 60 s · Sed ×2"

#### Scenario: The line follows the use the button picks
- **GIVEN** a co-op player with a coconut selected, 0.5 tiles from a downed teammate
- **WHEN** the strip is drawn
- **THEN** the row reads "Levanta · Sed +15 · Hambre +5 · Energía +10 · Calor -20"

#### Scenario: Nothing to use
- **GIVEN** a solo player with driftwood selected
- **WHEN** the strip is drawn
- **THEN** the row is empty

#### Scenario: A refusal takes the row
- **GIVEN** a solo player at thirst 100 with a coconut selected and no blade
- **WHEN** they press F
- **THEN** "Te falta con qué abrir el coco." shows in the row for 2 s, then the effect line returns

#### Scenario: The line never drifts from the effects
- **GIVEN** every item in the content catalog
- **WHEN** its uses' lines are built
- **THEN** each effect kind the host applies has its words in `hud_text.tres`, and no line names a kind the host skips

#### Scenario: The botija's line names the Músico's five only beside him
- **GIVEN** a player at morale 50 with a botija selected, with no Músico within 5 tiles
- **WHEN** the strip is drawn, and again with a Músico 3 tiles away
- **THEN** the row reads "Ánimo +5 · Hace ruido", then "Ánimo +10 · Hace ruido"; with the Músico 6 tiles away it reads "Ánimo +5 · Hace ruido" again

#### Scenario: Solo, a raw fish nearly full
- **GIVEN** a solo player at hunger 90 and energy 95 with a raw fish selected
- **WHEN** the strip is drawn in Spanish or in English
- **THEN** the row starts with "A veces veneno" or "Sometimes poison", whole, and stays within the row's width

#### Scenario: Solo, a mushroom is a coin in the air
- **GIVEN** a solo player, offline, who knows the beach mushroom and has it selected
- **WHEN** the strip is drawn
- **THEN** the row reads "A veces visiones · A veces Hambre +10 y Energía +10", in English "Sometimes visions · Sometimes Hunger +10 and Energy +10"

#### Scenario: Solo, the milordo of the day
- **GIVEN** a solo player, offline, at 30 thirst with two milordos
- **WHEN** they drink one and look at the other
- **THEN** the row says no Ánimo, and says it again the next day

#### Scenario: Solo, a row too long
- **GIVEN** a solo player with every meter full, a bottle of rum, a noni and rotten food
- **WHEN** they look at the row of each, in Spanish or in English
- **THEN** the rum's says the thirst it brings later, the noni's that it cures poison and the rotten food's the health it takes, whole; what is cut is what they would gain

### Requirement: Uses that would do nothing
Before sending, the HUD SHALL refuse a use that would change nothing for whoever it goes on: every meter it raises is already full or less than 1 point from it, every status it cures is absent, and it has no other effect. It shows a Cuban reason from `hud_text.tres` for 2 s, and nothing is sent or spent. When all that is in the way is that its gain was had today, the reason says that ("Por hoy ya no da más."), and never that the player needs none. Solo the same.

#### Scenario: Which reason shows
- **GIVEN** a refused use that would do nothing
- **WHEN** its reason is picked
- **THEN** it is the line of the first meter it raises ("No tienes sed."), or of the one status it cures ("No 'tás sangrando."), or "No hay na' que curar." for several statuses, and "A Papo no le hace falta." when it goes on Papo

#### Scenario: Sábila with nothing to cure, solo
- **GIVEN** a solo player, offline, at full health who is neither bleeding nor sunburnt, with sábila selected
- **WHEN** they press F
- **THEN** "'Tás entero." shows (sábila's heal is the first meter it raises, since `bleeding-and-sabila`), nothing is sent and the sábila stays

#### Scenario: A coconut at full thirst and hunger
- **GIVEN** a solo player with thirst, hunger and energy all full, holding a knife and a coconut
- **WHEN** they press F
- **THEN** "No tienes sed." shows, nothing is sent, and the coconut and the knife's uses stay

#### Scenario: Part of it still helps
- **GIVEN** a solo player with full thirst and hunger 80, holding a knife and a coconut
- **WHEN** they hold F for 2 s
- **THEN** the coconut is drunk and hunger rises

#### Scenario: Sábila on a teammate who does not need it
- **GIVEN** a co-op player with sábila selected, aiming it at Papo, who is neither bleeding nor sunburnt
- **WHEN** they press F
- **THEN** "A Papo no le hace falta." shows and nothing is sent

#### Scenario: Solo, the solar charger's second time today
- **GIVEN** a solo player, offline, at 46 Ánimo on a sunny day who played the solar charger's songs this morning
- **WHEN** they press F with it selected
- **THEN** "Por hoy ya no da más." shows and its use stays; the next day it plays

### Requirement: Slot tooltip
Resting the mouse pointer on a slot that holds an item for half a second SHALL show a tooltip with the item's name and its use verb, from the content and HUD text files in the session's language, on a thin dark window inside the view. It takes no focus, selects nothing, and goes when the pointer leaves. A gamepad never shows it; the selected item's line names the item there. Solo the same.

#### Scenario: Pointing at a coconut
- **GIVEN** a solo player, offline, holding a coconut in screen slot 3 with slot 1 selected
- **WHEN** they rest the pointer on slot 3 for half a second
- **THEN** a tooltip reads "Coco · Beber" on a thin dark window inside the 640×360 view, and slot 1 stays selected

#### Scenario: No tooltip on an empty slot
- **GIVEN** the same player
- **WHEN** they rest the pointer on an empty slot
- **THEN** no tooltip shows

### Requirement: Who a cure goes to
When the item's first use can go on others and cures a status, the use button SHALL send it on the player themself if they have a status it cures, otherwise on the nearest standing teammate within 1 tile who has one, with that teammate's name on the selected item's line ("[F] Untar: Papo"), otherwise on the player themself. A revive keeps its priority. A use that cures nothing (a cup, a coconut) never goes to a standing teammate. Solo: the cure always goes on the lone player.

#### Scenario: Sábila goes to a bleeding teammate
- **GIVEN** a co-op player who does not bleed, holding sábila, selected, 0.5 tiles from a bleeding teammate called Papo
- **WHEN** the selected item's line shows and they hold F for 1 s
- **THEN** the line reads "Sábila · [F] Untar: Papo", Papo stops bleeding and the leaf is gone

#### Scenario: The holder bleeds too
- **GIVEN** a co-op player who bleeds, holding sábila, selected, 0.5 tiles from a bleeding teammate
- **WHEN** they hold F for 1 s
- **THEN** the player stops bleeding and the teammate still bleeds

#### Scenario: A teammate beyond reach
- **GIVEN** a co-op player who does not bleed, at 90 health, holding sábila, selected, 3 tiles from a bleeding teammate
- **WHEN** they hold F for 1 s
- **THEN** the player has 95 health, the teammate still bleeds and the leaf is gone

#### Scenario: A cup never goes to a standing teammate
- **GIVEN** a co-op player at thirst 50 holding a rain cup, selected, 0.5 tiles from a standing teammate at thirst 10
- **WHEN** they hold F for 1 s
- **THEN** the player drinks it themself

#### Scenario: Solo sábila goes on the lone player
- **GIVEN** a 1-player run, offline, whose player bleeds and holds sábila, selected
- **WHEN** they hold F for 1 s
- **THEN** they stop bleeding and the leaf is gone

### Requirement: The raft's prompt shows its state
A built raft's launch prompt SHALL add a line with its integrity and maximum as this peer has them ("Balsa 90/120"), then, when it has fittings, their Spanish names in fitted order, whole, on two lines at most; names that do not fit become a count ("+4"). The raft's list shows the same lines at its head. These lines are in quiet gray, and what to do and what to mind stay in white. Under 50 integrity, whatever its maximum, it adds the raft's warning line, which does not refuse the launch. Under 30 the raft answers with its work and not with its launch, and that prompt says in the warning's place that she won't take another trip (crossing "Launch warning and refusal"). Solo the same.

#### Scenario: Solo at a worn raft
- **GIVEN** a solo player beside the coast cay's beached raft at 48 of 100 with no fittings
- **WHEN** the HUD is drawn
- **THEN** the prompt reads "[E] Zarpar en la balsa", its lines read which way to stand to mend it, "Balsa 48/100" and the raft's warning line, and holding E for 1 s still launches the raft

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

### Requirement: Raft work list
Pressing interact at a built raft's work with no job open (from any side of it, player-movement "A long thing answers along its length") SHALL open the raft's list where the crafting list opens: the raft's state line (and its fittings' lines in quiet gray when it has any) across both columns, then every known mend and fitting recipe by Spanish name, the mend first and highlighted while the raft is under its maximum, except that while the hurricane is on its way and the raft can still be tied down (escape-routes "Tying the raft down") the tie comes first and is highlighted, before the mend, with carried/needed counts as on the workbench list; a heavy find that lies by the raft and would go in counts as carried. A row is dimmed when the player does not have all it needs, by the workbench list's rule, or when the raft cannot take it now (at its maximum, a fitting it has). Choosing a row the raft cannot take shows a Spanish reason and sends nothing. On a raft under 30 a row dimmed for its materials shows "Te faltan materiales." and sends nothing, but for the mend (escape-routes "A raft too loose to sail keeps her mend free"). Any other row, dimmed or not, starts that job, which then says what to bring. Solo the same.

#### Scenario: Solo opens the raft's list on the coast cay
- **GIVEN** a solo player at the work point of a beached raft at 48 of 100 with no fittings, carrying 4 nails, 1 driftwood and 1 rope
- **WHEN** they press E
- **THEN** the list's head reads "Balsa 48/100", the mend is its first row and highlighted, "Clavazón", "Defensas" and "Toldo" follow in that order, and with "Clavazón" highlighted it shows "4/4 Clavos"

#### Scenario: Solo, what can be done now stands out
- **GIVEN** a solo player at a beached raft at 48 of 100, carrying 1 driftwood, 1 rope and 3 nails
- **WHEN** they open the raft's list
- **THEN** "Remiendo" is lit and "Clavazón", which takes 4 nails, is dimmed; with a fourth nail it is lit too

#### Scenario: Solo, a dimmed row can still be laid
- **GIVEN** a solo player with nothing in the bag at the same raft
- **WHEN** they choose "Remiendo"
- **THEN** the mend lies on the raft and its prompt reads "Falta: Madera de la costa x1" and "Soga x1"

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

### Requirement: Raft jobs in the prompt
While a raft has an open job, the prompt of its work SHALL name the job and add the build-site lines (inventory-hud "Build site prompt"): a "Falta:" line for each missing input, then the shared progress bar. While the raft is under 30 integrity the line "La balsa no aguanta otro viaje: primero el remiendo." comes before them. Interact there deposits and works as at a build site. Every peer, joiners included, reads the same state. Solo the same.

#### Scenario: Solo mend missing its rope
- **GIVEN** a solo player at the raft's list who carries 1 driftwood and no rope
- **WHEN** they choose "Remiendo"
- **THEN** the driftwood is deposited, the prompt reads "[E] Trabajar en Remiendo" and its line reads "Falta: Soga x1"

#### Scenario: Solo, the reason stays while the mend lacks its rope
- **GIVEN** one offline player with nothing in the bag at a raft at 10 of 100 with a mend laid
- **WHEN** they read the prompt at any side of her
- **THEN** under "[E] Trabajar en Remiendo" it reads "La balsa no aguanta otro viaje: primero el remiendo.", then what is missing

#### Scenario: A joiner reads a half-done fitting
- **GIVEN** a host whose raft's toldo has every input in and half its work done
- **WHEN** a client joins and stands at the work point
- **THEN** the client's prompt shows the bar at 50 % and no "Falta:" line

### Requirement: Vessel words in crossing prompts
A crossing prompt that names the vessel (tie down, untie, climb aboard) SHALL name the route's own vessel with its article, from the HUD text: "Amarrarse al almendrón" on the car, "Amarrarse a la balsa" on the raft, "Subir a tu tabla" on a board. A vessel with no words of its own uses the raft's. Adding a vessel's words is a HUD text edit, with no script change. Solo and co-op read the same words.

#### Scenario: The car
- **GIVEN** a solo player, offline, aboard the car on a crossing, untied
- **WHEN** the HUD draws the lashing's prompt
- **THEN** it reads "[E] Amarrarse al almendrón", and once tied "[E] Soltarse del almendrón"

#### Scenario: The raft is unchanged
- **GIVEN** a solo player aboard the raft on a crossing, untied
- **WHEN** the HUD draws the lashing's prompt
- **THEN** it reads "[E] Amarrarse a la balsa"

#### Scenario: A board
- **GIVEN** a solo player in the water beside their own board on a board crossing
- **WHEN** the HUD draws the climb point's prompt
- **THEN** it reads "[E] Subir a tu tabla"

### Requirement: Give button
The HUD SHALL offer the hand-over (coop-networking "Hand-over") through its own input action, `give_item`: G on the keyboard and Y on a gamepad, bound to no other project action. While a standing teammate is within 1 tile, holding the button for 0.4 s (`handover_hold_s` in `party_tuning.tres`) sends the request for the selected slot and the nearest such teammate; the selected slot's ring fills during the hold. One press sends at most one request, however long it is held. Letting go, changing the selection, the slot's item changing, the teammate leaving reach, or a screen, the pause menu or the crafting list taking the input cancels the hold. The button does nothing while the use button's hold is under way. Before it starts the hold, the HUD checks the hand-over as the host will, on the state its peer sees; a hand-over that would be refused shows its line and sends nothing, and a refusal the host sends back shows the same line. With no standing teammate within reach, nor one to throw to ("Throw key on the item line"), the same hold sets the whole selected stack down (crafting-inventory "Setting a stack down"); a stack that may not be set down shows why, and a teammate who steps into reach during that hold cancels it. On a crossing nothing is given, whoever stands in reach, so the hold always throws the stack over the side.

With exactly 1 player the button never gives: it always sets down.

#### Scenario: A client gives with G
- **GIVEN** a client whose player carries 3 coconuts in the selected slot, beside the host's player
- **WHEN** the client holds G for a second
- **THEN** one request is sent, the host's player gains exactly 1 coconut and the client's strip shows 2 once the host's state arrives

#### Scenario: Nobody in reach
- **GIVEN** a co-op player whose teammates are all more than 1 tile away, and none the way they look
- **WHEN** they hold the give button
- **THEN** no hand-over is sent and the selected stack lies at their feet

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player carrying 2 coconuts
- **WHEN** they hold the give button for 0.7 s
- **THEN** no hand-over is sent, no refusal line shows and the 2 coconuts lie at their feet; a tap leaves them in the bag

#### Scenario: Two riders on one raft
- **GIVEN** a rider on a crossing with a teammate half a tile away and a rope selected
- **WHEN** they hold the give button
- **THEN** no hand-over is sent, no refusal line shows and the rope floats beside the deck

### Requirement: Give key on the item line
While a standing teammate is within 1 tile and the player is not on a crossing, the selected item's line SHALL end with the give key, the give verb and that teammate's name: "Coco · [F] Beber · [G] Dar: Papo". When that does not fit the line's width the name is left out ("· [G] Dar"), and when that does not fit either the give part is left out; the button works all the same. The verb comes from `hud_text.tres` (`give`) and the key follows the device.

With no teammate in reach, nor one to throw to, the line ends with "· [G] Soltar" instead, when it fits and the stack may be set down. On a crossing it ends with "· [G] Al agua" (`drop_sea`), whoever stands in reach, while the stack may be thrown over. With exactly 1 player it is always one of those two.

#### Scenario: Beside a teammate
- **GIVEN** a player with a coconut selected and a teammate named Papo half a tile away
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Dar: Papo"

#### Scenario: The teammate walks off
- **GIVEN** that line showing
- **WHEN** Papo moves 2.5 tiles away, behind the player's back
- **THEN** the line reads "Coco · [F] Beber · [G] Soltar"

#### Scenario: Solo
- **GIVEN** a 1-player run with a coconut selected
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Soltar"

#### Scenario: Solo on the raft
- **GIVEN** a 1-player run on a crossing, aboard, with nails selected
- **WHEN** the line is shown
- **THEN** it ends with "[G] Al agua"

### Requirement: Hand-over refusals and floats
A refused hand-over SHALL show a line from `hud_text.tres` on the refusal line: "%s no puede con más peso." for a receiver at the weight limit and "%s no tiene dónde meterlo." for one with no slot, each naming the receiver; "Eso es tuyo, no se da." for a keepsake; "En plena travesía no se puede." on a crossing; and "Ahora no se puede." for anything else. A hand-over the host makes SHALL float "-1 <item>" over the giver and "+1 <item>" over the receiver on every peer that shows them, with the item's name from its content file, in the change floats' place and manner. A cup the receiver drinks from the hand floats "-1 <item>" over the giver and "¡Pa' dentro!" ("Down it goes!") over the receiver. Of a thing that is thrown, "+1 <item>" SHALL come as the thing lands in the receiver's hands, not as it leaves the thrower's.

A stack that may not be set down SHALL say why in the same place: "Eso es tuyo, no se suelta.", "Lo llevas puesto. Quítatelo primero.", "Aquí se lo traga el mar. Suéltalo en tierra.", and on a crossing the line above for what never leaves the hand there, for a rider tied down and for one in the water. With exactly 1 player only these can appear.

#### Scenario: The receiver is loaded
- **GIVEN** a client's player with a coconut selected beside the host's player, named Yuni, who carries 30 of 30 weight
- **WHEN** the client presses the give button
- **THEN** the refusal line reads "Yuni no puede con más peso." and nothing is sent

#### Scenario: Floats on both players
- **GIVEN** a host and a client side by side
- **WHEN** the host's player hands the client's a coconut
- **THEN** the client's screen floats "+1 Coco" over its own player and "-1 Coco" over the host's

#### Scenario: Solo
- **GIVEN** a 1-player run
- **WHEN** the player presses the give button with a coconut selected, on land
- **THEN** no refusal line and no float shows

#### Scenario: A coconut through the air
- **GIVEN** a host and a client 4 tiles apart
- **WHEN** the host's player throws a coconut that the client's catches
- **THEN** on both screens "+1 Coco" comes over the client's player when the coconut reaches them, and not before

### Requirement: Who needs it more
When the use the button would pick goes on the player themself and raises thirst or hunger at once, the player's own value of that meter is over 60, and a living teammate in play within 5 tiles has that meter under 25, the HUD SHALL show "A <name> le hace más falta." in the effect line's place, naming the teammate with the lowest value. The line, the two thresholds and the radius are data (`needs_more` in `hud_text.tres`; `nudge_own_above`, `nudge_teammate_below` and `nudge_radius_tiles` in `party_tuning.tres`). Nothing is refused and the use button still uses the item on the player. A drink is judged by thirst alone and a meal by hunger alone.

With exactly 1 player the line never shows and the effect line reads as before.

#### Scenario: A thirsty teammate nearby
- **GIVEN** a player at thirst 80 with a cup of rain water selected, and Papo at thirst 20 four tiles away
- **WHEN** the line is shown
- **THEN** it reads "A Papo le hace más falta." and pressing the use button still drinks the cup

#### Scenario: Not thirsty enough to matter
- **GIVEN** the same player and Papo at thirst 25
- **WHEN** the line is shown
- **THEN** it is the cup's effect line

#### Scenario: Your own need comes first
- **GIVEN** a player at thirst 60 and Papo at thirst 20
- **WHEN** the line is shown
- **THEN** it is the cup's effect line

#### Scenario: Solo
- **GIVEN** a 1-player run with a cup of rain water selected at thirst 80
- **WHEN** the line is shown
- **THEN** it is the cup's effect line

### Requirement: Ground craft and feed prompts
The interact prompt SHALL show a ground craft like any other interactable: "[E] Armar Fogatica" (verb `ground_craft` from `hud_text.tres`, the recipe's name as the target), with the hold ring filling over the recipe's time for that player, only while the local player could make it where they stand and nothing else is in reach. A ground recipe that names its own verb (`ground_prompt_id`) SHALL show that verb instead: the shovel-oar's pit reads "[E] Cavar Hueco". Over a fire burning low, a player carrying the feed item is shown "[E] Echarle leña a la candela" (verb and label `feed_fire`) in place of the put-out prompt. Both are computed on the local peer from the inventory the host synced, so a client shows them without a message of their own. A solo player's own HUD shows both.

#### Scenario: Solo sees the ground prompt
- **GIVEN** one offline player carrying 2 driftwood and 1 dry grass on open beach
- **WHEN** nothing else is within 1 tile
- **THEN** the prompt's target is the ground craft, named "Fogatica", and its hold is 12 s

#### Scenario: A client's own prompt
- **GIVEN** a client whose player was given the fogatica's inputs by the host
- **WHEN** the inventory reaches the client
- **THEN** the client's ground craft is offered to its own player

#### Scenario: A recipe's own verb
- **GIVEN** one offline player on open sand with the shovel-oar in hand
- **WHEN** nothing else is within 1 tile
- **THEN** the prompt reads "[E] Cavar Hueco (8 s, Energía -5)" and its hold is 8 s

### Requirement: The effect line names the cooling
The selected item's effect line SHALL name a use's lowering of Calor with the meter's word and the signed amount, after the use's other effects ("Calor -20", English "Heat -20"), cut at the row's width like any line. Solo the same.

#### Scenario: Solo selects a coconut
- **GIVEN** one offline player with a knife and a coconut, thirst, hunger and energy at 50
- **WHEN** the coconut is selected
- **THEN** the effect line reads "Sed +15 · Hambre +5 · Energía +10 · Calor -20"

### Requirement: The prompt names the tool's verb
The interact prompt SHALL show the verb the item in the local player's hand gives on its target, in place of the target's own verb, and its hold ring SHALL fill over the hold that tool leaves. With no tool verb it shows the target's own verb and hold. The words come from `hud_text.tres` in Spanish and English. Solo the same.

#### Scenario: Solo, the shovel-oar at a buried cache
- **GIVEN** one offline player beside a buried cache
- **WHEN** nothing that digs is selected, and then a shovel-oar is
- **THEN** the prompt reads "[E] Escarbar la arena removida (6 s, Energía -5)" and then "[E] Cavar la arena removida" (English: "[E] Scrabble at the disturbed sand (6 s, Energy -5)", "[E] Dig up the disturbed sand")

#### Scenario: Solo, the machete at a palm
- **GIVEN** one offline player beside a palm with a machete selected
- **WHEN** the prompt shows
- **THEN** it reads "[E] Tumbar coco de la mata" and the ring fills in 1 s, not 2 s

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

### Requirement: The card says only what the run does
The card SHALL show a row only for item data the simulation acts on. What gear changes is shown in one row: led by "Puesto:" for an item with an equip slot (dim until it is worn) or "Encima:" for an item that works carried, it lists each holder-scoped modifier the tuning has a word for ("calor -30%", "nadar +30%", "calor +20% en tierra"), a SET told against the stat's usual value where the card knows it ("sed al nadar -33%"), and "la turbonada se lo lleva" for an item a weather knocks off. A stat that only happens in one place does not repeat the place. An item that roasts SHALL have a row with the seconds it takes and what it becomes ("Candela 20 s: Pescado asado"), and one that dries a row with what the sun makes of it. Food that is fresh says how long it stays so, and what comes after ("Fresco: 54 s más, después alimenta la mitad"). Food that has turned SHALL be told as what it is now: its state in the title ("Pescado crudo (pasao)"), its uses with what eating it gives and does in that state, and in place of the fresh food's clock "Pasao: le quedan 5 min" or "Podrío: no te lo comas"; rotten food's card names no roasting, no drying and no recipe that takes no rotten food. Fields the simulation does not read SHALL NOT appear. Spoilage SHALL be read by field name from data (`spoil_fields`, `spoil_left_fields`), so an item or a slot without the field shows no spoilage row and causes no error.

#### Scenario: An item that never spoils
- **GIVEN** an item whose spoilage field is 0 or missing
- **WHEN** its card shows
- **THEN** there is no spoilage row

#### Scenario: A stack with freshness left
- **GIVEN** an item that keeps 240 s in a slot with 150 s left
- **WHEN** its card shows
- **THEN** an orange row says "Fresco: 54 s más, después alimenta la mitad"

#### Scenario: The hat in the bag and on the head
- **GIVEN** a yarey hat in a slot, not worn
- **WHEN** its card shows
- **THEN** a dim row reads "Puesto: calor -30%, la turbonada se lo lleva", and once the hat is worn the same row is plain

#### Scenario: A raw fish, solo
- **GIVEN** exactly one player with a raw fish selected
- **WHEN** its card shows
- **THEN** it reads "Candela 20 s: Pescado asado" and "Tendido al sol: Pescao salao"

#### Scenario: Solo, a fish that turned
- **GIVEN** exactly one player, offline, with a raw fish gone pasado and later podrido
- **WHEN** its card shows
- **THEN** it reads "Pescado crudo (pasao)", "Hambre +15" and the time it has left; then "Pescado crudo (podrío)", "Hambre +8", what it does to the stomach and "Podrío: no te lo comas", with nothing about being fresh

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

### Requirement: The lists show what this player can make
The workbench crafting list and the raft work list SHALL list only recipes the local player knows: everyone's, their background's, and those the run taught them. A recipe of another background has no row. When the local player learns a recipe the notice row SHALL read "Aprendiste: <recipe>" (English: "You learned: <recipe>"), and an item whose use teaches a recipe SHALL say "Enseña: <recipe>" on its effect line. One offline player sees the same.

#### Scenario: A solo Médico's bench
- **GIVEN** one offline Médico at the sandbar's workbench
- **WHEN** the list opens
- **THEN** it has a row for Suero casero and for Torcer soga, and none for Maracas de coco

### Requirement: Freshness on the item line
The item line SHALL name the state of the selected stack after the item's name when it is not fresh: "Pescado crudo (pasao)", "Pescado crudo (podrío)"; in English "(turning)" and "(rotten)". The effect line SHALL show what the use gives in that state. Every slot's icon SHALL be tinted for pasado and for podrido food, dimmed or not, and the slot SHALL carry one wisp of smell for pasado and two for podrido, so its state is read without its colour. A fresh stack and an item that never spoils show exactly as before. Solo: one offline player reads it the same.

#### Scenario: A turned fish says so
- **GIVEN** one offline player whose selected slot holds raw fish that is pasado
- **WHEN** the strip draws
- **THEN** the item line begins "Pescado crudo (pasao)" and the effect line reads hunger +15

#### Scenario: What to eat first
- **GIVEN** one offline player on a full stomach, with a fresh crab, one that is pasado and a mango that is podrido
- **WHEN** the strip draws
- **THEN** the pasado crab is tinted and carries one wisp, the mango two and the fresh one none, though the crabs are dimmed

### Requirement: The no-strength line names the breather
The build site line a player with no energy reads (inventory-hud "Build site prompt", until now "Sin fuerzas: come algo.") SHALL read "Sin fuerzas: come o descansa." in Spanish and "No strength: eat or rest." in English, so the player learns that rest gives a little back; it stays short because a prompt line is at most 240 px wide. The line shows and goes exactly as before. Solo the same.

#### Scenario: Solo, no energy at a raft site
- **GIVEN** one offline player with energy 0 next to a raft site whose inputs are in
- **WHEN** the prompt is drawn
- **THEN** its lines include "Sin fuerzas: come o descansa."

### Requirement: The launch prompt names a whole raft
A raft's launch prompt SHALL add the line "Entera: las amarras aguantan." ("Whole: the lashings will hold.") while the raft's integrity is at least 0.9 of its maximum, so the player learns what a full mend buys (crossing "Lashings that hold"). It never shows with the warning or the refusal line. Solo the same.

#### Scenario: Solo at the raft
- **GIVEN** one offline player at a beached raft of maximum 100
- **WHEN** its integrity is 100, then 90, then 89, then 40
- **THEN** the line shows at 100 and at 90 and not at 89 or 40

### Requirement: The prompt steps aside while the player works
While the local player holds a timed interaction on a target that is not a player, or holds at a staged site whose inputs are all in, the interact prompt SHALL show only its first line (at a staged build, the stage's line, since the bar beside it is that stage's), "Sin fuerzas: come o descansa." for whoever builds with no energy left (in the name's place where the build has no stages), and, when there is one, its progress bar line, and SHALL sit with its top edge 14 px under its target instead of over it, inside the prompt's usual bounds, except aboard a vessel and where it would lie on a player ("The prompt never covers a player"). What the player's own hand does where they stand (a line, a net, a spear, a trap) keeps its prompt over their head, so the water or the sand in front of them is seen. A site that goes on by itself after a tap (a fire, a mend, something added to the raft) SHALL keep its prompt where it was, with its bar, at the tap and after it. On release it returns over the target with all its lines.

#### Scenario: One player climbs a palm
- **GIVEN** one player offline at a palm, the prompt over the palm
- **WHEN** they hold interact
- **THEN** the prompt is one line and lies under the palm's position
- **AND** when they let go it is over the palm again

#### Scenario: Over a player
- **GIVEN** a downed teammate being revived
- **WHEN** the reviver holds interact
- **THEN** the prompt stays above the teammate's head

#### Scenario: Solo, at the raft's second stage
- **GIVEN** one offline player with all of the second stage's materials in
- **WHEN** they hold interact
- **THEN** the prompt reads the stage ("Etapa 2/4: …") and that stage's percentage

#### Scenario: Solo, working worn out
- **GIVEN** the same player with no energy left
- **WHEN** they hold interact
- **THEN** "Sin fuerzas: come o descansa." stands between the two for as long as they work so

#### Scenario: Solo, a job that goes on by itself
- **GIVEN** one offline player at a raft's job with its materials in, the prompt over it
- **WHEN** they tap interact and the work begins
- **THEN** the prompt shows the bar and does not move

### Requirement: The launch names who stays
A launch prompt SHALL add one line naming each friend (escape-routes "A launch that leaves a friend ashore") and then each companion who joined the party whom the launch would leave on the island. This covers a built raft's launch prompt and the prompt of a carrier ready to take riders. A companion stays when it stands beyond the route's boarding radius of the launch point, or when the vessel would have no room for it after the players who would ride and the companions before it (the boarding rule). The line comes from the HUD text file and fits one line of the prompt:
- one companion: "Papo se queda";
- two: "Papo y Dayana se quedan";
- more, or two whose names do not fit: "Se quedan 3 en tierra".

With nobody staying there is no line. Each peer works it out from the synced companion bodies and players. The line itself never refuses. With only companions staying the hold still launches; with a friend among them the first press only warns. Solo: only companions, and the hold launches.

#### Scenario: Solo, Papo far from the launch
- **GIVEN** one offline player at the wreck's mended launch, and Papo standing beyond its boarding radius
- **WHEN** the HUD is drawn
- **THEN** the launch prompt's lines include "Papo se queda"

#### Scenario: Solo, Papo beside the launch
- **GIVEN** one offline player and Papo, both at the mended launch
- **WHEN** the HUD is drawn
- **THEN** no stay line shows

#### Scenario: A client sees the warning
- **GIVEN** a host and a client, Papo following them far from the mended launch
- **WHEN** the client works out its launch prompt
- **THEN** it says "Papo se queda", as the host's does

### Requirement: An unknown plant on the HUD
For an unknown plant its party does not know, the selected item's line SHALL show the look's name, the use key and verb, and "¿Qué hará?" in place of the effect line; "lo necesita más" never shows for it. The bag slot shows the look's icon. Once the plant is identified the same slot, line and card show its real name, icon and effects without being reselected.

#### Scenario: Solo, the line tells nothing
- **GIVEN** one offline player with an unidentified noni selected
- **WHEN** the HUD shows its line
- **THEN** the line holds the look's name and "Comer" and no meter change

### Requirement: A refusal line pops in and fades out
A refusal line in the notice row SHALL rise into the row from a couple of pixels lower in whole-pixel steps within about a tenth of a second, and SHALL fade out over its last 0.3 s instead of vanishing. The resting line SHALL neither rise nor fade. The text and how long it shows SHALL not change.

#### Scenario: Solo, nothing to use
- **WHEN** one player offline presses use with nothing in hand
- **THEN** "No tienes na' ahí." rises into its row, holds, and fades out by the end of its 2 s

### Requirement: A slot that gains hops
A strip slot that gains an item, or more of the item it holds, SHALL hop its icon (or its letters) 3 px up and back down over 0.2 s in whole pixels. A slot that loses, or that is shown for the first time after the strip is bound to a body, SHALL NOT hop.

#### Scenario: Solo pick-up
- **WHEN** one player offline takes a second coconut
- **THEN** the coconut's slot hops

#### Scenario: Eating
- **WHEN** the player eats one of two coconuts
- **THEN** the slot does not hop

### Requirement: A chosen slot hops
A strip slot that becomes the selected one and holds an item SHALL hop its icon once, the same hop as a gain. Choosing an empty slot SHALL not hop, and the slot left behind SHALL stay down.

#### Scenario: Solo, picking the knife
- **WHEN** one player offline moves the selection from the coconut to the knife
- **THEN** the knife's icon hops once and the coconut's stays still

### Requirement: The crafting list answers where you look
The highlighted row of the crafting list (bench or raft) SHALL stand a couple of pixels right of the other rows. A choice the list refuses SHALL shake its row sideways in whole pixels for about a quarter of a second and then settle, besides showing the refusal line.

#### Scenario: Solo, short of wood
- **WHEN** one player offline chooses a dimmed recipe at the bench
- **THEN** its row shakes, "Te faltan materiales." shows, and the list stays open

### Requirement: The prompt never covers a player
An interact prompt SHALL NOT be drawn over the drawn body of any player of the run (from the top of the head to the feet line). A prompt whose place over its target would cover a body SHALL go over that body's head, above its name tag and hidden mark, or, for a crossing's rescue point read by whoever is in the water, under that body, and a small sun-yellow chevron SHALL then mark the target, unless it would land on the words of a speech bubble. Ashore it SHALL give way to what lies on a fire as it does to a body: a prompt whose place would cover the sticks or the pot with something on them, or those of the fire it offers to put something on, SHALL go over them, and over each player and each other fire's sticks or pot that it would cover there, or under them and the local player where a window of the HUD or the edge of the screen leaves no room up there. The chevron SHALL mark the target then as well, but not on what cooks: what hangs on the bar, and the pot. The words of what waits for something (an empty rack, a dry rain catcher) SHALL give way to what cooks beside it in the same way. A prompt about another player (to drag, to help, to free) goes over them, and where somebody else's body or what cooks is there, under them, back over them once there is a little room; with no room under them either it stays over them. Whoever rides a vessel at sea, loose or tied down, reads every job aboard in one place, whatever the job and wherever on the deck it is: in the middle, under the drawn hull, with the chevron over the job unless it would land on a rider or on the words of a speech bubble. While the stern line is out, a fish on it or none, that place is at the same height with its right edge 16 px west of the line, for every job, so the float, the fight and the fish that comes out of the water are seen. Where it would lie on a player who swims there, as they are drawn, it goes right under them, and back once there is room again: to cover no player goes before keeping one place. A prompt shown while the local player works keeps its place under its target, but where it would lie on that player it goes under their feet.

#### Scenario: Wood at the feet
- **WHEN** the local player stands by a piece of wood and its prompt shows
- **THEN** the prompt is above the player's head and a chevron marks the wood

#### Scenario: At sea
- **WHEN** a lone rider on the raft is offered "Amarrarse a la balsa"
- **THEN** the prompt is under the raft, clear of the body and the sea ahead

#### Scenario: Solo at sea, from one job to the next
- **GIVEN** a solo rider who walks the deck from the ropes to the sail and to a leak
- **WHEN** each is offered in turn
- **THEN** each prompt is in the same place under the raft, and the chevron is over the job it names

#### Scenario: Solo, tied down in a squall
- **GIVEN** a solo rider tied down, the sail still up and a squall warned
- **WHEN** they are offered "Soltarse de la balsa", and to take the sail in from where they are
- **THEN** both prompts are in that same place under the raft, and none over their head on the sea ahead

#### Scenario: Solo, a fish on the stern line
- **GIVEN** a solo rider who has cast the stern line
- **WHEN** a fish bites, they bring it in and it is landed
- **THEN** no prompt lies on the float at any moment, nor where the fish leaves the water, in either size of letter, and the prompts stand in one place beside the line all the while

#### Scenario: A friend astern
- **GIVEN** a rider aboard who is offered "Amarrarse a la balsa" and a friend who swims off behind the raft
- **WHEN** the friend passes where the prompt stands
- **THEN** the prompt is under the friend and never on them, and goes back to its place once, when they are past it

#### Scenario: Solo, work at the feet
- **GIVEN** a solo player who mends the raft standing under it in the picture
- **WHEN** they hold interact
- **THEN** the plate is under their feet, and no part of it on their body

#### Scenario: Solo
- **WHEN** one player offline reaches anything that shows a prompt
- **THEN** the prompt does not cover that player's body

#### Scenario: Solo, a thought over the job
- **GIVEN** a solo rider whose speech bubble lies over the job they are offered
- **WHEN** the prompt names it under the raft
- **THEN** no chevron is drawn on the words, and it is over the job again once they are gone

#### Scenario: Solo, a fish on the fire from below
- **GIVEN** a solo player who stands right below a lit fire with raw fish in hand
- **WHEN** the prompt offers to put one on, and offers the next while the first roasts
- **THEN** it stands over the sticks both times and does not move between them, clear of the fish and of the player

#### Scenario: Solo, wood right below the fire
- **GIVEN** a solo player, a fish on a lit fire and a piece of wood less than a tile below it
- **WHEN** they walk up to the wood from below
- **THEN** the words that offer it stand over the fish, and the chevron marks the wood all the way until it would be on their own head

#### Scenario: Solo, two fires side by side
- **GIVEN** a solo player who stands right below a fire with a fish on it, and a pot on another fire two tiles to the side and one up
- **WHEN** the prompt offers to take the fish and they walk the last steps up to it
- **THEN** it stands over the fish and the pot all the while, and never drops under their feet

#### Scenario: Solo, an empty rack beside the fire
- **GIVEN** a solo player, offline, with nothing to hang, at an empty rack one or two tiles below a fire with a fish on it
- **WHEN** the rack's words show
- **THEN** no part of them is on the fish nor on the player

#### Scenario: Pulling a friend up the beach
- **GIVEN** a friend who lies downed right below the player who pulls them
- **WHEN** the player reads the prompt to drag them, takes hold and pulls upwards
- **THEN** the prompt is under the friend all the while, and the player is seen whole; when the player stands beside the friend it is over the friend

### Requirement: A long notice shows in two rows
A line on the notice row wider than the row SHALL show whole, broken at its spaces into two rows, the row growing up one row so its bottom stays where one row's is. The row SHALL still report the whole line as shown. A short line keeps the one row.

#### Scenario: Solo, a line wider than the row
- **GIVEN** a 1-player run, offline
- **WHEN** a line half as wide again as the row shows
- **THEN** it shows whole in two rows above the selected item's line

#### Scenario: Solo, the raid leaves its nest
- **GIVEN** a 1-player run on an island with a raid, offline
- **WHEN** the raid line ("¡Los cangrejos, caballero! Pa'l agua o pa' la candela.") shows
- **THEN** it shows whole above the selected item's line

### Requirement: Poison and burn rows
The meters panel SHALL show a row "Envenenao" while its player is poisoned and a row "Quemao" while they are burnt, under the other status rows, each with a bar that empties as its time runs out (ui-shell "Status rows count down"), and drop it when the status ends. Every peer shows them from the synced status flags. A lone player's panel the same.

#### Scenario: Solo poisoned
- **GIVEN** a solo player's meters panel
- **WHEN** they are poisoned, then cured
- **THEN** "Envenenao" shows, then goes

### Requirement: The card says a status's risk
A use whose effect poisons, burns, cuts or brings visions SHALL say it on its card's use line: the status's word ("veneno"), or "A veces veneno" when it is a chance, with what it takes and for how long after it ("A harm says how bad"). The card and the effect line SHALL say each status once, however many of the use's effects can bring it, and only while one of them can reach the player it would land on: the red tide's poison while the red tide is on, a raw fish's on anyone but a Pescador. What picking an item up does reads once on its warning row ("Ojo al cogerlo: quemadura").

#### Scenario: Raw fish
- **GIVEN** a raw fish's card
- **WHEN** it shows
- **THEN** its use line says "veneno" with its odds, "Salud -20" and "30 s"

#### Scenario: Solo, a cooked fish on a clean shore
- **GIVEN** a solo player with a cooked fish on an island without the red tide
- **WHEN** they read its card and its effect line
- **THEN** neither speaks of poison; under the red tide both say "A veces veneno", once

#### Scenario: Solo, a Pescador's raw fish
- **GIVEN** a lone Pescador with a raw fish
- **WHEN** they read its effect line
- **THEN** it says no poison, and says it once under the red tide

### Requirement: The strip marks worn gear
A strip slot holding a worn item SHALL show a small green mark, and the selected item's use verb SHALL read "Quitarse" for a worn item's Ponerse use. Both follow the host's state on a client. Solo alternative: none needed.

#### Scenario: Solo puts the fins on
- **GIVEN** 1 player, offline, with fins selected
- **WHEN** they use them
- **THEN** their slot shows the worn mark and the verb reads "Quitarse"

### Requirement: The player minds what the weather takes
When a weather is warned that would knock off something the local player wears, the player SHALL say so once ("Viene la turbonada: o me quito el sombrero de yarey o se lo lleva el viento."); when the weather takes it they SHALL say that too ("¡Mi sombrero de yarey! Se lo llevó la turbonada pa'l mar."). The lines go in a bubble only that player's peer sees, or on the notice row when the player cannot speak, never while a screen is over the run, and write nothing to the run. Solo alternative: none needed; the watch reads the local player.

#### Scenario: Solo warned and robbed by a squall
- **GIVEN** 1 player, offline, wearing the yarey hat
- **WHEN** a squall is warned, then falls
- **THEN** they say the warning once, and after the squall takes the hat they say it was taken

#### Scenario: A client hears it from its own player
- **GIVEN** a client whose player wears the yarey hat
- **WHEN** the host's sky warns a squall and it falls
- **THEN** the client's player says the warning and then the loss, and the hat is gone from the client's inventory

### Requirement: A tended carrier says what it lacks
While a tended carrier is being fed or mended, its prompt SHALL add a line naming what the step under way takes (its items joined by "o") and how many of that step are in: "Pescado crudo: 1/3" for a player carrying one of them, "Te falta pescado crudo: 1/3" for a player carrying none, broken into two lines when one is wider than the prompt. At any other stage, or once the carrier is spurned, it SHALL add none.

#### Scenario: Out of fish
- **GIVEN** exactly one offline player with no fish beside a freed Vieja who has eaten two fish
- **WHEN** the prompt shows
- **THEN** its need line reads "Te falta pescado crudo: 2/3"

### Requirement: The notice row ranks its lines
Every line the notice row shows SHALL have a rank: a refusal (the answer to the player's own press) above an alert (the raid's warning and its wave, the squall forecast, a found route's hint, which as a page waits for news on show ("News is read between two pages"), the capture's confiscation, a raft the landing took apart, the boatman leaving, a worn hat a squall is about to take or took) above news (a práctica level-up, a recipe learned, the promise, the domino, Ánimo's mark). A line ranked below the one on show SHALL wait in one slot and show, for its own time, when the row comes free, or, for an alert, once the refusal over it has been up for 2 s ("Refused uses"); a line ranked at or above it SHALL show at once, and a lower line it covers that is still up SHALL wait in the slot instead and come back with its whole time, to be read from the start; one that had already been up for more than half of its time counts as read and SHALL not come back. A line of equal rank replaces the one on show, which is dropped. The slot holds one line, the newer of two of the same rank, and a lower line never pushes a higher one out of it. A line that has waited 10 s is dropped. While this peer's picture is covered nothing on the row can be read, so its time and the slot's stand still. The resting line (the selected item's effect line) shows only when no line is on show. Solo the same.

#### Scenario: News waits behind an alert
- **GIVEN** a solo player's notice row showing the squall forecast
- **WHEN** a práctica level-up arrives
- **THEN** the forecast stays on show, and the level-up shows after it ends, for its own time

#### Scenario: A refusal over an alert
- **GIVEN** a solo player's notice row showing an alert of 5 s with 3 s left
- **WHEN** a press is refused
- **THEN** the refusal shows at once, and the alert comes back after it for its whole 5 s

#### Scenario: The raid warning keeps news back
- **GIVEN** a solo player on an island whose raid stands gathered at its nest, the warning on the row
- **WHEN** a level-up arrives and 3 s pass
- **THEN** the warning stays on the row the whole time

#### Scenario: Solo, one already read
- **GIVEN** a solo player's notice row showing an alert of 5 s with 2 s left
- **WHEN** a press is refused
- **THEN** the refusal shows at once and the alert does not come back

#### Scenario: Solo, under the landing's fade
- **GIVEN** a solo player whose picture is covered by the fade for 2 s as a line of 5 s goes up
- **WHEN** the picture clears
- **THEN** the line is still up for its 5 s

### Requirement: Launch warning from a carried item
While the selected item's use starts a route, its line SHALL name who that launch would leave ashore: each friend on the island who would not ride (escape-routes "A launch that leaves a friend ashore"), however far they stand, then each companion the launch would leave, in the a-bordo stay line ("Papo se queda"). Nobody is named while whoever holds it could not leave themself (tired, bleeding). The line never refuses the use; with a friend among them the first press only warns. Solo, only companions can be named.

#### Scenario: A teammate without a board
- **GIVEN** a host holding a rigged board and a client beside them with none
- **WHEN** the host's item line is worked out
- **THEN** it names the client as staying

#### Scenario: Too tired to leave
- **GIVEN** a player at 99 energy with the binoculars in hand and a friend anywhere on the island
- **WHEN** the item line is worked out
- **THEN** it names nobody and says what the binoculars do

### Requirement: A cure shows while it is needed
A strip slot SHALL wear a green frame that breathes once a second, and a small steady cross in its corner, while its item has a use that cures a status the player has now (an effect that cures that status), and SHALL drop both the moment the status ends. With "Reducir destellos" on, the frame SHALL hold steady instead. At sea, where no use is allowed, no slot SHALL wear them, and the player's balsero does not name the thing in the bag as the cure. It is drawing only: it reads the statuses every peer already has, so a solo player, the host and every client see it alike.

#### Scenario: A lone player bleeding with a sábila
- **GIVEN** one offline player carrying a sábila and a coconut, not bleeding
- **WHEN** they start to bleed
- **THEN** the sábila's slot wears the breathing frame and the cross, and the coconut's does not
- **AND** when the bleeding ends the frame and the cross are gone

#### Scenario: Solo, bleeding at sea
- **GIVEN** a lone rider on a crossing who bleeds and carries a sábila
- **WHEN** the strip is drawn
- **THEN** no slot wears the frame; it does once they are ashore

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" is on
- **WHEN** a slot shows a cure
- **THEN** its frame holds one alpha instead of breathing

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

### Requirement: The launch's strength warning
The launch prompt of a built raft or of a carrier ready to ride SHALL add the line "Débil: si caes, nadas poco." ("Weak: fall in, you won't last.") while the player reading it has less than 30 energy: a fall into the sea costs 10, and under 20 a swimmer is the sharks' first choice. Each peer reads its own player. While the player reading it has less Sed or Hambre than a body needs to mend (50) and carries something that really gives it (not what has rotted, nor sea water or rum, nor what they lack the tool to open, nor a plant the party has not named), the prompt SHALL also add "Come y toma antes de zarpar." ("Eat and drink before you sail."), since nothing in the bag can be used at sea. Neither line refuses the launch. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, straight from the build
- **GIVEN** one offline player with 12 energy beside their built raft
- **WHEN** the prompt is drawn
- **THEN** its lines include "Débil: si caes, nadas poco."; with 30 energy it does not

#### Scenario: Solo, thirsty with a coconut in the bag
- **GIVEN** one offline player with 40 thirst and a coconut beside their built raft
- **WHEN** the prompt is drawn
- **THEN** its lines include "Come y toma antes de zarpar."; with 80 thirst and 80 hunger, or with an empty bag, or with nothing but a rotten fish or a bottle of rum, it does not

### Requirement: A gamepad's buttons by its maker's names
Every gamepad button the game names SHALL read as the gamepad used last prints it: Xbox names, PlayStation shapes and names, or Nintendo names, told by the gamepad itself; any other gamepad reads as Xbox. "Cambiar teclas" SHALL let the player pick one of the three instead, kept across launches. The place of each action on the gamepad does not change. Solo the same.

#### Scenario: A PlayStation gamepad
- **GIVEN** a solo player whose last press was on a PlayStation gamepad
- **WHEN** they stand by a coconut with a rain cup selected
- **THEN** the prompt reads "[✕] Recoger Coco" and the item's line shows "[□]"

#### Scenario: A gamepad that passes for another
- **GIVEN** a solo player whose PlayStation gamepad reaches the game as an Xbox one
- **WHEN** they pick "PlayStation" in "Cambiar teclas"
- **THEN** every button is named so at once, and still is after the game starts again

### Requirement: B closes the windows of a run
A gamepad's B SHALL close the crafting list, a sign note or found text, a talk, a choice, a trade and every other window of a run that the pause button closes, and a window that names its closing key SHALL name B on a gamepad (a sign note or a found text names interact, which closes it too). That press SHALL NOT crouch or dive. If the player gave B to interact, B chooses and Start closes, and a window that names its closing key names Start. Solo the same.

#### Scenario: The crafting list
- **GIVEN** a solo player on a gamepad with the crafting list open
- **WHEN** they press B and hold it
- **THEN** the list closes, the run menu does not open and the player stays standing; after letting go, the next press of B crouches

#### Scenario: A client's window
- **GIVEN** a host and a client, the client talking to an NPC with a gamepad
- **WHEN** the client presses B
- **THEN** the talk closes on their screen, and the host sees no crouch

#### Scenario: Solo, B given to interact
- **GIVEN** a solo player on a gamepad who gave B to interact
- **WHEN** a choice opens
- **THEN** its foot names B to choose and Start to close

### Requirement: Crouch on a trigger
On a gamepad the left trigger SHALL crouch and dive while held, as B does, so interact and use can be pressed meanwhile.

#### Scenario: Picking up while hidden
- **GIVEN** a solo player crouched in the brush with the left trigger held
- **WHEN** they press A beside a coconut
- **THEN** they pick it up without standing

### Requirement: The prompt of a press that holds
While one press holds the work ("Un toque en vez de mantener la tecla") and the key is up, the prompt's first line SHALL read "[E] Soltar" with the player's own key, beside the ring or over the bar of what is being done. While something grips the player it reads "[E] Zafarse: un toque".

#### Scenario: What the key does now
- **GIVEN** 1 player building the raft by one press
- **WHEN** the key is up
- **THEN** the prompt reads "[E] Soltar" with the stage's bar

### Requirement: A teammate's hold ring
Over every teammate whose timed hold is under way, every peer SHALL draw the prompt's 10×10 px hold ring, filled as far as that hold has gone: on the host from the hold itself, on a client from the state the host sends. It SHALL be placed like the hidden mark (centred over the body, 3 px above the head or the shown name tag) and SHALL NOT be drawn over this peer's own player, whose ring is its prompt's, nor over a downed player or one who has left the island. The rope mark, the closed eye and the open eye SHALL win over it. The interact prompt and speech bubbles SHALL stack above it as they stack above the other marks. Solo has no teammate, so no ring is drawn over a player.

#### Scenario: A client watches the host climb a palm
- **GIVEN** a host and a client, and the host's player holding interact on a palm with a 2 s climb
- **WHEN** about 1 s has passed
- **THEN** a ring about half full is drawn over the host's player in the client's HUD, and none over the client's own player

#### Scenario: The host watches a client
- **GIVEN** a host and a client, and the client's player holding a timed take-down
- **WHEN** the hold runs on the host
- **THEN** the host's HUD draws a filling ring over the client's player and none over its own

#### Scenario: Solo
- **GIVEN** one offline player holding interact on a palm
- **WHEN** the hold runs
- **THEN** only the prompt's ring fills; no ring is drawn over the player

### Requirement: Rows stay put under the pointer
The crafting list and the raft's list SHALL show what the highlighted recipe asks for in a column of its own, so moving the highlight (by the pointer, the keys or the wheel) never moves a row that is on show and every line of the panel over the keys can hold a name; a highlight on a row out of the panel still scrolls it into view. Solo the same.

#### Scenario: Pointing at a longer recipe
- **GIVEN** a solo player at the hut's workbench, with one listed recipe that has five detail lines and the rest fewer
- **WHEN** the pointer moves onto each row on show, bottom first
- **THEN** each row it points at is highlighted and stays under the pointer, no row moves, and with the long recipe highlighted all five of its lines show

### Requirement: A tap on work that is held says so
When the local player lets go of interact within 0.5 s of pressing it on something that takes a hold and would have accepted it, the HUD SHALL show the notice "Mantén [E] apretá." with the key or button in use. The same notice shows for a tap of the use button on an item whose use takes time. A press that finished, one held longer, one on a site still missing materials, and one on work that goes on by itself after a press (a fire, the raft's jobs) show nothing new, and once the player has held a press for that long, one tap of theirs does not bring it again, but two taps within 4 s on the same thing do. With a fish on the stern line it says to hold and when to ease: "Mantén [E] y afloja cuando tire." When the same tap put materials in ("What a press put in is said"), this notice comes after that one instead of replacing it. Solo the same.

#### Scenario: Solo, a tap on a palm
- **GIVEN** one offline player at the foot of a palm with coconuts
- **WHEN** they tap interact for 0.2 s
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, they already know
- **WHEN** the same player holds for a second and lets go, or holds until the coconut comes down
- **THEN** no such notice shows

#### Scenario: Solo, a fire
- **GIVEN** one offline player at a fire site with its wood and tinder in
- **WHEN** they tap interact
- **THEN** no such notice shows and the fire is built with the button up

#### Scenario: Solo, somebody to talk to
- **GIVEN** one offline player who has filled rings before
- **WHEN** they tap twice within 4 s on something that must be held
- **THEN** the notice reads "Mantén [E] apretá."

#### Scenario: Solo, a fish on
- **GIVEN** one offline player at sea with a fish on the stern line
- **WHEN** they tap interact at the line
- **THEN** the notice reads "Mantén [E] y afloja cuando tire."

### Requirement: A thief is named
When a creature takes an item out of a player's bag, the HUD of that player alone SHALL show on the notice row, as an alert, which creature took it and what it took ("Gaviota te llevó: Coco."). The first theft of each kind of thief in a run adds how to keep the next one, from the creature's data (`theft_tip`), when it has one. The host tells the robbed player's peer; a theft from the ground shows nothing. Solo the same.

#### Scenario: Solo, a gull and the coconut
- **GIVEN** one offline player whom no gull has robbed before, in this run or an earlier one, working with a coconut in the bag
- **WHEN** a seagull swoops and takes it
- **THEN** the notice reads "Gaviota te llevó: Coco. Espántala primero, o lleva la comida en una jaba amarrá."
- **AND** the next coconut a gull takes reads "Gaviota te llevó: Coco." alone

#### Scenario: A client is robbed
- **GIVEN** a host and a client
- **WHEN** a seagull takes the client's coconut
- **THEN** the client's notice names it and the host's shows nothing

#### Scenario: What the gull's card says is what it does, solo
- **GIVEN** one offline player with a coconut in the last slot of the bag, another item selected, 4 tiles from a gull's nest, and then the same coconut in a tied bundle
- **WHEN** the gull looks for food
- **THEN** it takes the loose one and leaves the bundle, as its card and the libreta's note say

### Requirement: A keepsake's card says its effect
The item card of a keepsake that has no description SHALL show the keepsake's effect in the player's language, in the place of the description. Solo the same.

#### Scenario: Solo, a keepsake on the card
- **GIVEN** one offline player with a keepsake in the selected slot
- **WHEN** they hold the card button
- **THEN** the card reads the keepsake's effect

### Requirement: A weapon's card says its hit
The item card of a weapon SHALL have a row with the damage of one hit and of one hit on a creature that has not noticed anyone, both as the fight counts them for the player holding the card (their background's factor included), then how far it reaches when that is past a hand's reach, and that it leaves a creature bleeding when it does. An item that is no weapon has no such row. The same with exactly 1 player offline.

#### Scenario: Solo, the machete and the knife
- **GIVEN** exactly one player, offline, with a machete and a knife
- **WHEN** each card shows
- **THEN** the machete's says "Golpe: 20 · sin que te vea: 60" and the knife's "Golpe: 10 · sin que te vea: 50"

#### Scenario: Reach and cuts
- **GIVEN** a spear and a broken bottle
- **WHEN** each card shows
- **THEN** the spear's says it reaches 2 steps and the bottle's that it leaves a creature bleeding

#### Scenario: Not a weapon
- **GIVEN** a coconut
- **WHEN** its card shows
- **THEN** there is no hit row

### Requirement: What raft work does
The raft's work list SHALL show, for the highlighted mend, fitting or tie, what it brings to the raft in lines of their own before what it asks for, read from the recipe's own numbers. A mend that would pass the raft's maximum says how much of it would be of use. A new fitting that uses existing stats needs no script change. The same with exactly 1 player, offline.

#### Scenario: Solo, a fitting
- **GIVEN** one offline player at the work list of a beached raft
- **WHEN** they highlight the defensas
- **THEN** the first line under the rows reads "Golpes de piedra: -25%", and what they cost follows

#### Scenario: Solo, a mend that is too much
- **GIVEN** one offline player at a raft at 83 of 100
- **WHEN** they highlight the mend
- **THEN** its line reads "Balsa +35 (cabían 17)"

### Requirement: Raft work done is said
When a mend, a fitting or the tie is finished, every peer SHALL say so on its notice row, with the integrity it added when it added any, and show the puff of a finished build. A tie finished after the storm came in says nothing. Alone, the one player sees both.

#### Scenario: Solo, the mend is done
- **GIVEN** one offline player mending a raft at 83 of 100
- **WHEN** the work is finished
- **THEN** the raft is at 100 and the notice row reads "Listo: Remiendo (Balsa +17)"

### Requirement: A launch says what work it loses
While a raft that can launch has an unfinished job with work done on it, and the launch has the button (the player cannot take the job further, escape-routes "Raft work comes before the launch"), its launch prompt SHALL say that the work would be lost. It never refuses the launch. A job with only materials in it adds no line, because they come back. The same with exactly 1 player, offline.

#### Scenario: Solo, half a mend
- **GIVEN** one offline player whose raft at 48 of 100 has a mend half worked
- **WHEN** the lines of the launch's prompt are drawn
- **THEN** they include "El arreglo a medias se pierde."

### Requirement: The list says what a recipe is for
While the crafting list is open, at a bench or at a raft, it SHALL show the highlighted recipe's description whole, in the player's language, in a window beside the list that follows the highlight. Every recipe SHALL have a description in Spanish and in English that fits the screen at either letter size. Drawing only. The same with exactly 1 player, offline.

#### Scenario: Solo, moving through the list
- **GIVEN** one offline player with the bench's list open
- **WHEN** they move the highlight from the fire to the snare
- **THEN** the window beside the list changes from the fire's words to the snare's, which name the hutía

#### Scenario: Large letters
- **GIVEN** the letters set to large
- **WHEN** the recipe with the longest words is highlighted
- **THEN** they are shown whole, beside the list and inside the screen

### Requirement: Full and free slots tell apart
The strip SHALL change a slot's look on the frame its content changes: from the dark hollow to the lit well when the first item goes in, and back when the last one leaves, so how much room is left reads without counting. Drawing only. Solo the same.

#### Scenario: A slot fills and empties, solo
- **GIVEN** a solo run, offline, with exactly 1 player and an empty inventory
- **WHEN** they pick up a coconut and a piece of driftwood, and then spend the driftwood
- **THEN** screen slots 1 and 2 light up, slot 3 stays dark, slot 2 goes dark again when the driftwood is spent, and the ring stays on the selected slot throughout

### Requirement: Throw key on the item line
With no teammate within 1 tile, and one within 6 tiles and 50 degrees of the way the player is drawn looking, the give button SHALL throw one unit of the selected item to the nearest such teammate after the same hold, and the item's line SHALL end with the key, "Lanzar" and their name in the place of "Soltar". Looking elsewhere, and always with exactly 1 player, the button sets the stack down as before. A throw the host makes and the teammate catches floats "+1 <item>" over them.

#### Scenario: Turning to a friend
- **GIVEN** a player with a coconut selected and Papo 4 tiles to their right
- **WHEN** they look left, and then right
- **THEN** the line ends "[G] Soltar", and then "[G] Lanzar: Papo"

#### Scenario: Solo
- **GIVEN** a 1-player run with a coconut selected
- **WHEN** the player looks any way and holds the give button
- **THEN** the line ends "[G] Soltar" and the stack lies at their feet

### Requirement: The card of a spent keepsake
The card of a keepsake that gives a free revive SHALL say, once that revive stood its holder up this run, the keepsake's own spent words ("Ya te levantó una vez en este viaje. De aquí pa'lante, cuídate tú.") in place of what it does. The host SHALL keep for the rest of the run that the revive was spent, also in a run kept for later, and in co-op tells the saved player's own peer with the line it already sends. A line about the fall it saved them from (off a cliff, through a rotten plate) SHALL wait until the medal's own line has been read. The words are the keepsake's data in Spanish and English. Any other keepsake's card does not change.

#### Scenario: Solo, before and after
- **GIVEN** exactly one player, offline, carrying the Medalla
- **WHEN** they read its card, are stood up by it, and read it again
- **THEN** the first card says it stands them up once a run, and the second that it already did

#### Scenario: Solo, a fall
- **GIVEN** exactly one player, offline, carrying the Medalla, with 8 of Salud
- **WHEN** they step off a cliff and the medal stands them up
- **THEN** the notice row says the medal did, and that they fell only after it

#### Scenario: A client's card
- **GIVEN** a host and a client who carries the Medalla
- **WHEN** the medal stands the client's player up
- **THEN** the card on the client's screen says that it already did

#### Scenario: Another day
- **GIVEN** exactly one player, offline, who left the run for later after the medal worked
- **WHEN** it goes on
- **THEN** the card still says it is spent

### Requirement: A tool's words say what it does
The words the tuning has for a capability SHALL be true of the simulation in both languages and SHALL read as a sentence wherever they are shown: the card's "Sirve pa' ...", a use's and a recipe's "con qué ..." and a refusal's "Te falta con qué ...". The compass and the charts SHALL each say that they hold the course with the other. What only a knife does SHALL name the knife ("cortar a cuchillo", "do knife work"). The sunglasses SHALL promise the glare and nothing against Calor. A refusal SHALL fit the notice's two rows. Solo the same.

#### Scenario: Solo, a compass alone
- **GIVEN** one offline Pescador at sea on the raft with only a compass, then only the charts, then both
- **WHEN** the current pushes
- **THEN** only with both does the raft hold its course, and the compass's card reads "saber dónde queda el Norte (con las cartas, aguantas el rumbo)"

#### Scenario: Solo, a tire with no knife
- **GIVEN** one offline player with a tire in hand, rope and no knife
- **WHEN** they use the tire
- **THEN** the line reads "Te falta con qué cortar a cuchillo."

### Requirement: An item's words are true
What a food, a drink or a medicine says of itself SHALL hold in the run: the bait names each kind of creature that dozes off with it and no other, the can each kind of tool that opens it, the aloe the sting it cures, the coconut what is lost by cracking it on a rock, the rum its second swig in a row; an item that can be had in several places names none of them as its own. A tip for the thirsty SHALL be something that can be done: at sea nothing carried is drunk. In Spanish and in English, the same alone.

#### Scenario: Solo, reading the bait
- **GIVEN** one offline player with a sleepy bait
- **WHEN** they read its card
- **THEN** it names the crab nest, the fisherman's dog, the reef shark and the bull shark, the ones the game lets take it

#### Scenario: The tip for the thirsty
- **GIVEN** a 1-player run lost to thirst
- **WHEN** the summary gives its tip
- **THEN** it says to drink from what there is ashore, or to drink before setting off

### Requirement: A weapon's line names the key that hits
Ashore, the item line of a weapon SHALL name the key that hits ("[Espacio] Pegar", "[Space] Hit") for the device in use, after its use and before the give or drop key. At sea, where nobody swings, it does not. Solo the same.

#### Scenario: Solo, a weapon in hand
- **GIVEN** a solo player on an island with the machete in hand, on the keyboard
- **WHEN** the strip is drawn
- **THEN** the line reads "Machete · [Espacio] Pegar · [G] Soltar"

### Requirement: The crafting list says how long the work takes
The highlighted recipe's lines SHALL end, for work of 4 s or more, with how long it takes this player as they are now ("Toma 20 s", "Takes 20 s"), and in the same line what it takes from them, from 5 points up ("Toma 20 s · Energía -10"): their tools, skill, wet hands and strength counted, as the work itself counts them; wet hands that make it longer are named ("Toma 45 s, manos mojás"). To whoever has no energy left it says so under it. A fire or a rain catcher, built where the player stands, says it too; what is built in stages does not. Solo the same.

#### Scenario: Solo, rested and worn out
- **GIVEN** a solo player at the bench with "Torcer soga" highlighted
- **WHEN** they are rested, and then with no energy left
- **THEN** it says "Toma 20 s · Energía -10" and then "Toma 80 s", with "Sin fuerzas: come o descansa." under it

#### Scenario: Solo, the first fire
- **GIVEN** a solo player at the bench whose list has just opened on "Fogata"
- **WHEN** they have no lighter, and then with one in the bag
- **THEN** it says "Toma 30 s" and no energy, since a Fogata costs none, and then nothing about time

### Requirement: A long hold says its seconds
A prompt whose hold takes this player 4 s or more SHALL say them before the hold begins, rounded up, at the end of what it names ("[E] Armar Fogatica (12 s)"; in brackets already, "candado (suena, 8 s)"). They are the seconds the ring counts, tool and skill included, whoever sets them: the thing, a structure (a pot on the fire) or what is in the hand (a line, a net). They stand in one pair of brackets with why wet hands make them longer and with the energy the hold takes ("A hold says its price"). They never cost the prompt one row more. A shorter hold says no seconds. Solo the same.

#### Scenario: Solo, the fogatica
- **GIVEN** a solo player with driftwood and dry grass on clear sand
- **WHEN** the prompt offers the fogatica, and again with a lighter in the bag
- **THEN** it reads "[E] Armar Fogatica (12 s, Energía -10)" and then "[E] Armar Fogatica"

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

### Requirement: No line covers what a press does
At either size of letters the interact prompt and what the local player says SHALL NOT share a place with the line under the objective about resting, nor with each other: the prompt steps under that line, and what is said under the player moves clear of the prompt. With no such line on show nothing moves. The rule holds for exactly 1 player.

#### Scenario: Solo beside the raft, by day
- **GIVEN** one offline player with large letters beside a finished raft, in the sun
- **WHEN** the line says where to wait for the night
- **THEN** the raft's prompt stands under it, and its first row reads whole

#### Scenario: Solo, a word as the launch begins
- **GIVEN** one offline player whose line hangs under them
- **WHEN** the prompt of the work that begins goes there
- **THEN** both can be read

### Requirement: What a press put in is said
When a player's press on a build site or a raft's job, or their choice in the raft's list, puts materials in, that player's notice row SHALL say what went in, in the recipe's order, with the sound of a thing set down: "Pusiste: Madera de la costa x4, Cámara x1, Soga x3". A heavy find that goes in from their hands is said in the same words. When a heavy find is among what went in, its weight is heard in place of a thing set down (audio "A heavy find goes in with its weight"). In co-op the host tells only the player who pressed. Solo the same.

#### Scenario: Solo, at the raft's site
- **GIVEN** one offline player with 4 driftwood, 1 inner tube and 1 rope at the raft's empty site
- **WHEN** they press interact
- **THEN** the row reads "Pusiste: Madera de la costa x4, Cámara x1, Soga x1" ("Put in: Driftwood x4, Inner tube x1, Rope x1") and a thing set down is heard

#### Scenario: Solo, too much for one row
- **GIVEN** a press that puts in more kinds than the notice row can hold at the letters' size in use
- **WHEN** the line is drawn
- **THEN** it takes the short names of the objective row, and if that is still too long ends "y 2 más" ("and 2 more"), inside the row

#### Scenario: Only who pressed
- **GIVEN** a host and two clients at a raft's mend, the first client with a rope
- **WHEN** the first client presses
- **THEN** its row says the rope went in, and the host's and the other client's rows say nothing

#### Scenario: Solo, a motor and its ropes
- **GIVEN** one offline player with 2 ropes at the raft's motor job, and a wreck motor lying by the raft
- **WHEN** they press interact
- **THEN** the row says that the motor and the ropes went in, and `heavy_drop` is heard once with no `put_down`

### Requirement: A press with nothing it needs says so
When a player presses at a build site or a raft's job that has no work ready and nothing of theirs goes in, their notice row SHALL say "No traes na' de lo que falta." ("You have nothing it needs.") with the refuse sound. A press that goes on with work says nothing. In co-op only the player who pressed reads it. Solo the same.

#### Scenario: Solo, an empty bag
- **GIVEN** one offline player with an empty bag at the raft's site, which still lacks a tube
- **WHEN** they press interact
- **THEN** the row reads "No traes na' de lo que falta." and the refuse sound is heard

### Requirement: No prompt for who rests
The HUD SHALL show no interact prompt while the local player rests (a siesta, the night, a bed, the wait in the shade) or sits at the dominoes table: any key gets them up, and the press that does SHALL do nothing else, E among them. What its button begins with the hands or the voice (interact, use, give, attack, the item's card, the quick chat, a slot, a crouch, a run) waits until it is let go and pressed again; a second press while they still lie there gets them up too, and no more. A direction gets them up and walks, because it is held to go somewhere, and the keys of the menu, the map and the window keep their work. A window of the run that was left open (the list of a bench or a raft, a locker, a trade, a choice, a talk, a sign's note) SHALL close as its player lies down, so none of them answers that press in the dark, and a page of the libreta is not put away by it. The host SHALL keep to it for every player, a guest too: who rests takes, holds and strikes nothing, and an interact that is down as they get up is spent until it is let go. Work that went on by itself before they lay down (a craft at a bench, a build that asks for no holding) goes on beside them, as the offer to lie down counts it (survival-meters "What goes on beside a sleeper is in the offer"). The prompt and its button are back as soon as they are on their feet; it is drawn once the picture is clear (ui-shell "No words over closed eyes"). Each peer decides what it draws for its own player, and solo is the same.

#### Scenario: Solo, at the dominoes table
- **GIVEN** a solo player at the dominoes table with a companion, within 1 tile of the box
- **WHEN** the HUD is drawn
- **THEN** no prompt shows, and it shows again once they are on their feet

#### Scenario: Solo, the pot on the fire
- **GIVEN** one offline player asleep beside a lit fire with the pot on it
- **WHEN** they press interact, hold it for a second and let go
- **THEN** they are on their feet and the pot is still on the fire
- **AND** the next press takes it

#### Scenario: Solo, with something in the hand
- **GIVEN** one offline player asleep with food selected, hungry, and a crab in reach
- **WHEN** use, give, attack, or the key of another slot gets them up
- **THEN** nothing is eaten, set down or struck, and the same slot is selected

#### Scenario: Solo, asleep by the workbench
- **GIVEN** one offline player asleep under the hut's roof, beside its workbench
- **WHEN** interact gets them up
- **THEN** its list does not open, and opens at the next press

#### Scenario: Solo, the bench's list left open
- **GIVEN** one offline player under the hut's roof at night, the bench's list open on a rope that they have everything for
- **WHEN** they lie down with the rest button, and then press interact
- **THEN** the list closes as they lie down, the press gets them up, and no rope is begun

#### Scenario: Solo, a page half read
- **GIVEN** one offline player at the dominoes table with a companion, a page of the libreta on show
- **WHEN** interact gets them up
- **THEN** the page is still there for the time it has left, and the next press with nothing else to do puts it away

#### Scenario: Solo, a rope already begun
- **GIVEN** one offline player who has just begun a rope at the bench
- **WHEN** they lie down beside it for as long as it takes
- **THEN** the rope is in their bag, and they still lie there

#### Scenario: A guest with the list open
- **GIVEN** a guest by a bench with its list open on a rope that they have everything for
- **WHEN** the host lets them lie down, and interact gets them up
- **THEN** the host begins no rope for them

#### Scenario: A guest's press that was on its way
- **GIVEN** a guest asleep beside a thing that can be picked up, whose interact reaches the host while they still lie there
- **WHEN** the host gets them up with that button still down
- **THEN** the thing stays where it is on both screens until they let go and press again

### Requirement: What the hands are making at the bench
While this peer's own player makes something at a workbench, a small window at their feet SHALL show the recipe's name, a bar and its percentage, with the crafting list closed or open. When the work ends with the player out of the bench's reach, the notice row SHALL say "Te fuiste del banco: eso se empieza de nuevo.". A finished work says nothing of that. Exactly 1 player, offline, the same.

#### Scenario: Solo, walking off
- **GIVEN** one offline player halfway through a rope at the bench, the window at 50 %
- **WHEN** they walk three tiles off
- **THEN** the window goes and the notice says the work was left

### Requirement: A ring for what the hand does
The hold ring SHALL fill for every hold whose time is above 0 for this player, whoever sets that time: the thing, the tool in hand, or what the hand does by itself. Exactly 1 player, offline, the same.

#### Scenario: Solo, at a line
- **GIVEN** one offline player fishing from the shore with a line
- **WHEN** half its wait has passed
- **THEN** the ring by the prompt's key is half full

### Requirement: A tap that sets nothing down says so
When the give button is let go before its hold is over (0.4 s, "Give button") with something selected, the notice row SHALL say to hold it, and nothing is put down. With "one press" on, a press does it as before. Exactly 1 player, offline, the same.

#### Scenario: Solo
- **GIVEN** one offline player with a coconut selected
- **WHEN** they tap G
- **THEN** the coconut stays and the notice says to hold G

### Requirement: No use points at the card
Pressing use on an item that has no use SHALL say so and name the card button ("Eso no se usa así: mira su ficha, [V]."); on a phone, where the card opens by touch, only that it has no use. Exactly 1 player, offline, the same.

#### Scenario: Solo, using driftwood
- **GIVEN** one offline player with driftwood selected
- **WHEN** they press F
- **THEN** the notice points at V

### Requirement: A whole raft's work point
While the beached raft is at its maximum its work point SHALL read "Ponerle algo a la balsa" instead of "Arreglar la balsa", and its list SHALL open on the first row the raft can still take. Exactly 1 player, offline, the same.

#### Scenario: Solo, with a chest already on it
- **GIVEN** one offline player at a whole raft that has the first fitting of the list
- **WHEN** they open its list
- **THEN** the row highlighted is one the raft does not have

### Requirement: A fire underfoot is seen
A fire a player stands on SHALL be drawn over that player's body, on every peer, and what is on it with it: the sticks and what hangs on them, and the pot. It is there one row past the feet of whoever stands on it, of the lowest of them when they are more, and no nearer to us: whoever and whatever stands in front of it and of them (nearer the bottom of the screen), another player, a palm or another fire, SHALL cover it as they cover anything, while whoever stands on it is still behind the flame. Only the order changes: the fire, its light, its smoke and its reach stay where they are. Exactly 1 player, offline, the same.

#### Scenario: Solo, lighting one where they stand
- **GIVEN** one offline player who lights a small fire where they stand
- **WHEN** it catches
- **THEN** its flames are seen before they take a step

#### Scenario: Solo, a fish on the fire they stand on
- **GIVEN** one offline player who stands on a lit fire and faces away from us
- **WHEN** a fish roasts on its sticks
- **THEN** the sticks and the fish are drawn over their head and not behind it

#### Scenario: Two at one fire
- **GIVEN** a host and a client, one with their feet on a fire with a fish on its sticks
- **WHEN** the other stands 12 px below that fire
- **THEN** on both screens the flame, the sticks and the fish are before the one who stands on it and behind the one in front

#### Scenario: Solo, another fire in front
- **GIVEN** one offline player who stands on a lit fire, with another fire a tile below
- **WHEN** they are drawn
- **THEN** the fire they stand on is before them, and the other one is before that

### Requirement: A long use says its seconds
The item line SHALL add the seconds of the use it offers when the use takes 4 seconds or more: "Coco · [F] Beber (6 s)". A shorter use says none.

#### Scenario: Solo, a coconut in hand
- **GIVEN** one thirsty offline player with a coconut and nothing to open it
- **WHEN** they hold it
- **THEN** the line says it takes 6 seconds

### Requirement: Nobody hits from the ground
While the player lies on the ground the item line SHALL NOT offer to hit with a weapon in hand.

#### Scenario: Solo, down with a machete
- **GIVEN** one offline player who falls with a machete in hand
- **WHEN** they read the line
- **THEN** it names the machete and offers no blow

### Requirement: On the ground the bag shows what gets you up
While the player lies on the ground with nobody to help, every slot whose item would not stand them up SHALL be dimmed and no slot SHALL be marked as a cure. Trying to use such an item SHALL say what does: clean water, a suero or a coconut they can open. Rum, beer, sea water and dirty water are drinks too, and get nobody up.

#### Scenario: Solo, a sábila and a cup
- **GIVEN** one offline player on the ground, bleeding, with a sábila and a cup of rainwater
- **WHEN** they look at the bag
- **THEN** only the cup is lit

#### Scenario: Solo, the sábila tried anyway
- **WHEN** that player tries to use the sábila
- **THEN** the notice reads "En el suelo na' más te levanta agua limpia, un suero o un coco que puedas abrir."

### Requirement: A notice waits for the picture
While the shell's fade covers a player's screen (an arrival's black, a sleeper's closed eyes), the time of the line on their notice row, and of the line that waits behind it, SHALL not run, nor SHALL a line of several pages turn its page. A theft's tip SHALL stay with the line of the next theft by the same kind of animal while the line that first carried it is on the row or waiting, and SHALL not be said again in the run after that. This holds the same with exactly 1 player, offline.

#### Scenario: The fork, on arrival
- **GIVEN** one offline player whose raft reaches an island where the way splits ahead
- **WHEN** the black lifts
- **THEN** the line that says so has its whole reading time

#### Scenario: Two gulls
- **GIVEN** a player no gull has robbed in this run
- **WHEN** two gulls take food at the same moment
- **THEN** the line on show names the second theft and still says how to keep the food

### Requirement: Pages wait their turn
What takes one or more pages to say on the notice row (a found route's hint, the fork ahead and what is still to be seen beyond it, what a lookout shows) SHALL be shown at least 6 s a page, and as long as the row's own reading time when that is longer, in the order it was said, each once the row has no alert on it. No page's time SHALL run while the screen is covered. An alert SHALL still go over a page at once; a page covered so before it was on show for 3 s SHALL be shown again, once. The same with exactly 1 player, offline.

#### Scenario: Solo, a way off in sight and a fork ahead
- **GIVEN** one offline player landing on an island with a stranded almendrón in sight and a fork ahead
- **WHEN** the picture comes
- **THEN** they read all of the almendrón's hint, and then all of the fork's line

#### Scenario: Solo, crabs in the middle of a hint
- **GIVEN** one offline player whose row has shown a hint for a second
- **WHEN** the crabs come
- **THEN** the row says so at once, and says the hint again after it, once

#### Scenario: Solo, a long hint
- **GIVEN** one offline player who finds the mangrove's skiff, whose second page takes longer than 6 s to read
- **WHEN** the row shows it
- **THEN** it stays as long as the row's own count says it takes to read

### Requirement: A use that waits for something names it
When the use button is refused because of a condition of the item in hand, the notice row SHALL say what the use waits for, and SHALL NOT read a bare "Ahora no se puede.". A use that takes other things from the bag names those still missing, by the items' own names, for each use of the item that waits only for things from the bag ("Te falta: chismosa seca, o madera de la costa y trapo."). A use that waits for a weather names the weather, unless it starts a way off that this island does not have: then it says that it is no good here. The words are worked out on the player's own screen, and nothing is sent. Exactly 1 player, offline, the same.

#### Scenario: Solo, sugar with nothing to stir it into
- **GIVEN** one offline player with sugar in hand and no cup of rainwater
- **WHEN** they press the use button
- **THEN** the notice reads "Te falta: vaso de agua de lluvia." and the sugar stays

#### Scenario: Only what is still missing
- **GIVEN** a player with the fuel drum in hand and a rag in the bag
- **WHEN** they press the use button
- **THEN** the notice names the empty chismosa, or the driftwood, and not the rag

#### Scenario: Every item of the game
- **GIVEN** one offline player on dry land by day
- **WHEN** each item of the game, alone in the bag, is used
- **THEN** none of them answers "Ahora no se puede."

### Requirement: A use that leaves the island says so and is held
An item whose use starts a way off the island SHALL name it on the bag line by where it takes the player ("Irse a nado" for the binoculars, "Zarpar" for the sail board), and the use SHALL be a hold of 1.5 s. A tap changes nothing and reads that the key is held. With "Un toque en vez de mantener la tecla" on, as on a phone's first launch, the tap begins the 1.5 s by itself, the ring on the slot shows them, and a second tap before they are over stops it. Exactly 1 player, offline, the same.

#### Scenario: Solo, a tap to look through the binoculars
- **GIVEN** one offline player, rested, on a clear day, with the binoculars in hand and "Un toque en vez de mantener la tecla" off
- **WHEN** they tap the use button
- **THEN** they are still on the island, and the notice says to hold it

#### Scenario: Solo, one press instead of holding
- **GIVEN** exactly one offline player with that option on and the binoculars in hand
- **WHEN** they tap the use button, and tap it again within 1.5 s
- **THEN** they are still on the island; with no second tap they swim for the next cay

#### Scenario: Solo, held
- **WHEN** they hold it for 1.5 s
- **THEN** they swim for the next cay

### Requirement: A notice of two rows is not cut by an open window
While a window open over the run reaches down to where the first row of a notice of two rows stands, such a notice SHALL stand lower, on the selected item's line, which waits until the notice goes. A notice of one row, and one with no window over it, SHALL stand where it did. The same with exactly 1 player, offline.

#### Scenario: Solo with the crafting list open
- **GIVEN** exactly one player offline with the crafting list open
- **WHEN** a notice of two rows comes
- **THEN** both rows are read whole under the list, the item's line is not drawn meanwhile, and it is back when the notice goes

### Requirement: The raft's work says where she sails from
While this player's goal row says to set off, and the raft's work does not come before her launch for them, the prompt of a built raft's work point, and of a job laid on her, SHALL add the line "Pa' zarpar, párate más al <rumbo>." ("To set off, stand farther <heading>."), where the heading is the way from the player's cell to the raft's own, one of the eight the game names. The launch answers only round that cell. The line is not there while the goal is to mend her or she refuses another trip, while the player has something in the bag for the job on her, while the goal is to wait for the dark or for the hurricane, nor at the launch itself. A player the guard leads away is shown no prompt. Solo the same.

#### Scenario: Solo, ready to go
- **GIVEN** one offline player at night beside a beached raft at 100 of 100, with the goal to set off
- **WHEN** they stand on any cell she is drawn on where her work has the button, and walk the way the line says, cell by cell
- **THEN** the prompt becomes "[E] Zarpar en la balsa", without that line

#### Scenario: Solo, she needs mending
- **GIVEN** the same player with the raft at 40 of 100, and then at 10
- **WHEN** the prompt of her work is drawn
- **THEN** the line is not there

#### Scenario: Solo, a loose raft on the last bar
- **GIVEN** the same player on the last sandbar with the raft at 40 of 100 and nothing to mend her with, so the goal is to set off
- **WHEN** the prompt of her work is drawn
- **THEN** the line is there, and with a rope in the bag, when the goal is to mend her, it is not

#### Scenario: Solo, a job with nothing for it
- **GIVEN** the same player with the raft at 100, "Toldo" laid on her and nothing for it in the bag
- **WHEN** the prompt of the job is drawn
- **THEN** the line is there, and once they carry one of its materials it is not

#### Scenario: Led away
- **GIVEN** a player a soldier leads past the raft
- **WHEN** their HUD is drawn
- **THEN** it shows no prompt

### Requirement: One name for a way off
The item card SHALL name a use that starts a way off the island with the same words as the bag line ("Irse a nado", "Zarpar"). Exactly 1 player, offline, the same.

#### Scenario: Solo, the binoculars' card
- **GIVEN** exactly one offline player with the binoculars selected
- **WHEN** they open the card
- **THEN** its use begins with "Irse a nado", as the line over the bag does

### Requirement: A whole raft with a name
The work point of a beached raft at its maximum SHALL read "Ponerle algo a" and the raft's name when it has one ("Ponerle algo a La Ya Casi"; "Fit something to La Ya Casi"), and "Arreglar" and the name while there is something to mend. Exactly 1 player, offline, the same.

#### Scenario: Solo, a whole raft with a name
- **GIVEN** one offline player whose raft is called La Ya Casi
- **WHEN** they stand at its work point with the raft at 100, and with it at 40
- **THEN** the prompt reads "[E] Ponerle algo a La Ya Casi", and "[E] Arreglar La Ya Casi"

### Requirement: News is read between two pages
A page waiting for the notice row SHALL NOT go over news that is on show (a level gained, a recipe learned, what the landing cost the raft): it comes when the news has had its time. An alert SHALL still go over both at once, and a page that answers the player's own press SHALL still show at once. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a level gained at sea
- **GIVEN** one offline player landing with a level gained at sea on an island that has a way off to tell of and a fork ahead
- **WHEN** the picture comes
- **THEN** they read the level for all its time, and then the pages, one after the other

#### Scenario: Solo, news in the middle of a page
- **GIVEN** one offline player reading the first of two pages
- **WHEN** they gain a level
- **THEN** the page ends, the level is said for all its time, and the second page comes after it

#### Scenario: Solo, crabs over news
- **GIVEN** one offline player reading that they gained a level, with a page waiting
- **WHEN** the crabs come
- **THEN** the row says so at once, and then the rest

### Requirement: The prompt walks to its place
When the interact prompt goes to another place over the same thing (from over the head to under the work as a hold starts, and back as it ends), its drawing SHALL walk there in about a tenth of a second instead of jumping, unless its straight way lies over a player's body: then it SHALL be there at once, as a bubble that changes side is. A prompt that appears, or that names another thing, SHALL rise 2 px into its place. A camera or a target that moves, and a prompt that gains or loses a line, are no jump. The prompt's rect SHALL be the final one from the first frame, so clicks, the pieces that keep clear of it and the press itself wait for nothing. A speech bubble that has to give way to the prompt SHALL walk to its new place too, and the change floats over a player SHALL start above a prompt that stands in their way. Drawing only. Solo the same.

#### Scenario: Solo, a hold starts
- **GIVEN** a solo player, offline, beside a palm with the prompt over it, nobody between that place and the one under it
- **WHEN** they hold interact
- **THEN** the prompt's drawing walks to its place under the work within 0.1 s, and the hold counts from the press

#### Scenario: Solo, walking past two things
- **WHEN** a solo player, offline, walks from one pick-up to the next
- **THEN** the prompt rises 2 px into its place over the second one

#### Scenario: Solo, what the climb cost
- **GIVEN** a solo player, offline, with the prompt over their head
- **WHEN** "-5 Energía" floats over them
- **THEN** it rises from above the prompt and no part of it is behind the prompt

#### Scenario: Solo, standing between the two places
- **GIVEN** a solo player, offline, below a palm, whose body lies between the prompt's place over it and the one under it
- **WHEN** they hold interact, and when they let go
- **THEN** the prompt is at its other place from one frame to the next, and no frame has its plate on the body

### Requirement: A hold ends with a finish
When a timed hold is seen through, its full ring SHALL show in cream and 1 px bigger for 0.1 s where it was, even when the prompt goes with the work. With "Reducir destellos" on it keeps its sun yellow. A ring let go before its end SHALL drain in 0.1 s. The hold's own count SHALL not change: it is empty the moment the press is let go. Drawing only. Solo the same.

#### Scenario: Solo, the climb is done
- **GIVEN** a solo player, offline, holding interact on a palm
- **WHEN** the 2 s are up
- **THEN** the ring stands whole in cream for 0.1 s and the coconut is theirs on the same frame as before

#### Scenario: Solo, let go halfway
- **WHEN** a solo player, offline, lets go with the ring half full
- **THEN** the ring drains within 0.1 s and no coconut was taken

### Requirement: A refused item shakes and a spent one dips
When a use, a hand-over or a setting down of the selected item is refused, its icon in the strip SHALL shake sideways in whole pixels for about a seventh of a second, besides the line that says why. When a slot shows less of the same item than before (a smaller count, or a tool with fewer uses), its icon SHALL dip 2 px and come back within 0.1 s; when the last of it goes, its icon dips out of the slot and thins away. A gain keeps its hop, and the first showing after the strip is bound is no change. Drawing only. Solo the same.

#### Scenario: Solo, a stick is no food
- **GIVEN** a solo player, offline, with driftwood selected
- **WHEN** they press use
- **THEN** the driftwood's icon shakes and the notice row says why

#### Scenario: Solo, eating
- **GIVEN** a solo player, offline, with two coconuts in a slot
- **WHEN** they eat one, and then the other
- **THEN** the icon dips the first time, and the second time it dips out and the slot is empty

### Requirement: The launch says where the mending is
While this player's goal row says to mend the raft, the prompt of a built raft's launch SHALL add the line "Pa' remendar, párate más al <rumbo>." ("To mend it, stand farther <heading>."), before what it says of the raft's state, where the heading is the way from the player's cell to the cell the raft is worked from, one of the eight the game names. The launch stays the player's to press. While a job that is no mend lies on her, the line SHALL be "Pa' remendar, acaba primero: <obra>." ("To mend it, finish this first: <job>.") with that job's name, and no way. The line is not there while the goal is another, on a raft that refuses another trip (her work answers from anywhere), nor on the prompt of her work. The same with exactly 1 player, offline.

#### Scenario: Solo, a loose raft
- **GIVEN** one offline player with the raft at 40 of 100 and something in reach to mend her with
- **WHEN** they stand on any cell where her launch has the button, and walk the way the line says, cell by cell
- **THEN** the button becomes the mending's, without that line

#### Scenario: Solo, nothing to mend
- **GIVEN** the same player with the raft at 100, and then at 10
- **WHEN** they stand in her middle
- **THEN** the line is not there

#### Scenario: Solo, a fitting half done
- **GIVEN** one offline player with an empty bag, and a toldo begun on the raft at 40 of 100
- **WHEN** they stand where her launch has the button
- **THEN** the line reads "Pa' remendar, acaba primero: Toldo."; with a mend begun in its place, it says the way

### Requirement: A hold says its price
A prompt whose hold takes energy SHALL say how much before it is pressed, the way every effect is written: "Cavar (5 s, Energía -5)". It counts what the hold takes in this place and with what is in the hand: a dig bare-handed, a palm climbed, a nest kicked, a fire by friction (none with a lighter), and each stage of a raft ("Esta etapa: Energía -30, Sed -8", thirst included). A price under 5 is left out, but for a raft's stage, whose row says what is left of it from 1 point up. The craft list says the time and the price of what is picked in one line ("Toma 20 s · Energía -10"). Wet hands that slow a job say so in the same brackets ("18 s, manos mojás, Energía -10"). A player with less energy than the job asks reads what it will really take from them, and the seconds with the part they will work worn out. A player with no energy pays none of it and works slower: the prompt says that instead ("Sin fuerzas: come o descansa."), and keeps saying it while they work, under the stage's name or the key that lets go of the job; the thirst that the slower work takes is said all the same. Each peer reads it for its own player. With exactly 1 player, offline, the same.

#### Scenario: Solo, digging by hand
- **GIVEN** one offline player with 50 energy and nothing in the hand beside a mound
- **WHEN** the prompt is drawn
- **THEN** it says "Energía -5" beside the seconds, and the dig takes 5

#### Scenario: Solo, a raft stage
- **GIVEN** one offline player beside a raft site whose first stage has its materials
- **WHEN** the prompt is drawn
- **THEN** a row says "Esta etapa: Energía -30, Sed -8", and working it to its end takes that

#### Scenario: Solo, worn out
- **GIVEN** the same player with 0 energy
- **WHEN** the prompt is drawn
- **THEN** it reads "Sin fuerzas: come o descansa." and "Esta etapa: Sed -30", with no energy in it

#### Scenario: Solo, strength for half of it
- **GIVEN** one offline player with 5 energy at a job of 20 s that takes 10
- **WHEN** the prompt is drawn
- **THEN** it says 5, and more seconds than 20

### Requirement: A harm says how bad
Where an effect line or a card says that something may poison or harm, it SHALL say by how much and for how long: "A veces veneno (Salud -20 en 30 s)". The card, which has the room, says the odds too: "A veces veneno (30 %: Salud -20 en 30 s)". A cut says what the wound takes until it dries ("sangrado (Salud -12 en 120 s)"). On a row with no room for all of it the harm goes first and what one gains is left out first. The lagoon's water says what a drink of it does before it is pressed, as an item does. Solo the same.

#### Scenario: Solo, a raw crab
- **GIVEN** one offline player, not a Pescador, with a raw crab selected
- **WHEN** they read its row
- **THEN** it says "A veces veneno (Salud -20 en 30 s)", and its card "A veces veneno (30 %: Salud -20 en 30 s)"

### Requirement: A refused dive says why
A dive pressed with too little energy to pay for it, or while a swimmer who ran dry gets their breath back, SHALL say so on the notice row, once a press: how much it takes, or to float without swimming until the breath is back. Nothing is spent. Solo the same.

#### Scenario: Solo, too tired to dive
- **GIVEN** one offline player swimming with 8 energy
- **WHEN** they press dive
- **THEN** they stay up and read that a dive takes more strength than they have

#### Scenario: Solo, still out of breath
- **GIVEN** one offline player who ran out of energy in deep water and has 15 back
- **WHEN** they press dive
- **THEN** they stay up and read to float without swimming until they get their breath

### Requirement: The row's pages wait for a talk
No page of the notice row SHALL be on show while somebody is talking to this screen's player: the page on show leaves the row as the talk opens, and if its line had not been read whole it is said from its beginning after the talk. The next page SHALL also wait while a bubble over the player's own head has not been read, and while the player is down, held or taken. The answer to what the player just did goes at once, as before, and so does every danger, which is no page. Once the player is away from the island the page on show leaves the row with those that wait. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a talk in the middle of a hint
- **GIVEN** exactly one player, offline, a second into a hint of two pages
- **WHEN** a talk opens, and closes ten seconds later
- **THEN** the row shows no page meanwhile, and then both pages for their whole time

### Requirement: What a page gives way to
The answer to what a player just did SHALL go over a page of the notice row that is on show, and the rest of the pages after it. What no longer holds SHALL be dropped: the fork's pages (what is ahead, and what is still to be seen beyond it) when the heading is turned or held, and every page once the player is away from the island. Each player's own screen, the same with exactly 1 player, offline.

#### Scenario: Solo, a rope tied in the middle of a hint
- **GIVEN** one offline player whose row shows the first page of a hint
- **WHEN** they put a rope into the raft
- **THEN** the row says what went in, and then the hint's next page

#### Scenario: Solo, under way before the fork is said
- **GIVEN** one offline player with the fork's line still waiting
- **WHEN** they push the raft off
- **THEN** the line is not said at sea

### Requirement: News before the next page
News that waits behind a refusal with no page on show SHALL be read before the next page, as news on show is. A page that a refusal covers takes the row's one waiting place, and news is lost then ("The notice row ranks its lines"). The same with exactly 1 player, offline.

#### Scenario: News behind a refusal
- **GIVEN** a solo player, offline, who was just refused something, with news waiting behind the refusal and a hint still to be said
- **WHEN** the refusal goes
- **THEN** the news is read, and then the hint

### Requirement: What stopped being theirs is not done
When a hold reaches its time, the host SHALL do what it was for only if that player can still use the thing then. If not, the press SHALL end with nothing done and nothing spent, and the next one starts from zero. A thing that stopped being theirs and is theirs again before the time is up is done as if nothing had happened. It holds for every hold, ashore and aboard. Solo: the one offline player's holds follow the same rule.

#### Scenario: Solo, a thief comes while the fire is being made
- **GIVEN** exactly 1 player, offline, at night on rock, a net in hand and wood and tinder in the bag, holding interact to make a *fogatica*
- **WHEN** a thieving crab comes within the net's reach, so that the press is now the net's, and they hold on to the end
- **THEN** no fire is made, and the wood, the tinder and the energy are still theirs

#### Scenario: A friend brings the last piece
- **GIVEN** two players on the beach, a mend open on the raft that lacks one rope, and one of them holding interact to launch
- **WHEN** the other puts the rope in before the second is up
- **THEN** the raft does not sail

#### Scenario: Theirs again in time
- **GIVEN** exactly 1 player, offline, halfway through a hold on a thing that they cannot use for a moment
- **WHEN** they can use it again before its time is up
- **THEN** it is done
