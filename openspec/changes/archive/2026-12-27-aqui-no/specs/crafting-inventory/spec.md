## ADDED Requirements

### Requirement: What is in hand says where
When a player presses interact with nothing in reach to take the press, holding a line away from deep water, a spear or a net out of the shallows, or a trap off the sand, the notice row SHALL say where it does its work, naming the item: "%s: arrímate a donde el agua es honda.", "%s: eso es en lo bajito, con los pies en el fondo." or "%s: eso se arma en la arena.". It goes before what the ground says. For a second after a prompt went, neither is said, and at sea, on a crossing, neither is. Exactly 1 player, offline, the same.

#### Scenario: Solo, the line inland
- **GIVEN** exactly one offline player with the nylon and hook in hand, far from deep water and from anything to press
- **WHEN** they press interact
- **THEN** the notice row reads "Nylon y anzuelo: arrímate a donde el agua es honda." and no use is spent

### Requirement: The ground says why not
When a player presses interact with nothing in reach to take the press, and they have the hand, the inputs and the tools of a ground recipe that cannot go where they stand, the notice row SHALL say why, naming the recipe: "%s: en el agua no, eso va en tierra." in the water, "%s: aquí no, que la mar sube hasta acá. Busca lo alto." on sand the tide takes, "%s: en este suelo no. Prueba en otro lao." on ground the recipe does not take, and "%s: aquí 'tá muy pegao a lo otro. Córrete un poco." beside something standing; where no dry ground of the island takes it, only "%s: aquí no hay suelo pa' eso.". At sea, on a crossing, nothing is said. It is read on that player's own screen; nothing is made, spent or sent. With an input or a tool missing nothing is said. Exactly 1 player, offline, the same.

#### Scenario: Solo, a still on the tide's sand
- **GIVEN** exactly one offline player with a plastic jug in hand and a plastic sheet in the bag, on sand the king tide will cover
- **WHEN** they press interact
- **THEN** the notice row reads "Destilador: aquí no, que la mar sube hasta acá. Busca lo alto." and both are still in the bag

#### Scenario: Solo, on the buoy
- **GIVEN** exactly one offline player on the steel buoy with a plastic sheet in hand and a plastic jug in the bag
- **WHEN** they press interact away from the raft, on the deck or in the water beside it
- **THEN** the notice row reads "Destilador: aquí no hay suelo pa' eso."

#### Scenario: Solo, overboard
- **GIVEN** the same player fallen off their raft at sea, out of reach of it
- **WHEN** they press interact
- **THEN** nothing is said

#### Scenario: Solo, nothing to set up
- **GIVEN** the same player without the sheet
- **WHEN** they press interact
- **THEN** nothing is said
