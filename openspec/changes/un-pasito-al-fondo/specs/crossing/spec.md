## ADDED Requirements

### Requirement: The bundles lean
With the courier aboard, his nine bundles stand in one stack in the middle of the deck. The stack SHALL lean when the riders' paddles have taken the vessel a net 2 tiles (data) to one side since it last stood straight (what they paddle back the other way is subtracted, and so is what the way back to the line brings back); when a rock, a waterspout or debris strikes the vessel (a sargassum mat clings and strikes nothing); and when a swell has gone under it. The way back to the line never makes it lean, and the Stream and a blow do not count. Before second 10 of the crossing (data) nothing counts and it does not lean. It leans as that happens, to the side the paddles took the vessel, or away from what struck it or from where the swell came, and everybody sees it.

While it leans and no danger is called, it SHALL creak and offer a point in the middle, to a rider aboard, not tied down, within 14 px of it, one at a time. Holding interact there for 1 s straightens it. With a rope, a fishing line or a cloth in hand, holding for 1.5 s ties it down with that one, which is spent, and from then on no paddle and no swell leans the stack; a rock, a waterspout or debris that strikes the vessel breaks the knot and leans it. If 8 s go by first, one bundle goes overboard, where nobody can pick it up, and the stack stands straight again. While a danger is called the 8 s stop, it makes no sound and its point is closed; a hold already begun goes on. While a leak is open or a rider is in the water the 8 s stop too. *A danger is called* for the stack when it is for the pig ("The pig gets nervous"), what counts with three riders or more included; and with one or two also when a rock or debris would strike the vessel as it goes, off its line or on it, from 5 s before. A bundle that is lost SHALL cost nothing but what he pays ("How the trip went"). The first time in a run, the row SHALL say what makes it lean and what to do, in the last place, after any other line; every time, he says it. His line and the row's come as the point opens, never while a danger is called. The prompts are "Enderezar los bultos" and "Amarrar los bultos". Once the vessel has broken or a rider has died it leans no more. All the numbers are data. With exactly 1 player, offline, the same: whoever paddles makes it lean, and has to let go and take two steps to put it straight.

#### Scenario: Solo, too much paddle
- **GIVEN** a 1-player raft crossing with the courier aboard, past its second 10, the stack straight and nothing called
- **WHEN** the player paddles to one side for 2 s, lets go, walks to the stack and holds interact for 1 s
- **THEN** it leaned after 1.3 s, he said "¡Se ladeó la tonga! ¡Enderézala, que se me va la semana!", and now it stands straight with its nine bundles

#### Scenario: Solo, a little to each side
- **GIVEN** the same crossing with the raft on the line
- **WHEN** the player paddles for 1 s to one side and then for 1 s to the other
- **THEN** the stack has not leaned

#### Scenario: Solo, the way back is free
- **GIVEN** the same crossing with the raft 4 tiles off the line and the stack straight
- **WHEN** nobody paddles until the raft is on the line
- **THEN** the stack has not leaned

#### Scenario: Solo, it does not keep a grudge
- **GIVEN** the same crossing with the raft on the line
- **WHEN** the player paddles 1.5 tiles to one side, lets go until the raft is on the line, and paddles 1 tile to the same side
- **THEN** the stack has not leaned

#### Scenario: Solo, round a rock
- **GIVEN** the same crossing and a rock called on the raft's course
- **WHEN** the player paddles 3 tiles out of its way and waits until it has gone by
- **THEN** the stack leans as they paddle, he says nothing of it until the rock has gone by, its point opens and its 8 s begin then, and no bundle is lost on account of the rock

#### Scenario: Solo, tied down
- **GIVEN** the same crossing with the stack leaning and the player beside it with a rope in hand
- **WHEN** they hold interact for 1.5 s, and later paddle for 5 s to one side and hit a rock
- **THEN** they have one rope less, he said "¡Amarraíta! Ahora sí: rema como te dé la gana.", the paddle has not leaned the stack, and the rock has

#### Scenario: Solo, nobody came
- **GIVEN** the same crossing with the stack leaning
- **WHEN** 8 s go by with nothing called and nobody at it
- **THEN** eight bundles are left, standing straight, he says "¡Se cayó el noticiero! Déjalo. Nadie lo va a pedir.", and no meter has moved

#### Scenario: Four aboard
- **GIVEN** a party of four with the courier aboard and one of them at the paddle
- **WHEN** the stack leans while that one paddles
- **THEN** another straightens it, and the raft never stopped moving

