## ADDED Requirements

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
