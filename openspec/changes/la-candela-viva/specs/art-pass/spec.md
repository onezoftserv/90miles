## ADDED Requirements

### Requirement: Flames are the brightest thing at night
The flame of a lit camp fire, of a raft's lit stove, of a torch or a chismosa in a hand or on the ground, of a burning flare, of a lit candle and the bulb of a running generator SHALL be drawn in their own colours at every hour, whatever the sky's tint and the dark on the screen are. What they burn on SHALL stay in the dark with everything else. The embers of a fire just out, a lit stove and a lit candle SHALL open the night a little round themselves (24 px at most); that is drawing only, no light for any rule. The same with exactly 1 player, offline.

#### Scenario: Solo, a fire at midnight
- **GIVEN** one offline player beside a lit fire at night
- **WHEN** it is drawn
- **THEN** its flame has the colours it has at noon and its wood is as dark as the sand

#### Scenario: Embers to find it by
- **GIVEN** the same fire just put out
- **WHEN** ten seconds pass
- **THEN** some of its embers still glow in a small clear place, and no rule counts it as a light or a fire

### Requirement: A fire says how it burns
Every peer SHALL draw a camp fire by the moment of its life, worked out from its lit and low states alone: it catches (a small flame, then a half one), burns whole in an uneven beat of its own, sinks to a small flame while it burns low, leaps higher than its wood with a handful of sparks when it is fed, and is beaten down in steps by a weather that will put it out, in time with the seconds that weather takes. Its light SHALL be weaker while it is small and its reach SHALL NOT change. A peer that joins SHALL see the fire as it is, with no moment played. With "Reducir destellos" on its light holds steady and the shape of the flame still tells. A lone offline player sees the same.

#### Scenario: Solo, the last minute
- **GIVEN** one offline player with a driftwood by a fire that has just begun to burn low
- **WHEN** they look at it, then feed it
- **THEN** its flame is small and its light weaker, then it leaps with sparks, and then burns whole

#### Scenario: A squall
- **GIVEN** a lit fire when a squall starts
- **WHEN** the seconds the squall takes to put it out go by
- **THEN** its flame is drawn whole, then half, then small, with the rain jumping off the wood, and it goes out when the host says so

#### Scenario: On a client
- **GIVEN** a host and a client by a fire of the host's
- **WHEN** it burns low and is fed on the host
- **THEN** it sinks and leaps on the client, and nothing new was sent

### Requirement: A fire dies
When a fire goes out every peer SHALL see its flame drop to a tongue and go, a puff of white smoke climb (thicker in the rain), thinner smoke for about two seconds, and the embers in its wood go out one by one within half a minute. A fire that leaves nothing behind SHALL also leave a burnt place on the ground that is gone within three seconds, the column that stood over it SHALL climb out from where it was, and its pool of light SHALL die down there; no fire's light SHALL grow as it goes out. A fire left behind with its island SHALL end with no sign on the next one. Solo, offline, it is the same.

#### Scenario: Solo, a fogatica burns out
- **GIVEN** one offline player by a fogatica
- **WHEN** it burns out
- **THEN** the fire is gone as before, and a burnt place and a last smoke are seen where it was, for a moment

#### Scenario: Solo, a low fire at night
- **GIVEN** one offline player by a fire in its last minute
- **WHEN** it goes out
- **THEN** its pool only ever gets weaker, and is dark within half a second

#### Scenario: The party sails
- **GIVEN** a lit fogatica on the beach
- **WHEN** the party arrives at the next island
- **THEN** no smoke and no burnt place are drawn there

### Requirement: Smoke tells the truth
Every smoke of a fire SHALL be one kind of column: puffs that are born at its foot, climb in whole pixels, grow, lean with the wind the palms lean in and break up at the top, with nothing left to chance. A puff SHALL keep the height, the life and the foot it was born with, so a column that changes changes from the ground up and no part of it jumps. A lit fire's column SHALL be tall (56 px) on exactly the cells, in exactly the phases of the day, where the patrol's smoke rule (`guardacostas-stealth`) would alert a boat in sight, and a short wisp (18 px) everywhere else, on every peer, by the island that peer stands on. A fire that burns low, or that a squall is putting out, SHALL keep its tall column while the rule still sees it. The raft's stove, which is no lit fire for the patrol, SHALL raise no column. The tone tells what burns: pale from wood, dark from scrub on fire, from a fire somebody else lit and from an engine, red from a flare, white from water on the fire. Solo, offline, it is the same.

