## MODIFIED Requirements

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
