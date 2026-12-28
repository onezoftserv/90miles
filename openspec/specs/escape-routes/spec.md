# escape-routes

## Purpose
The ways off an island. Each is a POI with requirements, a capacity, and a crossing profile.

## Requirements

### Requirement: Route resource
Each route SHALL be a `.tres` with: id, display name, requirements (items, quest flags, weather, skill), capacity (int or "all"), risk profile for the crossing, and the NPC or object that starts it.

#### Scenario: Route from data
- GIVEN a route `.tres` whose requirements are met
- WHEN a player uses the NPC or object that starts it
- THEN the route starts with the capacity in its resource and its crossing uses the resource's risk profile

### Requirement: Routes
The game SHALL implement these routes: raft, repair-wreck, turtle, binoculars-swim, tarp-sail, dolphins, signal-boat, gulf-stream, almendron, tabla, with the requirements in `docs/GAME_DESIGN.md` §7 (which gains the almendrón and board rows).

#### Scenario: Turtle capacity
- GIVEN a party of 4 and a freed, fed turtle
- WHEN two players board her
- THEN the route starts for those two only; the other two remain on the island with the other routes available

### Requirement: Shared crafting
A raft SHALL be a shared build site: any player can deposit materials into it; progress is visible to all; building requires at least one player working. A Mecánico builds at 2×.

#### Scenario: Nobody working
- GIVEN a raft build site with materials deposited
- WHEN no player is working on it
- THEN build progress does not advance

### Requirement: Weather gating
Tarp-sail SHALL require trade wind; binoculars-swim SHALL require clear weather and energy ≥ 100 for each swimmer; signal-boat SHALL only succeed in the first hour after dusk, the last before dawn or, with a mirror under a clear sky, the hour of noon; the board (tabla) SHALL require trade wind. (Changes docs/GAME_DESIGN.md §7.)

#### Scenario: Tarp-sail without trade wind
- GIVEN a party with everything else the tarp-sail route needs
- WHEN the weather is calm
- THEN the route cannot start

#### Scenario: Solo board in calm weather
- GIVEN a 1-player run, a player carrying one `tabla_vela` and no bleeding status
- WHEN the player activates the board in calm weather
- THEN the route does not start and the board is not used up; when the weather turns to trade wind, activating it starts the route

