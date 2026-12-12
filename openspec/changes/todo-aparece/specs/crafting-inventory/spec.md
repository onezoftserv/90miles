# Spec Delta

## ADDED Requirements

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

## MODIFIED Requirements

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
