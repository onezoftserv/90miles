## ADDED Requirements

### Requirement: A swing, then its blow
A player's swing SHALL be drawn on every peer in three steps, in time with the body's own swing gesture: what they hold goes back, the stroke crosses at once with the tool at its far end, and a thin trail hangs while the arm comes down. A blade cuts, a spear thrusts and a bare hand jabs, the way the swinger faces or towards what is struck; the tool SHALL be its own icon drawn in quarter turns, with no blurred pixel. The hit itself SHALL be dealt on the host at the moment it always was. What is seen of it on the creature (its flash, its spark, its squash, the loot flying out, the puff of its death) SHALL wait until the stroke is seen to land, about a tenth of a second; a creature killed by a swing keeps its last frame there until then. A harm that comes from no swing SHALL show at once. A weapon thrown to land SHALL leave the hand once and be drawn flying to where it lies. The same with exactly 1 player, offline.

#### Scenario: Solo, a knife on a shark
- **GIVEN** a 1-player run, offline, with a reef shark in reach
- **WHEN** the player swings and hits
- **THEN** the shark loses its health on that tick, the arm is seen going back, then the stroke, and only then does the spark show over the shark

#### Scenario: No swing under way
- **GIVEN** a solo player who is not swinging
- **WHEN** a trap harms a creature
- **THEN** its flash and spark show at once

#### Scenario: A miss
- **GIVEN** a solo player facing up with nothing in reach
- **WHEN** they swing a machete
- **THEN** the sweep is drawn over their head, going up, and nothing waits for it

### Requirement: Work leaves its chips
The chips of a tick of work SHALL fly up and out from the thing worked, fall, land on the ground round it and lie there while the work goes on, so the work's litter grows; they SHALL be gone within half a second after it stops. No more than the tuning's cap SHALL be drawn on a peer. A thing worked that draws itself with no sprite (a buried cache, a chest, a palm) SHALL give by the same pixel as one with sprites, and its node SHALL NOT move. With "Reducir destellos" on nothing gives and no chip flies. The same with exactly 1 player, offline.

#### Scenario: Solo, a dig
- **GIVEN** a 1-player run, offline, with a buried cache in reach
- **WHEN** the player holds interact on it for a second and a half
- **THEN** sand from the strokes before lies round the mound, the mound gives a pixel at each stroke, and its node has not moved

#### Scenario: Letting go
- **GIVEN** the same dig half done
- **WHEN** the player lets go
- **THEN** the sand is gone a moment later

### Requirement: The tool in the hand works
While a body works, what it works with SHALL be drawn in its hands, up before each stroke and down with it: the item in hand when it does the work's verb, else the first item carried that does. Work done with bare hands SHALL show none. A trap being set SHALL go down to the ground with the hands. On every peer, for every player; the same with exactly 1 player, offline.

#### Scenario: Solo, the shovel
- **GIVEN** a solo player carrying a shovel, beside a buried cache
- **WHEN** they hold interact on it
- **THEN** the shovel is in their hands, going up and down, and is put away when they stop

#### Scenario: By hand
- **GIVEN** a solo player with no tool, beside the same cache
- **WHEN** they hold interact on it
- **THEN** their hands work and hold nothing

### Requirement: What is made shows on the bench
While a player crafts at a bench, every peer SHALL draw over the bench what is being made: its shape on a sheet, which fills with the thing's own picture from the bottom as the work goes, and the bench SHALL tick with chips and a wobble as other work does, with no sound yet: neither its own nor the work radio. When it is done the thing SHALL fly from there to the maker's hands, unless there was no room for it and it lies at their feet. Players at one bench SHALL each have their own sheet, side by side. A recipe a peer does not know SHALL show nothing. The craft itself, its time and its cost do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, a snare
- **GIVEN** a 1-player run, offline, with driftwood and a rope at a bench
- **WHEN** the player makes a snare
- **THEN** the snare's shape stands on the bench and fills as the work goes, and when it is done it flies to their hands and the bench is clear

#### Scenario: A client watches the host
- **GIVEN** a host and a client by the same bench
- **WHEN** the host's player makes a snare
- **THEN** the client sees the snare filling on its own copy of the bench, with no ring over the host's player, and sees it go when the host's player stops

#### Scenario: A client's own craft
- **GIVEN** a client whose player crafts at the bench, which the host runs
- **WHEN** the client's screen is drawn
- **THEN** the thing being made shows there too

### Requirement: Fishing is seen
A player who fishes SHALL be drawn fishing on every peer, from the timed hold that peer already has. With the line: the arm goes back, the float flies out over the nearest deep water and lands with a splash, it rides the water with rings round it on a line that hangs from the hand, dips once or twice while a wait of three seconds or more lasts, and goes under at the end. With the net: it opens in the air, falls on the shallows, sinks under its floats and is drawn in. With the spear: it is held over the water and strikes at the end. With a container: it is dipped and lifted. A catch, and nothing else that reaches them, SHALL come out of the water where the line was and go to the player's hands; when there is none, or the player lets go, the line SHALL come back with nothing on it. Nothing drawn before the end SHALL tell whether anything bites. The hold, its time, its cost and its odds do not change. A body in the water shows only its head, turned to the water it fishes, and what it holds SHALL NOT cover its face. The same with exactly 1 player, offline.

