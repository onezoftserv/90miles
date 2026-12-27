## MODIFIED Requirements

### Requirement: Seagull swoop and steal
Seagulls SHALL nest in two palms, 2 per palm, from dawn to dusk and perch at night. A gull swoops on food within 8 tiles of its nest (on the ground, or held: the first FOOD slot of a player on land, `Inventory.held_food()`), takes 1 item and flies off for 30 s before returning. A player within 2 tiles who interacts shoos it for 30 s. One that is already flying off, or hanging in the air until its time is up, SHALL NOT be offered: the press goes to what stands there. A gull never takes other slots and never damages anyone. A lone player keeps food by covering it, keeping it from the nests or shooing.

#### Scenario: Solo gull takes one held food item
- GIVEN a 1-player sandbar by day whose player holds 2 coconuts, 4 tiles from a nest palm
- WHEN a gull swoops
- THEN the player holds 1 coconut and the gull flies off for 30 s, and is perched again when they are up

#### Scenario: Solo shoo
- GIVEN a 1-player sandbar by day whose player stands 1 tile from a gull about to swoop
- WHEN the player shoos it
- THEN it flees for 30 s and nothing is taken

#### Scenario: Solo, under a gull that was shooed
- **GIVEN** exactly one offline player by a coconut palm over which a shooed gull hangs
- **WHEN** they stand there
- **THEN** the prompt offers the palm, not the gull
