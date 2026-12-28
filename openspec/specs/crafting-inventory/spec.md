# crafting-inventory

## Purpose
Items, inventory, recipes, identification, durability and stashes. Study: Shattered Pixel Dungeon `items/` and alchemy; DCSS item data files.

## Requirements

### Requirement: Item resource
Each item SHALL be a `.tres` with: id, name (es/en), sprite, stack size, weight, tags (food, water, tool, material, shiny, keepsake, text, secret), use effect, durability, identify group, spawn weight, and a concealment radius in tiles (0 for an ordinary item). The secret tag means only that no discovery, map, marker or AI system ever shows the item and that no item-tag spawn or found-text placement ever picks it (secret-cay), so a secret item's spawn weight is 0; a concealment radius above 0 makes it concealed on the ground until a player comes within that radius. Both work the same with 1 player. (Adds the `secret` tag to docs/ITEMS.md's tag list.)

#### Scenario: Item loaded from data
- GIVEN an item `.tres` with id, name (es/en), sprite, stack size, weight, tags, use effect, durability and identify group
- WHEN the game loads it
- THEN the item exists in game with exactly those values

#### Scenario: A secret, concealed item from data
- GIVEN the broken compass's `.tres`, tagged secret with a concealment radius of 3
- WHEN a solo offline game loads it
- THEN the item has the secret tag, a spawn weight of 0 and a concealment radius of 3, and an ordinary item such as driftwood has neither the tag nor a radius

### Requirement: Inventory
Players SHALL have 12 slots and a weight limit (30). A load in the bag slows nobody and costs a swimmer no more energy. A slot holds one item id and a count up to that item's stack size; items with more than 1 durability do not stack and each keeps its own uses. Each player's inventory lives on the host and is synced to every peer; clients never change it themselves. Inventories are per player, so a solo player carries everything they use.

#### Scenario: Swimming with a loaded bag
- GIVEN a player carrying weight 20
- WHEN they swim until energy reaches 0
- THEN energy drained as with an empty bag and nothing is dropped at energy 0

#### Scenario: Pick up a coconut into an empty inventory
- GIVEN a solo player with an empty inventory standing within 1 tile of a coconut on the ground
- WHEN they press interact
- THEN slot 0 holds 1 coco, the coconut is gone from the ground and the carried weight is the coconut's weight (0.5)

#### Scenario: Stacking and the weight limit
- GIVEN a player whose slots hold coconuts up to the stack size (5) in one slot
- WHEN they pick up one more coconut
- THEN it goes into the next empty slot; and when the pick-up would take carried weight above 30 or no slot can take it, the item stays on the ground

#### Scenario: Another peer's inventory is shown, not owned
- GIVEN a client whose player holds 2 driftwood on the host
- WHEN the client reads its inventory
- THEN it shows the host's 2 driftwood and has no way to change it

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

### Requirement: Identification
An unknown plant (an item with an identify group, which carries the unknown tag) SHALL show its run's look until its party identifies it. Identification is party-wide: once one player learns a plant, every player of the session knows it at once, and it stays known for the rest of the run and, through the profile, for every later run (endings-progression "Identified plants are kept"). Everything here works the same with exactly 1 player, offline.

#### Scenario: Manchineel
- **GIVEN** an unidentified "Fruta verde" that is manchineel, in the bag of a player who is not a Médico
- **WHEN** they eat it
- **THEN** the manchineel is identified for the party and the eater loses 50 health over 60 s

#### Scenario: Solo, one bite names it
- **GIVEN** one offline player holding an unidentified fruit whose look is "Fruta roja" and which is noni
- **WHEN** they eat it
- **THEN** noni is identified and a second noni in their bag shows "Noni" with its own icon

### Requirement: Durability
Tools SHALL lose durability per use; at 0 they break. A raft loses integrity on each landing besides what the sea took: 30 from the first two islands, more further on (crossing "Lashing wear on arrival"). Repair recipes restore.

#### Scenario: Raft after two crossings
- GIVEN a raft at full integrity
- WHEN it crosses from the sandbar and then from the coast cay with no other damage, at Experiencia level 0
- THEN its integrity is 40 of 100

### Requirement: Stashes
Food on the ground SHALL be subject to crab and gull theft. What is tied up, closed or buried (a tied bundle, a closed cooler, a pit) is safe, and what lies on an open bundle or in an open cooler is taken only by the crabs of a night of dominoes.

#### Scenario: Tied bundle
- GIVEN food on the ground and food in a tied bundle
- WHEN crabs and gulls come to steal
- THEN they can take the food on the ground but not the food in the bundle

### Requirement: Shared builds
Build sites (raft, rain catcher, fire) SHALL accept deposits from any player and show progress to all. A build site is placed by the first player who starts a build-site recipe; deposits move matching inputs from the depositor's inventory; work advances only while at least one player works it and its inputs are complete (for a staged build, the inputs of the stage being worked: "Build stages"). One player can deposit everything and do all the work.

#### Scenario: Two players feed a rain catcher
- GIVEN a rain catcher build site
- WHEN two different players each deposit materials into it
- THEN both deposits count toward the build and every player sees the same progress

#### Scenario: One player builds a fire
- GIVEN a solo player holding 3 driftwood and 1 dry grass
- WHEN they place a fire build site, deposit everything and work it for the recipe's time (30 s)
- THEN the fire is built and lit, and 3 driftwood and 1 dry grass have left their inventory

