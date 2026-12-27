## ADDED Requirements

### Requirement: The big thing on the deck
When a raft leaves with Felo's thing ("Delivering a heavy find" of `player-movement`), that crossing SHALL have it aboard: at the deck's northeast corner, drawn over the planks and under the riders, on every peer. It takes nobody's place and stops nobody. One point at it is all there is to it, and it is never the nearest point to a place where riders start. It offers one thing at a time, the first of these that holds: while a swell or a squall is called and it is loose, to tie it down for a rider with a rope in the bag, and in a swell to hold on to it for one without; for the toilet, once the cutter has spotted the raft, to throw it over; its own use, if it is used by hand and that rider's share is not spent; and to tie it down, while it is loose and the rider has a rope in the bag. A squall is called at its near call (10 s before it hits). When what the point offers a rider changes, a press in progress there SHALL end and do nothing, and it takes a new one. It comes ashore only when the crossing that carried it ends with its own raft beached, and then it lies by the raft site; in every other case (the raft breaks up, floated again or not; a capture; the current carries it past the island; nobody is left aboard) it is lost with the raft. A route that leaves the raft behind takes none, and beside a raft in tow it comes ashore as "Delivering a heavy find" says, with nobody aboard to use it. With exactly 1 player, offline, the same.

#### Scenario: Solo, on the first crossing
- **GIVEN** one offline player who launches with the chair beside the raft
- **WHEN** the crossing begins
- **THEN** the chair stands on the deck, the rider can walk from end to end, and at the paddle the press is the paddle's

#### Scenario: The first press of each of four
- **GIVEN** four riders where they start and the chair loose
- **WHEN** each holds interact without moving, in calm water and with a swell called
- **THEN** none of the four presses goes to the chair

#### Scenario: Solo, from island to island
- **GIVEN** one offline player with the chair tied down
- **WHEN** they land on island 2, launch from there with it still beside the raft, and land on island 3
- **THEN** the chair lay beside the raft site of both islands, off the raft's work point

#### Scenario: Solo, the raft breaks up
- **GIVEN** one offline player whose raft goes to 0 with the bust aboard, and who floats it again
- **WHEN** they land
- **THEN** there is no bust on the deck nor on the beach

#### Scenario: Solo, carried past the last bar
- **GIVEN** one offline player whose raft the current carries past the last island's shore with the bust aboard
- **WHEN** the ending plays
- **THEN** no page speaks of the bust

#### Scenario: Solo, a press that changes meaning
- **GIVEN** one offline rider sitting in the loose chair, with a rope in the bag
- **WHEN** a swell is called and they keep the button down
- **THEN** they are on their feet, nothing was tied, and a new press ties it

### Requirement: Tied, held or gone
Tying it down SHALL take 1.5 s of a rider's hold (data) and one rope, which goes with it from then on; it is asked for once, and it stays tied for the rest of the run. Loose, it SHALL be lost in the moment a swell lands, unless a rider had been holding it for the swell's own minimum, and in the moment a squall hits, in any case. Holding it saves whoever holds it as the lashings do, and SHALL NOT count as holding on for the raft: with nobody at the lashings nor tied down, the raft takes the swell's hit, and whoever held the thing reads so in the place of the swell's own word. Its hold has the lashings' own priority, and between the two the nearest is taken. In both of these it is the exception to "Golpe de mar". From the call of a swell, or a squall's near call, until it passes, while the thing is loose, a bubble over it says so. When it goes, the row says so in its own words, before any other line but a danger's. With exactly 1 player, offline: the one rider ties it in a quiet moment or in the seconds of the call, or chooses in the swell between the thing and the raft.

#### Scenario: Solo, tied in time
- **GIVEN** one offline rider with one rope and the backdrop loose on the deck
- **WHEN** a swell is called, they hold at it for 1.5 s, and then hold on at the lashings until it has landed
- **THEN** they have no rope, the backdrop is aboard, the raft took no hit, and on the next crossing it is tied

#### Scenario: Solo, no rope
- **GIVEN** one offline rider with no rope, the chair loose and a swell called, the raft at 100
- **WHEN** they hold the chair until the swell has landed
- **THEN** they are aboard, the chair is aboard, the raft is at 88, and they read "Aguantaste el sillón de barbero. El golpe lo cogió la balsa."

#### Scenario: Solo, the raft first
- **GIVEN** the same rider
- **WHEN** they hold on at the lashings instead
- **THEN** the raft is at 100, the chair is gone, and the row says "Se fue el sillón. Pa'l lavado de cabeza."

#### Scenario: Two pairs of hands
- **GIVEN** two riders and the bike loose
- **WHEN** one holds the lashings and the other the bike as a swell lands
- **THEN** both are aboard, the bike is aboard and the raft took no hit

#### Scenario: Solo, a squall
- **GIVEN** one offline rider tied down, and the bust loose
- **WHEN** the squall hits
- **THEN** the bust is gone

