## MODIFIED Requirements

### Requirement: Inventory strip
During a run the HUD SHALL show the local player's inventory as one row of 26×26 px slots, one per inventory slot (12, or 13 with the Experiencia slot), 2 px apart, centred in the bottom band of the 640×360 view with a 4 px bottom margin, on one thin dark window, each slot that holds something a lit, recessed well and each free slot a dark hollow with a thin frame. Slots are numbered from 1 on screen: screen slot n is inventory slot n − 1. The selected item's line and the refusal line sit above the row and the weight to its right, all on thin HUD windows as wide as their words, clear of the meters, the day phase, the teammate list and the centre.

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
Each slot SHALL show its item's 16×16 icon with its top-left at (5,4) or, while it has none, the first three letters of its Spanish name. Bottom-right, in small 3×5 digits outlined in dark, it shows a stack's count above 1 or the uses left of an item with more than 1 use, in orange on the last use. A slot whose item has a use that the use button would refuse right now is dimmed, never hidden. Top-left, on the selected slot only and while the last device used is the keyboard, it shows the slot's key in the same digits. No digit pixel lies inside the icon's square. A slot is lit sea blue while it holds something and dark while it is free, told apart by lightness and not by hue alone. The selected slot has a sun-yellow ring with an orange inner ring, lit or dark. The weight reads "Peso <carried>/<limit>" with a decimal comma. Solo the same.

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
- **GIVEN** a solo player, offline, on the keyboard holding a full stack of 40 in the selected slot
- **WHEN** the strip is drawn
- **THEN** neither the count's nor the key's digit pixels lie inside the icon's 16×16 square, and the icon's black outline stands at 5:1 or more against the well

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

## ADDED Requirements

### Requirement: Full and free slots tell apart
The strip SHALL change a slot's look on the frame its content changes: from the dark hollow to the lit well when the first item goes in, and back when the last one leaves, so how much room is left reads without counting. Drawing only. Solo the same.

#### Scenario: A slot fills and empties, solo
- **GIVEN** a solo run, offline, with exactly 1 player and an empty inventory
- **WHEN** they pick up a coconut and a piece of driftwood, and then spend the driftwood
- **THEN** screen slots 1 and 2 light up, slot 3 stays dark, slot 2 goes dark again when the driftwood is spent, and the ring stays on the selected slot throughout
