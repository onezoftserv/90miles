## ADDED Requirements

### Requirement: The buoy's lamp
On the buoy (the final approach's variant `boya`), the mast SHALL stand as a fitting whose lamp burns fuel, as the resort's generator does ("The resort's generator"), with these differences:
- a start with a dry lamp is offered only to a player holding a fuel jug in hand: holding interact 6 s pours the whole jug in (75 s of burning for each use it had left: a full jug burns a whole night) and lights it; a player without a jug in hand reads the mast's sign as before;
- once lit it burns until its fuel is gone and cannot be put out; while it burns the mast offers nothing but its sign, and when its fuel is gone everyone on the island reads so and it is dry again;
- at night it is a fixed light on the mast's cell (4.5 tiles), drawn as a flame at the mast's top;
- nothing cuts it (no apagón).

The first moment it burns at night, the host SHALL set the run flag `pescador_farol` (the fisherman, out in the Strait, sees it), and every player reads that a boat far off flashed its lights three times (coop-networking "A flag's line on every peer"). The mast's description says its lamp still has its wick. Nothing the buoy draws or lays changes: its island text gains the mast's standing line. Solo: the same with one player.

#### Scenario: Solo, the lamp at night
- **GIVEN** one offline player on the buoy at night holding a full fuel jug
- **WHEN** they hold interact at the mast for 6 s
- **THEN** the jug is gone, the lamp burns with 300 s of fuel, a fixed light stands on the mast, `pescador_farol` is set and the player reads the boat's line

#### Scenario: Lit by day
- **GIVEN** the lamp lit by day with 300 s of fuel
- **WHEN** 60 s pass, still by day
- **THEN** no light stands and the flag is not set; it is set the first step it burns at night

#### Scenario: No jug in hand, the sign
- **GIVEN** one offline player at the mast carrying a fuel jug in their bag but holding nothing
- **WHEN** they press interact
- **THEN** the mast's sign opens and the lamp stays dry

#### Scenario: Burnt out
- **GIVEN** the lamp burning with 10 s of fuel left
- **WHEN** 11 s pass
- **THEN** it is dry, its light is gone and everyone on the island reads that the lamp went out

### Requirement: The radio in the village
The coast cay's fishing village (`el-caserio`) SHALL lay the VHF handset in its middle house, under the roof with the house's other finds, on every visit to that island as drawn; it is laid once and never grows back. No other island holds one. Solo: the same with one player.

#### Scenario: The handset in the middle house
- **GIVEN** the coast cay drawn as the village
- **WHEN** the island is built
- **THEN** one VHF handset lies on a roofed cell of the middle house