### Requirement: A big thing used by hand
The barber's chair, the bike and the mattress SHALL be used by a rider aboard and not tied down who holds at them, one rider at a time, for as long as they hold: the chair gives that rider 0.25 Ánimo a second, up to 10 for each rider and crossing; the bike gives the raft 1 integrity a second, up to 20 a crossing and never above what it set out with; the mattress gives that rider 1 energy a second, up to 30 for each rider and crossing. All of it is data. As a use begins the host SHALL put the rider on the thing, as tying down does, and moving gets them up. The use ends when the rider lets go or moves, falls in or goes down, when a swell is called or a squall makes its near call, and when their share is spent, which the row says; after the danger it can be used again. A squall that hits with the mattress aboard, or that was blowing as the raft left, SHALL end its use for the run, which the row says; it is still aboard, and still wanted. Rain ashore does nothing to it. The rider is drawn sitting, pedalling or lying on it. The hold is the game's: with "one press" on it is one press. With exactly 1 player, offline, the rider who uses it is not at the paddle.

#### Scenario: Solo sits down
- **GIVEN** one offline rider at 40 Ánimo with the chair aboard and nothing called
- **WHEN** they hold at it for 20 s
- **THEN** the chair gave them 5 Ánimo, and the raft drifted as with nobody at the paddle

#### Scenario: Solo pedals
- **GIVEN** a raft that set out at 90 and is at 76, with the bike aboard
- **WHEN** its one rider pedals for 18 s
- **THEN** it is at 90, and the row says "Fin de la clase. La bomba no da pa' más."

#### Scenario: Solo, the mattress gets wet
- **GIVEN** one offline rider at the lashings, with the mattress tied down
- **WHEN** a squall hits and passes
- **THEN** the row says "Le llovió al colchón. Ahora es una esponja matrimonial.", and the mattress offers no use on this crossing nor on the next

#### Scenario: Four and one chair
- **GIVEN** four riders and the chair, one of them sitting for 40 s
- **WHEN** their share is spent and another holds at it for 4 s
- **THEN** the row says "Ya 'tá el pelao. ¡El próximo!" to the first, and the second has 1 Ánimo more

### Requirement: What a searchlight makes of it
The toilet, the backdrop and the bust SHALL change what either cutter does with the raft that carries them, tied or loose, with nobody touching them.
- **The toilet**: the raft shows to the light whoever is tied down, so only the dark side, or the fog, hides it: the one exception to "The cutter's sweep" and "The American cutter". The call that names the side says so in its own words in the place of the usual ones. Once the raft is spotted, a rider MAY throw it over with a 2 s hold (data): the cutter stops to pick it up, the chase ends there with the raft lost to it, and the loudhailer has a word for it. A squall takes 20 of integrity (data) from a raft with the toilet aboard and not 30.
- **The backdrop**: the first time in the run that the light would have spotted the raft, the pass SHALL end there with nobody spotted, the loudhailer sends the captain on his way, and every rider gains 10 Ánimo (data). Never again in that run.
- **The bust**: the first time in each crossing that the light would have spotted the raft, it SHALL need 3 s more of light (data), the loudhailer is startled, and every rider gains 5 Ánimo (data). The American cutter salutes nobody.
A pass in fog, or one the cutter does not make, uses up nothing. With exactly 1 player, offline, the same.

#### Scenario: Solo, tied down beside a toilet
- **GIVEN** one offline rider tied down on a raft with the toilet
- **WHEN** the light stays on the raft for its spot time
- **THEN** the raft is spotted

#### Scenario: Solo, the toilet for the cutter
- **GIVEN** the same rider, spotted, 2 tiles from the dark on the lit side
- **WHEN** they untie themselves and hold at the toilet for 2 s before the chase is over
- **THEN** the toilet is gone, the cutter says "Objeto blanco en el agua. ¿Eso es una...? Recójanla, que está nueva.", and nobody is caught

#### Scenario: Solo, warned
- **GIVEN** one offline rider with the toilet aboard, on the crossing that leaves island 2 and then on the Strait
- **WHEN** a cutter is called on the left
- **THEN** each time the row says "¡La lancha, por la izquierda! La taza brilla: ¡rema pa'l otro lado!"

#### Scenario: Solo, carry on, captain
- **GIVEN** one offline rider standing at the paddle, with the backdrop aboard and never used
- **WHEN** the light would spot the raft
- **THEN** the cutter says "¡Adelante, capitán! ¡Bonito yate!" and goes on, the rider has 10 Ánimo more, and on the Strait, with the same backdrop, the next one spots them

#### Scenario: Solo, attention
- **GIVEN** one offline rider standing, with the bust aboard
- **WHEN** the light would spot the raft, and they tie themselves down within 2 s
- **THEN** the raft was not spotted, and they have 5 Ánimo more

#### Scenario: Solo, a squall with a toilet
- **GIVEN** one offline rider tied down on a raft at 100 with the toilet tied down
- **WHEN** a squall hits
- **THEN** the raft is at 80

## MODIFIED Requirements

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swell to hold on for or what has just fallen from a rider's hand (these three stand level: the nearest of them), a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo), then a paddle, the lashing, a climb point, a neighbour's answer ("Answering a neighbour") or the big thing aboard ("The big thing on the deck"), and on a tie to the nearest. While a swell is called, holding on to the loose thing ("Tied, held or gone") has the lashings' own place, and between the two the nearest is taken. The stove SHALL yield to an open leak within reach. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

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
