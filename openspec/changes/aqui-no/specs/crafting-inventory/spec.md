## ADDED Requirements

### Requirement: The ground says why not
When a player presses interact with nothing in reach to take the press, and they have the hand, the inputs and the tools of a ground recipe that cannot go where they stand, the notice row SHALL say why, naming the recipe: "Ahí hay agua: eso va en tierra." in the water, "%s: aquí no, que la mar sube hasta acá. Busca lo alto." on sand the tide takes, "%s: en este suelo no. Prueba en otro lao." on ground the recipe does not take, and "%s: aquí 'tá muy pegao a lo otro. Córrete un poco." beside something standing. It is read on that player's own screen; nothing is made, spent or sent. With an input or a tool missing nothing is said. Exactly 1 player, offline, the same.

#### Scenario: Solo, a still on the tide's sand
- **GIVEN** exactly one offline player with a plastic jug in hand and a plastic sheet in the bag, on sand the king tide will cover
- **WHEN** they press interact
- **THEN** the notice row reads "Destilador: aquí no, que la mar sube hasta acá. Busca lo alto." and both are still in the bag

#### Scenario: Solo, nothing to set up
- **GIVEN** the same player without the sheet
- **WHEN** they press interact
- **THEN** nothing is said
