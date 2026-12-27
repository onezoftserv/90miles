## ADDED Requirements

### Requirement: A passenger aboard
The first crossing that leaves an island on a raft or a boat by the heading of the passenger who waits there ("Somebody wants a lift" of `journey`) and has a seat left for him after the players who go and their companions, with fewer than four companions aboard, SHALL carry him; one bound his way with no seat leaves him for the next. He takes the first of the companions' seats that is free, drawn where `docs/v2/art/hay-puesto.md` has it, and the pig lies in the middle of the deck, out of reach from either paddle: drawn over the planks and under the riders, he stops nobody and is no obstacle, and with him aboard the riders start on both sides of him, each nearer to a paddle than to any other point. When a raft or a boat bound his way has no seat for him, its launch prompt SHALL name him among those who stay ("El novio se queda"), as it does a companion. No car, turtle, pod, board or swimmer carries him, and a crossing that leaves after the needle neither. A crossing with a passenger SHALL have no room for a neighbour ("Neighbours at sea").

He SHALL be there from the opening of the crossing to its end, and nothing at sea may hurt him: he is no rider and no companion, weighs nothing, takes no thing and no tube, needs no lashing, is not swept off, bitten, robbed or drowned, and the cutter's light never finds the vessel because of him. If the vessel breaks he swims beside the riders, sits down again if it floats once more, and gets ashore as they do. If the crossing ends in a capture he is taken too.

Of his words (`lines.md`), setting off, the calm (two at most) and land SHALL come by the rules of "The companions talk at sea" (`npcs-dialogue`): the same quiet moments, the same 11 s between two lines and the same five a crossing, theirs and his together, four of his at most, and his may be said again on another crossing of the same run; with a companion riding, the setting off and one calm are his, and the other calm and land are theirs. What he says of a broken vessel comes a second after it breaks. The words of his job have their own moments. Once a rider or a companion has died on that crossing, or on the way out of an island where the party lost somebody, he SHALL say nothing but his true calls, of rocks and of debris, and SHALL make no more guesses. With exactly 1 player, offline, the same.

#### Scenario: Solo, he comes along
- **GIVEN** one offline player on island 2 with the arrow on the mangrove, where the man with the pig is going
- **WHEN** they launch the raft
- **THEN** the man is seated on the deck and the pig lies in its middle, and once three quiet seconds have gone by he says "Él va en el medio. Le gusta ver a la gente trabajar."

#### Scenario: Solo, the other way
- **GIVEN** the same player with the arrow on the reef
- **WHEN** they launch the raft
- **THEN** nobody rides with them

#### Scenario: Solo, no seat
- **GIVEN** one offline player with two companions, leaving on Ramón's boat of three seats by the passenger's heading
- **WHEN** they launch it
- **THEN** the prompt said "El del puerco se queda" before they did, the companions ride and he stays

#### Scenario: Solo, the raft breaks
- **GIVEN** a 1-player raft crossing with the groom aboard, whose raft breaks
- **WHEN** the player reaches the shore swimming
- **THEN** he swam beside them, said "¡Adiós al depósito del traje!" once, took no tube, and is on the beach

#### Scenario: Solo, one stranger and not two
- **GIVEN** one offline player whose neighbour did not fit in the first crossing and is due on the one that leaves island 2
- **WHEN** they leave island 2 with a passenger
- **THEN** no neighbour comes on that crossing, nor on any other of the run

#### Scenario: Solo, the sea is the same
- **GIVEN** 500 run numbers that deal a passenger to island 3
- **WHEN** the crossing that leaves it is planned with him and without him, for 1 and for 4 riders
- **THEN** every beat is the same, in kind, time, side and lane