#### Scenario: Every cell of two islands
- **GIVEN** the sandbar and the coast cay as built
- **WHEN** each phase of the day is asked of every third cell of land
- **THEN** the column is tall on every cell where the patrol's rule qualifies the fire and on no other

#### Scenario: Solo, by day and by night
- **GIVEN** one offline player with a fire 3 tiles from the sea
- **WHEN** it is day, and then night
- **THEN** its smoke stands tall by day and is a wisp at night

#### Scenario: The rain
- **GIVEN** a fire a boat would see and one it would not, in a squall that has not put them out yet
- **WHEN** they are drawn
- **THEN** the first still smokes tall and the second has no smoke

### Requirement: Scrub on fire looks it
A patch of smouldering scrub SHALL be drawn as embers under a thin pale smoke, lower than a fire's that is seen from the sea. Flared, a flame SHALL grow out of the embers under a thick dark column, tall where the patrol's rule sees it and lower where it does not. Stamped, rained out or burnt out, its last smoke SHALL climb out where it was; an island left behind leaves none. When it starts, flares and ends is the host's, as before. A lone offline player sees the same.

#### Scenario: Solo, left alone
- **GIVEN** one offline player and a patch near the sea by day that they do not stamp out
- **WHEN** its window ends
- **THEN** a flame grows from it and its smoke turns thick, dark and tall

### Requirement: Lights come up and die down
The pool of a light and the clear place it opens in the night SHALL come up over about a third of a second and die down over half a second, in hard steps, and the pool of a flame SHALL waver by a table of its kind, each light on its own beat, its reach by the rule never passed. Only the drawing eases: on the frame a light is lit or goes out, who it shows to a patrol, what it holds back and where it is dark SHALL be what the rules say then. A lamp or a torch set down or picked up SHALL burn on without a dip or a jump. With "Reducir destellos" on every pool is steady at its table's mean. The same with exactly 1 player, offline.

#### Scenario: Solo, a torch put away
- **GIVEN** one offline player with a lit torch at night
- **WHEN** they put it away
- **THEN** no light is counted for any rule from that frame on, and its pool dims for half a second

#### Scenario: Never wider than the light
- **GIVEN** a fire lit at night
- **WHEN** the clear place round it opens
- **THEN** no step of it is wider than the fire's reach

### Requirement: A light in the hand
A lit torch or chismosa SHALL be drawn in the hand of the body that carries it, as that peer draws the body: to the side faced, before it when it comes towards us and behind it when it goes away, up with the step and down in a crouch, and not at all while the body lies, swims or is hidden. Its flame SHALL stand upright at rest and be blown back by a walk and by a strong wind. One lamp changed for another in one press SHALL be the other at once, for the eye and for every rule. Set down, the flame SHALL burn on the lamp from the hand to where it lies, and a beached raft's lamp SHALL stand on its planks on whichever shore. Every peer draws it from the light it already knows. The same with exactly 1 player, offline.

#### Scenario: Solo, four ways
- **GIVEN** one offline player with a lit torch
- **WHEN** they walk right, left, down and up, and stop
- **THEN** the torch is on the side they face, mirrored to the left and behind them going up, its flame trails while they walk and stands when they stop

#### Scenario: On a client
- **GIVEN** a host carrying a torch and a client
- **WHEN** the client draws the host's body
- **THEN** the torch is in its hand, and gone when the host puts it away