### Requirement: Word from one to the other
The exes do not speak to each other. The host SHALL pick the moments when one of them has something to say to the other as it picks the pig's ("The pig gets nervous": how quiet, what counts as called by the number of riders, and what makes one wait or drops it), but 15 s apart and four at most whatever the number of riders. At each, one of them SHALL say it aloud for whoever is about: the eight messages of `lines.md` in their order, hers and his in turns, starting at the first of them that the crossing's first rider has not heard in an earlier run, or else heard longest ago, and going round, none twice on a crossing. While it waits it shows over whoever said it.

A rider aboard, not tied down, within 14 px of that one for half a second SHALL take it, with no press and whatever their hands are doing; it then shows over the rider. Within 14 px of the other one for half a second, and never before 3 s have gone by since it was said, the rider SHALL say it, in words of their own that are always kinder; 3 s later the other one answers, and the rider gains 2 Ánimo. One rider carries it at a time; while the one who has it holds a paddle, another rider aboard, not tied down and at no paddle, who is within 14 px of them for half a second SHALL take it over. If whoever has it ties down, falls in or drops off the network, it is once more with whoever said it. If 12 s go by from when it was said and nobody has given it, they SHALL tell each other, two lines at the top of their voices, the second 1.5 s after the first: every living rider aboard loses 2 Ánimo, and it is over. While a danger is called, a leak is open or a rider is in the water the 12 s stop; taking it and giving it do not. A quarrel SHALL cost nothing else: nothing at sea hears it. The first time in a run, the row SHALL say what to do, in the last place, after any other line. Once the vessel has broken or a rider has died there is no more word, and one that was out is dropped. All the numbers are data. With exactly 1 player, offline, the same: from either paddle one of the two is within reach, and the other is across the deck.

#### Scenario: Solo, across the deck
- **GIVEN** a 1-player raft crossing with the exes aboard, she on the west side and he on the east, and the player at the west paddle
- **WHEN** she says "Dile que ronca." and the player walks to him
- **THEN** the player says "Dice que de noche se acuerda de ti.", 3 s later he says "¿De verdad? Yo de ella también. Es que habla dormida.", and the player's Ánimo has risen by 2

#### Scenario: Solo, nobody took it
- **GIVEN** the same crossing with nothing called
- **WHEN** 12 s go by after a message and nobody has given it
- **THEN** they shout "¡Deja, que se lo digo yo! ¡Nueve años aguantándote!" and "¡Diez! ¡Que el primero no lo contaste!", and the player's Ánimo falls by 2

#### Scenario: Solo, on the way to the other paddle
- **GIVEN** the same crossing with the player carrying her message
- **WHEN** a rock is called and the player goes to the east paddle and paddles
- **THEN** he has his message half a second after they get there, and the raft moves all the while

#### Scenario: Solo, tied down with it
- **GIVEN** the same crossing with the player carrying her message, 5 s after it was said
- **WHEN** a squall is called, the player ties down and it blows over
- **THEN** the message is with her again, and there are 7 s left to give it

#### Scenario: Two aboard
- **GIVEN** a host at the west paddle and a client at the east one, on one raft with the exes aboard, she on the west side and he on the east
- **WHEN** he says something, the client takes it and walks across
- **THEN** she answers, only the client's Ánimo rises, and the host never let go of the paddle

#### Scenario: Four aboard
- **GIVEN** a party of four with the exes aboard, one of them at the paddle on her side and another idle in the middle of the deck
- **WHEN** she says something and the one at the paddle has it
- **THEN** the idle one takes it over after half a second beside them and carries it across, and the paddle never stopped

#### Scenario: Solo, with company
- **GIVEN** one offline player who leaves with two companions and the exes
- **WHEN** the crossing opens
- **THEN** the companions have the first two seats and the exes the other two, one on each side

### Requirement: State property
With the inspector aboard, every piece that a rider takes from the deck among those that float by ("Flotsam") SHALL be a ticket: he says so and counts it, and it costs nothing at sea. A swimmer's touch, a fish on a line, the bottle and its note, and a person or an animal that is helped are no ticket, and the bale is none either: he has not seen it. Nor is a piece taken while a danger is called (as the pig counts one): he was watching the danger, and says so the first time. When a piece that would have been a ticket has been within a press (24 px) of a rider aboard and not tied down, and has gone by with nobody taking it, he says so, twice on a crossing at most and not once somebody has looked. Of a person, an animal, another raft or the bottle that goes by he says nothing; the bale has a line of its own, taken or not.