#### Scenario: Solo, a fish on the line
- **GIVEN** a 1-player run, offline, on the shore by deep water with a fishing line in hand
- **WHEN** the player holds interact until the end and the roll gives a fish
- **THEN** the arm goes back, the float lands on deep water, dips, goes under, and a fish comes out of the water there and into their hands, on the tick the bag has it

#### Scenario: Solo, nothing bites
- **GIVEN** the same shore
- **WHEN** the roll gives nothing
- **THEN** all looked the same until the end, and the line comes back empty

#### Scenario: Letting go
- **GIVEN** a solo player two seconds into a cast
- **WHEN** they let go
- **THEN** the line comes in within half a second and their arms come down

#### Scenario: A coconut handed to one who fishes
- **GIVEN** a player whose line is in the water
- **WHEN** a teammate gives them a coconut
- **THEN** it flies from the teammate's hands, and nothing comes out of the water

#### Scenario: A client watches the host fish
- **GIVEN** a host and a client on the same shore
- **WHEN** the host's player casts
- **THEN** the client draws the float on the same water

### Requirement: Food and drink are seen in the hand
While a player holds the use of something they eat or drink, their own peer SHALL draw it in their body's hand, lifted to the mouth and down again; food SHALL lose a bite twice on the way and drop crumbs, and a drink SHALL tip and drip. Letting go SHALL put it away. When it is finished its last bite SHALL be seen for half a second. A teammate's peer, which is told of the use only when it is done, SHALL draw that last bite. The use, its time and what it gives do not change. The same with exactly 1 player, offline.

#### Scenario: Solo, a mango
- **GIVEN** a 1-player run, offline, with a mango
- **WHEN** the player holds the use until it is eaten
- **THEN** the mango goes to their mouth and back, smaller after each bite, and is gone at the end

#### Scenario: Let go half way
- **GIVEN** the same player half way through
- **WHEN** they let go
- **THEN** the mango is no longer drawn and is still whole in the bag

### Requirement: What is won flies to the hands
What a player wins SHALL be drawn flying to their hands on every peer from where it came: a coconut from the crown of its palm, a catch out of the water, what a thing gives when it is used from that thing, what is made from the bench, and an item handed over from the giver's hands to the taker's, who both reach for it. Each kind of thing SHALL be drawn once however many come, and the bag SHALL have it at once as before. A use that gives nothing SHALL show no flight. Solo alternative: nobody hands anything over; the rest is the same with exactly 1 player, offline.

#### Scenario: Solo, a coconut
- **GIVEN** a 1-player run, offline, under a palm with coconuts
- **WHEN** the player climbs it
- **THEN** the coconut is in the bag at once and is drawn coming down from the crown into their hands

#### Scenario: A gift
- **GIVEN** a host and a client standing together
- **WHEN** the host's player hands the client's a coconut
- **THEN** on both peers it flies from hand to hand and the taker reaches for it

#### Scenario: Taken once
- **GIVEN** a solo player beside a coconut on the ground
- **WHEN** they take it
- **THEN** one flight is drawn, not two

### Requirement: Feet mark the sand
A player who walks, runs or crouches on beach or dune SHALL leave prints, left and right by turns, one a stride, which fade in steps and are gone after nine seconds, sooner beside the water. No other ground SHALL take one, and a player set down somewhere else SHALL leave none on the way. At most 48 prints a player are drawn. On every peer; the same with exactly 1 player, offline.

#### Scenario: Solo, along the beach
- **GIVEN** a 1-player run, offline
- **WHEN** the player walks four tiles along the beach and waits ten seconds
- **THEN** a line of nine or so prints lay behind them, left and right, and none is left

#### Scenario: Rock and water
- **GIVEN** the same player
- **WHEN** they walk on rock, planks or in the shallows
- **THEN** they leave no print

### Requirement: Things open and give
A chest, a buried cache or the tide chamber's cache SHALL be drawn shaking for the last third of a second of the hold that opens it; as it opens it SHALL lift two pixels and settle with a ring of dust round it, and what it held SHALL be drawn coming out of it to where it lies. A coconut shaken loose by the wind SHALL fall faster as it goes, on the tick it always landed on, with the palm shaking when it lets go and a ring of dust where it lands; a body that falls SHALL raise the same as it meets the ground, on ground that has dust. None of it moves the thing's node, and a peer that joins later SHALL see an opened thing open, with no ring round a chest or a buried cache. With "Reducir destellos" on nothing shakes before it opens. The same with exactly 1 player, offline.

