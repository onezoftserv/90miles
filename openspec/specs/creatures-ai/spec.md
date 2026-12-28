# creatures-ai

## Purpose
Creature definitions and state-machine AI for every threat in `docs/BESTIARY.md`. Study: Brogue `Monsters.c` for Dijkstra-map movement and flee/approach logic; DCSS `mon-behv.cc` for behavior flags.

## Requirements

### Requirement: Creature resource
Each creature SHALL be a `.tres` with: id, sprite, health, speed, damage, domain (land/shallow/deep), spawn rules (chain, time of day and, on a crossing, weather), behavior id, loot. Adding a creature requires no script change.

#### Scenario: New creature from data only
- GIVEN a new creature `.tres` with id, sprite, health, speed, damage, domain, spawn rules, behavior id and loot
- WHEN the game loads resources
- THEN the creature spawns per its rules and no script was changed to add it

### Requirement: Behavior state machines
Behaviors SHALL be implemented as reusable state machines in `game/scripts/ai/`: `patrol_circle_strike` (sharks), `hidden_ambush` (eels, crocodile), `pack_swarm` (barracuda), `drift_trap` (man o' war), `night_thief` (crabs), `swoop_steal` (gulls), `catch_thief` (pelican, frigatebird), `gas_cloud` (mosquitoes, manchineel), `static_hazard` (ants, urchins), `surface_dive` (sperm whale), `ambient` (songbird, booby), `perch_ride` (the final gull).

#### Scenario: Shared ambush behavior
- GIVEN an eel and a crocodile
- WHEN they are spawned
- THEN both use the same `hidden_ambush` state machine from `game/scripts/ai/`

#### Scenario: Shared ambient behavior
- GIVEN a songbird and a booby, each with `ambient` and no other script
- WHEN a solo player's mid crossing spawns both
- THEN both use the same `ambient` state machine and each gives its +5 morale once a day to that player

#### Scenario: Shared catch thief behavior
- GIVEN a pelican and a rabihorcado, each with `catch_thief` and no other script
- WHEN they are loaded
- THEN both use the same `catch_thief` state machine, and only their data differs

### Requirement: Shark targeting
The reef shark and the bull shark SHALL only strike a target that is bleeding or has energy < 20, or one that is ALONE when the shark strikes on ALONE (the bull shark); otherwise they circle (the reef shark 6–10 s, the bull shark 4–7 s) and leave. ALONE holds when no other player and no living companion is within 5 tiles of the target. A noise event that reaches a shark striking on ALONE makes it leave for 20 s instead of investigating. Food in the water decoys no shark; sleepy bait in the hand puts either to sleep ("Fed from the hand"). (Defines docs/BESTIARY.md #16.)

#### Scenario: Clean swimmer
- GIVEN a swimmer with no bleeding and energy 80
- WHEN a reef shark investigates
- THEN it circles and leaves without striking

#### Scenario: Solo swimmer alone in bull-shark water
- GIVEN a 1-player run whose player swims clean with energy 80 in a lagoon, with no companion within 5 tiles
- WHEN a bull shark investigates
- THEN it strikes for 30 damage

#### Scenario: Solo swimmer with a companion
- GIVEN a 1-player run whose player swims clean with energy 80 in a lagoon, with a living companion 3 tiles away
- WHEN a bull shark investigates
- THEN it circles and leaves without striking

#### Scenario: Noise scares a bull shark
- GIVEN a 1-player run whose player swims alone with energy 80 and a bull shark circles 6 tiles away
- WHEN the player blows a conch horn (noise radius 15)
- THEN the bull shark leaves for 20 s without striking

### Requirement: Grab and rescue
The crocodile grab SHALL drag 1 tile/s down its water toward deep water, for at most 6 s; three weapon hits within 5 s by teammates release the player. In any party size the grabbed player may mash interact: each second first rolls a 50% escape, and only a failed roll costs that second's 10 health; a second without a mash rolls nothing and costs nothing. In place of a cost that would leave the player at 15 health or below, the crocodile SHALL let go. The grab, its damage and the mash are the same for every party size. The old crocodile has no grab ("The old crocodile guards its nest"). (Changes docs/BESTIARY.md "Sea crocodile".)

#### Scenario: Teammates break the grab
- GIVEN a crocodile dragging a player 1 tile/s toward deep water
- WHEN teammates land three weapon hits on it within 5 s
- THEN the player is released

#### Scenario: Solo mash, roll before damage
- GIVEN a 1-player run whose player, at 60 health after the lunge, is grabbed by a crocodile 3 tiles from deep water
- WHEN the player mashes, the first roll fails and the second succeeds
- THEN the player is released after 2 s at 50 health, 1 tile from deep water

#### Scenario: Solo player and the old crocodile
- GIVEN a 1-player run whose player at 100 health is lunged at by the old crocodile for 80 damage
- WHEN the lunge lands
- THEN the player is at 20 health and bleeding, held by nobody, the same as in co-op

### Requirement: Bosses
Tiger shark, old crocodile and the cutter SHALL be set-piece encounters with a trick (drive-off, dusk window, go dark), not kill targets. The hurricane and the Straits are weather bosses in `weather-daynight` and `crossing`.

#### Scenario: Cutter is escaped, not killed
- GIVEN the cutter encounter
- WHEN the party goes dark
- THEN the encounter ends through that trick; the cutter is not a kill target

### Requirement: Noise and smell
Creatures SHALL subscribe to a world event bus that the island's session owns on the host: `noise(pos, radius)` events draw the patrols and wake, stir or scare off the creatures whose data hears them, and lighting a fire raises `smoke(pos)`, the bus also listing every lit fire. A noise's radius is in tiles, times the noise multiplier of the place it is made (today it is 1 everywhere, a cave included). Only the host raises and hears events; one offline player is the host. Patrols subscribe to `smoke` and `noise`.

#### Scenario: A data effect makes the noise
- **GIVEN** a solo player holding an item whose use carries a noise effect of radius 15 tiles
- **WHEN** they use it on open sand
- **THEN** the bus carries one `noise` event at the player's position with radius 15

#### Scenario: A place's multiplier scales a noise
- **GIVEN** a world that gives a place a noise multiplier of 2
- **WHEN** a noise of radius 10 tiles is made inside it
- **THEN** the bus carries it with radius 20

#### Scenario: Lighting a fire raises smoke
- **GIVEN** a solo player building a fire
- **WHEN** the fire is lit
- **THEN** the bus carries one `smoke` event at the fire and lists the fire among the lit fires until it goes out

#### Scenario: A client raises nothing
- **GIVEN** a host and a client
- **WHEN** the client's player uses an item with a noise effect
- **THEN** the noise is raised once, on the host, at the client's player's position, and the client's own bus carries nothing

### Requirement: Pathfinding
Land creatures SHALL use the island `AStarGrid2D`; sea creatures the water grid. Recompute paths at most every 0.5 s per creature.

#### Scenario: Path recompute cap
- GIVEN a land creature chasing a moving player on the island `AStarGrid2D`
- WHEN 1 s passes
- THEN its path has been recomputed at most 2 times

### Requirement: Crocodile death roll
When a crocodile's drag reaches deep water, or its 6 s are up, before the grab ends, the crocodile SHALL death-roll: the player takes 20 damage and starts bleeding, and the grab ends there. In place of a roll that would leave the player at 15 health or below, it SHALL let go.

#### Scenario: Solo player dragged into deep water
- GIVEN a 1-player run whose player, at 60 health after the lunge, is grabbed 2 tiles from deep water and does not mash
- WHEN the drag reaches deep water after 2 s
- THEN the player takes 20 damage (40 health), starts bleeding and is released in deep water

#### Scenario: Solo in a closed pond
- GIVEN a 1-player run whose player is grabbed in a pond that joins no deep water and does not mash
- WHEN 6 s have passed
- THEN the roll comes there and the player is released, still in the pond

#### Scenario: Solo and weak
- GIVEN a 1-player run whose player is at 30 health after the lunge
- WHEN the drag runs its course
- THEN the crocodile lets go without the roll

### Requirement: Boa grab
The boa grab SHALL constrict the player for 10 health/s for up to 5 s. Two weapon hits by teammates free the player. In any party size the grabbed player may mash interact: each second first rolls a 50% escape, and a success frees them before that second's damage. (Defines docs/BESTIARY.md #30.)

#### Scenario: Solo player mashes free of a boa
- GIVEN a 1-player run whose player at 40 health is grabbed by a boa
- WHEN the player mashes, the first roll fails and the second succeeds
- THEN the player is released after 2 s at 30 health

#### Scenario: Solo player who never escapes
- GIVEN a 1-player run whose player at 60 health is grabbed by a boa
- WHEN every mash roll fails for 5 s
- THEN the player is released at 20 health: the boa lets go in place of the fifth squeeze ("The boa")

### Requirement: First creatures
The reef shark (`reef_shark`), the land crab (`land_crab`) and the seagull (`seagull`) SHALL be `.tres` files in `game/resources/creatures/` that pass the content check, each naming its behavior (`patrol_circle_strike`, `night_thief`, `swoop_steal`) and domain. A creature SHALL read everything it does from its file, so a new file with an existing behavior spawns with no script edited. The same files serve exactly 1 player and 4.

#### Scenario: The three creatures load
- GIVEN the content catalog
- WHEN `reef_shark`, `land_crab` and `seagull` are read
- THEN each has a Spanish name, health, speed, domain, spawn rules and its behavior, and the content check reports no problem

#### Scenario: A new shark from data only
- GIVEN a valid creature file `tiburon_prueba` with behavior `patrol_circle_strike` added to a creatures folder
- WHEN a 1-player sandbar spawns creatures from that folder
- THEN `tiburon_prueba` is placed in deep water and runs the shark state machine, and no script was changed

### Requirement: Reef shark patrol, circle and strike
A reef shark SHALL patrol water at least 2 tiles from land, investigate a swimmer within 8 tiles, circle them for 6–10 s and then strike only if they are bleeding or below 20 energy: 25 damage and bleeding, a 4 s retreat, then it circles again. Otherwise it leaves and ignores that swimmer for 20 s. It never enters land or water within 1 tile of land, so the shallows by the shore are out of reach. A lone swimmer is handled the same way and escapes alone by reaching the shallows or land.

#### Scenario: Solo clean swimmer
- GIVEN a 1-player sandbar whose player swims clean at energy 100 in deep water 4 tiles from a reef shark
- WHEN 15 s pass
- THEN the shark circled, struck nothing and went back to patrol, and the player's health is unchanged

#### Scenario: Solo bleeding swimmer
- GIVEN a 1-player sandbar whose player at 100 health swims bleeding and still in deep water next to a reef shark, circle time 6 s
- WHEN 6.1 s pass
- THEN the player was struck once, health is 75 and still bleeding, and the shark is retreating

#### Scenario: Energy 20 exactly is not struck
- GIVEN a 1-player sandbar whose player swims clean at energy 20 next to a reef shark
- WHEN the circle ends
- THEN the player's health is unchanged, and at energy 19 it would be 75

#### Scenario: Solo tired swimmer escapes to the shallows
- GIVEN a 1-player sandbar whose player at energy 15 swims 6 tiles from the shore line while a reef shark starts circling
- WHEN the player swims straight to shallows next to land at 3 tiles/s
- THEN they reach it before the circle ends, are never struck, and the shark never enters a cell within 1 tile of land

### Requirement: Land crab night theft
Land crabs SHALL spawn at night, 6 per beach (4-connected, 8+ beach cells) times the party scaling, and leave at dawn. Each takes 1 food item per minute from the nearest food pick-up on the ground. A crab never enters within 5 tiles of a lit fire, nor within the crab radius of a lit light (a chismosa, a torch or a burning flare, in hand or set down, or a fitting's, such as the resort's generator, while "Raid crabs and lamp light" holds): one caught inside leaves, one chasing a player inside gives up, and food lying within the radius plus 1.5 tiles is not taken. A fire lit at night start halves the crabs spawned and one lit later sends half the living crabs away (rounded down). A crab pinches a player who stays next to it for 5 damage, once a second, at most `thief_bites` (3) times in its life (one night); after the last pinch it runs off for 10 s and from then on it ignores players. They take turns: no more than a pack (the crab that pinched and the `pack_call_max` its pinch calls: 3) pinch the same player at a time, and one that finds no place goes on with its food, unless a pinch has called it: then it keeps after that player until a place is free or it gives the chase up. However many beaches they came out on, all the land crabs of an island together pinch one player at most `thief_bites_per_player` (18) times in a night, a beach's 6 crabs × 3, and from then on leave that player alone; a crab that is killed, caught or sent off takes nothing out of that count, and it starts again at dawn. Land crabs can therefore take at most 90 health a night: a full-health player who never moves is not killed by land crabs alone. A crab never pinches a player a patrol squad holds (a captive led to the dinghy, sitting in it or aboard the boat) or took. The ship's rats, which run the same machine and take the same turns, mind a fire and no lamp. A lone player guards a stash alone with one fire or one lit lamp.

#### Scenario: Solo night on the sandbar
- GIVEN a 1-player sandbar at dusk with no fire
- WHEN night begins
- THEN 6 land crabs stand on beach cells; none existed during the day, and none is left after dawn begins

#### Scenario: Solo fire halves the crabs
- GIVEN a 1-player sandbar at dusk with one lit fire
- WHEN night begins
- THEN 3 land crabs spawn, and none stands within 5 tiles of the fire

#### Scenario: Party scaling
- GIVEN a sandbar at dusk with 1, 2, 3 and 4 players in turn
- WHEN night begins
- THEN 6, 7, 8 and 10 land crabs spawn

#### Scenario: Crab steals from a stash
- GIVEN a 1-player night with a pick-up of 3 coconuts on the beach and one crab beside it, no fire
- WHEN 60 s pass
- THEN the pick-up holds 2 coconuts and the crab is fleeing with 1

#### Scenario: A stash by the fire is safe
- GIVEN the same pick-up 3 tiles from a lit fire
- WHEN 120 s of night pass
- THEN the pick-up still holds 3 coconuts

#### Scenario: Solo player who never moves is pinched three times
- **GIVEN** a 1-player night with a full-health player standing still beside one land crab
- **WHEN** 120 s pass
- **THEN** the player is at 85 health, the crab ran off after its third pinch and is not pinching

#### Scenario: Solo player among a beach's six crabs lives
- **GIVEN** a 1-player night with a full-health player standing still among 6 land crabs
- **WHEN** 300 s pass
- **THEN** the player is alive with at least 10 health

#### Scenario: Solo captive is left alone
- **GIVEN** a 1-player night with the player a squad's captive, beside one land crab
- **WHEN** 30 s pass
- **THEN** the player is at 100 health and the crab never pinched

#### Scenario: Solo, a stash by a lamp
- **GIVEN** a 1-player night with 3 coconuts lying beside a lit chismosa, the player standing by it, and a land crab 8 tiles off
- **WHEN** 90 s pass
- **THEN** the crab was never closer to the lamp than 3 tiles, the coconuts are all there and the player was not pinched

#### Scenario: Solo, food out of the lamp's reach
- **GIVEN** the same crab with coconuts by the lamp and others 12 tiles from it
- **WHEN** 90 s pass
- **THEN** it took of the ones in the dark

#### Scenario: Solo, more than one beach
- **GIVEN** a 1-player night with a full-health player standing still among 12 land crabs, the crabs of two beaches
- **WHEN** 300 s pass
- **THEN** the player is at 10 health, as among six

#### Scenario: Solo, they take turns
- **GIVEN** a 1-player night with a player standing still among 12 land crabs, and food on the sand seven tiles off
- **WHEN** half a second passes
- **THEN** 3 of them are pinching the player and the other 9 are on their way to the food; after two and a half seconds the player has lost 30 health at most

#### Scenario: Two on the same beach
- **GIVEN** a full-health player standing still among 12 land crabs and another among 12 more
- **WHEN** 300 s pass
- **THEN** both were pinched and each has at least 10 health

#### Scenario: Solo, one that pinched is killed
- GIVEN 1 player whom 12 land crabs have pinched 18 times, with 10 health left
- WHEN every crab that pinched is killed and the others stay beside the player
- THEN the player still has 10 health a minute later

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

### Requirement: Creature navigation
Each island SHALL build two `AStarGrid2D`s from its terrain: a land grid (beach 1, dune 1.5, mangrove 3, shallows 2, deep water solid) and a water grid (deep, shallow and brackish water only, cells closer to land than the creature's shore margin solid). A creature moves only on the grid of its domain, air creatures ignore terrain, and each creature recomputes its path at most every 0.5 s. The same holds with exactly 1 player.

#### Scenario: Shark stays in the water
- GIVEN a 1-player sandbar whose player stands on the beach and a reef shark that saw them swim
- WHEN 60 s pass
- THEN every cell the shark occupied was deep or shallow water at least 2 tiles from land

#### Scenario: A river is water
- **GIVEN** an island with a river of brackish water joined to the sea
- **WHEN** a creature with no shore margin paths from the sea up the river
- **THEN** its path runs on the river's brackish cells and never on land

### Requirement: Offshore reef shark
The sandbar SHALL have one reef shark offshore at the start (docs/ISLANDS.md §1 "Threats"), in deep or shallow water at least 2 tiles from land. Setting that rule's spawn chance to 0 SHALL turn it off with no script change. With exactly 1 player the shark is the same single shark.

#### Scenario: Solo sandbar has one shark
- GIVEN a 1-player sandbar
- WHEN the island is set up
- THEN one reef shark is in water at least 2 tiles from land, and none is on land

### Requirement: Host-run creatures
Creatures SHALL live on the host: it spawns them through the session's entity spawner, runs their state machines and syncs position, facing and state to clients, who draw them and never move, damage or steal with them. A shoo is a request the host checks for reach. A solo player is their own host and nothing goes over a network.

#### Scenario: A client cannot move a creature
- GIVEN a host and one client with a land crab spawned on both
- WHEN the client runs its own creature tick
- THEN the crab on the client stays where the host put it

#### Scenario: A shoo is checked for reach
- GIVEN a host and one client, a gull on both and the client's player 6 tiles away
- WHEN the client sends a shoo, and later again from 1 tile
- THEN the gull does not flee the first time and flees the second

#### Scenario: Late joiner sees the creatures
- GIVEN a host with 6 crabs at night
- WHEN a client joins
- THEN the client has 6 crabs at the host's positions

### Requirement: Crossing reef shark
The crossing's shark pass SHALL be resolved by a reef shark from `reef_shark.tres` through the `CrossingThreats` hook: it appears at the pass's warning, 5 s before the strike, and circles 1 tile off the side the pass names (crossing "Shooing the shark"). At the strike, unless a rider shooed it, it applies the crossing's choice (a swimmer who meets its strike conditions, else an intact vessel, else nobody) through `bite_swimmer` and `hit_vessel`, then circles for its circle time and leaves; a vessel strike lands 1 tile off the hit deck's (or board's) edge on the side the pass names, never on the planks. A shooed shark leaves at once and bites nothing. A shark put to sleep with bait from the hand before its strike SHALL bite and hit nothing either: its call and its shoo point go as for a shooed one, and it floats asleep where it is until its time is up. The crossing's numbers and "Shark pass event" scenarios are unchanged. With exactly 1 player, the lone player or their raft is the only target. (Adds the crossing tell to docs/BESTIARY.md "Reef shark".)

#### Scenario: Solo crossing shark
- GIVEN a 1-player raft crossing whose player swims at energy 15 beside an intact raft
- WHEN the shark pass comes
- THEN a reef shark creature appears, the player loses 25 health and bleeds, the raft keeps its integrity, and the shark is gone after its circle time

#### Scenario: Solo sees the fin before it bites
- **GIVEN** a 1-player raft crossing whose shark pass strikes at 30 s on the east side
- **WHEN** the crossing reaches 25 s
- **THEN** a reef shark circles 1 tile off the raft's east edge and has bitten and hit nothing yet

#### Scenario: Solo strike lands beside the raft, not on it
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 10 s on the east side, nobody in the water
- **WHEN** the shark strikes
- **THEN** the raft is at 80 and the reef shark circles 1 tile off the raft's east edge, level with its middle, not on the deck

#### Scenario: Solo shoos the reef shark
- **GIVEN** a 1-player raft crossing at integrity 100 whose reef shark circles the west side before a strike at 30 s
- **WHEN** the player holds interact on it for 1 s at 27 s
- **THEN** the shark leaves at once, the raft is at 100 at 30 s, and no reef shark is in the crossing after 28 s

#### Scenario: Solo puts the fin to sleep
- **GIVEN** exactly one offline player in the water, spent, with a sleepy bait in hand beside the fin of a pass that has not struck yet
- **WHEN** they give it the bait
- **THEN** the bait is spent, the fin is no longer called, it floats asleep, and at the strike nobody is bitten and the raft keeps its integrity

### Requirement: Coast cay creatures
The creature spawner SHALL read the island's chain family from its layout, not assume the sandbar. On the coast cay one reef shark patrols offshore (deep water at least 2 tiles from shore) and land crabs come out on its beaches at night with the same rules and numbers as on the sandbar; no gull nests in its palms, so there is none until a gull colony posted there is set off ("Posts rolled per island"). Exactly 1 player meets the same creatures.

#### Scenario: Creatures of a solo arrival
- GIVEN one offline player who has just arrived on the coast cay at dawn
- WHEN the island's creatures start
- THEN one reef shark is in deep water at least 2 tiles from shore and no gull or crab is present, and at night crabs spawn on its beach

### Requirement: Every peer sees the crossing shark
The crossing's reef shark SHALL be a host-run creature like the island's: every peer in the crossing's session sees it from the pass's warning, circling beside the side it will strike, then beside its victim or the vessel; a peer that joins during its circle sees it too, and it leaves every screen when its circle ends on the host or when it is shooed. It is a passing creature, not one of the island's: phases, fires and island counts ignore it. With exactly 1 player, offline, the lone player sees it and it leaves after its circle time or when shooed, as before.

#### Scenario: A client sees the shark that bites them
- **GIVEN** a host and a client on a raft crossing, the client in the water at energy 15
- **WHEN** the shark pass comes
- **THEN** the client's screen shows a reef shark beside the client's player, and after its circle time it is gone there too

#### Scenario: A late joiner sees the circling shark
- **GIVEN** a reef shark circling during a crossing
- **WHEN** a client joins before the circle ends
- **THEN** the client sees the shark where the host has it

#### Scenario: The crossing shark is not an island creature
- **GIVEN** a crossing whose shark is circling while the island's night creatures are out
- **WHEN** dawn comes or a fire is lit on the island
- **THEN** the island's spawner neither counts nor removes the crossing's shark

#### Scenario: Solo crossing shark is unchanged
- **GIVEN** a 1-player raft crossing, offline, whose player swims at energy 15
- **WHEN** the shark pass comes
- **THEN** a reef shark appears, the player loses 25 health and bleeds, and the shark is gone after its circle time

#### Scenario: A shooed shark leaves the client's screen
- **GIVEN** a host and a client on a raft crossing, a reef shark circling the east side before its strike
- **WHEN** the client holds interact on it for 1 s
- **THEN** the host shoos it, and it is gone from both screens before the strike time

### Requirement: Crossing creature roll
When a crossing launches, the host SHALL roll creatures from every CROSSING spawn rule that matches the departing island's chain family, the distance band, the day phase and the weather. Chance-1.0 rules are always placed within `max_per_run`; at most 2 rolled ones are placed. On a route that no shark comes near (`shark_multiplier` 0, the dolphins') no creature tagged SHARK is rolled. The plan's beats are rolled first and are unchanged. Clients never roll, and a crossing with 1 player rolls the same way.

#### Scenario: Solo crossing places a matching bird
- **GIVEN** a 1-player crossing out of a coast-family island, and a booby with a CROSSING rule for that family at chance 1.0
- **WHEN** the crossing launches
- **THEN** one booby is placed by the vessel, and the crossing's plan holds the same beats as when no creature has a crossing rule

#### Scenario: Rules for other islands stay out
- **GIVEN** a 1-player crossing out of a coast-family island, and the galleguito's rule for the final family at chance 1.0
- **WHEN** the crossing launches
- **THEN** no galleguito is placed

#### Scenario: Rolled creatures are capped
- **GIVEN** a 1-player crossing whose matching rules hold three rolled creatures at chance 0.99 and one at chance 1.0, with the dice always succeeding
- **WHEN** the crossing launches
- **THEN** two rolled creatures and the chance-1.0 creature are placed

#### Scenario: A creature capped per run comes once
- **GIVEN** a 1-player run with a creature whose crossing rule has chance 1.0 and `max_per_run` 1
- **WHEN** two such crossings launch, one after the other
- **THEN** it is placed on the first crossing only

#### Scenario: Solo, the dolphins' own sea
- **GIVEN** a 1-player crossing with the dolphins, and a hammerhead and a whale whose crossing rules have chance 1.0
- **WHEN** the crossing launches
- **THEN** the whale is placed and the hammerhead is not

### Requirement: Crossing creatures leave with the crossing
A crossing's creatures SHALL keep to the vessel's sea and are passing creatures: the island's phases, fires and counts never touch them. When the crossing ends, the host removes them and they leave every peer's screen. With exactly 1 player, offline, they go when the crossing ends.

#### Scenario: Solo crossing ends
- **GIVEN** a 1-player crossing with a booby riding along
- **WHEN** the crossing ends
- **THEN** the booby is gone, and the island's creature counts never included it

### Requirement: Sighting effects
Each player who sees a creature SHALL get its sighting effects: every living rider of its crossing, or on an island each player within its sight radius. A once-per-run effect reaches each player once per run, and a once-per-day effect once per day, counted by the player, not the connection, so a rejoin never pays twice. Meter changes apply to that player. A flag effect sets a run flag that the host keeps until the run ends.

#### Scenario: Solo songbird, once a day
- **GIVEN** a 1-player run at morale 50 and songbirds whose sighting gives +5 morale once a day
- **WHEN** a songbird joins a crossing on day 1, a second one on day 1, and a third on day 2
- **THEN** the player's morale goes to 55 after the first bird, stays 55 after the second, and reaches 60 after the third

#### Scenario: A flag is set once
- **GIVEN** a 1-player run and a creature whose sighting sets `galleguito_a_bordo`
- **WHEN** the player sees it
- **THEN** the run's `galleguito_a_bordo` flag is set, and a new run starts with no flags

#### Scenario: A rejoined player is not paid twice
- **GIVEN** a host and a client riding a crossing, and a creature whose sighting gives +10 morale once per run
- **WHEN** the client drops after the sighting, rejoins and sees it again
- **THEN** the client's player got +10 morale once

### Requirement: Ambient visits
An `ambient` creature SHALL arrive at its station (beside the vessel on a crossing, its spawn spot on an island), stay and leave. It leaves when a flee counter's condition holds, when its stay time ends (none means the whole crossing), or when its crossing ends. It never attacks, steals or touches the vessel. With exactly 1 player it behaves the same.

#### Scenario: Solo booby leaves in a squall
- **GIVEN** a 1-player crossing with a booby beside the vessel, whose flee counter holds while the weather is a squall
- **WHEN** the squall starts
- **THEN** the booby leaves, and the player's health, inventory and the vessel's integrity are unchanged

#### Scenario: Solo songbird stays the crossing
- **GIVEN** a 1-player crossing with a songbird that has no stay time
- **WHEN** the crossing runs to its end
- **THEN** the songbird stayed beside the vessel the whole time and never attacked or stole

### Requirement: Perch ride details
The `perch_ride` creature SHALL circle for its circle time, then land on its pick. Its first theft roll comes 60 s after it lands; a roll that falls while it is not perched is skipped. A shoo with nobody else aboard makes it circle for 5 s and land on the same rider. If its rider dies, it picks again among the riders aboard. Its shoo is offered only while it is perched: circling, hopping or waiting over a swimmer it answers no press, so no prompt names it. With exactly 1 player, the pick is that player.

#### Scenario: Solo theft roll timing
- **GIVEN** a 1-player final crossing whose player holds 3 food items, with the dice always succeeding
- **WHEN** the galleguito lands and 59 s pass, then 1 s more, then 60 s more
- **THEN** nothing was taken after 59 s, one item after 60 s, and two after 120 s

#### Scenario: Solo shoo and re-land
- **GIVEN** a 1-player final crossing with the galleguito perched on the player
- **WHEN** the player shoos it
- **THEN** it circles for 5 s and lands on the player again, and a theft roll that fell in those 5 s took nothing

#### Scenario: Waiting over a swimmer
- **GIVEN** a 1-player final crossing with the galleguito perched and the player thrown into the water
- **WHEN** the player climbs back aboard
- **THEN** it waited overhead while the player swam, took nothing then, and lands on the player again

#### Scenario: Nothing to press over a swimmer
- **GIVEN** a 1-player final crossing whose raft broke up, the player swimming and the galleguito waiting overhead
- **WHEN** the HUD is drawn
- **THEN** no prompt offers to shoo it

### Requirement: Perched creature never hides the rescue points
A perched creature's shoo prompt SHALL rank below the crossing's tie-down, climb and pull points, so a creature on a rider's head never stops that rider tying down, climbing or pulling. With exactly 1 player the solo rider can still tie down and climb with the gull on their head.

#### Scenario: Solo tie-down with the gull aboard
- **GIVEN** a 1-player final crossing with the galleguito perched on the player, who stands at the tie-down point
- **WHEN** the player holds interact for the tie-down time
- **THEN** the player is tied down and the galleguito is still perched

### Requirement: Perched creature on every peer
A perched creature SHALL be drawn on its rider's head on every peer, facing the way that peer draws the rider. A peer that joins mid-crossing sees it on the same rider's head. A rejoined rider keeps it. A client's shoo is a request the host checks for reach. Solo, offline, the lone player sees it on their own head.

#### Scenario: A client sees the gull on the right head
- **GIVEN** a host and a client on a final crossing, the galleguito perched on the client's player
- **WHEN** the client's player walks across the deck
- **THEN** on both peers the galleguito is drawn on the client's player's head

#### Scenario: A late joiner sees the perched gull
- **GIVEN** a final crossing with the galleguito perched on the host's player
- **WHEN** a client joins mid-crossing
- **THEN** the client sees the galleguito on the host's player's head

#### Scenario: A client shoos it
- **GIVEN** a host and a client on a final crossing, the galleguito perched on the host's player, the client's player beside them
- **WHEN** the client shoos it
- **THEN** the host makes it hop to the client's player's head

### Requirement: Carried-item immunity
A creature with a carried-item negate counter SHALL take nothing from a player who carries that item, both an island gull's swoop and a perched gull's theft roll. Solo, the lone holder is never robbed.

#### Scenario: Solo holder on the island and at sea
- **GIVEN** a 1-player run whose player carries the item named by a gull's and a galleguito's negate counters and holds 2 food items
- **WHEN** an island gull swoops, and later the galleguito's theft roll comes up with the dice always succeeding
- **THEN** the player still holds 2 food items

### Requirement: Perch ride
The `perch_ride` behavior SHALL perch a creature on one player's head for a whole crossing and turn with the player. Interact makes it hop to another head (in solo it circles and lands again, 5 s); if its player falls in it waits overhead. Every 60 s it has a 50% chance to take one food item (the rider's first FOOD slot, never packed food) without leaving. It never changes speed, drift, threats or the outcome.

#### Scenario: Solo final crossing
- GIVEN a 1-player run on the final crossing, the player holding 2 food items, and the galleguito perched
- WHEN 120 s pass with the dice always succeeding
- THEN it took 2 held items at most (one per 60 s), stayed perched, and speed, drift and threats were unchanged

#### Scenario: Co-op pick
- GIVEN a party of 3 where one player holds 3 food items and the others hold 1 each
- WHEN the galleguito lands
- THEN the host picks the player with 3, breaking ties with the run seed, and a client only sends the shoo

### Requirement: Final gull
The `galleguito` SHALL spawn on every final crossing once per run (a CROSSING rule on the final chain family at chance 1.0, `max_per_run` 1), with no set piece added. Each player who sees it land gets +10 morale once per run; solo and co-op get the same per-player amount. It sets `galleguito_a_bordo` once. A carried *Pluma de galleguito* stops it, and every island gull, from stealing from the holder.

#### Scenario: Solo final crossing
- GIVEN a 1-player run at morale 50 that pushes off the final island
- WHEN the crossing loads
- THEN one galleguito lands on the player, morale is 60, `galleguito_a_bordo` is set, and the island's set-piece roll was not affected

#### Scenario: Feather holder
- GIVEN a 1-player run whose player carries the *Pluma de galleguito* and holds 2 food items
- WHEN a gull swoops on the island or the galleguito's 60 s theft roll comes up
- THEN nothing is taken

### Requirement: Crossing spawn rules
The crossing threat roll SHALL place every creature whose CROSSING spawn rule matches the crossing and has chance 1.0, respecting `max_per_run`, even when the crossing has a cap on rolled threats.

#### Scenario: Chance 1.0 beats the cap
- GIVEN a final crossing whose roll already placed its capped number of rolled threats
- WHEN the galleguito's rule (chance 1.0) is checked
- THEN the galleguito is still placed, with 1 player or 4

### Requirement: Frigatebird
The `rabihorcado` SHALL use `catch_thief` on the shore line's catch: by day it comes to a player waiting at a line within 12 tiles of its station, and when a fish bites after it has watched that wait for 3 s it takes the fish at 20%, then flees for 60 s before it comes home (the theft ends its visit). It stays airborne and is never catchable. It replaces the pelican where it spawns (reef and rock cays, 40%, rolled once per island from its own dice) so two catch thieves never stack.

#### Scenario: Solo fisher on a reef cay
- GIVEN a 1-player run fishing on a reef cay where a rabihorcado spawned in place of the pelican
- WHEN the player reels in 10 catches with the dice at 20%
- THEN 2 are taken, each theft ends the bird's visit, and no pelican steals

### Requirement: Night raid
From island `first_raid_index` (2) of a run on, each island SHALL have one crab nest, and each night a wave of raid crabs SHALL come out of it, run by the host from `threat_tuning.tres`. The warning starts 20 to 60 s into the night, rolled from a stream seeded with the run seed and the island, so a run repeats. For the warning (24 s, 3 s less per `Journey.stage`, never under 12 s) the wave stands at the nest; then it leaves. The wave is counted as the warning starts: 2 per player at stage 0, then 3 plus the stage per player; a player with a living teammate within 5 tiles counts for three quarters; the sum is rounded, the nest's growth is added, and no wave is over 24. The wave is dealt round the party, one quarry each. It is called home 90 s after it left or when the night ends, and a warning the dawn interrupts is cancelled. Island 1 and off-graph islands have no nest and no raid. With exactly 1 player the wave is the base number: 2, 4, 5, 6 and 7 at stages 0 to 4.

#### Scenario: Solo island 1 has no raid
- **GIVEN** a 1-player run on island 1
- **WHEN** a whole night passes
- **THEN** the island has no nest, no raid crab appears and the player is not hurt

#### Scenario: Solo token raid on island 2
- **GIVEN** a 1-player run on island 2 at night
- **WHEN** the warning starts
- **THEN** 2 raid crabs stand at the nest

#### Scenario: Solo wave by stage
- **GIVEN** a 1-player island at ramp stage 4 at night
- **WHEN** the warning starts
- **THEN** 7 raid crabs stand at the nest

#### Scenario: Party wave with the grouping discount
- **GIVEN** an island at ramp stage 1 at night with two players 3 tiles apart, and the same with them 12 tiles apart
- **WHEN** the warning starts
- **THEN** 6 raid crabs stand at the nest in the first case and 8 in the second, half of them after each player

#### Scenario: Solo dawn ends the raid
- **GIVEN** a 1-player raid whose wave has left the nest
- **WHEN** dawn begins
- **THEN** every raid crab goes back to the nest and none is left on the island

#### Scenario: The same run rolls the same night
- **GIVEN** two 1-player runs with the same run seed on the same island
- **WHEN** night begins in each
- **THEN** the warning starts after the same delay in both

### Requirement: The raid is announced
Every player SHALL be warned before a raid crab can bite. While a wave stands at its nest, each peer's HUD notice row reads the tuning's warning line, in the way that peer's player has read least of at least four ("¡Ahí vienen los cangrejos!" the first), every one of which names the crabs; it is the same for the whole warning and returns after any refusal shown over it, and the tuning's sound plays once as the warning starts; when the wave leaves, the raid line, which says where to run, shows for 4 s to every living player, and the sound plays once more for all. The text carries all the information; the sound alone carries none. The warning is read from the raid crabs' synced state, so it needs no message of its own and a late joiner sees it. During the warning no raid crab moves or bites. With exactly 1 player, offline, the lone player's own HUD shows it.

#### Scenario: Solo warning precedes the wave by its lead
- **GIVEN** a 1-player island at ramp stage 1 whose warning has just started
- **WHEN** 20.8 s pass, and then 0.5 s more
- **THEN** the 4 raid crabs have not moved and the player is unhurt at the first moment, and they have left the nest at the second

#### Scenario: Solo warning line
- **GIVEN** a 1-player island whose wave stands at the nest, and a profile that has read no warning
- **WHEN** the player's HUD is read
- **THEN** the notice row reads "¡Ahí vienen los cangrejos!", and reads it again after a refusal shown over it ends

#### Scenario: Solo, the next night
- **GIVEN** the same player, on whose second night another wave gathers
- **WHEN** the notice row is read
- **THEN** it announces the crabs in other words

#### Scenario: A client sees the warning and the crabs
- **GIVEN** a host and one client on an island at ramp stage 1, standing together at night
- **WHEN** the host's warning starts, and later its wave leaves
- **THEN** the client has the nest and 6 gathered raid crabs, its notice row reads the warning line and the cue has played once; then its crabs are no longer gathered, the row reads the raid line and the cue has played twice

#### Scenario: A friend who died looks on
- **GIVEN** a player who died and watches a friend on an island whose wave stands at the nest
- **WHEN** the wave leaves
- **THEN** their row has read that the crabs come, says nothing of where to run, and the sound plays

#### Scenario: Looking away and back
- **GIVEN** that same player, while the wave still stands at its nest
- **WHEN** they look at a friend at sea and then at the first one again
- **THEN** the row has the same words as before, and the sound does not play again for them

### Requirement: Raid crab
A raid crab (`raid_crab.tres`, behavior `NIGHT_RAID`) SHALL walk 3 tiles a second on dry land only. Released, it goes for its quarry while that player is alive, out of shelter and either carries food or is within 8 tiles; otherwise for another unsheltered player within 8 tiles, else for the nearest food on the ground outside any fire's light; otherwise it holds. Next to its target for 1 s it bites for 3 health, and takes one food item the player carries, which it carries to the nest. It takes one item from food on the ground the same way. After 2 bites, with food, or when called home it returns to the nest and leaves the island there. It has no spawn rule: a raid brings it out, and so do a crab nest that swarms ("A swarm calls creatures or draws the patrol") and a trail that ends in an ambush (island-generation "Tracks in the sand"). The rule holds for exactly 1 player.

#### Scenario: Solo bite and theft
- **GIVEN** a 1-player night, the player at full health carrying 2 coconuts, and one released raid crab 15 tiles away
- **WHEN** 30 s pass
- **THEN** the player has 97 health and 1 coconut, and the crab is back at its nest with 1

#### Scenario: Solo player with no food is bitten twice
- **GIVEN** a 1-player night, the player carrying no food 4 tiles from a released raid crab
- **WHEN** 60 s pass
- **THEN** the player has 94 health and the crab has gone home

#### Scenario: Solo do-nothing survival at stage 4
- **GIVEN** a 1-player island at ramp stage 4, the player at full health on the landing carrying 2 coconuts
- **WHEN** the whole raid passes and the player never moves
- **THEN** the player is alive and not downed with less than 100 and at least 58 health, has no coconuts, and no raid crab is left

### Requirement: Raid counters
A lone player SHALL have these counters, each working without a teammate. A raid crab never enters water, and a player standing in water (shallows included) is never bitten or robbed by one. A raid crab never comes onto a beached raft ("A beached raft is a refuge"), and a player standing on her is never bitten or robbed. A raid crab never enters the light of a lit fire (5 tiles), leaves it at once if a fire is lit around it, and never bites or robs a player inside it; the fire shows to patrols as before. A player who carries no food and is more than 8 tiles from every raid crab is not approached; food that was eaten cannot be taken. A raid crab is slower than a walking player and a player who keeps walking is not bitten. A small fire (*fogatica*) needs no workbench (crafting-inventory "Ground craft"), so a lone player can light one on any island with wood and tinder, and a lamp's light counts too ("Raid crabs and lamp light").

#### Scenario: Solo in the shallows
- **GIVEN** a 1-player island at ramp stage 4, the player carrying 2 coconuts
- **WHEN** the player stands in the shallows from the warning until the raid is over
- **THEN** the player has 100 health and 2 coconuts, and no raid crab ever stood in water

#### Scenario: Solo on the beached raft
- **GIVEN** a 1-player night, the player carrying food and standing on a beached raft, at any place of her, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came onto the raft

#### Scenario: Solo by a lit fire
- **GIVEN** a 1-player night, the player carrying food 2 tiles from a lit fire, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came within 5 tiles of the fire

#### Scenario: Solo food eaten draws nothing
- **GIVEN** a 1-player night, the player carrying no food 25 tiles from a released raid crab
- **WHEN** 40 s pass, then the player picks up a coconut and 40 s more pass
- **THEN** the crab stayed more than 8 tiles away and the player was unhurt at the first moment; at the second the player has 97 health and no coconut

#### Scenario: Solo walking away
- **GIVEN** a 1-player night, the player carrying food 3 tiles from a released raid crab
- **WHEN** the player walks away at 4 tiles a second for 5 s
- **THEN** the player is unhurt and keeps the food

### Requirement: Crab nest
The nest (`crab_nest.tres`, behavior `NEST`) SHALL be dug by the tuning's rule: on the first terrain of scrub, dune, beach that has a free land cell with no water beside it, walked at least 8 tiles from the landing, at the cell whose walked distance is nearest 14; the same cell every time for a layout. Each night that ends on the island grows it by one, to at most 3; each night of growth adds 2 raid crabs to the next wave. While it is quiet a player may kick it in: a 3 s hold within 1.5 tiles that costs 15 energy (refused with less, and the prompt says so before the hold: "Sin fuerzas: come o descansa."), gives 1 raw crab and 1 more for every night that has ended there since the last kick (these are not capped), and sets the growth to 0. A kicked nest cannot be kicked again until the next night has ended, and no nest can be kicked while its wave is out. The nest, its state and whether it can be kicked are the same on every peer. One player can do all of it alone.

#### Scenario: Solo nest grows per night
- **GIVEN** a 1-player island at ramp stage 1
- **WHEN** the first night's warning starts, and after that night the second night's
- **THEN** 4 raid crabs stand at the nest the first night and 6 the second

#### Scenario: Solo kick resets the nest
- **GIVEN** a 1-player island at ramp stage 1 after two nights, by day, the player at 100 energy next to the nest
- **WHEN** the player holds interact on the nest for 3 s, and the third night's warning starts
- **THEN** the player has 85 energy and 3 raw crabs, the nest cannot be kicked again that day, and 4 raid crabs stand at the nest that night

#### Scenario: Solo kick refused
- **GIVEN** a 1-player island with a quiet nest
- **WHEN** the player tries the kick with 14 energy, from 5 tiles, and while the wave stands at the nest
- **THEN** each try is refused and costs nothing

#### Scenario: Nest placement
- **GIVEN** the coast cay, the sandbar and generated reefs
- **WHEN** the nest's cell is picked
- **THEN** it is land with no water beside it, walked at least 8 tiles from the landing, in scrub on the two handmade islands, and the same cell each time

#### Scenario: The raid does not mend a kick
- **GIVEN** one offline player who kicked the nest by day
- **WHEN** that night's raid comes and goes home
- **THEN** the nest cannot be kicked again before the night has ended

### Requirement: Held players are not a crab's prey
A land crab and a raid crab SHALL never go for, bite or rob a player who is out of play in a squad's hands: a captive (led, seated in the dinghy or aboard the boat) or a taken player. Such a player is not counted when a raider looks for its quarry or for the nearest player; the patrol, the gulls and the sharks keep their own rules. With exactly 1 player, a captive whose capture scene is still running loses no health and no food to crabs.

#### Scenario: Solo captive in a raid
- **GIVEN** a 1-player raid, the player a captive carrying 2 coconuts, one released raider 4 tiles away
- **WHEN** 60 s pass
- **THEN** the player is at 100 health with 2 coconuts and the raider never bit

#### Scenario: A free teammate is still prey
- **GIVEN** a 2-player raid with one captive and one free player carrying food
- **WHEN** the wave is released
- **THEN** the raiders dealt to the captive go for the free player

### Requirement: Leash and give-up
A creature's data SHALL be able to give it a leash (`leash_tiles`), a give-up tell time (`give_up_s`) and a rest (`give_up_rest_s`); a creature without them behaves as before. A creature that chases a player SHALL give the chase up when it is farther than its leash from where that chase began, or when the player stands on ground its domains never enter: water (or swimming) for a land creature, a cell outside its water grid for a water creature. Giving up, it SHALL stop for `give_up_s` in a state named `GIVE_UP`, then go home, then rest `give_up_rest_s` before it may chase again. It SHALL not hit anyone while it gives up. All of it runs on the host. No rule here needs a second player.
- The raid crab's march is a chase once its player is within its sight radius; its home is the nest, and after its rest it goes out again while the raid lasts. A fire's light and a beached raft still hold it at their edge without a give-up.
- A land crab chases only after one of its pinches lands, a player strikes it or its kind calls it; its home is where the chase began; a fire's light over the player also ends the chase. Its pinch cap is unchanged.
- The reef shark gives up a living swimmer who reached the shore margin or the sand, or who drew it past its leash, then patrols again.

#### Scenario: Solo outruns a land crab's leash
- **GIVEN** one offline player pinched once by a land crab whose leash is 6 tiles
- **WHEN** the player moves 20 tiles down the beach
- **THEN** the crab chases, never gets more than about 6 tiles from where the chase began, enters `GIVE_UP` for 1 s without moving, walks back, and the player's health is still 95

#### Scenario: Solo steps into the water in front of a raider
- **GIVEN** one offline player carrying food on the beach with a released raid crab 7 tiles away, chasing
- **WHEN** the player steps into the shallows
- **THEN** the raider enters `GIVE_UP`, then goes back to its nest without entering the water, rests there, is not removed from the raid, and marches again once rested if the player is back on the sand

#### Scenario: Solo swimmer reaches the sand
- **GIVEN** one offline swimmer a reef shark circles
- **WHEN** the swimmer is on the beach
- **THEN** the shark enters `GIVE_UP`, and after its tell time it patrols; the swimmer is unharmed

#### Scenario: A creature with no leash in its file
- **GIVEN** a land crab whose data has `leash_tiles` 0
- **WHEN** it pinches one offline player who then walks away
- **THEN** it never chases and never enters `GIVE_UP`

### Requirement: Pack call
A creature's data SHALL be able to give it a pack call (`pack_call_tiles`, `pack_call_max`). When such a creature is provoked into a chase (a land crab's pinch landing; a raid crab getting its player in sight), up to `pack_call_max` living creatures of the same kind within `pack_call_tiles`, nearest first, SHALL join the chase of the same player if their own state allows it (not fleeing, carrying, resting or done with players). A creature that joined does not call again while it is after that player. A lone player meets the same rule: the pack is creatures, not players.

#### Scenario: Two of three answer
- **GIVEN** one offline player, a land crab next to them, three more land crabs within 5 tiles and one 12 tiles away, with a pack call of 5 tiles and at most 2
- **WHEN** the first crab's pinch lands
- **THEN** the pinching crab and the two nearest of the three chase the player; the third and the far one do not

#### Scenario: Raiders turn on the caller's player
- **GIVEN** one offline player and two released raid crabs 3 tiles apart
- **WHEN** one gets the player in sight
- **THEN** the other's quarry is that player

### Requirement: Hit windup state
Every creature SHALL carry a `windup` number from 0 (no hit coming) to 1 (the hit lands), written only by the host and synced to clients with the creature's position and state. A machine that hits SHALL raise it through the last `windup_s` seconds before each hit (the whole attack cooldown when `windup_s` is 0) and clear it when the hit lands or is called off: the raid crab's and the land crab's pinch during their attack cooldown, the reef shark through the end of a circle whose swimmer qualifies for a strike, and the crossing's shark through the last `windup_s` before its pass. Writing it SHALL not change when or whether a hit lands. A client that writes its own copy changes nothing on the host.

#### Scenario: Solo crab pinch
- **GIVEN** one offline player next to a land crab with a 1 s cooldown and a 0.6 s windup
- **WHEN** 0.3 s, 0.7 s and 1.0 s have passed
- **THEN** `windup` is 0, then about 0.5, and at 1.0 s the pinch lands for 5 and `windup` falls back

#### Scenario: Shark that will not strike
- **GIVEN** one offline swimmer who neither bleeds nor is tired, circled by a reef shark
- **WHEN** the circle ends
- **THEN** `windup` was 0 throughout

#### Scenario: Crossing pass
- **GIVEN** one offline rider and a shark pass at 20 s
- **WHEN** the crossing runs to 19.9 s
- **THEN** the warned shark's `windup` is 0 until 19 s and above 0.85 at 19.9 s, and the vessel is still whole

#### Scenario: A client sees the host's windup
- **GIVEN** a host and a client and a raid crab
- **WHEN** the host's crab has `windup` 0.6
- **THEN** the client's copy has 0.6; a value the client writes itself never reaches the host

### Requirement: The hutía
The hutía SHALL be a creature file with the PASSIVE_FLEE behavior and no damage. It stays where it is until it notices a living player within its sight radius (one and a half times that for a running player); a crouching, crawling or diving player is never noticed. It then flees straight away from the nearest noticed player, on dry land only, at its own speed (faster than a walk, slower than a run). Drawn its leash from where the flight began, or with no step left to take, it cowers where it stands for its `retreat_time_s`, then may flee again. Its interaction is the catch: a hold of `interact_hold_s` in reach, or a press with a tool whose capability the tool verb table lists for the kind `catch` (the cast net, the snare), which wears the tool once. A catch pays its `loot` to the catcher and removes it. Solo: one offline player catches it by crouching up to it, by running it to its leash, or with the net; cornering on open sand, which takes two, is never required.

#### Scenario: Solo walker and solo croucher
- **GIVEN** a hutía and one offline player 3 tiles from it
- **WHEN** the player crouches for 1 s, then stands
- **THEN** it does not move while they crouch, and bolts away from them, staying on land, once they stand

#### Scenario: Solo runs it down
- **GIVEN** one offline player running two tiles behind a hutía
- **WHEN** it has run its leash
- **THEN** it cowers and stays put; a completed hold beside it gives the player 1 raw hutía and it is gone

#### Scenario: Cornered against the water
- **GIVEN** a hutía in a corner of sand with water on two sides and one offline player walking at it
- **WHEN** it has no step left
- **THEN** it cowers in the corner and never enters the water

#### Scenario: The net
- **GIVEN** one offline player crouched beside a hutía with the cast net in hand
- **WHEN** they read the prompt
- **THEN** it says "Enredar" and takes no hold

### Requirement: Tangled
A creature the host has tangled SHALL do nothing for the seconds it was given: it does not move, wind up, bite, steal, stir or wake, and its wind-up shows 0. When the time is up it carries on from the state it was in. Tangling a creature again never shortens the time it has left. Whether a creature is tangled SHALL reach every peer, which draws a net over it; the drawing changes nothing. Solo: one offline player's throw tangles by the same rule.

#### Scenario: A tangled crab waits
- **GIVEN** a raid crab tangled for 8 s next to a player
- **WHEN** 7.5 s pass
- **THEN** it has not moved or bitten; 1 s later it is free and its brain runs again

#### Scenario: A client sees the net
- **GIVEN** a host and a client looking at a crab
- **WHEN** the host tangles it
- **THEN** the client's copy of the crab is tangled

### Requirement: Raid crabs and lamp light
While `threat_tuning.tres` says `lights_hold_raiders`, a lit light with a crab radius (a chismosa or torch in hand or set down, a burning flare) SHALL hold the night raid's crabs as a lit fire's light does: no raider steps into the radius or deeper into it, a raider that finds itself inside leaves, food lying within the radius plus 1.5 tiles is not taken, and a player inside it is sheltered. With `lights_hold_raiders` false the raid ignores lamps. A lone player with a lamp is as safe as one by a fire.

#### Scenario: Solo holds a lamp through a raid
- **GIVEN** one offline player carrying 2 coconuts, standing in a chismosa's light, and one released raider 13 tiles away
- **WHEN** 50 s pass
- **THEN** the raider was never closer to the lamp than 3 tiles, and the player was neither bitten nor robbed

#### Scenario: The data switch
- **GIVEN** the same with `lights_hold_raiders` false
- **WHEN** 30 s pass
- **THEN** the player has been bitten

### Requirement: Stirred in steps
A creature's data SHALL be able to give it stir rules (`stir`): a radius, a gain per second for a player walking, running or swimming inside it that falls to nothing at the radius, a gain for a noise on the world's bus that reaches it, and a drain. The gain of a player who moves SHALL be multiplied by how much noise that player makes (NOISE_RADIUS, the Ex-militar's half). A creature without them is stirred by nothing. The host SHALL keep one meter per such creature, filled only by players it sees moving (a crouch, a crawl, a float, a dive and standing still add nothing) and never by anything a client reports, and SHALL sync the step the meter stands at (calm, rustle, alert, swarm), which every peer draws on the creature. A brain MAY put its creature past stirring: the crab nest is stirred only while quiet.

#### Scenario: Solo runs beside the crab nest
- **GIVEN** one offline player beside a quiet crab nest by day
- **WHEN** they run back and forth one tile from it
- **THEN** the nest shows rustle, then alert, then swarm, in that order, within 6 s

#### Scenario: Solo crouches past
- **GIVEN** one offline player one tile from a quiet crab nest
- **WHEN** they move crouched beside it for 20 s
- **THEN** its meter is still 0 and nothing comes out

#### Scenario: Solo walks straight past
- **GIVEN** one offline player walking a straight line that passes one tile from the nest
- **WHEN** they have passed
- **THEN** the nest never got past rustle and nothing came out

#### Scenario: Left alone it settles
- **GIVEN** a crab nest that one offline player ran past until it rustled
- **WHEN** the player stands still for 6 s
- **THEN** the nest is calm again

#### Scenario: A kicked-in nest
- **GIVEN** a crab nest one offline player has just kicked in
- **WHEN** they run beside it for 4 s
- **THEN** it stays calm and nothing comes out

#### Scenario: Noise during a swarm is not saved up
- **GIVEN** one offline player who set off a crab nest and struck the crabs beside it
- **WHEN** they walk away and the swarm ends
- **THEN** the meter starts again from 0 and the nest does not swarm again

#### Scenario: Solo, the Ex-militar's steps
- **GIVEN** one offline Ex-militar and, in another run, one offline Pescador, each beside a gull colony, a crab nest and a tied dog
- **WHEN** they run back and forth one tile from it
- **THEN** it takes the Ex-militar at least twice as long to set it off

### Requirement: A swarm calls creatures or draws the patrol
At a full meter a stirred creature SHALL swarm for its data's `swarm_s`: it brings `swarm_count` creatures of `swarm_creature_id` out beside it, going for whoever stirred it, and raises a noise of `swarm_noise_tiles` on the world's bus, which a patrol boat answers by its own noise rule. Raiders it called SHALL be called home when the swarm ends and removed once home. A swarm's noise SHALL NOT stir another creature. Solo: every part works with one offline player; nothing here asks for a teammate.

#### Scenario: Solo brings the nest's crabs out
- **GIVEN** one offline player who ran beside a crab nest until it swarmed
- **WHEN** the swarm starts
- **THEN** two raid crabs are out, released, going for that player, with the nest as their home; after the swarm's time they walk home and are removed

#### Scenario: Solo sets a gull colony off
- **GIVEN** one offline player running beside a gull colony
- **WHEN** it swarms
- **THEN** one noise of 12 tiles is raised at the colony, at least as wide as the radius at which the patrol boat answers a noise, and two gulls are up; a second swarm does not add gulls beyond two

#### Scenario: The fisherman's dog and a horn
- **GIVEN** a tied fisherman's dog and one offline player far from it
- **WHEN** a noise of 6 tiles is made two tiles from the dog
- **THEN** the dog barks (its swarm noise goes out) and calls nothing; another dog's bark beside it does not set it off

### Requirement: Posts rolled per island
The host SHALL place the creatures of `creature_posts.tres` on an island after it is built, each row rolled once from a stream seeded with the run seed and the island's layout id, on a free cell of the row's terrain, at least the row's distance from the landing (walked on land, straight for a row that posts in the water round a POI) and clear of everything that stands on the island. No row places anything on the first island of a run. The island generator and its layout hash are unchanged.

#### Scenario: One run, one answer
- **GIVEN** the sandbar as the third island of a run
- **WHEN** its posts are rolled twice for the same run seed
- **THEN** both rolls give the same creatures on the same cells; over 40 run seeds each of the gull colony, the fisherman's dog and the stray dog is there for some and not for all

#### Scenario: The first island
- **GIVEN** the first island of any run
- **WHEN** its posts are rolled
- **THEN** there are none

### Requirement: The stray follows whoever feeds it
The stray dog SHALL be a creature file with the STRAY_FOLLOW behavior and no damage, run by the host. Unfed, it keeps to the spot it was placed at and offers nothing to a player with no food in hand. A living player with food in hand (its `ITEM_FED` counter) is offered the feeding verb; the press uses one unit up and the dog follows that player for the counter's `duration_s`, on dry land only: it waits at the waterline and never boards a raft, so it stays on its island. A later feeding by anyone makes that player its owner. When the meal's time is up it is hungry for its `retreat_time_s`, shown on every peer, and still follows; fed in that time it stays, otherwise it leaves its owner, walks back to its spot and is a stray that can be fed again. Solo: one offline player feeds and keeps it alone; nothing here asks for a teammate.

#### Scenario: Solo feeds it and walks off
- **GIVEN** one offline player beside the stray with one coconut in hand
- **WHEN** they press, then walk 13 tiles down the beach, then swim out
- **THEN** the coconut is gone, the dog follows and is within about 2 tiles 5 s later, and it does not enter the water

#### Scenario: Solo lets it go hungry
- **GIVEN** a fed stray following one offline player
- **WHEN** the meal's time passes, they feed it again, and then a meal's time and its hungry time pass with no food
- **THEN** it showed hungry and kept following, stayed after the second meal, then left and went back to its spot; fed there once more, it follows again

#### Scenario: Nothing to give
- **GIVEN** one offline player beside the stray with empty hands, then with rope in hand, then with a coconut in hand
- **WHEN** the prompt is asked each time
- **THEN** only the coconut offers the feeding verb

### Requirement: It barks before the threat, and the bark is heard
While it follows, the stray SHALL bark when an awake creature whose data has a `scare_radius_tiles` is within that radius plus the dog's `hearing_radius_tiles` of it, so the bark comes before ambient wildlife scatters from the same threat. A water-only creature that is no patrol is barked at only while the owner is in the water. A bark stops the dog for its `windup_s`, turns it to the threat, adds one to its synced bark count (every peer draws the bark on that side) and raises a noise of `emitted_noise_radius_tiles` on the world's bus with the source `bark`, which a patrol boat answers by its own noise rule. Barks are at least `attack_cooldown_s` apart and go on while a threat stays in range. An unfed stray never barks.

#### Scenario: Solo is warned of a raider
- **GIVEN** a fed stray beside one offline player and a raid crab 9 tiles away, outside the 7 tiles at which wildlife scatters from it
- **WHEN** 0.2 s pass
- **THEN** the dog has barked once, faces the crab, its bark count is 1, and one noise of 12 tiles with the source `bark` is on the bus; 7 s later it has still barked once, and 2 s after that, twice

#### Scenario: The bark and the boat
- **GIVEN** the stray's bark radius and the patrol boat's noise rule
- **WHEN** a boat is 1 tile inside that radius, and 1 tile outside
- **THEN** the first hears the bark and the second does not; and the distance at which the dog first barks at a boat is greater than the bark's radius

#### Scenario: Quiet cases
- **GIVEN** a fed stray and its owner on the sand
- **WHEN** a reef shark circles offshore, or a sleeping raid crab lies 5 tiles away
- **THEN** it does not bark

#### Scenario: An unfed stray
- **GIVEN** a stray nobody fed and a raid crab 4 tiles from it
- **WHEN** 6 s pass
- **THEN** it has not barked and no noise is on the bus

### Requirement: Fed from the hand
A creature's `ITEM_FED` counters SHALL name what it takes, by item id or item tag. For a player whose item in hand a creature takes, the creature's prompt SHALL be the feeding verb and a press SHALL hand one unit over, on the host, within the counter's radius; for any other player the creature offers its own verb as before. A creature that is asleep takes nothing. A creature that moves and whose counter answers with SLEEP SHALL take the item itself from the first living player who comes within the counter's radius with it in hand.

#### Scenario: Solo baits the crab nest
- **GIVEN** one offline player beside a quiet crab nest with 2 sleepy baits, one in hand
- **WHEN** they read the prompt and press
- **THEN** the prompt named the bait and not the kick, the press took no hold, the nest is asleep and not kicked in, and 1 bait is left; a second press on the sleeping nest takes no bait

#### Scenario: Solo swimmer with bait in hand
- **GIVEN** one offline bleeding swimmer floating 2 tiles from a reef shark with sleepy bait in hand
- **WHEN** 0.2 s pass
- **THEN** the shark is asleep and the bait is gone; for the next 8 s the shark does not move and the swimmer loses no health

#### Scenario: The unit in hand goes
- **GIVEN** one offline player with a fresh fish in one slot and a nearly spoiled one in hand
- **WHEN** they feed the stray
- **THEN** the one in hand is used up and the fresh one stays

### Requirement: Sleep that shortens
A SLEEP counter SHALL put its creature to sleep for the counter's `duration_s`; each later sleep of the same creature SHALL last the data's `sleep_repeat_factor` of the one before, never less than `sleep_min_s`. While asleep the creature's brain does not run, it is drawn asleep on every peer, and a crab nest's night raid does not start: the wait goes on when it wakes. Solo: it works with one offline player; nothing here asks for a teammate.

#### Scenario: The second sleep
- **GIVEN** a crab nest one offline player put to sleep for 240 s, awake again
- **WHEN** they bait it again
- **THEN** it sleeps 144 s; the fiftieth sleep would last its floor of 30 s

#### Scenario: The raid waits
- **GIVEN** a sleeping crab nest whose night raid is 1 s from its warning
- **WHEN** 5 s pass
- **THEN** no warning has started and the raid is still 1 s from it

### Requirement: Noise wakes a sleeper
A sleeper with stir rules SHALL keep its stir meter running and SHALL wake when the meter reaches the alert step; it never swarms while asleep, and wakes at alert, not past it. Besides that only a blow wakes it ("Struck"), or its time running out.

#### Scenario: Solo walks, then runs, beside a sleeping nest
- **GIVEN** one offline player beside a sleeping crab nest
- **WHEN** they walk beside it for 2 s, then run beside it
- **THEN** it sleeps through the walk, wakes within 3 s of running, and has not swarmed

#### Scenario: A horn beside a sleeping dog
- **GIVEN** a sleeping fisherman's dog
- **WHEN** a noise of 6 tiles is made one tile from it
- **THEN** it is awake, and it has not barked yet

#### Scenario: Floating past a sleeping shark
- **GIVEN** a sleeping reef shark and one offline swimmer 2 tiles from it
- **WHEN** the swimmer floats for 8 s, then swims in place
- **THEN** the shark sleeps through the floating and wakes within 6 s of the swimming

### Requirement: What a note in use shows
A note in use SHALL draw, on its owner's screen only and changing nothing in the simulation: for every kind whose note marks its creatures (the crab, the red crab, the reef shark, the skinny dog, the border guard and more), a small mark over each creature of that kind while its synced state is one the note names (the crab about to pinch or chasing, the red crabs gathering, the shark investigating or circling, the dog hungry, the guard heading for a point); for the patrol boat, a mark on the beach cell its squad rows to, from the moment the dinghy is lowered until it lands. A note not in use, and a kind whose note gives no perk, SHALL draw nothing. The marks read only state every peer already holds, so a client's marks need nothing from the host, and one offline player sees the same.

#### Scenario: Solo, the guard is marked when he heads for a point
- **GIVEN** exactly one offline player with the border guard's note in use
- **WHEN** a guard's state becomes POINT_SEARCH
- **THEN** a mark shows over him; it is gone when he walks his round again, and never shows with the note out of use

#### Scenario: The landing beach
- **GIVEN** a player with the patrol boat's note in use
- **WHEN** the boat's squad starts rowing in to cell (4, 5)
- **THEN** that cell is marked on their screen until the squad is ashore

### Requirement: Navigation follows the tide
On the host, the island's navigation grids SHALL follow every tide change: a band cell is weight 1 on the land grid, open on the dry grid and solid on every water grid at low tide, and weight 2, solid on the dry grid and open on the water grids (by their margin) at high tide; a chamber cell is rock at low tide and deep water (solid on the land grid) at high tide. A grid built after a turn reads the tide as it stands. The distance to land stays as the island was generated. A creature left on a cell its domains cannot use (land creatures need dry ground, and shallows only if they also wade; water creatures need water of their depth; air creatures are never stranded, and a drift trap lies where the sea leaves it: "Drift trap on the sand") is put on the nearest cell it can use within 8 tiles and plans its path again. Clients run no creatures and are sent nothing.

#### Scenario: The dry grid at each tide
- **GIVEN** the sandbar's grids bound to its tide at high tide
- **WHEN** the tide turns low and then high again
- **THEN** a band cell is solid on the dry grid, then open with a 2-cell path from the beach beside it, then solid again; and a water grid first built at low tide has the cell solid

#### Scenario: Nobody is left stuck
- **GIVEN** the sandbar with its creatures, every one moved onto an uncovered band cell
- **WHEN** the tide turns high
- **THEN** every creature stands on a cell its domains can use, and only the stranded ones were moved

#### Scenario: Somewhere to go
- **GIVEN** every band cell of the sandbar
- **WHEN** the nearest usable cell is asked for a fish at low tide and for a land creature at high tide
- **THEN** each has one within 8 tiles

### Requirement: Landing grace
A night raid's warning SHALL NOT start sooner than `landing_grace_s` (150 s, `threat_tuning.tres`) after the island was set up for the party. When night falls, or when the island is set up during a raid phase, the wait before the warning SHALL be the longer of the delay rolled from the run's raid stream (island-threats "Night raid") and what is left of the grace. The roll SHALL still be drawn, so a seed's later raids are unchanged. An island set up again after a capture counts its grace anew. A grace of 0 leaves the rolled delay alone. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo night landing
- **GIVEN** a 1-player run, offline, whose player lands on island 2 at night
- **WHEN** 149 s pass, then 1.5 s more
- **THEN** no warning has started after the 149 s, and the warning has started after the rest

#### Scenario: Long on the island
- **GIVEN** a party that has been on the island 200 s
- **WHEN** night falls
- **THEN** the wait before the warning is the rolled 20 to 60 s

#### Scenario: Part of the grace left
- **GIVEN** a party that has been on the island 120 s
- **WHEN** night falls
- **THEN** the wait before the warning is at least 30 s and at most 60 s

### Requirement: Shore soldiers outpace a runner
A shore soldier chasing a player SHALL move at `soldier_chase_tiles_s` (6.5), faster than a run (6), straight at them while the line between them is ground it can stand on, and along a path otherwise. Running over open ground SHALL NOT break the chase. It captures after `capture_touch_s` (1 s) of unbroken touch within `capture_touch_tiles` (1). The numbers are in `patrol_boat.tres`. With exactly 1 player the same holds.

#### Scenario: Solo, running in the open
- **GIVEN** a run with exactly 1 player, offline, by day, and a soldier that has spotted them from 3 tiles behind on open sand
- **WHEN** the player runs straight away for 5 s
- **THEN** their lead is about 2 tiles after 2 s, the soldier never leaves its chase, and the player is a captive at about 5 s

#### Scenario: The touch
- **GIVEN** a soldier chasing a player half a tile away
- **WHEN** they stay within 1 tile for 1 s
- **THEN** the player is captured, and a touch broken after 0.5 s starts again from 0

### Requirement: Shore soldier sight lengths
A shore soldier's cone SHALL be `soldier_day_sight_tiles` (8) long and 120° wide by day, and `soldier_night_sight_tiles` (6) long and 60° wide in the phases its boat's searchlight is on. A chase by sight holds while the player is not hidden and within that length of the soldier, whatever its facing. These lengths replace the 6 and 5 tiles of guardacostas-capture. One player is seen by the same rule.

#### Scenario: By day
- **GIVEN** a soldier facing a player who stands in the open by day
- **WHEN** the player is 8 tiles ahead, and another time 8.1 tiles
- **THEN** the first is seen and the second is not

#### Scenario: At night
- **GIVEN** a soldier facing a player in the open at night
- **WHEN** the player stands 7 tiles ahead for 3 s, then 6 tiles ahead for 2 s
- **THEN** their spot meter stays at 0 at 7 tiles, and at 6 tiles they are spotted and chased

### Requirement: Breaking a shore soldier's sight
A chase by sight SHALL break only when the player is hidden, the weather disables sight, or they are past the soldier's sight length. The soldier then searches where it last saw them and finds any hidden player within `point_search_tiles` (3) of that place; a found player's hiding does not hide them from it while they stay within that distance. A player farther away when the search ends SHALL NOT be found by it, though one on land within 10 tiles may be tracked ("A shore soldier reads a lost player's tracks"). With exactly 1 player the same holds.

#### Scenario: Solo, hides and moves on
- **GIVEN** a run with exactly 1 player, offline, chased by a soldier 3 tiles behind
- **WHEN** the player crouches in scrub, then runs on to other scrub more than 10 tiles from there and crouches again before the soldier has searched the first place
- **THEN** the chase breaks at the first crouch, the soldier searches that place for 3 s, finds nobody, and the player is not captured

#### Scenario: Hides and stays
- **GIVEN** a lone player who hid from a chasing soldier and is still hidden 2.5 tiles from where it lost them
- **WHEN** the soldier finishes its search of that place
- **THEN** it finds them and chases them, and their hiding there does not break that chase

### Requirement: Landing grace before a squad
On an island reached by a crossing, for the first `landing_squad_grace_s` seconds after its creatures start (60 for the patrol boat), a sight, water or noise alert SHALL land no squad; the boat still locks and searches with its light. Smoke SHALL land a squad at any time. The first island of a run has no grace. A lone player gets the same grace as a party.

#### Scenario: A lone player seen as they wade ashore
- **GIVEN** a run with exactly 1 player, offline, who has just landed on an island reached by a crossing
- **WHEN** the patrol boat sees them on land within the first 60 seconds
- **THEN** no squad is put ashore, and a sighting after those 60 seconds lands one

#### Scenario: Smoke ignores the grace
- **GIVEN** a party that landed less than 60 seconds ago
- **WHEN** the boat sees the smoke of their fire
- **THEN** it puts a squad ashore

#### Scenario: The first island has none
- **GIVEN** a run on its first island
- **WHEN** the boat sees a player on land at any time
- **THEN** it puts a squad ashore as before

### Requirement: A cut bleeds
When a player's weapon hit lands on a creature that lives, each status-applying hit effect whose status has a creature rate in the combat tuning SHALL cut the creature for the effect's time at that rate. A new cut SHALL keep the longer time and the stronger rate, never their sum. Other hit effects SHALL do nothing to a creature. Solo: one offline player's cut follows the same rules.

#### Scenario: The bottle's cut bleeds the moray
- **GIVEN** one offline player holding a broken bottle next to a moray with 20 health that is after them
- **WHEN** the player's swing lands
- **THEN** the moray has 12 health, bleeds, and 5 s later has 7

#### Scenario: A new cut keeps the longer time
- **GIVEN** a moray cut 6 s ago by a broken bottle
- **WHEN** a second bottle hit lands on it
- **THEN** it bleeds 10 s more at 1 health a second, not 2

#### Scenario: A knife leaves no cut
- **GIVEN** one offline player holding a knife next to a moray that is after them
- **WHEN** the player's swing lands
- **THEN** the moray does not bleed

### Requirement: Bleeding drains and kills like a blow
A cut creature SHALL lose health every second of its cut while it is asleep, tangled, fleeing or a boss, without turning on anyone again and without a hit flash. At no health left it SHALL die as from a blow: its loot and what it stole land where it is, the run counts the kill and every peer sees the puff.

#### Scenario: Bleeding runs under a net
- **GIVEN** a moray with 20 health, cut for 10 s at 1 a second, tangled in a net
- **WHEN** 1 s passes
- **THEN** it has 19 health

#### Scenario: Bleeding kills
- **GIVEN** a moray with 5 health left and a cut
- **WHEN** 5 s pass
- **THEN** it dies, its loot lies where it was and the run's record counts one moray killed

### Requirement: Every peer sees the drip
Every peer SHALL draw a bleeding creature dripping red from the synced bleeding state alone, and stop drawing it when the cut ends. Drawing never changes the simulation.

#### Scenario: A client sees a cut drip
- **GIVEN** a host and a client, and a moray the client's player cuts with a bottle
- **WHEN** the cut lands
- **THEN** the client's moray is drawn bleeding until the cut's time is up, then not

### Requirement: Posts round a POI
A creature post rule SHALL be able to name the chains it stands on (none: any), roll a count of posts per island (default 1) and stand its posts within some tiles of a named POI's cell; an island without that POI gets none of its posts. Rules roll in table order, every rule on every island, and a rule of several posts draws its count and all its spots every time, so a new rule at the end moves no other island's posts. The rocky key stands 3–4 gull colonies on rock or cliff within 6 tiles of its bird colony. With exactly 1 player nothing differs.

#### Scenario: The colony is guarded
- **GIVEN** island 4 of `rock_colony` built for a 1-player run, offline, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** its creature posts are placed
- **THEN** 3 or 4 gull colonies stand on rock or cliff within 6 tiles of the bird colony, at least 2 tiles from each other and off the colony's cell, and every other rule's posts on that island are the ones it stands when the rocky key's rule does not apply

### Requirement: The scorpion under the stone
The scorpion (`alacran`, `docs/BESTIARY.md` row 33) SHALL be a static hazard that hides: it never moves, and while hidden it is drawn as a loose stone (the tip of its tail shows at the stone's edge for a moment every few seconds). A player on foot (not swimming, not dead) who steps within its reach is stung: 15 damage and 30 energy lost at once (the bestiary's "15 dmg + energy −30"). Tire sandals do not stop it, and neither does crouching. On a sting the scorpion comes out, drawn with its tail up, for 15 s, during which it does not sting the same player again; then it hides under its stone again and may sting anyone who steps on it. A blow that leaves it alive also brings it out for 15 s: a fist, which strikes a creature that is after nobody three times as hard (9 of its 10 health); at no health left it breaks like any creature, so the second fist breaks it and any blade breaks it at once. The host runs it and every peer draws it hidden or out from its synced state. It stands only round the quarry (island-generation "The quarry"): four to six on rock within 5 tiles of the quarry, at least 4 tiles walked from the landing and clear of one another; the posts are rolled after every other post rule, so no other island's posts move. Its sting is the bestiary's; its "in boots left out" is not built (the game has no boots taken off). Solo alternative: none needed; a lone player strikes the stones before stepping among them, or walks round them.

#### Scenario: Solo, a sting from a stone
- **GIVEN** exactly one offline player on the quarry, barefoot, beside a hidden scorpion
- **WHEN** they step on it
- **THEN** they lose 15 health and 30 energy, and the scorpion is drawn out with its tail up
- **WHEN** they stay on it for 10 s
- **THEN** they are not stung again; 15 s after the sting it is drawn as a stone again

#### Scenario: Sandals do not help
- **GIVEN** a player wearing tire sandals
- **WHEN** they step on a hidden scorpion
- **THEN** they are stung as a barefoot player is

#### Scenario: Solo, two fists
- **GIVEN** exactly one offline player standing a tile from a hidden scorpion
- **WHEN** they punch it once
- **THEN** it is drawn out and has 1 health left
- **WHEN** they punch it again
- **THEN** it breaks and is gone

#### Scenario: Only round the quarry
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a standard rocky key and for any other island
- **THEN** no scorpion stands on them, and the other rules' posts are where they were before the scorpion's rule was added

### Requirement: Shy prey with a blind side, a noon and a bite
A creature with the PASSIVE_FLEE behaviour SHALL read four more things from its file, each of which defaults to the hutía's ways:
- **It looks round.** With a look-round time, it faces left or right while it rests (idle or basking), and turns to face the other way after a time drawn between the two bounds. Its facing reaches every peer, so each sees which way it looks.
- **It has a blind side.** While it rests, a player behind it (on the far side of the way it faces) is noticed only within its rear share of its sight radius (one and a half times that for a running player). Once it flees or is at bay, it notices all round.
- **It has a noon.** With a midday share below 1, from 10:00 to 16:00 on the island's clock its sight radius, its speed and how often it looks round are scaled by that share, and it rests in the state BASK instead of IDLE.
- **It may see crouchers.** A creature that notices crouching notices a crouching, crawling or diving player as it does a walker. One that does not (the hutía) never notices them.
- **It may bite when cornered.** A creature of this behaviour with damage, once it has had no step left to take for its cornered time, turns at bay (state BAY) instead of cowering. At bay, it faces the nearest player it notices. While that player is within its attack reach and on their feet, it winds up for its windup time, drawn as the creature tell, and bites for its damage, health only, with its id as the cause. It then rests its attack cooldown before it can wind up again. A player who steps out of reach drops the windup. When it is not winding up and a step away from the player it flees opens, it flees again. When it notices nobody, it rests again. Tired at its leash, it cowers and does not bite, as before.
- **A blow makes it look.** A blow that leaves it alive makes it notice the player who struck it, whatever the side or the hour, for its retreat time.

A creature with none of these set behaves exactly as the hutía did before.

#### Scenario: The hutía keeps its ways
- **GIVEN** the shipped hutía, one offline player crouching 3 tiles behind it at noon, and later the same hutía cornered against the water by a walker
- **WHEN** the creatures run
- **THEN** it does not notice the croucher, never enters BASK or BAY, cowers in the corner and never harms anyone

### Requirement: The iguana
The iguana (`iguana`, `docs/BESTIARY.md` row 27) SHALL be a land creature of the PASSIVE_FLEE behaviour and passive disposition: 10 health, 8 damage, a reach of 1 tile, a 0.5 s windup and a 1.5 s cooldown. Its sight is 5 tiles in front and just under a third (0.3175) of that behind it, it looks round every 4–8 s, and at noon it has half its sight, half its speed and half as many glances. It notices crouching players. Its speed is 5 tiles a second, faster than a walk and slower than a run, with a leash of 9 tiles and 3 s of cowering when tired. Its catch is a 1 s hold in reach, or a press with the cast net or the snare in hand. Caught or killed, it gives 1 raw iguana. A walking player can get within reach of the catch unnoticed only from behind it at noon: from behind at any other hour, or from in front or the side at noon, it notices them first. The bestiary's "passive by day" is its disposition: it never attacks a player who has not cornered it, by day or by night. Solo: one offline player catches it from behind at noon, or runs it to its leash at noon and catches it while it cowers, or takes the bite and catches it at bay. None needs a second player.

#### Scenario: Solo, from behind at noon
- **GIVEN** an iguana resting at noon and facing east, and one offline player walking up to it from the west
- **WHEN** the player stands 0.8 tiles behind it and holds the catch for 1 s
- **THEN** it has not moved, the player holds 1 raw iguana and it is gone

#### Scenario: Solo, from behind before noon
- **GIVEN** the same iguana and player at 08:00
- **WHEN** the player walks up behind it
- **THEN** it bolts while they are still more than 1.2 tiles away, beyond their reach

#### Scenario: Solo, from in front at noon
- **GIVEN** an iguana basking at noon and facing east, and one offline player walking at it from the east
- **WHEN** the player comes within 2.5 tiles
- **THEN** it bolts at half its speed, slower than a walk

#### Scenario: Solo, crouching does not fool it
- **GIVEN** an iguana resting at 08:00 and facing east, and one offline player crouching 4 tiles east of it
- **WHEN** the creatures run for 1 s
- **THEN** it bolts away from them

#### Scenario: Solo, cornered, it bites
- **GIVEN** an iguana in a corner of land with water on two sides, and one offline player walking at it until they stand within a tile of it
- **WHEN** the creatures run for 3 s
- **THEN** it is at bay facing the player, it has bitten them twice for 8 health each (16 in all) with the cause `iguana`, and it never entered the water

#### Scenario: Solo, tired, it does not bite
- **GIVEN** one offline player running two tiles behind an iguana at noon on open ground
- **WHEN** it has run its leash and the player steps beside it
- **THEN** it cowers, does not bite, and a completed hold catches it

#### Scenario: A blow from behind
- **GIVEN** an iguana basking at noon, and one offline player 0.8 tiles behind it with a fist that leaves it alive
- **WHEN** they strike it
- **THEN** it flees away from them

### Requirement: Iguanas on the rocky key and the storm key
A creature post rule SHALL stand 2 or 3 iguanas on every island generated from `rock_colony` (standard or quarry) or `storm_family`. Each stands on rock, dune or scrub, at least 6 tiles walked from the landing and more than 3 tiles from anything else that stands there and from each other. The rule comes after every other post rule, so no other island's posts move. With exactly 1 player nothing differs.

#### Scenario: Two keys, iguanas on both
- **GIVEN** island 4 of `rock_colony` and island 5 of `storm_family`, each built for a 1-player run, offline, for each of run seeds 1, 2, 3, 7, 14 and 40
- **WHEN** their creature posts are placed
- **THEN** each island stands 2 or 3 iguanas on rock, dune or scrub, at least 6 tiles walked from the landing, and every other post on those islands is the one it stands when the iguana rule is left out; no reef, lighthouse or mangrove island stands an iguana

### Requirement: The feral dog
The feral dog (`perro_jibaro`, `docs/BESTIARY.md` row 28) SHALL be a land creature of a pack machine: 15 health, a 6-health bite (cause `perro_jibaro`, health only) within 0.8 tiles, 5 tiles a second (a dart runs 1.6 times that), a sight of 8 tiles, a 0.6 s crouch before each dart, 1.5 s backing off after a bite, 2–3.5 s between the pack's darts and a leash of 20 tiles. It drops nothing of its own; meat it holds falls where it dies.

#### Scenario: Solo, a dog is killed
- **GIVEN** one offline player with a knife beside a feral dog holding a raw fish it took
- **WHEN** the player strikes it twice
- **THEN** it is dead, the run counts one `perro_jibaro` kill, and the raw fish lies where it died with nothing else

#### Scenario: Faster than a walk, slower than a run
- **GIVEN** the shipped feral dog
- **WHEN** its speed is compared with a player's walk and run
- **THEN** it is faster than the walk (4 tiles a second) and slower than the run (6), and its dart is faster than the run

### Requirement: The den by day
By day, and at dusk and dawn, each feral dog SHALL lie at its den, the cell it was posted on. A player within 5 tiles of its den is growled at: the dog stands, faces them and growls while they stay. A player within 2.5 tiles of its den is driven off: that dog and the dogs it calls hunt them as at night until the player is more than 5 tiles from the den, then go back to it. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, growled at
- **GIVEN** a feral dog at its den at 09:00 and one offline player 4 tiles from the den
- **WHEN** 1 s passes
- **THEN** the dog stands facing the player in the state GROWL and has not bitten them

#### Scenario: Solo, pressing the den
- **GIVEN** three feral dogs at their dens at 09:00 and one offline player who walks to within 2 tiles of one den and stands there
- **WHEN** 15 s pass
- **THEN** the player has been bitten at least once, never by two dogs within the same 0.6 s; once they walk 6 tiles from the den the dogs go back and lie down

#### Scenario: Solo, passing at a distance
- **GIVEN** a feral dog at its den at 09:00
- **WHEN** one offline player walks past 7 tiles from the den
- **THEN** the dog stays lying in the state DEN

### Requirement: The night hunt
From nightfall until dawn the feral dogs SHALL prowl within 16 tiles of their dens. A dog that sees an unsheltered player on their feet within 8 tiles hunts them and calls up to 4 dogs within 12 tiles. The hunters circle the player 3.5 tiles out; one at a time a dog crouches (the drawn tell), darts and bites, then backs off. After each dart no hunter crouches for 2–3.5 s. Of several players they hunt the one with the fewest teammates within 5 tiles. Solo: the lone player.

#### Scenario: Solo, one at a time
- **GIVEN** a night, four feral dogs at their dens and one offline player standing still 10 tiles from them on open ground
- **WHEN** 40 s pass
- **THEN** the dogs have found and circled the player, the player was bitten for 6 health each time, no two dogs were crouching or darting at once, and between two bites at least 2 s passed

#### Scenario: Solo, a walk does not outpace a dart
- **GIVEN** a night and one offline player walking across open ground while three feral dogs hunt them
- **WHEN** 20 s pass
- **THEN** at least one dart has bitten them

#### Scenario: Solo, a run does
- **GIVEN** the same hunt with the player running in a straight line on open ground with energy to spare
- **WHEN** 6 s pass
- **THEN** no dart has reached them

#### Scenario: The straggler
- **GIVEN** a night, three players standing together and a fourth 12 tiles away, all within 8 tiles of a prowling feral dog
- **WHEN** the dog finds them
- **THEN** it and the dogs it calls hunt the fourth

### Requirement: The pack's bite cap
A feral dog SHALL land at most 3 bites between one dawn and the next. After its third it goes back to its den and lies there until dawn, growling as it does by day but never biting. A meal or a hand-over is no bite. With exactly 1 player, offline, a full-health player who stands still in the open through a whole night among 5 dogs is not killed by them.

#### Scenario: Solo, a night among five
- **GIVEN** a night, five feral dogs and one offline player at full health standing still on open ground with no food
- **WHEN** the whole night passes
- **THEN** the player is alive, was bitten at most 15 times (at most 90 health), and every dog ends the night at its den

### Requirement: Shelter from the pack
A feral dog SHALL never step into water, into a lit fire's or a holding lamp's light, or onto a beached raft ("A beached raft is a refuge"), and leaves a light lit round it. A hunted player who stands in one of these ends the hunt: the dogs show the give-up tell, go to their dens and rest 30 s before they hunt again. A downed, captive or taken player is never hunted or bitten. Solo: a player in their last stand is left alone the same way.

#### Scenario: Solo, into the shallows
- **GIVEN** a night, one offline player hunted by three feral dogs 3 tiles from the shallows
- **WHEN** the player walks into the shallows and stays
- **THEN** within 2 s every hunter is in GIVE_UP or walking home, none entered the water, and the player is not bitten while they stay

#### Scenario: Solo, by a fire
- **GIVEN** a night and one offline player 2 tiles from a lit fire, with three feral dogs prowling 8 tiles away
- **WHEN** 60 s pass
- **THEN** no dog came within the fire's light and the player was not bitten

#### Scenario: Solo, downed
- **GIVEN** a night and one offline player who goes down while three feral dogs hunt them
- **WHEN** 20 s pass
- **THEN** no dog bites them again

#### Scenario: Solo, at the raft's far end
- **GIVEN** a night, one offline player with a raw fish standing on a beached raft at the end farthest from the cell she sails from, and a feral dog that hunts them
- **WHEN** 60 s pass
- **THEN** no dog came onto the raft, and the player is unhurt and keeps the fish

### Requirement: Meat draws the pack
A feral dog SHALL take meat (the MEAT tag) instead of a bite: a darting dog takes one unit of meat the player has in hand, a player within 1.5 tiles can hand it one, and a prowling dog fetches meat lying within its sight (by day within 5 tiles of its den), but not from a beached raft. It eats where it took it for 45 s; uncowed dogs within 12 tiles drop their hunt and lie round it. Solo: a lone player's meat works alike.

#### Scenario: Solo, the fish in hand
- **GIVEN** a night, one offline player with a raw fish in hand hunted by three feral dogs
- **WHEN** the next dog darts in
- **THEN** the player loses one raw fish and no health, that dog lies down eating, the other hunters walk over and lie round it, and none bites anyone for 45 s

#### Scenario: Solo, a stash in the dark
- **GIVEN** a night, a pick-up of 2 raw fish on the ground 6 tiles from a prowling feral dog and no fire
- **WHEN** 20 s pass
- **THEN** the pick-up holds 1 raw fish and the dog lies by it in FEAST

#### Scenario: Not meat
- **GIVEN** a night, one offline player with a coconut in hand hunted by a feral dog
- **WHEN** the dog darts in
- **THEN** it bites them and the coconut stays

### Requirement: A song calms a creature
A creature whose file has a SONG counter SHALL give that counter's response while it stands within a playing song's radius of the Músico who plays it, and for the counter's time after the song ends. A feral dog's response is CALM: it lies down facing the Músico, and does not hunt, crouch, bite or fetch meat. A lone Músico, offline, calms them with their own song.

#### Scenario: Solo, the Músico plays
- **GIVEN** a night and one offline Músico hunted by three feral dogs, with a song's threshold filled
- **WHEN** they play and the song starts
- **THEN** every dog within the song's 8 tiles lies down in CALM, none bites while the song lasts, and they stay calm 30 s after it ends

#### Scenario: Out of earshot
- **GIVEN** the same song and a fourth feral dog 12 tiles from the Músico
- **WHEN** the song plays
- **THEN** that dog is not calmed

### Requirement: A struck dog backs off
A feral dog that is struck and lives SHALL back off from its striker for 4 s without biting, and the dogs it calls turn on the striker unless they are sheltered. A blow while it crouches or darts cancels the dart. With exactly 1 player, offline, a player who strikes each dog as it crouches takes no bite from that dart.

#### Scenario: Solo, struck as it crouches
- **GIVEN** a night and one offline player with a knife and a feral dog crouching 1 tile from them
- **WHEN** the player strikes it
- **THEN** the dog lives, backs off without biting, and does not crouch again for 4 s

### Requirement: A broken pack keeps to its den
Once 2 feral dogs have died on an island, the living ones there SHALL go to their dens and keep to them, cowed, for the rest of the stay: they growl at a player within 5 tiles and never hunt, bite or fetch, though one still takes meat handed to it. Solo: one offline player breaks a pack by killing two.

#### Scenario: Solo, two kills
- **GIVEN** a night, one offline player with a knife and four feral dogs hunting them
- **WHEN** the player kills two
- **THEN** the other two go to their dens and lie COWED, and over the next 60 s neither bites, even when the player stands within 2 tiles of a den

### Requirement: The pack keeps to its den in the hurricane
While a weather the feral dog's file names as a den weather blows (the storm key's hurricane), every feral dog SHALL keep to its den as it does by day, at any hour: it lies there, growls at a player within 5 tiles and drives off one within 2.5 tiles, and never prowls. Solo: the same.

#### Scenario: Solo, a night in the hurricane
- **GIVEN** a night with the hurricane blowing and one offline player 10 tiles from three feral dogs' dens
- **WHEN** 60 s pass
- **THEN** every dog is at its den in DEN and the player was not bitten

### Requirement: Feral dogs at the resort
A creature post rule SHALL stand 3 to 5 feral dogs within 4 tiles of the storm key resort's generator shed, on scrub, dune or beach, each more than 1 tile from anything else that stands there. Its dice come after every other post rule, so no other island's posts move. An island without the shed (the family's storm key, every other chain) gets none. With exactly 1 player nothing differs.

#### Scenario: Resort keys
- **GIVEN** 40 run seeds of the storm key pinned to the resort
- **WHEN** their posts are rolled
- **THEN** each has 3 to 5 feral dogs, every one within 4 tiles of the shed's anchor, and every other post stands where it stood without the rule

#### Scenario: The family's key
- **GIVEN** 40 run seeds of the storm key pinned to the family's
- **WHEN** their posts are rolled
- **THEN** none has a feral dog

### Requirement: Hazards in the shallows
A hazard that never moves and stands in the shallows (the urchins, the stingray) SHALL treat a player swimming or diving on a shallows cell as wading onto it, since the feet reach the bottom there; only a swimmer in deeper water SHALL pass over a hazard. In the water a crouch is a dive, so a player who dives, or swims with crouch still held after the dive ran out, SHALL count as crouching for a hazard's crouching counter (the stingray's shuffle). A hazard with no crouching counter (the urchins) SHALL prick a diver in the shallows as it pricks a wader. With exactly 1 player, offline, a lone player wading into a stingray is stung and one holding crouch is spared.

#### Scenario: A lone wader is stung
- **GIVEN** one offline player, barefoot, on the beach beside shallows where a stingray is buried
- **WHEN** they walk into the shallows and onto it
- **THEN** they are stung once: they lose the stingray's damage and bleed

#### Scenario: A lone player holding crouch shuffles past
- **GIVEN** one offline player, barefoot, on the same beach
- **WHEN** they hold crouch and move into the shallows and onto the stingray
- **THEN** they are not stung, and the stingray counts one shuffle

#### Scenario: Crouch held after the dive ran out
- **GIVEN** one offline player in the shallows who has held crouch longer than a dive lasts
- **WHEN** they move onto a stingray with crouch still held
- **THEN** they are not stung

#### Scenario: Deep water passes over
- **GIVEN** one offline player swimming in deep water
- **WHEN** they swim over a hazard standing there
- **THEN** nothing happens

#### Scenario: The urchins care for no shuffle
- **GIVEN** one offline player, barefoot, diving in the shallows
- **WHEN** they dive onto an urchin field
- **THEN** they are pricked and bleed

### Requirement: Bull shark in the river
A bull shark (`tiburon_toro`, `docs/BESTIARY.md` #16) SHALL patrol deep, shallow and brackish water within 14 tiles of where it was posted, with no shore margin, so it comes right up to the bank. It investigates a swimmer within 8 tiles, circles them for 4–7 s with its fin rising through the last second, then strikes only a swimmer who qualifies under "Shark targeting" (bleeding, below 20 energy, or alone: no other player and no living companion within 5 tiles): 30 damage and bleeding, a 4 s retreat, then it circles again. A swimmer who does not qualify is circled and left alone for 20 s. A swimmer who climbs onto land is out of reach and given up with its tell. Any noise that reaches it (the noise's position within the noise's radius of the shark) sends it away from everyone for 20 s, and it strikes no one meanwhile. A spear hit in its tell sends it off for 15 s as the reef shark's nose does. It has 70 health and swims at 4 tiles a second. The reef shark keeps its own rules: it never strikes on ALONE, a noise does not send it off, and its patrol is not tied to its post. Only the host runs it; one offline player is the host.

#### Scenario: Solo, alone in the river
- **GIVEN** exactly one offline player swimming clean at energy 80 in a river's brackish water, with no companion, and a bull shark 4 tiles away
- **WHEN** its circle ends
- **THEN** the player is struck once for 30 damage and bleeds, and the shark retreats

#### Scenario: Solo, a companion swims beside them
- **GIVEN** the same player with a living companion 3 tiles from them
- **WHEN** the bull shark's circle ends
- **THEN** the player is not struck, and the shark leaves them alone for 20 s

#### Scenario: Two players swim together
- **GIVEN** a host and a client swimming clean 2 tiles apart in the river
- **WHEN** a bull shark circles one of them to the end
- **THEN** neither is struck

#### Scenario: Solo, the conch horn sends it off
- **GIVEN** exactly one offline player swimming alone while a bull shark circles them
- **WHEN** the player blows the conch horn (a noise of 15 tiles)
- **THEN** the shark leaves at once, strikes nobody for 20 s, and then patrols again

#### Scenario: Out on the bank
- **GIVEN** a bull shark circling a lone swimmer one tile from the river's bank
- **WHEN** the swimmer climbs onto the bank before the circle ends
- **THEN** they are not struck and the shark gives them up with its tell

#### Scenario: It keeps to its river
- **GIVEN** a bull shark posted in a river with nobody in the water
- **WHEN** 120 s pass
- **THEN** every cell it occupied was water within 14 tiles of its post

#### Scenario: The reef shark is unchanged
- **GIVEN** a reef shark and a clean swimmer alone at energy 80 in deep water
- **WHEN** its circle ends, and when a noise of 15 tiles is made beside it
- **THEN** it strikes nobody and the noise does not send it off

### Requirement: The lionfish
A lionfish (`pez_leon`, `docs/BESTIARY.md` #19) SHALL be a static hazard in the water: it never moves, it is always visible, and a player within 0.55 tiles of it, wading or swimming (see "Hazards in the water column"), takes 15 damage and thirst drains ×1.5 for 60 s; then it bristles for 4 s, during which that player is not touched again. It has 6 health, so one spear blow (12 damage, 2 tiles' reach) kills it from outside its touch, and it drops one raw fish when it dies. Only the host runs it; one offline player is the host.

#### Scenario: Solo, swimming into a lionfish
- **GIVEN** exactly one offline player swimming in a hole's brackish ring, with a lionfish 0.4 tiles away
- **WHEN** the next tick runs
- **THEN** the player loses 15 health and their thirst drains ×1.5 for the next 60 s, and the lionfish bristles

#### Scenario: Solo, the spear from the rim
- **GIVEN** exactly one offline player on the rim holding the spear, with a lionfish 1.5 tiles away on the ring
- **WHEN** they strike it once
- **THEN** it dies, one raw fish lies where it was, and the player was never touched

### Requirement: Hazards in the water column
A static hazard whose data lives in deep water too (its domains name `DEEP`: the lionfish) SHALL touch a player swimming or diving on any water cell within its reach, as it touches a wader. A static hazard whose domains do not name `DEEP` (the urchins, the stingray, the fire ants, the scorpion) keeps the rule of the shallows: a swimmer in deeper water passes over it. The same holds for exactly 1 player.

#### Scenario: A lionfish in deep water touches a swimmer
- **GIVEN** a lionfish on a deep-water cell and one offline player swimming 0.3 tiles from it
- **WHEN** the next tick runs
- **THEN** the player is touched

#### Scenario: Urchins still pass under a swimmer in deep water
- **GIVEN** a field of urchins and one offline player swimming 0.3 tiles from it on a deep-water cell
- **WHEN** the next tick runs
- **THEN** the player is not touched

### Requirement: Water shut in by land is no one's sea
Water that is not joined to the grid's edge through water or mangrove roots (4 ways; the tide runs through the roots, so a pond behind them is the sea's, while a blue hole inside its rim or a pool in dry land is not) SHALL get nothing from the sea: a creature spawn rule that places its creatures by terrain away from any POI (the reef shark, the tiger shark, the barracudas, the patrol boats) takes no water cell there, and a route's carrier (the fishing boat, the dolphins, a granted boat) never floats there. The sea round the island and every inlet, channel and river open to it are unchanged, so an island with no shut-in water spawns and floats everything where it did. The same holds for exactly 1 player.

#### Scenario: No shark in the blue hole
- **GIVEN** a blue hole island and the reef shark's, the tiger shark's, the barracudas' and the patrol boats' spawn rules
- **WHEN** each rule's spawn cells are listed
- **THEN** none lies in the hole's deep disc or on its brackish ring

#### Scenario: A pond behind mangrove roots is the sea's
- **GIVEN** a pond of shallows joined to the sea only through a cell of mangrove roots
- **WHEN** the open sea is marked
- **THEN** the pond is open sea, and water shut in by dry land is not

#### Scenario: Solo, the fishing boat stays at sea
- **GIVEN** exactly one offline player on a blue hole island whose fishing boat is asked for from the hole's rim
- **WHEN** the boat's cell is chosen
- **THEN** it is shore water joined to the open sea, not the hole

### Requirement: A shore soldier reads a lost player's tracks
A shore soldier whose chase by sight broke SHALL search the place it lost the player as before. When that search ends with nobody found, and the player it lost is still a target, stands on land and is within `track_tiles` (10) of the searched place, hidden or not, the soldier SHALL take the cell the player stands on as its new lost position and search it, spending one of `track_reads` (1) reads. A player in the water SHALL NOT be tracked. With no reads left, or when the player is out of reach, it SHALL give up the tracks. The numbers are in `patrol_boat.tres`; 0 turns tracking off. With exactly 1 player the same holds.

#### Scenario: Solo, hides a few tiles on
- **GIVEN** a run with exactly 1 player, offline, chased by a soldier 3 tiles behind on the sandbar
- **WHEN** the player crouches in scrub, then runs on to other scrub 4 to 9 tiles from there and crouches again before the soldier has searched the first place
- **THEN** the soldier searches the first place for 3 s and finds nobody, walks to where the player hides, searches there and captures them

#### Scenario: Moves on far
- **GIVEN** a lone player who hid from a chasing soldier
- **WHEN** they are hidden on land 11 tiles from where it lost them as its search there ends
- **THEN** they are not found, not tracked, and left alone

#### Scenario: Water keeps no tracks
- **GIVEN** a lone player who hid from a chasing soldier
- **WHEN** they are in deep water 4.5 tiles from where it lost them as its search there ends
- **THEN** they are not found and not tracked

#### Scenario: One read
- **GIVEN** a soldier that read a lost player's tracks once
- **WHEN** the player moves 4 tiles on again before its second search ends
- **THEN** that search finds nobody and the soldier reads no more tracks

### Requirement: The reef boss
The reef chain's boss, el tigre, SHALL appear on the run's island 5 only. It SHALL circle any swimmer in deep water within its hearing and strike them for its damage with bleeding, with no blood needed. A hit landed while its tell shows SHALL drive it out to sea, where it hunts nobody for its drive-off time and then returns. Any other hit SHALL only hurt it. Under half its health its circles SHALL last half as long. Every peer near it SHALL see a bar with its name, its health and what it does now. Solo: a lone player can drive it off, kill it slowly, or avoid it.

#### Scenario: Hit it in its opening
- **GIVEN** el tigre circling a lone swimmer with its fin up
- **WHEN** the swimmer lands a spear hit
- **THEN** it leaves and strikes nobody for its drive-off time, then hunts again

### Requirement: Hidden ambush
A creature with the hidden ambush behavior SHALL wait hidden in its hole and never leave it. A player who comes within its attack range and is not creeping SHALL make it rise over its windup, drawn on every peer. Creeping is crouching or crawling on foot and, in the water, where a crouch is a dive, diving or swimming with crouch still held once the breath runs out. If that player is still in reach when the windup ends, it SHALL bite once for its damage and make them bleed. Then it SHALL go back into its hole and not rise again for its retreat time. Struck while hidden, it SHALL rise at once at whoever struck it. Solo: a lone player who creeps past, steps back during the tell, or kills it first is never bitten.

#### Scenario: Step back during the tell
- **GIVEN** a moray in its hole and a player who walks next to it
- **WHEN** the player steps two tiles away before its windup ends
- **THEN** it bites the air, takes nothing from the player, and goes back in

#### Scenario: Creep past
- **GIVEN** a moray in its hole
- **WHEN** a crouched player stands next to it
- **THEN** it stays hidden

#### Scenario: Jab it first
- **GIVEN** a hidden moray and a lone player with a spear two tiles off
- **WHEN** the player strikes
- **THEN** the sneak hit kills it and its raw fish lies in its hole

#### Scenario: Solo creeps past in the shallows
- **GIVEN** one offline player and a moray whose hole is in the shallows
- **WHEN** they pass beside it holding crouch, longer than a dive lasts
- **THEN** it stays hidden, and rises once they let go

### Requirement: Struck
A creature whose data has health SHALL lose health when the host lands a player's hit on it, and every peer SHALL see it flash white. A struck creature that lives SHALL react through its brain: one that chases turns on its attacker and calls its kind, a gull flies off, a sleeper wakes. At no health left it SHALL die: its loot and anything it stole land where it stood, what it stole with the freshness and uses it was taken with, the run counts the kill, every peer sees a puff, and it is removed on every peer. It never dies twice. People and creatures with no health SHALL never be struck. Solo: one offline player's hit follows the same rules.

#### Scenario: A struck crab calls its kind
- **GIVEN** two land crabs near a lone player
- **WHEN** the player strikes one and it lives
- **THEN** both crabs chase that player

#### Scenario: A kill drops the meat
- **GIVEN** a lone player with a knife next to a land crab that has not seen them
- **WHEN** the player swings
- **THEN** the crab dies, one raw crab lies where it stood, and the run's record counts one land crab killed

#### Scenario: The guard is not fought
- **GIVEN** a soldier of the shore squad next to a player with a machete
- **WHEN** the player swings
- **THEN** nothing is struck

#### Scenario: A struck shark turns back
- **GIVEN** one offline swimmer a reef shark has circled and let be
- **WHEN** they hit it, its fin down
- **THEN** it comes for them again

#### Scenario: The stolen fish comes back as it was
- **GIVEN** one offline player and a raid crab carrying a fish nearly spoiled
- **WHEN** they kill the crab
- **THEN** the fish lies there as near to spoiling as it was taken

### Requirement: A hit in the shark's tell
A patrol-circle-strike creature struck during its tell with a weapon one of its WEAPON_HIT → FLEE counters names SHALL leave for that counter's duration and ignore the striker that long.

#### Scenario: A spear on the nose
- **WHEN** a bleeding swimmer with a spear strikes a reef shark whose fin is up
- **THEN** it leaves, its fin goes down, and it does not strike that swimmer for 15 s

#### Scenario: The wrong weapon or too early
- **WHEN** the hit is with a knife, or before its fin rises
- **THEN** it does not leave

#### Scenario: Solo
- **WHEN** one player offline does this
- **THEN** the same happens

### Requirement: Drift trap
A drift-trap creature SHALL drift through water only, within its leash of where it spawned, sting a player in the water who touches it, then rest for its retreat time; a strike it outlives SHALL push it away, and a bare-handed strike SHALL sting the striker whether it lives or that blow kills it. An item in hand that is no weapon (a stick of driftwood) counts as a bare hand; a weapon whose last use breaks in the blow does not.

#### Scenario: A touch in the water
- **WHEN** a player standing in the shallows comes within 0.6 tiles of a man o' war
- **THEN** the player takes its damage and is stung, and it rests 6 s without stinging again

#### Scenario: From the sand
- **WHEN** a player stands on the beach beside it
- **THEN** it does not sting

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand strikes it
- **THEN** the striker takes its damage and is stung, and it is dead (2 health) or, were it to live, pushed away

#### Scenario: Solo
- **WHEN** one player offline lands on reef island 3 of run seed 1
- **THEN** men o' war drift in its shallows

#### Scenario: Solo, a blade
- **GIVEN** one offline player with a knife or a spear in hand beside a man o' war
- **WHEN** they strike it
- **THEN** it dies and nobody is stung

### Requirement: Pack swarm
A pack-swarm creature SHALL spawn with its school, dart at and bite a player in the water within its sight who carries a SHINY item, prefer a SHINY item lying in the water as a decoy, turn on whoever strikes it, and scatter for good once its data's number of its kind have died on the island.

#### Scenario: Something shiny
- **WHEN** a player wades within 5 tiles of a barracuda school carrying a mirror
- **THEN** the fish dart in and bite, backing off between bites

#### Scenario: Nothing shiny, or on the sand
- **WHEN** the player carries nothing shiny, or stands on the sand
- **THEN** the school keeps milling

#### Scenario: A decoy
- **WHEN** a coin lies in the water within the school's sight
- **THEN** the school mills round it and bites nobody

#### Scenario: The school breaks
- **WHEN** three barracudas have died on the island
- **THEN** the rest scatter and bite no more

#### Scenario: Solo
- **WHEN** one player offline lands on reef island 3 of run seed 1
- **THEN** a school mills together in its water

### Requirement: Loot flies out of a kill
A killed creature's drops SHALL land a short way round its body, apart from each other, and every peer SHALL draw each drop flying there from the body. On each peer a drop SHALL be offered to that peer's own player (the prompt, its arrow, a press) from the frame in which that peer first draws it: one that a swing knocked loose is drawn, and so offered, when the stroke is seen to land. The host SHALL take a guest's press by the rules it had, for it cannot know what a guest has seen yet.

#### Scenario: A crab killed
- **WHEN** a crab with one raw crab as loot is killed
- **THEN** the raw crab lies 10 px from where the crab died and every peer draws it flying there in 0.35 s

#### Scenario: Taken at once
- **WHEN** a thrown item is still in flight
- **THEN** it can already be taken

#### Scenario: Solo
- **WHEN** one player offline kills a crab
- **THEN** its meat flies out and lands the same way

#### Scenario: Solo, no prompt before the blow
- **GIVEN** one offline player with a machete beside a crab with its last health
- **WHEN** they swing at it
- **THEN** no prompt names the meat while the crab is still seen standing, and it is named on the first frame the meat is seen

#### Scenario: A friend's kill
- **GIVEN** a client who stands beside a crab that the host kills
- **WHEN** the host's stroke is not yet seen to land on the client's screen
- **THEN** nothing is offered there, and from the frame the meat is seen it is

### Requirement: The boss bar sits under the HUD's rows
The bar a bodied boss shows near it SHALL be drawn right below the clock, journey and objective rows, so it never covers them; while a card of the libreta, a note or a paper being read is up under those rows, it SHALL stand under that one. It gives way to a card, and to every other piece that comes there, in whole-pixel steps over about a quarter of a second, and goes back up the same way once the card is gone. Its line SHALL fit one line of the small font. Speech bubbles, the interact prompt and the other marks over the world SHALL keep clear of it, and of the hurricane's bar, as they do of the HUD's windows.

#### Scenario: Solo, near el tigre
- **GIVEN** a 1-player run on island 5 within 18 tiles of el tigre, offline
- **WHEN** the boss bar shows
- **THEN** its window starts below the objective row, and "Milla 50 de 90" and the objective stay readable

#### Scenario: A tall card
- **GIVEN** a 1-player run in the hurricane, offline, and a libreta card of four lines on show
- **WHEN** the storm's bar is drawn
- **THEN** its window is under the card, and goes back up under the rows when the card leaves

#### Scenario: Reading under a roof
- **GIVEN** a 1-player run in the hurricane, offline, and a found page open in the player's hands
- **WHEN** the storm's bar is drawn
- **THEN** its window is under the page, none of whose words it covers, and goes back up when the page is put away

#### Scenario: Solo, a card comes and goes
- **GIVEN** a 1-player run, offline, a boss's bar on show under the rows
- **WHEN** a card of the libreta comes, and later leaves
- **THEN** the bar goes down to its place under the card in steps within 0.3 s, and starts back up when nothing of the card is drawn any more

### Requirement: Behaviour never reads an object id
A creature's behaviour SHALL depend only on the run's seed, its data and the game state, never on an engine object id, which shifts with anything created before it. An object id MAY be used only as an identity key (in a set or a map), or to tell which creature was made first, an order the seed fixes (the feral dogs' places round their quarry and who leads them). The man o' war's wander pace SHALL come from its spawn name (the session's creature serial). So a seed plays the same run whatever else the process made first. With exactly 1 player the same holds.

#### Scenario: Two jellies, one wander
- **GIVEN** two man o' war spawned one after the other at the same cell with the same name, so with different object ids
- **WHEN** each drifts for 20 s with nothing near
- **THEN** both take the same path

#### Scenario: A seed replays
- **GIVEN** the run bot's careful solo player on seed 20
- **WHEN** the run is played by `test_run_bot.gd` and by a traced replay in another test file
- **THEN** both play the same run, island by island

### Requirement: Static hazard: the urchin field
Fields of sea urchins SHALL lie in the reef islands' shallows. A field SHALL never move. A player who stands or wades within its reach SHALL take its damage and bleed, once per bristle (its retreat time); one who swims over it is pricked too, since the feet reach the bottom there ("Hazards in the shallows"). A field SHALL be visible and named on first sight, and SHALL break when struck down to 0 health. Solo alternative: none needed; one player walks round or wears sandals.

#### Scenario: Solo, barefoot and with sandals
- **GIVEN** exactly one offline player on a reef island with an urchin field in the shallows
- **WHEN** they step on it barefoot
- **THEN** they lose health and bleed
- **WHEN** they put on tire sandals and step on it again after its bristle
- **THEN** nothing happens

#### Scenario: Standing in it
- **WHEN** a barefoot player stays on a field
- **THEN** they are pricked once, then again only after its bristle ends

### Requirement: Worn gear negates a creature
A creature's ITEM_WORN → NEGATE counter SHALL stop its harm to a player who wears a named item (or an item with a named tag). Carried and not worn, the item SHALL NOT.

#### Scenario: Sandals in the bag
- **GIVEN** a player carrying tire sandals without wearing them
- **WHEN** they step on an urchin field
- **THEN** they are pricked

### Requirement: The old crocodile guards its nest
El Viejo SHALL spawn once a run on the mangrove chain beside the stranded skiff, on water within 6 tiles of it. While it guards, a player within its attack range SHALL make it rise; after its tell it SHALL deal its damage and bleeding to that player if they are still in reach, then sink for its retreat time. Six hits landed while it is up SHALL drive it off the nest for a while, after which it returns. Once each dusk it SHALL leave the nest to hunt for 90 s, harming nobody there, then return. Five cooked crabs handed to it SHALL put it to sleep for a full night. The numbers SHALL be the same for any party size, and every rule SHALL be reachable by one player, offline.

#### Scenario: Stepping back from the tell, solo
- **GIVEN** one offline player who walks within reach of the nest
- **WHEN** they step out of reach before the tell ends
- **THEN** the lunge misses and they lose no health

#### Scenario: The dusk window
- **GIVEN** El Viejo guarding its nest
- **WHEN** dusk begins
- **THEN** it leaves for 90 s, a player at the nest is not attacked, and it returns to guard

#### Scenario: Five crabs
- **GIVEN** a player with five cooked crabs beside it
- **WHEN** they hand it the fifth
- **THEN** it sleeps for a full night and rises at nobody

#### Scenario: Six hits
- **GIVEN** El Viejo risen at a player
- **WHEN** six hits land while it is up
- **THEN** it is driven off the nest, not killed, and later returns

### Requirement: A tree whose sap burns in the rain
A manchineel tree SHALL grow on the brush of some coast cays and reefs and stay there. While a squall falls, a player standing within its canopy SHALL get Quemao, lasting 10 s after they step out and costing health, which aloe cures. While dry, the tree SHALL do nothing. It cannot be struck.

#### Scenario: A lone player shelters from the squall under the wrong tree
- **GIVEN** one offline player under a manchineel tree on the coast cay
- **WHEN** a squall falls
- **THEN** they are burnt (Quemao) and lose health, and the burn runs 10 s after they step out

#### Scenario: Dry, it is only a tree
- **GIVEN** a lone player under a manchineel tree in calm weather
- **WHEN** time passes
- **THEN** nothing happens to them

### Requirement: Clouds of biting things at dusk
At dusk a cloud of mosquitoes SHALL hang over the brush and a cloud of jejenes may hang over the beach. A player standing inside a cloud SHALL lose its meters a second (mosquitoes: energy and Ánimo; jejenes: Ánimo) and never health. A player in the water, or covered by a lit fire's light, SHALL be left alone. The clouds SHALL go when night falls, and cannot be struck.

#### Scenario: A lone player waits for night in the brush
- **GIVEN** one offline player on the coast cay at dusk
- **WHEN** they stand ten seconds in a mosquito cloud
- **THEN** they lose about 5 energy and 5 Ánimo, and no health

#### Scenario: A fire keeps them off
- **GIVEN** a lone player in a mosquito cloud beside a lit fire
- **WHEN** time passes
- **THEN** their meters do not drop from the cloud

### Requirement: Hazards you step on
A hazard that never moves SHALL hurt a player who walks onto it barefoot: its damage, then its contact effects when it has any (the fire ants' venom) or bleeding when it has none (urchins, the stingray). A player wearing an item its worn-item counter names (tire sandals) SHALL be spared, and so SHALL a player who crouches or crawls onto a hazard with a crouching counter (the stingray). A spared player stays spared only while they stay on it.

#### Scenario: A lone player steps on fire ants
- **GIVEN** one offline player, barefoot, on the coast cay
- **WHEN** they walk onto an ant mound on the dune
- **THEN** they lose a little health and are poisoned for a while, and do not bleed

#### Scenario: A lone player shuffles past a stingray
- **GIVEN** one offline player, barefoot, in a reef's shallows
- **WHEN** they crouch onto the buried stingray
- **THEN** nothing happens
- **AND** when they step off and walk back onto it, they are hurt and bleed

### Requirement: The boa
The lighthouse cay SHALL hide one boa in the scrub by its old garden. It SHALL behave like the moray until it bites, then hold the bitten player in place for up to 5 s, squeezing 10 health each second. Each second, if the held player pressed interact since the last roll, a 50% escape SHALL be rolled before the squeeze; holding still SHALL never free them. Two blows on the boa from anyone else within 4 s SHALL free them. The boa SHALL let go in place of a squeeze that would leave the held player at 15 health or below, so it never kills on its own. After letting go it SHALL sink like the moray.

#### Scenario: A lone player mashes free
- **GIVEN** one offline player grabbed by the boa
- **WHEN** they mash interact and the second roll lands
- **THEN** they took one squeeze, are free and can move

#### Scenario: A partner knocks it off
- **GIVEN** a player held by the boa
- **WHEN** a teammate hits the boa twice
- **THEN** the held player is free

#### Scenario: A lone player held low is let go
- **GIVEN** one offline player at 42 health grabbed by the boa, not mashing
- **WHEN** the hold runs on
- **THEN** it squeezes twice to 22, lets go before a third squeeze and sinks

### Requirement: The sea snake
The far reefs (islands 4 and 5 of a run, on reef islands) SHALL hide one or two sea snakes in their coral. A sea snake SHALL behave like the moray (hidden until a player walks upright into reach, a tell, one bite, back into its hole), but its bite SHALL poison (25 health over 60 s) instead of bleeding. Noni SHALL clear the venom; aloe SHALL not.

#### Scenario: A lone player is bitten and cures it
- **GIVEN** one offline player wading past a sea snake's coral upright
- **WHEN** it rises and bites
- **THEN** they lose a little health and are poisoned, not bleeding; eating aloe leaves the poison, eating noni clears it

#### Scenario: The moray is unchanged
- **GIVEN** one offline player beside a moray's hole
- **WHEN** it bites
- **THEN** they bleed and are not poisoned

### Requirement: Gulls in the lighthouse garden
Every lighthouse key, standard or dark, SHALL stand two seagulls by its old garden. They are a creature posts rule appended after every other: on chain `lighthouse_caridad` only, each within 3 tiles (Chebyshev) of the garden's cell, on scrub, beach, dune or rock, at least 4 tiles walked from the landing, and more than 1 tile from anything else that stands on the island and from each other. Each nests where it stands. They keep the seagull's own ways ("Seagull swoop and steal"), so the garden's fallen fruit is theirs unless the party gets to it first, shoos them or keeps watch at first light:
- By day each swoops on the nearest food lying within 8 tiles of its nest, or held in hand by a player on land, takes one item and eats it, and comes home 30 s later.
- They never take packed food, nor anything that is not food, such as the garden's aloe.
- They only perch at night, and they never hurt anyone.
- A player within 2 tiles who interacts shoos one for 30 s.

No other island stands them, and every other rule's posts are where they were before this rule was added. With exactly 1 player nothing differs.

#### Scenario: The pair by the garden
- **GIVEN** island 4 of `lighthouse_caridad` built for a 1-player run, offline, for each of run seeds 1 to 40, standard and dark
- **WHEN** its creature posts are placed
- **THEN** two seagulls stand within 3 tiles of the old garden, on scrub, beach, dune or rock, more than a tile from each other and from the garden's fruit, and every other rule's posts are the ones the island stands without this rule

#### Scenario: Only on the lighthouse
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a reef, a rocky key, a mangrove or a storm key
- **THEN** no seagull stands on them from this rule, and their posts are where they were before it

#### Scenario: Solo, the morning's mango
- **GIVEN** exactly one offline player on a lighthouse key by day, 10 tiles from the garden, and a mango lying in the garden
- **WHEN** 10 s pass
- **THEN** the mango is gone and a gull flies off with it, and 30 s after the theft it is perched at its nest again

#### Scenario: Solo, nothing at night
- **GIVEN** exactly one offline player on a lighthouse key at night, and a mango lying in the garden
- **WHEN** 30 s pass
- **THEN** the mango still lies there and both gulls are perched

#### Scenario: Solo, a shoo keeps the fruit
- **GIVEN** exactly one offline player by day standing a tile from a perched garden gull, and a mango lying in the garden
- **WHEN** they shoo it
- **THEN** it flees for 30 s, and that gull takes nothing in that time

#### Scenario: Every peer sees the theft
- **GIVEN** a host and a client on a lighthouse key by day, and a mango lying in the garden
- **WHEN** a garden gull takes it
- **THEN** the mango is gone on the client's screen too, and the client sees both gulls where the host's are

### Requirement: Mosquitoes over the mangrove's hammock
On the mangrove key, in both its looks, one mosquito cloud SHALL rise at dusk at the hardwood hammock POI's anchor, rolled from the mosquitoes' own dice, and night SHALL send it away. It SHALL be the existing cloud, with its radius, bites and counters. No cloud SHALL rise over the roots, and the other islands' dusk clouds SHALL be unchanged.

Solo alternative: none needed; the cloud bites each player alone.

#### Scenario: Dusk at the hammock
- **GIVEN** one offline player on the mangrove key with no fire lit
- **WHEN** dusk begins
- **THEN** one mosquito cloud stands over the hammock, at its anchor
- **AND** standing ten seconds in it costs about 5 energy and 5 Ánimo, and no health

#### Scenario: A fire at the camp
- **GIVEN** one offline player on the mangrove's hammock beside a lit fire
- **WHEN** dusk begins
- **THEN** no mosquito cloud rises
- **AND** at the next dusk with no fire burning, the cloud rises again

#### Scenario: Night
- **GIVEN** the hammock's cloud at dusk
- **WHEN** night falls
- **THEN** the cloud is gone

#### Scenario: Other islands
- **GIVEN** the sandbar, the coast cay, the reef and every other island
- **WHEN** dusk begins
- **THEN** their mosquito clouds are as before, and none rises over the mangrove roots

### Requirement: The final gull's lines
A perch rider's lines SHALL be said in bubbles over the players' heads. Every peer shows every player's lines over that player, from the creature's state that every peer already has, with no message sent, as the spoken meter lines are:
- the player it lands on, the first time it lands on them, says its rider line;
- the first other living rider in peer order within 7 tiles of the gull says its seen line, 2 s after its first landing, once a gull; alone, nobody says it;
- the player it robs says its theft line, at each theft;
- its rider says its dropping line once it has sat on their head for its dropping time, once a gull; with clean speech on, its clean variant.

A line waits while a screen is over the run or a bubble is already over its speaker, and goes with its gull; a player who cannot speak says nothing. A peer says nothing for what it did not see happen: a peer that first sees the gull already perched, a joiner among them, says no rider, seen or dropping line for that ride, only the thefts that follow. Lines never change the simulation. The shipped galleguito's lines are:
- rider: "Una gaviota se me sentó en la cabeza como si tuviera visa.", which names the bird: nothing else has said yet what landed;
- seen: "No lo espantes. Si un pájaro de costa se monta aquí, es que la costa 'tá cerca.";
- theft: "¡Oye, que eso era mío! ...Bueno. Peaje es peaje.";
- dropping: "¡Me cagó el galleguito! ...Bueno, dicen que es buena suerte.", clean "¡Me ensució el galleguito! ...", after 40 s.

With exactly 1 player, offline, the lone rider says the rider, theft and dropping lines.

#### Scenario: Solo rider, theft and dropping
- **GIVEN** a 1-player final crossing whose player carries 3 coconuts, with the galleguito's dice always taking
- **WHEN** it lands, then 60 s pass
- **THEN** the player said the rider line as it landed, the dropping line 40 s after it landed, and the theft line at 60 s, each once

#### Scenario: Clean speech
- **GIVEN** the same crossing with clean speech on
- **WHEN** the galleguito has sat 40 s on the player's head
- **THEN** the player says the dropping line's clean variant

#### Scenario: Co-op, who says which line
- **GIVEN** a host and a client on a final crossing, side by side, the client carrying the most food
- **WHEN** the galleguito lands on the client's player
- **THEN** on both peers the client's player says the rider line, and 2 s later the host's player says the seen line, each once

#### Scenario: A gull already perched is not told
- **GIVEN** a peer whose watch first sees the galleguito already perched on a player
- **WHEN** the crossing runs on with the gull staying on that player, and it robs them
- **THEN** that peer shows no rider, seen or dropping line for it, and shows the theft line

#### Scenario: The feather holder pays no toll
- **GIVEN** a 1-player final crossing whose player carries the *Pluma de galleguito* and 2 coconuts, with the dice always taking
- **WHEN** 120 s pass with the galleguito perched
- **THEN** nothing was taken and the theft line was never said

#### Scenario: Solo, it is named before anything is said to it
- **GIVEN** a 1-player final crossing
- **WHEN** the galleguito lands on the player's head
- **THEN** the player says that a gull sat down there, and the album's line for its first sighting, which may come then or as it robs them, jokes that it travels with no suitcase

### Requirement: A perch rider's theft reaches every peer
Each theft by a perch rider SHALL be counted on the creature together with the player it robbed, and both reach every peer, a late joiner included, with the creature's other synced state. Only perch riders send them. A shoo right after a theft never moves the theft to another player. The host's theft roll and dice are unchanged.

#### Scenario: A client is robbed
- **GIVEN** a host and a client on a final crossing, the galleguito perched on the client's player, who carries 3 coconuts, with the dice always taking
- **WHEN** 60 s pass after it landed
- **THEN** the client's player carries 2 coconuts, the creature's theft count reads 1 and names the client on both peers, and both peers show the theft line over the client's player

### Requirement: A home range given by a set piece
A creature a set piece spawns MAY be given a post and a home range of its own, in tiles, by that set piece; a range of its own SHALL take the place of its data's (`prowl_tiles`) wherever its machine reads a home range. A reef shark given one (the floating cooler's two sharks: the cooler's cell as post, 4 tiles; island-generation "The floating cooler") draws its patrol goals within that range of its post, only where the water it keeps to joins its own, as the bull shark keeps to its river; everything else of its machine is the reef shark's as it is: it still investigates a swimmer within 8 tiles, may follow a swimmer out of the range while it circles them, strikes only a swimmer who is bleeding or below 20 energy, and comes back to patrol round its post when it gives a swimmer up. A reef shark with no range of its own keeps its patrol untied to its post (creatures-ai "Bull shark in the river"), and no creature's data changes. Only the host runs it; one offline player is the host.

#### Scenario: Solo, the sharks round the cooler
- **GIVEN** one offline player on land, a reef shark posted on a deep-water cell with a home range of 4 tiles, nobody swimming
- **WHEN** 60 s pass
- **THEN** every patrol goal it drew was within 4 tiles of its post

#### Scenario: A clean swimmer at the cooler
- **GIVEN** one offline player swimming clean at energy 100 beside the post of a reef shark with a home range of 4 tiles
- **WHEN** the shark's circle ends
- **THEN** the player is not struck and the shark goes back to patrolling round its post

#### Scenario: A tired swimmer at the cooler
- **GIVEN** the same player at energy 19, beside the post, the shark circling them for 6 s
- **WHEN** 6.1 s pass
- **THEN** the player is struck once for 25 damage and bleeds

#### Scenario: The data is untouched
- **GIVEN** a reef shark spawned by the island's own spawn rule
- **WHEN** its patrol goals are drawn
- **THEN** they are drawn round where it swims, as before, and the reef shark's data names no home range

### Requirement: The crocodile in the channels
Every mangrove key SHALL hide one or two crocodiles in its inland water: shallow or brackish cells within 1 tile of land, more than 3 tiles from deep water and at least 10 tiles from the stranded skiff. A crocodile SHALL lie sunk with only its eyes out. At night, or in fog, it SHALL rise, over a 1 s tell, at a player within 2 tiles, and if they are still in reach take 40 health and grab them ("Grab and rescue"). It SHALL NOT rise by day without fog, at a crouched or crawling player, one who crouches in the water included ("Hidden ambush"), at one in a lit fire's light, or at one who is down, captive or already held. Raw or roasted crab or fish lying within 2 tiles SHALL draw it first: it eats one piece and stays down 30 s. After any lunge it SHALL swim back to its spot and stay down 30 s. With exactly 1 player, offline, the same rules hold.

#### Scenario: Solo, fog by day
- **GIVEN** one offline player walking within 2 tiles of a crocodile by day
- **WHEN** the fog is in
- **THEN** it rises at them as at night

#### Scenario: Solo steps back from the tell
- **GIVEN** one offline player on the bank within 2 tiles of a crocodile at night
- **WHEN** its head comes up and they walk out of reach within the second
- **THEN** it bites the air, they lose nothing, and it stays down 30 s

#### Scenario: Solo passes by day, crouched or by firelight
- **GIVEN** one offline player beside a crocodile
- **WHEN** it is day, or they crouch, or they stand in a lit fire's light
- **THEN** it does not rise

#### Scenario: Solo throws it a crab
- **GIVEN** one offline player beside a crocodile at night with raw crab on the ground in its reach
- **WHEN** it rises
- **THEN** it eats one crab, the player loses nothing, and they have 30 s to pass

#### Scenario: Two crocodiles, one player
- **GIVEN** a player within reach of two crocodiles
- **WHEN** both rise at them
- **THEN** one grabs them and the other bites the air

### Requirement: A creature that is gone holds nobody
When a creature that holds a player is killed, tangled in a net, put to sleep or removed from the island, the player SHALL be free at once and able to move.

#### Scenario: Solo kills the boa that holds them
- **GIVEN** one offline player held by a boa or a crocodile
- **WHEN** a blow kills it
- **THEN** the player can walk

### Requirement: Searching the ground is shared
Creatures that look for food on the ground SHALL share one reading of it a tick, read again when a pick-up comes or goes, and SHALL choose what they would choose by looking at every thing on the ground themselves.

#### Scenario: One offline player and a night of crabs
- **GIVEN** one offline player, food and a lit fire on a beach at night
- **WHEN** the land crabs and the raid crabs look for food
- **THEN** each goes for the nearest food its rules allow, never the food in the fire's light

#### Scenario: Another crab took it first
- **GIVEN** two crabs after the same last piece of food
- **WHEN** one takes it
- **THEN** the other, asking in the same tick, no longer finds it

### Requirement: An empty island rests
While every living player is at sea or waiting past a crossing, the host SHALL stop the creatures of the island left behind, except the patrol's. They SHALL go on from where they stopped as soon as a living player is on the island. A crossing's own creatures SHALL never stop.

#### Scenario: One offline player sails
- **GIVEN** one offline player and a hutía on the island
- **WHEN** the player's raft leaves
- **THEN** the hutía stops, and the creatures that swim with the raft go on

#### Scenario: A split party
- **GIVEN** two players, one at sea and one still ashore
- **WHEN** the crossing is under way
- **THEN** the island's creatures go on, and stop only when the second player has left too

#### Scenario: Somebody joins under way
- **GIVEN** an island at rest
- **WHEN** a new player appears on it
- **THEN** its creatures go on

### Requirement: Breaking free by holding
With "Zafarse manteniendo la tecla" on, holding interact while a creature grips the player SHALL count as tapping it: the escape rolls once a second with the same odds and cost, alone or in a party, for the host and for a client. The prompt then says to hold. Off, or with nothing gripping the player, a held key is a held key.

#### Scenario: Alone in the boa's coils
- **GIVEN** exactly 1 player with the option on, gripped by a boa
- **WHEN** they hold interact
- **THEN** each second rolls the 50% escape, as for a player who taps

#### Scenario: A timed hold
- **GIVEN** the option on and nothing gripping the player
- **WHEN** they hold interact on a palm
- **THEN** the hold fills without a break

### Requirement: Creatures and bulkheads
A bulkhead cell SHALL be solid on every navigation grid of the island: creatures that walk go round by a door, companions too, and none is ever placed in one. Rotten and sound decks SHALL be ground as rock is, and the engine room deep water joined to the sea. A plate that gives SHALL become shallows on the grids at once. The ship's rats SHALL nest aboard, on the sound decks.

#### Scenario: Round by the door
- **GIVEN** a generated shipwreck reef
- **WHEN** a path on the land grid is asked from the galley to the hold
- **THEN** it exists, passes the passage and holds no bulkhead cell

#### Scenario: Solo meets the rats aboard
- **GIVEN** a 1-player run, offline, on the shipwreck reef, for each of six run seeds
- **WHEN** the island's posts are laid
- **THEN** 3 or 4 rats stand on sound deck, none on a rotten plate, in a wall or in the water

### Requirement: A call to the engine room
Each dive that counts in the freighter's engine room SHALL call the reef's tiger shark: the middle of the room becomes her post, with a home range of 10 tiles, for the rest of the stay. With nobody to hunt she swims there at once, if the water she keeps to joins it; whoever she is already after comes first. A dive too short to count calls nobody. Everything else of her machine stays: she keeps two tiles off land and off bulkheads, so nobody against a wall of the room or on the catwalk is circled, and anybody over the engine is. Only the host runs it; one offline player is the host.

#### Scenario: Solo, the iron rings
- **GIVEN** one offline player, and the tiger shark 20 tiles out to sea
- **WHEN** a dive counts and the player leaves the water
- **THEN** within 20 s she is in the engine room, and for the next minute she stays round it

#### Scenario: Hugging the wall
- **GIVEN** the tiger shark called, and a swimmer in the deep water right under a bulkhead of the room
- **WHEN** 40 s pass
- **THEN** she has not circled them; and once they swim out over the engine she circles and strikes

#### Scenario: Already hunting
- **GIVEN** the tiger shark circling somebody
- **WHEN** a dive counts
- **THEN** she goes on circling them, and the engine room is her post from then on

### Requirement: The needlefish's decoy
When the needlefish begins its leap and a rider aboard or tied holds a lit light more than 1.5 tiles from the stove's fire, the leap SHALL go at that light and hit nobody; with several, the farthest from the fire. Solo: the lone rider may hold it.

#### Scenario: Solo, a torch held away
- **GIVEN** one offline player at night on a raft whose stove burns
- **WHEN** a leap begins while they hold a lit torch 2 tiles from the stove
- **THEN** it leaps at the torch and they lose no health

#### Scenario: A torch beside the fire
- **WHEN** the torch is half a tile from the stove
- **THEN** the leap goes at the fire and hits the rider beside it

### Requirement: Aloe on a sting
Sábila SHALL cure a jellyfish's sting, on its user or a teammate in reach, and SHALL be usable for the sting alone. Solo: on oneself.

#### Scenario: Solo, stung
- **GIVEN** one offline player at full health with the sting
- **WHEN** they use a sábila
- **THEN** the sting is gone

### Requirement: A weapon that is thrown
A landed hit with a thrown weapon that lands SHALL take one of it from the hand and lay it by what it hit, at the first place a player can stand on back towards the thrower. With no such place, or with nothing in reach, it SHALL stay in the hand. Its damage SHALL follow the thrower's THROWN_DAMAGE factor instead of the melee one. The host decides it and every peer sees it. Solo: one offline player throws and fetches it by the same rules.

#### Scenario: Thrown at a crab
- **GIVEN** a lone player with the old baseball in hand and a land crab five tiles off
- **WHEN** the player attacks
- **THEN** the crab is hurt, the hand is empty, and one ball lies on ground the player can stand on

#### Scenario: Over deep water
- **GIVEN** a target over deep water beyond the sand
- **WHEN** the ball hits it
- **THEN** the ball lies at the edge of the sand

#### Scenario: Nothing in reach
- **GIVEN** a lone player with the ball in hand and no creature within its reach
- **WHEN** the player attacks
- **THEN** the ball stays in the hand

### Requirement: Boobies on the buoy
Two brown boobies SHALL roost on the final approach's buoy, on its deck within 3 tiles of the mast. A player who comes within 8 tiles of one SHALL gain its Ánimo, once a day in all, whether the bird is met here or on a crossing. They SHALL leave in a squall, and SHALL never take, harm or be harmed. No other island gets them and no other creature's place moves. Solo: the same with one player.

#### Scenario: Solo on the buoy
- **GIVEN** one offline player landing on the buoy with Ánimo 50
- **WHEN** they come near the mast
- **THEN** two boobies stand on the deck and the player's Ánimo rises by 5, once that day

#### Scenario: The bar has none
- **GIVEN** the standard final bar
- **WHEN** its creatures are placed
- **THEN** no booby stands on it and every other creature stands where it did

### Requirement: Drift trap in the wind
A drift trap whose data drifts with the wind SHALL be carried the way the weather carries loose things, at up to twice its pace and twice its leash, and never out of the water. Solo: the same.

#### Scenario: Solo, the trade wind
- **GIVEN** a man o' war in the shallows of a 1-player reef
- **WHEN** the trade wind blows for 12 s
- **THEN** it is more than 2 tiles downwind of where it was, still in the water

### Requirement: Drift trap on the sand
When the tide leaves its cell dry, a drift trap SHALL stay where it is, lie still, and sting whoever steps on it unless they wear what its data names (tire sandals), with its retreat time between stings. When the water comes back it SHALL drift again. Solo: the same.

#### Scenario: Solo, a bare foot
- **GIVEN** a man o' war the tide left on the sand
- **WHEN** the only player steps on it barefoot
- **THEN** they take its damage and are stung, once in 6 s

#### Scenario: Tire sandals
- **GIVEN** the same one
- **WHEN** a player wearing tire sandals steps on it
- **THEN** nothing happens

### Requirement: A wary thief
A night thief whose data gives it `wary_tiles` (the ship's rat: 3) SHALL keep that far off every player it is not already next to, for as long as it has somewhere to go, and SHALL leave food alone while one is that near. With nowhere to go it sits where it is. It still holds still and bites a player who walks up to it and stays. One with none (the land crab) minds nobody. The same with exactly 1 player.

#### Scenario: Solo, in its way
- **GIVEN** one offline player standing two tiles from a rat's nest, with coconuts lying by it
- **WHEN** 90 s pass
- **THEN** they are at 100 health and the coconuts are all there; and once they walk away the rat takes one

#### Scenario: Solo, crowding one
- **GIVEN** a rat in a corner and one offline player two tiles off
- **WHEN** they stand there for 5 s, and then step up to it for a second
- **THEN** nothing happens at first, and then it bites them for 3

### Requirement: Ground a thief shuns
A night thief whose data lists `shunned_terrain` (the land crab: a ship's sound and rotten plates) SHALL never step on it, SHALL go for no food that lies on it, and SHALL give up with its tell whoever it was after who stands on it. The tide moves the rest of its ground as ever. The same with exactly 1 player.

#### Scenario: Solo, the galley at night
- **GIVEN** a 1-player night, food on a ship's deck 4 tiles from a land crab and food on the sand 9 tiles from it
- **WHEN** 130 s pass
- **THEN** the crab was never on the plates, the food aboard is all there, and the food on the sand is not

#### Scenario: Solo, climbing aboard
- **GIVEN** one offline player whom a land crab has just pinched
- **WHEN** they step onto the ship's deck
- **THEN** it gives them up, and 20 s later they have lost nothing more

### Requirement: A called hunter hurries
A shark called to a place (the freighter's engine room) SHALL swim there, and to a swimmer it finds on the way, at its speed times its data's `called_speed_mult` (El Tigre: 2), until it is there or has somebody to circle. Its circle, its tell and its strike are its usual ones. One offline player is the host.

#### Scenario: Solo, the fin comes fast
- **GIVEN** one offline player over the engine and El Tigre 20 tiles away
- **WHEN** a dive counts
- **THEN** she swims five tiles a second until she circles them, and 5 s into the circle they are unhurt

### Requirement: Pelican
The `pelican` SHALL use `catch_thief`: one on a beach cell of every island past the sandbar and the coast cays (its station). By day a player waiting at a line (not diving) within 10 tiles of the station draws it to hover over them; while it hovers within 1.5 tiles of that spot it counts the current wait, shown as its drawn windup filling, and the count starts again when the player lets go. When a fish bites on the line after it has watched 5 s, it takes the fish at 30% (the bait is spent either way) and goes on watching the same player. At night it stays at its station and takes nothing. It takes only a fish off the line: never the spear's or the net's catch, nor food on the ground or in hand. More players bring no more pelicans.

#### Scenario: A lone fisher waits too long
- GIVEN one offline player with no lure and no Pesca practice fishing with a line from the shore by day under the pelican
- WHEN 10 fish bite with the dice set so the bird's roll succeeds on 3
- THEN the player lands 7 fish and the pelican, still over them, has taken 3

#### Scenario: Reeling fast
- GIVEN one offline player with a lure (a 4 s wait) fishing under the pelican
- WHEN a fish bites
- THEN the pelican has watched less than 5 s and the player lands the fish

#### Scenario: Fishing at night
- GIVEN one offline player fishing with a line at night near the pelican's station
- WHEN a fish bites
- THEN the pelican stays at its station and the player lands the fish

### Requirement: Catch thief spawning
A spawn rule with `own_dice` SHALL roll its chance, its count and its spots from a stream seeded with the run seed, the island and the creature id, and SHALL roll its chance once per island stay. When a creature spawns on an island, the creatures it lists in `replaces_creature_ids` SHALL be removed from that island and SHALL NOT spawn on it again during that stay.

#### Scenario: The pelican and the frigatebird never share a cay
- GIVEN a solo run on a reef cay whose rabihorcado roll succeeds
- WHEN the island's creatures spawn
- THEN there is one rabihorcado and no pelican, and no later phase brings the pelican back

#### Scenario: Adding the birds moves no other roll
- GIVEN the same run seed and island with and without the pelican and rabihorcado files
- WHEN the island's creatures spawn
- THEN every other creature spawns in the same place

#### Scenario: The first islands have no catch thief
- GIVEN the sandbar furnished with its creatures
- WHEN it starts
- THEN there is no pelican and no frigatebird on it

### Requirement: Sea creatures of the crossing
From the third island's crossing on, a crossing SHALL be able to roll the remora, a jellyfish bloom and (at night) the needlefish; from the fifth island's crossing on, also the hammerhead and (rarely, once a run) the sperm whale. No crossing creature SHALL ride along off the sandbar or the coast cay. The crossing creature roll SHALL use the crossing's real distance band: islands 1 and 2 COAST, 3 and 4 MID, 5 FAR and the last FINAL.

#### Scenario: The band follows the island
- **GIVEN** a journey of six islands
- **WHEN** the band is asked for islands 1 to 6
- **THEN** it is COAST, COAST, MID, MID, FAR and FINAL

#### Scenario: Nothing rides off the sandbar
- **GIVEN** one offline player leaving the sandbar
- **WHEN** the crossing launches
- **THEN** no crossing creature rides along

### Requirement: The remora steals fish until shooed
A remora SHALL cling beside the deck and, every steal interval, take one raw or cooked fish from the rider aboard or tied who carries the most. A shoo from a rider within reach SHALL make it let go and swim away; it SHALL take nothing more.

#### Scenario: A lone rider loses a fish, then shoos it off
- **GIVEN** one offline rider carrying two raw fish on a crossing with a remora clinging
- **WHEN** a steal interval passes
- **THEN** the rider carries one raw fish
- **WHEN** the rider shoos it from the deck
- **THEN** it swims off and the rider keeps the last fish

### Requirement: The jellyfish bloom stings in its lane
A jellyfish bloom SHALL drift down a lane near the vessel's course. A rider SHALL be stung as it reaches them and lose health while inside it. A vessel steered out of its lane SHALL pass it unhurt.

#### Scenario: Steering away misses it
- **GIVEN** one offline rider on a crossing with a bloom in the lane ahead
- **WHEN** the rider steers well to one side before it arrives
- **THEN** the bloom passes and the rider is not stung

### Requirement: The needlefish leaps at a fire at night
A needlefish SHALL only leap while the phase is night and the stove burns aboard, and its leap SHALL hit only a rider beside the fire.

#### Scenario: No fire, no leap
- **GIVEN** one offline rider on a night crossing with a needlefish and the stove out
- **WHEN** several minutes pass
- **THEN** it never leaps

### Requirement: The hammerhead only strikes a swimmer who stays in
A hammerhead SHALL never harm a rider aboard or tied. A rider in the water SHALL be stalked and, if still in the water when its circle ends, struck once with bleeding.

#### Scenario: A lone rider who stays aboard is safe
- **GIVEN** one offline rider aboard on a crossing with a hammerhead
- **WHEN** the crossing runs for a minute
- **THEN** the rider loses no health to it

#### Scenario: A lone rider who stays in the water is struck
- **GIVEN** the same rider in the water
- **WHEN** the circle time passes and they are still in the water
- **THEN** they lose health and are bleeding

### Requirement: The sperm whale lifts spirits and rocks the raft
A sperm whale SHALL surface beside the vessel, raise each rider's Ánimo once a run, then dive, its wake taking integrity from the vessel once. It SHALL attack nobody.

#### Scenario: A lone rider sees the whale
- **GIVEN** one offline rider on a crossing with a sperm whale
- **WHEN** it surfaces and dives
- **THEN** the rider's Ánimo rises once and the vessel loses integrity once

### Requirement: Rats in the freighter's hull
Every shipwreck reef (chain `wreck_freighter`) SHALL stand three or four ship rats (`rata`) aboard the freighter. They are a creature posts rule appended after every other: each on her sound decks, within 18 tiles (Chebyshev) of the hull's cell, at least 6 tiles walked from the landing, and more than 1 tile from anything else that stands on the island and from each other. Each nests where it stands. A rat runs the land crab's night-thief machine with three rules of its own data, by day and by night alike (it names no active phases and never leaves):
- Every 30 s it takes one food item lying on the ground within 6 tiles of its nest (`prowl_tiles`) and runs off with it. It never takes a sealed tin (`spared_item_ids`: `canned_food`), and never food a player carries.
- It wanders only within 6 tiles of its nest. A thief whose `prowl_tiles` is 0 (the land crab) roams as before.
- It never enters within 5 tiles of a lit fire, and inside that light it runs out of it.
- It nips a player who stays next to it for 3 damage, once a second, at most `thief_bites` (3) times in its life, then keeps away from players.
- A player holding the galley's caldero within 1.5 tiles of a rat may trap it (a 1 s hold, prompt "Tapar con el caldero" / "Clap the pot over"). The rat is gone, and what it carried goes into that player's inventory (what does not fit falls where it stood). With anything else in hand, or nothing, there is no prompt and the host refuses the interaction.

No other island stands them, and every other rule's posts are where they were before this rule was added. With exactly 1 player nothing differs: one player traps them alone with the pot, and keeps food in tins or in the pack.

#### Scenario: Rats by the hull
- **GIVEN** island 5 of `wreck_freighter` built for a 1-player run, offline, for each of run seeds 1 to 40
- **WHEN** its creature posts are placed
- **THEN** three or four rats stand on the ship's sound decks, within 18 tiles of the hull's cell, more than a tile from each other, and every other rule's posts are the ones the island stands without this rule

#### Scenario: Only on the shipwreck reef
- **GIVEN** the shipped posts table
- **WHEN** posts are rolled for a reef, a rocky key, a mangrove, a storm key, a lighthouse key or the final sandbar
- **THEN** no rat stands on them, and their posts are where they were before the rule

#### Scenario: Solo, food by the hull by day
- **GIVEN** exactly one offline player on the shipwreck reef by day, far from the hull, and a coconut lying on a rat's nest
- **WHEN** 32 s pass
- **THEN** the coconut is gone, a rat carries it, and the galley's tins lie where they were

#### Scenario: Solo, and by night
- **GIVEN** the same at night
- **WHEN** 32 s pass
- **THEN** the coconut is gone and the tins are where they were

#### Scenario: A tin is never taken
- **GIVEN** a rat beside a pick-up of 3 tins of canned food
- **WHEN** 120 s pass
- **THEN** the pick-up still holds 3 tins

#### Scenario: Food beyond its prowl is left
- **GIVEN** a rat and a pick-up of coconuts 11 tiles from its nest
- **WHEN** 180 s pass
- **THEN** the pick-up still holds its coconuts, and the rat was never more than 7.5 tiles from its nest

#### Scenario: Solo, the pot traps a rat
- **GIVEN** exactly one offline player holding the galley's caldero beside a rat that carries a coconut
- **WHEN** they hold interact on it
- **THEN** the rat is gone, the coconut is in their inventory, and the caldero is still in their hand

#### Scenario: Bare hands trap nothing
- **GIVEN** exactly one offline player with nothing in hand, or a coconut, beside a rat
- **WHEN** they look at it
- **THEN** no prompt is offered, and an interaction the host receives anyway changes nothing

#### Scenario: Every peer sees the theft and the trap
- **GIVEN** a host and a client on the shipwreck reef by day
- **WHEN** a host rat takes a coconut, and then the host traps a rat under the caldero the client's player holds
- **THEN** the client sees the rats where the host's are, the coconut gone, and one rat fewer

### Requirement: Ambient visitors fly off at a noise
An `ambient` creature with a NOISE counter that answers FLEE or REMOVE SHALL leave when a noise on the session's bus reaches it: the creature lies within the noise's radius, and the radius is at least the counter's `min_noise_radius_tiles`. A noise that falls short changes nothing. An `ambient` creature with no such counter never listens. With exactly 1 player it behaves the same.

#### Scenario: Solo songbird and a noise on the raft
- **GIVEN** a 1-player mid crossing at dawn with the songbird and the booby settled on the deck
- **WHEN** a noise of 4 tiles is made at the deck's centre
- **THEN** the songbird leaves and is gone within 5 s, and the booby stays

#### Scenario: Solo songbird and a noise far off
- **GIVEN** a 1-player crossing with the songbird settled on the deck
- **WHEN** a noise of 3 tiles is made 20 tiles from it
- **THEN** it does not hear it and stays

### Requirement: Songbird and booby
The `pajarito` SHALL ride 10% of mid and far crossings that leave at dawn, and the `pajaro_bobo` 15% of mid, far and final crossings; neither rides off the first two islands. Each settles on a corner of the deck, never attacks, steals or touches the vessel, and gives each player who sees it +5 Ánimo once a day. The songbird leaves at a noise that reaches it; the booby leaves once the weather is a squall.

#### Scenario: Solo rider sees both
- **GIVEN** a 1-player mid crossing at dawn with both birds placed
- **WHEN** they settle and the crossing runs on 20 s
- **THEN** the player's Ánimo rose by 10 once, and their health and the raft's integrity are unchanged

#### Scenario: Solo booby in a squall
- **GIVEN** a 1-player crossing with the booby settled on the deck and the player carrying food
- **WHEN** a squall starts
- **THEN** the booby leaves within 5 s, and the player's food, health and the raft's integrity are unchanged

### Requirement: Raid crabs go round what they may not enter
A raid crab SHALL plan its way round beached rafts, lit fires and the lights that hold it, out and home. With no way round it goes up to the edge and holds there. A crab going home that has not moved for 8 s SHALL dig itself in and leave the island where it stands, with what it carries, so that a raid always ends. Land crabs and feral dogs SHALL plan their way round beached rafts too. The rule holds for exactly 1 player.

#### Scenario: Solo raft on the way home
- **GIVEN** a 1-player night, a beached raft on the straight way between a released raid crab and its nest
- **WHEN** the crab marches on the player and is then called home
- **THEN** it reaches the player and later its nest, and never came onto the raft

#### Scenario: Solo no way home
- **GIVEN** a 1-player night, a raid crab called home whose nest lies inside a lit fire's light
- **WHEN** it has stood still for 8 s
- **THEN** it leaves the island there and never entered the light

#### Scenario: Solo, the food behind the raft
- **GIVEN** a 1-player night, a land crab, and food on the ground with a beached raft on the straight way to it and open sand round her
- **WHEN** 90 s pass
- **THEN** the food was taken, and the crab never came onto the raft

### Requirement: El Tigre circles the yachts
On a yacht graveyard the host SHALL give the island's El Tigre, spawned by her own rule, the six yachts as her beat: while she hunts nobody she swims to each in turn, in order round their middle, over and over, and driven off she comes back to it. Her hunt, tell, strike and drive-off are unchanged, and a shark with no beat patrols as it did. With no El Tigre on the island nothing is posted. The same holds for exactly 1 player.

#### Scenario: Solo, she keeps to the yachts
- **GIVEN** a yacht graveyard at island 5 with one offline player ashore
- **WHEN** two minutes pass
- **THEN** El Tigre has swum within 1.5 tiles of all six yachts and has never been more than 18 tiles from the nearest

### Requirement: A creature of the island lets go of a rider
A creature of an island SHALL NOT count a player who rides a crossing among its players: one that holds them SHALL let go, and it SHALL neither bite nor go for them. The crossing's own creatures SHALL still find its riders, and the island's creatures those still on it. Solo: the one player who leaves is let go the same.

#### Scenario: Solo, seized and gone by the board
- **GIVEN** one offline player in the crocodile's grip with a tabla de vela in the trade wind
- **WHEN** they leave by the board
- **THEN** they are let go, take no further damage and do not bleed, and the crocodile stays in its channel

#### Scenario: One leaves, one stays
- **GIVEN** a party of two, one of them aboard a crossing
- **WHEN** the creatures look for players
- **THEN** the island's find only the one ashore and the crossing's only the rider

### Requirement: A boss's bar says what that boss is doing
The line under a bodied boss's bar SHALL be that boss's own, taken from its data in the session's language by what every peer already holds: asleep, else about to hit, else its brain's state, else furious under half its health, else its usual line; a moment it has no line for falls to the next. El Viejo's SHALL say that he guards the boat, that his jaws are open (in the warning colour), that they have shut and it is time to hit or go, that he went hunting and the boat is alone, that he is coming back, that he was driven off, and that he sleeps. El Tigre's SHALL also warn, in that colour, while it circles a swimmer, that it is about to bite and where to hit it, and as it strikes. No two bosses share a line. The same for any party size and with exactly 1 player, offline.

#### Scenario: Solo beside the skiff
- **GIVEN** a 1-player run on the mangrove key, offline, with El Viejo lying by the skiff
- **WHEN** the player comes into his reach
- **THEN** the bar goes from "Cuida el bote: al que se arrima, lo muerde" to "¡Abrió la boca! ¡Échate pa'trás!", and to "Cerró la boca: dale ahora, o vete" once he has bitten

#### Scenario: Solo in the water with el tigre
- **GIVEN** a 1-player run on the shipwreck reef, offline, with the player swimming
- **WHEN** el tigre circles them, and then raises its fin to strike
- **THEN** the bar reads "Le da vueltas al que nada: ¡pa' la orilla!", then "¡Viene! ¡Dale en el hocico!"

#### Scenario: The boat is free
- **GIVEN** El Viejo gone hunting at dusk, with the player near him
- **WHEN** the bar shows
- **THEN** it reads "Se fue a cazar: el bote 'tá solo"

### Requirement: What a tip says works
The tip, note or place description about a creature or a piece of ground SHALL name only what works against it in the game, in both languages: a way past it, what it eats, where it waits and what tells its strike. A tip SHALL NOT give a creature's own behaviour (leaving, coming closer, making a sound) that it does not have. Solo and offline the texts are the same.

#### Scenario: Solo shuffles past a stingray
- **GIVEN** one offline player who has read the stingray's note
- **WHEN** they shuffle over it crouched, and later walk back over it upright
- **THEN** it does not sting the first time, has not moved, and stings the second, as the tip says

#### Scenario: Solo swims over urchins
- **GIVEN** one offline player in the shallows, barefoot
- **WHEN** they swim over the urchins
- **THEN** they are pricked, and neither the tip nor the note says swimming is a way across

### Requirement: Many creatures ask cheaply and choose the same
A creature looking for food or prey SHALL ask how far a thing is before anything costlier about it, and SHALL choose what it would by asking everything of every thing. A creature's warning SHALL be drawn again only while there is one to show, and once to clear it.

#### Scenario: The food it may not take is nearer (1 player)
- **WHEN** the nearest food is one the crab spares or outside its rounds
- **THEN** it goes for the nearest one it may take, or for none

#### Scenario: A quiet creature (1 player)
- **WHEN** a creature neither winds up nor gives up
- **THEN** its tell draws nothing, and draws at once when a windup starts

### Requirement: A dodge counts on every line
A strike with a tell at a player who joined SHALL land no sooner than that player's line, there and back, after its tell is full: `windup` stays at 1 for that time and the strike then lands by its own rules, on whoever is still in its reach. The host SHALL measure the line from the newest of its physics steps each of the client's messages says it has seen, as the mean and usual unevenness of about the last half second, and wait at most 0.35 s. An animal that travels while it warns (the sharks, the hammerhead, the needlefish) SHALL arrive when it always did and hold only its harm. The soldiers' hold before a capture and the boat's before a haul SHALL last that much longer. For the host's own player, and so solo, nothing waits: every strike lands as its tell fills.

#### Scenario: A friend steps back in time on a slow line
- **GIVEN** a client whose messages answer 0.2 s late and a moray with a 0.7 s tell that has risen at them
- **WHEN** their step out of its reach comes to the host 0.8 s after it rose
- **THEN** the moray, which was drawn striking at 0.7 s, bites the air

#### Scenario: A friend who stays
- **GIVEN** the same client and moray
- **WHEN** they stand where they are
- **THEN** it bites 0.9 s after it rose, as hard as ever

#### Scenario: A friend who gets ashore as the shark strikes
- **GIVEN** a bleeding client in the water whose line is 0.2 s there and back, and a reef shark whose circle ends
- **WHEN** it is at them with its jaws out and they are out of the water before 0.2 s are over
- **THEN** it has bitten the water, and swims off

#### Scenario: Solo
- **GIVEN** one offline player next to a moray, a land crab or a released raid crab, or circled by a shark
- **WHEN** its tell is full
- **THEN** it strikes on that frame

#### Scenario: A message that lies
- **GIVEN** a client that always says it has seen the host's first step only
- **WHEN** an animal strikes at it
- **THEN** the strike waits 0.35 s and no more

### Requirement: A warned shark that dies brings no pass
When the reef shark of a crossing's shark pass is gone before the strike without having been shooed, the pass SHALL bite nobody and hit no vessel, and the crossing SHALL go on. It is the same with exactly 1 player.

#### Scenario: Solo, the shark dies first
- **GIVEN** a 1-player raft crossing at integrity 100 whose warned reef shark circles before a strike at 5 s
- **WHEN** the shark is killed and the crossing passes 5 s
- **THEN** the raft is still at 100, no reef shark shows, and no error is printed

### Requirement: Land crabs keep out of the water
A land crab SHALL NOT step into water of any kind, shallows included, whatever it is doing, and SHALL leave food that lies there. It SHALL NOT pinch a player who stands in the water, however near. One the tide catches is put on the nearest dry ground, as any stranded creature is ("Navigation follows the tide"); one that stands in the water for any other reason SHALL walk to the nearest dry ground within 8 tiles before anything but fleeing a light. The ship's rats are not held by this. The same with exactly 1 player, offline.

#### Scenario: Solo, into the water
- **GIVEN** exactly 1 offline player ankle-deep in the first cell of water, and three land crabs on the sand beside them
- **WHEN** 30 s pass
- **THEN** the player has lost no health, and no crab has set foot in the water

#### Scenario: Solo, the tide comes in
- **GIVEN** a land crab on sand that the tide covers
- **WHEN** 3 s pass
- **THEN** it stands on dry sand

#### Scenario: Solo, one that stands in the water
- **GIVEN** a land crab standing in the shallows with dry sand within 8 tiles
- **WHEN** 3 s pass
- **THEN** it stands on dry sand

### Requirement: No raid in the hurricane
While a weather the raid's tuning names as a den weather blows (`den_weather_ids`: the storm key's hurricane), the crab nest SHALL send no wave out. The night's wait stands still and goes on after it. A wave standing at the nest goes in, and warns again from the start 20 s after the weather ends. A wave that is out is called home at once. Every other weather leaves the raid as it was. With exactly 1 player nothing differs.

#### Scenario: Solo, a night in the hurricane
- **GIVEN** a 1-player island at ramp stage 3, offline, with the hurricane blowing as night falls
- **WHEN** the raid's delay and 60 s more pass, and then the hurricane ends and the delay passes
- **THEN** no raid crab came out while it blew, and then 6 stand at the nest with their warning

#### Scenario: Solo, the storm comes in during the warning
- **GIVEN** a 1-player island whose wave stands at the nest
- **WHEN** the hurricane comes in, 120 s pass, and it ends
- **THEN** the wave went in and nobody was bitten, and 20 s after the storm it warns again for its whole time

#### Scenario: Solo, the storm comes in during the raid
- **GIVEN** a 1-player island whose wave has left the nest
- **WHEN** the hurricane comes in
- **THEN** every raid crab goes back to the nest and none is left on the island

#### Scenario: Solo, a squall holds nothing
- **GIVEN** a 1-player island with a squall blowing as night falls
- **WHEN** the raid's delay passes
- **THEN** the wave stands at the nest with its warning

### Requirement: A beached raft is a refuge
A beached raft SHALL shelter a player who stands anywhere on her as she is drawn (six tiles by three, on the side and as far up the beach as she lies, her back edge included), or within 1.25 tiles of the cell she sails from. No raid crab, land crab or feral dog SHALL come onto that ground, and none of them SHALL bite, pinch or rob a player who stands there, nor take food that lies there. One that stood there as she was finished, or that the tide put there, SHALL walk off her before anything else, whoever is aboard, and a land crab dry-shod; with no way off, it goes on as it is and still reaches nobody aboard. Only a finished raft of the party's own is a refuge: one still being built shelters nobody, nor does another crew's. The dominoes night's feast still takes all that was left uncovered, and the ship's rats go where they went. The host decides, as before. The same with exactly 1 player, offline.

#### Scenario: Solo, a night at the far end
- **GIVEN** exactly 1 offline player with 2 coconuts, standing on a beached raft at the end farthest from the cell she sails from, at night, with a released raid crab
- **WHEN** 60 s pass
- **THEN** the player has 100 health and 2 coconuts, and no crab has come onto the raft

#### Scenario: Solo, the crabs of the beach
- **GIVEN** exactly 1 offline player standing there, and five land crabs on the sand round the raft
- **WHEN** 60 s pass
- **THEN** the player has lost no health; back on the sand, a crab beside them pinches

#### Scenario: Solo, finished over a crab
- **GIVEN** a raid crab on the sand where a raft is finished
- **WHEN** 8 s pass
- **THEN** it stands off the raft; and the same with the player aboard and food in the bag, whom it neither follows on her deck nor harms

#### Scenario: Solo, on her back edge
- **GIVEN** exactly 1 offline player with 2 coconuts standing on the planks drawn behind her cells, a land crab and a released raid crab on the sand behind her
- **WHEN** 60 s pass
- **THEN** the player has 100 health and 2 coconuts

### Requirement: Land crabs keep to ground they can use
Land crabs SHALL come out only on cells they may stand on as the ground is at that moment: under a king tide, on the sand the sea has left, and never under a beached raft. A land crab that finds no way to a piece of food (water, or a raft with no way round her, between them) SHALL let it be for 20 s and go for the next, or wander; after that it looks again, so food behind a ford is taken once the ford is dry. Only a search for that food tells it so, not one it made to get somewhere else. The same with exactly 1 player, offline.

#### Scenario: Solo, a king tide's night
- **GIVEN** exactly 1 offline player on the crescent sandbar, on a run with the king tide, as night falls
- **WHEN** the land crabs come out
- **THEN** none of them stands in the water

#### Scenario: Solo, food across a channel
- **GIVEN** exactly 1 offline player, a land crab, a coconut across a band of shallows from it, and another farther off on its own side
- **WHEN** 90 s pass
- **THEN** it has taken the one on its side; and once the shallows are dry it takes the other

### Requirement: The crabs in the rain
The line shown as a raid's wave leaves its nest ("The raid is announced") SHALL name only what saves the player under the weather of that moment. Under a weather that puts fires out it names the water and no fire; in one that also hurts whoever is out in it, the hurricane, it says to hit them and sends nobody into the sea; under any other it names the water or a fire. Each of the three has at least three ways. With exactly 1 player, offline, the same.

#### Scenario: Solo, crabs in a squall
- **GIVEN** exactly one player, offline, on an island whose wave stands at the nest while a squall falls
- **WHEN** the wave leaves
- **THEN** the notice row sends them to the water and names no fire to stand by

#### Scenario: Solo, crabs in the hurricane
- **GIVEN** the same player, in the hurricane
- **WHEN** the wave leaves
- **THEN** the notice row tells them to hit the crabs, and sends them neither to the water nor to a fire

#### Scenario: Solo, a dry night
- **GIVEN** the same player under a calm sky
- **WHEN** the wave leaves
- **THEN** the notice row names the water or the fire

### Requirement: A nest under water
While the cell of the crab nest is under water, the night raid SHALL NOT start: its delay stands still and goes on when the nest is dry. If the sea covers the nest during the warning, the gathered wave SHALL be gone at once, and the raid warns again from the start 20 s after the nest is dry. If it covers the nest while the wave is out, the wave SHALL be called home, and those with no way home dig in where they stand. A nest the tide can put on dry ground near is moved there and raids as ever. With exactly 1 player, offline, the same holds.

#### Scenario: Solo, no crabs over open water
- **GIVEN** a 1-player run on an island whose land is all under water, at night
- **WHEN** the raid's delay would be over
- **THEN** no raid crab appears and the notice row says nothing of crabs; once the sand is dry again the raid comes

#### Scenario: Solo, the sea covers the warning
- **GIVEN** a 1-player raid whose wave stands at its nest
- **WHEN** the sea covers the nest and all the land
- **THEN** the wave is gone and the warning with it

#### Scenario: Solo, the sea covers the way home
- **GIVEN** a 1-player raid whose wave has left the nest
- **WHEN** the sea covers all the land
- **THEN** no raid crab is left 9 s later

### Requirement: A first sight in the rain names no fire
A creature whose first sight tells the player to go to a fire SHALL have another line for the rain, in both languages and under 70 characters, which does not. The player SHALL say that one while it rains. The needlefish's first sight SHALL speak only of a stove that already burns, since nobody can light one at sea. Solo, offline, the same.

#### Scenario: Solo, mosquitoes in a squall
- **GIVEN** exactly one player, offline, who meets their first mosquitoes while it rains
- **WHEN** they say so
- **THEN** the line sends them to the water, and says that no fire will light

### Requirement: A creature's marks are seen across a room
Whatever is drawn over a creature to warn (the mark of an attack that comes, a crab's claws, the dots of one that waits or is hungry, the strokes of one that rustles, the rings of a bark) and the drops of one that bleeds SHALL be at least 2 pixels of the picture thick, the marks inside a dark outline of their own, whatever the size of the letters. It is the same with exactly 1 player, offline.

#### Scenario: Solo, a bite that comes
- **GIVEN** exactly 1 player, offline, with "Normal" letters, and a creature about to bite
- **WHEN** its mark shows
- **THEN** the mark's bar is 2 pixels wide inside its outline

#### Scenario: Solo, a wounded one
- **GIVEN** exactly 1 player, offline, and a creature that bleeds
- **WHEN** a drop falls from it
- **THEN** the drop is 2 pixels wide

### Requirement: A pack is called once
A land crab SHALL call its kind as its chase of a player begins, and not at each pinch, and at most the number its data gives; one that was called SHALL call nobody while it is after them. One that nobody called, and that comes to pinch as a place is free, begins a chase of its own and calls too. One that has given its pinches SHALL answer no call, and takes no place among those who do; struck by a player, it still calls its kind ("Struck"), though it wants no more of anybody itself. Solo: the same with one offline player.

#### Scenario: Solo, one pinch and the next
- **GIVEN** exactly 1 player, offline, beside a land crab with four more within its call
- **WHEN** it pinches them three times
- **THEN** its first pinch brings at most two, and its second and third bring nobody

#### Scenario: One that had enough
- **GIVEN** exactly 1 player, offline, and three crabs near the one that pinches, the two nearest with all their pinches given
- **WHEN** it calls
- **THEN** the third comes