### Requirement: Pick-up
Items on the ground SHALL be picked up through the player-movement interaction (nearest interactable within 1 tile, instant unless the pick-up has a harvest hold or the item is concealed: an item whose concealment radius is above 0 takes the secret tuning's concealed pick-up hold, 1.5 s today, secret-cay). A harvest hold is set by the host when it lays the pick-up, from `crafting_tuning.tres` `harvest_hold_s`, by the pick-up's set ("group") or, first, by "group/item id": a lobster out of its trap 5 s, rope cut off a trap 3 s, a plank off the empty raft 3 s and its rope 4 s, driftwood dragged off the far rocks 3 s, a bunch in the sea grape thicket 1.5 s, on the far arms of islands 5 and 6 a hicaco 1 s and dry grass 1.5 s, one of Ramón's traps 4 s, one of Caridad's drums 3 s. A set that is not named has no hold: the beach's driftwood, the flotsam line, the seep's cups, the dry grass anywhere else and everything on the sandbar and the coast cay are a press. The hold travels with the pick-up to every peer (at most 30 s is accepted), so the HUD's ring shows it; a pick-up put back after a squall or at dawn keeps it. A concealed item with a harvest hold takes the longer of the two. The host applies the pick-up; if the inventory cannot take the item it stays on the ground. Items with pick-up disabled cannot be picked up. Pick-up effects of the item apply to the player who took it. With exactly 1 player every hold is worked alone.

#### Scenario: Solo pick-up
- GIVEN one offline player next to driftwood on the ground
- WHEN they press interact
- THEN the driftwood is in their inventory

#### Scenario: Solo pick-up of a concealed item
- **GIVEN** one offline player within 1 tile of the concealed map, with room in their inventory
- **WHEN** they press interact once, then hold it for 1.5 s
- **THEN** the map is still on the ground after the press and in their inventory after the hold

#### Scenario: Solo lobster out of its trap
- **GIVEN** a 1-player reef, offline, the player standing on a trap's lobster with room in their inventory
- **WHEN** they hold interact for 4.5 s, then 0.8 s more
- **THEN** the lobster is still in the trap after 4.5 s and in their inventory after the rest

#### Scenario: Solo first islands have no hold
- **GIVEN** a 1-player sandbar and a 1-player coast cay
- **WHEN** their pick-ups are laid
- **THEN** every pick-up that is not concealed is taken with a press

### Requirement: Using items
An item's use SHALL check every condition of that `ItemUseData`, apply its effects in order and, if it spends a use, take one use (removing the item at 0 uses and adding its remainder item). A failed condition stops the use without spending anything. A coconut opened with a blade (its first use, 2 s) gives thirst +15, hunger +5 and, as a meal, energy +10, and spends one use of the blade; a coconut cracked without one (its third use, 6 s, no condition, on oneself only) gives thirst +10 and nothing else, and spends no tool. A rain cup gives thirst +25. The use's `time_s` belongs to the caller (the UI holds the button); effects apply when the host receives the use.

#### Scenario: Opening a coconut needs a blade
- GIVEN a solo player holding a coconut and no item with the open-coconut capability
- WHEN they try its first use
- THEN nothing happens and they still hold the coconut; with a knife they drink it, gain thirst +15 and hunger +5 and energy +10, the coconut is gone and the knife has one use less

#### Scenario: Drinking a rain cup
- GIVEN a player with thirst 50 holding a rain cup
- WHEN they drink it
- THEN thirst is 75 and the cup is gone

#### Scenario: Solo cracks a coconut with no knife
- **GIVEN** a solo player, offline, at thirst 40 and hunger 40 holding a coconut and no blade
- **WHEN** the coconut's third use reaches the host
- **THEN** thirst is 50, hunger is 40 and the coconut is gone

#### Scenario: Four players and one knife
- **GIVEN** a 4-player party with one knife and a coconut each
- **WHEN** the three players without the knife use their coconut
- **THEN** each gains thirst +10 without waiting for the knife, and the knife's holder gains +15 and a meal

### Requirement: Fresh-water revives
Only fresh water SHALL revive: coconut, rain cup, still cup, well cup, boiled water, the bag of water and the suero casero. Seawater and rum never revive. A reviving cup used on a downed teammate within 1 tile, or by a player on themselves in a solo last stand or with nobody left standing (survival-meters "Nobody left standing"), stands them up at the survival-meters revive health (30) and then applies its drink effects; used on someone who is standing it does nothing and spends nothing.

#### Scenario: Seawater does not revive
- GIVEN a downed teammate and a player holding a seawater cup and a rain cup
- WHEN the player tries the seawater cup on the teammate
- THEN the teammate stays downed; the rain cup revives them

#### Scenario: Solo last stand
- GIVEN a solo player in a last stand holding a rain cup
- WHEN they use it on themselves
- THEN they stand at 30 health

### Requirement: Workbench
A workbench (a flat rock or a wreck table placed by the level) SHALL be a station and an interactable: a player within 1 tile can craft any known workbench recipe whose inputs and tools they carry, or, carrying any of its materials, place the site of any known build-site recipe whose output is a structure (inventory-hud "Choosing a recipe" refuses it at the list; the host lays any site it is asked for). Crafting sets the crafting state for the hunger drain while it runs, and stops if the player leaves the bench's reach.

#### Scenario: Solo workbench craft
- GIVEN one offline player at a workbench holding a workbench recipe's inputs
- WHEN they craft it and stay for its time
- THEN the output is in their inventory

#### Scenario: Solo places a fire site at the bench
- **GIVEN** one offline player within 1 tile of a workbench, carrying 1 driftwood, standing on a free land cell that is not the bench's
- **WHEN** they choose the fire recipe there
- **THEN** an empty fire site lies on the land cell under them, ready for deposits

#### Scenario: A station that is not a workbench
- **GIVEN** a client within 1 tile of the raft site
- **WHEN** it asks to place a fire site naming the raft site as the station
- **THEN** nothing is placed and nothing changes

### Requirement: Fire
A fire SHALL be a structure built from its recipe (3 driftwood + 1 tinder; 30 s by friction, less with a carried fire-lighting tool). When built it lights: players within 5 tiles get the fire-lit morale bonus (+5), and while lit it counts as company for the night morale drain within 5 tiles. It burns 360 s (12 in-game hours), or the burn time its recipe names (`burn_s`), then goes out as embers that are no company; any player can put it out with a 2 s interaction. A fire under a weather whose data puts fires out (the squall's `fire_extinguish_s`, 5 s) SHALL go out after that many seconds in a row in it. A lone player lights, keeps and loses a fire by the same rules.

#### Scenario: A lit fire keeps a solo player company
- GIVEN one offline player with morale 50 at night, 3 tiles from a fire they built
- WHEN 60 s pass
- THEN morale is still 50; after the fire is put out, 60 more seconds take morale to 45

#### Scenario: A fire burns out
- GIVEN a fire lit 360 s ago
- WHEN the next second passes
- THEN it is out and no longer counts as company

#### Scenario: A squall puts a solo player's fire out
- **GIVEN** one offline player's lit fire
- **WHEN** a squall falls on it for 4.9 s, stops, and then falls for 5 s in a row
- **THEN** the fire still burns after the first 4.9 s and is out after the 5 s

### Requirement: Water structures
A rain catcher SHALL yield rain cups while it rains, in any weather whose data rains (the squall, the hurricane): 1 rain cup into the catcher for every 30 s of continuous rain while it holds fewer than 3, held there until a player takes it; rain that stops restarts the count toward the next cup and keeps the cups already in it, so a whole squall (120 s) leaves 3 in an untouched catcher. This changes `docs/ITEMS.md` and `docs/GAME_DESIGN.md` ("once per squall"). A solar still (`destilador`, "The solar still") SHALL yield 1 still cup for every 150 s of sun while the sun is up (dawn, day or dusk), holding at most 2, which changes the "1 per 12 in-game hours" of `docs/ITEMS.md`. Rain is the climate's own `rain`, written by the sky from the weather's data; the recipe's `produce_on_weather_id` (`squall`) names one weather that always counts. One offline player builds, fills and empties both alone.

#### Scenario: A rain cup fills during a squall
- GIVEN a built rain catcher and a solo player
- WHEN a squall has been falling on it for 30 s
- THEN the catcher holds 1 rain cup and the player can take it

#### Scenario: A whole squall fills three
- **GIVEN** an empty rain catcher that nobody touches, solo and offline
- **WHEN** a squall falls on it for 120 s
- **THEN** it holds 1 cup at 30 s, 2 at 60 s and 3 at 90 s, and still 3 at 120 s

#### Scenario: Taking cups makes room
- **GIVEN** a rain catcher holding 3 cups during a squall
- **WHEN** a solo player takes them and the rain goes on for 30 s more
- **THEN** the catcher holds 1 cup

#### Scenario: Solo, the hurricane's rain
- **GIVEN** one offline player who sets up a packed rain catcher while the hurricane blows
- **WHEN** 30 s pass
- **THEN** it holds 1 rain cup, and while it was empty it read "Vacío: se 'tá llenando."

### Requirement: Host-authoritative crafting
Pick-ups, item uses, deposits, crafts and putting out fires SHALL be requests a player sends to the host; the host checks the sender's own inventory, reach and the recipe, applies the result and syncs it. A client never changes an inventory, a build site or a fire itself. A solo player is their own host and nothing is sent over a network.

#### Scenario: A client's craft is applied by the host
- GIVEN a host and one client at a workbench holding a recipe's inputs
- WHEN the client asks to craft it
- THEN the host consumes the client's inputs and adds the output, and the client sees the same inventory

#### Scenario: A forged request does nothing
- GIVEN a client that asks to craft without the inputs, or to use a slot it has nothing in, on another player
- WHEN the host receives it
- THEN nothing changes

#### Scenario: A downed player cannot craft, deposit or use items
- GIVEN a downed co-op player holding a recipe's inputs and a rain cup, next to a workbench and a build site
- WHEN the host receives their request to craft, deposit or use an item
- THEN the host refuses it and nothing is consumed, while a teammate within reach can still revive them with a rain cup or a coconut and a knife
- AND a solo player in a last stand, who has no teammate, may drink a reviving cup they carry to stand up, but cannot craft, deposit or use any other item

#### Scenario: Going down during a craft, solo
- GIVEN exactly one offline player half way through a bench craft
- WHEN they fall into a last stand beside the bench (the same for a downed, captive or dead player)
- THEN the craft ends, nothing is consumed and nothing is made

### Requirement: Coast cay items as data
Nails (*clavos*), the mirror (*espejo*), aloe (*sábila*) and the lighter (*fosforera*) SHALL be item data files following `docs/ITEMS.md`: nails a material; the mirror a shiny tool whose flash hails the fishing boat at noon (escape-routes "Signal a fishing boat"); aloe a medicine whose 1 s use, on the user or a teammate within reach, stops bleeding and heals 5 health at once (it also cures a burn on the skin and a sting); the lighter a tool with the fire-lighting capability and 20 uses that lights a fire in 1 s instead of 30 s and spends 1 use. All four pass the content check. Exactly 1 player can pick up and use them alone.

#### Scenario: A solo player lights a fire with the lighter
- GIVEN one offline player holding the lighter, 3 driftwood and dry grass beside a fire build site
- WHEN they work the site
- THEN there is no fire at 0.9 s, the fire burns after 1 s and the lighter has 19 uses left

#### Scenario: A solo player uses aloe
- GIVEN one offline player at 70 health with sunburn and bleeding and an aloe leaf
- WHEN they use it
- THEN both statuses are gone, health is 75 and the leaf is used up

### Requirement: Delayed effects
An effect with a delay SHALL apply on the host that many seconds after its source fires, to the same player, counted in that player's own time: the clock stops while their meters do not tick (a rider waiting out of play), and a player who is gone from the session never takes it. A cure effect (a status removed) is interpreted like a meter change. Exactly 1 player takes delayed effects the same way.

#### Scenario: A delayed thirst loss
- GIVEN one offline player and an effect that lowers thirst by 5 after 30 s
- WHEN the effect fires
- THEN thirst is unchanged at 29.9 s and 5 lower at 30 s, once

#### Scenario: The delay waits while out of play
- GIVEN a player with such an effect pending who becomes a waiting rider for 25 s
- WHEN they are back in play
- THEN the effect lands after the rest of its 30 s, not before

### Requirement: Placing a build site
When a player places a build-site recipe at a workbench in their reach, the host SHALL put an empty site of that recipe on the free cell nearest the player within 1 tile whose terrain the recipe allows (any land when it lists none): not the bench's cell and not one holding a structure or a site. The cells the bench's picture hides (beside it, behind it and the corners behind), those on or behind the picture of a sign, a palm, a building or a piece of scenery that stands, and those right behind or right before something built or being built SHALL be taken only when no other cell within 2 tiles is free. An island holds at most one unfinished site per recipe; a second request, or one with no free cell, changes nothing. A solo player places and builds sites alone.

#### Scenario: One unfinished fire
- **GIVEN** one offline player who placed a fire site and has not built it
- **WHEN** they ask the bench for a fire site again
- **THEN** no second site appears, and once the first fire is built they may place another

#### Scenario: A client's request names only the recipe and the bench
- **GIVEN** a client within 1 tile of the workbench
- **WHEN** it asks for a rain catcher site
- **THEN** the host places the site by the client's own player, at a cell the host picks; the request carries no position

#### Scenario: Solo, ordered from behind the bench
- **GIVEN** one offline player standing right behind the workbench
- **WHEN** they choose the fire
- **THEN** its site lies on a cell the bench does not hide

#### Scenario: Solo, the first fire on the first cay
- **GIVEN** one offline player on either shape of the first cay, standing between the workbench and the sign south of it
- **WHEN** they choose the fire
- **THEN** its site lies beside that cell and not on it, and neither the site nor the fire is behind the sign or over it

#### Scenario: Solo at the rental shack
- **GIVEN** one offline player anywhere in reach of the bench in the rental shack
- **WHEN** they choose the fire
- **THEN** its site lies outside the shack's picture

### Requirement: Placed sites on every peer
A site placed at a workbench, its deposits of items and of tags, its progress and the structure it becomes SHALL reach every player in the session, and players who join later get the current state. The structure exists once on every peer and its build effects apply once, on the host. Solo the same.

#### Scenario: One fire, once
- **GIVEN** one offline player who deposits 3 driftwood and 1 dry grass into a fire site placed at the bench, with morale 50
- **WHEN** they work it for 30 s
- **THEN** exactly one fire stands where the site was, it is the only lit fire there, and morale rose by 5 once

#### Scenario: Tag deposits reach a client
- **GIVEN** a host and a client next to a fire site placed at the bench
- **WHEN** the host's player deposits 3 driftwood and 1 dry grass
- **THEN** the client's copy of the site has every input in

#### Scenario: A joiner sees a built fire
- **GIVEN** a host who placed and built a fire at the workbench
- **WHEN** a client joins the run
- **THEN** the client sees the fire where the host built it

#### Scenario: A joiner mid-build
- **GIVEN** a host who filled a fire site and worked it to 50 %
- **WHEN** a client joins the run
- **THEN** the client's copy of the site has every input in and progress 50 %

### Requirement: Drinking the batch's cups and rum
A player SHALL get from each drink of the batch the thirst and other meter changes `docs/ITEMS.md` gives: still cup thirst +40, well cup +30, seawater +10 and then −30 over 120 s, rum thirst +5, morale +15 and energy −10 and then thirst −10 after 60 s. A solo player drinks alone, and the drink is used up.

#### Scenario: A solo player drinks a still cup
- **GIVEN** one offline player with thirst 40 holding a still cup
- **WHEN** they drink it
- **THEN** thirst is 80 and the cup is gone

#### Scenario: A solo player drinks seawater
- **GIVEN** one offline player with thirst 50 holding a seawater cup
- **WHEN** they drink it
- **THEN** thirst is 60 at once, and 120 s later it has lost 30 more than the normal drain alone would take

#### Scenario: Rum has three swigs
- **GIVEN** one offline player holding a full bottle of rum
- **WHEN** they drink from it once
- **THEN** morale rose by 15, energy fell by 10, the bottle has 2 swigs left, and 60 s later thirst falls by 10 once

### Requirement: Which of the batch's drinks revive
The still cup and the well cup SHALL revive like the rain cup: used on a downed teammate within 1 tile, or by a solo player on themselves in a last stand, they stand the player up at 30 health and then apply the drink. Seawater and rum SHALL never revive. This applies "Fresh-water revives" to the new cups.

#### Scenario: A solo last stand on a well cup
- **GIVEN** one offline player in a last stand holding a well cup
- **WHEN** they drink it
- **THEN** they stand at 30 health and the cup is gone

#### Scenario: Rum and seawater never revive
- **GIVEN** one offline player in a last stand holding only rum and a seawater cup
- **WHEN** they try each on themselves
- **THEN** they stay down and both are still in their inventory

### Requirement: Eating the batch's foods
A player SHALL get from each food and edible plant of the batch the hunger and other meter changes `docs/ITEMS.md` gives, and, because it restores hunger, the meal energy (+10). A solo player eats alone, and one unit is used up per meal.

#### Scenario: A solo player eats cooked fish
- **GIVEN** one offline player with hunger 40, energy 40 and health 50 holding 2 cooked fish
- **WHEN** they eat one
- **THEN** hunger is 75, energy is 50, health is 60 and they hold 1 cooked fish

#### Scenario: Guanábana feeds, waters and cheers
- **GIVEN** one offline player with hunger 50, thirst 50 and morale 50 holding a guanábana
- **WHEN** they eat it
- **THEN** hunger is 75, thirst is 65 and morale is 60

### Requirement: Opening canned food
Canned food SHALL need a carried item that opens cans; opening it spends one use of that item, like a coconut and its blade. Without one, nothing happens and the can stays. A solo player opens it alone.

#### Scenario: A solo player and a can
- **GIVEN** one offline player holding canned food and no item that opens cans
- **WHEN** they try to eat it
- **THEN** nothing happens and they still hold the can; with a knife they eat it, hunger rises by 30 and the knife has one use less

### Requirement: Raw food names its cooked form
Raw crab and raw fish SHALL each name the cooked item they become at a fire and the seconds it takes, so cooking needs no recipe. The cooked forms carry no poison risk but the red tide's, on fish (weather-daynight "The red tide").

#### Scenario: Raw fish at a fire
- **WHEN** the raw fish item is read
- **THEN** it becomes cooked fish after 20 s at a fire, and cooked fish poisons nobody outside a red tide

### Requirement: Pliers open cans
The pliers SHALL open canned food like the knife: a player carrying pliers and no knife can eat a can, and opening it spends one pliers use. A solo player opens it alone. (`docs/ITEMS.md` Tools: pliers "open cans".)

#### Scenario: A solo player opens a can with the pliers
- **GIVEN** one offline player with hunger 40 holding canned food and new pliers (50 uses), and no knife
- **WHEN** they eat the can
- **THEN** hunger is 70, the can is gone and the pliers have 49 uses left

### Requirement: The machete opens coconuts
A machete SHALL open a coconut like the knife, spending one machete use per coconut. A solo player opens it alone.

#### Scenario: A solo player opens a coconut with a machete
- **GIVEN** one offline player holding a coconut and a new machete (60 uses), and no knife
- **WHEN** they drink the coconut
- **THEN** thirst rises by the coconut's amount, the coconut is gone and the machete has 59 uses left

### Requirement: Flint and steel light a fire
Flint and steel SHALL be a fast tool for the fire: a player carrying them builds a fire in 10 s of work instead of the recipe's 30 s, and the flint never wears out: spending a use of an item with no use counter counts nothing off, so its slot never shows fewer than 0 uses. The lighter stays the faster tool (1 s, 20 uses) and is the one used when both are carried, whichever slot it is in, unless the flint and steel are in hand. A solo player builds the fire alone.

#### Scenario: A solo player's fire with flint and steel
- **GIVEN** one offline player carrying flint and steel, three driftwood and dry grass, and no lighter
- **WHEN** they build a fire
- **THEN** the fire takes 10 s of work, and the flint and steel are still in their inventory afterwards with no use counted below zero

### Requirement: The conch leaves its horn
Eating the last bite of a conch SHALL leave its shell as a conch horn (*guamo*) in the eater's inventory, if it fits and they carry no horn yet (data, `ItemData.remainder_once`). The horn's one use, "Tocar", is repeatable and carries a noise of radius 15 tiles as data. A solo player gets and keeps the horn alone.

#### Scenario: A solo player keeps the shell
- **GIVEN** one offline player holding 1 conch
- **WHEN** they eat it
- **THEN** the conch is gone and they hold 1 conch horn

#### Scenario: A stack of conchs
- **GIVEN** one offline player holding 2 conchs
- **WHEN** they eat one
- **THEN** they hold 1 conch and 1 conch horn

#### Scenario: Solo, one horn is enough
- **GIVEN** one offline player holding a conch horn and 1 conch
- **WHEN** they eat the conch
- **THEN** they hold 1 conch horn and no second one

### Requirement: Build stages
A build-site recipe SHALL be able to list stages in order, each with a name, its own inputs and its own work time, adding up to the recipe's inputs and time. A deposit takes any of the recipe's inputs. A stage can be worked once its inputs and every earlier stage's are in, and work never passes into a stage whose inputs are missing. Progress stays one shared value; the stage being worked is the one progress has reached. With exactly 1 player, that player works every stage.

#### Scenario: Solo raft waits at a stage
- **GIVEN** a 1-player run, offline, at the raft site, the player holding 2 inner tubes and 3 rope and no driftwood, at energy 100
- **WHEN** they deposit everything and hold interact on the site for 40 s
- **THEN** the first stage, "Amarrar las cámaras", is done after 30 s, the site's progress stays at 30 of 120 s, and the site asks for 4 driftwood for "Armar el piso"

#### Scenario: Everything in at once
- **GIVEN** a 1-player run, offline, whose player deposits 6 driftwood, 2 inner tubes and 3 rope into the raft site
- **WHEN** they hold interact on the site for 60 s
- **THEN** the site's progress is 60 of 120 s and the stage being worked is the third, "Amarrar la baranda"

#### Scenario: A recipe without stages
- **GIVEN** a solo player at a fire site with its 3 driftwood and 1 dry grass deposited
- **WHEN** they work it for 30 s
- **THEN** the fire is built, as before

### Requirement: Held work on staged builds
A staged build SHALL advance only while a worker in reach holds interact on it. Letting go stops the work and keeps the progress; holding again continues where it stopped. Each worker who holds adds their own work, so two workers finish a stage in half the time. A build without stages keeps the rule that a worker in reach works it. With exactly 1 player, that player holds alone.

#### Scenario: Letting go keeps the work
- **GIVEN** a 1-player run, offline, at the raft site with every input in
- **WHEN** the player holds interact for 10 s, lets go and walks away for 20 s, then comes back and holds for 20 s more
- **THEN** the first stage is done and the site's progress is 30 of 120 s

#### Scenario: Two hold together
- **GIVEN** a 2-player run at the raft site with every input in
- **WHEN** both players hold interact on it for 15 s
- **THEN** the first stage is done

### Requirement: Work costs
A build-site recipe MAY name a work cost in energy and thirst per second. Every worker SHALL pay it per second worked, on top of the normal drains. With no energy, a worker works at the recipe's slow-work factor and pays thirst only. The raft: 1 energy, 0.25 thirst, a quarter speed. Solo, that player pays it all. (GAME_DESIGN §4 "building 1/s"; owner Q4 (a).)

#### Scenario: Solo stage at dawn
- **GIVEN** a 1-player run, offline, at dawn, a player at energy 100 and thirst 80 at the raft site with the first stage's inputs in
- **WHEN** they hold interact on the site for 30 s
- **THEN** the first stage is done, their energy is 70 and their thirst is 68.9

#### Scenario: Out of strength
- **GIVEN** a 1-player run, offline, a player at energy 5 and thirst 80 holding interact on the raft site at dawn with every input in
- **WHEN** 10 s pass
- **THEN** the site's progress rose by 6.25 s of work (5 s, then 5 s at a quarter speed), the player's energy is 0 and their thirst is 76.3

#### Scenario: No food left
- **GIVEN** a 1-player run, offline, a player at energy 0 with no food, at the sandbar's raft site at 100 of its 120 s
- **WHEN** they hold interact on it for 80 s
- **THEN** the raft is built, and at night out of the light they launch it

#### Scenario: A free fire
- **GIVEN** a solo player at energy 100 at a fire site with its inputs in
- **WHEN** they work it for its 30 s
- **THEN** their energy is still 100

### Requirement: A use that changes nothing is refused
The host SHALL refuse a use, changing and spending nothing, when none of its effects would change anything for its subject. That means each meter it adds to is already at its cap, or less than 1 point from it (energy's starving cap included), each status it cures is absent, each effect whose limit is used up counts for nothing, an effect for the players nearby is weighed on each of them who can still have it, there is no other effect of another kind (a revive, an item given or taken, a route, a flag, a delay, a change over time or a loss), and the item leaves no remainder. Solo the same, offline.

#### Scenario: Solo sábila with nothing to cure
- **GIVEN** a solo player, offline, at full health who is neither bleeding nor sunburnt and holds sábila
- **WHEN** the use reaches the host
- **THEN** nothing changes and the sábila stays

#### Scenario: A coconut that still feeds
- **GIVEN** a player with full thirst, hunger 80 and full energy, holding a knife and a coconut
- **WHEN** they drink it
- **THEN** hunger is 85, the coconut is gone and the knife has one use less

#### Scenario: Nearly full is full
- **GIVEN** a solo player whose thirst has drained to 99.9, with full hunger and energy, holding a knife and a coconut
- **WHEN** the use reaches the host
- **THEN** nothing changes and the coconut stays

#### Scenario: A remainder still counts
- **GIVEN** a solo player with full hunger and energy, holding a conch and no horn
- **WHEN** they eat it
- **THEN** the conch is gone and its horn is in the inventory

#### Scenario: A forged wasted use
- **GIVEN** a client whose player is at full thirst, hunger and energy and holds a coconut
- **WHEN** it sends that coconut's use anyway
- **THEN** the host changes nothing and the coconut stays

#### Scenario: Solo, a second milordo with no thirst
- **GIVEN** a solo player, offline, at full thirst and 40 Ánimo who had a milordo today
- **WHEN** they drink another
- **THEN** it is refused and stays in the bag

#### Scenario: A song for the friend beside
- **GIVEN** a player at full Ánimo with a solar charger in the sun, and a teammate at 40 Ánimo beside them
- **WHEN** they play it
- **THEN** it is not refused and the teammate's Ánimo rises

### Requirement: Sábila on a teammate
A sábila use sent for a teammate within reach SHALL treat that teammate on the host: their bleeding stops and they gain 5 health, and the user's own meters do not change. A teammate out of reach, or one with nothing to treat (not bleeding, burned or stung, and at full health), is refused and the leaf stays. Solo has no teammate: the lone player treats themself the same way, offline.

#### Scenario: Treating a bleeding teammate
- **GIVEN** a host and a client, the client's player at 60 health and bleeding, and the host's player half a tile away holding sábila, not bleeding
- **WHEN** the host's player uses it on the client's player
- **THEN** the client's player stops bleeding and has 65 health, on the host and on the client, the host's own health is unchanged and the leaf is gone

#### Scenario: A teammate out of reach
- **GIVEN** a bleeding teammate 3 tiles away
- **WHEN** a client sends a sábila use for them anyway
- **THEN** the host changes nothing and the leaf stays

#### Scenario: Solo treats themself
- **GIVEN** a 1-player run, offline, whose player bleeds at 80 health and holds sábila
- **WHEN** they use it
- **THEN** they stop bleeding, have 85 health and the leaf is gone

#### Scenario: Sábila at full health with nothing to treat
- **GIVEN** a solo player, offline, at full health who does not bleed, holding sábila
- **WHEN** the use reaches the host
- **THEN** nothing changes and the sábila stays

#### Scenario: Sábila still heals without a wound
- **GIVEN** a solo player, offline, at 90 health who does not bleed, holding sábila
- **WHEN** they use it
- **THEN** they have 95 health and the leaf is gone

### Requirement: Ground craft
A recipe marked `ground_craft` whose output is a structure SHALL be made with no workbench: the player holds interact where they stand for the recipe's time (or the carried fast tool's time) with every input and tool in their own inventory, and the host puts the finished structure on the centre of the cell under them. The cell must be ground the recipe allows (never water) with no build site, raft or other structure within 1.5 tiles of its centre. The hold is offered only to the player themself, only while it can succeed, and only when no other interactable is in reach. Letting go or walking out of reach of where the press began makes nothing and spends nothing. When it completes the host takes the inputs, spends one use of the fast tool or, without one, the recipe's `ground_energy` from the player, and spawns the structure on every peer; a client never makes it itself. A ground recipe is never placed as a build site and never listed at a workbench. The fogatica (`small_fire.tres`) is the first: 2 driftwood and 1 tinder on beach, dune, rock, scrub, shingle, hammock, cliff or the buoy's steel deck (a cliff cell is ground a player walks on, and a fire is no obstacle, so it closes no way; there it is the cliff fire of escape-routes); 12 s and 10 energy by friction, 1 s with a lighter, 10 s with flint and steel; a fire that burns 150 s and is removed when it goes out, leaving no embers. One offline player makes it alone.

#### Scenario: Solo makes a fogatica on a reef
- **GIVEN** one offline player on a generated reef who picked up 2 driftwood and 1 dry grass there and stands on the beach, with morale 50
- **WHEN** they hold interact for 12 s
- **THEN** there is no fire at 11.9 s; at 12 s a lit fire stands on the centre of their cell, the 2 driftwood and the dry grass are gone, they paid 10 energy and morale is 55

#### Scenario: Solo with a lighter
- **GIVEN** the same player also carrying a lighter with 20 uses
- **WHEN** they hold interact for 1 s
- **THEN** the fire burns, the lighter has 19 uses and no energy was paid

#### Scenario: Not in water and not on the raft's site
- **GIVEN** one offline player carrying the fogatica's inputs
- **WHEN** they stand in the shallows, on the raft's build site, or one tile from it, and hold interact for 13 s
- **THEN** no fire is made and nothing is spent; on the site the press goes to the site

#### Scenario: Walking off drops the hold
- **GIVEN** one offline player 6 s into the hold
- **WHEN** they move 3 tiles away and keep holding for 7 s more
- **THEN** no fire is made and nothing is spent

#### Scenario: The bench is still the bench
- **GIVEN** one offline player carrying 3 driftwood and 1 dry grass beside a workbench
- **WHEN** they press interact
- **THEN** the press goes to the bench, whose list offers the fire and not the fogatica

#### Scenario: A fogatica leaves nothing
- **GIVEN** one offline player's fogatica lit 149.9 s ago
- **WHEN** 0.1 s more passes
- **THEN** it is out and gone, and another can be made on the same cell

#### Scenario: A client makes one
- **GIVEN** a host and a client whose player carries the fogatica's inputs on open beach
- **WHEN** the host completes that player's hold
- **THEN** one lit fire stands there on both peers and the client's inventory shows the inputs gone

#### Scenario: Solo lights one on the cliff
- **GIVEN** one offline player on a generated rocky key's cliff top with 2 driftwood and 1 dry grass
- **WHEN** they hold interact for the recipe's time
- **THEN** a lit fogatica stands on that cliff cell

#### Scenario: Solo on the buoy
- **GIVEN** one offline player on the steel deck, clear of the raft's site, with 2 driftwood and 1 dry grass
- **WHEN** they hold interact for the recipe's time
- **THEN** a lit fogatica stands on their cell and the materials are gone

### Requirement: Feeding a fire
A lit fire in its last `fire_low_s` (60) seconds SHALL burn low, and the host SHALL tell every peer so. A player carrying the feed item (`fire_feed_item_id`, driftwood) who holds interact on a low fire for `fire_feed_hold_s` (1 s) feeds it: the host takes one unit from that player and adds `fire_feed_s` (90 s) to the fire. A fire that is not low, or a player with no feed item, gets the put-out interaction as before. Feeding gives no morale and raises no smoke event. One player feeds a fire alone.

#### Scenario: Solo feeds a low fire
- **GIVEN** one offline player carrying 2 driftwood beside their fogatica with 60 s left
- **WHEN** they hold interact for 1 s
- **THEN** nothing is taken at 0.9 s; at 1 s they carry 1 driftwood and the fire has 150 s left and is no longer low

#### Scenario: A fire burning well is not fed
- **GIVEN** one offline player carrying driftwood beside a fire with 60.1 s left
- **WHEN** they look at what a press would reach
- **THEN** it is the put-out interaction

#### Scenario: A client sees a fire burn low and be fed
- **GIVEN** a host and a client beside the host's fire
- **WHEN** the fire reaches its last 60 s, and then the host feeds it from the client's player
- **THEN** the client's copy burns low and offers the client the feed, and after the feed it is not low and the client's driftwood is one less

### Requirement: Visions from items
An item effect of kind `APPLY_STATUS` whose status is `HALLUCINATING` SHALL be applied by the host: its `chance` is rolled once, and on success it counts as one dose toward forced visions (survival-meters "Forced visions") that start once `count` doses fall within the dose window, lasting the effect's `duration_s` (60 s when it names none). The effect adds nothing to the item's effect line. `APPLY_STATUS` for POISON, SUNBURN and BLEEDING follows "Harm from items"; for any other status it is still skipped. A lone player's items do the same.

#### Scenario: Solo mushroom and rum
- **GIVEN** one offline player
- **WHEN** they eat a beach mushroom on a roll under 0.4, or take two swigs of rum 10 s apart
- **THEN** visions start: 120 s for the mushroom, 60 s for the rum

### Requirement: Cooling food
Coconut water and fruit SHALL lower Calor when eaten or drunk, by the amount their item file states, at once, through the ordinary item-use path: a coconut opened with a blade 20 (for whoever drinks it), a coconut cracked on a rock 10, a guanábana 12, a mango 10, sea grapes 4. Calor never goes below 0. A lowering of Calor counts as a change when a use is checked for doing nothing (crafting-inventory "A use that changes nothing is refused"): a fruit SHALL be usable for its cooling alone while the player has at least 1 Calor to lose, and SHALL still be refused, spending nothing, when it would change no meter and Calor is 0. Solo the same; a lone player cools themself.

#### Scenario: Solo drinks a coconut in the sun
- **GIVEN** one offline player with a knife, a coconut, thirst 50 and Calor 60
- **WHEN** they drink the coconut
- **THEN** Calor is 40 and thirst is 65

#### Scenario: Solo eats a mango only to cool down
- **GIVEN** one offline player with thirst, hunger and energy full, Calor 50 and a mango
- **WHEN** they eat it
- **THEN** the use is accepted and Calor is 40

#### Scenario: Solo has nothing to gain
- **GIVEN** the same player with Calor 0
- **WHEN** they try to eat the mango
- **THEN** the use is refused and the mango stays

#### Scenario: Calor stops at 0
- **GIVEN** one offline player with hunger 50 and Calor 5
- **WHEN** they eat a mango
- **THEN** Calor is 0

### Requirement: Refining recipes
The workbench SHALL offer item recipes that turn gathered junk into raft parts, each a data file: *Torcer soga* (2 dry grass into 1 rope, 20 s), *Trenzar trapos* (2 rags into 1 rope, 15 s) and *Rajar madera dura* (1 hardwood into 2 driftwood, 15 s, with a blade that loses 1 use). Inputs and tool wear are taken only when the craft completes. Solo: one offline player makes each alone.

#### Scenario: Solo twists a rope
- **GIVEN** one offline player at a workbench with 2 dry grass and 80 energy
- **WHEN** they work "Torcer soga" for 19.5 s, and then 0.5 s more
- **THEN** after 19.5 s they still carry 2 dry grass and no rope; after 20 s they carry 1 rope, no dry grass and have 70 energy

#### Scenario: Solo lacks the grass
- **GIVEN** one offline player at a workbench with 1 dry grass
- **WHEN** they choose "Torcer soga"
- **THEN** nothing starts

#### Scenario: Solo splits hardwood
- **GIVEN** one offline player at a workbench with 1 hardwood
- **WHEN** they choose "Rajar madera dura" without a blade, and then with a knife
- **THEN** nothing starts the first time; the second time, after 15 s, they carry 2 driftwood, the knife has one use fewer and they have paid 15 energy

### Requirement: Refining costs energy
A workbench recipe with a work cost SHALL charge its energy for each second worked. With no energy the craft SHALL go on at the recipe's slow-work factor and cost no energy, so it always completes; a factor of 0 stops it. A workbench recipe with no work cost is timed exactly as before. Solo the same.

#### Scenario: Solo twists with no energy
- **GIVEN** one offline player at a workbench with 2 dry grass and 0 energy
- **WHEN** they work "Torcer soga"
- **THEN** the rope is made after 80 s, and their energy is still 0

#### Scenario: A recipe with no cost
- **GIVEN** a workbench recipe of 4 s with no work cost, and a player with 0 energy
- **WHEN** they work it
- **THEN** it completes after 4 s

### Requirement: Scavenging stays faster
Each recipe that makes rope SHALL take at least three times the longest rope harvest hold and at least two units of input, so a rope that lies on the island is always the quicker one.

#### Scenario: The shipped numbers
- **GIVEN** the shipped harvest holds (rope: 3 s off a trap, 4 s off a wreck) and the two rope recipes
- **WHEN** they are compared
- **THEN** each recipe takes 12 s or more and two units

### Requirement: Thrown flare
The flare SHALL be a one-use item whose use throws it: the host takes it from the thrower and puts a burning flare where it lands, which is the farthest point that is not water on the line from the thrower `radius_tiles` along the way they last walked or swam by themselves (down before they ever did); with no such point it lands at the thrower's feet when they stand on dry ground, and when they do not the throw is refused, the flare stays with them and they read "Pa' ese lao cae al agua y se apaga. Acércate a tierra.". It burns `duration_s` (times `wet_burn_mult` as fast under a weather that puts fires out) and then goes. No more than `max_burning` burn at once; one more is refused, stays with the thrower and says so. The client sends only the use; every peer shows the flare where the host put it. One offline player throws it alone.

#### Scenario: Solo throws a flare along the beach
- **GIVEN** one offline player facing east on a beach with 14 dry tiles ahead, carrying one flare
- **WHEN** they use it
- **THEN** they carry none, a flare burns 7 tiles east of them, and after 40 s it is gone

#### Scenario: The sea ahead
- **GIVEN** the same player 2.5 tiles from the water's edge, facing it
- **WHEN** they throw
- **THEN** the flare lands on the last dry point before the water

#### Scenario: A client throws
- **GIVEN** a host and a client whose player carries a flare
- **WHEN** the client uses it
- **THEN** the host works out the landing, and both peers show the flare burning there

#### Scenario: Solo, a swimmer facing the sea
- **GIVEN** one offline player swimming with one flare, no dry ground within 7 tiles the way they face
- **WHEN** they throw it, then turn to the beach and throw it again
- **THEN** the first throw is refused with its line and the flare is still in the bag; the second lands on the beach and burns

### Requirement: Taking a structure down
A recipe MAY name how its finished structure is taken down: `dismantle_s`, the seconds a player holds interact on it, and `dismantle_returns`, the items they get back. A structure whose recipe has no such time SHALL never be taken down. The hold is offered to any standing player in reach while the structure allows it, above the structure's own interaction; letting go early changes nothing. When it completes the host gives the returned items to that player, lays what does not fit on the structure's cell as pick-ups, and removes the structure on every peer; a client never removes it itself. The rain catcher is the first: 3 s, returning one packed kit (`rain_catcher_kit`), and only while it holds no water, so the water is taken first. No teammate is needed: one offline player takes it down alone.

#### Scenario: Solo takes an empty catcher down
- **GIVEN** one offline player beside an empty rain catcher
- **WHEN** they hold interact for 3 s
- **THEN** the catcher still stands at 2.9 s; at 3 s it is gone and they carry one packed kit and no loose tarp

#### Scenario: Water first
- **GIVEN** one offline player beside a rain catcher holding one cup
- **WHEN** they press interact
- **THEN** they take the cup and the catcher stands; a 3 s hold after that takes it down

#### Scenario: No room
- **GIVEN** one offline player carrying 28 of 30 weight beside an empty rain catcher
- **WHEN** they hold interact for 3 s
- **THEN** the catcher is gone and the kit lies on its cell as a pick-up

### Requirement: Packed kit
The packed rain catcher SHALL be one carried item. A player carrying it who holds interact for 1 s on ground the kit's recipe allows (beach, dune, rock, scrub, shingle or hammock; never water), with no build site, raft or other structure within 1.5 tiles, sets up a rain catcher there with no workbench, by the ground craft rule; the kit is spent. That catcher fills in rain and comes down again as a kit like any other. Used from the inventory ("Desarmar", 2 s), the kit is spent and gives 1 tarp and 2 driftwood. A solo player does all of it alone, on a reef as anywhere.

#### Scenario: Solo sets the kit up
- **GIVEN** one offline player carrying a packed kit on open beach
- **WHEN** they hold interact for 1 s
- **THEN** there is no catcher at 0.9 s; at 1 s a rain catcher stands on their cell, the kit is gone, and 30 s of squall put one cup in it

#### Scenario: Solo takes the kit apart
- **GIVEN** one offline player carrying only a packed kit
- **WHEN** they use it
- **THEN** they carry 1 tarp and 2 driftwood and no kit

### Requirement: The net in hand
While an item that net-fishes is the item in a player's hand, interact SHALL do one of these where they stand, offered only to that player and only while they can act:
- **Throw**, when a thieving creature (a night raider or a night thief) that is not tangled is within the tuning's 4 tiles: a 0.4 s hold, pressed before anything else in reach. The host tangles the nearest such creature and every thieving creature within 2.5 tiles of it for 8 s, takes 3 uses off the net and turns what is left into the tangled net in the same slot with its uses; a net with no uses left is gone.
- **Cast**, otherwise, when they stand in shallows, brackish water or on a reef flat: a 5 s hold, pressed only when nothing else is in reach. The host takes 4 energy and one use and adds 0 to 3 raw fish by the tuning's weights, never more than the net's `catch_per_use`; fish that do not fit lie at their feet (lo-que-pico).
While the tangled net is in hand, interact SHALL offer untangling: an 8 s hold after which the slot holds the net again with the same uses. The tangled net neither casts nor throws. Letting go early does nothing and costs nothing. While one of these is offered the ground craft point is not. None needs a bench or a teammate. Solo: one offline player casts, throws and untangles alone.

#### Scenario: Solo casts in the shallows
- **GIVEN** one offline player on a reef standing in the shallows with a net (15 uses) in hand
- **WHEN** they hold interact 5 s and the dice are the best
- **THEN** they carry 3 raw fish, the net has 14 uses and they have 4 less energy

#### Scenario: A hold cut short
- **GIVEN** the same player
- **WHEN** they hold interact 4.7 s and let go
- **THEN** nothing is caught and the net is as it was

#### Scenario: Solo nets a pack
- **GIVEN** one offline player on a beach with a net in hand, a raid crab 2 tiles away, another beside it and a third 12 tiles away
- **WHEN** they hold interact 0.4 s
- **THEN** the two near crabs are tangled for 8 s and the far one is not, and the slot holds a tangled net with 12 uses

#### Scenario: Untangling
- **GIVEN** a player with the tangled net (12 uses) in hand
- **WHEN** they hold interact 8 s
- **THEN** the slot holds a net with 12 uses

### Requirement: Carried lights and their fuel
An item named by a row of `light_tuning.tres` SHALL be a light. While a living player in play, not swimming, has it in hand in a lit phase (the night), it is lit: the host keeps it so, and spends one use of it for every `fuel_unit_s` seconds lit (times `wet_burn_mult` under a weather that puts fires out). At its last use the unit goes and its remainder item arrives (the chismosa leaves a dry chismosa; the torch leaves nothing). A light that is not in hand, or by day, is not lit and burns nothing. Only the host burns fuel; a client sees the uses through its synced inventory. One offline player carries and burns a light alone.

#### Scenario: Solo burns a chismosa dry
- **GIVEN** one offline player at night with a full chismosa (6 uses) in hand
- **WHEN** 44 s pass, then 1 s more, then 225 s more
- **THEN** it has 6 uses, then 5, then the player carries no chismosa and one dry chismosa, and no light is lit

#### Scenario: Not by day, in the bag or in the water
- **GIVEN** one offline player with a full chismosa
- **WHEN** it is day, or the lamp is not the item in hand, or the player swims
- **THEN** no light is lit and no fuel burns

### Requirement: The bidón
The bidón SHALL be an item with 4 uses and two uses of its own, both with no workbench. With a dry chismosa carried, using it takes the dry chismosa, gives a full one and spends one use. Otherwise, with one driftwood and one rag carried, using it takes both, gives a torch and spends one use. With neither it is refused and nothing is spent. At its last use the bidón is gone.

#### Scenario: Solo fills a dry lamp
- **GIVEN** one offline player with a bidón (4 uses) and a dry chismosa
- **WHEN** they use the bidón
- **THEN** they carry a chismosa with 6 uses, no dry chismosa, and the bidón has 3 uses

#### Scenario: Nothing to fill
- **GIVEN** one offline player with a bidón and nothing else
- **WHEN** they use it
- **THEN** it is refused and the bidón keeps its uses

### Requirement: Setting a light down
A lamp or torch SHALL offer "Poner": the host takes the unit in hand out of the inventory and lays it as a pick-up where the player stands, with the uses it had. Lying there in a lit phase it is lit and burns its own fuel at the same rate; dry, it is replaced by its remainder item. Picking it up gives it back with the uses left. It is refused, changing nothing, where the player stands in water, and the line reads "Ahí hay agua: eso va en tierra.". A client never lays it itself.

#### Scenario: Solo sets a lamp down and takes it back
- **GIVEN** one offline player at night whose chismosa has 4 uses
- **WHEN** they use "Poner", wait 45 s and pick it up
- **THEN** a chismosa lay lit at their feet, and they carry it again with 3 uses

### Requirement: Light recipes and the raft's lamp
The workbench SHALL list *Chismosa* (1 broken bottle, 1 rag, 15 s: a dry chismosa) and *Mechón* (1 driftwood, 1 rag, 1 dry grass, 10 s: a torch). The raft SHALL take the fitting *Farol* (1 chismosa, 1 rope): a beached raft with it is a light in a lit phase that burns no fuel, and at sea rocks and debris do 0.9 of their damage at any hour and, in a lit phase, the lamp lights the deck and shows them sooner (crossing "The raft's lamp at sea").

#### Scenario: A raft with the farol is lit at night
- **GIVEN** a beached raft whose fittings include the farol
- **WHEN** it is night
- **THEN** a light stands on the raft; without the fitting, or by day, none

### Requirement: Trap
The trap (`nasa.tres`) SHALL be a ground recipe: 2 driftwood and 1 rope, 8 s, on beach, dune, rock or shingle, offered while the rope is the item in the player's hand, with no bench. A player with a food item in hand SHALL bait an empty or robbed trap by interacting (1 s): one unit leaves the stack and lies in the trap as an ordinary food pick-up, which anything that steals food from the ground may take and which a lit fire's light protects as it does any food. A baited trap whose bait is gone SHALL become robbed at once. At the step from night to dawn, a trap whose bait lay in it for at least the tuning's 60 s of night SHALL lose the bait and hold the catch of the bait's row in the bait table (the row with no bait for a food without one): nothing by the row's odds, else a count between the row's two numbers, plus the tuning's extra when the bait was podrido. A player SHALL take the catch by interacting (2 s), what fits; a player may take the bait back before dawn. The host decides all of it; the trap's state, bait and catch SHALL reach every client. Solo: one offline player sets, baits and empties it alone.

#### Scenario: Solo sets and baits a trap on a reef
- **GIVEN** one offline player on a reef with no workbench, carrying 2 driftwood, with 1 rope in hand
- **WHEN** they hold interact 8 s on the beach, then interact with the trap with 2 raw fish in hand
- **THEN** a trap stands there, they carry 1 raw fish, no rope and no driftwood, and 1 raw fish lies in the trap as food on the ground

#### Scenario: Dawn brings the bait's catch
- **GIVEN** a trap baited with raw fish that lay there through 60 s of night
- **WHEN** dawn comes and the row's odds hold
- **THEN** the bait is gone and the trap holds 1 lobster, which the player takes with a 2 s hold

#### Scenario: A short night settles nothing
- **GIVEN** a trap baited 30 s before dawn
- **WHEN** dawn comes
- **THEN** the trap is still baited

#### Scenario: Thieves rob it
- **GIVEN** a baited trap at night
- **WHEN** a creature takes the bait from the ground
- **THEN** the trap is robbed, dawn brings nothing, and it can be baited again

#### Scenario: Rotten bait brings more
- **GIVEN** a trap baited with podrido raw fish through the night
- **WHEN** dawn comes and the row's odds hold
- **THEN** the trap holds 2 lobsters

### Requirement: Recipes of a background
A recipe MAY name the backgrounds that know it (`RecipeData.backgrounds`). A recipe that names none SHALL be known to every player. A recipe that names some SHALL be known only to players of those backgrounds and to players the run has taught it. A player SHALL be offered, at a workbench, at a raft and as a ground craft, only recipes they know, and the host SHALL refuse to start any other recipe for them whatever the request says, spending nothing. Working a build site or a raft job a teammate opened is not gated. No recipe a run needs to be won (the raft, a mend, a fire, a water structure, the refining recipes) SHALL name a background. Solo: one offline player has their own background's recipes, what the run teaches them, and every recipe a run needs. Co-op: each player is checked by their own background, so a mixed party covers more.

#### Scenario: A solo Médico makes suero and no maracas
- **GIVEN** one offline player whose background is Médico at a workbench with 2 cocos, 1 driftwood and 1 salt
- **WHEN** the host is asked for Maracas de coco, then for Suero casero
- **THEN** the first starts nothing and spends nothing, and the second starts and, 12 s later, gives 1 suero casero

#### Scenario: Every background can win
- **GIVEN** each of the six backgrounds in turn, alone and offline
- **WHEN** the player's known recipes are listed
- **THEN** the raft, its mend, the fire, the fogatica, the rain catcher, twisting rope, braiding rags and splitting hardwood are all there, and exactly one recipe that names a background

#### Scenario: The host checks a client's own background
- **GIVEN** a host who is a Mecánico and a client who is a Médico at the bench with the inputs
- **WHEN** the client asks the host for the Músico's recipe
- **THEN** nothing starts on the host, and the client's own recipe starts when asked

### Requirement: Learning a recipe in a run
An effect of kind TEACH_RECIPE SHALL make its subject know the recipe it names for the rest of the run; with the target PARTY or ALL_PLAYERS every player of the session learns it. Learning happens on the host, is told to the peer that owns the player, and is never kept between runs. Teaching a recipe the player already knows, or an id that is no recipe, changes nothing. An NPC's favour and a found text MAY carry the effect: Ramón's favour teaches the party to salt the catch, and the mechanic's page teaches its reader the caulking and is not used up, so it can be handed to a teammate. Solo: the one player learns from both alone.

#### Scenario: Ramón teaches a solo Médico
- **GIVEN** one offline Médico on the first reef who has met Ramón and carries 2 driftwood
- **WHEN** they hand the wood over
- **THEN** Ramón says how the catch is salted, and the player can now make Salar la pesca and still no maracas

#### Scenario: The page teaches and stays
- **GIVEN** one offline Maestro carrying the mechanic's page
- **WHEN** they read it
- **THEN** they know Calafateo, the raft's list offers it, the page is still in their inventory and the notice row reads "Aprendiste: Calafateo"

### Requirement: A found page
The run SHALL lay each found text of `found_pages.tres` as a pick-up beside its point of interest, on a dry cell a player can walk to, on the first islands of the run that have that point (as many as the entry says; the mechanic's page: one, beside the empty raft). The host lays it after the island loads; the island's shape and its other pick-ups do not change. An island that loads again gets its page again. Solo and co-op are the same.

#### Scenario: Once a run, beside the first empty raft
- **GIVEN** one offline player
- **WHEN** they reach the sandbar, the coast cay, the first reef and the second reef
- **THEN** only the first reef has the page, within 6 tiles of its empty raft; restarting that reef lays it again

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

### Requirement: Salting
The salt item SHALL have one use per raw catch it salts (fish, lobster, crab): with that catch carried, a 4 s use takes one unit of it and one salt and gives one salted catch (`pescado_salao`), which never spoils. Only a catch that is not podrido is salted: the sound stack is the one taken when both are carried. With none of them carried the use is refused; with only podrido catch carried the refusal says salt does not save it. The Pescador's craft (*Salar la pesca*) SHALL take the same three raw catches (the `CATCH` tag), never cooked food, a pot or land meat. No recipe that asks for an input by tag takes podrido food. It needs no bench and no fire. Solo: one offline player salts alone.

#### Scenario: Solo salts a lobster on a reef
- **GIVEN** one offline player on a reef carrying 2 salt and 1 lobster
- **WHEN** they use the salt
- **THEN** they carry 1 salt, no lobster and 1 salted catch, which is still fresh 5000 s later

#### Scenario: Solo carries only a rotten fish
- **GIVEN** one offline Pescador carrying salt and 1 podrido raw fish
- **WHEN** they use the salt, or open *Salar la pesca*
- **THEN** both are refused and the fish is still podrido in the bag

#### Scenario: The pot is not the catch
- **GIVEN** one offline Pescador carrying a sancocho in the first slot and a sound raw fish in the second
- **WHEN** they craft *Salar la pesca*
- **THEN** the raw fish becomes a salted catch and the sancocho is untouched

### Requirement: Ground craft in hand
A ground recipe that lists `ground_in_hand_ids` SHALL be offered only while one of those items is the item in the player's hand (the selected slot), and SHALL be tried before the ground recipes that list none. A ground recipe that lists none is offered as before, whatever is in hand, when no in-hand recipe can be made.

#### Scenario: Wood alone offers no rack
- **GIVEN** one offline player on a beach carrying 2 driftwood, with nothing in hand
- **WHEN** the ground craft point is asked
- **THEN** it offers nothing; with 2 raw fish in hand it offers the drying rack

### Requirement: Drying rack
The drying rack (`tendedero.tres`) SHALL be a ground recipe: 2 driftwood, 6 s, offered while raw fish, lobster or crab is in the player's hand, on any land, with no bench. A player with an item that dries (`dries_into`) in hand SHALL hang that stack on it by interacting, up to the tuning's 4 units of one item; a stack already podrido is not hung. While it is day, no rain falls from any weather (the squall's, the hurricane's), no fog lies and no norte's grey sky (`weather-daynight` "The norte's grey sky") covers it, the hung food dries for the item's `dry_time_s`; adding more restarts that time. Night, rain, fog and the grey sky SHALL NOT dry it. What hangs keeps spoiling until it is dry, and food that rots first never dries: the rack says so and it is taken down as it is. A player with nothing to hang takes what hangs: the dried item once dry, else the food as it is. The rack's item, count, dried state and whether what hangs has rotted SHALL reach every client. Solo: one offline player builds, hangs and collects alone.

#### Scenario: Solo dries the catch on a reef
- **GIVEN** one offline player on a reef with no workbench, carrying 2 driftwood and 2 raw fish in hand
- **WHEN** they hold interact 6 s, hang the fish, and 180 s of clear day pass
- **THEN** the rack holds 2 dried fish, and taking them gives 2 salted catch

#### Scenario: Night and rain do not dry
- **GIVEN** a rack with 2 raw fish hung
- **WHEN** 180 s of night pass, then 180 s of day under a squall
- **THEN** the fish is not dry

#### Scenario: The grey sky does not dry
- **GIVEN** a rack with 2 raw fish hung on a reef at the norte's cloud level
- **WHEN** 180 s of clear day pass
- **THEN** the fish is not dry

#### Scenario: Solo, a rotten fish at the rack
- **GIVEN** one offline player with a podrido raw fish in hand beside an empty rack
- **WHEN** they press
- **THEN** nothing is hung, the fish stays in the hand and the rack reads "Eso ya 'tá podrío: no se seca."

#### Scenario: Rotted before it dried
- **GIVEN** a host and a client by a rack whose fish turns podrido in the night
- **WHEN** either looks at it, by day as well
- **THEN** both read "Se pudrió ahí tendío: ya no se seca.", and a press takes the rotten fish down and frees the rack

### Requirement: The pot
A pot (`caldero`, the remainder of an eaten can) SHALL be set on any lit fire whose roasting sticks hold nothing, a ground fire included, by a player who has it in their hand, with one press and no workbench. While it stands there, a press with an ingredient in hand SHALL put one unit of it in (one use of an item with uses), up to the table's most (3); one that is opened with a tool goes in only as "What opens a can" says. With at least the table's least (2) in it and either nothing in hand or a full pot, holding interact for the table's cook time (4 s) SHALL cook: the host reads the dish and its units from the cook tags of what went in (`game/resources/caldero.tres`), gives them to the cook (what they cannot carry lies by the fire) and empties the pot, which stays on the fire. With nothing in hand and less than a cook in it, or once the fire is out, a press SHALL give back what is raw in the pot as it went in and then the pot. Over a raft's tin stove that has gone out, a player with something in hand who can light it SHALL be offered that instead (escape-routes "El fogón de lata"). A fire that leaves nothing SHALL leave the pot and what was in it on the ground when it goes out. With any other item in hand the pot SHALL offer nothing, so the fire's own prompts answer. The pot and what is in it are host state every client sees; a client never cooks. One offline player does all of it alone.

#### Scenario: Solo cooks on a reef
- **GIVEN** one offline player on a generated reef with no workbench, standing at a fogatica they lit, carrying the pot, 1 raw crab, 1 raw fish and 1 salt
- **WHEN** they press with the pot in hand, then with the crab, the fish and the salt in hand, and then hold interact 4 s with nothing in hand
- **THEN** nothing is cooked at 3.5 s; at 4 s they carry 2 sancocho salao, the crab, the fish and the salt are gone, and the pot still stands on the fire

#### Scenario: A tool in hand leaves the fire alone
- **GIVEN** a pot with 2 fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing and the fire's put-out prompt answers

#### Scenario: A fogatica dies under the pot
- **GIVEN** a pot with 1 fish and 1 salt in it on a fogatica
- **WHEN** the fogatica goes out
- **THEN** the pot, the fish and the salt lie on the ground where it stood

#### Scenario: The pot waits for bare sticks
- **GIVEN** one offline player at a lit fire with a raw fish roasting on its sticks, holding the pot
- **WHEN** they look at the fire
- **THEN** the pot offers nothing; once they take the fish off, the pot can be set

#### Scenario: Solo, a can for the pot
- **GIVEN** one offline player at a pot on a lit fire, a can of meat in hand and nothing that opens it
- **WHEN** they look at the pot and press
- **THEN** a row says "Te falta con qué abrir la lata." and the can stays in hand; with pliers in the bag the row is gone, the can goes in, the pliers wear by one use and the empty can comes with the dish

### Requirement: Dishes come from cook tags
What a mix becomes SHALL be read from a data table, never from a recipe per dish. Each ingredient row gives an item its cook tags; a FOOD item with no row counts as plain food; an item of the identify game, a dish of the pot and anything that is not food and has no row never go in. The dish rows are tried in order and the first whose `all_of`, `any_of` and `none_of` tags match the mix is the dish; a matching row gives one unit per ingredient of substance. Any other mix, and any mix a *podrío* unit went into, SHALL give one unit of the bad dish, which still restores hunger but less than half of a good serving. Shipped rows: a seasoning with catch, meat or plain food gives sancocho sazonao (Ánimo); salt with catch, meat or plain food gives sancocho salao (keeps at least twice as long); fruit (mango, coconut, grapefruit) with no catch, meat, plain food or salt gives compota (cools); catch, meat or plain food with no fruit gives sancocho. No dish carries a chance of poison.

#### Scenario: Salt keeps, seasoning cheers, fruit cools
- **WHEN** the table is asked for fish + salt, fish + sea grapes, and mango + coconut
- **THEN** it answers sancocho salao, sancocho sazonao and compota

#### Scenario: A bad mix still feeds
- **WHEN** a solo player cooks fish with mango, or fish and salt where the fish was podrío
- **THEN** they get 1 mazacote, which restores 12 hunger against the sancocho's 38

#### Scenario: The pot does not play the identify game
- **GIVEN** a player with an unnamed plant in hand at a pot on a lit fire
- **THEN** the pot does not offer to take it

#### Scenario: Solo, two grapefruits
- **GIVEN** one offline player at a pot on a lit fire with two grapefruits
- **WHEN** they cook them
- **THEN** they get compota, and a grapefruit with a fish gives the bad dish

### Requirement: Recipes only the run gives
A recipe with `taught_only` SHALL be known to no player at the start of a run, whatever their background: the crafting list does not show it and the host starts no craft of it. A player makes it only once the run taught it to them or lent it to them. It is never set on a recipe a run needs to be won. The first is `raft_amarre`, a mend worked at the raft (1 rope, 10 s, +45 integrity), so it can be made on a reef, which has no workbench.

#### Scenario: Nobody starts with the lashing, solo
- **GIVEN** 1 player, offline, of any background
- **WHEN** their known recipes are listed and the host is asked for `raft_amarre`
- **THEN** the list does not hold it and the host returns no recipe

### Requirement: Lent recipes
A TEACH_RECIPE effect whose param is `lend` SHALL lend its recipe to each player it lands on for `count` makes, on the host. A lent recipe is known like a learned one and the crafting list shows the makes left after its name ("Amarre marinero (2)"). Each make of it by that player spends one (a raft job when the player opens it, a bench craft when it completes); after the last the player no longer knows it. A second loan of the same recipe adds its makes, up to 9. A recipe the player already knows for good is not lent; a recipe on loan that the run then teaches is known for good and loses its count. The owning peer alone is told, in the message that already carries what it has learned; a client cannot lend itself a recipe, and a malformed entry from the host is dropped. Nothing is kept between runs. The same for exactly 1 player offline, with nothing sent.

#### Scenario: Two makes, solo
- **GIVEN** 1 player, offline, lent the lashing for 2 makes, at a raft with 10 integrity
- **WHEN** they open the mend twice, each finished and the raft set back to 10
- **THEN** each mend leaves the raft at 55, the count goes 1 then 0, the recipe is no longer known and a third job does not open

#### Scenario: A bench craft spends a make
- **GIVEN** 1 player, offline, lent a recipe for 1 make
- **WHEN** the crafter completes it
- **THEN** the recipe is no longer known

#### Scenario: Loans add and learning ends them
- **GIVEN** a player lent the lashing for 1 make and then for 2
- **WHEN** the run teaches them the lashing
- **THEN** they had 3 makes, then know it for good with no count, and a new loan is refused

#### Scenario: A loan reaches the client
- **GIVEN** a host and a client
- **WHEN** the host lends the client's player the lashing for 2 makes and one make is then spent
- **THEN** the client's own copy shows 2 makes and then 1, and the host's own player does not know the recipe

#### Scenario: The effect's words
- **GIVEN** a favour whose effect lends the lashing for 2 makes
- **WHEN** its line is asked in Spanish and in English
- **THEN** it reads "Presta: Amarre marinero (2 usos)" and "Lends: Sailor's lashing (2 uses)"

### Requirement: Wet hands
While a player is soaked, the time they take to light a fire SHALL be the soak tuning's factor of the ordinary time, for the recipes the tuning names (the bench's fire and the fogatica), by friction or with a fast tool. No other recipe is slowed, and the fire is never refused. The prompt's ring and the host's hold read the same synced status. It works the same for one player alone.

#### Scenario: A soaked fogatica
- **GIVEN** one offline soaked player carrying a fogatica's inputs
- **WHEN** they hold interact to make it
- **THEN** the hold is 1.5 times the dry hold

#### Scenario: Other work
- **GIVEN** a soaked player
- **WHEN** they build a rain catcher
- **THEN** it takes the ordinary time

### Requirement: Sealed bundle
A player SHALL be able to tie up to 4 whole inventory stacks into one inventory slot, a sealed bundle (`jaba_amarrada`), with no workbench. The open bundle (`jaba_abierta.tres`) is a ground recipe: 1 cloth and 1 rope, 3 s, offered while the cloth is in the player's hand. A press on it with a stack in hand puts that whole stack on it; a keepsake, a secret item and a bundle never go on it. With nothing in hand that can go on it, or once it holds 4, holding interact 2 s ties it and the bundle goes to that player's inventory as one slot (refused, changing nothing, with no free slot or past the weight limit). An empty open bundle is taken down for its cloth and rope. The bundle weighs its own weight plus what it holds. While it is sealed nothing counts, takes or uses what is inside: it is not food to a gull, a raid crab or a night thief, recipes and item uses do not see it, and it changes hands whole; only a capture's confiscation reaches inside. It floats: the king tide and the hurricane's surge leave a bundle lying on the sand, or buried in a pit they flood, where it is, with what is tied in it. Opening it is the bundle's use (1.5 s on the use button): each stack that fits comes out as it went in (count, uses left, freshness) and what does not fit stays tied; when the last one is out the bundle is gone and 1 cloth is left. A use that would bring nothing out is refused with its own line. The host owns the contents and sends them with the inventory to the player who carries it. One offline player makes, fills, ties and opens a bundle alone.

#### Scenario: Solo ties a bundle on a reef
- **GIVEN** one offline player on a generated reef with no workbench, carrying 1 cloth, 1 rope, 2 raw fish and 1 coconut
- **WHEN** they hold interact 3 s with the cloth in hand, press with the fish in hand, press with the coconut in hand, and hold interact 2 s with nothing in hand
- **THEN** nothing is tied at 1.7 s of the last hold; at 2 s they carry one bundle holding the 2 fish and the coconut, the cloth and rope are gone, and the open bundle has left the ground

#### Scenario: Nothing robs it
- **GIVEN** a player whose only food is 2 raw fish tied in a bundle
- **WHEN** a gull looks for food in their hand, or a thief takes up to 5 food
- **THEN** neither finds any, and the fish are still in the bundle

#### Scenario: Opening with no room
- **GIVEN** a player with a bundle of 2 stacks and every other slot full of things that do not stack with them
- **WHEN** they hold the use button on the bundle
- **THEN** the use is refused and the bundle is still sealed; after one slot is freed, one stack comes out and the other stays tied

#### Scenario: A capture searches the bundle
- **GIVEN** a captured player with a lighter and a fish tied in a bundle
- **WHEN** the capture takes the fire sources
- **THEN** the lighter is gone and the fish is still in the bundle

#### Scenario: Solo, the king tide leaves it
- **GIVEN** one offline player who left a tied bundle and a rope on the sandbar's open sand
- **WHEN** the king tide comes in
- **THEN** the rope is gone, and the bundle lies in the shallows where it was left

### Requirement: Freshness inside a bundle
Food tied up in a sealed bundle SHALL keep spoiling per stack, on the host's clock, at its kind's pace: the kind's spoil factor times the pace of food carried loose.

- The jaba's factor is 1: a bundle keeps thieves out, not time.
- The cooler's factor is 0.5: food keeps twice as long in it ("The cooler").
- A bundle keeps its kind's pace wherever it is: carried, in a raft's cajón, buried in a pit.
- A bundle whose item names no kind turns at the jaba's pace.

Solo: the same with one player.

#### Scenario: Fish rots in the bundle
- **GIVEN** a solo player with 1 fresh raw fish tied in a bundle
- **WHEN** 100 s pass
- **THEN** the fish has 100 s less freshness; after its whole `spoil_s` more it comes out podrío

#### Scenario: Fish keeps in the cooler
- **GIVEN** a solo player with 1 fresh raw fish (900 s) in a closed cooler
- **WHEN** 100 s pass
- **THEN** the fish has 50 s less freshness
- **AND** it comes out podrío only after 1,800 s in the cooler

#### Scenario: The cooler keeps its pace in the cajón
- **GIVEN** a closed cooler holding 1 fresh raw fish, stowed in the raft's cajón
- **WHEN** 100 s pass
- **THEN** the fish has 50 s less freshness

### Requirement: Bundles on the wire
In the inventory the host sends (one entry per slot, `[id, count, uses]`, with a fourth number for a stack that spoils), a slot that holds a sealed bundle SHALL carry instead a fourth element that is the list of the stacks inside it in that same form. A reader takes at most 8 stacks of a bundle, leaves out a malformed one, and never reads a bundle inside a bundle; a malformed slot stays empty.

#### Scenario: A forged bundle
- **WHEN** a client reads a slot whose list holds a string, a short array and 40 valid stacks
- **THEN** the junk is left out and at most 8 stacks are kept

### Requirement: A remainder with no room
When the last use of an item leaves a remainder item and the player's inventory cannot take it (no slot, or the weight limit), the host SHALL lay the remainder on the ground where the player stands, as an ordinary pick-up that every player sees and anyone may take. It SHALL NOT be lost without a trace on an island. An item given by a use's effect (the packed kit taken apart, the milordo) SHALL follow the same rule: the units that do not fit lie at the feet of the player who gets them. On a crossing, where nothing can lie on the ground, what does not fit SHALL float beside the deck of the player who gets it for the sea's float time (crossing "What the sea takes"); only a rider of a crossing with no deck loses it. A remainder that fits goes into the inventory as before. With exactly 1 player, offline, the rule is the same.

#### Scenario: Solo, an empty can and a full bag
- **GIVEN** one offline player on an island with two canned foods in one slot and every other slot full
- **WHEN** they finish one can
- **THEN** one can is left in its slot, and a pot lies on the ground where they stand

#### Scenario: Room in the bag
- **GIVEN** a player with one canned food and empty slots
- **WHEN** they finish the can
- **THEN** the pot is in their inventory and nothing is laid on the ground

#### Scenario: Solo takes a kit apart with a full bag
- **GIVEN** one offline player on an island with a packed rain catcher and every other slot full
- **WHEN** they take it apart
- **THEN** the tarp and both sticks are in their bag or on the ground where they stand

#### Scenario: Solo, an empty can at sea
- **GIVEN** one offline rider on a raft with every slot full
- **WHEN** an item leaves a pot they have no room for
- **THEN** the pot floats astern of the deck, theirs to take back while it floats

### Requirement: The solar still
The solar still (`destilador.tres`) SHALL be a ground recipe: 1 plastic jug and 1 nailon, 3 s, offered while either is in hand, on the packed kit's ground (beach, dune, rock, scrub, shingle or hammock), with no bench. It counts sun only while the sun is up (the dawn, day and dusk phases), with no rain falling, in no fog (`weather-daynight` "What fog hides"), under no norte's grey sky (`weather-daynight` "The norte's grey sky") and on a cell with no shade; night, rain, fog, the grey sky and shade pause it and keep what it counted. A press takes the cups that fit. Its cups SHALL reach every client.

#### Scenario: Solo sets up a still on a reef and drinks from it
- **GIVEN** one offline player on a reef with no workbench, carrying a plastic jug in hand and a nailon, at the start of the day phase
- **WHEN** they hold interact 3 s on open beach and 150 s of clear day pass
- **THEN** a still stands on their cell, the jug and the nailon are gone, it holds 1 still cup, and a press puts the cup in their bag

#### Scenario: Night, rain and shade do not distil
- **GIVEN** a still that has counted 100 s of sun
- **WHEN** 300 s of night pass, then 120 s of squall in the day phase
- **THEN** it holds no cup, and 50 s of clear day after that give it 1

#### Scenario: Two at most
- **GIVEN** a still nobody empties
- **WHEN** 600 s of clear day pass
- **THEN** it holds 2 still cups

#### Scenario: A still in the shade
- **GIVEN** a still standing on a shaded cell (a reef's cave)
- **WHEN** 300 s of clear day pass
- **THEN** it holds no cup

#### Scenario: Under the norte's grey sky
- **GIVEN** one offline player's still on a reef whose norte level has reached the cloud level (2)
- **WHEN** 300 s of clear day pass
- **THEN** it holds no cup and shows no drops

### Requirement: Taking the still down
A still that holds no cup SHALL be taken down by the rule of "Taking a structure down" in 2 s, giving back the plastic jug and not the nailon, which tears. A still holding water gives the water first. One offline player takes it down alone.

#### Scenario: Solo takes an empty still down
- **GIVEN** one offline player beside an empty still
- **WHEN** they hold interact for 2 s
- **THEN** the still is gone and they carry 1 plastic jug and no nailon

### Requirement: Distilling seawater
At a pot that stands empty on a lit fire (a ground fire, a bench fire or the raft's tin stove), a player with a plastic jug in hand SHALL distil by holding interact for the pot table's 10 s, while the fire has more than the table's 60 s of burning left (the pot's `hot`, which the host sets and every client sees). When the hold completes the host takes 60 s off the fire's burning and gives the player 1 still cup (it lies by the fire when it does not fit); the jug stays in hand. With 60 s or less of burning left, or with anything in the pot, the jug offers nothing there, and a hold the host finds cooled spends nothing. A client never distils. One offline player does it alone.

#### Scenario: Solo distils two cups from a fogatica
- **GIVEN** one offline player on a reef at a fogatica they just lit (150 s), with the pot standing empty on it and a plastic jug in hand
- **WHEN** they hold interact 10 s, and then 10 s again
- **THEN** there is no cup at 9.5 s; they carry 2 still cups, the jug is still in hand, and the fire has 10 s of burning left

#### Scenario: A fire too low does not distil
- **GIVEN** a pot standing empty on a fire with 50 s of burning left and a player with a plastic jug in hand and a driftwood
- **WHEN** they look at the fire
- **THEN** the pot offers nothing; after they feed the fire a driftwood it offers to distil

#### Scenario: A full pot does not distil
- **GIVEN** a pot with 1 fish in it on a lit fire and a player with a plastic jug in hand
- **WHEN** they look at the fire
- **THEN** the pot offers nothing

### Requirement: The run's looks
The host SHALL give every unknown plant a look at the start of each run: a look is an id, a name in Spanish and English and an icon, kept in a data table in looks of the plant's group (fruit, mushroom, herb). A plant with a fixed look always takes it (the manchineel is "Fruta verde"); every other plant of the group takes one of the group's remaining looks, drawn from the run seed with SHA-256 dice, never the engine's hash. No two plants of a group share a look in one run, and the same seed always draws the same looks.

#### Scenario: Same seed, same looks
- **WHEN** the looks are drawn twice from run seed 7
- **THEN** both draws give every plant the same look, and no two fruits share one

#### Scenario: The manchineel's look
- **WHEN** the looks are drawn from any seed
- **THEN** the manchineel's look is "Fruta verde" and no other plant's is

### Requirement: An unknown plant hides what it is
While its party does not know it, an unknown plant SHALL show only its look: the look's name and icon wherever a player sees the item (on the ground, in the bag, on its card, on the item line, flying into a player's hands, in a bundle's, locker's or pit's list, as the item offered to a trader, and in a trap's prompt). Its card SHALL show its name, weight, each use's verb with "¿?" for what it does, and the unknown note, and nothing else: no effect, capability, tool verb, fuel, keeping time, touch, recipe or note. Its use SHALL never be refused for changing nothing. What a trader sells and a recipe still name it.

#### Scenario: A fruit at full meters
- **GIVEN** one player at full hunger, thirst and health holding an unidentified jagüey fig
- **WHEN** they use it
- **THEN** the use goes ahead and the jagüey is identified

#### Scenario: The card tells nothing
- **GIVEN** one player holding an unidentified manchineel
- **WHEN** its card is built
- **THEN** its title is "Fruta verde" and no row names health, thirst, poison or its notes

#### Scenario: Solo offers a trader an unknown fruit
- **GIVEN** one offline player holding an unidentified manchineel
- **WHEN** the trade window opens
- **THEN** no row says "Manzanillo"

### Requirement: What names a plant
The host SHALL identify a plant for the party when: a player finishes a use of it; a player picks it up and one of its pick-up effects lands on them (its conditions hold); a player whose background carries the identify-plants perk, or is listed in the plant's `identified_on_sight_by`, has it in their bag, sees it on the ground within 3 tiles or in another player's bag within 2 tiles; a player stands within the reach of a companion who identifies plants and whose skill works now (the same sight, for every plant); a trader sells it; or an `IDENTIFY_ITEM` effect names it. The Médico carries the perk, and the ex-militar is listed on the wild tobacco. Every peer SHALL say each plant so named once, on the notice row ("Fruta roja: ¡era noni!"). A plant known from the profile at the start is not said.

#### Scenario: The guao names itself
- **GIVEN** one player with bare hands beside an unidentified guao on the ground
- **WHEN** they pick it up
- **THEN** it burns them and the guao is identified

#### Scenario: Solo Médico
- **GIVEN** one offline Médico
- **WHEN** an unidentified plant lies 2 tiles from them
- **THEN** it is identified within a second without being touched

#### Scenario: A trader names his goods
- **GIVEN** the beach mushroom unidentified
- **WHEN** a player buys one from Ramón
- **THEN** the beach mushroom is identified

### Requirement: Every peer knows what the party knows
The party's identified plants SHALL live on the host in one keeper of the session. Every peer SHALL draw the run's looks itself from the run seed. Every client receives the identified plants whenever they change, and a player who joins receives them on arrival; a client never changes them and ignores a message that is not the host's or that names an item that is not an unknown plant.

#### Scenario: A client sees what the host learned
- **GIVEN** a host and a client, a fruit unidentified
- **WHEN** the host's player eats one
- **THEN** the client's copy of that fruit shows its real name and icon

#### Scenario: A joiner learns on arrival
- **GIVEN** a run whose party has identified noni
- **WHEN** a second player joins
- **THEN** their copy shows the run's looks and noni known

### Requirement: The spear in hand
While an item that spear-fishes is the item in a player's hand and they stand in shallows, brackish water or on a reef flat, interact SHALL offer a strike: a 3 s hold after which the host takes 2 energy and one use of it and, on 35% of strikes, adds one raw fish. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit lies at their feet (lo-que-pico). Solo: one offline player fishes alone.

#### Scenario: Solo spears a fish
- **GIVEN** one offline player standing in the shallows with a spear (30 uses) in hand
- **WHEN** they hold interact 3 s and the dice bring a fish
- **THEN** they carry one raw fish, the spear has 29 uses and they have 2 less energy

#### Scenario: A missed strike still dulls the spear
- **GIVEN** the same player
- **WHEN** they hold interact 3 s and the dice bring nothing
- **THEN** they carry no fish and the spear has 29 uses

#### Scenario: The spear does nothing on dry sand
- **GIVEN** one offline player on the beach with a spear in hand
- **WHEN** they press interact
- **THEN** no strike is offered

### Requirement: Seawater in a cup
While a container that scoops (the plastic jug) is the item in a player's hand and they stand in shallows or on a reef flat, interact SHALL offer to fill a cup of seawater: a 2 s hold after which the host adds one seawater cup to that player's bag. The container stays in hand and is not used up. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A cup that does not fit is lost. Solo: one offline player fills a cup alone.

#### Scenario: Solo fills a cup of seawater
- **GIVEN** one offline player standing in the shallows with a plastic jug in hand
- **WHEN** they hold interact 2 s
- **THEN** they carry one seawater cup and still hold the jug

#### Scenario: Nothing on dry sand or with an empty hand
- **GIVEN** one offline player on dry sand with a plastic jug in hand, or in the shallows with nothing in hand
- **WHEN** they press interact
- **THEN** no cup of seawater is offered

### Requirement: The line in hand
While an item that line-fishes is the item in a player's hand deep water lies within 2 tiles of where they stand, and they stand still on land or in the shallows (not swimming, and not walking unless interact is already held), interact SHALL offer a cast of the line: an 8 s hold after which, on half the holds, the host adds one raw fish and takes one use of it; a hold with no fish costs nothing. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. A fish that does not fit lies at their feet (lo-que-pico). Solo: one offline player fishes alone.

#### Scenario: Solo fishes from the shore
- **GIVEN** one offline player on a cell with deep water within 2 tiles and a fishing line (25 uses) in hand
- **WHEN** they hold interact 8 s and the dice bring a fish
- **THEN** they carry one raw fish and the line has 24 uses

#### Scenario: No bite costs nothing
- **GIVEN** the same player
- **WHEN** they hold interact 8 s and the dice bring nothing
- **THEN** the line keeps its uses and they carry no fish

#### Scenario: Far from deep water the line does nothing
- **GIVEN** one offline player inland, with no deep water within 2 tiles, and a line in hand
- **WHEN** they press interact
- **THEN** no cast is offered

#### Scenario: Solo walks the shore with the line in hand
- **GIVEN** one offline player in the shallows by deep water with the line in hand
- **WHEN** they walk, or swim out over the deep
- **THEN** no cast is offered; standing still in the shallows offers it again

### Requirement: The lure and Pesca shorten the wait
The line's hold SHALL be divided by the line-fishing rate of what the player carries (the lure: ×2) and both holds by the player's Pesca level, as the net's cast is. A catch SHALL count as Pesca practice.

#### Scenario: The lure halves the wait
- **GIVEN** one offline player at the water's edge with a line in hand and a lure in the bag, at Pesca level 0
- **WHEN** they hold interact
- **THEN** the cast takes 4 s

#### Scenario: A client's catch reaches the client
- **GIVEN** a host and a client whose player stands in the shallows with a spear in hand
- **WHEN** the host completes the client's strike and the dice bring a fish
- **THEN** the client's own copy of their bag holds the raw fish

### Requirement: Setting a trap
While an item that traps (the `TRAP` capability and at least one creature in its `trap_catches`) is the item in a player's hand and they stand on beach, dune or scrub, interact SHALL offer to set it: a 1.5 s hold after which the host takes the item out of that slot and lays it where the player stands. It is offered only to that player, only while they can act, and only when nothing else is in reach; letting go early does nothing. Solo: one offline player sets a trap alone.

#### Scenario: Solo sets the snare on the beach
- **GIVEN** one offline player on a reef's beach with a snare of 7 uses in hand and nothing else in reach
- **WHEN** they hold interact for 1.5 s
- **THEN** the snare is no longer in their bag and a snare lies where they stood

#### Scenario: Not in the water, not with any tool
- **GIVEN** one offline player with a snare in hand standing in the shallows, then with a knife in hand on the beach
- **WHEN** interact is offered
- **THEN** neither offers to set a trap

### Requirement: The net is set only on the sand
An item that both net-fishes and traps (the cast net) SHALL keep its net verbs first: thrown at a thief in range, cast in the shallows, and set only on beach, dune or scrub with no thief in range. Solo: the same with one player.

#### Scenario: The net is set only on the sand
- **GIVEN** one offline player with the net in hand
- **WHEN** they stand in the shallows, then on the beach, with no thief in range
- **THEN** the shallows offer the cast and the beach offers to set it

### Requirement: A set trap is a pick-up
A set trap SHALL lie as an ordinary pick-up of its item carrying the uses it had, shown to every client. Anyone SHALL take it back with a press and get those uses; a trap taken back stops counting its night. Solo: the one player takes it back alone.

#### Scenario: Taking it back keeps its uses
- **GIVEN** a set snare of 7 uses lying on the beach
- **WHEN** the player presses interact on it
- **THEN** a snare of 7 uses is back in their bag

### Requirement: The night a trap counts
The host SHALL count the seconds of night each set trap lies on the ground, and note every creature of its `trap_catches` that comes within 8 tiles of it during that night, looking once a second. Only a noted creature can be caught. Solo: the same with one player.

#### Scenario: No crab came near
- **GIVEN** a snare set through a whole night with no creature of its list within 8 tiles
- **WHEN** dawn comes
- **THEN** nothing lies beside it and it keeps its uses

### Requirement: The dawn's catch
At the step from night to dawn, a trap that lay through at least 60 s of night and noted a creature SHALL catch one of the noted creatures on the tuning's half of dawns times the Pesca luck of whoever set it: what that creature leaves in a trap (its `trap_loot`, or its loot when it names none) lies beside the trap as a pick-up taken with a 1 s hold, shown to every client. A trap that lay through less night catches nothing. Every trap's night and visits then start again. Solo: one offline player empties the trap alone.

#### Scenario: A crab by the snare at night is a crab at dawn
- **GIVEN** a snare of 7 uses set on the beach, and a land crab within 8 tiles of it during 60 s of night
- **WHEN** dawn comes and the dice fall under the chance
- **THEN** one raw crab lies beside the snare, taken with a 1 s hold, and the snare has 6 uses

#### Scenario: A short night catches nothing
- **GIVEN** a snare set 30 s before dawn with a land crab beside it
- **WHEN** dawn comes
- **THEN** nothing lies beside it

### Requirement: A catch wears the trap
Each catch SHALL take one use off the trap that made it; a trap with no use left is gone and its catch stays. Waiting wears nothing. Solo: the same with one player.

#### Scenario: The last use
- **GIVEN** a snare with 1 use left that catches a crab at dawn
- **WHEN** the dawn's catch is laid
- **THEN** the snare is gone and the raw crab lies where it was

### Requirement: A trap's catch is practice
Taking a raw crab out of a trap (a pick-up with a take hold) SHALL be Pesca practice for a trap's catch, like a lobster's. A crab killed with a weapon drops its loot with no hold and is no practice. Solo: the one player practises alone.

#### Scenario: The catch is practice
- **GIVEN** a raw crab beside a snare after a dawn
- **WHEN** the player takes it
- **THEN** they gain Pesca practice for a trap's catch

### Requirement: A found page that waits for a run flag
A found page with a `while_flag` SHALL be laid only on islands that load while that run flag is set, by the rules of a found page otherwise (beside its point of interest, on the first islands from its `from_island` that have it, as many as it says, again when such an island loads anew while the flag holds). An island that loads without the flag neither gets the page nor counts toward its islands. A page with no `while_flag` is laid as before. Solo and co-op are the same.

#### Scenario: Solo, no flag, no page
- **GIVEN** one offline player whose run never set the page's flag
- **WHEN** they reach every island that has the page's point of interest
- **THEN** the page lies on none of them

#### Scenario: Solo, the flag set on the way
- **GIVEN** one offline player whose run sets the flag on island 3, a page of one island from island 3 whose point stands on islands 3 and 4
- **WHEN** they reach island 4
- **THEN** the page lies beside island 4's point, island 3 having loaded before the flag was set

### Requirement: Yunior's errands lie where he travels
While Yunior travels with the party (`companion_yunior_alive`), the run SHALL lay the solar charger (`cargador_solar`) beside the flotsam line from island 3 on and his uncle's watch (`reloj_del_tio`) beside an empty raft from island 4 on, each on one island of the run, by "A found page that waits for a run flag". When the run reaches the last cay with him and has not given one of them out, that one SHALL lie by the last cay's wrack, on the bar and on the buoy, never on top of another pick-up. The watch may instead be on the drowned man of the shipwreck reef, who has it only while the run has not given it out: a page that lays an item, and the drowned man giving the watch, SHALL leave the run flag `found_page:<item>`, and an item whose flag was set otherwise SHALL be laid by no page. Both are oddities that never appear as random loot, worth 3 and 4 in trade, and kept when their carrier goes overboard. Solo: the one player finds both.

#### Scenario: Solo, not before he joins
- **GIVEN** one offline player who never meets Yunior
- **WHEN** they reach islands 3 to 6
- **THEN** no charger and no watch lie on any of them

#### Scenario: Solo, after he joins on the coast cay
- **GIVEN** one offline player whom Yunior joined on island 2
- **WHEN** they reach island 3, a reef, and then the next reef from island 4
- **THEN** island 3 has the charger within 6 tiles of its flotsam line and no watch, and that next reef has the watch within 6 tiles of its empty raft and no charger

#### Scenario: Not once he is gone
- **GIVEN** one offline player whose Yunior joined on island 2 and was left behind there
- **WHEN** they reach island 3 and then island 4
- **THEN** no charger lies on island 3 and no watch on island 4 (his flag went as the island he stayed on was left, before the pages were laid)

#### Scenario: Again on a restart while he lives
- **GIVEN** the charger laid on island 3 and the watch on island 4, with Yunior in the party
- **WHEN** a restart sends the party back to island 3
- **THEN** the charger lies beside its flotsam line again, and no watch

#### Scenario: Solo, one watch a run
- **GIVEN** one offline player with Yunior who took the watch from the drowned man
- **WHEN** they reach a later island with an empty raft
- **THEN** no watch lies there; and had an empty raft given it first, the drowned man would have had only his letters

#### Scenario: Solo, he joined on the last reef
- **GIVEN** one offline player whom Yunior joined on island 5, the last before the final cay, in a run that gave out neither thing
- **WHEN** they land on the final cay with him
- **THEN** the charger and the watch lie by its wrack where a player can walk, and the charger handed over there makes his call at once

### Requirement: A snare catches a hutía
The snare SHALL list the hutía after the land crab among the creatures it catches, so a hutía that came within reach of a set snare during the night can be the dawn's catch on the same odds, hold and wear as a crab. A snare that noted both catches one of them. The snare and the net SHALL list the night raid's red crab too (`raid_crab`), which gives one raw crab like the land crab. The net SHALL catch crabs only, of either kind. Taking raw hutía out of a trap SHALL be Pesca practice for a trap's catch. Solo: one offline player sets, waits and takes it alone.

#### Scenario: A hutía by the snare at night is meat at dawn
- **GIVEN** one offline player's snare of 7 uses set in the scrub, and a hutía within 8 tiles of it during 60 s of night
- **WHEN** dawn comes and the dice fall under the chance
- **THEN** one raw hutía lies beside the snare, taken with a 1 s hold, the snare has 6 uses, and taking it is Pesca practice

#### Scenario: The net does not take a hutía
- **GIVEN** a net set on the beach with a hutía beside it through the night and no crab near
- **WHEN** dawn comes, whatever the dice
- **THEN** nothing lies beside the net and it keeps its uses

#### Scenario: A crab and a hutía came by
- **GIVEN** a snare that noted a land crab and a hutía in the night
- **WHEN** dawn comes and the dice fall under the chance
- **THEN** exactly one of them is caught: a raw crab or a raw hutía, as the second roll picks

#### Scenario: Solo, a red crab by the snare or the net
- **GIVEN** one offline player's snare, and then their net, set on the beach with a red crab within 8 tiles through 60 s of night
- **WHEN** dawn comes and the dice fall under the chance
- **THEN** one raw crab lies beside it and it has one use less

### Requirement: A found page from a later island
A found page SHALL be able to wait for a later island (`from_island`: it lies only on islands of that index or later) and to stay a one-off (`scaled_by_finds` false: a companion who finds texts does not lay it on more islands). Two rows of the table that lay the same item SHALL share its count of islands, and one item SHALL be laid at most once per island load. Ramón's photo (`foto_del_hijo`) SHALL be laid this way once a run, from island 4, beside the son's raft (`balsa_del_hijo`) or, where there is none, the empty raft (`balsa_vacia`), on the first island that has either. Solo and co-op are the same.

#### Scenario: Solo, the photo on the second reef
- **GIVEN** one offline player whose reefs all have an empty raft
- **WHEN** they reach islands 3, 4 and 5 in turn
- **THEN** only island 4 has the photo, within 6 tiles of its empty raft

#### Scenario: Tania does not double it
- **GIVEN** a run with Tania in the party (found texts at 2x)
- **WHEN** the party reaches islands 4 and 5, each with an empty raft
- **THEN** only island 4 has the photo

#### Scenario: One per island
- **GIVEN** an island 4 with both the son's raft and an empty raft
- **WHEN** it loads
- **THEN** exactly one photo lies on it, beside the son's raft

### Requirement: Looking up at the night sky
An item use whose action is LOOK_UP ("Mirar el cielo") SHALL, when it completes on the host, open Caridad's lesson sky for its user (npcs-dialogue "Caridad's charts"), and SHALL spend nothing and apply no other effect. Its conditions decide when it may run. A refused LOOK_UP use SHALL say why in its own words on the HUD: a failed night condition "Las estrellas salen de noche.", a failed clear-weather condition "Con el cielo tapado no se ve na'."; any other refusal keeps its usual words. Solo: the same, on the one peer.

#### Scenario: Solo, at night
- **GIVEN** one offline player holding Caridad's charts at 22:00 under a clear sky
- **WHEN** they use "Mirar el cielo"
- **THEN** the sky panel opens on their screen and the charts are still in their inventory, whole

#### Scenario: In the rain
- **GIVEN** one offline player holding Caridad's charts at 22:00 in rain
- **WHEN** they try "Mirar el cielo"
- **THEN** the use is refused with "Con el cielo tapado no se ve na'."

### Requirement: An effect lifts a skill
An effect of kind ADD_SKILL_LEVEL SHALL raise its subject's skill (`skill`) by `amount` levels at once, on the host, never past that skill's cap (endings-progression "A skill taught by a lesson"); with the param `own` the skill first becomes one of the subject's own for the rest of the run. With the target PARTY or ALL_PLAYERS every player of the session is lifted. A skill that does not grow, a subject with no practice, a dead subject or an amount under one changes nothing. Its words in an effect line are the skill's menu name and the levels ("Navegación +2"). Solo: the one player is lifted.

#### Scenario: Two levels, own
- **GIVEN** a player with Navegación 1 who is not a Maestro
- **WHEN** an ADD_SKILL_LEVEL effect of Navegación, amount 2, param `own` lands on them
- **THEN** their Navegación is 3 and stops at 5

#### Scenario: Under the cap without own
- **GIVEN** a player with Pesca 2 whose background does not own it
- **WHEN** an ADD_SKILL_LEVEL effect of Pesca, amount 2, lands on them
- **THEN** their Pesca is 3, the cap of a skill not their own

#### Scenario: Its words
- **GIVEN** an item use whose one effect is ADD_SKILL_LEVEL of Navegación, amount 2
- **WHEN** its effect line is read
- **THEN** it reads "Navegación +2"

### Requirement: What is left of a pick-up reaches every peer
A pick-up the host lays SHALL carry its count to every client: with its spawn, so a player who joins or rejoins sees what is left rather than what was laid, and on every change the host makes, so a take that leaves some behind (a bag with room for part of it), a creature's theft from the ground and a piece burnt where it lies reach every peer. Clients never change the count themselves; the host stays the authority. With exactly 1 player the pick-up behaves as before: what fits goes in the bag and the rest stays on the ground.

#### Scenario: Solo take that leaves some behind
- **GIVEN** one offline player with room in their bag for one piece of driftwood, beside a pile of 3
- **WHEN** they take from it
- **THEN** they hold the piece and 2 stay on the ground

#### Scenario: A client sees what is left
- **GIVEN** a host and a client, and a pile of 3 driftwood the host laid
- **WHEN** the client's player takes 1 with room for only that one
- **THEN** the client's copy of the pile shows 2 within a few frames

#### Scenario: A joiner sees what is left
- **GIVEN** a host whose pile of 3 cocos is down to 1
- **WHEN** a client joins
- **THEN** the client's copy of the pile shows 1

### Requirement: Digging in by hand
While the hurricane is warned or blowing on the island, a player with nothing in hand SHALL be able to dig a pit with bare hands on beach or dune ground: a ground recipe that needs no capability and no tool, with the prompt "[E] Cavar Hueco a mano", a 12 s hold and 10 energy. It makes the same pit as the shovel-oar's (`hueco`): shade, hiding, a stash, and shelter from the hurricane. Before the hurricane is warned and after it has passed the recipe is not offered, so no other island and no other time gets pits without a shovel. The pit is host state that every client and a late joiner see, as the shovel's is. With exactly 1 player, offline, the lone player digs by the same rule.

#### Scenario: Solo digs in with bare hands
- **GIVEN** one offline player on the storm key's dune with nothing in hand, the hurricane warned
- **WHEN** they hold interact 12 s
- **THEN** the prompt read "[E] Cavar Hueco a mano", a pit stands on their cell and their energy is 10 lower

#### Scenario: Not without a hurricane
- **GIVEN** one offline player with nothing in hand on the sandbar's dune, and the same player on the storm key after the hurricane has passed
- **WHEN** they look at the ground
- **THEN** no hand-dug pit is offered

### Requirement: Raw iguana
Raw iguana (`iguana_raw`, the iguana's loot) SHALL be a food eaten in 2 s for 20 hunger (and the meal's energy), with the same 30% chance as raw hutía of poison that takes 20 health over 30 s. It weighs 1, stacks by 2, and cooks into cooked iguana (35 hunger, `docs/ITEMS.md`) in 25 s at a fire, so cooking it needs no recipe. The pot takes it as meat, as it takes raw hutía. A solo player catches, cooks and eats it alone.

#### Scenario: Solo, raw or roasted
- **GIVEN** one offline player holding 2 raw iguanas
- **WHEN** they eat one raw, and the other's cooking is read
- **THEN** the first gives 20 hunger with a 30% chance of the poison, and the other cooks into cooked iguana in 25 s at a fire, which gives 35 hunger and never poisons

#### Scenario: Into the pot
- **GIVEN** a pot on a lit fire and one offline player with a raw iguana in hand
- **WHEN** they press
- **THEN** the iguana goes in with the cook tag meat, as raw hutía does

### Requirement: Pool water and boiled water
A cup of pool water (`agua_de_piscina`) SHALL give 25 thirst and, with a 50% chance, the sickness raw meat gives (20 health over 30 s); it never revives. On a lit fire's sticks it becomes boiled water (`agua_hervida`) in 20 s, as raw food roasts. Boiled water gives 25 thirst with no risk and revives like the rain cup ("Fresh-water revives"), a solo player's last stand included. Both stack 4 to a slot and weigh 0.5. A solo player draws, boils and drinks alone.

#### Scenario: Solo, boiling pool water
- **GIVEN** exactly one offline player holding 2 cups of pool water beside a lit fire with empty sticks
- **WHEN** they put the cups on the sticks and take them off 20 s later
- **THEN** they hold 2 cups of boiled water and no pool water

#### Scenario: Raw pool water can make the drinker sick
- **GIVEN** a player at 50 thirst drinking a cup of pool water with the sick roll forced to come up
- **WHEN** the drink is applied
- **THEN** their thirst is 75 and they are sick, losing 20 health over the next 30 s

#### Scenario: A solo last stand on boiled water, not on pool water
- **GIVEN** one offline player in a last stand holding a cup of pool water and a cup of boiled water
- **WHEN** they try the pool water on themselves, then the boiled water
- **THEN** the pool water does nothing and stays in their bag, and the boiled water stands them up at 30 health

### Requirement: An item names the word its sticks prompt says
The sticks' prompt SHALL use the word the held item names for it; an item that names none reads "Asar:" ("Roast:") as before. Pool water names "Hervir:" ("Boil:"). Taking anything off the sticks still says "Quitar del fuego:" ("Take off the fire:"). The word follows the item in the player's hand, on every peer, and is the same for a lone player.

#### Scenario: Boil, not roast
- **GIVEN** a player holding a cup of pool water beside a lit fire with empty sticks
- **WHEN** the sticks' prompt is read
- **THEN** it reads "Hervir: Vaso de agua de piscina" in Spanish and "Boil: Pool water cup" in English, and with raw fish in hand it still reads "Asar:"

### Requirement: The grapefruit and its steak
The grapefruit (`toronja`, `docs/ITEMS.md` Food) SHALL be a food: eaten, it gives 5 hunger and takes 2 thirst ("Amarga"). Set on a lit fire's sticks it roasts in 20 s into the grapefruit steak (`bistec_toronja`), with no recipe, as raw fish does. The steak gives 8 hunger and 5 morale; the morale comes once a day for each player who eats one (a second steak the same day feeds and cheers nobody further). Neither carries a risk. A lone player eats and roasts them as a party does.

#### Scenario: Solo, a grapefruit eaten
- **GIVEN** one offline player at hunger 50 and thirst 50, drains stopped, with a grapefruit
- **WHEN** they eat it
- **THEN** their hunger is 55 and their thirst 48

#### Scenario: Solo, the steak cheers once a day
- **GIVEN** one offline player with two grapefruit steaks, morale 40, drains stopped
- **WHEN** they eat both on the same day, and a third on the next day
- **THEN** the first raises their morale to 45, the second leaves it at 45, and the third raises it to 50; each raises their hunger by 8

#### Scenario: Solo, roasting a grapefruit
- **GIVEN** one offline player at a lit fire with a grapefruit
- **WHEN** they set it on the sticks and wait 20 s
- **THEN** a grapefruit steak comes off the sticks

### Requirement: The bicycle tube
The bicycle tube (`camara_bici`, `docs/ITEMS.md` Materials) SHALL be a material (weight 1, stacks to 4) that does nothing on its own. At a workbench, any player SHALL make one inner tube from 2 bicycle tubes and 1 cloth in 30 s ("Empatar cámaras de bici", `camaras_de_bici`). A lone player makes it as a party does.

#### Scenario: Solo, two bicycle tubes make an inner tube
- **GIVEN** one offline player at a workbench with 2 bicycle tubes and 1 cloth
- **WHEN** they make the recipe and the 30 s pass
- **THEN** they hold 1 inner tube and no bicycle tube or cloth

### Requirement: An effect's limit
An effect that names a limit SHALL fire at most once a day, once a run, or once per reader, as its limit says, for each player it lands on: the host keeps the claims in the run's record and skips the effect for a player who already claimed it within the limit, while the effects beside it still apply. A gain that finds no room at all in its meter is not claimed: the day's one is still theirs when there is room for it. An effect with no limit always fires. What a player has already had SHALL reach every peer with their meters, so the row and the card of a client leave it out as the host's do, and it is kept with a saved run as the claims are: going on gives back both as they were on arrival, so what is promised is what is given. A lone player's effects are limited the same way.

#### Scenario: Solo, a limited effect waits for the next day
- **GIVEN** one offline player and an item whose use gives 5 morale limited to once a day
- **WHEN** they use two of it on day 1 and one on day 2
- **THEN** they gain 5 morale on day 1 and 5 on day 2

#### Scenario: Solo, a treat on a full Ánimo
- **GIVEN** one offline player with 100 morale who drinks the day's first milordo
- **WHEN** their morale has fallen to 80 and they drink another the same day
- **THEN** the second gives the Ánimo that the first had no room for

#### Scenario: Solo, going on with a kept run
- **GIVEN** one offline player who had a milordo today after coming ashore, and closed the game
- **WHEN** they go on with the run and look at another
- **THEN** its row says "Ánimo +3", and drinking it gives that

#### Scenario: A client's line after the milordo
- **GIVEN** a host and a client whose player drank a milordo today
- **WHEN** the client reads the line of a second one
- **THEN** it says "Sed +20" and no Ánimo, and the next day it says "Ánimo +3" again

### Requirement: The botija
The botija (`botija`) SHALL be an item, the fuel jug with nothing left in it (`docs/ITEMS.md` "Oddities"; the old *son* groups blew their bass into a botija, `docs/LORE.md` §8). Its one use is to play it: 20 s, only within 2 tiles of a lit fire, never spent. When the use ends, every living player within 5 tiles of the one who played it gains 5 morale, once a day for each of them; when one of those players plays songs (a Músico, or whoever carries the *Casete de son*), each of them gains 5 more, also once a day. The note is a noise of 8 tiles at the player, heard by the patrol and the creatures by their own noise rules and by every peer as the botija's sound, so playing it again on the same day still sounds and gives no morale. Without a lit fire within 2 tiles the use is refused with the fire line. It plays no tune. With exactly 1 player, offline, the lone player gains the 5 (and the songs' 5 when they are the Músico or carry the cassette) once a day.

#### Scenario: Solo, a note at the fire
- **GIVEN** one offline player at morale 50 holding a botija, a lit fire 1 tile away, on day 1
- **WHEN** they play it, and play it again
- **THEN** after the first their morale is 55 and one noise of 8 tiles with the source `botija` is on the bus; after the second their morale is still 55 and a second noise is on the bus; the botija is still in their bag

#### Scenario: The next day
- **GIVEN** the same player after both notes of day 1
- **WHEN** they play it at the fire on day 2
- **THEN** their morale rises by 5

#### Scenario: No fire, no note
- **GIVEN** one offline player holding a botija with no lit fire within 2 tiles
- **WHEN** they try to play it
- **THEN** it is refused with "Hace falta un fuego al lado.", nothing is spent, no noise is made and their morale does not move

#### Scenario: Round the fire
- **GIVEN** a host and two clients, the first client 4 tiles from the host and the second 7 tiles away, a lit fire beside the host
- **WHEN** the host plays the botija
- **THEN** the host and the first client gain 5 morale and the second client gains none

#### Scenario: With a Músico among them
- **GIVEN** a host whose background is the Músico and a client 3 tiles away, a lit fire beside the client
- **WHEN** the client plays the botija
- **THEN** both gain 10 morale; played again that day, neither gains any

#### Scenario: With the cassette and no Músico
- **GIVEN** one offline player at morale 40, a Pescador with the *Casete de son* and a botija, a lit fire 1 tile away
- **WHEN** they play the botija
- **THEN** their morale is 50

### Requirement: A meter effect for the players nearby
An effect that adds to a meter and names the players nearby as its target SHALL land on every living player within its radius (in tiles) of the player whose action it is, that player included, on the host. Each of them claims the effect's limit on their own, so a limited effect skips only those who already claimed it. The effect's conditions SHALL hold for each player it lands on, read with those players as the party: a party-scoped background condition holds when one of them has that background. A body in no session is the only player nearby. With exactly 1 player the effect lands on that player alone.

#### Scenario: Solo, the only player nearby
- **GIVEN** one offline player and a use whose effect gives 5 morale to the players within 5 tiles
- **WHEN** they use it
- **THEN** their morale rises by 5

#### Scenario: A condition read over the listeners
- **GIVEN** a host who is a Músico 3 tiles from a client who is not, and an effect for the players within 5 tiles that gives 5 morale when a Músico is among them
- **WHEN** the client's action fires it, and later the host walks 6 tiles away and the client's action fires it again on another day
- **THEN** both gain 5 the first time; the second time the client alone is within 5 tiles, no Músico is among the players nearby, and nobody gains

### Requirement: A fixed light
A fitting that lights a place while it runs (the resort's generator) SHALL be a lit light in a lit phase, as a lamp is: the light keeper stands its light where the fitting says, on every peer, with the numbers of the fitting's own light kind (the generator's: 6.5 tiles of light, a crab radius of 5 tiles, seen from 18 tiles), and takes it away when the fitting stops, is cut or the phase is no longer lit. It burns no item: the fitting keeps its own fuel. The raid's crabs and the feral dogs keep out of its crab radius and a player in it is sheltered from them, and a patrol in sight makes out a player standing in its pool, as with any lit light.

#### Scenario: The dogs keep off the lit hotel
- **GIVEN** one offline player on the resort at night inside the hotel, the generator running
- **WHEN** the pack prowls for 60 s
- **THEN** no dog came within 5 tiles of the hotel's light and the player was not bitten

#### Scenario: Gone with the generator
- **GIVEN** the hotel's light standing
- **WHEN** the generator stops
- **THEN** the light keeper holds no light for it

### Requirement: The VHF handset
The VHF handset (`vhf`, an oddity of weight 1 with one charge) SHALL offer one use, "Llamar" (call), held 3 s, that holds only on a far or final island (`docs/ITEMS.md`: "Call the Miami fisherman once, far chains only"): the island the party is on belongs to a chain of the far or the final band (islands 5 and 6 of a run: the storm key, the shipwreck, the last bar, the buoy). There the call sets the run flag `pescador_radio` and spends the handset, which is gone; every player then reads the fisherman's answer (coop-networking "A flag's line on every peer"). On a nearer island the use SHALL be refused, the handset kept, and the refusal says there is only static. A second handset called after him spends itself and changes nothing more. Solo: the same with one player.

#### Scenario: Solo, the call on the storm key
- **GIVEN** one offline player holding the handset on island 5, a storm key
- **WHEN** they hold "Llamar" for 3 s
- **THEN** `pescador_radio` is set, the handset is gone and the player reads the fisherman's answer

#### Scenario: Too close to Cuba
- **GIVEN** one offline player holding the handset on the coast cay
- **WHEN** they try to call
- **THEN** the use is refused with the static line, no flag is set and the handset is kept

### Requirement: A taken item flies into the hands
When a player takes an item from the ground, every peer SHALL draw the item's icon flying from where it lay into that player's hands, whole on its way and half its size as they close on it; from further off the flight SHALL take longer, up to 0.45 s, and go higher. The item SHALL be in the bag at once.

#### Scenario: Taking raw crab
- **WHEN** the lone player takes a raw crab from the ground
- **THEN** it is in their bag and its icon flies into their hands and, from beside them, is gone within a quarter second

#### Scenario: Co-op
- **WHEN** the host gives a ground item to a client's player
- **THEN** the client draws the icon flying into that player's hands

#### Scenario: Solo
- **WHEN** one player offline takes an item
- **THEN** the same flight is drawn

### Requirement: A finished build puffs and lands
Where a build finishes, a ring of dust SHALL open and fade within about half a second, and the new structure's look SHALL land squashed and spring back to its own size in its place, without scaling the structure. Under the raft, which is drawn to one side of its cell, the ring SHALL open under the middle of its picture and as wide as it. A raft job's SHALL open where its frame stood, which is where the thing it made stands. A client SHALL draw it only when it saw the build under way.

#### Scenario: Solo rain catcher
- **WHEN** one player offline finishes a rain catcher
- **THEN** dust puffs where it was built and the catcher lands with a squash, back to its size within the puff's life

#### Scenario: A late joiner
- **WHEN** a client joins after a fire was built
- **THEN** it sees the fire with no puff

#### Scenario: Solo, the raft is done
- **WHEN** one player offline finishes the raft
- **THEN** the ring opens round the middle of the raft as it is drawn, and the raft lands without moving to either side

### Requirement: Taking a structure apart puffs and throws
Taking a structure apart SHALL draw a puff of dust where it stood on every peer, and what does not fit in the bag SHALL land 10 px out of it, drawn flying there.

#### Scenario: Solo, a full bag
- **WHEN** one player offline with no room takes a rain catcher apart
- **THEN** a puff shows where it stood and the kit lands 10 px from there

### Requirement: Every item has a source
Every item in `game/resources/items` SHALL be something a run can give: found (an island's pick-ups or chest, a chain's spawns, a placed POI's loot, a buried cache, a tide cave, the flotsam, a creature's loot, a route's finds), made (a recipe the player can make with reachable inputs, tags and tools, a structure's yield, an item's remainder or use), traded or cooked in the pot, unless it is listed with the change it waits on. A recipe made only at a workbench SHALL be makeable from what the islands with a workbench, the run's start and the first crossing give. Every item a creature counter, a route's starter, its feed or its care steps ask for SHALL be reachable. `test_item_sources.gd` holds the rule; an entry on its waits-on lists that has a source fails it, so the lists only shrink. Solo alternative: none needed; every source counted is open to one offline player.

#### Scenario: A new item with no source fails
- **GIVEN** an item file added under `game/resources/items` that no island, table, trader, recipe, creature or route gives, and that the waits-on list does not name
- **WHEN** the GUT suite runs
- **THEN** `test_item_sources.gd` fails and names the item

#### Scenario: A waiting item that gets a source must leave the list
- **GIVEN** a waiting item, for example the still cup, that a merged change now makes
- **WHEN** the GUT suite runs
- **THEN** `test_item_sources.gd` fails until the item's line is taken off the waits-on list

#### Scenario: No bench recipe is dimmed for good
- **GIVEN** every recipe made at a workbench
- **WHEN** its inputs are checked against what the sandbar, the coast cay, the run's start and the first crossing give
- **THEN** each recipe's inputs are all there, except a recipe the bench waits-on list names, whose output has another source meanwhile

### Requirement: The dead items' sources
The items the 2026-12-12 harsh review found with no source, and which the run reads, SHALL come from: the buried caches (`broken_bottle`, weight 1.5; `pliers`, 0.75), the tide cave's chamber cache (`machete`, 0.75), the crossing's flotsam (`hardwood`, 0.5), traders (Ramón's `hongo_playa`, Fefa's `mango`, Mirta's two `bird_eggs`) and the workbench (`spear`: driftwood and a blade, 15 s; `snare`: driftwood and rope, 10 s). The beach mushroom's first use SHALL, with a raw fish in the user's bag, take the fish and give one `carnada_dormida` after 6 s; with no raw fish the use button SHALL fall through to eating it. Solo alternative: none needed; each source is reachable by one offline player.

#### Scenario: A cache's bottle and rag make a chismosa
- **GIVEN** one offline player on the sandbar with a buried cache whose dig gives a broken bottle and a cloth
- **WHEN** they dig it and work the hut's bench for the chismosa
- **THEN** they hold a chismosa, and the bottle and the cloth are spent

#### Scenario: The sandbar's bench makes a spear and a snare
- **GIVEN** one offline player at the sandbar's bench with 2 driftwood, a rope and the knife
- **WHEN** they make the spear, then the snare
- **THEN** they hold a spear and a snare, the driftwood and the rope are spent, and the knife is kept with a little wear

#### Scenario: Ramón's mushroom becomes bait with no bench
- **GIVEN** one offline player on the first reef, which has no bench, who buys a beach mushroom from Ramón and carries a raw fish
- **WHEN** they press the use button on the mushroom and hold for 6 s
- **THEN** the raw fish and the mushroom are gone and they hold one carnada dormida

### Requirement: Harm from items
An item effect of kind `APPLY_STATUS` whose status is POISON, SUNBURN (a burn on the skin) or BLEEDING SHALL be applied by the host when the effect's own conditions hold for the player it lands on and its `chance` roll succeeds: the status starts for the effect's `duration_s` (the status's tuned time when it names none) and, when the effect's meter is Health, takes its `amount` of health over that time (survival-meters "Poison and burns drain health"). Raw fish, crab and jutía poison 3 times in 10, canned meat and turtle eggs 2 in 10; the guao's touch burns; an oyster cuts a taker who wears nothing that protects the hands. Noni cures poison; sábila cures the burn and bleeding. A lone player's items do the same.

#### Scenario: Solo, a raw fish that went bad
- **GIVEN** one offline player at 100 health
- **WHEN** they eat a raw fish on a roll under 0.3
- **THEN** they are poisoned, have 90 health 15 s later and 80 when it wears off at 30 s

#### Scenario: Solo, noni
- **GIVEN** one offline player poisoned by bad fish
- **WHEN** they eat noni
- **THEN** the poison ends and no more health drains

#### Scenario: Oysters and gloves
- **GIVEN** two solo players, one wearing gloves
- **WHEN** each picks up oysters
- **THEN** the bare-handed one bleeds and the gloved one does not

### Requirement: Gear works while worn
An item with an equip slot SHALL have one use, Ponerse, that spends nothing and takes the item's donning time (`time_s`). It puts the item on; on a worn item the same use takes it off. A worn item stays in its inventory slot. A body wears at most one item per equip slot: putting one on takes off the item worn in that place (fins and sandals share the feet). A stack that leaves its slot is no longer worn. An item with an equip slot SHALL give its modifiers and capabilities only while worn; an item with no equip slot gives them while carried; each item id counts once. The host owns the worn flags and sends them with the inventory; a client accepts the flag only on an item with an equip slot. Solo alternative: none needed; a player wears their own items.

#### Scenario: Solo puts the hat on and takes it off
- **GIVEN** 1 player, offline, with a yarey hat in the inventory
- **WHEN** they use it
- **THEN** the hat is worn and still in its slot, and using it again takes it off

#### Scenario: Fins push the sandals off
- **GIVEN** a player wearing sandals, with fins in the inventory
- **WHEN** they put the fins on
- **THEN** the fins are worn and the sandals are not

#### Scenario: Gloves in the bag protect nothing
- **GIVEN** a player carrying gloves that are not worn
- **WHEN** something asks whether the player has hand protection
- **THEN** the answer is no, and yes once the gloves are worn

#### Scenario: Two pliers count once
- **GIVEN** a player carrying two pliers
- **WHEN** their build speed is read
- **THEN** it is ×1.5, not ×2.25

### Requirement: What gear changes
The run SHALL read the holder-scoped modifiers of the items in effect on a player: heat gain multiplies the heat the player takes (anywhere for ALWAYS, on land for ON_LAND); walk speed multiplies movement on land and swim speed in the water, on the host and in the client's prediction alike; a SET swim thirst replaces the tuning's swim factor while swimming (the lowest wins); build speed multiplies the work factor with the background and a song. A worn life vest (FLOAT_AT_ZERO_ENERGY) keeps a rider with no energy from drowning at sea. Solo alternative: none needed; every reader reads the player's own body.

#### Scenario: Solo under a hat in the sun
- **GIVEN** 1 player, offline, on land at midday wearing the yarey hat
- **WHEN** their meter context is built
- **THEN** its heat factor is 0.7 of what it is with the hat in the bag

#### Scenario: Fins in the water and on land
- **GIVEN** a player wearing fins
- **WHEN** they move on land, then in the water
- **THEN** they walk at 0.7 of their speed and swim at 1.3

#### Scenario: The wetsuit's swim thirst
- **GIVEN** a player wearing the wetsuit while swimming
- **WHEN** their thirst drains
- **THEN** it drains at twice the resting rate instead of the tuning's three times

#### Scenario: Pliers at the bench
- **GIVEN** a player with no background who carries pliers
- **WHEN** they work a bench recipe
- **THEN** the work goes 1.5 times as fast

### Requirement: A squall takes a worn hat
When a weather falls, the host SHALL remove from each player every worn item whose `drops_in_weather_ids` names it; the same item carried and not worn stays. The yarey hat is the only one today (squall); the red-band hat never comes off. Solo alternative: none needed.

#### Scenario: Solo loses the worn hat and keeps the spare
- **GIVEN** 1 player, offline, wearing one yarey hat with a second in the bag
- **WHEN** a squall falls
- **THEN** the worn hat is gone and the one in the bag stays

#### Scenario: Taken off in time
- **GIVEN** a player wearing the yarey hat when a squall is warned
- **WHEN** they take it off before the squall falls
- **THEN** they still have the hat after the squall

### Requirement: The gear's sources
Ramón SHALL sell one yarey hat (value 3), Mirta one wetsuit (value 5) and Tito one life vest (value 6); the fins lie in the tide cave. Mirta's nylon spool SHALL have a use, Armar: with a piece of driftwood in the bag it takes the driftwood and one spool and gives a fishing line, after 5 s; with no driftwood it is refused. Solo alternative: none needed; traders sell to one player.

#### Scenario: Solo rigs a hand line on the reef
- **GIVEN** 1 player, offline, with two spools and a piece of driftwood
- **WHEN** they use a spool
- **THEN** they hold a fishing line, one spool and no driftwood

### Requirement: Roasting at a fire
Every fire, a ground fire included, SHALL have roasting sticks. At a lit fire, a player with an item that roasts in hand (one whose `cooks_into` names an item) SHALL put as many of that stack on the sticks as fit with one press, up to the tuning's `roast_slots` (3), all of one kind; the prompt reads "Asar:" and the item's name. While the fire burns they roast for the item's `cook_time_s` into its `cooks_into` item; a fire that is out roasts nothing and a relit one goes on; putting more on starts the roast over for all of it. A press with nothing in hand, or with another item that roasts in hand, SHALL take what is on the sticks ("Quitar del fuego:"): the roasted item once done, else the item as it went on; what the player cannot carry stays on the sticks. With any other item in hand the sticks offer nothing, so the fire's own prompts answer. A raw piece keeps spoiling on the sticks until it is roasted; a roasted piece comes off with the cooked item's keeping time times (1 + the share of freshness the raw piece had left) / 2, and a rotten piece comes off rotten. While the pot stands on the fire the sticks offer nothing. A fire that leaves nothing SHALL leave what was on its sticks on the ground where it stood when it goes out. What is on the sticks, how many and whether it is roasted are host state that every client and a late joiner see; a client never roasts. Solo alternative: none needed; one offline player roasts alone.

#### Scenario: Solo roasts a fish
- **GIVEN** one offline player standing by a lit fire with 1 raw fish in hand and hunger 40
- **WHEN** they press, 20 s pass, they press with an empty hand and eat what they took
- **THEN** after 19 s the fish is not roasted; after 20 s the press gives 1 roasted fish, and eating it raises hunger with no poison

#### Scenario: Only a burning fire roasts
- **GIVEN** 2 raw fish that have roasted 5 s on a fire
- **WHEN** the fire is put out, 60 s pass, and it is lit again
- **THEN** the fish are not roasted while it is out, and are roasted 15 s after it is lit again; one press takes both

#### Scenario: More on the sticks starts over
- **GIVEN** 2 raw fish that have roasted 10 s
- **WHEN** a third fish is put on
- **THEN** the roast needs 20 s more for all three, and a fourth fish or a crab does not go on

#### Scenario: Roasting undoes half the spoilage
- **GIVEN** a raw fish with 450 of its 900 s left
- **WHEN** it roasts 20 s and is taken off
- **THEN** the roasted fish has 1800 × (1 + 430/900) / 2 ≈ 1330 s left; a raw fish with no freshness left comes off rotten

#### Scenario: A tool in hand reaches the fire
- **GIVEN** a fish roasting on a fire burning low, and a player carrying driftwood
- **WHEN** they look at the fire with a knife in hand, then with driftwood in hand, then with nothing in hand
- **THEN** a press would put the fire out, then feed it, then take the fish off

#### Scenario: A client roasts on the host's fire
- **GIVEN** a host and a client standing by the host's fire with a raw fish in hand
- **WHEN** the client presses
- **THEN** the host puts it on the sticks, the client sees it there and then roasted, a late joiner sees it too, and the client's next press with an empty hand takes the roasted fish into its bags

#### Scenario: A fogatica drops what roasts on it
- **GIVEN** a raw crab on the sticks of a fogatica
- **WHEN** the fogatica goes out
- **THEN** the crab lies where it stood, still raw

### Requirement: The shovel-oar's pit
A player with the shovel-oar in hand SHALL be able to dig a pit (`hueco`) as a ground recipe that needs the BURY_STASH capability, on beach, dune, scrub, hammock or casuarina ground, never rock, shingle or water. Digging takes the recipe's 8 s hold, 5 energy and one use of the shovel, and the prompt reads "Cavar Hueco". The pit's cell SHALL be shade on every peer: heat falls there as in shade, the sun's thirst factor stays off, a siesta may be taken there, and on land a player in it is hidden in any posture (guardacostas-stealth "Hidden states"). It is no roof: rain still soaks a player in a pit, a fire's smoke still rises from its cell, and the terrain view draws no roof shade for it. When the pit goes, its shade goes on every peer. A press with a stack in hand SHALL bury the whole stack ("Enterrar:" and the item's name), up to the tuning's `pit_stacks` (4) stacks; a sealed bundle goes in whole with what is tied in it. Keepsakes and the secret's items, which a bundle refuses, are never buried. A press with nothing in hand SHALL dig out every buried stack that fits in the player's bags ("Sacar del hueco:" with the first buried item's name and how many more), each as it went in; what does not fit stays buried. Buried food keeps spoiling at the carried pace. The king tide takes what is buried in a pit it floods except what floats (a tied bundle, a cooler). Nothing steals from a pit, a captive's confiscation never reaches it, and what is buried stays on the island when the party sails. The pit, its shade and the buried item ids are host state that every client and a late joiner see; a client's prompt says what the host will do, and only the host buries or digs out. Solo alternative: none needed; one offline player digs, shelters and buries alone.

#### Scenario: Solo digs a pit and sits out the midday sun in it
- **GIVEN** one offline player on the sandbar's open sand with the shovel-oar in hand, at midday, with heat 50
- **WHEN** they hold interact 8 s, then stand beside the pit 10 s and then in it 10 s
- **THEN** the prompt read "[E] Cavar Hueco"; no pit stood at 7.5 s; at 8 s a pit stands on their cell and the shovel has one use less; beside the pit heat rose to 57.5 and a siesta was refused for want of shade; in the pit heat fell back to 50, a siesta is allowed and they are hidden

#### Scenario: Solo buries coconuts and digs them out
- **GIVEN** one offline player standing in a pit with 2 coconuts in hand
- **WHEN** they press, then press again with an empty hand
- **THEN** the prompt read "[E] Enterrar: Coco" and the coconuts went into the pit; the next prompt read "[E] Sacar del hueco: Coco", and the press brought both back into their bags

#### Scenario: The rain falls into a pit
- **GIVEN** a squall falling on a player standing in a pit
- **WHEN** a second passes
- **THEN** their wetness rises at the rain's rate, while under a hut's roof it would fall

#### Scenario: Smoke still rises from a pit
- **GIVEN** a cell by the sea where a lit fire would alert a patrol boat at night
- **WHEN** a pit shades that cell
- **THEN** a fire there still alerts the boat; only a roof over the cell keeps it from alerting

#### Scenario: Four stacks at most, never a keepsake
- **GIVEN** a pit holding 4 stacks
- **WHEN** a player with a fifth stack in hand, and then with a keepsake in hand in an empty pit, looks at it
- **THEN** the pit offers to bury neither

#### Scenario: What does not fit stays buried
- **GIVEN** a pit holding a stack the digger's bags have no room for
- **WHEN** they dig out
- **THEN** the stack stays in the pit, and comes out once they have room

#### Scenario: A client buries in the host's pit
- **GIVEN** a host and a client standing in the host's pit with 2 coconuts in the client's hand
- **WHEN** the client presses, and later presses with an empty hand
- **THEN** the host buries both, the client and a late joiner see them buried and the pit's shade on their own terrain; the client's second press brings both into its bags; when the pit goes, the shade goes on every peer

### Requirement: Cloth gloves are made at the bench
The bench SHALL make cloth gloves from one cloth with a blade as the tool. Worn gloves SHALL keep shielding the hand from the oyster cut and from the guao's burn, and gloves carried but not worn SHALL NOT. Solo alternative: none needed; one player finds the cloth and the blade alone.

#### Scenario: Solo, gloves from a rag
- **GIVEN** exactly one offline player at the sandbar's bench with the sandbar's knife and a cloth
- **WHEN** they make the gloves, put them on and pull an oyster
- **THEN** the cloth is spent, the knife stays, and the oyster comes off without bleeding

#### Scenario: Solo, guao with the gloves on
- **GIVEN** exactly one offline player with the gloves worn beside a guao
- **WHEN** they pick it
- **THEN** it is in the bag and nothing burns; with the gloves in the bag the same pick burns

### Requirement: Every item has a source or a named wait
The item-sources check SHALL count the loot of the places that dress the islands (parajes) as a source, early when the place dresses an island with a workbench.

#### Scenario: Oysters have a source
- **WHEN** the item-sources check runs
- **THEN** oysters are found through the dogtooth rock, and gloves and sunglasses are found without a waits-on entry

### Requirement: Tire sandals are made at the bench
The bench SHALL make tire sandals from one tire and one rope, with a blade as the tool. Ramón SHALL sell one tire a run. Solo alternative: none needed.

#### Scenario: Solo, sandals from a tire
- **GIVEN** exactly one offline player at the sandbar's bench with the knife, a tire and a rope
- **WHEN** they make the sandals
- **THEN** the tire and rope are spent, the knife stays, and they hold tire sandals

### Requirement: Gear that adds slots
A worn item with an inventory-slots modifier SHALL add that many slots to its wearer's strip, at most four in all, each item id once; carried and not worn it SHALL add none. Taking it off SHALL be refused, with a line that says why, while the stacks in the slots it adds do not fit in the rest. A worn item that leaves the bag another way SHALL move what its slots hold into empty slots and lay the rest at the player's feet, each with the uses and the freshness it had. A sealed bundle with no empty slot SHALL stay carried, and a loose stack that is not worn SHALL be laid in its place; with no such stack, what is inside is laid at the feet with what opening it leaves. Every peer SHALL see the host's slot count. The Ex-militar SHALL start a run wearing the military belt. Solo alternative: none needed.

#### Scenario: Solo, the Ex-militar's fourteen slots
- **GIVEN** exactly one offline player who starts a run as the Ex-militar
- **THEN** the military belt is worn and the strip shows fourteen slots
- **WHEN** every slot is full and they try to take the belt off
- **THEN** it stays on and they read "Lo que llevas en el cinto no cabe en otro lao."
- **WHEN** two slots are emptied and they take it off
- **THEN** the strip shows twelve slots and nothing was lost

#### Scenario: A client sees the pockets
- **GIVEN** a host whose player wears the belt with a stack in slot fourteen
- **WHEN** the inventory is replicated
- **THEN** the client's copy has fourteen slots with that stack in the last

#### Scenario: Handing the belt over with full pockets
- **GIVEN** a host and a client, the host's player wearing the belt with every slot full and a machete of 2 uses in the last
- **WHEN** they hand the belt to the client
- **THEN** the machete lies at their feet with 2 uses, and a rotten crab there would lie rotten

#### Scenario: A jaba in the pocket that goes
- **GIVEN** the same player with a tied jaba in the last slot
- **WHEN** the belt leaves
- **THEN** the jaba is still carried, sealed, and a loose stack lies at their feet instead

#### Scenario: Solo, opening a bundle with the belt worn
- **GIVEN** exactly one offline player wearing the belt and carrying a tied jaba with 3 stacks inside, with room for them
- **WHEN** they open it
- **THEN** all 3 come out

### Requirement: Drain multipliers
An item effect that multiplies a meter's drain SHALL make that player's thirst or hunger drain that many times as fast for its seconds. A second multiplier on the same meter SHALL keep the stronger multiplier and the longer time. A multiplier whose cause is poison is part of a poison (survival-meters "Poison and burns drain health"), kept apart from the others: a cure of poison ends it and leaves the rest, and while both run the stronger one counts.

#### Scenario: A lone player eats manchineel
- **GIVEN** one offline player eating a manchineel
- **WHEN** the use ends
- **THEN** their thirst drains twice as fast for 60 s, then as before

#### Scenario: Solo, a cure leaves what is no poison
- **GIVEN** one offline player whose thirst is doubled by a manchineel and whose hunger is tripled by something else
- **WHEN** they eat a noni
- **THEN** their thirst drains as before and their hunger still three times as fast

### Requirement: Rolled outcomes
The effects of one use that share a positive roll group SHALL be rolled once: one roll picks at most one of them, weighted by their chances, and the rest of the weights picks none. Effects outside a group run as before.

#### Scenario: A lone player eats a beach mushroom
- **GIVEN** one offline player eating a beach mushroom (visions 0.4, +10 hunger 0.6, one group)
- **WHEN** the roll lands in the first 0.4
- **THEN** they see visions and gain no hunger
- **AND** when it lands above it, they gain 10 hunger and see no visions

### Requirement: A use that needs a fire says so
A use refused because no lit fire is near SHALL show "Hace falta un fuego al lado." ("You need a fire close by.") instead of the generic refusal.

#### Scenario: Wild tobacco with no fire
- **GIVEN** one offline player with wild tobacco and no fire near
- **WHEN** they press use
- **THEN** the refusal line names the fire

### Requirement: The Pescador eats raw seafood unharmed
Eating raw crab SHALL never poison a player whose background is the Pescador, nor raw fish outside a red tide (weather-daynight "The red tide"); every other background keeps the food's chance of poison.

#### Scenario: A lone Pescador eats a raw fish
- **GIVEN** one offline player who is the Pescador
- **WHEN** they eat a raw fish and the poison roll lands
- **THEN** they are fed and not poisoned

### Requirement: The wetsuit against coral cuts
A cut from a hazard on the ground taken while standing in the water (the reef shallows' urchins and stingray) SHALL be multiplied by the CORAL_DAMAGE modifiers of what the player wears; the wetsuit halves it. A sting on dry ground SHALL be untouched.

#### Scenario: A lone player in a wetsuit steps on a stingray
- **GIVEN** one offline player wearing the wetsuit top in a reef's shallows
- **WHEN** a stingray cuts them
- **THEN** they lose half the health a bare player loses

### Requirement: A background's kit
Each background MAY name a kit in its data (`starting_items`: item id and count). When the run sets a player's background, the host SHALL put the kit into that player's inventory, unit by unit, as far as their bags and weight limit allow, and SHALL hand it once a run: a second choice, a rejoin and a resumed client hand nothing. The kits: Pescador 1 fishing line; Mecánico 1 pliers and 4 nails; Médico 2 aloe and 2 rags; Maestro 1 nautical charts; Músico 1 coconut maracas; Ex-militar 1 machete and the military belt, worn; El Recomendado nothing. Every kit item is one a player can also find or make, so no rule needs a kit. Solo: the offline host hands the one player their kit as the run starts. Co-op: each player's own kit, handed by the host, shows in that player's bag on their own peer.

#### Scenario: A solo Mecánico starts with his tools
- **GIVEN** one offline player whose install saved Mecánico
- **WHEN** the run starts
- **THEN** their bag holds 1 pliers and 4 nails and nothing else

#### Scenario: One kit a run
- **GIVEN** one offline Ex-militar who started with a machete
- **WHEN** they ask to be an Ex-militar again, then a Pescador
- **THEN** they still carry 1 machete, no fishing line, and are still an Ex-militar

#### Scenario: A client's kit
- **GIVEN** a host who is a Mecánico and a client who picked Médico in the lobby
- **WHEN** the run starts
- **THEN** the host holds 2 aloe and 2 rags in the client's bag, the client sees them in its own, and the host's bag holds the pliers and nails and no aloe

#### Scenario: A client that comes back
- **GIVEN** a client Ex-militar in a run who carries his machete
- **WHEN** the client drops and comes back on a new connection
- **THEN** it takes its body over and still carries exactly 1 machete

### Requirement: Gull feathers
Gull feathers (`plumas`, `docs/ITEMS.md` Materials: "Plumas de gaviota", "Gull feathers"; counted as "plumas" and "feathers") SHALL be a material with the tinder tag:
- One feather SHALL stand for the one tinder that the fogata (3 driftwood + 1 tinder), the fogatica (2 driftwood + 1 tinder) and the raft's tin stove (1 driftwood + 1 tinder) ask for, exactly as one dry grass does.
- A player carrying both feathers and dry grass spends whichever comes first in their strip.
- A feather SHALL stack to 10 and weigh 0.1. It has no use of its own, no harvest hold and no risk.
- Its text SHALL say, in the Cuban voice, that it lights but stinks: "Plumas de gaviota del farallón, secas y livianitas. Prenden como yesca, pero la peste a pluma quemá no te la quita nadie." ("Gull feathers off the cliff, dry and light as anything. They catch like tinder, but nobody's getting that burned-feather stink off you.")
- It SHALL have its own 16×16 icon (art-pass "Item icons" and "Item icons read at a glance").

A lone player lights fires with feathers as a party does.

#### Scenario: Solo, a fogatica lit with a feather
- **GIVEN** one offline player on rock with 2 driftwood and 1 gull feather, no dry grass and no lighter
- **WHEN** they hold the fogatica's ground craft for its time
- **THEN** a fogatica stands lit where they stood, and the driftwood and the feather are spent

#### Scenario: A feather is tinder for the bench's fire
- **GIVEN** a solo player at a workbench carrying 3 driftwood and 1 gull feather
- **WHEN** the bench's recipe list is read
- **THEN** the "Fogata" row's tinder line reads "1/1 Yesca" and is not dimmed

#### Scenario: The feather's numbers
- **WHEN** `items/plumas.tres` is read
- **THEN** it is a material tagged as tinder, stacks to 10, weighs 0.1, has no use, and its icon is 16×16

### Requirement: A found page's chance
A found page with a chance below 1 SHALL be laid on an island it is due on only when that island's roll comes up: one roll of the run seed, the page's item, its point of interest and the island's place in the run, so the same island rolls the same on every load and no other dice move. An island whose roll fails does not count toward the page's islands. Chance 1 always lays it. Solo and co-op are the same.

#### Scenario: The same island rolls the same
- **GIVEN** one offline player and a page with chance 0.4 whose roll comes up on island 3
- **WHEN** island 3 loads again after a capture
- **THEN** the page lies there again

#### Scenario: Forty in a hundred
- **WHEN** a 0.4 page's roll is taken for run seeds 1 to 1000 on one island
- **THEN** it comes up on 350 to 450 of them

### Requirement: The cooler
A cooler SHALL be a second kind of sealed bundle, with its own numbers. It works the way the jaba amarrá does ("Sealed bundle"); only the numbers, the words and what is left differ.

- **Setting it down.** An empty cooler (`nevera`) in a player's hand is set down open on the ground by the ground recipe `nevera_abierta`. The prompt reads "Abrir Nevera", it takes a 1 s hold, and the empty cooler is spent. It needs no bench and no other material.
- **Filling it.** A press on the open cooler with a stack in hand puts that whole stack inside, up to 4 stacks. The prompt reads "Meter en la nevera:" and the item's name. A keepsake, a secret item and a bundle never go in.
- **Closing it.** A 1 s hold closes it, with the prompt "Cerrar la nevera". It is offered once something is inside and nothing in hand can go in, or once it holds 4.
  - The closed cooler (`nevera_cerrada`) goes to that player's inventory as one slot.
  - It is refused, changing nothing, when there is no free slot or it would pass the weight limit.
- **Picking it up empty.** An empty open cooler is picked up again for the empty cooler, with the prompt "Recoger Nevera".
- **Weight.** The empty cooler and the closed one each weigh 2; the closed one also weighs what it holds.
- **Sealed.** While closed it is sealed as a bundle is:
  - nothing counts, takes or uses what is inside;
  - no gull, raid crab or night thief finds food in it;
  - it changes hands whole;
  - only a capture's confiscation reaches inside.
- **Spoiling.** Food inside turns at half the carried pace ("Freshness inside a bundle").
- **Floating.** A fall overboard never takes the empty cooler or the closed one, and neither does the king tide or the hurricane's surge.
- **Opening it.** Opening the closed cooler is its use: "Abrir", a 1 s hold on the use button.
  - Each stack that fits comes out as it went in (count, uses left, freshness). What does not fit stays inside.
  - When the last stack is out, the empty cooler is left in the slot. No cloth and no rope come out or are spent.
  - A use that would bring nothing out is refused with the line "No te cabe na' de lo que hay en la nevera.".
- **Host.** The host owns the contents and sends them with the inventory to the player who carries it.
- **Solo.** One offline player sets the cooler down, fills it, closes it, carries it and opens it alone.

#### Scenario: Solo fills and closes the tour boat's cooler
- **GIVEN** one offline player on the mangrove key with the tour boat's empty cooler, 2 raw fish and 1 coconut, and no bench
- **WHEN** they:
  - hold interact 1 s with the cooler in hand;
  - press with the fish in hand;
  - press with the coconut in hand;
  - hold interact 1 s with nothing in hand
- **THEN** nothing is closed at 0.7 s of the last hold
- **AND** at 1 s they carry one closed cooler holding the 2 fish and the coconut
- **AND** the empty cooler is gone from their bag and the open one has left the ground

#### Scenario: Opening leaves the cooler
- **GIVEN** a player carrying a closed cooler that holds 2 raw fish
- **WHEN** they hold the use button 1 s on it
- **THEN** the 2 fish are in their bag with the freshness they had
- **AND** the empty cooler is in the slot the closed one held, and no cloth came out

#### Scenario: Nothing robs the cooler
- **GIVEN** a player whose only food is 2 raw fish in a closed cooler
- **WHEN** a gull looks for food in their hand, or a thief takes up to 5 food
- **THEN** neither finds any, and the fish are still in the cooler

#### Scenario: The cooler floats
- **GIVEN** a rider on a crossing with a closed cooler in hand
- **WHEN** they fall into the sea
- **THEN** the closed cooler and what is in it are still theirs

#### Scenario: An empty open cooler is picked up again
- **GIVEN** an open cooler on the ground with nothing in it
- **WHEN** a player with nothing in hand holds its take-down point
- **THEN** the open cooler leaves the ground and the empty cooler is back in their bag

### Requirement: Food on an open bundle
Stacks lying in an open bundle or an open cooler on the ground SHALL turn on the host's clock at the carried pace, the same as food carried loose. Once the bundle is tied or the cooler closed, they turn at the kind's pace instead. What lies in an open bundle still stays behind when the party sails. Solo: the same with one player.

#### Scenario: Fish turns on the open bundle
- **GIVEN** one offline player who puts 1 fresh raw fish (900 s) on an open bundle
- **WHEN** 100 s pass before they tie it
- **THEN** the fish has 100 s less freshness

#### Scenario: Fish turns in the open cooler
- **GIVEN** one offline player who puts 1 fresh raw fish (900 s) in an open cooler
- **WHEN** 100 s pass before they close it
- **THEN** the fish has 100 s less freshness, the carried pace and not the cooler's

### Requirement: A structure names its take-down verb
A recipe MAY name the prompt verb that takes its finished structure down. The take-down point SHALL then show that verb with the structure's name; a recipe that names none shows "Desarmar" as before. The take-down works the same either way: its hold, what it returns, and when it is offered. The open cooler is picked up with "Recoger". Solo: the same with one player.

#### Scenario: Picked up, not taken apart
- **GIVEN** an empty open cooler and an empty open bundle on the ground
- **WHEN** a player with nothing in hand stands at each
- **THEN** the cooler's point reads "Recoger Nevera" and the bundle's reads "Desarmar Jaba abierta"

### Requirement: A can of beer
The game SHALL have a can of beer (`cerveza`, "Lata de cerveza", no brand on it): a drink that stacks 4 and weighs 0.4, found only sealed in the floating cooler (island-generation "The floating cooler"), never laid as a pick-up, never in a trader's goods. Drinking it takes 1.5 s and uses up the can: the drinker's thirst rises by 5 at once and falls by 5 again 60 s later (it does not quench), and every living player within 3 tiles of the drinker, the drinker included, gains 10 Ánimo (crafting-inventory "A meter effect for the players nearby"): one can goes round. With exactly 1 player the drinker alone gains the 10 Ánimo.

#### Scenario: Solo, the beer
- **GIVEN** one offline player with thirst 50 and Ánimo 40 holding a can of beer
- **WHEN** they drink it
- **THEN** their thirst is 55 and their Ánimo 50 at once, the can is gone, and 60 s later thirst has lost 5 more than the normal drain alone would take

#### Scenario: The can goes round
- **GIVEN** a host who drinks a can of beer with a client 2 tiles away and another client 5 tiles away
- **WHEN** the drink is done
- **THEN** the host and the near client gain 10 Ánimo, and the far client gains nothing

#### Scenario: Only in the cooler
- **GIVEN** the game's content
- **WHEN** every chain, POI, layout and trader is read for where a can of beer is laid or sold
- **THEN** none lays or sells it, and the floating cooler's set piece holds one

### Requirement: Dealing the dominoes
The dominoes (`dominoes`, an oddity of weight 1, never spent, never rolled as loot) SHALL have one use, *Jugar* (action `DEAL`, 2 s), whose conditions are the night phase and a lit fire within 2 tiles of the user. When it completes on the host it asks the island's game to seat a table round its user (survival-meters "A night at the dominoes table"), and it spends nothing and applies no other effect: the box stays whole in the user's inventory whatever the answer. A refused *Jugar* use SHALL say why in its own words on the HUD: a failed night condition «El dominó es pa' la noche, al lado de la candela.», a failed fire condition the fire's usual words; any other refusal keeps its usual words. Solo: the same, on the one peer.

#### Scenario: Solo, by day
- **GIVEN** one offline player holding the dominoes at 14:00 by a lit fire
- **WHEN** they try *Jugar*
- **THEN** the use is refused with «El dominó es pa' la noche, al lado de la candela.»

#### Scenario: Solo, at night
- **GIVEN** one offline player holding the dominoes at 22:00 by a lit fire, a companion beside them
- **WHEN** they use *Jugar*
- **THEN** they sit at the table and the dominoes are still in their inventory, one box

### Requirement: The bale
The game SHALL have a bale (`fardo`, "Fardo"): a bundle wrapped in black plastic and tape whose contents are never named, that stacks 1, weighs 5 and has no use. It is found only adrift on a crossing (crossing "The bale adrift"), never laid as a pick-up by a chain, POI or layout, never in a trader's goods and never worth anything in a trade but to its owners (npcs-dialogue "The bale's owners: rob or trade"). It can be dropped and picked up again like any item. A solo player carries it alone.

#### Scenario: Solo carries the bale
- **GIVEN** one offline player with an empty bag who took the bale at sea
- **WHEN** their bag is read
- **THEN** it holds one bale and weighs 5

#### Scenario: Only adrift
- **GIVEN** the game's content
- **WHEN** every chain, POI, layout and trader is read for where a bale is laid or sold
- **THEN** none lays or sells it, and the bale's tuning floats it

### Requirement: A found page of a chain variant
A found page MAY name a chain variant. It SHALL be laid only on an island that is that variant, by the rules of "A found page"; any other island neither gets it nor counts toward its islands. *La lista de Caridad* and Caridad's letter lie so by the keeper's house of the dark lighthouse, once a run each. Solo and co-op are the same.

#### Scenario: Solo on the dark lighthouse
- **GIVEN** a 1-player run, offline, landing on the dark lighthouse
- **WHEN** the island has loaded
- **THEN** one list and one letter lie within 4 cells of the keeper's house

#### Scenario: The standard lighthouse has neither
- **GIVEN** a 1-player run, offline, landing on the standard lighthouse key
- **WHEN** the island has loaded
- **THEN** no list and no letter lie on it

### Requirement: Pick-up effects with conditions
An effect that an item applies when it is picked up SHALL land only while its own conditions hold for the player who took it, whatever the effect's kind. An effect with no conditions always lands. Solo: the same for one player.

#### Scenario: A letter found, not given
- **GIVEN** one offline player and Caridad's letter on the ground, `caridad_carta` not set
- **WHEN** the player picks it up
- **THEN** `caridad_carta_hallada` is set

#### Scenario: A letter given and put down
- **GIVEN** one offline player who had the letter from Caridad's hand (`caridad_carta` set) and put it down
- **WHEN** the player picks it up again
- **THEN** `caridad_carta_hallada` is not set

### Requirement: What is used leaves the hand
Using up an item SHALL take the unit from the stack used, never from another stack of the same item. Paying a trader, an informer or an inspector SHALL take from the stack in hand first and only then from other stacks of that item.

#### Scenario: Solo eats the rotten one
- **GIVEN** one offline player with two fresh cooked fish in one slot and a rotten one in another
- **WHEN** they eat the rotten one
- **THEN** the two fresh ones are left

### Requirement: A craft with no room
When a finished craft's output does not fit the inventory on an island, the host SHALL lay what does not fit on the ground where the player stands, and the inputs are spent. Off the island nothing is crafted and nothing is spent.

#### Scenario: Solo, a rope and a full bag
- **GIVEN** one offline player with every slot full after the inputs are spent
- **WHEN** they finish twisting a rope
- **THEN** the rope lies where they stand

### Requirement: What a fire or a trap gives back
Raw food in a pot or on the roasting sticks when their fire goes for good, and bait taken back from a trap, SHALL come back with the freshness it had, and an item with uses SHALL come back with the one use it gave.

#### Scenario: Solo, a dying fogatica
- **GIVEN** one offline player whose pot holds a rotten raw fish and a swig of rum
- **WHEN** the fogatica dies
- **THEN** the fish on the ground is still rotten and the rum has one swig

### Requirement: The solar charger in the sun
The solar charger SHALL have one use, *Cargar*: 10 seconds, by day (08:00 to 18:00) under a clear sky, which gives +6 morale to every living player within 5 tiles, the user included, once a day each. It is never spent and makes no noise. At any other hour or under any other sky the use SHALL be refused with a line that says it wants the sun. One player offline: the same.

#### Scenario: Solo, a clear morning
- **GIVEN** one offline player with the charger at 50 morale, by day under a clear sky
- **WHEN** they use it twice
- **THEN** their morale is 56 and the charger is still in the bag

#### Scenario: No sun
- **GIVEN** the same player at night, or by day under a squall
- **WHEN** they try to use it
- **THEN** nothing happens and the line says it charges by day under a clear sky

### Requirement: The old baseball
The old baseball (`pelota`) SHALL be a thrown weapon of 8 damage and 6 tiles of reach. Used ("Tirar", 3 s) it SHALL give 5 Ánimo to every living player within 5 tiles of its user, the user included, once a day each, and is not spent. It MAY lie by the reef's empty raft (40%) and by the blue raft beside the freighter (60%), laid after everything else on dice of its own. Solo: one offline player is lifted by tossing it up alone.

#### Scenario: Tossed up alone
- **GIVEN** a lone player, offline, with the ball
- **WHEN** they toss it up twice the same day
- **THEN** they gain 5 Ánimo once and still hold the ball

### Requirement: Wreck oddities
The content SHALL hold the GPS, the boxed cigars, the old newspaper, the hand pump and the freighter's log, each found in at least one place of a run, laid after every other find by its own dice. A cigar SHALL need a lit fire near, give +15 Ánimo and send up a puff the patrol boat sees by the rule it sees a fire's smoke by, once. A newspaper sheet SHALL serve as tinder, and reading one SHALL give +5 Ánimo the first time and spend no sheet.

#### Scenario: Solo, a cigar by the shore by day
- **GIVEN** one offline player beside a fire, four tiles from the water by day, with the patrol boat in sight
- **WHEN** they smoke a cigar
- **THEN** their Ánimo rises by 15 and the boat goes to look at the smoke

### Requirement: The signed baseball
The keepsake *Pelota firmada* (`pelota_firmada`) SHALL have one use, to throw it: 3 s, never spent. Every living player within 8 tiles of the thrower, the thrower included, gains 10 Ánimo, once a day for each of them. The throw is a noise of 4 tiles heard on every screen, so a second throw the same day still sounds and gives nothing. Solo alternative: with exactly 1 player, offline, the thrower gains the 10.

#### Scenario: Solo, twice in a day
- **GIVEN** one offline player at Ánimo 40 with the ball
- **WHEN** they throw it twice on one day
- **THEN** their Ánimo is 50 and the ball is still in the bag

### Requirement: The other four background recipes are taught
The run SHALL lay four found pages, one for each other background recipe: the clinic's prescription (suero casero) by the flotsam line from island 4, the teacher's notebook (agua de sereno) by the limestone cave from island 4, the songbook (maracas de coco) by the palm grove from island 4, and the reservist's manual (pala de campaña) by the empty raft from island 5, each also by a point every storm key has. Each teaches its recipe in a 2 s read and stays in the bag. Solo the same.

#### Scenario: A lone Pescador reads the songbook
- **GIVEN** one offline player who is the Pescador, carrying the songbook
- **WHEN** they read it
- **THEN** the notice row reads "Aprendiste: Maracas de coco", the bench lists the maracas, and the songbook is still in the bag

#### Scenario: A solo run lays all four
- **GIVEN** one offline player
- **WHEN** they reach the sandbar, the coast cay, the mangrove, the lighthouse key and then the storm key, or a reef with no cave
- **THEN** by island 5 each page has lain once, within 6 tiles of its point, where they can walk, on no island before its own

### Requirement: Stirring an item into another
An item use MAY have the action *Batir* (`MIX`): the item is stirred into something its conditions ask for, and its effects make the result. Such a use SHALL run like any other use (its conditions, its hold, its effects, spending the item) and SHALL be named *Batir* / *Stir* on the HUD and the item card. The same with one player offline.

#### Scenario: The verb is named
- **GIVEN** an item whose use is *Batir*
- **WHEN** a player looks at it in the inventory, in Spanish or in English
- **THEN** the use reads *Batir* or *Stir*

#### Scenario: No bench needed
- **GIVEN** one offline player on the shipwreck reef, which has no workbench, with a sugar and a rain cup
- **WHEN** they use the sugar's *Batir*
- **THEN** it makes a milordo

#### Scenario: Refused for the ordinary reasons
- **GIVEN** one offline player with a sugar and no rain cup
- **WHEN** they try the sugar's *Batir*
- **THEN** it is refused as any use whose condition fails, and the sugar stays

### Requirement: A full bag says so
Over a thing that would put an item in the player's bag, the prompt SHALL add a row while the bag has no room for it: "No te cabe: suelta algo con [G]." for the slots, "Pesa mucho: suelta algo con [G]." for the weight, with the give button's name on the device in use. A sealed bundle on the ground counts with what is tied up in it. Aboard a deck at sea the lashing or a paddle is always within reach and takes the press; under its prompt a row SHALL name the item that goes by, or floats beside the deck, and would have had the press with room in the bag, for as long as it is within reach: "Coco: no te cabe. Suelta algo con [G]." or "Coco: pesa mucho. Suelta algo con [G]."; none for a plank, a bottle with a note or somebody to help, which go in no bag, and none for what a rider threw over. Clean water drawn in cups (a well, the quarry's pit, a rain catcher, a still) is then drunk on the spot by a thirsty player, with the cup's effect and one cup spent, and the row says "No te cabe: lo bebes aquí."; the pool's never is. A thing the bag has no room for gives up the button to anything else within reach that the player can use, whatever the priority or the distance of either; alone, it keeps its prompt and its row. One offline player is the same.

#### Scenario: Solo with every slot taken
- **GIVEN** one offline player with no free slot beside a rope on the ground
- **WHEN** the prompt is drawn, then they press
- **THEN** it reads "No te cabe: suelta algo con [G]." under the rope's name, and the rope stays where it lies

#### Scenario: Solo dying of thirst at the well
- **GIVEN** one offline player with no free slot and thirst 40 at the lighthouse well
- **WHEN** they hold interact
- **THEN** their thirst is 70, no cup is in the bag and the bucket has gone down

#### Scenario: The pool is not for that
- **GIVEN** one offline player with no free slot and thirst 10 at the hotel's pool
- **WHEN** they hold interact
- **THEN** nothing is drawn and nothing is drunk

#### Scenario: Solo, a log in the raft's site
- **GIVEN** one offline player with a full bag, standing nearer to a log on the ground than to the raft's site it lies in
- **WHEN** they look at the prompt and hold interact
- **THEN** it names the raft's site, and the raft gets built

#### Scenario: Solo, a coconut drifts by a full bag
- **GIVEN** one offline rider at the rail with no free slot
- **WHEN** a coconut drifts within reach
- **THEN** the press is for the paddle or the lashing, and the prompt adds "Coco: no te cabe. Suelta algo con [G]."; with a slot free the press takes the coconut and nothing is added

### Requirement: A page among the roots
A found page whose point of interest has no free dry cell within 3 tiles SHALL be laid on the nearest free cell a player can walk to of dry ground or mangrove roots. A page with dry ground that near is laid as before. The same with exactly 1 player, offline.

#### Scenario: Solo reads the menu by the boat
- **GIVEN** one offline player on the mangrove cay, run seed 3
- **WHEN** they walk to the sunk tour boat
- **THEN** its menu lies within 3 tiles of it and can be picked up

### Requirement: Every item does something and says it
Every item of the catalog SHALL do something the run reads: a use, gear, a keepsake's effect, a tag or capability something reads, or a part in a recipe, a route, a quest or a tuning table. Every item SHALL say on its card what it is for, in Spanish and English: a description, or for a keepsake its effect. A test SHALL read the whole catalog and name the item that does neither. A lone player can use every one of them.

#### Scenario: A new item with nothing to do
- **GIVEN** an item added to the catalog that nothing reads
- **WHEN** the tests run
- **THEN** they fail with its id

### Requirement: The tire's sandals
A tire SHALL be cut into a pair of sandals anywhere, with no bench: its use takes 12 s, asks for a blade and a rope, and spends the tire and the rope. The bench recipe stays. One player does it alone.

#### Scenario: Solo, sandals on a beach
- **GIVEN** one offline player away from any bench with a tire, a rope and a knife
- **WHEN** they hold the tire's use for 12 s
- **THEN** they hold sandals, and the tire and the rope are spent

### Requirement: The expired pills
A player SHALL be able to swallow one of the expired pills: half the time it gives 30 health, 1 time in 10 it poisons, and otherwise nothing happens (`docs/ITEMS.md` "Expired medicine"). A Médico reads the label and is never poisoned. The host rolls. Doctor Alfredo's dose is unchanged. A lone player swallows theirs the same way.

#### Scenario: Solo, a good one
- **GIVEN** one offline player at 50 health who is no Médico
- **WHEN** they swallow a pill on a roll in the healing half
- **THEN** they have 80 health and one pill less

#### Scenario: Solo, a Médico
- **GIVEN** one offline Médico
- **WHEN** they swallow a pill on the roll that poisons others
- **THEN** they are not poisoned

### Requirement: The ration book burns
The ration book SHALL count as tinder for a fire, and stay worth its points to a trader. One player lights a fire with it alone.

#### Scenario: Solo, the book as tinder
- **GIVEN** one offline player with three driftwood, a lighter and a ration book, and no dry grass
- **WHEN** they build a fire
- **THEN** the fire is lit and the book is spent

### Requirement: The fire says what it can take
While the prompt is on a lit fire or a lit raft's stove, on its sticks or on its pot, it SHALL add at most one row. With raw food still roasting it says it is not done. With bare sticks and no pot, and nothing in hand that goes on the fire, it names the first thing in the bag that roasts, else the pot, as what to take in hand. With the pot on and nothing in hand that goes in it, it names the first food of the bag that does; with none, how many things a dish takes; once there are enough, that the hand has to be empty, if it is not. A fire that is out adds nothing, and an unnamed plant is never named. The row reads what this peer holds and changes nothing; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, the fish in the bag
- **GIVEN** one offline player at a lit fire with a knife in hand and raw fish in the bag
- **WHEN** they look at the fire
- **THEN** under its own verb the prompt reads "Pa' la candela, cógelo en la mano: Pescado crudo", and with the fish in hand it does not

#### Scenario: Solo, taken off too soon
- **GIVEN** a raw fish on the sticks
- **WHEN** a player looks at it before it is done
- **THEN** the prompt adds "Todavía le falta candela."

#### Scenario: Solo, a knife over a full enough pot
- **GIVEN** a pot with 2 raw fish in it on a lit fire and a player with a knife in hand
- **WHEN** they look at the fire
- **THEN** the prompt adds "Pa' cocinar, con la mano vacía."

### Requirement: What came of fishing is said
When a try at fishing by hand ends with no fish in the bag, the fisher's own notice row SHALL say why: the spear missed, nothing bit, the net came up empty, or there was no room and the catch lies at their feet. A bird that takes the fish off the line is named as any thief is. The host decides and tells the one player it concerns; nobody else sees it. With exactly 1 player, offline, it is the same and nothing is sent.

#### Scenario: Solo, a miss
- **GIVEN** one offline player in the shallows with a spear
- **WHEN** they hold the strike and the dice bring nothing
- **THEN** the notice row reads "Se te fue el pescao. Dale otra vez."

#### Scenario: Solo, a full bag
- **GIVEN** one offline player with no room in the bag
- **WHEN** the spear brings a fish
- **THEN** the fish lies at their feet and the notice row says so

#### Scenario: Only the fisher hears
- **GIVEN** a host and a client who fishes
- **WHEN** the client's strike misses
- **THEN** the client's screen says so and the host's does not

### Requirement: What a food or water structure waits for
A trap, a drying line, a rain catcher and a solar still with nothing to give SHALL say what they wait for when a player stands in reach: an empty trap wants bait in hand, a robbed one a fire beside it against the crabs and the night against the gull (which robs from dawn to dusk and minds no fire), a baited one the whole night; an empty line a raw catch in hand, or that the one in hand is rotten, a hung one the sun it has or lacks, or that it rotted there; an empty catcher the rain, or that it is filling; an empty still the sun, or that it drips. With something to press, the row goes under the verb. With nothing to press for this player and nothing else in reach, the row shows alone with no key, and a press does nothing there. Once there is something to take, the row is gone. It reads what this peer holds; with exactly 1 player, offline, it is the same.

#### Scenario: Solo, a trap just built
- **GIVEN** one offline player beside an empty trap with nothing in hand
- **WHEN** they stand there
- **THEN** "Nasa vacía: tráele carnada en la mano." shows over it with no key; with raw fish in hand the prompt offers to bait it

#### Scenario: Solo, an empty rain catcher
- **GIVEN** one offline player beside an empty rain catcher under a clear sky
- **WHEN** they look at it, and then a squall falls
- **THEN** under its take-down verb it reads "Vacío hasta que llueva.", then "Vacío: se 'tá llenando."

#### Scenario: Solo, fish hung at dusk
- **GIVEN** a raw fish on the line at night
- **WHEN** a player looks at it
- **THEN** it reads "Sin sol del día no se seca."

#### Scenario: Solo, a trap a gull robbed
- **GIVEN** one offline player's trap whose bait a gull took at dusk with a fire burning beside it
- **WHEN** they look at it
- **THEN** it reads "Te robaron la carnada. Al cangrejo lo aguanta una candela; a la gaviota, la noche."

### Requirement: Setting a stack down
A player on an island and on their feet SHALL be able to set down the whole stack of one slot: it leaves their inventory and lies beside their feet, on the side they face where there is room, on the same kind of ground, clear of what already lies there, where any player takes it like anything else and crabs, gulls and raids find it. On every peer their body SHALL bend and the thing go down to the ground from their low hands on the side they face, never across the head or the face: beside them, before them, or behind their figure when they face away from us. Who walks on takes that hand with them: the thing SHALL leave the hand where the figure is in each frame, as low as the hand is in the water, and go down before it goes across. Of who wades little more than the head is out: what would lie over their face there goes by behind them until they are past it or stand still. Where it lies is the host's, by the way they last walked; a figure that its work has turned another way since SHALL turn to the side it lies on, so that hand, body and place agree on every peer. What a full bag lets fall goes down the same way; that, a torch and a trap lie at their very feet, and one who faces away from us SHALL turn to their right to lay it. A bait goes down the same way into its nasa, and whoever faces the nasa SHALL go on facing it. Whoever walks on SHALL neither turn nor bend, and one who crouches only turns. It lies as it was carried: its count, the uses left, its freshness, and what is tied up in a sealed bundle, which goes back in a bag whole or not at all. Food set down goes on spoiling at the pace it had in the bag. Taking back what was set down has none of the item's pick-up effects. The host checks and lays it; the request names a slot only. On a crossing, a rider aboard a deck that still floats (not tied down, not in the water) SHALL throw the stack over the side the same way, and it floats beside the deck (crossing "What the sea takes"); what never leaves a falling rider's hand (an item whose data sets `kept_overboard`: the knife, a sealed bundle) stays in the bag. Nothing is set down in deep water, by a player who is down, dead or captive, or who waits on the next shore, and never a keepsake or something worn. With exactly one player, offline, all of this is the same.

#### Scenario: Solo makes room
- **GIVEN** one offline player whose bag is at its weight limit with driftwood
- **WHEN** they set the driftwood down
- **THEN** the whole stack lies beside them and a rope now fits

#### Scenario: Solo, the ground is no icebox
- **GIVEN** one offline player with a food that has 50 s of freshness left
- **WHEN** they set it down and take it back 20 s later
- **THEN** it has 30 s left

#### Scenario: A client's bundle
- **GIVEN** a client with a sealed bundle in slot 1
- **WHEN** it asks to set slot 1 down
- **THEN** every peer sees one bundle lying there and knows its weight, and the host's player can take it whole

#### Scenario: Solo makes room at sea
- **GIVEN** one offline rider aboard the raft with every slot full, 3 nails in the first, and a coconut drifting by the rail
- **WHEN** they set the nails down
- **THEN** the 3 nails float beside the deck, nothing lies on it, and the coconut goes in the bag

#### Scenario: Solo keeps the knife
- **GIVEN** one offline rider aboard the raft
- **WHEN** they try to set the knife down, or anything while they are in the water
- **THEN** it stays in the bag and the line reads "En plena travesía no se puede."

#### Scenario: Solo, facing away
- **GIVEN** one offline player facing up, with nothing lying near
- **WHEN** they set a rope down
- **THEN** they bend, the rope lies beyond their feet and to one side, where it shows, and on its way down it is behind their figure

#### Scenario: Solo, after some work
- **GIVEN** one offline player who walked right to a tree and turned left to work at it
- **WHEN** they set a board down without another step
- **THEN** they turn right as they bend, and the board goes down from their right hand to lie on their right

#### Scenario: A full bag
- **GIVEN** a solo player facing right with no room in the bag
- **WHEN** something they made does not fit
- **THEN** they bend and it goes down from their right hand

#### Scenario: Solo, on the way
- **GIVEN** one offline player who walks or runs on, in any of the four ways, on the sand or in the shallows
- **WHEN** they set a fish down without stopping
- **THEN** it leaves the low hand that goes on with them, is never drawn over their head or face, and lies where the host put it

#### Scenario: A guest on the way
- **GIVEN** a host and two clients, one of whom walks
- **WHEN** the one who walks sets a fish down
- **THEN** on all three screens it leaves that player's hand where that screen has them, and lies in one place on all three

### Requirement: Hot food heals a little
Food that comes off a fire SHALL give health to whoever eats it, at once, besides its hunger: 5 for a small bite (cooked crab, cooked turtle eggs, the grapefruit steak), 10 for a roast (cooked fish, hutía, iguana) and 15 for a pot dish (sancocho, salted or seasoned too). Food eaten raw, dried, canned or off the tree gives none, and neither do the pot's compota, which is left to cool, and its bad dish; noni and sábila keep their own. Turned food gives its share as it does of every gain ("Spoilage"). A hurt player may eat hot food on a full stomach for the health alone. The numbers are in each item's file. One offline player eats alone.

#### Scenario: Solo, hurt and full
- **GIVEN** one offline player at 50 health with hunger 100 holding a cooked fish
- **WHEN** they eat it
- **THEN** health is 60, hunger is 100 and the fish is gone

#### Scenario: Solo, a fish that has turned
- **GIVEN** one offline player at 50 health holding a cooked fish that is *pasao*
- **WHEN** they eat it
- **THEN** health is 55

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

### Requirement: What opens a can
A food that cannot be had without a tool (every use of it on oneself asks for one: the can, for something that opens a can) SHALL ask for the same tool wherever it is opened: in the hand, over the pot and for a companion. The tool wears as it does in the hand and what the food leaves (the empty can) goes to whoever opened it, or to the cook when it went in the pot ("What the pot's food leaves"). Without the tool nothing is taken and nothing changes, and the prompt over the pot or the companion SHALL say what is missing ("Te falta con qué abrir la lata."). Nor does the row of a lit fire ("The fire says what it can take") name one the player cannot open. A food that some use opens with no tool (a coconut, on a rock) is not held to this. The can's words SHALL name what opens it. One offline player is held to the same.

#### Scenario: Solo, by hand or in the pot
- **GIVEN** one offline player with 2 cans and a pair of pliers
- **WHEN** they eat one and put the other in a pot
- **THEN** the pliers have 2 uses less and they have 1 empty can, and the other when the pot is cooked

### Requirement: A drink given is the drink taken
A drink that stands a teammate up SHALL do to them, once up, everything it does to whoever drinks it: the suero quenches, heals and cools. A lone player in a last stand gets the same from their own.

#### Scenario: The suero for a teammate
- **GIVEN** a teammate down at 80 Calor
- **WHEN** a player gives them a suero casero
- **THEN** they stand, at 70 Calor

#### Scenario: Solo, the last stand
- **GIVEN** one offline player in a last stand at 80 Calor with a suero casero
- **WHEN** they drink it
- **THEN** they stand, at 70 Calor

### Requirement: What the pot's food leaves
What a food put whole in the pot leaves (the empty can, the conch's shell) SHALL come to whoever cooks it, with the dish, and not when it goes in: until then the food can still be taken back out whole, or spill whole with the pot, and leaves nothing. At sea, on the raft's stove, the cook is who eats the first portion. What does not fit the cook's bag follows "A remainder with no room". One offline player is held to the same.

#### Scenario: Solo, a can in and out
- **GIVEN** one offline player with one pot, one can and something that opens it, at a lit fire
- **WHEN** they set the pot, put the can in and take it back out, twice
- **THEN** they carry one can and one pot, and the opener has two uses less

#### Scenario: Solo, cooked
- **GIVEN** the same player with the can and a conch in the pot
- **WHEN** they cook
- **THEN** they have the dish, one empty can and the conch's horn

#### Scenario: Solo, at sea
- **GIVEN** one offline rider on a raft whose lit stove holds a can and a fish
- **WHEN** they eat from it until it is empty
- **THEN** they have one empty can

### Requirement: Bench work chosen again
Choosing at the same workbench the recipe already under way there SHALL change nothing: the work goes on from where it was. Another recipe, or another bench, starts anew. Exactly 1 player, offline, the same.

#### Scenario: Solo, pressed twice
- **GIVEN** one offline player halfway through twisting a rope
- **WHEN** they choose it again at that bench
- **THEN** half of it is still done

### Requirement: The bench answers along its width
A workbench SHALL be within reach from any spot of its drawn width, 16 px to each side of its middle, for its list, its work and its sites alike. Exactly 1 player, offline, the same.

#### Scenario: Solo, at the end of the table
- **GIVEN** one offline player a tile and a half from the end of the table, farther than that from its middle
- **WHEN** they look at the prompt
- **THEN** it offers the bench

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

### Requirement: Waiting for a stick is not working
A build SHALL be a player's work only while it can go on: while it lacks something it is made of, whoever is at it has the ordinary hunger and is not shown working, also with the key held at a build with stages (the raft) whose next stage is not all in. Once the last of it is in, whoever put it there, those who are at it and still in reach go on by themselves; at a build with stages, whoever still holds the key. What is in and how far it got stay. With exactly one player, offline, this is the same.

#### Scenario: Solo, one stick in and the night comes
- **GIVEN** one offline player who put one stick in a new Fogata and has no more, beside a fire that lasts the night
- **WHEN** they lie down beside it until dawn
- **THEN** their hunger falls as for anybody who sleeps, not twice as fast, and the hint to lie down says what dawn finds

#### Scenario: Solo, the rest of it comes
- **GIVEN** the same Fogata in the morning
- **WHEN** they put in the last of what was missing
- **THEN** it goes on being built, with the hunger of working

#### Scenario: Solo, the raft's next stage lacks its wood
- **GIVEN** one offline player who has just finished a stage of the raft and holds the key still, with no wood for the next
- **WHEN** they go on holding it
- **THEN** nothing is built, their hunger falls as with the key up, and their hands are not drawn at work

### Requirement: Whoever goes down lets go of the work
A player who goes down (alone, into a last stand), is taken captive or dies SHALL let go of any build, mend or fitting they were working, as of a craft at the bench. What was done of it SHALL stay done and what was put in SHALL stay in, on every peer. It SHALL NOT go on again by itself when they are up: one press by them or by anybody else goes on with it.

#### Scenario: Solo, a last stand beside the raft
- **GIVEN** one offline player three seconds into the 10 s mend of a raft
- **WHEN** they fall into a last stand beside it and lie there for 10 s
- **THEN** the mend stands at three seconds, and the raft is as worn as it was
- **AND** on their feet again with a drink, one press finishes it in the seven that are left

#### Scenario: A friend takes it up
- **GIVEN** a player who goes down with a fitting half done
- **WHEN** a friend beside the raft presses interact on it
- **THEN** it goes on from the half

### Requirement: What carries a player turns nobody round
The side a player faces, for what they set down and for a flare they throw, SHALL be the way they last walked or swam by themselves (down before they ever did). What carries them SHALL NOT change it: the push of the weather on whoever stands in it, the current under one with no strength left to swim, a friend who drags them. Nor does it count as a step for the apuntes: whoever stands still in the wind can watch an animal from there.

#### Scenario: Solo in the hurricane
- **GIVEN** one offline player out in the hurricane, whose wind blows to the left, who walked right and stands still
- **WHEN** they set a stack down
- **THEN** it lies on their right, where they look

#### Scenario: Solo, adrift
- **GIVEN** one offline player who swam left to a beach 4 tiles off with a flare, and whose energy ran out in deep water, where the current goes right
- **WHEN** they throw the flare
- **THEN** it lands on the beach they look at

#### Scenario: Dragged
- **GIVEN** a player who walked right, went down and was dragged to the left by a friend
- **WHEN** they are up again and set a stack down
- **THEN** it lies on their right

### Requirement: What a bench placed lands on every peer
A client that saw a build placed at a bench under way SHALL see what it became land squashed in the ring of dust and spring back, as the host does ("A finished build puffs and lands"), when the structure reaches it while the dust lasts. One who joins later SHALL see it stand.

#### Scenario: A guest by the rain catcher
- **GIVEN** a host and a client who watches the host's player build a rain catcher
- **WHEN** it is done
- **THEN** on both screens a ring of dust opens and the catcher lands in it

#### Scenario: Solo
- **GIVEN** one offline player who finishes a rain catcher
- **WHEN** it is done
- **THEN** it lands in its dust at once
