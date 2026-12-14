# creatures-ai

## Purpose
Creature definitions and state-machine AI for every threat in `docs/BESTIARY.md`. Study: Brogue `Monsters.c` for Dijkstra-map movement and flee/approach logic; DCSS `mon-behv.cc` for behavior flags.

## Requirements

### Requirement: Creature resource
Each creature SHALL be a `.tres` with: id, sprite, health, speed, damage, domain (land/shallow/deep), spawn rules (chain, time of day, weather, tide), behavior id, loot. Adding a creature requires no script change.

#### Scenario: New creature from data only
- GIVEN a new creature `.tres` with id, sprite, health, speed, damage, domain, spawn rules, behavior id and loot
- WHEN the game loads resources
- THEN the creature spawns per its rules and no script was changed to add it

### Requirement: Behavior state machines
Behaviors SHALL be implemented as reusable state machines in `game/scripts/ai/`: `patrol_circle_strike` (sharks), `hidden_ambush` (eels, crocodile), `pack_swarm` (barracuda), `drift_trap` (man o' war), `night_thief` (crabs), `swoop_steal` (gulls, frigatebird), `gas_cloud` (mosquitoes), `grab_drag` (crocodile), `static_hazard` (ants, manchineel), `ambient` (sperm whale, pelican, songbird, booby), `perch_ride` (the final gull).

#### Scenario: Shared ambush behavior
- GIVEN an eel and a crocodile
- WHEN they are spawned
- THEN both use the same `hidden_ambush` state machine from `game/scripts/ai/`

#### Scenario: Shared ambient behavior
- GIVEN a songbird and a booby, each with `ambient` and no other script
- WHEN a solo player's mid crossing spawns both
- THEN both use the same `ambient` state machine and each gives its +5 morale once a day to that player

### Requirement: Shark targeting
Sharks SHALL only strike a target that is bleeding or has energy < 20, or one that is ALONE when the shark strikes on ALONE (the bull shark); otherwise they circle for 6–10 s and leave. ALONE holds when no other player and no living companion is within 5 tiles of the target. A noise event that reaches a shark striking on ALONE makes it leave for 20 s instead of investigating. A thrown raw fish SHALL decoy all sharks within 8 tiles for 10 s. (Defines docs/BESTIARY.md #16.)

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
The crocodile grab SHALL drag 1 tile/s toward deep water; three weapon hits within 5 s by teammates release the player (the old crocodile needs six). In any party size the grabbed player may mash interact: each second first rolls a 50% escape, and only a failed roll costs that second's 10 health. The grab, its damage and the mash are the same for every party size. (Changes docs/BESTIARY.md "Sea crocodile".)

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
- WHEN the player mashes and the first roll succeeds
- THEN the player is released at 20 health, the same as in co-op

### Requirement: Bosses
Tiger shark, old crocodile and the cutter SHALL be set-piece encounters with a trick (drive-off, dusk window, go dark), not kill targets. The hurricane and the Straits are weather bosses in `weather-daynight` and `crossing`.

#### Scenario: Cutter is escaped, not killed
- GIVEN the cutter encounter
- WHEN the party goes dark
- THEN the encounter ends through that trick; the cutter is not a kill target

### Requirement: Noise and smell
Creatures SHALL subscribe to a world event bus that the island's session owns on the host: `noise(pos, radius)` and `blood(pos)` events drive investigation, and lighting a fire raises `smoke(pos)`, the bus also listing every lit fire. A noise's radius is in tiles, times the noise multiplier of the place it is made (a cave doubles it). Only the host raises and hears events; one offline player is the host. Patrols subscribe to `smoke` and `noise`.

#### Scenario: Blood draws investigation
- GIVEN a creature subscribed to the world event bus
- WHEN a `blood(pos)` event fires
- THEN the creature investigates `pos`

#### Scenario: A data effect makes the noise
- **GIVEN** a solo player holding an item whose use carries a noise effect of radius 15 tiles
- **WHEN** they use it on open sand
- **THEN** the bus carries one `noise` event at the player's position with radius 15

#### Scenario: A cave doubles a noise
- **GIVEN** a place whose noise multiplier is 2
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
When a crocodile's drag reaches deep water before the grab ends, the crocodile SHALL death-roll: the player takes 20 damage and starts bleeding, and the grab ends there.

#### Scenario: Solo player dragged into deep water
- GIVEN a 1-player run whose player, at 60 health after the lunge, is grabbed 2 tiles from deep water and does not mash
- WHEN the drag reaches deep water after 2 s
- THEN the player takes 20 damage (40 health), starts bleeding and is released in deep water

### Requirement: Boa grab
The boa grab SHALL constrict the player for 10 health/s for up to 5 s. Two weapon hits by teammates free the player. In any party size the grabbed player may mash interact: each second first rolls a 50% escape, and a success frees them before that second's damage. (Defines docs/BESTIARY.md #30.)

#### Scenario: Solo player mashes free of a boa
- GIVEN a 1-player run whose player at 40 health is grabbed by a boa
- WHEN the player mashes, the first roll fails and the second succeeds
- THEN the player is released after 2 s at 30 health

#### Scenario: Solo player who never escapes
- GIVEN a 1-player run whose player at 60 health is grabbed by a boa
- WHEN every mash roll fails for 5 s
- THEN the player is released at 10 health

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
Land crabs SHALL spawn at night, 6 per beach (4-connected, 8+ beach cells) times the party scaling, and leave at dawn. Each takes 1 food item per minute from the nearest food pick-up on the ground. A crab never enters within 5 tiles of a lit fire. A fire lit at night start halves the crabs spawned and one lit later sends half the living crabs away (rounded down). A crab pinches a player who stays next to it for 5 damage, once a second, at most `thief_bites` (3) times in its life (one night); after the last pinch it runs off for 10 s and from then on it ignores players. A beach's 6 crabs can therefore take at most 90 health: a full-health player who never moves is not killed by land crabs alone. A crab never pinches a player a patrol squad holds (a captive led to the dinghy, sitting in it or aboard the boat) or took. A lone player guards a stash alone with one fire.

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

### Requirement: Seagull swoop and steal
Seagulls SHALL nest in two palms, 2 per palm, from dawn to dusk and perch at night. A gull swoops on food within 8 tiles of its nest (on the ground, or held: the first FOOD slot of a player on land, `Inventory.held_food()`), takes 1 item and flies off for 30 s before returning. A player within 2 tiles who interacts shoos it for 30 s. A gull never takes other slots and never damages anyone. A lone player keeps food by covering it, keeping it from the nests or shooing.

#### Scenario: Solo gull takes one held food item
- GIVEN a 1-player sandbar by day whose player holds 2 coconuts, 4 tiles from a nest palm
- WHEN a gull swoops
- THEN the player holds 1 coconut and the gull flies off for 30 s, and is perched again when they are up

#### Scenario: Solo shoo
- GIVEN a 1-player sandbar by day whose player stands 1 tile from a gull about to swoop
- WHEN the player shoos it
- THEN it flees for 30 s and nothing is taken

### Requirement: Creature navigation
Each island SHALL build two `AStarGrid2D`s from its terrain: a land grid (beach 1, dune 1.5, mangrove 3, shallows 2, deep water solid) and a water grid (deep and shallow water only, cells closer to land than the creature's shore margin solid). A creature moves only on the grid of its domain, air creatures ignore terrain, and each creature recomputes its path at most every 0.5 s. The same holds with exactly 1 player.

#### Scenario: Shark stays in the water
- GIVEN a 1-player sandbar whose player stands on the beach and a reef shark that saw them swim
- WHEN 60 s pass
- THEN every cell the shark occupied was deep or shallow water at least 2 tiles from land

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
The crossing's shark pass SHALL be resolved by a reef shark from `reef_shark.tres` through the `CrossingThreats` hook: it appears at the pass's warning, 5 s before the strike, and circles 1 tile off the side the pass names (crossing "Shooing the shark"). At the strike, unless a rider shooed it, it applies the crossing's choice (a swimmer who meets its strike conditions, else an intact vessel, else nobody) through `bite_swimmer` and `hit_vessel`, then circles for its circle time and leaves; a vessel strike lands 1 tile off the hit deck's (or board's) edge on the side the pass names, never on the planks. A shooed shark leaves at once and bites nothing. The crossing's numbers and "Shark pass event" scenarios are unchanged. With exactly 1 player, the lone player or their raft is the only target. (Adds the crossing tell to docs/BESTIARY.md "Reef shark".)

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

### Requirement: Coast cay creatures
The creature spawner SHALL read the island's chain family from its layout, not assume the sandbar. On the coast cay one reef shark patrols offshore (deep water at least 2 tiles from shore) and land crabs come out on its beaches at night with the same rules and numbers as on the sandbar; there are no gulls, since no palm on it is a nest. Exactly 1 player meets the same creatures.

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
When a crossing launches, the host SHALL roll creatures from every CROSSING spawn rule that matches the departing island's chain family, the distance band, the day phase and the weather. Chance-1.0 rules are always placed within `max_per_run`; at most 2 rolled ones are placed. The plan's beats are rolled first and are unchanged. Clients never roll, and a crossing with 1 player rolls the same way.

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
The `perch_ride` creature SHALL circle for its circle time, then land on its pick. Its first theft roll comes 60 s after it lands; a roll that falls while it is not perched is skipped. A shoo with nobody else aboard makes it circle for 5 s and land on the same rider. If its rider dies, it picks again among the riders aboard. With exactly 1 player, the pick is that player.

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
The `perch_ride` behavior SHALL perch a creature on one player's head for a whole crossing and turn with the player. Interact makes it hop to another head (in solo it circles and lands again, 5 s); if its player falls in it waits overhead. Every 60 s it has a 50% chance to take one held food item (never inventory) without leaving. It never changes speed, drift, threats or the outcome.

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
The `rabihorcado` SHALL use `swoop_steal` on the fishing catch at 20%, flee after one steal, stay airborne and never be catchable, and replace the pelican where it spawns (reef and rock cays, 40%) so two catch thieves never stack.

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
Every player SHALL be warned before a raid crab can bite. While a wave stands at its nest, each peer's HUD notice row reads the tuning's warning line ("¡Ahí vienen los cangrejos!"), which returns after any refusal shown over it, and the tuning's sound plays once as the warning starts; when the wave leaves, the raid line shows for 4 s and the sound plays once more. The text carries all the information; the sound alone carries none. The warning is read from the raid crabs' synced state, so it needs no message of its own and a late joiner sees it. During the warning no raid crab moves or bites. With exactly 1 player, offline, the lone player's own HUD shows it.

#### Scenario: Solo warning precedes the wave by its lead
- **GIVEN** a 1-player island at ramp stage 1 whose warning has just started
- **WHEN** 20.8 s pass, and then 0.5 s more
- **THEN** the 4 raid crabs have not moved and the player is unhurt at the first moment, and they have left the nest at the second

#### Scenario: Solo warning line
- **GIVEN** a 1-player island whose wave stands at the nest
- **WHEN** the player's HUD is read
- **THEN** the notice row reads "¡Ahí vienen los cangrejos!", and reads it again after a refusal shown over it ends

#### Scenario: A client sees the warning and the crabs
- **GIVEN** a host and one client on an island at ramp stage 1, standing together at night
- **WHEN** the host's warning starts, and later its wave leaves
- **THEN** the client has the nest and 6 gathered raid crabs, its notice row reads the warning line and the cue has played once; then its crabs are no longer gathered, the row reads the raid line and the cue has played twice

### Requirement: Raid crab
A raid crab (`raid_crab.tres`, behavior `NIGHT_RAID`) SHALL walk 3 tiles a second on dry land only. Released, it goes for its quarry while that player is alive, out of shelter and either carries food or is within 8 tiles; otherwise for another unsheltered player within 8 tiles, else for the nearest food on the ground outside any fire's light; otherwise it holds. Next to its target for 1 s it bites for 3 health, and takes one food item the player carries, which it carries to the nest. It takes one item from food on the ground the same way. After 2 bites, with food, or when called home it returns to the nest and leaves the island there. It has no spawn rule: only a raid brings it out. The rule holds for exactly 1 player.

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
A lone player SHALL have these counters, each working without a teammate. A raid crab never enters water, and a player standing in water (shallows included) is never bitten or robbed by one. A raid crab never comes within 1.25 tiles of a beached raft, and a player standing within that distance is never bitten or robbed. A raid crab never enters the light of a lit fire (5 tiles), leaves it at once if a fire is lit around it, and never bites or robs a player inside it; the fire shows to patrols as before. A player who carries no food and is more than 8 tiles from every raid crab is not approached; food that was eaten cannot be taken. A raid crab is slower than a walking player and a player who keeps walking is not bitten. A fire needs a workbench as before, so on islands without one the counters are the water, the raft, the food and the walk.

#### Scenario: Solo in the shallows
- **GIVEN** a 1-player island at ramp stage 4, the player carrying 2 coconuts
- **WHEN** the player stands in the shallows from the warning until the raid is over
- **THEN** the player has 100 health and 2 coconuts, and no raid crab ever stood in water

#### Scenario: Solo on the beached raft
- **GIVEN** a 1-player night, the player carrying food and standing on a beached raft, and a released raid crab
- **WHEN** 60 s pass
- **THEN** the player is unhurt, keeps the food, and the crab never came within 1.25 tiles of the raft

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
The nest (`crab_nest.tres`, behavior `NEST`) SHALL be dug by the tuning's rule: on the first terrain of scrub, dune, beach that has a free land cell with no water beside it, walked at least 8 tiles from the landing, at the cell whose walked distance is nearest 14; the same cell every time for a layout. Each night that ends on the island grows it by one, to at most 3; each night of growth adds 2 raid crabs to the next wave. While it is quiet a player may kick it in: a 3 s hold within 1.5 tiles that costs 15 energy (refused with less), gives 1 raw crab and 1 more per night grown, and sets the growth to 0. A kicked nest cannot be kicked again until the next night has ended, and no nest can be kicked while its wave is out. The nest, its state and whether it can be kicked are the same on every peer. One player can do all of it alone.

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
- A land crab chases only after one of its pinches lands; its home is where the chase began; a fire's light over the player also ends the chase. Its pinch cap is unchanged.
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
A creature's data SHALL be able to give it a pack call (`pack_call_tiles`, `pack_call_max`). When such a creature is provoked into a chase (a land crab's pinch landing; a raid crab getting its player in sight), up to `pack_call_max` living creatures of the same kind within `pack_call_tiles`, nearest first, SHALL join the chase of the same player if their own state allows it (not fleeing, carrying, resting or done with players). A creature that joined does not call again. A lone player meets the same rule: the pack is creatures, not players.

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
A creature's data SHALL be able to give it stir rules (`stir`): a radius, a gain per second for a player walking, running or swimming inside it that falls to nothing at the radius, a gain for a noise on the world's bus that reaches it, and a drain. A creature without them is stirred by nothing. The host SHALL keep one meter per such creature, filled only by players it sees moving (a crouch, a crawl, a float, a dive and standing still add nothing) and never by anything a client reports, and SHALL sync the step the meter stands at (calm, rustle, alert, swarm), which every peer draws on the creature. A brain MAY put its creature past stirring: the crab nest is stirred only while quiet.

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
The host SHALL place the creatures of `creature_posts.tres` on an island after it is built, each row rolled once from a stream seeded with the run seed and the island's layout id, on a free land cell of the row's terrain, walked at least the row's distance from the landing and clear of everything that stands on the island. No row places anything on the first island of a run. The island generator and its layout hash are unchanged.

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
A sleeper with stir rules SHALL keep its stir meter running and SHALL wake when the meter reaches the alert step; it never swarms while asleep, and wakes at alert, not past it. There are no hits, so nothing else wakes it but its time running out.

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
A note in use SHALL draw, on its owner's screen only and changing nothing in the simulation: for the crab, the red crab, the reef shark, the skinny dog and the border guard, a small mark over each creature of that kind while its synced state is one the note names (the crab seeking or chasing, the red crabs gathering, the shark investigating or circling, the dog hungry, the guard heading for a point); for the patrol boat, a mark on the beach cell its squad rows to, from the moment the dinghy is lowered until it lands. A note not in use, and a kind whose note gives no perk, SHALL draw nothing. The marks read only state every peer already holds, so a client's marks need nothing from the host, and one offline player sees the same.

#### Scenario: Solo, the guard is marked when he heads for a point
- **GIVEN** exactly one offline player with the border guard's note in use
- **WHEN** a guard's state becomes POINT_SEARCH
- **THEN** a mark shows over him; it is gone when he walks his round again, and never shows with the note out of use

#### Scenario: The landing beach
- **GIVEN** a player with the patrol boat's note in use
- **WHEN** the boat's squad starts rowing in to cell (4, 5)
- **THEN** that cell is marked on their screen until the squad is ashore

### Requirement: Navigation follows the tide
On the host, the island's navigation grids SHALL follow every tide change: a band cell is weight 1 on the land grid, open on the dry grid and solid on every water grid at low tide, and weight 2, solid on the dry grid and open on the water grids (by their margin) at high tide; a chamber cell is rock at low tide and deep water (solid on the land grid) at high tide. A grid built after a turn reads the tide as it stands. The distance to land stays as the island was generated. A creature left on a cell its domains cannot use (land creatures need dry ground, and shallows only if they also wade; water creatures need water of their depth; air creatures are never stranded) is put on the nearest cell it can use within 8 tiles and plans its path again. Clients run no creatures and are sent nothing.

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
A chase by sight SHALL break only when the player is hidden, the weather disables sight, or they are past the soldier's sight length. The soldier then searches where it last saw them and finds any hidden player within `point_search_tiles` (3) of that place; a found player's hiding does not hide them from it while they stay within that distance. A player farther away when the search ends SHALL NOT be found. With exactly 1 player the same holds.

#### Scenario: Solo, hides and moves on
- **GIVEN** a run with exactly 1 player, offline, chased by a soldier 3 tiles behind
- **WHEN** the player crouches in scrub, then runs on to other scrub more than 3 tiles from there and crouches again before the soldier has searched the first place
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
