## MODIFIED Requirements

### Requirement: Give button
The HUD SHALL offer the hand-over (coop-networking "Hand-over") through its own input action, `give_item`: G on the keyboard and Y on a gamepad, bound to no other project action. While a standing teammate is within 1 tile, holding the button for 0.4 s (`handover_hold_s` in `party_tuning.tres`) sends the request for the selected slot and the nearest such teammate; the selected slot's ring fills during the hold. One press sends at most one request, however long it is held. Letting go, changing the selection, the slot's item changing, the teammate leaving reach, or a screen, the pause menu or the crafting list taking the input cancels the hold. The button does nothing while the use button's hold is under way. Before it starts the hold, the HUD checks the hand-over as the host will, on the state its peer sees; a hand-over that would be refused shows its line and sends nothing, and a refusal the host sends back shows the same line. With no standing teammate within reach the same hold sets the whole selected stack down (crafting-inventory "Setting a stack down"); a stack that may not be set down shows why, and a teammate who steps into reach during that hold cancels it.

With exactly 1 player the button never gives: it always sets down.

#### Scenario: A client gives with G
- **GIVEN** a client whose player carries 3 coconuts in the selected slot, beside the host's player
- **WHEN** the client holds G for a second
- **THEN** one request is sent, the host's player gains exactly 1 coconut and the client's strip shows 2 once the host's state arrives

#### Scenario: Nobody in reach
- **GIVEN** a co-op player whose teammates are all more than 1 tile away
- **WHEN** they hold the give button
- **THEN** no hand-over is sent and the selected stack lies at their feet

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player carrying 2 coconuts
- **WHEN** they hold the give button for 0.7 s
- **THEN** no hand-over is sent, no refusal line shows and the 2 coconuts lie at their feet; a tap leaves them in the bag

### Requirement: Give key on the item line
While a standing teammate is within 1 tile and the player is not on a crossing, the selected item's line SHALL end with the give key, the give verb and that teammate's name: "Coco · [F] Beber · [G] Dar: Papo". When that does not fit the line's 41 glyphs the name is left out ("· [G] Dar"), and when that does not fit either the give part is left out; the button works all the same. The verb comes from `hud_text.tres` (`give`) and the key follows the device.

With no teammate in reach the line ends with "· [G] Soltar" instead, when it fits and the stack may be set down. With exactly 1 player it is always that.

#### Scenario: Beside a teammate
- **GIVEN** a player with a coconut selected and a teammate named Papo half a tile away
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Dar: Papo"

#### Scenario: The teammate walks off
- **GIVEN** that line showing
- **WHEN** Papo moves 2.5 tiles away
- **THEN** the line reads "Coco · [F] Beber · [G] Soltar"

#### Scenario: Solo
- **GIVEN** a 1-player run with a coconut selected
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Soltar"

### Requirement: Hand-over refusals and floats
A refused hand-over SHALL show a line from `hud_text.tres` on the refusal line: "%s no puede con más peso." for a receiver at the weight limit and "%s no tiene dónde meterlo." for one with no slot, each naming the receiver; "Eso es tuyo, no se da." for a keepsake; "En plena travesía no se puede." on a crossing; and "Ahora no se puede." for anything else. A hand-over the host makes SHALL float "-1 <item>" over the giver and "+1 <item>" over the receiver on every peer that shows them, with the item's name from its content file, in the change floats' place and manner.

A stack that may not be set down SHALL say why in the same place: "Eso es tuyo, no se suelta.", "Lo llevas puesto. Quítatelo primero.", "Aquí se lo traga el mar. Suéltalo en tierra.", and on a crossing the line above. With exactly 1 player only these can appear.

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

### Requirement: The selected item's line
The line above the strip SHALL read the selected item's Spanish name and, when it has a use, the use key and verb, with the teammate's name when the use goes to one. A line longer than its 334 px (41 characters) is shortened by cutting the teammate's name first, then the item's name, each cut ending in "…", and never wraps onto the strip. Solo the same.

#### Scenario: Name, key and verb
- **GIVEN** a solo player on the keyboard with screen slot 1 selected and holding coco
- **WHEN** the strip is drawn
- **THEN** the line reads "Coco · [F] Beber · [G] Soltar" (suelta-algo); with driftwood selected it reads "Madera de la costa · [G] Soltar"

#### Scenario: The longest line
- **GIVEN** a co-op player with a rain cup selected, 0.5 tiles from a downed teammate whose name has 16 characters
- **WHEN** the strip is drawn
- **THEN** the line fits in 41 characters on one line, keeps "Vaso de agua de lluvia · [F] Beber:" whole and ends the teammate's cut name with "…"