His briefcase SHALL be heard scratching now and then while nothing is called, and SHALL offer a point: to a rider aboard, not tied down, within 9 px of it and behind it (no nearer to the stern than its foot, or their own body hides what is in it), once on a crossing, while no danger is called. Holding interact there for 1.5 s looks inside: there is a live lobster in it. He tears up the tickets he has written and writes no more on that crossing, and the first piece taken after that has a line of its own. Its prompt is "Mirar en el maletín". Nothing in his talk, the row or the prompt SHALL say what looking brings, nor what a ticket costs. Looking hurts nobody, and the lobster stays where it is. Once a rider has died the point is closed. All the numbers are data. With exactly 1 player, offline, the same: what is left to float by, a coconut or a plank for the raft, is the price of what he pays.

#### Scenario: Solo, let it float
- **GIVEN** a 1-player raft crossing with him aboard and a coconut that passes within reach
- **WHEN** the player lets it go by
- **THEN** he says "Lo vio, lo quiso y no lo cogió. Eso no lo hago ni yo.", and there is no ticket

#### Scenario: Solo, a ticket
- **GIVEN** the same crossing
- **WHEN** the player takes the coconut
- **THEN** they carry it, he says "Artículo uno: lo que flota tiene dueño. Firme aquí.", and no meter has moved

#### Scenario: Solo, from in front of it
- **GIVEN** the same crossing with nothing called, and the player in front of the briefcase, within 9 px of its point
- **WHEN** they step past its foot, towards the bow
- **THEN** no prompt named it before the step, and after it the prompt is "Mirar en el maletín"

#### Scenario: Solo, the documents
- **GIVEN** the same crossing with two tickets written and the player at the bow, beside the briefcase, with nothing called
- **WHEN** they hold interact for 1.5 s, and later take a plank and a rope
- **THEN** he said "¡No es lo que parece! Es una prueba. La llevo al archivo.", then "Yo miro para el otro lado. Es muy bonito, el otro lado." once, and there is no ticket left nor any new one

#### Scenario: Solo, the lashing first
- **GIVEN** the same crossing with a squall called and the player standing beside the briefcase
- **WHEN** they press interact and hold it
- **THEN** they are tied down, and nobody has looked

#### Scenario: Solo, somebody in the water
- **GIVEN** the same crossing and a castaway who passes within reach
- **WHEN** the player pulls them aboard, or lets them go by
- **THEN** there is no ticket, and he has not said a word about it

#### Scenario: Solo, the paddle was next to it
- **GIVEN** the same crossing with a rock called and a coconut that goes by beside the paddle
- **WHEN** the player presses to paddle and takes the coconut
- **THEN** there is no ticket, and he says "Yo estaba mirando el peligro. ¿Usted cogió algo?"

#### Scenario: Four aboard
- **GIVEN** a party of four with him aboard
- **WHEN** two of them take a piece each and nobody looks in the briefcase
- **THEN** there are two tickets, whoever took them

## MODIFIED Requirements

### Requirement: A passenger aboard
The first crossing that leaves an island on a raft or a boat by the heading of the passenger who waits there ("Somebody wants a lift" of `journey`) and has a seat left for him after the players who go and their companions, with fewer than four companions aboard, SHALL carry him; one bound his way with no seat leaves him for the next. He takes the first of the companions' seats that is free, drawn where `docs/v2/art/hay-puesto.md` has it. The exes are one passenger with two seats: they ride when both are left, with fewer than three companions aboard, and take the first two that are free, she the first of them, which are always on opposite sides, drawn where `docs/v2/art/un-pasito-al-fondo.md` has them. The pig, or the courier's nine bundles in one stack, lies in the middle of the deck, out of reach from either paddle: drawn over the planks and under the riders, it stops nobody and is no obstacle, and with it aboard the riders start on both sides of it, each nearer to a paddle than to any other point. The inspector's briefcase stands at the bow. The bundles and the briefcase cover the mark of the watch, so while either is aboard the row SHALL NOT name the bow to free hands ("Free hands are told a job"); the watch itself is as always. When a raft or a boat bound his way has no seat for him, its launch prompt SHALL name him among those who stay ("El novio se queda", "Los ex se quedan"), as it does a companion. No car, turtle, pod, board or swimmer carries him, and a crossing that leaves after the needle neither. A crossing with a passenger SHALL have no room for a neighbour ("Neighbours at sea").

He SHALL be there from the opening of the crossing to its end, and nothing at sea may hurt him: he is no rider and no companion, weighs nothing, takes no thing and no tube, needs no lashing, is not swept off, bitten, robbed or drowned, and the cutter's light never finds the vessel because of him. If the vessel breaks he swims beside the riders, sits down again if it floats once more, and gets ashore as they do. What he brought goes out of sight with the deck, its point closed, and is in its place again if it floats once more: the stack straight, with the bundles it had, and the briefcase as it was. If the crossing ends in a capture he is taken too.