### Requirement: The pig gets nervous
With the pig aboard, the host SHALL pick the moments he gets nervous as the crossing opens, after everything else of its plan: the first stretch of six seconds, starting after second 10 of the crossing, in which the plan calls nothing for a vessel on its line, then the first such stretch at least 30 s after the last, three at most. With three riders or more at the launch, a rock or debris counts as nothing called, for his moments and for all that follows, and they come 15 s apart, four at most: one paddles and another scratches (all data). A plan with none has none. A moment that comes while a danger is called, a leak is open or a rider is in the water SHALL wait until that is over; the next is then put off to at least 30 s (15 s) after he calms down, and dropped when the crossing has less than 14 s left. *A danger is called*, for him, for as long as the plan has it, for a vessel on its line and whatever the row still shows: a rock, debris or a fin from 5 s before until it has gone by, a swell from 6 s before, a waterspout from 20 s before, a squall from 10 s before until it has blown out, and the cutter from 8 s before until its light has gone.

While he is nervous he SHALL show it, be heard, and offer a point: a rider aboard, not tied down, within 14 px of him, who holds interact for 1.5 s calms him, one rider at a time, and gains 2 Ánimo. If 8 s go by first he squeals: every living rider aboard loses 2 Ánimo, and he is calm again until his next moment. While a danger is called the 8 s stop, he makes no sound and his point is closed, so that the middle of the deck is the lashing's; a hold already begun goes on. While a leak is open or a rider is in the water the 8 s stop too. A squeal SHALL cost nothing else: no shark hears it, no cutter, no island. The first time in a run, the row SHALL say what to do, in the last place, after any other line; every time, his owner says it. The point's prompt is "Rascar al puerco". Once the vessel has broken or a rider has died he is nervous no more. All the numbers are data. With exactly 1 player, offline, the same: from either paddle the rider has to let go and take two steps.

#### Scenario: Solo, behind the ear
- **GIVEN** a 1-player raft crossing with the pig nervous and the player at the west paddle
- **WHEN** they let go, walk to him and hold interact for 1.5 s
- **THEN** he closes one eye, his owner says "Mira eso: cerró un ojo. Con el otro te vigila.", the player's Ánimo rises by 2 and the raft has not lost any strength

#### Scenario: Solo, nobody came
- **GIVEN** a 1-player raft crossing with the pig nervous
- **WHEN** 8 s go by with nothing called and nobody at him
- **THEN** he squeals, the player's Ánimo falls by 2, his owner says "¡Ya, coño! ¡Que eso se oyó en La Habana!", and he is calm

#### Scenario: Solo, never on top of a danger
- **GIVEN** 1,000 plans for each of islands 2, 3 and 4 and each print dealt there, with 1 and with 4 riders, with a pig aboard
- **WHEN** his moments are read
- **THEN** with 1 rider none begins within what the plan calls, any two are at least 30 s apart and none has more than three; with 4 none begins within what it calls but rocks and debris, any two are at least 15 s apart and none has more than four; and at least 80 of 100 of each have one or more

#### Scenario: Solo, a rock comes up meanwhile
- **GIVEN** a 1-player raft crossing with the pig nervous for 5 s
- **WHEN** the row calls a rock and the player paddles round it until it has gone by
- **THEN** he has not squealed, and there are 3 s left

#### Scenario: Solo, a leak meanwhile
- **GIVEN** a 1-player raft crossing with the pig nervous for 3 s and a leak that opens
- **WHEN** the player plugs it 6 s later
- **THEN** he has not squealed, and there are 5 s left

#### Scenario: Solo, a squall meanwhile
- **GIVEN** a 1-player raft crossing with the pig nervous and the player in the middle of the deck
- **WHEN** a squall is called and they press interact and hold it
- **THEN** they are tied down, he makes no sound while it blows, and once it has blown out he has the seconds he had left

#### Scenario: Solo, one line on the row
- **GIVEN** one offline player who carries the pig for the first time in the run
- **WHEN** he gets nervous twice
- **THEN** the row says "El puerco 'tá nervioso. ¡Ráscalo, que va a chillar!" the first time only

