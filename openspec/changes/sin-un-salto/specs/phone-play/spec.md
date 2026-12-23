## MODIFIED Requirements

### Requirement: The phone shows the game's own face
The Android copy SHALL carry a layered icon drawn from the game's icon, whose sail, sun and balsero are whole in every shape a phone cuts, and the same shape in one colour. From the tap on it to the title, every phone SHALL show the game's own icon on the game's dark blue, never the phone's light ground nor the engine's logo, and the title SHALL come up out of that blue. The game's icon and start on Windows SHALL stay as they are.

#### Scenario: A round icon
- **WHEN** a phone cuts the icon into a circle
- **THEN** the sail, the sun and the balsero are inside it

#### Scenario: The start, alone, on a phone in its light colours
- **GIVEN** exactly 1 player and no network
- **WHEN** they tap the icon
- **THEN** they see the raft at sunset on the game's dark blue, then that blue alone for a moment at most
- **AND** the title comes up out of it in under half a second