### Requirement: Split parties
When a route takes a subset of the party, the island SHALL remain active for the others; the next island waits until all living players arrive, die or are carried over ("Going on without waiting"). Because a session runs one live level (coop-networking, decided 2026-11-05), riders whose crossing has ended wait on the next island's shore instead of playing it: they are out of play (hidden, not hurt by anything, their meters frozen), they do not count as company or as a teammate who could revive someone, and they see who is still playing, a disconnected one marked as such. A rider whom the patrol's cutter rammed on the way reached no shore: their line says that the patrol has them. When no living player is left on the island (each has died, been removed, left by a route or been carried over) and no crossing is still running (a crossing whose every rider has died runs no longer: it goes with the island it left, and no peer's game keeps it), the host SHALL load the next island for every peer: the waiting and arriving players land on its landing cells, within 5 tiles of each other, with the health and energy they had, and can survive there. A dropped player who is still on the island keeps it open until removed, but once such dropped players are all that keep waiting riders from landing, each is removed within 30 s (coop-networking "Disconnect handling"); with no rider waiting, the full 90 s hold. A dropped rider still in a crossing holds the load until that crossing ends. A removed player counts as dead; a waiting rider who drops and rejoins stays a waiting rider. A client never loads an island on its own. With exactly 1 player there is no wait: the next island loads as soon as the player's crossing ends, and if they die in the crossing the run ends as a death.

#### Scenario: Half the party leaves
- GIVEN two of four players leave by a route
- WHEN those two arrive on the next island
- THEN they wait on its shore out of play, the previous island stays active for the other two, and the next island loads for everyone when those two arrive or die, with the waiting two on its beach

#### Scenario: The one who stayed dies
- GIVEN a 2-player run where the first player's crossing has ended and the second is still on the sandbar
- WHEN the second player dies
- THEN the coast cay loads on both peers and the first player stands on its first landing cell with the health and energy their crossing left them

#### Scenario: A crossing still running holds the load
- GIVEN a 2-player run where the first player's crossing has ended and the second is still on the sandbar or in a crossing
- WHEN the host checks the party
- THEN the sandbar stays the live island on both peers, and the coast cay loads when the second player's crossing ends, or they die or are removed

#### Scenario: A waiting rider drops and rejoins
- GIVEN a 2-player run where the second player's crossing has ended and they drop
- WHEN they rejoin with the same identity before the first player leaves or dies
- THEN they are still a waiting rider under their new peer, on the host and on their own screen, and they land with the rest when the coast cay loads

#### Scenario: A removed player counts as dead
- GIVEN a 2-player run where the first player's crossing has ended and the second drops on the sandbar
- WHEN the second player's time runs out, 30 s after the drop, and they are removed
- THEN the coast cay loads for the first player alone, and the removed player counts as dead

#### Scenario: A dropped player back within the short hold plays on
- GIVEN a 2-player run where the first player's crossing has ended and the second drops on the sandbar
- WHEN the second player rejoins with the same identity 20 s after the drop
- THEN they take their body back on the sandbar and play on, the sandbar stays the live island, and the first player still waits

#### Scenario: A dropped rider in a crossing holds the load
- GIVEN a 2-player run where the first player's crossing has ended and the second is in a crossing
- WHEN the second player's client drops before that crossing ends
- THEN the sandbar stays the live island until the crossing ends, and then the coast cay loads with both players on it

#### Scenario: Nobody waiting keeps the full hold
- GIVEN a 2-player run on the sandbar where the host's player is dead and nobody has left by a route
- WHEN the client drops
- THEN the run stays open and the client's player is removed only after the full 90 s

#### Scenario: On the last island the short hold ends the run
- GIVEN a 2-player run on the journey's last island where the first player's crossing has ended and the second drops there
- WHEN 30 s pass without the second player rejoining
- THEN the second player is removed and counts as dead, and the run is over

#### Scenario: The waiting line marks a dropped teammate
- GIVEN a 2-player run where the first player's crossing has ended and the second, Papo, drops on the sandbar
- WHEN the first player looks at their waiting line
- THEN it reads "En la orilla. Esperando a: Papo (desconectado)"

#### Scenario: A solo player never waits
- GIVEN a 1-player run, offline, whose crossing ends
- WHEN the crossing ends
- THEN the coast cay loads at once for the one player, with no wait and no other player needed

#### Scenario: The one at sea dies
- **GIVEN** a 2-player run where the second player's crossing has ended and the first is alone in a crossing of their own
- **WHEN** the first player dies at sea
- **THEN** the coast cay loads, the second player plays on there, and the game follows no crossing

#### Scenario: Solo, dying at sea
- **GIVEN** exactly one offline player, in a crossing
- **WHEN** they die at sea
- **THEN** the run ends, and the next one starts ashore with no crossing under way

#### Scenario: Rammed on the way
- **GIVEN** a 2-player run where the cutter rammed the first player's raft while the second, Papo, is free on the island
- **WHEN** the first player looks at their waiting line
- **THEN** it reads "Te tiene la patrulla. Esperando a: Papo"

### Requirement: Route discovery
Routes SHALL be hidden until discovered (seen, told by an NPC, or revealed by charts/keepsake). A discovered route's hint shows on the notice row and stays in the libreta ("A found route's hint").

#### Scenario: Told by an NPC
- GIVEN a route on the island that has not been discovered
- WHEN an NPC tells the party about it
- THEN the route's hint shows on the notice row and stays in the libreta

### Requirement: Sandbar routes as data
The raft and binoculars-and-swim SHALL be `RouteData` files `game/resources/routes/raft.tres` and `binoculars_swim.tres`. The raft is started by its built vessel (recipe `raft`: 6 driftwood, 2 inner tubes, 3 rope, a shared build site built in the four stages of "Raft stages", 120 s of base work in all), takes everyone within the boarding radius and is always known. Binoculars-and-swim is started by using `binoculars`. A new route is a new `.tres`; no script changes. Both files pass the content check.

#### Scenario: Routes load from data
- GIVEN the content catalog
- WHEN it loads `routes/`
- THEN `raft` (capacity all, starter recipe `raft`, discovered from the start) and `binoculars_swim` (capacity per swimmer, starter item `binoculars`) load with Spanish and English names and the content check reports no errors

### Requirement: Raft build site
Each sandbar SHALL have one raft build site at its marked beach cell, on every peer at the same path. Any player deposits driftwood, inner tubes and rope from their own inventory up to 6, 2 and 3; progress is shared and shown to every player; work advances only while at least one player holds interact on it and the inputs of the stage being worked are in, at a quarter speed for a worker with no energy (crafting-inventory "Build stages", "Held work on staged builds", "Work costs"). When it completes it becomes a beached raft that starts the raft route. With exactly 1 player, that player deposits everything, works every stage alone, eating when their energy runs out or working on slowly with none, and launches it.

#### Scenario: Two players feed the raft
- GIVEN a 2-player run and the sandbar's raft site
- WHEN one player deposits 6 driftwood and 1 tube and the other 1 tube and 3 rope
- THEN the site holds 6, 2 and 3, and both peers show the same progress

#### Scenario: Solo raft
- **GIVEN** a 1-player run, offline, with a player at energy 100 holding 6 driftwood, 2 inner tubes, 3 rope, 2 coconuts and a knife
- **WHEN** they deposit everything and hold interact on the site until their energy runs out
- **THEN** the site's progress is 100 of 120 s, in the fourth stage, and their energy is 0
- **AND WHEN** they eat both coconuts, hold the site for 20 s more and launch the raft at night
- **THEN** the raft route starts for that player alone

#### Scenario: One builds while the other gathers
- **GIVEN** a 2-player run at the sandbar's raft site, the host's player holding 2 inner tubes and 1 rope and the client's player 6 driftwood and 2 rope at the far end of the island
- **WHEN** the host's player deposits and holds the site for 30 s while the client's player walks back, deposits and holds with them
- **THEN** both peers show the first stage done and the second under way

### Requirement: Swimmers' condition
Binoculars-and-swim SHALL start only while the weather is clear, when the starter carries binoculars, and only for swimmers whose energy is 100 and who are not bleeding; the binoculars are not used up. With exactly 1 player, that player is the only swimmer and needs all of it. (Implements docs/GAME_DESIGN.md §7 "Binoculars and swim"; "bandaged cuts" is read as "not bleeding".)

#### Scenario: Solo swimmer refused, then accepted
- GIVEN a 1-player run, a player carrying binoculars
- WHEN they use them in a squall, or in calm at energy 99, or in calm at energy 100 while bleeding
- THEN the route does not start; in calm at energy 100 and not bleeding it starts for that player and the binoculars stay in the inventory

### Requirement: Starting a route
A player SHALL ask to start a route by an intent that names only the route. Only the host acts on it, for the sending peer's own player, alive, standing, still on the island and in reach of the starter. The host checks that the route is offered and discovered, that its requirements hold and that no patrol boat sees the launch (guardacostas-stealth "Launch in view"), picks the riders and emits `route_started` with the riders' peer ids. A refused request changes nothing; one that would be seen is first a warning and then a spot (guardacostas-stealth "A seen launch is a spot"). With exactly 1 player the solo player is the host and takes the same path.

#### Scenario: Client asks, host picks
- GIVEN a 2-player session with a built raft and both players beside it at night, out of every searchlight
- WHEN the client sends a start request for `raft`
- THEN the host starts it for both players; a request naming a route that is not offered or not discovered starts nothing

#### Scenario: Solo launch seen by day
- **GIVEN** a 1-player run, offline, on the sandbar at 14:00 in calm weather with a built raft and its patrol boat out
- **WHEN** the player holds interact on the raft for 1 s, twice within 6 s
- **THEN** the route does not start, the raft stays on the beach and the patrol boat raises an alert on the player

### Requirement: Riders by capacity
The host SHALL pick riders among living, standing players on the island within the boarding radius (5 tiles, provisional) of the starter: `ALL` takes all of them, `PER_SWIMMER` those who pass every rider requirement, `FIXED` the sender and then the nearest. The sender must ride or nothing starts. Players not picked stay, keep every route the island offers and get a fresh raft site if a raft left. With exactly 1 player, the rider is that player.

#### Scenario: One stays behind
- GIVEN a 2-player run in calm weather, both carrying binoculars and beside each other, one at energy 100 and one at energy 99
- WHEN the first uses the binoculars twice within 6 s
- THEN only the first leaves; the second stays on the island, can still build and launch the raft, and can swim once at energy 100

### Requirement: Leaving before the crossing exists
Riders of a started route SHALL leave the island into the crossing (the crossing capability). Riders who finish the crossing leave play (removed from play on every peer, meters stopped) until the next island loads ("Split parties"); where the island leads to no other, the run SHALL end with the summary once every player has left or died, at least one having left; each entry names the route its player left by. With exactly 1 player, the next island loads when that player's crossing ends (off the last island the run ends then), and the run ends if they die.

#### Scenario: Solo ends the island by raft
- GIVEN a 1-player run with a built raft
- WHEN the player launches it and the crossing ends
- THEN the player has left the island by "Balsa" and lands on the next one; off the last island the summary shows them as having left by "Balsa"

### Requirement: Sandbar route discovery
The raft SHALL be known from the start. Binoculars-and-swim SHALL become discovered the first time a player on the island holds binoculars on a clear day ("The binoculars swim is found with the binoculars") and stays discovered. Undiscovered routes cannot be started. With exactly 1 player, that player's binoculars are enough.

#### Scenario: Squall start
- GIVEN a 1-player run that starts in a squall, the player holding the binoculars
- WHEN the squall ends and the weather turns calm
- THEN binoculars-and-swim becomes discovered; before that a start request for it is refused

### Requirement: Departures reach joiners
A peer that joins the run, or rejoins and takes back its body, SHALL learn from the host which players already left by a route and by which one, under each player's current peer. Learning it starts nothing. Riders whose crossing already ended stay out of play on the joiner's screen, as on the host's. With exactly 1 player, offline, nobody can join, and leaving by a route works as before.

#### Scenario: A late joiner learns who left
- **GIVEN** a 2-player run in which the client left by "Prismáticos y a nadar" and the host stayed on the island
- **WHEN** a third player joins
- **THEN** the third player's game has the client as having left by that route and the host as still on the island, and no crossing starts because of it

#### Scenario: Riders of an ended crossing stay out of play
- **GIVEN** a 2-player run whose client crossed by raft and whose crossing has ended, while the host stays on the island
- **WHEN** a third player joins
- **THEN** the third player does not see the client's body on the island

#### Scenario: A rejoined rider is still gone
- **GIVEN** a 2-player run whose client left by raft, and the client's crossing still under way
- **WHEN** the client drops and joins again from the same install
- **THEN** the client's game has them as having left by "Balsa" under their new peer, and the run does not end while their crossing runs

#### Scenario: Solo departure unchanged
- **GIVEN** a 1-player run, offline, with a built raft
- **WHEN** the player launches it
- **THEN** the player leaves the island by "Balsa" as before, and nothing is sent to anyone

### Requirement: Route items spent at the start
A route requirement that asks for an item and is marked to be used up SHALL take that many of the item from the player who starts the route. A rider requirement so marked SHALL take it from each rider. Both happen only once the route starts, after every check has passed. A refused start spends nothing. With exactly 1 player, that player is both the starter and the only rider.

#### Scenario: Solo board refused in calm, then started
- **GIVEN** a 1-player run, a player carrying one rigged board, on an island offering a route that needs trade wind and uses up one rigged board per rider
- **WHEN** the player asks to start it in calm weather, and then again once the weather is trade wind
- **THEN** the first request starts nothing and the board stays in the inventory; the second starts the route for that player and the board is gone

#### Scenario: Each rider spends their own
- **GIVEN** a party of 3 in trade wind beside each other, two of them carrying one rigged board each, on that route
- **WHEN** one of the two asks to start it twice within 6 s
- **THEN** the two board carriers ride and each has spent their own board; the third stays on the island with nothing spent, and the first ask spent nothing

#### Scenario: The starter's fuel jug
- **GIVEN** a 1-player run, a player carrying 2 fuel jugs, on a route that uses up 1 fuel jug from the starter
- **WHEN** the route starts
- **THEN** the player holds 1 fuel jug

### Requirement: Raft stages
The raft recipe SHALL be built in four stages, in this order: "Amarrar las cámaras" (2 inner tubes, 1 rope, 30 s), "Armar el piso" (4 driftwood, 1 rope, 30 s), "Amarrar la baranda" (2 driftwood, 1 rope, 30 s) and "Apretar los nudos" (no inputs, 30 s). A Mecánico works each stage at 2×. The stages are data on the recipe. With exactly 1 player, that player works all four. (Changes the 60 s base work of "Sandbar routes as data".)

#### Scenario: The raft's stages from data
- **GIVEN** the content catalog
- **WHEN** it loads `recipes/raft.tres`
- **THEN** the recipe lists the four stages with those names, inputs and times, their inputs add up to 6 driftwood, 2 inner tubes and 3 rope, their times to 120 s, and the content check reports no errors

#### Scenario: A solo Mecánico
- **GIVEN** a 1-player run, offline, whose only player is a Mecánico at the raft site with every input in
- **WHEN** they hold interact on it for 60 s
- **THEN** the raft is built and their energy fell by 60

### Requirement: Almendrón route
The almendrón (`routes/almendron.tres`) SHALL be a tended carrier (capacity all) on a beached car at the waterline: its seized drive shaft is freed with a 12 s hold (6 s with pliers in hand), then it takes, one part a use, 4 drums (`tanque_55`), 4 rope, 4 driftwood, 6 nails, 1 propeller (`propela`) and 1 fuel drum (`bidon`), so each crossing spends one fuel jug. Ready, it carries everyone within 6 tiles: vessel CAR 160, not kept; 32–40 s; threat ×1.2, sharks ×0.6, squall ×1.5, and a squall throws the riders off; a patrol watching stops the start. Starting it SHALL make a 25-tile noise at the starter, set the run flag `almendron_a_bordo` and hand the starter the emptied fuel jug, a botija (la-botija; it goes into their bag when it has room for it, and with a full bag it stays on the ground where they stood). Everything it takes SHALL be on its island: under the car the pliers, the propeller, 6 nails, 2 drums and 2 rope; round the island 2 drums, 2 rope, 4 driftwood and the fuel drum.

#### Scenario: Solo builds and starts it
- **GIVEN** a 1-player run, offline, on a reef that rolled the almendrón
- **WHEN** the player picks up the parts under the car and round the cay, frees the shaft with the pliers in hand (6 s), fits the 20 parts and starts it
- **THEN** the fuel drum is spent, a 25-tile noise is made, `almendron_a_bordo` is set, the player holds a botija, and the player crosses alone and lands on the next island with it

#### Scenario: Not ready, not started
- **GIVEN** the car with its shaft freed and every part but the fuel fitted
- **WHEN** a player tries to start it
- **THEN** nothing starts and nothing is spent

#### Scenario: The whole party
- **GIVEN** a host and two clients beside the ready car
- **WHEN** a client starts it
- **THEN** all three leave together, the host's run has `almendron_a_bordo`, the client who started it holds the botija and the others none, and the car is gone on every screen

#### Scenario: Fuel is contested
- **GIVEN** a party whose only fuel drum is also what Caridad's lamp needs
- **WHEN** the drum goes into the car
- **THEN** the lamp still needs fuel from elsewhere; no rule makes the drum free

### Requirement: Almendrón capture
When a party that used the almendrón (`almendron_a_bordo` set, `almendron_hundido` not yet) is captured and persuasion fails, `la_captura` SHALL play the car variant and set `almendron_hundido`, and the chain rows that offer the almendrón SHALL require `almendron_hundido` unset. The guardacostas-stealth Capture outcome is not changed: the previous island still regenerates from the run seed.

#### Scenario: Solo captured after using the car
- GIVEN a 1-player run that crossed in the almendrón from the coast cay's fishing village and is captured on the next island with persuasion failing
- WHEN the village is regenerated from the run seed
- THEN `almendron_hundido` is set, the island offers no almendrón route, and the raft is still offered

#### Scenario: Solo, captured again on a raft
- GIVEN a 1-player run whose almendrón was sunk by a capture
- WHEN the player crosses on the raft and is captured again with persuasion failing
- THEN they are sent back as without a car, and nobody speaks of it again

### Requirement: Board route
The board SHALL be an item-use route (capacity one per rider): each rider spends their own `tabla_vela` (board, tarp, hardwood and 2 rope crafted at a workbench, 60 s) and must not be bleeding; the route needs trade wind. Its starter POI `caseta_alquiler` always holds at least one board, a tarp, a hardwood and 2 rope (at the yacht graveyard `caseta_club` holds all but the board, which lies on a sunken yacht), so one player can finish it.

#### Scenario: Solo rider
- GIVEN a 1-player run at the storm key's hotel with the board rolled and trade wind
- WHEN the player takes a board, a tarp, a hardwood and 2 rope from the shack, crafts the sail and activates it
- THEN the route starts for that player only and the `tabla_vela` is used up

#### Scenario: Co-op riders with a spare board
- GIVEN a party of 3 with 2 boards rigged, one member who cannot swim and one who refuses boards
- WHEN the route starts
- THEN only the two rigged riders go; the others stay with the other routes available

### Requirement: Rolled routes are never the guarantee
The almendrón and the board SHALL be rolled chain-route rows (almendrón: the coast cay's fishing village 0.6, `reef_traps` 0.6, the storm key's hotel 0.8; board: the hotel 1.0, `mangrove_maze` 0.4, `reef_traps` 0.4, the yacht graveyard 0.5), never an island's only route. A rolled row brings its starter POI to the island, and is not offered where that POI fits nowhere ("A rolled starter that does not fit"). The raft stays guaranteed.

#### Scenario: Solo island with a rolled board
- GIVEN an island set up for 1 living player on the yacht graveyard where the board is rolled
- WHEN the island is generated
- THEN the raft is still offered, `caseta_club` is on the island with its tarp, hardwood and rope, and the island-generation solo guarantee is met by the raft

### Requirement: Mending a built raft
A built raft that has not launched (beached after a crossing, or built and still on the island) SHALL take a mend while its integrity is below its maximum: 1 driftwood and 1 rope, then 10 s of base work (Building skill, twice as fast for a Mecánico), then +35 integrity (tuning-pass-1, 2026-12-10; it was +20), never above the maximum. A mend can repeat. A raft at its maximum takes none. With exactly 1 player, that player deposits and works it alone. (Adds the numbers to docs/GAME_DESIGN.md §6 "Durability".)

#### Scenario: Solo mends on the coast cay
- **GIVEN** a 1-player run, offline, whose raft is beached on the coast cay at integrity 48 of 100, the player carrying 1 driftwood and 1 rope
- **WHEN** they start a mend at the raft, deposit both and work it for 10 s
- **THEN** the raft is at 83 of 100, the driftwood and the rope have left their inventory, and the raft can be launched at 83

#### Scenario: Two mends in a row
- **GIVEN** the same player at the same raft, carrying 2 driftwood and 2 rope
- **WHEN** they finish one mend and then a second
- **THEN** the raft is at 100 of 100

#### Scenario: A mend stops at the maximum
- **GIVEN** a 1-player run whose beached raft is at 90 of 100
- **WHEN** a mend completes
- **THEN** the raft is at 100 of 100

#### Scenario: A whole raft takes no mend
- **GIVEN** a 1-player run whose raft is at 100 of 100, the player carrying 1 driftwood and 1 rope
- **WHEN** they ask for a mend
- **THEN** no job starts and nothing leaves their inventory

#### Scenario: A Mecánico mends faster
- **GIVEN** a 1-player run whose only player is a Mecánico, at a beached raft at 50 of 100 with a mend's inputs deposited
- **WHEN** they work it for 5 s
- **THEN** the raft is at 85 of 100

### Requirement: Raft fittings
A built raft that has not launched SHALL take each fitting once, after its inputs and work time (Building skill, twice as fast for a Mecánico). The first three fittings are clavazón (4 nails, 20 s: maximum and integrity +20), defensas (1 inner tube and 1 rope, 10 s) and toldo (1 tarp and 2 driftwood, 15 s). A fitting the raft has is refused. A new fitting whose effects use existing stats is a data file with no script change. With exactly 1 player, that player fits the raft alone.

#### Scenario: Solo nails the raft on the coast cay
- **GIVEN** a 1-player run, offline, whose raft is beached on the coast cay at 70 of 100, the player carrying the 4 nails of the observation post
- **WHEN** they start the clavazón at the raft, deposit the nails and work it for 20 s
- **THEN** the raft is at 90 of 120 and has the clavazón, and the nails have left their inventory

#### Scenario: Solo puts a toldo on the sandbar raft
- **GIVEN** a 1-player run on the sandbar whose player has just built the raft at 100 of 100 and carries the hut's tarp and 2 driftwood
- **WHEN** they fit the toldo and work it for 15 s
- **THEN** the raft has a toldo and is still at 100 of 100

#### Scenario: A fitting only once
- **GIVEN** a 1-player run whose raft has the clavazón, the player carrying 4 more nails
- **WHEN** they ask for the clavazón again
- **THEN** no job starts and the nails stay in their inventory

#### Scenario: Fittings from data
- **GIVEN** the content catalog
- **WHEN** it loads `recipes/`
- **THEN** `raft_mend`, `raft_clavazon`, `raft_defensas` and `raft_toldo` load with Spanish and English names, and the content check reports no errors

### Requirement: Raft jobs are shared
A mend or a fitting SHALL be one job on the raft at a time, started by any player at the raft's work point. Its frame SHALL stand where the finished thing will: the locker's and the stove's in their own places beside the raft, a deck fitting's on the deck at its foot, and any other's (a mend, the sail, the outboard) at the work point; it is worked from anywhere along the raft, from the work point and from the frame. Any player deposits its inputs from their own inventory, progress is shared and shown to every peer, and work advances only while at least one player works it and every input is in. A client's start, deposit and work are intents the host applies. With exactly 1 player, that player does all of it.

#### Scenario: Two players pool a mend
- **GIVEN** a 2-player run whose raft is beached at 50 of 100, the host's player carrying 1 driftwood and the client's 1 rope
- **WHEN** the host's player starts a mend, both deposit and the client's player works it for 10 s
- **THEN** the raft is at 85 of 100 on both peers

#### Scenario: One job at a time
- **GIVEN** a 1-player run whose raft has an unfinished mend
- **WHEN** the player asks for the toldo
- **THEN** no second job starts until the mend is finished

#### Scenario: Nobody working
- **GIVEN** a raft whose mend has every input in and half its work done
- **WHEN** no player works it for 30 s
- **THEN** its progress is still half

#### Scenario: Solo, the locker is where it was built
- **GIVEN** a 1-player run whose player lays the locker's job
- **WHEN** they finish it
- **THEN** the locker stands where the frame stood, and the dust opens there

### Requirement: A launch ends an unfinished job
When a raft launches with an unfinished job, the host SHALL end the job and give each deposited item back to the player who deposited it, or drop it on the raft's cell when that player's inventory is full. Work done on it is lost. A job never makes a launch be refused, but whoever can take it further has it on the button before the launch ("Raft work comes before the launch"). With exactly 1 player, the deposits go back to that player.

#### Scenario: Solo launches in the middle of a mend
- **GIVEN** a 1-player run whose beached raft is at 60 of 100 with an unfinished mend holding the player's 1 driftwood and no rope
- **WHEN** the player launches the raft
- **THEN** the crossing starts at 60 of 100 and the driftwood is back in the player's inventory

### Requirement: The raft's state on every peer
A built raft's integrity, maximum, fittings and open job (its deposits and progress) SHALL be decided by the host and shown the same on every peer, including a peer that joins or rejoins while the raft lies on the island. A joiner rolls nothing. With exactly 1 player, offline, nothing is sent and the raft keeps its state.

#### Scenario: A joiner sees a fitted raft
- **GIVEN** a host whose beached raft is at 90 of 120 with the clavazón and a toldo, and a mend with its inputs in and half done
- **WHEN** a client joins and stands at the raft
- **THEN** the client shows the raft at 90 of 120 with both fittings and the mend at half

#### Scenario: Solo fits offline
- **GIVEN** a 1-player run, offline
- **WHEN** the player fits the toldo
- **THEN** the raft has the toldo and nothing is sent to anyone

### Requirement: Rubber padding
The raft SHALL take a fitting made of one spare inner tube: `raft_relleno.tres`, 1 inner tube and 1 rope, 12 s of work at the raft (half for a background with the building skill), which raises the raft's maximum and its integrity by 15, once per raft, and rides with the raft like every fitting. The tube is consumed: it can no longer be worn. One offline player fits it alone.

#### Scenario: Solo pads the raft
- **GIVEN** one offline player at their built raft (100/100) carrying 1 inner tube and 1 rope
- **WHEN** they choose "Relleno de goma" and work 12 s
- **THEN** the raft reads 115/115, the tube and the rope are gone, and the tube floats nobody

### Requirement: El cajón
The cajón fitting SHALL give the beached raft a shared locker of as many stacks as the fitting's data says (6), beside its work point. A tap SHALL open the locker panel for that player: stow the stack in hand, or take a slot's stack; the panel draws the locker's slots as the strip draws its own, the highlighted one in the ring. Keepsakes and the secret's item SHALL NOT go in. Food in it SHALL turn at its carried pace. The host SHALL hold the stacks and only move them for a player in reach.

#### Scenario: A lone player stows and takes back
- **GIVEN** exactly one player, offline, at a raft with the cajón and 3 cocos in hand
- **WHEN** they stow them from the panel and then take that slot
- **THEN** the locker holds 3 cocos, and then the player does again

#### Scenario: Food keeps turning
- **GIVEN** a raw fish in the locker and one carried, equally fresh
- **WHEN** 30 s pass
- **THEN** both have the same freshness left

#### Scenario: Out of reach
- **GIVEN** a player more than the hold reach from the locker
- **WHEN** they ask to stow
- **THEN** nothing moves

### Requirement: The cajón on every peer
Clients SHALL send stow and take as intents to the host. Every peer SHALL see the locker and its stacks as the host has them, a joiner included.

#### Scenario: A client stows through the host
- **GIVEN** a host and a client at a raft with the cajón, the client carrying 2 cocos
- **WHEN** the client stows them from its panel
- **THEN** the host's locker holds them, the client's copy shows them, and the client's player carries none

### Requirement: El fogón de lata
The fogón fitting SHALL give the beached raft a tin stove. A hold with one fuel and one tinder SHALL light it for the tuning's time. The pot the fitting is made with SHALL stand on it from the moment the work ends, so no second one is needed. While it burns the pot SHALL cook on it as on a fire. A player with something in hand who can light a cold stove SHALL light it with the pot on it; an empty hand, or one with nothing to light it with, SHALL be given what is in the pot and the pot back. Lighting SHALL raise smoke, but it SHALL NOT count as a lit fire. A launch SHALL take the stove and the pot on it to sea (fogon-a-bordo, crossing "The fogón goes to sea"). Every peer SHALL see it lit and the pot on it, and SHALL see it go out in the moment it does.

#### Scenario: A lone player cooks on the raft
- **GIVEN** exactly one player, offline, at a raft with the fogón, who spent their only pot on it, carrying a stick, dry grass and 2 raw fish
- **WHEN** they light it, put the fish in and cook
- **THEN** the dish is theirs, and when it burns out the pot offers its contents back

#### Scenario: Solo, what crosses
- **GIVEN** one offline player who launches with the stove lit and 2 raw fish in its pot, carrying a third
- **WHEN** they press at the stove at sea
- **THEN** they eat of the stew and the third fish stays in their bag: nothing more goes in the pot out there, as the fitting's note says

#### Scenario: Out for everybody at once
- **GIVEN** a stove with a tenth of a second left to burn, and one player offline or several
- **WHEN** it burns out on the host
- **THEN** the host tells it in that same step, without waiting for its next look at the stove

### Requirement: Sightings
A route whose starter kind is SIGHTING SHALL be started from a carrier seen just off the beach. Every peer SHALL place one per offered SIGHTING route, at the same path, on the water cell (deep or shallows) with a land cell beside it that is nearest the raft site (the solo spawn without one), each at least 4 cells from the ones before. A carrier with no starter POI SHALL keep at least 3 tiles, in a straight line, from the ground the raft is drawn over, so that no spot is within reach of both; where no such water exists it SHALL take the nearest as if the raft were not there. It SHALL show and be usable only while every clock or weather requirement of the route holds on the shared clock; using it SHALL ask the host to start the route, and the host SHALL check every requirement as for any route. Riders SHALL gather within the route's boarding radius of the carrier. A SIGHTING route SHALL be discovered only by a player within its reveal radius of the carrier while it shows; the host SHALL check discovery at least once a second. Solo alternative: none needed; one player sees, finds and uses it alone.

#### Scenario: The carrier waits by the beach
- **GIVEN** an island offering a SIGHTING route
- **WHEN** it is furnished on the host and on a client
- **THEN** both have the carrier at the same path and cell, on water beside land

#### Scenario: Seen only when near
- **GIVEN** exactly one offline player 40 tiles from the dolphin pod at dawn in calm weather
- **WHEN** discovery is checked, and again with the player beside the pod by day, and again beside it at the next dawn
- **THEN** the dolphins are discovered only the third time

#### Scenario: Solo hails the boat, not the raft
- **GIVEN** one offline player on any island that offers the fishing boat, at noon with a mirror, on the beach beside the boat
- **WHEN** they press interact
- **THEN** the boat is hailed and the raft's site is not worked

### Requirement: Follow the dolphins
The `dolphins` route SHALL be a SIGHTING route (`game/resources/routes/dolphins.tres`) that needs dawn and clear weather, takes each swimmer within 6 tiles of the pod with at least 75 energy, and crosses swimming (vessel DOLPHIN_POD) with a 0.2 swim drain factor and no shark, neither one of the crossing's plan nor one that rides along ("Crossing creature roll"). It is found within 12 tiles of the pod. Missing dawn means waiting for the next one. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one swimmer at 75 energy is a full party.

#### Scenario: Solo follows the pod to the next island
- **GIVEN** exactly one offline player at 90 energy beside the pod at dawn in calm weather, on an island whose next island is the coast cay
- **WHEN** the player uses the pod and the 60 s crossing runs
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: A tired swimmer stays
- **GIVEN** exactly one offline player at 70 energy beside the pod at dawn
- **WHEN** the player uses the pod
- **THEN** the route does not start; at 80 energy it does

#### Scenario: Missing the dawn
- **GIVEN** a discovered pod and a rested player beside it
- **WHEN** they ask to start the route by day
- **THEN** it is refused, and it starts at the next dawn

#### Scenario: No shark with the pod
- **GIVEN** the `dolphins` route
- **WHEN** its crossing plan is rolled for any seed
- **THEN** the plan holds no shark pass

#### Scenario: Co-op, only the rested go
- **GIVEN** a host at 60 energy and a client at 100 beside the pod at dawn
- **WHEN** the client asks to start the dolphins twice within 6 s
- **THEN** only the client leaves and the host keeps the island and its routes

#### Scenario: Solo, no hammerhead rides along
- **GIVEN** exactly one offline player who leaves the fifth island with the pod, and a hammerhead whose crossing rule always comes up
- **WHEN** the crossing launches
- **THEN** no hammerhead is placed; beside a raft on the same sea one is

### Requirement: Clock conditions
`DAY_PHASE_IS` SHALL hold while the player's clock is in the condition's phase, and `TIME_IN_PHASE` while it is in that phase between `window_s.x` and `window_s.y` seconds into it (a negative bound counts back from the phase's end).

#### Scenario: The boat's first hour
- **GIVEN** a TIME_IN_PHASE condition for the night with window (0, 30)
- **WHEN** the clock reads 20:15, then 23:00
- **THEN** it holds the first time and not the second

### Requirement: Signal a fishing boat
The `fishing_boat` route SHALL be a SIGHTING route: the boat shows off the beach only in the first hour of the night, the last hour before dawn and the hour of noon (12:00 to 13:00). To hail it a player SHALL have a lit fire within 3 tiles at night, or a mirror under a clear sky at noon; it takes everyone within 6 tiles of the boat. A hail a patrol sees SHALL not start. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one player lights the fire or flashes the mirror and hails alone.

#### Scenario: Solo hails the boat to the next island
- **GIVEN** exactly one offline player beside the boat at 20:15 with a lit fire one tile away, on an island whose next island is the coast cay, and a boat that stops
- **WHEN** the player hails it and the crossing runs
- **THEN** the route starts for that player alone, they land on the coast cay, and no boat is beached there

#### Scenario: No fire, no signal
- **GIVEN** exactly one offline player beside the boat at 20:15 with no fire near
- **WHEN** the player hails it
- **THEN** nothing starts and the boat is not asked

#### Scenario: Seen in a patrol's light
- **GIVEN** exactly one offline player with a fire beside the boat at 20:15 and a patrol boat whose lit cone covers them
- **WHEN** the player hails it
- **THEN** the launch is seen and the player stays

#### Scenario: Solo, the mirror at noon
- **GIVEN** exactly one offline player beside the boat at 12:10 under a clear sky, carrying a mirror, and a boat that stops
- **WHEN** they hail it
- **THEN** the route starts for them alone

#### Scenario: Solo, a fire at noon
- **GIVEN** the same player with a lit fire beside them and no mirror
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Te falta: espejo."

#### Scenario: Solo, the mirror at night
- **GIVEN** exactly one offline player at 20:15 with a mirror and no fire
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Sin candela al lado no te ven."

### Requirement: Carriers that may not stop
A route whose `success_chance` is below 1 SHALL be answered once per in-game hour: the host draws once from a seed of the run seed, the route id and the hour, and a carrier that does not stop is not asked again that hour. A refusal SHALL spend nothing and leave every player on the island.

#### Scenario: One answer an hour
- **GIVEN** a hailed boat that did not stop at 20:15
- **WHEN** it is hailed again at 20:20
- **THEN** it goes past again, whatever its chance, and it can stop at 05:15

#### Scenario: Near its chance
- **GIVEN** the `fishing_boat` route (0.6)
- **WHEN** 400 hours are asked
- **THEN** it stops in 50 to 70 percent of them, and each hour answers the same way twice

### Requirement: Tended carriers
A SIGHTING route whose carrier needs care (`RouteData.free_hold_s` above 0, or a `feed_item_id` with a `feed_count`) SHALL carry nobody until it is freed and fed. Using the carrier SHALL first free it after holding interact for `free_hold_s` (a tool in hand whose verb fits `free_tool_kind` shortens the hold), then take one `feed_item_id` from the user's own inventory per use until `feed_count` are fed, and only then ask the host to start the route. Every player SHALL be offered the carrier's prompt at every stage; a hold with nothing the step under way takes in hand SHALL take nothing and SHALL tell that player what it takes. The care SHALL be the host's, and every client, a joiner included, SHALL hear it through the island's routes node. When the route starts, the carrier SHALL be gone for every peer. A SIGHTING route with no discover conditions SHALL be discovered by a player within its reveal radius of the carrier. Solo alternative: none needed; one player frees, feeds and rides alone.

#### Scenario: Hungry, she carries nobody
- **GIVEN** exactly one offline player beside a freed Vieja who has eaten two fish
- **WHEN** the player asks to start the turtle route
- **THEN** it is refused, and it starts after the third fish

#### Scenario: The care reaches a joiner
- **GIVEN** a host that freed Vieja and fed her two fish
- **WHEN** a client joins
- **THEN** the client's Vieja is freed with two fish fed

#### Scenario: Empty hands
- **GIVEN** exactly one offline player with no fish beside a freed Vieja
- **WHEN** they hold interact on her
- **THEN** she eats nothing and the notice row reads "Te falta: pescado crudo."

### Requirement: Ride the turtle
The `turtle` route SHALL be a SIGHTING route (`game/resources/routes/turtle.tres`) with carrier Vieja, tangled in a net on the water beside the beach, there at any hour, found within 10 tiles. She is freed in 8 s by hand or 3 s with a blade in hand (the blade wears), and fed three raw fish. She SHALL take two riders: the sender and the nearest other player within 3 tiles. The crossing's vessel is the turtle (integrity 80, not beached on arrival), and a shark attack or a squall SHALL throw every rider who is not holding on (tied down) into the water. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one rider fills a two-seat carrier.

#### Scenario: Solo rides Vieja to the next island
- **GIVEN** exactly one offline player beside Vieja on an island whose next island is the coast cay, with three raw fish
- **WHEN** the player frees her, feeds her the three fish, rides her and the crossing runs
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: A knife cuts the net
- **GIVEN** exactly one offline player beside a tangled Vieja
- **WHEN** they hold interact bare-handed, and again with a knife in hand
- **THEN** the hold is 8 s bare-handed and 3 s with the knife

#### Scenario: She dives in a squall
- **GIVEN** one rider on the turtle, not tied down
- **WHEN** a squall or a shark attack lands
- **THEN** the rider is in the water; a rider tied down stays on

#### Scenario: Two seats for three
- **GIVEN** three players beside a freed and fed Vieja
- **WHEN** a client asks to start the turtle twice within 6 s
- **THEN** the client and the nearest other player leave, the third stays with the raft still on offer, and Vieja is gone for every peer

### Requirement: Tarp sail
The `tarp_sail` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/tarp_sail.tres`), needing the raft built, fitted with the vela de lona and the trade wind blowing; it is found by any player on the island while the trade wind blows. It takes everyone the raft takes, sails the raft (beached with its integrity and fittings), lasts 45–60 s before the sail's own pace, and rides the trade wind's east push of 1 tile/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one player fits, launches and steers alone.

#### Scenario: Solo sails in the trade wind
- **GIVEN** exactly one offline player beside a beached raft fitted with the sail, on an island whose next island is the coast cay, in the trade wind
- **WHEN** the player launches the raft and the crossing runs with them aboard
- **THEN** the tarp sail route starts for that player, the sail is set, and they land on the coast cay with the raft and its sail beached

#### Scenario: No sail or no wind is the raft
- **GIVEN** the same player and raft
- **WHEN** the raft has no sail, or the weather is calm
- **THEN** the launch is the raft route

### Requirement: The raft's variants
A launch from a built structure (the BUILD_SITE route named as its recipe: the raft) SHALL sail the first offered, discovered route from the same structure whose requirements hold for the sender or, where the route's data says any player will do, for anybody the launch takes aboard, and the raft route otherwise. Every route started from the raft SHALL leave a fresh raft site and carry the raft's locker, as the raft's own launch does. The same holds with exactly 1 player.

#### Scenario: The launch hands over
- **GIVEN** an island offering the raft and the tarp sail, the raft fitted with the sail, the trade wind blowing and the tarp sail discovered
- **WHEN** a player launches the raft
- **THEN** the tarp sail route starts, and the raft site is empty again

### Requirement: Care steps
A tended carrier SHALL take, after its feeding, each of its care steps in order: `count` units, each any one of the step's items from the user's own inventory, one a use, with the step's own prompt. Every player SHALL be offered it, and a hold by one who carries none of the step's items gives nothing and says what it takes ("Tended carriers"). The units given SHALL be the host's and reach every client and joiner as the turtle's care does. Solo alternative: none needed; one player gives every unit.

#### Scenario: The step's prompt on a joiner
- **GIVEN** a host that bailed the wreck and gave it four nails and one resin
- **WHEN** a client joins
- **THEN** the client's wreck shows the caulking prompt

### Requirement: Route finds
An island that offers a route with `island_finds` SHALL lay those items as host pick-ups, one stack per item, on land a player can walk to from the landing, at least 10 steps from it and 8 apart, never scaled by party size. Where no such cell is left (the last buoy's deck), a find SHALL lie on a free dry cell a player walks to from the landing, clear of the ground the raft is worked on, 2 tiles from the other finds while they fit and never on top of anything else that lies there. The binoculars swim SHALL lay one pair of binoculars. Solo alternative: none needed.

#### Scenario: The wreck's parts are on the island
- **GIVEN** an island offering the wreck
- **WHEN** its pick-ups are laid
- **THEN** 4 nails, 2 resin and a fuel drum lie on walkable land

#### Scenario: Binoculars on the sandbar
- **GIVEN** exactly one offline player on the sandbar, which offers the binoculars swim
- **WHEN** its pick-ups are laid
- **THEN** one pair of binoculars lies on walkable land at least 10 steps from the landing

#### Scenario: Solo, the instruments on the buoy's deck
- **GIVEN** exactly one offline player landed on the last buoy, which offers the Gulf Stream
- **WHEN** its pick-ups are laid
- **THEN** a compass and the charts lie apart on the deck, off the raft's ground

### Requirement: Repair the wreck
The `wreck_repair` route SHALL be a SIGHTING route (`game/resources/routes/wreck_repair.tres`) whose launch lies in the water by the beach at any hour, found within 12 tiles. It is bailed in a 10 s hold, then takes 4 nails, 2 resin and an oar or a fuel drum; then it takes everyone within 6 tiles. Its crossing is the boat (integrity 200, not beached), 60–75 s, threats, sharks and squall damage ×0.5, nobody dumped. Once it leaves it is gone for every peer. The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; one rider is everyone.

#### Scenario: Solo repairs and sails the wreck
- **GIVEN** exactly one offline player on an island offering the wreck, whose next island is the coast cay
- **WHEN** the player picks up the laid parts, bails the launch, gives it the nails, the resin and the drum, and sails it
- **THEN** the route starts for that player alone and they land on the coast cay

#### Scenario: Leaking, it carries nobody
- **GIVEN** a bailed launch with four nails and no resin
- **WHEN** a player asks to start the route
- **THEN** it is refused

### Requirement: Ride the Gulf Stream
The `gulf_stream` route SHALL be a BUILD_SITE route started by the raft itself (`game/resources/routes/gulf_stream.tres`), needing the raft built and, among those the launch takes aboard, the compass, the charts and somebody who is a Maestro or has Navegación 2: three riders may bring one each, and whoever launches need have none of them. What a player on the beach out of the raft's reach carries SHALL NOT count, and a refusal names what nobody aboard has; it is found by a player carrying the charts. The compass and the charts are read as their capabilities (STEER, NAVIGATE_STREAM), so any item with those capabilities counts for them, and a start refused for one names the tool by what it does. An island offering it SHALL lay a compass and the charts. It takes everyone the raft takes, sails the raft, lasts 40–50 s and rides the Stream's east push of 2 tiles/s (crossing "Riding a current"). The reef chain SHALL roll it as a non-guaranteed row; the raft stays guaranteed. Solo alternative: none needed; a lone navigator launches and stays aboard.

#### Scenario: Solo navigates the Stream
- **GIVEN** exactly one offline player with Navegación 2 on an island offering the Stream, whose next island is the coast cay, with a beached raft
- **WHEN** the player picks up the laid compass and charts, launches the raft and stays aboard
- **THEN** the Gulf Stream route starts, the drift stays 0 and they land on the coast cay with the raft beached

#### Scenario: Refused for a missing tool
- **GIVEN** exactly one offline Maestro with the charts, a beached raft and nothing that steers
- **WHEN** they start the Gulf Stream
- **THEN** nobody leaves and the refusal reads "Te falta con qué saber dónde queda el Norte (con las cartas, aguantas el rumbo)."

#### Scenario: The secret instruments never count
- **GIVEN** a player with Navegación 2 carrying the charts and the broken compass
- **WHEN** they launch the raft
- **THEN** the launch is the raft route

#### Scenario: The navigator falls in
- **GIVEN** a solo navigator aboard the Stream
- **WHEN** they are in the water for 20 s
- **THEN** the drift reaches 40 tiles and the crossing is carried past the island

#### Scenario: A crew shares what it takes
- **GIVEN** a host with the compass and a client who is a Maestro and has the charts, both beside the built raft
- **WHEN** the host launches the raft
- **THEN** the Gulf Stream route starts for both, and its course is held whoever launched it

#### Scenario: The papers stayed on the beach
- **GIVEN** the same crew with the compass's bearer out of the raft's boarding reach
- **WHEN** the other launches the raft
- **THEN** the launch is the raft route

### Requirement: The turtle nest
Where a carrier with a nest (`RouteData.nest_item_id`) is placed and the island's seeded `nest_chance` roll passes, the nest SHALL lie on the free dry beach cell nearest her. Holding interact for `nest_hold_s` SHALL dig it up once and lay its eggs beside the hole; from then on the carrier SHALL carry nobody on that island, her prompt saying why. Every peer SHALL hear the dig. Solo alternative: none needed.

#### Scenario: The price is on the prompt
- **GIVEN** exactly one offline player beside Vieja's nest
- **WHEN** the prompt shows
- **THEN** it names the price: Vieja will not carry them

#### Scenario: Solo takes the eggs and loses the ride
- **GIVEN** exactly one offline player beside Vieja's nest on an island that offers her
- **WHEN** the player holds interact for 4 s on the nest
- **THEN** four turtle eggs lie beside the hole, Vieja's prompt says she will not carry them, and starting the turtle route is refused even after she is freed and fed

#### Scenario: The dig reaches a joiner
- **GIVEN** a host who dug up Vieja's nest
- **WHEN** a client joins
- **THEN** the client's nest is dug and its Vieja refuses everyone

### Requirement: Turtle eggs
Vieja's nest SHALL hold four turtle eggs, dug in 4 s by hand, on 60% of the islands that offer her. A raw egg SHALL feed a little (hunger +8) with a chance of an upset stomach and name its roasted form (hunger +15, no risk); both go in the pot as meat. Solo alternative: none needed.

#### Scenario: Solo eats the eggs
- **GIVEN** exactly one offline player holding turtle eggs and a pot on a lit fire
- **WHEN** they eat one raw, and cook two in the pot
- **THEN** the raw egg feeds a little, and the pot gives two servings of stew

### Requirement: The ghost net is there 70% of the time
The reef chain's `turtle` row SHALL set its carrier chance to 0.7 (docs/ISLANDS.md, the ghost net: 70%): when a reef's route roll picks the turtle and the net's own seeded roll fails, the turtle SHALL NOT be offered on that island and its slot goes to another route; the raft stays guaranteed. (Builds on `turtle-route`'s "Ride the turtle", not yet archived.) Solo alternative: none needed.

#### Scenario: No net, no turtle
- **GIVEN** a reef whose route roll picks the turtle and whose ghost net roll fails
- **WHEN** its routes are listed
- **THEN** the turtle is not among them, and the island still offers its rolled count with the raft

### Requirement: A route granted by an effect
The effect `GRANT_ROUTE` SHALL make the island the party is on offer its route from then on, already discovered. Paid by an NPC's favour, the NPC SHALL carry it by name (the rules of a named carrier: one boatload, and he sails with it), and a SIGHTING route's carrier SHALL appear on the free shore water cell nearest the NPC's cell, clear of the island's other carriers and of the raft as every carrier with no starter POI ("Sightings"); applied by anything else, it appears nearest the actor by the same rule and nobody carries it by name. A carrier under guard (the guard's dinghy) lies where its guard left it, whatever is near. The host SHALL tell every peer, with the carrier's cell, so every peer has the same carrier at the same place, and SHALL tell every player who joins later before it tells them who left by which route. The grant SHALL do nothing for an unknown route, a route the island already offers, a route the journey's last island does not offer there, or a SIGHTING route with no shore water for its carrier. An island that loads anew SHALL be granted again a route an NPC's favour granted on it, where that NPC stands again. A client SHALL ignore a grant that does not come from the host. Solo: the one player's favour grants the route and they may ride it alone.

#### Scenario: Solo, the boat comes for the traps
- **GIVEN** one offline player on the first reef who hands Ramón his four traps
- **WHEN** the favour is paid
- **THEN** the island offers `esperanza_nasas`, discovered, carried by Ramón, and its boat floats on the shore water cell nearest Ramón

#### Scenario: Solo, the ride
- **GIVEN** that player standing within 6 tiles of the boat, out of a patrol's sight
- **WHEN** they board it
- **THEN** they leave the island on La Esperanza II with no price paid, Ramón's standing figure is gone, the boat is gone, and the flag `rode_with_ramon` is set

#### Scenario: She holds four and he counts himself
- **GIVEN** four players by the boat
- **WHEN** one of them boards, and again within 6 s
- **THEN** that player and the two nearest the boat leave, and the fourth stays

#### Scenario: A client has the boat
- **GIVEN** a host and a client (with 1 player the host's own routes are the whole case)
- **WHEN** the host grants `esperanza_nasas` near Ramón
- **THEN** the client offers it too, with its carrier at the same position, and can board it

#### Scenario: A joiner has the boat
- **GIVEN** a host that granted `esperanza_nasas`
- **WHEN** a player joins
- **THEN** the joiner offers it, with its carrier at the same position

#### Scenario: Nothing twice
- **GIVEN** an island that already offers `esperanza_nasas`
- **WHEN** it is granted again
- **THEN** nothing changes and no client is told

#### Scenario: Only the host grants
- **GIVEN** a client
- **WHEN** a grant reaches it from anyone but the host
- **THEN** the client's routes do not change

#### Scenario: La Esperanza II, por las nasas
- **GIVEN** the route `esperanza_nasas`
- **WHEN** it is read
- **THEN** it is a SIGHTING route drawn as La Esperanza II, with no requirement, FIXED capacity 3, seen at launch, and its own prompt words and arrival lines

### Requirement: The skiff
Route `esquife` SHALL be a fisherman's skiff on its side in a mangrove channel: a sighting carrier on the shallow water beside its starter POI `esquife_varado`. A player bails it with a 10 s hold, then any player gives it its care steps, one item per use: 6 nails, 2 resin, then an oar or a fuel drum; the island lays 6 nails, 2 resin and a fuel drum. Repaired, it takes everyone within 6 tiles: a boat of integrity 160, not beached, 60–75 s, threats, sharks and squall damage halved, nobody thrown off; gone after one trip. The mangrove maze offers it on every run. The host keeps its care; every peer and every joiner sees it. With exactly 1 player, offline, the lone player bails, mends and leaves in it.

#### Scenario: Solo leaves the mangrove in the skiff
- **GIVEN** a 1-player run, offline, landed on island 3 `mangrove_maze` with the skiff's parts in hand
- **WHEN** the player bails the skiff, gives it 6 nails, 2 resin and the fuel drum, and launches
- **THEN** the crossing starts on a boat of integrity 160 and the party lands on island 4

#### Scenario: A client mends it through the host
- **GIVEN** a host and a client on the mangrove key
- **WHEN** the client's player bails the skiff and gives it 6 nails, 2 resin and an oar
- **THEN** the client sees each unit given and the step its prompt names, the client's launch takes everyone within 6 tiles, and the skiff is gone on every screen

#### Scenario: A peer back from a drop finds the care
- **GIVEN** a host and a client on the mangrove key, the skiff bailed and given its 6 nails by the host's player
- **WHEN** the client drops and joins again
- **THEN** the client's skiff is bailed, holds its 6 nails and asks for the resin, on the same water

### Requirement: Finds the island lays itself
A chain's route entry SHALL be able to say that the island lays the route's finds in its own POIs; route finds are then not laid for that route on that chain. Off by default. The rocky key's binoculars-and-swim entry says so: its only binoculars lie beside the cairn. With exactly 1 player, offline, the lone player takes the binoculars from beside the cairn and can start the swim.

#### Scenario: One pair of binoculars, at the cairn
- **GIVEN** a 1-player run, offline, landed on island 4 `rock_colony`
- **WHEN** the island is furnished
- **THEN** exactly one binoculars lies on the island, one cell from the cairn, and the binoculars-and-swim route is offered

### Requirement: The tide takes the bar
When the last tide's last step comes, the host SHALL start the island's raft route for every player still on the island who could board (not dead, downed, in a last stand, captive or taken): no requirement is checked and nothing is spent, the refusal line under which a loose raft does not launch does not apply, no patrol's sight stops it and no boarding radius limits it; the raft's variant (under sail, in the Gulf Stream) leaves instead when one is discovered and holds for the first rider, as a launch from the raft picks; companions beside the raft board as on any launch. The raft's integrity, fittings and stove leave with it as on any launch, and every client hears the departure as on any launch. With no raft standing, nothing leaves, and the build site still takes work. With exactly 1 player, offline, the lone player leaves the same way.

#### Scenario: Solo leaves with the tide on a loose raft
- **GIVEN** a solo player on a final bar beside a raft at 10 integrity, which a launch would refuse
- **WHEN** the last step comes
- **THEN** the player has left by the raft route, the crossing that starts is the final crossing and the raft left at 10 integrity

#### Scenario: Nobody on the bar can leave without a raft
- **GIVEN** a solo player on a final bar whose build site was never finished
- **WHEN** the last step comes
- **THEN** nobody has left, the player swims on the flooded bar and the site still takes the raft's inputs

#### Scenario: Every player who can board leaves
- **GIVEN** a host and a client on a final bar, the client 20 tiles from the raft, the raft at 50 integrity
- **WHEN** the last step comes
- **THEN** both peers have left by the raft route on the host and on the client

### Requirement: The sea closed by the hurricane
On the storm key no route SHALL launch from the party's landing until the hurricane has passed: a launch, a hail or a boarding asked while the hurricane is warned or blowing is refused by the host with the reason that nothing leaves until the hurricane passes ("Hasta que no pase el ciclón no sale na'."), spending nothing; once the trade wind comes in, routes launch as on any island. Every peer's prompt says so while it holds. With exactly 1 player, offline, the lone player's launch is refused and then allowed by the same rule.

#### Scenario: Solo cannot leave before the storm
- **GIVEN** one offline player on the storm key with a whole raft, 30 s after the landing
- **WHEN** they launch it
- **THEN** the launch is refused with that line and the raft and its integrity are unchanged; after the hurricane has passed the same launch sails

### Requirement: Tying the raft down
On an island whose hurricane has not come in yet (the storm key, from the landing until 2 s before the storm starts), a raft that is not tied down SHALL offer a job at its work point, "Amarrar la balsa": 2 rope and 3 s of work, fed and worked by anyone as a mend is. When the job is done in that time the raft is tied, and it stays tied until it sails; one done later holds nothing. When the hurricane comes in, a raft that is not tied down is smashed: it is gone with its fittings, and its locker's stacks, 2 driftwood and 1 rope lie where it stood; a tied raft loses the hurricane's damage to a tied raft (25) of its integrity, never below 5, and keeps everything else, but for an unfinished job that is not the plain mend when it is left under 30: that one ends and its materials go back as at a launch ("A raft too loose to sail keeps her mend free"). The raft's site stays, so a raft can be built again there. The tie and the smash are host state that every client and a late joiner see. With exactly 1 player, offline, the lone player ties the raft down alone.

#### Scenario: Solo ties the raft down
- **GIVEN** one offline player on the storm key with 2 rope beside their raft at 70 integrity, the hurricane warned
- **WHEN** they choose "Amarrar la balsa" at the raft's work point, feed it the 2 rope and work it 3 s, and later the hurricane comes in
- **THEN** the raft is tied, the 2 rope are gone, and when the storm came in the raft lost 25 and stands at 45

#### Scenario: An untied raft is smashed
- **GIVEN** one offline player whose raft is not tied down when the hurricane comes in
- **WHEN** the storm comes in
- **THEN** the raft is gone, 2 driftwood and 1 rope lie where it stood, and the raft's site takes a new raft's parts

#### Scenario: No tie where no hurricane is coming
- **GIVEN** one offline player at a raft on a reef, and on the storm key after the hurricane has come in
- **WHEN** they open the raft's jobs
- **THEN** "Amarrar la balsa" is not among them

#### Scenario: Solo, after the storm
- **GIVEN** one offline player whose tied raft stands at 40 with an unfinished toldo holding 2 driftwood
- **WHEN** the hurricane comes in and leaves her at 15
- **THEN** the toldo's job is gone, the driftwood is back, and a mend can be laid

### Requirement: The rowboat
Route `bote_remos` SHALL be the lighthouse keeper's rowboat, tied at the dock: a sighting carrier on the shore water nearest the dock's cell, showing at any hour and found within 10 tiles. The lighthouse key SHALL offer it on every run, standard or dark variant, beside the raft, and still roll one or two of the Gulf Stream, the fishing boat, the dolphins and the sail (`docs/ISLANDS.md` "Lighthouse key", escape routes). With exactly 1 player nothing differs.

#### Scenario: Every lighthouse offers the rowboat by its dock
- **GIVEN** island 4 of `lighthouse_caridad` generated for a 1-player run, for each of 200 run seeds
- **WHEN** its routes are rolled
- **THEN** it offers the raft and the rowboat and one or two of the other four, and the rowboat starts at the dock's cell

#### Scenario: The dark lighthouse keeps its rowboat
- **GIVEN** a lighthouse island whose variant is `apagado`
- **WHEN** it is furnished
- **THEN** the rowboat floats on the water beside the dock as on the standard island

### Requirement: Mending the rowboat
The rowboat SHALL be bailed with an 8 s hold, then take two oars, one a use, each a hardwood or a shovel oar from the user's own hands, in a 12 s hold. An island offering it SHALL lay 2 hardwood as one stack (route finds). Its care is a repair: a companion near it who mends faster shortens both holds. The host keeps the care; every peer and joiner sees it. With exactly 1 player, offline, the lone player bails it and shapes both oars.

#### Scenario: Solo rows away from the lighthouse
- **GIVEN** a 1-player run, offline, landed on island 4 `lighthouse_caridad` with nobody else in the party
- **WHEN** the player picks up the laid hardwood, bails the rowboat, gives it the two pieces and launches
- **THEN** the bailing held 8 s and each oar 12 s, the crossing starts on a boat of integrity 120, and the player lands on island 5

#### Scenario: Papo shapes the oars twice as fast
- **GIVEN** a bailed rowboat and Papo, alive and following, within his skill range of it
- **WHEN** a player with a hardwood in hand reads the oar's hold
- **THEN** it is 6 s, and the bailing of another rowboat beside Papo is 4 s

#### Scenario: A ready oar counts
- **GIVEN** a bailed rowboat and a player carrying one shovel oar and one hardwood
- **WHEN** the player gives it two oars
- **THEN** the hardwood goes in first, then the shovel oar, and the rowboat takes riders

#### Scenario: With no oars it carries nobody
- **GIVEN** a bailed rowboat holding one oar
- **WHEN** a player asks to start the route
- **THEN** it is refused, and the prompt still asks for an oar (1/2)

#### Scenario: A client mends it through the host
- **GIVEN** a host and a client on the lighthouse key
- **WHEN** the client's player bails the rowboat and gives it two hardwood
- **THEN** the client sees each step, the host keeps the care, and a client that joins afterwards finds it bailed with both oars

### Requirement: The rowboat's crossing
Mended, the rowboat SHALL take everyone within 5 tiles: a boat of integrity 120, not beached, 75–90 s, threats ×1, sharks and squall damage ×0.75, nobody thrown off. Once its riders leave it is gone for every peer. A party's finished raft comes in tow ("A boat tows the raft"); one only begun stays on the island. With exactly 1 player, offline, the lone rider is everyone and lands as on any crossing.

#### Scenario: The boat is gone once it leaves
- **GIVEN** a host and a client on the lighthouse key, the rowboat mended
- **WHEN** the party launches it
- **THEN** the crossing is a boat of integrity 120, and on the next island no rowboat is kept

### Requirement: Care step holds
A care step SHALL take each unit in its own hold when it names one (`hold_s` above 0), and in the carrier's usual 1 s hold otherwise. On a carrier whose care is a repair, a companion near it whose skill mends faster SHALL divide that hold by the skill's factor, as it divides the bailing. The rest of the care is unchanged. With exactly 1 player nothing differs.

#### Scenario: The wreck's steps keep their short hold
- **GIVEN** the wreck bailed and waiting for its nails, whose step names no hold
- **WHEN** a player reads the hold
- **THEN** it is 1 s, with or without Papo beside it

### Requirement: Route start effects
A route's `on_start_effects` SHALL apply at the starting player, on the host, once the route is sure to leave (after its items are spent, before the riders depart); a start that is refused applies none.

#### Scenario: The car is heard
- **GIVEN** a solo player starting the ready almendrón
- **WHEN** the route starts
- **THEN** the world event bus records one noise from `almendron` at the player and the run flag `almendron_a_bordo` is set

### Requirement: The almendrón on the reef
The reef chain SHALL roll the almendrón (weight 0.6, never guaranteed) with the beached car `almendron_varado` as its starter POI: on the beach, with 3×3 shade under the chassis and its parts. The raft stays the first route.

#### Scenario: The car comes with its parts
- **GIVEN** the reefs of the first 120 run seeds
- **WHEN** one of them offers the almendrón
- **THEN** it has the car's parts in the car's group, shade round them, water within 8 tiles, and the raft first

### Requirement: A vessel laid whole by a set piece
A set piece's `LAY_VESSEL` effect SHALL lay the vessel its recipe names at the island's build site for that recipe when that site is unbuilt: the deposits in it lie back on the sand on its land side, it completes as at the end of its work (it becomes the vessel on every peer, joiners included), and the vessel gets the fitting the effect names with its integrity at its new maximum. When the island already has that vessel built or beached, or has no such site, the recipe's own inputs and the fitting's SHALL lie at the set piece instead. Every player on the island reads which. The vessel is launched as any built raft. One player offline: the same.

#### Scenario: A raftless arrival gets the raft
- **GIVEN** a solo run that reached the village by Ramón's boat, its raft site holding 2 driftwood deposited
- **WHEN** a set piece lays the raft with the padding
- **THEN** a raft at 115 of 115 with the padding lies at the site, the 2 driftwood lie on the sand beside it, and the player can launch it

#### Scenario: A raft already on the shore
- **GIVEN** a solo run whose raft lies beached at the village at 60 of 100
- **WHEN** a set piece lays the raft with the padding
- **THEN** the beached raft is unchanged and 6 driftwood, 3 inner tubes and 4 rope lie at the set piece

### Requirement: The tiger rams a launching raft
While el tigre hunts on the island (not driven off and not dead) within its hearing radius of a raft's launch point, a raft that launches there SHALL set out with the integrity it had and SHALL carry one pass of hers at sea: a shark pass at the crossing tuning's `boss_pass_at_s` (or just after a squall's blow or the coast guard cutter's window it would meet, so that her fin shows only once the cutter is done), warned like any shark pass and shooed by the same hold, which unshooed SHALL take her vessel damage from the vessel instead of a reef shark's hit. No rock, debris or flotsam SHALL come within `boss_pass_clear_s` of her pass. The lashings floor SHALL read the integrity the raft launched with, before her pass. A launch out of her hearing radius, or while she is driven off, SHALL carry no pass of hers. Her pass SHALL be named as hers on the crossing's line, on every peer (the play state's "boss"). The raft's launch prompt SHALL say she would follow while she hunts within her hearing radius of the raft. Other vessels are not followed. Solo: the lone player's launch follows the same rule, and one rider can shoo her.

#### Scenario: Launch while it is gone
- **GIVEN** el tigre driven off
- **WHEN** the party launches the raft
- **THEN** the crossing starts with the raft's full integrity and carries no pass of hers

#### Scenario: Solo, a launch she hears sets out whole
- **GIVEN** a 1-player run on island 5 with el tigre hunting 5 tiles from a raft at 100, offline
- **WHEN** the player launches the raft
- **THEN** the launch prompt warned "La Jefa ronda: te va a seguir" first, the crossing starts at 100 and its plan holds her pass

#### Scenario: Solo, out of her earshot
- **GIVEN** a 1-player run on island 5 with el tigre hunting beyond her hearing radius of the raft
- **WHEN** the player launches the raft
- **THEN** the prompt adds no warning and the crossing carries no pass of hers

#### Scenario: Solo, shooed or not
- **GIVEN** a 1-player crossing carrying her pass on a raft at 100
- **WHEN** the rider shoos her fin before the strike
- **THEN** the raft keeps 100; unshooed it falls to 75 and still counts as having set out whole for the lashings floor

#### Scenario: Solo, the cutter comes first
- **GIVEN** a 1-player crossing whose cutter sweeps at the time her pass would come
- **WHEN** her pass is placed
- **THEN** it comes after the cutter's window by at least the shark's warning, so the rider who hides does not have to rise to shoo her

#### Scenario: A cutter that stays in port
- **GIVEN** a crossing whose cutter stays in port
- **WHEN** her pass is placed
- **THEN** it comes at `boss_pass_at_s`

### Requirement: A launched raft drops late messages
A raft's copy on a client SHALL ignore a message from the host that reaches it after it was launched and taken off the island, without an error.

#### Scenario: The locker unloads as the raft launches
- **GIVEN** a raft with a locker holding two cocos, and a host and a client
- **WHEN** the raft launches and the host's locker message reaches the client's copy after it left the island
- **THEN** the message is dropped, no error is logged, and the cocos cross with the raft

#### Scenario: Solo
- **WHEN** one player launches a raft offline
- **THEN** no message is sent and nothing changes

### Requirement: Vieja waits at her ghost net
On a reef that offers the turtle and holds her ghost net (docs/ISLANDS.md, reef POIs), Vieja SHALL wait tangled on the water cell nearest the net's anchor, the same cell on every peer, placed before any carrier without a starter POI. Without the net she SHALL wait by the raft site, clear of the raft ("Sightings"). Freeing, feeding and riding her are unchanged. Solo alternative: none needed; one player frees her alone (8 s by hand, 3 s with a blade), feeds her three fish and rides her.

#### Scenario: A lone player finds her at the net and rides her
- **GIVEN** exactly one offline player on a generated reef that offers the turtle and holds her ghost net
- **WHEN** the player walks to the net, frees Vieja by holding interact for 8 s, gives her three raw fish and uses her
- **THEN** Vieja was beside the net's rock, the net was drawn there, and the player leaves the island on her back

#### Scenario: Every peer puts her at the same net
- **GIVEN** a host on a reef island with the turtle's ghost net, and a client that builds the island from the host's text
- **WHEN** both islands are furnished
- **THEN** Vieja is at the same water cell beside the net on both, and both draw the net on the same cell

#### Scenario: No net, by the raft as before
- **GIVEN** an island that offers the turtle with no start for her
- **WHEN** it is furnished
- **THEN** Vieja waits on the water cell nearest the raft site that keeps clear of the raft ("Sightings")

### Requirement: The stranded launch lies at its haul-out
The reef's `wreck_repair` row SHALL name the haul-out (`varadero`) as its starter POI: where it fits, on beach sand beside the shallows, the launch SHALL lie on the water cell nearest it, the same on every peer, and Papo, who follows the launch, SHALL stand beside it. Where it fits nowhere the launch SHALL lie nearest the raft site, clear of the raft ("Sightings"). Bailing, mending and sailing are unchanged. Solo alternative: none needed; one player does all of it alone.

#### Scenario: A lone player finds the launch and Papo at the haul-out and sails it
- **GIVEN** exactly one offline player on a generated reef that offers the wreck and holds its haul-out
- **WHEN** the player walks to the haul-out, bails the launch, gives it four nails, two resin and the fuel drum, and sails it
- **THEN** the launch was on the water beside the haul-out, the haul-out was drawn on the sand, Papo stood beside it, and the player leaves the island in the launch

#### Scenario: The haul-out and the ghost net on one island
- **GIVEN** a reef that offers both the wreck and the turtle
- **WHEN** it is generated
- **THEN** each starter POI is placed or skipped on its own, two that are placed lie at least 12 tiles apart, and each carrier waits beside its own

#### Scenario: No room, by the raft as before
- **GIVEN** a reef that offers the wreck where no beach cell fits the haul-out
- **WHEN** it is furnished
- **THEN** the wreck is still offered and its launch lies on the water nearest the raft site that keeps clear of the raft ("Sightings")

### Requirement: Routes the last island does not offer
A route MAY say it is not offered on the journey's last island (`RouteData.offered_on_last_island = false`); the binoculars swim says so, because a swimmer cannot reach Florida. On the last island such a route SHALL be left out of the island's offered routes, so nobody can start it and none of its finds are laid; its layout SHALL still name it, so no island's layout or hash changes. Solo alternative: none needed.

#### Scenario: No swim to Florida
- **GIVEN** exactly one offline player holding binoculars on the journey's last island, whose layout names the binoculars swim
- **WHEN** they use the binoculars
- **THEN** nothing starts, no binoculars were laid on that island, and the notice row reads "Aquí eso no sirve de na'."

### Requirement: The binoculars swim is found with the binoculars
The binoculars swim SHALL be discovered when a player on the island holds binoculars on a clear day, and SHALL then show its hint (rutas-claras). The binoculars' use SHALL read "Irse a nado" ("Swim away") and SHALL be a hold of 1.5 s.

#### Scenario: Found on a clear day
- **GIVEN** exactly one offline player on the sandbar who picked up its binoculars
- **WHEN** the day is clear
- **THEN** the swim is found and the notice row shows "Con los prismáticos y el día claro se ve la próxima cayería. Nada quien tenga la energía al tope."

### Requirement: A refused route says why
When the host refuses to start a route for a player, it SHALL tell that player the first reason, in this order: an item that starts a route the island does not offer; a route started by an item that is not found yet (its first failing discover condition); the first failing requirement; a launch the patrol sees; for a swimmers' route, the sender's first failing rider rule; a carrier that did not stop, or was already asked in this in-game hour. The reason SHALL travel as a key, an id and a number, and the player's HUD SHALL show it on the notice row in its own language with the refusal sound. A refused raft under its lashings line SHALL send nothing: its launch prompt says so. Solo alternative: none needed; the lone player is the host and hears its own refusals.

#### Scenario: Too tired for the pod
- **GIVEN** exactly one offline player with 70 energy beside the dolphins at dawn
- **WHEN** they hold interact on the pod
- **THEN** nobody leaves and the notice row reads "Te falta energía: hace falta 75."

#### Scenario: The boat sails past
- **GIVEN** exactly one offline player by a lit fire at the fishing boat's hour, in a run whose boat does not stop this hour
- **WHEN** they signal it, and then again
- **THEN** the row reads "El barco siguió de largo.", then "Ya siguió de largo. Prueba en otra hora."

#### Scenario: No fire, no boat
- **GIVEN** exactly one offline player at the boat's hour with no fire beside them
- **WHEN** they signal it
- **THEN** the row reads "Sin candela al lado no te ven."

### Requirement: A found route's hint
When the host finds a route on an island, every peer still on the island SHALL show on its notice row the hint of the island chain's row for that route (a handmade island: the first chain row, by chain id, that names the route with a hint), in pages of at most two rows of the notice, each for the time that inventory-hud "Pages wait their turn" gives it, as few as hold it and about as long as each other, so none is left with a last word alone. It SHALL wait for what the row is already saying (inventory-hud "Pages wait their turn"). It SHALL be told once per run ("A way out is taught once"). A route with no hint SHALL show nothing. A hint that speaks of the hurricane as over (`hint_after_storm`) SHALL wait until it has passed on an island that has one, and then be told.

#### Scenario: The pod at dawn
- **GIVEN** exactly one offline player on an island offering the dolphins
- **WHEN** they find the pod at dawn
- **THEN** the notice row shows "Al amanecer, si 'tá claro, los delfines pasan por la orilla de la balsa. Con fuerza pa' nadar te vas con ellos, que con esa gente no se mete ni el tiburón."

#### Scenario: Solo, the wind after the hurricane
- **GIVEN** exactly one offline player who finds the sail's route on the storm key before the hurricane
- **WHEN** the hurricane has been warned, and then has passed
- **THEN** nothing is said of that route's wind until it has passed, and then its hint shows

#### Scenario: A line one word too long
- **GIVEN** exactly one offline player and a line one word longer than a page
- **WHEN** it shows
- **THEN** its two pages are about as long as each other, broken at the end of a sentence when one lies near

#### Scenario: Two ways off found at once
- **GIVEN** exactly one offline player who finds a second route while the first one's hint is on show
- **WHEN** the row goes on
- **THEN** they read the rest of the first hint, and then the second

### Requirement: Rolled routes on a drawn island
A drawn island MAY list rolled route rows (`IslandLayoutData.route_rows`, each a `ChainRouteEntryData`). Each row's carrier `chance` SHALL be rolled once for the run's own island, with dice seeded by the island's hash (el-nido's carrier roll), so every peer offers the same routes with nothing sent. Rolled routes are offered after the island's `route_ids`. The island as drawn (run seed 0) SHALL offer its `route_ids` alone. A row that is always offered, or whose chance is not between 0 and 1, is a content error.

#### Scenario: The sandbar as drawn
- **GIVEN** the sandbar as drawn, or a run with seed 0
- **WHEN** its routes are listed
- **THEN** they are the raft and binoculars-and-swim alone

#### Scenario: Every peer sees the same boat
- **GIVEN** a host and a client on the same run's sandbar, which rolled the boat
- **WHEN** the island is built on each
- **THEN** the boat stands at the same path and cell on both, carried by Ramón, and nothing was sent for it

### Requirement: Ramón's boat off the sandbar
The sandbar SHALL list one rolled row: `fishing_boat`, chance 0.3, carrier Ramón (`ramon`) (docs/ISLANDS.md: "signal the fishing boat (Ramón, 30%)"). When it rolls, the boat works as in "Signal a fishing boat", and the raft stays guaranteed. Solo alternative: none needed; one player lights the fire and hails alone. Its hint SHALL speak of every hour the boat shows, noon and its mirror too, though the first island holds none.

#### Scenario: About three runs in ten
- **GIVEN** 400 different island hashes for the sandbar
- **WHEN** each island's routes are listed
- **THEN** between 80 and 160 of them offer the fishing boat after the raft and binoculars-and-swim, and each lists the same routes when asked again

#### Scenario: Solo rides Ramón's boat to the coast cay
- **GIVEN** exactly one offline player in a run whose sandbar rolled the boat, beside its lamp in its hour with a lit fire one tile away, in an hour the boat stops
- **WHEN** the player hails it and the crossing runs
- **THEN** the route starts for that player alone, they land on the coast cay, and no boat is beached there

#### Scenario: Solo, Ramón at noon
- **GIVEN** exactly one offline player on a sandbar that rolled Ramón's boat, at 12:10, near the boat
- **WHEN** the boat shows
- **THEN** the route is found and its hint says that he passes at noon too and wants a mirror

### Requirement: The hailer hears the carrier go past
When a carrier that may not stop (see "Carriers that may not stop") goes past, the refusal the hailer hears (see "A refused route says why") SHALL name the island's carrier when the island's row names one: "Ramón siguió de largo. ¿No te vio, o no quiso?" A carrier with no name keeps the plain line ("El barco siguió de largo."). The host sends it only to the hailer's peer.

#### Scenario: Told it went past
- **GIVEN** exactly one offline player on a sandbar that rolled Ramón's boat, with a fire beside them in an hour the boat does not stop
- **WHEN** they hail it
- **THEN** nobody leaves and their notice row reads "Ramón siguió de largo. ¿No te vio, o no quiso?"

#### Scenario: Only the hailer hears it
- **GIVEN** a host and a client, and a boat that does not stop
- **WHEN** the client hails it
- **THEN** the client hears the refusal naming Ramón, and the host's own HUD hears nothing

### Requirement: Ramón remembers the trip
When a carrier that the island's row names (Ramón for the sandbar's boat) takes riders, the host SHALL set the run flag `rode_with_<npc id>` (`rode_with_ramon`). A carrier that goes past SHALL set nothing. On the first reef, Ramón's first talk to a player SHALL open with the trip when the flag is set, then ask about the blue raft as his plain greeting does, then offer his favour; without the flag he greets them as he otherwise would (npcs-dialogue "Ramón remembers where you met"). Solo alternative: none needed; the lone rider is remembered.

#### Scenario: Solo, remembered on the first reef
- **GIVEN** exactly one offline player who rode Ramón's boat off the sandbar
- **WHEN** they reach the first reef and talk to Ramón for the first time
- **THEN** he says "¡Mira quién llegó! La Esperanza flotó, pa' que conste…", then that half the traps are his, then asks about the blue raft and expects no answer, then offers his favour

#### Scenario: A boat that went past
- **GIVEN** exactly one offline player whose hail the boat went past
- **WHEN** the hail is answered
- **THEN** the run flag `rode_with_ramon` is not set

#### Scenario: A client is remembered by the host
- **GIVEN** a host and a client, and Ramón's boat that stops for the client
- **WHEN** the client boards
- **THEN** the host's run sets `rode_with_ramon`, and on the first reef the client who talks to Ramón hears the greeting that remembers the trip, chosen on the host and sent as line ids

### Requirement: The board on the reef
The board (`routes/tabla.tres`) SHALL be an item-use route of `tabla_vela`: it needs the trade wind; each rider SHALL carry a `tabla_vela` of their own, which the start spends, and not be bleeding; a nearby player without one stays. Vessel BOARD, 60 per board, lost on arrival, riders landing 10–20 tiles apart; 30–40 s; sharks ×1.3; the trade wind's current ×1.5; a squall or a shark throws the rider off. It is found by holding a board. The reef chain SHALL roll it (weight 0.4, never guaranteed) with the rental shack `caseta_alquiler` as its starter: a workbench with shade, 1–2 boards, a tarp, hardwood and 2 rope. `tabla_vela` is crafted at a workbench from a board, a tarp, hardwood and 2 rope in 60 s. One player can finish it alone.

#### Scenario: Solo rigs and sails
- **GIVEN** a solo run on a reef that rolled the board
- **WHEN** the player picks up the shack's pieces, rigs the board at its bench for 60 s and uses it in the trade wind
- **THEN** the route starts for that player alone, the board is spent, and they land on the next island without it

#### Scenario: Calm or bleeding
- **GIVEN** a player holding a rigged board
- **WHEN** they use it in calm weather, or while bleeding in the trade wind
- **THEN** nothing starts and nothing is spent

#### Scenario: One board, two players
- **GIVEN** a host with a rigged board and a client beside them with none, in the trade wind
- **WHEN** the host uses the board twice within 6 s
- **THEN** only the host leaves, on both peers, and the client stays ashore

### Requirement: A rolled starter that does not fit
A picked route row that names a starter POI SHALL have it placed by the island generator's starter stage (after every other placement, on its own stream, so nothing else on the island moves) and recorded as the route's start; when the row marks its starter as required and the POI fits nowhere, the route SHALL not be offered on that island.

#### Scenario: The shack comes with the board
- **GIVEN** the reefs of the first 30 run seeds
- **WHEN** one of them offers the board
- **THEN** it has the rental shack as the board's start, its bench on the shack's anchor and its pieces, and the raft is still offered first

### Requirement: Ramón's cove on the coast cay
The coast cay SHALL list one rolled row: `esperanza_ii`, chance 0.4, carrier Ramón (docs/ISLANDS.md, "Ramón's cove"). When it rolls, *La Esperanza II* SHALL lie moored in the bay with Ramón beside her. The route SHALL ask three nails, taken from the player who boards ("El trato"), and SHALL take three riders: that player and the two nearest the boat, since the boat holds four and Ramón counts himself. The raft stays guaranteed. Solo alternative: none needed; one player pays and rides alone.

#### Scenario: Four runs in ten
- **GIVEN** 400 different island hashes for the coast cay
- **WHEN** each island's routes are listed
- **THEN** between 120 and 200 of them offer *La Esperanza II* after the raft, and the coast cay as drawn offers the raft alone

#### Scenario: Solo pays and rides
- **GIVEN** exactly one offline player on a coast cay that rolled the cove, carrying three nails, beside the boat at night out of any searchlight
- **WHEN** they board it and the crossing runs
- **THEN** the three nails are gone, the route starts for that player alone, Ramón leaves the cove with the boat, and they land on the first reef, where Ramón greets them by the trip

#### Scenario: No nails, no ride
- **GIVEN** exactly one offline player beside the boat with two nails
- **WHEN** they board it
- **THEN** nothing starts and they keep their two nails

#### Scenario: Four players, three seats
- **GIVEN** four players within the boarding radius, one of them carrying three nails
- **WHEN** that player boards, and again within 6 s
- **THEN** the riders are that player and the two others nearest the boat, and the fourth stays on the island

### Requirement: La Esperanza II sails at night
The cove's launch SHALL be seen as the raft's: a launch a patrol sees does not start and spends nothing, so in practice the boat sails at night out of the searchlight. Ramón SHALL say so in his greeting at the boat, and by day his ready line SHALL tell a player who holds the nails to wait for the dark.

#### Scenario: By day nothing sails
- **GIVEN** exactly one offline player beside the boat by day, carrying three nails
- **WHEN** they talk to Ramón
- **THEN** he tells them to wait for the dark, and a launch from there would be seen by the patrol

### Requirement: A named skipper's boat takes one boatload
A route carried by a named NPC (its row's carrier) SHALL carry one boatload per island: once it sails, its carrier SHALL be gone from the island on every peer, a joiner included, and SHALL start nothing more. This holds for Ramón's boat off the sandbar too.

#### Scenario: The one left behind cannot follow
- **GIVEN** a coast cay whose boat sailed with three riders
- **WHEN** the player who stayed tries to board it
- **THEN** the boat is not there and nothing starts

#### Scenario: A joiner after the sailing
- **GIVEN** a host whose cove boat already sailed
- **WHEN** a client joins on the coast cay
- **THEN** the client sees no boat and no Ramón in the cove

### Requirement: A carrier's prompt warns of a seen launch
A carrier ready to ride whose route is seen at launch SHALL add the raft's launch warning lines to its prompt while a patrol would see the launch from where the player stands: by day "De día te ve la lancha." and "Sal de noche o con turbonada.", at night "La luz te 'tá alumbrando.". The warning never refuses. Solo the same.

#### Scenario: By day at Ramón's boat
- **GIVEN** exactly one offline player beside La Esperanza II by day, carrying three nails
- **WHEN** the HUD is drawn
- **THEN** the prompt's lines include "De día te ve la lancha." and "Sal de noche o con turbonada."

#### Scenario: At night out of the light
- **GIVEN** the same player at night, no searchlight on them
- **WHEN** the HUD is drawn
- **THEN** no warning line shows

### Requirement: The scorching calm's glare blinds the binoculars
In the scorching calm, from 10:00 to 16:00, a player SHALL NOT see out through binoculars unless they wear sunglasses (a worn item with glare protection). The binoculars swim SHALL be neither found nor started through the glare, and a refused start SHALL say why in the player's language, naming the sunglasses. Any other weather, and the calm outside that window, SHALL see as before. Solo alternative: none needed; one player waits for 16:00, a breeze, or wears the sunglasses.

#### Scenario: Solo, the glare and the sunglasses
- **GIVEN** exactly one offline player on the sandbar at 14:00 in the scorching calm, at full energy, holding binoculars
- **WHEN** they look out
- **THEN** no swim starts, it is not found, and they read "Con esta resolana no se ve na'. Hacen falta espejuelos."
- **WHEN** they put on sunglasses and look out again
- **THEN** the swim is found and they swim off

#### Scenario: Sunglasses in the bag do nothing
- **GIVEN** a player carrying sunglasses without wearing them in the calm's midday
- **THEN** the binoculars do not see

#### Scenario: Fefa sells a pair
- **WHEN** a player trades at Fefa's stall
- **THEN** one pair of sunglasses is on offer

### Requirement: The Músico draws the dolphins closer
While a living Músico is in the party, the dolphins route SHALL take riders from 4 tiles further from the pod than its own boarding radius.

#### Scenario: A lone Músico at dawn
- **GIVEN** one offline Músico 8 tiles from the dolphin pod
- **WHEN** they start the dolphins route
- **THEN** they ride, where any other background would be too far

### Requirement: The pod keeps el tigre off
A crossing on a route no shark follows (the dolphins) SHALL carry no pass of el tigre, even when she heard the launch.

#### Scenario: Riding the pod out of her hunting ground
- **GIVEN** one offline player who leaves island 5 with the dolphins while el tigre hunts within earshot
- **WHEN** the crossing starts
- **THEN** it carries no tiger pass

### Requirement: The almendrón beaches on arrival
A route whose data says it beaches on arrival (`RouteData.beached_on_arrival`, the almendrón only) SHALL, when its crossing ends whole (not sunk, not carried past the island) on a landing that is not a capture's, be offered on the island the party lands on: its carrier floats on the shore water nearest the raft site (the solo spawn on an island with none), clear of the raft ("Sightings"), discovered, freed and with every care step in but the last (for the car, every fitting but the fuel jug), and one unit of the last step's item (one fuel jug) is laid on the island. Every peer and a joiner see the same carrier and care. An island that already offers the route keeps its own carrier and gets no second one, and the journey's last island offers none: there every player on the island SHALL read once, on the notice row a few seconds after landing, that the car came this far and no further. With exactly 1 player the same holds.

#### Scenario: Solo lands with the car
- **GIVEN** a 1-player run, offline, whose car crossing from the sandbar ends whole
- **WHEN** the player lands on the coast cay
- **THEN** the car floats off the landing, freed and fitted but for the fuel, a fuel jug lies on the cay, and one jug makes it ready to take the player on

#### Scenario: A sunk car stays on the bottom
- **GIVEN** a 1-player run whose car sank on the crossing
- **WHEN** the player lands
- **THEN** no car is offered on the island

#### Scenario: Solo, the last island
- **GIVEN** a 1-player run, offline, whose car crossing to the journey's last island ends whole
- **WHEN** the player lands
- **THEN** no car floats there nor is offered, the island's own routes are, and the notice row says the car went down at the shore

#### Scenario: Solo, the last island by raft
- **GIVEN** a 1-player run, offline, that lands on the journey's last island on its raft
- **WHEN** the player lands
- **THEN** nothing is said of a car

### Requirement: The family's boat
Route `bote_familia` SHALL be the fishing boat of Rosita's family on the storm key: a carrier on the shore water nearest the family's house, showing at any hour and found by a player within 12 tiles of it. Every standard storm key SHALL offer it beside the raft and the tarp sail, its row guaranteed and starting at the house the island already stands, so nothing more is placed and no draw moves; Papo's launch still comes at half. A chain variant whose family is not there (the half-built hotel) SHALL NOT offer it. With exactly 1 player nothing differs.

#### Scenario: Every family's storm key offers the boat by the house
- **GIVEN** island 5 of `storm_family`, its standard drawn, generated for a 1-player run for each of run seeds 1 to 100
- **WHEN** its routes are rolled
- **THEN** each offers the raft, the tarp sail and the family's boat, some also Papo's launch, the boat's start is the house's cell, and the island's rows, POIs and pick-ups are the ones generated with no boat row

#### Scenario: Solo finds the boat
- **GIVEN** exactly one offline player who has just landed on the storm key
- **WHEN** they walk within 12 tiles of the boat
- **THEN** the boat's route is discovered, and the boat floats on the water by the shore nearest the family's house

### Requirement: Tying the family's boat down
A carrier whose route is tied against the hurricane (`RouteData.storm_tie`: the family's boat) SHALL take its care only while the island's hurricane is warned and more than 2 s from coming in, the same window as the raft's tie. A player beside it holds "Amarrar el bote" for 8 s, with nothing in hand needed and nothing spent, and it is tied: ready to ride, and the run flag `bote_familia_amarrado` (the route's id and `_amarrado`) is set, whose line every peer reads ("El bote de la familia 'tá amarrao. Cuando pase el ciclón, el dueño te saca de aquí."). Outside that window no tie is offered, and a hold that ends outside it on the host ties nothing. When the hurricane comes in, a carrier not tied SHALL be lost: gone for every peer, carrying nobody, and the run flag `bote_familia_perdido` is set, whose line every peer reads ("Llegó el ciclón, y lo primero que cogió fue el bote de la familia."); a tied one holds. The tie and the loss are the host's, and every client and a late joiner see them. With exactly 1 player, offline, the lone player ties it alone.

#### Scenario: Solo ties the boat down
- **GIVEN** exactly one offline player beside the family's boat, 30 s after landing on the storm key, with an empty bag
- **WHEN** they hold "Amarrar el bote" for 8 s
- **THEN** the boat is tied, their bag is as it was, `bote_familia_amarrado` is set and its line shows; when the hurricane comes in the boat is still there, and after it passes it takes riders

#### Scenario: An untied boat is lost
- **GIVEN** exactly one offline player on the storm key who never tied the boat
- **WHEN** the hurricane comes in
- **THEN** the boat is gone, `bote_familia_perdido` is set and its line shows, and after the storm its route carries nobody

#### Scenario: No tie once the storm is on it
- **GIVEN** the boat untied on a storm key whose hurricane comes in within 2 s
- **WHEN** a player holds at it
- **THEN** no tie is offered and nothing changes; after the hurricane has passed no tie is offered either

#### Scenario: A client ties the boat
- **GIVEN** a host and a client on the storm key, the hurricane warned
- **WHEN** the client's player holds "Amarrar el bote" for 8 s at the boat
- **THEN** the boat is tied on the host and the client, both read the flag's line, and a client that joins later sees it tied

### Requirement: The family's boat's crossing
Once the hurricane has passed, the tied family's boat SHALL carry everyone within 6 tiles of it to the next island: a boat of 160 integrity, 60 to 75 s at sea before the ramp's scaling, with threats, sharks and squall damage at half and nobody thrown off. Rosita's husband takes it back home, so it is not beached on the next island, and it brings the party's finished raft in tow ("A boat tows the raft"); a party with none finds the parts of a raft left by others on the final bar, as any party that lands with no raft does. While the hurricane is warned or blowing its launch is refused as every route's is, and its prompt says why. With exactly 1 player, offline, the lone player rides it alone.

#### Scenario: Solo leaves on the family's boat
- **GIVEN** a 1-player run, offline, on the storm key with the boat tied, the hurricane passed, no raft built and the next island the final bar
- **WHEN** the player starts the boat's route beside it
- **THEN** they cross on a boat of integrity 160 and land on the final bar, where no raft of theirs is beached and the raft site holds the leftover parts

#### Scenario: The boat waits out the storm
- **GIVEN** exactly one offline player beside the tied boat while the hurricane is warned
- **WHEN** they start its route
- **THEN** it is refused with the line that nothing leaves until the hurricane passes, the prompt shows that line, and nothing is spent

### Requirement: The cliff fire calls the fishing boat
A lit fire on a cliff-top cell SHALL be a beacon: the rocky key's cliff fire, in both its looks. While a beacon burns, a player hailing the fishing boat at its hour SHALL meet its fire rule wherever they stand, and the boat SHALL stop whatever its hourly answer (docs/GAME_DESIGN.md §7 "Boat may not stop"; docs/ISLANDS.md §5 "visible for miles"). Without one, "Signal a fishing boat" and "Carriers that may not stop" hold. Solo: one player lights it and hails alone.

#### Scenario: Solo, the beacon calls the boat
- **GIVEN** exactly one offline player on a rocky key at 20:15, beside the fishing boat with no fire within 3 tiles, a lit fire on a cliff-top cell across the island, and an hour whose answer would be a refusal
- **WHEN** they hail the boat
- **THEN** the route starts for them alone and they cross

#### Scenario: A fire on the rock is no beacon
- **GIVEN** the same player with the only lit fire on plain rock across the island
- **WHEN** they hail the boat
- **THEN** nothing starts and the notice row reads "Sin candela al lado no te ven."

#### Scenario: The beacon put out
- **GIVEN** the same player with the beacon put out and a fire beside them, in an hour whose answer is a refusal
- **WHEN** they hail the boat
- **THEN** the boat sails past and the row reads "El barco siguió de largo."

#### Scenario: Every hailer at once
- **GIVEN** two players beside the boat at 20:15 and a beacon burning, neither with a fire beside them
- **WHEN** one of them hails it
- **THEN** the route starts and takes both

### Requirement: Steal the guard's dinghy
Route `chalupa` SHALL be the patrol squad's own dinghy, offered only by the patrol dinghy's set piece (island-generation "The patrol dinghy"): the host grants it mid-stay as a route granted by anything but an NPC's favour (escape-routes "A route granted by an effect"), already found and carried by nobody by name, its carrier on the free shore water cell nearest the dinghy's landing cell. Its carrier SHALL draw nothing of its own: the squad's beached dinghy is its look. It SHALL be usable only while no shore soldier stands within 4 tiles (data, `RouteData.guard_radius_tiles`) of its carrier; every peer reads that from the soldiers' synced places, so a soldier coming back stops a hold under way, as the captive's "Soltar" handle is stopped, and the host refuses a start request for it while one stands by. When the squad heads back, rows out or is gone with its boat before anyone took it, the host SHALL take the carrier away on every peer (`RouteData.carrier_leaves`: its going is the host's and reaches every peer and every joiner, as a tended carrier's does).

A player within reach holds 1 s, *Robar la chalupa de la guardia*, and the host starts it as any route: no requirement, not seen at launch (the boat is watching its squad), FIXED capacity 4 within 5 tiles of the carrier. It is a rowed boat of integrity 120, 75 to 90 s, sharks ×0.75, nobody thrown off, itself not beached on arrival: a finished raft comes in tow ("A boat tows the raft"), one only begun stays on the island. Starting it SHALL set the run flag `set_piece:patrol_dinghy:robada` and give the player who stole it the patrol's logbook page (`bitacora_guardia`) when it fits their bag, and otherwise it stays on the ground where they stood. A rider who was a captive (sitting in the dinghy or led within reach of it) and stands SHALL be freed as the dinghy leaves; a captive who is down is no rider and stays with the guard. The carrier is gone on every peer once its riders leave, and the boat it belonged to is left without it (guardacostas-stealth "A boat whose dinghy was stolen"). Solo: the one offline player steals it and rows away alone.

#### Scenario: Solo, the theft
- **GIVEN** one offline player beside the offered dinghy, no soldier within 4 tiles, an unfinished raft on the island and room in their bag
- **WHEN** they hold 1 s on it
- **THEN** they leave the island in the dinghy with no boat seeing the launch, the flag `set_piece:patrol_dinghy:robada` is set, the logbook page is in their bag, and the unfinished raft stays behind

#### Scenario: A soldier beside it
- **GIVEN** the offered dinghy and a soldier walking back to within 3 tiles of it while a player holds on it
- **WHEN** the soldier comes within 4 tiles
- **THEN** the hold stops, the dinghy cannot be used, and it can be again once every soldier is more than 4 tiles off

#### Scenario: Four aboard
- **GIVEN** four players within 5 tiles of the carrier
- **WHEN** one of them steals it
- **THEN** all four leave, and no companion who takes a seat fits (Yunior, who takes none, still does)

#### Scenario: A full bag
- **GIVEN** a player whose bag has no room for the page
- **WHEN** they steal the dinghy
- **THEN** they leave in it and get no page

#### Scenario: A teammate in the dinghy
- **GIVEN** a host's player captured and sitting in the beached dinghy, and a client's player who steals it
- **WHEN** the dinghy leaves
- **THEN** both are riders and the host's player is no longer a captive

#### Scenario: Its look
- **GIVEN** the offered dinghy
- **WHEN** it is drawn on any peer
- **THEN** its carrier shows no picture of its own, and the squad's beached dinghy is drawn on its landing cell

### Requirement: Someone who shows the ways out
An effect of kind `REVEAL_ROUTES` applied to a player SHALL, on the host, discover up to `count` routes their island offers that nobody has found, the last offered first, and tell every peer as for any found route. On an island with nothing hidden it does nothing. Solo: the same.

#### Scenario: Solo, the tarp
- **GIVEN** one offline player who hands Yamilé a tarp on a mangrove key with hidden routes
- **WHEN** she takes it
- **THEN** every route the key offers is discovered

### Requirement: The piece of map
A living player on the island who carries the keepsake *Pedazo de mapa* SHALL, once a run, have the host discover one route the island offers that nobody has found: the last of them in the order offered, 15 s of island time after the landing. It is told to every peer as any found route is, with its hint. On an island with nothing hidden it shows nothing and is kept for a later one; it never shows a route on the secret cay. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, a hidden carrier
- **GIVEN** one offline player with the piece of map, 15 s ashore on an island with one route nobody has found
- **WHEN** the next second passes
- **THEN** that route is discovered and its hint shows; no other route is shown for the rest of the run

#### Scenario: Nothing hidden
- **GIVEN** the same player on an island whose routes are all known
- **WHEN** 60 s pass
- **THEN** nothing is shown and the map still works on the next island

### Requirement: Pliers make repairs quicker
A player with a tool in hand whose verb works repairs (the pliers' REPAIR: half the hold, no wear) SHALL hold half as long on a repair hold: a repair route's freeing hold and its care steps that have a hold of their own (the ones a mending companion shortens), a broken well's fix, a cut generator's fix, and a mend of the raft (the plain one, the Amarre marinero and the Calafateo). It multiplies with a mending companion's shortening. A stage whose own tool verb already sets its hold (the almendrón's shaft) keeps that hold with no second half. The tool never wears for it, and the hold's ring on every peer shows the host's hold. Solo: the one offline player bails, fixes and mends alone at that pace.

#### Scenario: Solo bails the wreck in half the hold
- **GIVEN** one offline player at a reef's wreck, which bails in 10 s
- **WHEN** they take pliers in hand and hold interact 5.2 s
- **THEN** the wreck is bailed and asks for nails, and the pliers lost no use

#### Scenario: A broken well
- **GIVEN** a broken well whose fix holds 6 s and a player carrying its rope
- **WHEN** the player takes pliers in hand
- **THEN** the fix holds 3 s, and fixing it wears the pliers nothing

#### Scenario: Solo, a mend of the raft
- **GIVEN** one offline Pescador at a worn raft with a mend's driftwood and rope
- **WHEN** they work it with pliers in hand
- **THEN** the 10 s mend takes 5 s and the pliers lose no use; a fitting takes what it took before

### Requirement: The skiff's keeper is told
The mangrove's hint for the skiff ("A found route's hint") SHALL name the old crocodile that guards it on its first page and say that it leaves at dusk to hunt, before it lists the skiff's work. It is read on seeing the skiff, out of the crocodile's reach. The same on both faces of the cay and with exactly 1 player, offline.

#### Scenario: Solo sees the skiff
- **GIVEN** one offline player on the mangrove cay by day
- **WHEN** they first come within 12 tiles of the skiff
- **THEN** the notice row's first page reads "En un caño del manglar hay un esquife virao de lao, y un cocodrilo viejo que lo cuida: cuando cae la tarde se va a cazar un rato.", and they have not been touched
- **AND** with large letters the first page ends on "que lo cuida:" and the next begins "cuando cae la tarde se va a cazar un rato."

### Requirement: The horn stops the boat
A route may name an item its carrier hears (`RouteData.hail_item_id`; the fishing boat: the conch horn). A player who meets the route's rules and hails with that item in hand SHALL be answered by a carrier that stops for sure, and the item's own noise SHALL be made once at the hailer, for patrols and creatures too. In the bag it calls nobody, and it replaces neither the fire nor the mirror. One player does it alone.

#### Scenario: Solo, the horn in hand
- **GIVEN** exactly one offline player beside the boat at 20:15 with a lit fire beside them, the conch horn in hand, in an hour whose answer would be a refusal
- **WHEN** they hail it
- **THEN** one noise with the source `conch_horn` is made and the route starts

#### Scenario: Solo, the horn in the bag
- **GIVEN** the same player with something else in hand
- **WHEN** they hail it
- **THEN** the hour's own answer holds

### Requirement: A boat tows the raft
A route whose vessel is a boat (`RouteData.tows_raft`) SHALL bring the party's finished raft along: when the party lands by a crossing, a boat that tows ended it whole (not broken, not rammed, not carried past the island) and a finished raft still stands on the island left, that raft lands as "Beaching by vessel" says. Swimmers, the board, La Vieja, the dolphins and the almendrón tow nothing. While a finished raft stands on the island, a carrier ready to ride SHALL say in its prompt "Tu balsa va a remolque." ("Your raft comes in tow.") when it tows and "Tu balsa se queda aquí." ("Your raft stays behind.") when it does not, unless a living player ashore would not board. With exactly 1 player the same holds.

#### Scenario: Solo, the mended launch
- **GIVEN** exactly one player, offline, with a finished raft at 90 with a cajón holding 3 nails, beside the mended launch
- **WHEN** they read its prompt, sail and land
- **THEN** the prompt said "Tu balsa va a remolque." and the raft lies on the next island at 60 with its cajón and the 3 nails

#### Scenario: Solo, the boat breaks
- **GIVEN** exactly one player, offline, towing a finished raft
- **WHEN** the boat breaks and they swim ashore
- **THEN** no raft is beached

#### Scenario: Solo, on La Vieja
- **GIVEN** exactly one player, offline, with a finished raft on the island, beside La Vieja, fed
- **WHEN** they read her prompt
- **THEN** it says "Tu balsa se queda aquí."

#### Scenario: Somebody stays
- **GIVEN** three players, a finished raft, and Ramón's boat with two of them beside it
- **WHEN** one of the two reads its prompt
- **THEN** it says neither line, and if the third later sails the raft it lands as any raft does

### Requirement: A repair goes at the mender's pace
Every hold that is a repair (a stranded boat's freeing hold and its care steps with a hold of their own, a broken well's fix, a cut generator's) SHALL be divided by how many times as fast the player who holds it mends the raft: the factor of their oficio and its manía, their level of Construcción and a song they hear. With the pliers' half and a mending companion's factor everything multiplies, as at the raft. Every part SHALL be read from what the owning peer holds too, so the ring it draws is the host's hold. Loading fuel, freeing an animal and holds that are no repair keep their time. The same with exactly 1 player, offline.

#### Scenario: Solo, a Mecánico at every repair
- **GIVEN** one offline Mecánico with no level of Construcción and empty hands, and one offline player with no oficio that mends
- **WHEN** each holds the wreck's bail (10 s), a broken well's fix (6 s) and a cut generator's
- **THEN** the Mecánico holds half as long at each, as at the raft

#### Scenario: Solo, with Papo and the pliers
- **GIVEN** one offline Mecánico with pliers in hand and Papo beside the well
- **WHEN** they fix the well
- **THEN** the 6 s fix takes 0.75 s

#### Scenario: A client's ring is the host's hold
- **GIVEN** a host and a client who is a Mecánico at a broken well with a rope
- **WHEN** the client holds interact
- **THEN** the ring on the client's screen fills in the time the host counts

### Requirement: A route's words are true of the route
What the game says of a way off an island (its hint, its description, the note of the place its vessel lies in, what a companion says of the crossing) SHALL hold for that route as its island lays it and its crossing runs: no weather named that the island's own sky does not bring, no more vessels, oars or pieces than the island is sure to lay, and no help promised that nobody gives. A hint MAY say what is likely as likely. Both languages SHALL say the same.

#### Scenario: Solo at the rowboat
- **GIVEN** exactly one offline player who found the rowboat
- **WHEN** they read its hint and its description
- **THEN** both say it takes two oars and that a paddle does for one

#### Scenario: Solo at a sail's hint
- **GIVEN** one offline player on Caridad's island or the wreck's, whose sky brings no trade wind of its own but after a squall
- **WHEN** they read the tarp sail's hint
- **THEN** it says the squall leaves the breeze, and to furl if another is called

#### Scenario: One board, four riders
- **GIVEN** a party of four on an island that lays one board and may lay a second
- **WHEN** they read the board's hint
- **THEN** it promises no board for each of them

#### Scenario: Ramón aboard
- **GIVEN** one offline player with Ramón along on the last island
- **WHEN** he speaks of the crossing
- **THEN** he says that the current takes you from the side and pulls less with you aboard, which is what the drift does; he neither orders a paddling that would change nothing nor offers to tell the way

### Requirement: Raft work comes before the launch
At a built raft the button SHALL go to its work and not to its launch, from any side along the whole drawn raft, while the raft is under 30 integrity, or while a job is laid that this player can take further: every input is in and they have the strength for it, or they have something it lacks, in the bag or a heavy find by the raft. Otherwise the launch keeps the button at the raft's own cell. Each player's button follows their own bag. Solo the same.

#### Scenario: Solo, a raft that will not sail
- **GIVEN** one offline player with nothing in the bag, and a beached raft at 10 of 100
- **WHEN** they stand at any side of it, its own cell included, and press interact
- **THEN** the prompt read "[E] Arreglar la balsa" with "La balsa no aguanta otro viaje: primero el remiendo.", and the raft's list opens

#### Scenario: Solo, the rope they went to fetch
- **GIVEN** one offline player whose raft at 45 of 100 has a mend with its wood in and no rope
- **WHEN** they come back with a rope to the raft's own cell and press interact twice
- **THEN** the prompt read "[E] Trabajar en Remiendo", the rope goes in, the mend is worked and the raft does not leave

#### Scenario: Solo, nothing for it
- **GIVEN** the same raft and mend, and the player with no rope
- **WHEN** they stand at the raft's own cell
- **THEN** the prompt reads "[E] Zarpar en la balsa"; launching gives the wood back

#### Scenario: Two players, two buttons
- **GIVEN** a host with no rope and a client with one at a raft whose mend lacks its rope
- **WHEN** both stand at the raft's own cell
- **THEN** the host's prompt is the launch and the client's is the mend

### Requirement: A raft too loose to sail keeps her mend free
While a raft is under 30 integrity, any job but the plain mend (the one every player knows) SHALL be laid only by a player who has all its materials, in the bag or as heavy finds by the raft: no launch can take a job off her there, so one laid for nothing would keep the mend out for good. The raft's list refuses that row as the workbench does, with "Te faltan materiales.", and the host decides it. Solo the same.

#### Scenario: Solo, a fitting for nothing
- **GIVEN** one offline player with an empty bag at a beached raft at 10 of 100
- **WHEN** they choose "Toldo" and then "Remiendo" in the raft's list
- **THEN** the first shakes with "Te faltan materiales." and lays nothing, and the second lays the mend

#### Scenario: Solo, a fitting they can fill
- **GIVEN** the same player with the toldo's 2 driftwood and 1 tarp
- **WHEN** they choose "Toldo", work it, and then choose "Remiendo"
- **THEN** the raft has its toldo, and the mend is laid and can be worked

### Requirement: A choice in the raft's list brings its materials
When a player chooses a job in the raft's list, the host SHALL lay the job and put in at once what that player has for it, by the same rule as a press on it and as their deposit. With everything in, their next press works. A client sends only the choice. This is for the raft's jobs alone: a site laid from the workbench waits for its first press, because it lies where the player is not yet standing. With exactly 1 player, offline, the same.

#### Scenario: Solo, one choice and one press
- **GIVEN** one offline player with 1 driftwood and 1 rope at a beached raft at 10 of 100
- **WHEN** they choose "Remiendo" and press interact once
- **THEN** both are in after the choice, and the press starts the 10 s of work

#### Scenario: A client chooses
- **GIVEN** a host and a client with 1 driftwood at the raft
- **WHEN** the client chooses "Remiendo"
- **THEN** both peers show the mend with its wood in, and the client's bag is empty

### Requirement: Nothing is found on an island that is gone
From the moment the party's island is taken down for the next one, the host SHALL find no way out on it, whatever the weather or the hour do meanwhile, and tell nobody of one. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, away with the hurricane blowing
- **GIVEN** a solo player, offline, on the storm key with the hurricane blowing and a way out that waits for other weather
- **WHEN** the guard's capture takes them to another island
- **THEN** no way out of the storm key is found or told

### Requirement: A way off whose carrier has left
Once the carrier of a way off has left the island for good (the hurricane took it, or it sailed without the player), the way SHALL no longer be found by walking where it was, SHALL not be named or shown by anybody who knows the ways off, by a lookout or by a piece of map, and SHALL not appear in the libreta, whether it had been found before or not; nor SHALL the libreta say that there is another way to look for on its account. Every player reads the same. The same holds for exactly 1 player, offline.

#### Scenario: The storm takes the boat before it is found
- **GIVEN** exactly 1 player, offline, on the storm key, who has not seen the family's boat
- **WHEN** the hurricane takes it and the player walks to where it was moored
- **THEN** nothing says to tie it down, the way is not found, and the libreta does not speak of it

#### Scenario: The storm takes a boat already found
- **GIVEN** the family's boat found and written in the libreta
- **WHEN** the hurricane takes it
- **THEN** the libreta no longer lists it

### Requirement: What the sea sank stays sunk
A route MAY name the run flag that says its vessel is at the bottom (`RouteData.sunk_flag`; the almendrón's is `almendron_hundido`). The host SHALL set it when a crossing on that route ends broken and not caught by a cutter, and when the vessel goes no further than the journey's last island. From then on no island SHALL offer the route, no capture SHALL say that the guard sank it, and *Devuelto* SHALL leave it at the bottom; Rodríguez answers a plea he turns down as he does to a party with no car. A run that is closed and gone on with keeps the flag, also when it was closed with the vessel broken and its riders swimming still. Whoever joins or rejoins the island that vessel left SHALL know who left in it, though the island offers it no more. A crossing that ends caught leaves the flag to the capture. With exactly 1 player, offline, the same.

#### Scenario: Solo, a squall sinks the car
- **GIVEN** exactly one offline player whose almendrón breaks at sea
- **WHEN** they come ashore, and are captured two islands later with persuasion failing
- **THEN** they are sent back as without a car, and no island offers one again

#### Scenario: Solo, closed while swimming
- **GIVEN** exactly one offline player whose almendrón has just broken at sea
- **WHEN** the game closes there and the run is gone on with
- **THEN** no island offers a car

#### Scenario: Solo, the cutter rams it
- **GIVEN** exactly one offline player whose crossing in the car ends caught
- **WHEN** the capture plays and persuasion fails
- **THEN** the guard says that they sank it, as before

### Requirement: A launch that leaves a friend ashore
When a launch would leave on the island a friend who could still come (living, free, connected and not among its riders; one on the ground counts), the launch prompt SHALL name them before the companions who would stay ("Papo se queda", "Papo y chela se quedan"; three or more are counted together, "Se quedan 3 en tierra"). The first press SHALL be only a warning: the host starts nothing, spends nothing and hails no carrier, whoever pressed reads who stays ("¿Y Papo? Se queda en tierra. Si es de verdad, dale otra vez.", or how many), and each friend who would stay reads who is about to go, for 6 s ("Yuni se va ya. ¡Pega un grito, que te deja!"). A second press of the same player within 6 s SHALL start it, unless it would leave a friend the first did not name: then it warns again, as a first press does. With the libreta, the map or another page of the menu open, a friend hears only the refusal's sound; the note of who left waits until they close it. The patrol's own warning comes first. The last tide, which takes everybody on their feet and free, asks nothing. Solo: there is no friend to leave, and the first press goes.

#### Scenario: One of three is still ashore
- **GIVEN** Yuni and chela beside a built raft and Papo 20 tiles away, with no patrol to see them
- **WHEN** Yuni holds the launch
- **THEN** the raft stays, Yuni reads that Papo stays, Papo reads that Yuni is about to go, and chela reads nothing

#### Scenario: They mean it
- **WHEN** Yuni holds the launch again within 6 s
- **THEN** the raft leaves with Yuni and chela

#### Scenario: Solo goes at once
- **GIVEN** exactly one player, offline, beside a built raft that nobody watches
- **WHEN** they hold the launch
- **THEN** the raft leaves at the first press

#### Scenario: Somebody else walks off
- **GIVEN** Yuni, warned a moment ago that Papo would stay
- **WHEN** Papo comes to the raft, chela walks away, and Yuni holds the launch again within 6 s
- **THEN** the raft stays, Yuni reads that chela stays, chela reads that Yuni is about to go, and the next press goes

#### Scenario: Left behind while reading
- **GIVEN** Papo with the libreta open as the raft leaves without him
- **WHEN** he closes it a minute later
- **THEN** he reads who took the raft

### Requirement: A friend at their phone is ashore too
When a launch would leave ashore a living, free friend whose phone has said that they left the game for a moment, the prompt SHALL name them and the first press SHALL only warn, as with a friend who is playing. A friend whose line fell and said nothing SHALL ask for no second press. Solo: there is no friend to leave, and the first press goes.

#### Scenario: A message in the middle of a launch
- **GIVEN** Yuni and chela beside a built raft, and Papo 20 tiles away, whose phone has said that he is in another app
- **WHEN** Yuni holds the launch
- **THEN** the prompt names Papo, the raft stays and Yuni reads that he stays
- **AND** a second press within 6 s leaves without him

#### Scenario: A line that fell
- **GIVEN** the same, but Papo's line fell and his game said nothing
- **THEN** the prompt does not name him, and the first press goes

#### Scenario: Solo goes at once
- **GIVEN** exactly 1 player, offline, beside a built raft that nobody watches
- **WHEN** they hold the launch
- **THEN** the raft leaves at the first press

### Requirement: Going on without waiting
When at least one player waits alive on the next shore and every living player still on the island reads "En la luna" (ui-shell "Teammate state word"), any of those who wait MAY ask the host to go on. It SHALL NOT be offered while one of those ashore has no signal, is disconnected, or is on a route, nor while a call is already on. The host SHALL then call the ones ashore for 30 s, counted by each one's own copy of the game from when the call shows there. Any key, button, touch or real move of the mouse of theirs, in any window, SHALL stop the call for everybody; a mouse nudged by a table is nobody. Only when the copy of every called player has said that nobody answered SHALL the party go on: each called player lands with the rest, alive, with what they carry and their meters as they were, and every living companion still on the island comes too, but one who asked to stay there. From the journey's last island there is nowhere to land, so the run SHALL end there for everybody as when the last friend crosses, and whoever was carried over arrived too, by the way off of a friend who waited. Nobody else can say it for them, and a word that comes sooner than the time allows is not believed. With no word from them 8 s past the time, or when what allowed the call is no longer so, the call SHALL end with nothing changed. Solo: nobody waits, so nothing is offered, asked or sent.

#### Scenario: Nobody answers
- **GIVEN** Yuni and chela on the next shore, and Papo ashore reading "En la luna" with 2 rope and thirst 41
- **WHEN** chela asks to go on and nobody touches Papo's computer for 30 s
- **THEN** the three land on the next island, Papo alive with his 2 rope and his thirst

#### Scenario: He was only at the door
- **GIVEN** the same call
- **WHEN** Papo presses any key at second 29
- **THEN** the call ends on every screen, Papo is still on the island, and there is no more offer

#### Scenario: A friend with a bad line
- **GIVEN** the same call, and Papo's line cut for 8 s at second 20
- **WHEN** Papo presses a key at second 25
- **THEN** he is not taken along: the call ends when his line is back

#### Scenario: A line that does not come back
- **GIVEN** the same call and no word from Papo's copy
- **WHEN** 38 s have passed on the host
- **THEN** the call ends and Papo is where he was

#### Scenario: Alone
- **GIVEN** exactly one player, offline, who has touched nothing for an hour
- **WHEN** the island is looked at
- **THEN** nobody is called and nobody is moved

#### Scenario: From the last island
- **GIVEN** two players on the journey's last island, one of whom crossed, and Tomás, who has asked to stay there
- **WHEN** the other asks to go on and nobody answers
- **THEN** both screens show the run's summary under "Llegaste", with the same ending, and it says that Tomás stayed

### Requirement: A way out is taught once
A found route's hint whose pages have all been on show for as long as it takes to read them SHALL NOT show again in the run, a cay the guard sends the party back to and a run kept for another day included; the libreta keeps it. To a player who has read that same hint whole in two earlier runs, one line SHALL name the way off in place of its pages: «Otra salida que ya conoces: %s. Lo que lleva 'tá en la libreta.» / "Another way off you already know: %s. What it takes is in the libreta." A hint a climb found (a lighthouse, a mast) follows the same two rules. Nor SHALL it show in the run once somebody has told it ("A way out waits its turn"), which is no reading of it. The same hint is the same route in the same words: four cays that tell of the dolphins alike count as one, and a hint that is reworded is new. What was read is kept with the lines this install's player was told (`Perfil.heard_lines`), nowhere else. Each peer's own screen; the same with exactly 1 player, offline.

#### Scenario: Solo, back on the same cay
- **GIVEN** exactly one offline player who has read the whole hint of the fisherman's boat and is caught by the guard
- **WHEN** they are back on that cay and the boat passes again
- **THEN** the notice row does not teach it again, and the libreta still has it

#### Scenario: Solo, covered before it was read
- **GIVEN** exactly one offline player whose hint left the row before its last page was read
- **WHEN** the same way off is found again
- **THEN** its hint shows whole

#### Scenario: Solo, from the tower
- **GIVEN** exactly one offline player who has read one way off's hint on the lighthouse's cay
- **WHEN** they climb the tower, which shows that one and another
- **THEN** the row says what lies ahead and tells of the other alone

#### Scenario: Solo, the third run
- **GIVEN** exactly one offline player who read the dolphins' hint whole in two earlier runs
- **WHEN** they find the pod
- **THEN** the row shows the one line with the route's name and none of the pages

### Requirement: A way out waits its turn
A route's hint SHALL NOT show while somebody is talking to the player: a page on show leaves the row as the talk opens, and a hint not yet read whole starts again after it. When whoever is talking is the one that way off is about (the row's carrier, `starter_npc_id`, or who tells of it, `told_by_npc_id`), the hint SHALL be dropped for the run, and the libreta keeps it. It SHALL be dropped too when its boat has gone, and with the island: once the player is away from it, or on another, what was left is not said and what is on show leaves the row. On the storm key every hint of something to gather or to wait for (the sail, the stranded launch, the almendrón, the board) SHALL wait until the hurricane has passed. The same with exactly 1 player, offline.

#### Scenario: Solo, Ramón tells it himself
- **GIVEN** exactly one offline player whose row begins to tell of La Esperanza II as they walk up to Ramón
- **WHEN** Ramón's talk opens
- **THEN** the hint leaves the row and does not come back, and the libreta has it

#### Scenario: Solo, somebody else is talking
- **GIVEN** exactly one offline player with a hint of two pages on show
- **WHEN** Papo talks to them
- **THEN** no page shows while he talks, and the hint is told whole once he is done

#### Scenario: Solo, putting to sea
- **GIVEN** exactly one offline player whose row shows the hint of the sail
- **WHEN** their raft leaves
- **THEN** the hint leaves the row, and the crossing's own lines have it

#### Scenario: Solo, the launch before the hurricane
- **GIVEN** exactly one offline player who finds the stranded launch on the storm key with the hurricane on its way
- **WHEN** the hurricane has passed
- **THEN** only then does the row speak of its parts

### Requirement: A hint says what to do, and names nobody unknown
A route's hint SHALL say what the way off asks for, and speak of the hour it shows as well as of the others: the dolphins' says that whoever has the strength to swim goes with them, and the fishing boat's says at noon what it takes at noon. It SHALL name nobody the player may not have met: the family's boat's says that a boat is loose off the house and to ask about it, and the deal is Rosita's to tell. Solo the same.

#### Scenario: Solo, the pod in sight
- **GIVEN** exactly one offline player who finds the pod as it passes
- **WHEN** they read its hint
- **THEN** it says that they can go with them, and what for

#### Scenario: Solo, the fisherman at noon
- **GIVEN** exactly one offline player on the sandbar with the fisherman's boat passing at noon
- **WHEN** the hint shows
- **THEN** its first page says that at noon he looks at nobody without a mirror, and its second what brings him at night

#### Scenario: Solo, landing on the storm key
- **GIVEN** exactly one offline player who has not met Rosita
- **WHEN** they find the family's boat
- **THEN** the notice names nobody and tells them to ask about the boat before the hurricane

### Requirement: A page ends where one takes a breath
Where a hint on the notice row takes several pages and no sentence ends near an even cut ("A found route's hint"), a page SHALL end on a semicolon or a colon near it, or on a comma. A stop counts, the end of a sentence too, only when what follows it still fits the pages that are left. Only with none of those near SHALL it end at another word, and no page SHALL begin with a bracket while there is another place. The words and the number of pages do not change, and each page stays as long as it takes to read. The same in both languages, with both sizes of letters, and with exactly 1 player, offline.

#### Scenario: Solo, the crocodile's skiff with large letters
- **GIVEN** exactly 1 player, offline, with large letters, on the mangrove key
- **WHEN** the hint of the skiff is told
- **THEN** its first page ends on "an old crocodile guards it:", and the next begins with what it does at dusk

#### Scenario: Solo, a sentence that ends near
- **GIVEN** exactly 1 player, offline
- **WHEN** a hint has the end of a sentence near its middle, what follows it fits the next page, and a colon lies nearer still
- **THEN** the page ends with the sentence

### Requirement: The lamp's frame stands where the lamp burns
The frame of the lamp's job on a beached raft SHALL stand on the raft where the lamp will hang and burn at night, and its dust SHALL open there. A mend, the tie, the sail and the outboard, of which nothing is drawn on the beach, keep the frame at the work point. Every one of them is worked from anywhere along the raft and from the work point.

#### Scenario: Solo fits the lamp
- **GIVEN** one offline player at a beached raft with the lamp's materials
- **WHEN** they fit it, and the night comes
- **THEN** its flame burns on the planks where its frame stood