#### Scenario: Solo, the chest
- **GIVEN** a 1-player run, offline, on the hidden cay beside its chest
- **WHEN** the player's hold opens it
- **THEN** it shook just before, it jumps and settles with dust round it, and the note comes out of it to the sand

#### Scenario: Solo, a fall
- **GIVEN** a solo player on the beach
- **WHEN** they go down
- **THEN** the whole fall is seen and dust opens round them as they meet the sand

## MODIFIED Requirements

### Requirement: Work lands visibly
While a thing is being worked, each peer SHALL land a tick on it soon after the work starts and then on a steady beat, from state that peer already holds: a player's timed hold where holds are run (solo and the host, for every player), the peer's own timed hold as its prompt times it, a craft at a bench, and a build or raft job whose shared progress is rising, whoever works it. A tick SHALL shift the drawing of the worked thing by at most two pixels and put it back within the tuning's wobble time, SHALL throw four to six small chips in the colours of the work's material ("Work leaves its chips"), and SHALL play the material's tick sound, where it has one, from the side the work is on, quieter with distance. A row MAY give a phrase of sounds instead, taken one a tick from the start of the work and from the top again (a build and a raft job: knocked, sawn and nailed by turns, never one sound more than four times running). The material SHALL be the tuning row that lists the work's prompt id; work no row lists SHALL show nothing. The camera SHALL NOT move. A client SHALL also land a teammate's timed hold, and any player's craft at a bench, its own included, from the state the host sends for that player (coop-networking "A teammate's work is shown"): the thing worked is the client's own interactable standing within 4 px of the sent place, and the material is the row for the sent prompt id. This SHALL work the same with exactly one player, offline.

#### Scenario: A take-down, solo
- **GIVEN** one offline player holding interact on a rain catcher's take-down point
- **WHEN** the hold has lasted the first-tick time
- **THEN** the catcher's sprites shift by a pixel and return, four to six chips in wood colours fly, and the wood tick is heard

#### Scenario: A build somebody else works
- **GIVEN** a peer on which nobody holds anything and a build site whose shared progress is rising
- **WHEN** the progress has risen for the first-tick time
- **THEN** the site ticks in wood on that peer, and stops ticking once the progress has stopped for the tuning's linger

#### Scenario: Not labour
- **GIVEN** a player holding interact on something whose prompt id no material lists (taking water, talking, a rite)
- **WHEN** the hold runs
- **THEN** nothing wobbles, no chip flies and no tick is heard

#### Scenario: The camera
- **GIVEN** any tick
- **WHEN** it lands
- **THEN** the player's camera has not moved

#### Scenario: A teammate's take-down on a client
- **GIVEN** a host and a client, and the host's player holding interact on a rain catcher's take-down point
- **WHEN** the client has the host's state and the first-tick time has passed
- **THEN** the client's copy of the catcher ticks in wood

#### Scenario: Solo, a long build
- **GIVEN** one offline player who builds for thirty ticks
- **WHEN** the ticks land
- **THEN** at least three different sounds are heard, and none more than four times in a row

### Requirement: A running body kicks up dust
A player's drawn body SHALL leave small puffs at its heels while its pose is RUN and it moves: two as it sets off, then one every 0.15 s, each rising and fading within 0.5 s where it was kicked up, and two more before its feet as it stops running. A puff SHALL have the colours of the ground it came from: sand, dry litter, needles or pebbles; ground that raises none (rock, coral, planks, water) SHALL show none. Any other pose SHALL kick up none. None of it changes the simulation.

#### Scenario: Solo sprint
- **WHEN** one player offline runs along the beach
- **THEN** puffs trail behind the heels, two more go before the feet as the body stops, and none remain 0.5 s after

#### Scenario: A careful walk
- **WHEN** the player walks or crouches
- **THEN** no dust is drawn

#### Scenario: Off the sand
- **WHEN** a solo player runs from the beach through scrub and onto rock
- **THEN** the puffs are pale on the sand and green among the scrub, and there is none on the rock

### Requirement: A blow on a creature sparks
Each new blow on a creature SHALL show a small star over its body on every peer, big then small, gone within about a seventh of a second, alternating sides for blows in a row. A swing's blow SHALL show it as the stroke is seen to land ("A swing, then its blow"), any other at once. The count of blows a peer first reads SHALL show no spark. None of it changes the simulation.

#### Scenario: Solo, knife on a crab
- **WHEN** one player offline hits a land crab
- **THEN** a small star shows over the crab as the blade reaches it and is gone at once

### Requirement: A swing shows what is swung
When a player swings, every peer SHALL draw the item that was in their hand as the swing began, in the swinging hand through all of it ("A swing, then its blow"); a bare-hand swing SHALL draw the jab alone. Drawing only. Solo alternative: none needed.

#### Scenario: Solo, a spear swing
- **GIVEN** exactly one offline player holding a spear
- **WHEN** they swing
- **THEN** the swing drawn on them carries the spear, moving through the thrust

#### Scenario: A bare hand
- **WHEN** a player with nothing in hand swings
- **THEN** only the jab is drawn
