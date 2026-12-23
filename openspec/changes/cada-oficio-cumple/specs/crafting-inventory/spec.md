## ADDED Requirements

### Requirement: A trade's recipe says what it takes
The text of an oficio's own recipe, of the page that teaches it and of the person who teaches it SHALL name what the recipe takes and nothing it does not ask for, and the page and the recipe SHALL say the same. Agua de sereno is made at any hour and in any weather, and says so. Salar la pesca takes one raw fish, lobster or crab, with no salt, no sun and no fire, and says so.

#### Scenario: Solo, dew water at noon
- **GIVEN** one offline Maestro at a bench at noon with a rag and dry grass
- **WHEN** they read the recipe and make it
- **THEN** the text says the grass keeps the dew at any hour, and the cup of water is made

#### Scenario: Solo, what the sea gives
- **GIVEN** one offline Pescador at a bench at night with no salt
- **WHEN** they carry a raw fish, a lobster, a raw crab, a conch or oysters
- **THEN** the first three can be salted, as the recipe and Ramón name them, and the other two cannot

## MODIFIED Requirements

### Requirement: Recipes
Recipes SHALL be `.tres` with inputs, output, station (none, workbench, fire), time, and skill multiplier. Core recipes per `docs/GAME_DESIGN.md` §6. A craft needs every input in the crafter's own inventory and every tool capability carried by the crafter; it consumes the inputs (and one use of each required tool per tool wear) only when it completes. A fast tool, when carried, replaces the time with that item's tool time: the one in hand when it can do the job, else the quickest carried, and that same one spends the use. No recipe needs a second player: a solo player can craft every recipe alone.

#### Scenario: Workbench recipe
- GIVEN a recipe `.tres` with station workbench
- WHEN a player holding its inputs crafts it at a workbench
- THEN after the recipe's time the inputs are consumed and the output is added

#### Scenario: Missing inputs
- GIVEN a player at a workbench missing one input of a workbench recipe
- WHEN they try to craft it
- THEN nothing starts and nothing is consumed

#### Scenario: A solo player crafts every recipe
- GIVEN one offline player holding the inputs and tools of every recipe in `game/resources/recipes/`
- WHEN they craft each one at its station or build site
- THEN every recipe completes with that one player

#### Scenario: Solo, the lighter behind the flint
- **GIVEN** one offline player whose bag has flint and steel first and a lighter after it, with neither in hand
- **WHEN** they build a fire
- **THEN** it takes 1 s and the lighter has one use less; with the flint and steel in hand it takes 10 s and the lighter loses none

### Requirement: Flint and steel light a fire
Flint and steel SHALL be a fast tool for the fire: a player carrying them builds a fire in 10 s of work instead of the recipe's 30 s, and the flint never wears out: spending a use of an item with no use counter counts nothing off, so its slot never shows fewer than 0 uses. The lighter stays the faster tool (1 s, 20 uses) and is the one used when both are carried, whichever slot it is in, unless the flint and steel are in hand. A solo player builds the fire alone.

#### Scenario: A solo player's fire with flint and steel
- **GIVEN** one offline player carrying flint and steel, three driftwood and dry grass, and no lighter
- **WHEN** they build a fire
- **THEN** the fire takes 10 s of work, and the flint and steel are still in their inventory afterwards with no use counted below zero

### Requirement: Spoilage
An item with `spoil_s` above 0 SHALL spoil while a player carries it: each stack keeps one freshness, `spoil_s` seconds when it enters an inventory fresh, counted down by the host for every carried stack on the island and at sea. A stack with less than the tuning's share left (40 %) is pasado, and at 0 it is podrido; it stays in its slot. A unit added to a stack averages its freshness with the stack's, by count; a unit handed to a teammate keeps the stack's freshness. Eating pasado food SHALL give the tuning's share (half) of each meter gain at once, podrido a quarter and the tuning's harm (12 health over 20 s). An item whose `spoil_s` is 0 never changes. Everything that roasts SHALL spoil raw, and roasted it SHALL keep no less than raw and at most twice as long: raw fish, crab, hutía and iguana 900 s, and roasted 1800 s. The host's freshness of each stack SHALL reach every peer with the inventory, in whole percent, and SHALL be unchanged by travel between islands. Going on with a kept run SHALL give each stack the freshness it was kept with; one kept by a build in which its item did not spoil yet SHALL come back fresh, never podrida. Solo: one offline player's food spoils and is eaten by the same rules.

#### Scenario: Solo food turns
- **GIVEN** one offline player carrying 1 raw fish (900 s)
- **WHEN** 541 s pass
- **THEN** the stack is pasado, and eating it gives 15 hunger instead of 30

#### Scenario: Rotten food harms
- **GIVEN** one offline player with hunger 10 carrying raw fish with no freshness left
- **WHEN** they eat it
- **THEN** hunger rises by 7.5 and over the next 20 s they lose 12 health

#### Scenario: It spoils at sea
- **GIVEN** a player on a crossing carrying a fresh lobster
- **WHEN** 10 s pass
- **THEN** the lobster has 10 s less freshness

#### Scenario: A client sees the host's freshness
- **GIVEN** a host and a client who carries 2 raw fish
- **WHEN** the host's stack turns pasado, then podrido
- **THEN** the client's copy of the stack is pasado, then podrido

#### Scenario: Solo, a raw hutía turns
- **GIVEN** one offline player carrying 1 raw hutía
- **WHEN** 900 s pass
- **THEN** it is podrida, and one roasted when fresh is still good

#### Scenario: Solo, the hutía of a run kept before it spoiled
- **GIVEN** one offline player's run kept by a build in which raw hutía never spoiled, with one in the bag
- **WHEN** they go on with it in this one
- **THEN** the hutía is fresh and starts to spoil from there; one that was podrida when the run was kept by this build is still podrida