Of his words (`lines.md`), setting off, the calm (two at most) and land SHALL come by the rules of "The companions talk at sea" (`npcs-dialogue`): the same quiet moments, the same 11 s between two lines and the same five a crossing, theirs and his together, four of his at most, and his may be said again on another crossing of the same run; the exes count as one, each saying the lines that are theirs; with a companion riding, the setting off and one calm are his, and the other calm and land are theirs. What he says of a broken vessel comes a second after it breaks. The words of his job have their own moments. Once a rider or a companion has died on that crossing, or on the way out of an island where the party lost somebody, he SHALL say nothing but his true calls, of rocks and of debris, and SHALL make no more guesses; the bundles lean no more, the exes send no more word, and the inspector writes no more tickets. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, nobody is sent to a hidden mark
- **GIVEN** a 1-player raft crossing with the courier aboard, and a player who has never stood watch
- **WHEN** they stand on the deck with their hands free through the quiet seconds of the crossing, and then go to the bow and stay there for 2 s
- **THEN** the row never named the bow, and they are the lookout all the same

#### Scenario: Solo, one stranger and not two
- **GIVEN** one offline player whose neighbour did not fit in the first crossing and is due on the one that leaves island 2
- **WHEN** they leave island 2 with a passenger
- **THEN** no neighbour comes on that crossing, nor on any other of the run

#### Scenario: Solo, the sea is the same
- **GIVEN** 500 run numbers that deal a passenger to island 3
- **WHEN** the crossing that leaves it is planned with him and without him, for 1 and for 4 riders
- **THEN** every beat is the same, in kind, time, side and lane

#### Scenario: Solo, one seat for two
- **GIVEN** one offline player with three companions on island 4, the arrow on the exes' island
- **WHEN** they stand at the raft
- **THEN** the prompt says "Los ex se quedan", and on launching the three companions ride and the exes stay by the arrow

### Requirement: How the trip went
A crossing that lands with a passenger SHALL say in its result who he was and how his trip went, in three grades: good (`bien`), fair (`regular`) or poor (`mal`). For the man with the pig: good if he never squealed, fair if he did once, poor if more, and nothing else counts: he swims better than anybody. For the man who knows and the groom: good if no rock and no debris struck the vessel, fair if one did, poor if more did or if the vessel broke; a shark, a whale or a waterspout is not theirs to answer for. For the courier: good if he lost one bundle at most, fair if two, poor if more or if the vessel broke. For the exes: good if they never shouted, fair if they did once, poor if more, and nothing else counts. For the inspector: good if nobody has a ticket and nobody looked in the briefcase, fair if somebody looked or if there is one ticket, poor if there are more and nobody looked. The crossing counts it for itself. For the man who knows it says also whether he guessed, and for the inspector whether somebody looked. The result travels to the riders and is kept with a run that is put down; it may be missing from an older one, which then says nothing of him. As it lands, and before the run is saved, the run SHALL be marked with that he was landed. A crossing that ends in a capture, or that carried nobody, says nothing in its result; when he was caught with the party the run SHALL be marked with that before the island begins again, and the mark goes as he is landed. With exactly 1 player, offline, the same.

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

#### Scenario: Solo, the news and the cartoons
- **GIVEN** one offline player with the courier aboard who lets two bundles fall and hits two rocks
- **WHEN** they land with the raft afloat
- **THEN** the trip went fairly: he counts his bundles and not your rocks

#### Scenario: Solo, looked and took
- **GIVEN** one offline player with the inspector aboard who takes three pieces and then looks in the briefcase
- **WHEN** they land
- **THEN** the trip went fairly, and the result says that somebody looked

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swell to hold on for or what has just fallen from a rider's hand (these three stand level: the nearest of them), a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo), or the pig or the courier's bundles while their point is open ("The pig gets nervous", "The bundles lean"), the nearer of the two, then a paddle, the lashing, a climb point, a neighbour's answer ("Answering a neighbour"), the big thing aboard ("The big thing on the deck") or the inspector's briefcase while its point is open ("State property"), and on a tie to the nearest. While a swell is called, holding on to the loose thing ("Tied, held or gone") has the lashings' own place, and between the two the nearest is taken. The stove, the pig and the bundles SHALL yield to an open leak within reach. Word from one of the exes to the other takes no press. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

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

#### Scenario: Solo at the bow
- **GIVEN** a 1-player raft crossing with the inspector aboard, nothing called and the player at the bow beside the briefcase
- **WHEN** they hold interact, and later, with the sea calm, hold it in the middle of the deck
- **THEN** the first press looks in the briefcase, and the second ties them down