### Requirement: A flare is seen thrown
A flare thrown SHALL be seen to leave the hand of the one who threw it, whoever stands nearer to where it falls, fly in an arc of about a third of a second to where the host says it burns, bounce once and open its pool as it lands; it burns with sparks and red smoke that leans with the wind, and its burnt stick smokes for a few seconds. For the patrol it SHALL be a decoy from the moment the host throws it, as before. A peer that joins while it burns SHALL find it lying there. The same with exactly 1 player, offline.

#### Scenario: A teammate in the way
- **GIVEN** a player who throws a flare past a teammate
- **WHEN** either of them sees it thrown
- **THEN** it leaves the thrower's hand on both screens

#### Scenario: Solo, a throw
- **GIVEN** one offline player with a flare at night
- **WHEN** they throw it
- **THEN** it crosses the dark in a small light of its own, lands and lights the beach red, and leaves a smoking stick when it is out

### Requirement: What cooks shows its heat
A pot on a lit fire or a lit stove SHALL have the flames round it, two small licks at its sides while the fire burns low or the rain is putting it out, and with something in it bubbles and steam; off the boil, none. What roasts SHALL send up a thin wisp while it is raw over a lit fire, and when it is done three quick white puffs and a hop of the pieces, once, on every peer that saw it raw. A still that drips SHALL be seen to drip: the drop swells, falls and leaves a ring. What hangs on a drying rack SHALL swing by a pixel. Stirring, feeding a fire and putting one out SHALL throw chips as other work does. Nothing here changes what is cooked or when. The same with exactly 1 player, offline.

#### Scenario: Solo, a stew
- **GIVEN** one offline player with a pot of fish on a lit fire
- **WHEN** the fire goes out
- **THEN** the pot bubbled and steamed until then, and is still after

#### Scenario: Solo, a roast across the camp
- **GIVEN** one offline player who left a fish over the fire
- **WHEN** it is done
- **THEN** three white puffs go up and the fish hops once

### Requirement: Water drawn and water caught are seen
A well's bucket SHALL go down and come up in steps: from the curb over the water, its rim under, and out of sight, and the same way back when its wait ends or its rope is mended. A rain catcher SHALL show how many cups it holds, each number its own pool, and while it rains drops SHALL fall in its tarp, bouncing off the dry cloth and ringing in the water; none with "Reducir destellos" on. Drawing only: the cup, the wait and the fill are what they were, and it is the same with exactly 1 player, offline.

#### Scenario: Solo, a cup from the lighthouse's well
- **GIVEN** one offline player at a well whose bucket is on the curb
- **WHEN** they draw a cup
- **THEN** the cup is theirs at once, and the bucket swings over the water, dips and is gone, and comes back the same way 20 seconds later

### Requirement: The power cut is seen
When a generator starts or is fixed every peer SHALL see it cough three times with puffs and a bulb that stutters, and its far light SHALL come up with the same beats; while it runs its engine shakes by a pixel, behind whoever stands before it, and its exhaust leans with the wind. When an apagón cuts it, its light SHALL brown out, stutter for less than a second and close in, and black smoke SHALL rise from it. Whether it gives light for any rule SHALL change on the frame the host says. A peer that joins SHALL see it as it is. With "Reducir destellos" on nothing stutters. The same with exactly 1 player, offline.

#### Scenario: Solo, the cut
- **GIVEN** one offline player in the light of a running plant
- **WHEN** the apagón cuts it
- **THEN** no rule counts its light from that frame, and on the screen it browns out, stutters and closes in

#### Scenario: Reduced flashes
- **GIVEN** "Reducir destellos" on
- **WHEN** the plant is fixed
- **THEN** its bulb and its light come up with no stutter

## MODIFIED Requirements

### Requirement: Firelight at night
A lit fire SHALL cast a warm pool of hard concentric rings, drawn 1:1 with the screen, whose outer edge lies exactly at the fire's company radius from the survival tuning. Its strength follows the sky's darkness: none by day, full at night. It flickers with the flame's frames, never by chance, comes up and dies down in a few hard steps, is weaker while the fire burns low, catches or is beaten down by rain, and holds steady while "Reducir destellos" is on. A fire that is out, and every other structure, casts none. The light only draws. A solo player by their fire sees the same pool.

