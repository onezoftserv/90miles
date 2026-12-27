## MODIFIED Requirements

### Requirement: Hand-over refusals and floats
A refused hand-over SHALL show a line from `hud_text.tres` on the refusal line: "%s no puede con más peso." for a receiver at the weight limit and "%s no tiene dónde meterlo." for one with no slot, each naming the receiver; "Eso es tuyo, no se da." for a keepsake; "En plena travesía no se puede." on a crossing; and "Ahora no se puede." for anything else. A hand-over the host makes SHALL float "-1 <item>" over the giver and "+1 <item>" over the receiver on every peer that shows them, with the item's name from its content file, in the change floats' place and manner. A cup the receiver drinks from the hand floats "-1 <item>" over the giver and "¡Pa' dentro!" ("Down it goes!") over the receiver.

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
