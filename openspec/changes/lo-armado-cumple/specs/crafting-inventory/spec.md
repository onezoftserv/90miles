## MODIFIED Requirements

### Requirement: Ground craft
A recipe marked `ground_craft` whose output is a structure SHALL be made with no workbench: the player holds interact where they stand for the recipe's time (or the carried fast tool's time) with every input and tool in their own inventory, and the host puts the finished structure on the centre of the cell under them. The cell must be ground the recipe allows (never water) with no build site, raft or other structure within 1.5 tiles of its centre. The hold is offered only to the player themself, only while it can succeed, and only when no other interactable is in reach. Letting go or walking out of reach of where the press began makes nothing and spends nothing. When it completes the host takes the inputs, spends one use of the fast tool or, without one, the recipe's `ground_energy` from the player, and spawns the structure on every peer; a client never makes it itself. A ground recipe is never placed as a build site and never listed at a workbench. The fogatica (`small_fire.tres`) is the first: 2 driftwood and 1 tinder on beach, dune, rock, scrub, shingle, hammock or cliff (a cliff cell is ground a player walks on, and a fire is no obstacle, so it closes no way; there it is the cliff fire of escape-routes); 12 s and 10 energy by friction, 1 s with a lighter, 10 s with flint and steel; a fire that burns 150 s and is removed when it goes out, leaving no embers. One offline player makes it alone.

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

### Requirement: Drying rack
The drying rack (`tendedero.tres`) SHALL be a ground recipe: 2 driftwood, 6 s, offered while raw fish, lobster or crab is in the player's hand, on any land, with no bench. A player with an item that dries (`dries_into`) in hand SHALL hang that stack on it by interacting, up to the tuning's 4 units of one item; a stack already podrido is not hung. While it is day, no rain falls from any weather (the squall's, the hurricane's) and no norte's grey sky (`weather-daynight` "The norte's grey sky") covers it, the hung food dries for the item's `dry_time_s`; adding more restarts that time. Night, rain and the grey sky SHALL NOT dry it. What hangs keeps spoiling until it is dry, and food that rots first never dries: the rack says so and it is taken down as it is. A player with nothing to hang takes what hangs: the dried item once dry, else the food as it is. The rack's item, count, dried state and whether what hangs has rotted SHALL reach every client. Solo: one offline player builds, hangs and collects alone.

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

### Requirement: Thrown flare
The flare SHALL be a one-use item whose use throws it: the host takes it from the thrower and puts a burning flare where it lands, which is the farthest point that is not water on the line from the thrower `radius_tiles` along the way their body last moved (down before it ever moved); with no such point it lands at the thrower's feet when they stand on dry ground, and when they do not the throw is refused, the flare stays with them and they read "Pa' ese lao cae al agua y se apaga. Mira pa' tierra.". It burns `duration_s` (times `wet_burn_mult` as fast under a weather that puts fires out) and then goes. No more than `max_burning` burn at once; one more is refused, stays with the thrower and says so. The client sends only the use; every peer shows the flare where the host put it. One offline player throws it alone.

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

### Requirement: Setting a light down
A lamp or torch SHALL offer "Poner": the host takes the unit in hand out of the inventory and lays it as a pick-up where the player stands, with the uses it had. Lying there in a lit phase it is lit and burns its own fuel at the same rate; dry, it is replaced by its remainder item. Picking it up gives it back with the uses left. It is refused, changing nothing, where the player stands in water, and the line reads "En el agua no alumbra: eso va en tierra.". A client never lays it itself.

#### Scenario: Solo sets a lamp down and takes it back
- **GIVEN** one offline player at night whose chismosa has 4 uses
- **WHEN** they use "Poner", wait 45 s and pick it up
- **THEN** a chismosa lay lit at their feet, and they carry it again with 3 uses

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