#### Scenario: A solo player by the fire at night
- **GIVEN** one offline player on the sandbar beside a lit fire, at night in calm weather
- **WHEN** the fire is drawn
- **THEN** its look has a light that is on, whose texture is drawn 1:1, whose outer ring's radius is the company radius in pixels (80 px with today's tuning) and whose energy is above 0 and below 1

#### Scenario: No light by day, none once out
- **GIVEN** one offline player beside a lit fire
- **WHEN** it is day, and later the fire has burnt out at night
- **THEN** by day its light is off, and once it is out its light is off within half a second, while a lit rain catcher or workbench never has one

#### Scenario: The light follows the company radius
- **GIVEN** a survival tuning whose company radius is 6 tiles
- **WHEN** a lit fire is drawn at night
- **THEN** its light's outer ring is 96 px from its centre

#### Scenario: Steady with reduced flashes
- **GIVEN** a lit fire at night and "Reducir destellos" on
- **WHEN** its flame plays every frame of its animation
- **THEN** its light's energy is the same on every frame, while with the setting off it follows the flame's frame

### Requirement: Somebody's home
A house where people live SHALL show lit windows while the sky is dark: the lighthouse keeper's, the storm key's family's and the fishing village's. Only the glass of the windows is lit, as the house's picture shows it at that moment, with a small warm pool on the wall and the ground before it, as strong as the sky is dark, and the night this peer sees opens round it. The houses SHALL light one after another as the dark comes, each at a dark of its own that its place decides; a lamp catches in two steps, breathes in its strength and never in its reach, and now and then somebody passes behind the glass. With "Reducir destellos" on the lamps do not breathe. A building nobody lives in (the dark lighthouse's house, the resort's shell) SHALL show none. It is drawing only: a lit window is no light for any rule, so it neither shows a player to a patrol, nor holds a creature back, nor counts as company. Solo, offline, it is the same.

#### Scenario: Night at Caridad's
- **GIVEN** one offline player on the lighthouse key
- **WHEN** night falls, and then day comes
- **THEN** the windows of her house are lit, then dark, and the number of lights the rules know is the same throughout

#### Scenario: The raft in the living room
- **GIVEN** the village house whose picture has a raft before one of its windows
- **WHEN** it is night
- **THEN** the glass that shows is lit and the raft before it is not

#### Scenario: Solo, dusk in the village
- **GIVEN** one offline player before three houses at dusk
- **WHEN** night comes
- **THEN** their windows light at different moments, and once in a while a dark shape crosses the lit glass and nothing else

### Requirement: What a bolt leaves at sea
A bolt of a crossing's squall that falls on a mast with its sail up SHALL be seen to burn it: flames along the yard for `LightningTuning.sea_fire_s` seconds, with dark smoke over them, then pale smoke for `sea_smoke_s`, both as every smoke is drawn, and from the end of the flames black rags on a charred yard in place of the torn sail. A sail torn by the squall's blow alone SHALL stay torn rags. A bolt on a mast whose sail is down SHALL leave smoke only. A bolt in the water SHALL throw up a column that falls back into a ring and is gone within a second, drifting as the sea does. Every peer draws it from the bolt it is told of, and nothing is sent for it. Drawing only. With exactly 1 player, offline, it is the same.

#### Scenario: Solo, a sail left up
- **GIVEN** one offline player on a raft whose sail is set when the squall's first bolt falls
- **WHEN** the crossing goes on for 14 seconds
- **THEN** the yard burns for 7, smokes for 6 with black rags hanging, and then only the rags are left

#### Scenario: Solo, a sail lowered in time
- **GIVEN** one offline player who furls the sail between a bolt's mark on the mast and its fall
- **WHEN** it falls
- **THEN** the mast smokes, nothing burns and the furled sail is drawn whole

#### Scenario: Solo, a bolt in the sea
- **GIVEN** one offline player on a raft with no sail in a squall
- **WHEN** a bolt falls in the water
- **THEN** a column of water stands where it fell and is gone within a second