### Requirement: The man who knows calls the rocks
With the man who knows aboard, 8 s of the crossing (data) before a rock or debris reaches the vessel, the host SHALL look at whether it would hit if nobody paddled from then on, as the row does ("What lies on the course is called"). If it would, he SHALL call it, in a bubble at his seat that every rider reads: what it is and where it comes, ahead when its middle is within a tile of the vessel's, or else to port (left) or to starboard (right). He is never wrong about one of those. If it would pass on the left, he SHALL guess: that there is one to port, for sure. One that would pass on the right he SHALL let go by in silence, or whoever believed him would paddle into it. Of any that come within 1.5 s of each other, as the two rocks of the reef line and a pair behind the cruise ship do, he calls the one that would hit, the nearer to the vessel's middle when more than one would, and guesses about none of them. He makes no guess while the row calls a rock or debris, or would before 3 s are over. A waterspout and a sargassum mat he leaves to the row, and anything that is due before the crossing is 8 s old. A new call takes the place of the last.

His calls SHALL change nothing at sea, and the row's calls SHALL come at their time and with their words whatever he says. After a guess has gone by, after the first rock he was right about that was dodged, and after the vessel hits something, he has a word to say (`lines.md`), and one the first time that somebody stands watch with him, with at least 11 s between any two of these. Nothing in his talk, the row or the prompts SHALL say that "for sure" means a guess. With exactly 1 player, offline, the same.

#### Scenario: Solo, three seconds to spare
- **GIVEN** a 1-player raft crossing with him aboard and a rock due on the raft's line at second 30
- **WHEN** second 22 comes
- **THEN** he shouts "¡Piedra al frente!", and at second 25 the row calls it with the way round

#### Scenario: Solo, for sure
- **GIVEN** the same crossing and a rock that would pass 4 tiles to the left, with nothing else within 8 s of it
- **WHEN** it is 8 s away
- **THEN** he shouts "¡Piedra por babor, seguro!", the row calls nothing, and after it has gone by he says one of his three lines about it

#### Scenario: Solo, two at once behind the cruise ship
- **GIVEN** a 1-player raft crossing with the print `crucero`, a debris on the raft's line at second 30 and its twin 3 tiles to the left
- **WHEN** second 22 comes
- **THEN** he shouts "¡Palo al frente!", and nothing with "seguro"

#### Scenario: Solo, how often he is wrong
- **GIVEN** 1,000 crossings with no print leaving islands 2, 3 and 4, with 1 and with 4 riders, whose vessel stays on its line
- **WHEN** his calls are counted
- **THEN** none without "seguro" is of a thing that passes, every one with "seguro" is, and between 14 and 28 of 100 are guesses

#### Scenario: Solo, a rock he sent you to
- **GIVEN** a player who paddles away from a guess, into the lane of another rock
- **WHEN** that one would hit
- **THEN** he and the row call it as any other

### Requirement: The groom at the paddle
With the groom aboard an intact vessel, while more riders paddle on one side than on the other he SHALL paddle on that side too, beginning and stopping with them. With one rider there the vessel moves at 2.25 tiles/s, as with two; with two or more, at 2.75 (data), which nobody reaches without him. Everything that slows paddling slows it the same. With nobody at a paddle, or as many on one side as on the other, he does not paddle. He uses no paddle of the riders', takes nobody's point and is no rider to be counted. With exactly 1 player, offline, the same.

#### Scenario: Solo, like two
- **GIVEN** a 1-player raft crossing with the groom aboard
- **WHEN** the player paddles to the east for 2 s and lets go
- **THEN** the raft has moved 4.5 tiles, he paddled with them, and he stopped when they did

#### Scenario: Solo, without him
- **GIVEN** a 1-player raft crossing with no passenger, or with one of the other two
- **WHEN** the player paddles for 2 s
- **THEN** the raft has moved 3 tiles

#### Scenario: Four aboard
- **GIVEN** three riders at the west paddle and the groom aboard
- **WHEN** they paddle for 2 s
- **THEN** the raft has moved 5.5 tiles

#### Scenario: One on each side
- **GIVEN** a rider at each paddle and the groom aboard
- **WHEN** both paddle
- **THEN** he waits, and the raft stays where it was

