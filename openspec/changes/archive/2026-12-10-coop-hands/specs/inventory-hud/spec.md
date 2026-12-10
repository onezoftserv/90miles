## ADDED Requirements

### Requirement: Give button
The HUD SHALL offer the hand-over (coop-networking "Hand-over") through its own input action, `give_item`: G on the keyboard and Y on a gamepad, bound to no other project action. While a standing teammate is within 1 tile, holding the button for 0.4 s (`handover_hold_s` in `party_tuning.tres`) sends the request for the selected slot and the nearest such teammate; the selected slot's ring fills during the hold. One press sends at most one request, however long it is held. Letting go, changing the selection, the slot's item changing, the teammate leaving reach, or a screen, the pause menu or the crafting list taking the input cancels the hold. The button does nothing while the use button's hold is under way. Before it starts the hold, the HUD checks the hand-over as the host will, on the state its peer sees; a hand-over that would be refused shows its line and sends nothing, and a refusal the host sends back shows the same line. With no standing teammate within reach the button does nothing and shows nothing.

With exactly 1 player the button never does anything, shows no line and sends no request.

#### Scenario: A client gives with G
- **GIVEN** a client whose player carries 3 coconuts in the selected slot, beside the host's player
- **WHEN** the client holds G for a second
- **THEN** one request is sent, the host's player gains exactly 1 coconut and the client's strip shows 2 once the host's state arrives

#### Scenario: Nobody in reach
- **GIVEN** a co-op player whose teammates are all more than 1 tile away
- **WHEN** they hold the give button
- **THEN** nothing is sent and no line shows

#### Scenario: Solo
- **GIVEN** a 1-player run, offline, the player carrying 2 coconuts
- **WHEN** they hold the give button for 0.7 s
- **THEN** nothing is sent, no refusal line shows and they still carry 2 coconuts

### Requirement: Give key on the item line
While a standing teammate is within 1 tile and the player is not on a crossing, the selected item's line SHALL end with the give key, the give verb and that teammate's name: "Coco · [F] Beber · [G] Dar: Papo". When that does not fit the line's 41 glyphs the name is left out ("· [G] Dar"), and when that does not fit either the give part is left out; the button works all the same. The verb comes from `hud_text.tres` (`give`) and the key follows the device.

With exactly 1 player the line never names the give key.

#### Scenario: Beside a teammate
- **GIVEN** a player with a coconut selected and a teammate named Papo half a tile away
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber · [G] Dar: Papo"

#### Scenario: The teammate walks off
- **GIVEN** that line showing
- **WHEN** Papo moves 2.5 tiles away
- **THEN** the line reads "Coco · [F] Beber"

#### Scenario: Solo
- **GIVEN** a 1-player run with a coconut selected
- **WHEN** the line is shown
- **THEN** it reads "Coco · [F] Beber"

### Requirement: Hand-over refusals and floats
A refused hand-over SHALL show a line from `hud_text.tres` on the refusal line: "%s no puede con más peso." for a receiver at the weight limit and "%s no tiene dónde meterlo." for one with no slot, each naming the receiver; "Eso es tuyo, no se da." for a keepsake; "En plena travesía no se puede." on a crossing; and "Ahora no se puede." for anything else. A hand-over the host makes SHALL float "-1 <item>" over the giver and "+1 <item>" over the receiver on every peer that shows them, with the item's name from its content file, in the change floats' place and manner.

With exactly 1 player none of these lines and floats can appear.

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
- **WHEN** the player presses the give button with any item selected
- **THEN** no refusal line and no float shows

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