### Requirement: How the trip went
A crossing that lands with a passenger SHALL say in its result who he was and how his trip went, in three grades: good (`bien`), fair (`regular`) or poor (`mal`). For the man with the pig: good if he never squealed, fair if he did once, poor if more, and nothing else counts: he swims better than anybody. For the other two: good if no rock and no debris struck the vessel, fair if one did, poor if more did or if the vessel broke; a shark, a whale or a waterspout is not theirs to answer for. The crossing counts it for itself. For the man who knows it says also whether he guessed. The result travels to the riders and is kept with a run that is put down; it may be missing from an older one, which then says nothing of him. As it lands, and before the run is saved, the run SHALL be marked with that he was landed. A crossing that ends in a capture, or that carried nobody, says nothing in its result; when he was caught with the party the run SHALL be marked with that before the island begins again, and the mark goes as he is landed. With exactly 1 player, offline, the same.

#### Scenario: Solo, one rock
- **GIVEN** one offline player with the groom aboard whose raft hits one rock
- **WHEN** they land
- **THEN** the result names him and says fair, and the run is marked

#### Scenario: Solo, the pig and the rocks
- **GIVEN** one offline player with the pig aboard, scratched every time, whose raft hits three rocks and breaks
- **WHEN** they land
- **THEN** the trip went well: the pig counts his squeals and not your rocks

#### Scenario: Solo, he had no moment
- **GIVEN** a crossing whose plan has no six quiet seconds, with the pig aboard
- **WHEN** it lands
- **THEN** he never squealed, and his trip went well

## MODIFIED Requirements

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swell to hold on for or what has just fallen from a rider's hand (these three stand level: the nearest of them), a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo) or the pig while his point is open ("The pig gets nervous"), the nearer of the two, then a paddle, the lashing, a climb point, a neighbour's answer ("Answering a neighbour") or the big thing aboard ("The big thing on the deck"), and on a tie to the nearest. While a swell is called, holding on to the loose thing ("Tied, held or gone") has the lashings' own place, and between the two the nearest is taken. The stove and the pig SHALL yield to an open leak within reach. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

#### Scenario: Solo at the edge with the fin coming
- **GIVEN** a 1-player raft crossing whose player stands at the west edge, within reach of the west paddle and of a fin circling the west side
- **WHEN** the player holds interact for 1 s
- **THEN** the shark is shooed and the raft has not moved

#### Scenario: Solo plugs before paddling
- **GIVEN** a 1-player raft crossing whose player stands at the east edge, within reach of the east paddle and of an open leak
- **WHEN** the player holds interact for 2 s
- **THEN** the leak is plugged and the raft has not moved

#### Scenario: Solo plugs before eating
- **GIVEN** a 1-player raft crossing fitted with the fogón whose player stands at the lit stove with a stew, an open leak within reach
- **WHEN** the player presses interact
- **THEN** the press goes to the leak, and once it is plugged the press goes to the stove

#### Scenario: Solo rows with a neighbour alongside
- **GIVEN** a 1-player raft crossing with the ice seller alongside on the east, and the player at the east paddle with a coconut in the bag
- **WHEN** the player holds interact for 2 s
- **THEN** the raft has moved and the coconut is still in the bag

#### Scenario: Solo, the lashings or the thing
- **GIVEN** a 1-player raft crossing with the chair loose, a swell called, no rope in the bag, and the player beside the chair
- **WHEN** the player holds interact
- **THEN** they hold the chair, and from the deck's centre the press is the lashings'

#### Scenario: Solo, the leak and then the pig
- **GIVEN** a 1-player raft crossing with the pig nervous and an open leak, and the player within reach of both
- **WHEN** the player holds interact
- **THEN** the press goes to the leak, and once it is plugged the press goes to the pig

#### Scenario: Solo, the stew and the pig
- **GIVEN** a 1-player raft crossing with a stew on the lit stove, the pig nervous and the player beside the pig
- **WHEN** the player holds interact
- **THEN** the pig is scratched and the stew is still in the pot

#### Scenario: Solo, the pig is calm
- **GIVEN** the same crossing with the pig calm and the player standing beside him in the middle of the deck
- **WHEN** a squall is called and the player presses interact
- **THEN** they tie down, as if he were not there
