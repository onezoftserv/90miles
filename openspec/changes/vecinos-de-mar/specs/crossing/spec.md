## ADDED Requirements

### Requirement: Neighbours at sea
Half of the runs SHALL have a neighbour: one of those the game has a file for ("What each neighbour asks and gives"), each as likely. Whether there is one and which SHALL come from the run's number alone, with dice of their own, so everybody who plays that number has the same; run number 0 has none. A neighbour added to the game later SHALL take its share of the runs and leave every other run the one it had. The neighbour SHALL come on the first crossing of the run that leaves island 1 and has room for them, or else on one that leaves island 2; once a run, never on the final crossing, never on a route whose riders swim, and never in the almendrón. If neither crossing has room nobody comes and nothing is said. A crossing whose sent plan holds them SHALL mark the run (`vecino:visto`). A run put down at sea begins again on the island it left, as always (core-services "Going on undoes nothing"): the marks of that crossing go with it, so the same neighbour is due again by these same rules, and what was given to them stays given. A neighbour is not one of the encounters of "Encounters at sea": it is not flotsam, a swimmer's touch does not take it, and letting it go by SHALL take no Ánimo. With exactly 1 player offline the same neighbour comes.

#### Scenario: Solo, off the sandbar
- **GIVEN** one offline player, in a run whose number deals the ice seller and whose first crossing has a stretch for him
- **WHEN** they launch the raft from island 1
- **THEN** the crossing's plan holds the ice seller once and the run is marked

#### Scenario: Solo, no room on the first
- **GIVEN** the same run, with sharks and a squall that leave no stretch on the first crossing
- **WHEN** the player crosses it, and then launches from island 2 with room before the cutter
- **THEN** nobody came on the first crossing and the ice seller comes on the second

#### Scenario: Once a run
- **GIVEN** a run that met its neighbour on the first crossing and was then sent back to island 1 by the coast guard
- **WHEN** the party launches from there again
- **THEN** that crossing holds no neighbour

#### Scenario: Solo, put down at sea
- **GIVEN** one offline player who landed on island 2 with two coconuts, bought the ice with one of them on the crossing that left it, and closed the game before landing
- **WHEN** they go on
- **THEN** island 2 begins again with one coconut in the bag, the run has no `vecino:` mark, and the ice seller is due on the crossing that leaves it

#### Scenario: Everybody with the same number
- **GIVEN** two players with different profiles who start runs with the same number
- **WHEN** each launches a raft from island 1 under the same sky
- **THEN** both meet the same neighbour at the same time and on the same side

### Requirement: A stretch kept for the neighbour
The host SHALL add the neighbour to a finished plan, after the bale's, the cutter's, the Strait's and the tiger's passes, in a stretch of 15 s (data) of the crossing's clock. The stretch SHALL begin no earlier than the end of the calm start (6 s) and end by the reef line and before the window of a cutter that comes, keep out of a squall from 13 s before its hit to 18 s after, hold no shark, swell, waterspout, sargassum mat, bottle, bale or encounter, and have no waterspout within 30.5 s after its start nor a mat within 9 s before it. A squall's warning, and the word that the cutter stayed in port, are only lines: they may fall in the stretch, and do not count. Among the stretches that qualify, taken every quarter of a second, the one with the fewest rocks, debris and pieces SHALL be used, and among those the one whose middle is nearest 35% of the crossing. The rocks, the debris and the pieces in it SHALL be dropped; every other beat, the cutter's side included, SHALL stay as it was. The neighbour's beat SHALL stand at the moment they are alongside, 5.5 s into the stretch. This stretch and the cutter's are the exceptions to the spacing of "Crossing pacing". With exactly 1 player the stretch is looked for in the plan of one rider.

#### Scenario: Solo, nothing arrives while they talk
- **GIVEN** 500 plans of a 1-player raft crossing from island 1 that got a neighbour
- **WHEN** each is read
- **THEN** no other beat falls in the neighbour's 15 s but a squall's warning or the word that the cutter stayed in port, and every beat of the plan before that is not a rock, debris or a piece inside those 15 s is still there at its time

#### Scenario: Before the cutter
- **GIVEN** a 1-player raft crossing from island 2 whose neighbour is still due
- **WHEN** its plan is made and a stretch is found
- **THEN** the stretch ends before the cutter's window begins, and the cutter comes at the time and on the side it had without the neighbour

#### Scenario: No room
- **GIVEN** a plan in which every stretch of 15 s holds a shark or a swell
- **WHEN** the neighbour is looked for
- **THEN** the plan stays as it was

### Requirement: Answering a neighbour
A neighbour SHALL come up one side of the vessel (by the run's dice), keep at least 2 tiles of water between the hull and themselves however the raft is steered, be drawn at their place by their opening line, stay alongside for 4 s and then drift off with the sea. 3 s before they are alongside they SHALL say their opening line, and from then until the 4 s are over a rider aboard, not tied down and standing within reach of the rail on that side SHALL be offered each answer as a hold of 1 s (data), at a point 12 px above that side's paddle for the first answer and 12 px below it for the second. A point that gives a thing SHALL name it in its prompt; a rider who carries nothing that will do SHALL read what is missing there. The thing given is one unit of what the rider has in hand when it will do, or else of the first thing of the neighbour's list they carry. When what comes back would not fit in the bag once the thing given is out of it, the point SHALL show the game's no-room line, a hold there SHALL do nothing and nothing changes hands. The host checks both again as the hold ends. The first answer SHALL settle it for the whole vessel: the points go, the neighbour says that answer's line, its effects apply and the run is marked `vecino:<id>:<answer>`. Unanswered when the 4 s are over, the points go, a hold still running gives nothing, they say their goodbye, the run is marked `vecino:<id>:pasa` and nothing else changes. If the vessel is lost first they are not there any more: no line, no answer and no mark. They speak in a bubble over their own figure, in the words of `lines.md`; a rider speaks for the manatee and for the empty raft, the same rider on every peer. Each peer SHALL choose the opening line as the crossing is set up: the other one when its own book marks that neighbour with an earlier trip, and else the first. A solo rider does all of it alone.

#### Scenario: Solo buys ice
- **GIVEN** one offline player aboard with two coconuts and the ice seller alongside
- **WHEN** they hold interact at his point for 1 s
- **THEN** one coconut is gone, the effects of the ice apply, he says "Ahí tienes. Ya es agua, pero agua fría, que es lo difícil." and the run is marked `vecino:hielo:si`

#### Scenario: Solo with nothing to give
- **GIVEN** one offline player aboard with no coconut and the ice seller alongside
- **WHEN** they stand at his point
- **THEN** the prompt reads "Te falta un coco", a hold does nothing, and when he leaves he says his goodbye and no Ánimo is lost

#### Scenario: Solo, no room for the fish
- **GIVEN** one offline player with one crab and a bag that the two fish would take over its limit
- **WHEN** they hold at the fisherman's point
- **THEN** the point shows the no-room line, the crab is still in the bag, and he can still be answered once there is room

#### Scenario: Letting them go by
- **GIVEN** one offline player who paddles through the whole meeting
- **WHEN** the neighbour drifts off
- **THEN** they said goodbye, nothing left the bag and no meter moved because of them

#### Scenario: Met before
- **GIVEN** a host who met the fisherman two trips ago and a client who never did, on one raft
- **WHEN** he speaks first
- **THEN** the host reads "¿Tú otra vez?…" and the client "¿Irme?…"

### Requirement: What each neighbour asks and gives
A neighbour SHALL be data, one file each. These eight have these asks and effects. Ánimo is for every rider of the vessel; things are for the rider who answered, and one unit of a thing is what is given. The things are `crab_raw`, `conch`, `coco`, `fish_raw`, `rope`, `fishing_line` (the line and hook, not the plastic sheet), `cloth`, `driftwood`, `dry_grass`, `sea_grapes` (ripe), `canned_food` and `plastic_jug`.

- `corcho`: a crab, a conch or a coconut, for 2 raw fish.
- `paquete`: a rope, a fishing line or cloth, for 8 Ánimo.
- `camara`: yes or no; either, 6 Ánimo.
- `inspector`: sign or not; either, 5 Ánimo. With one rider he fines too few persons per plank, with more, too many.
- `manati`: asks for nothing ("The manatee's lane").
- `nadador`: point north or say no; either, 4 Ánimo and which side of the vessel's line the opening of the reef line is on (left when it is more than 1 tile left, right when it is more than 1 tile right, else dead ahead), as the crossing's plan has it.
- `hielo`: a coconut, for 15 Sed to the rider who bought and 20 less Calor to every rider.
- `balsa_nota`: leave a coconut, driftwood, dry grass, sea grapes, a crab, a conch, cloth or a rope and take what is on the raft, with 8 Ánimo; or take it and leave nothing, with 6 Ánimo less. What is on it is a can, a rope, cloth or a plastic jug: the run's dice put the four in an order, the first is there, and the second instead when the first is of the kind being left.

With exactly 1 player the amounts are the same.

#### Scenario: Solo, the swimmer knows
- **GIVEN** one offline player on a crossing whose reef line has its opening 3 tiles right
- **WHEN** they answer the swimmer, either way
- **THEN** the answer says the gap is "a la derecha", and a raft steered there at the end passes between the rocks

#### Scenario: Solo takes and leaves nothing
- **GIVEN** one offline player beside the raft with the note
- **WHEN** they hold the second point
- **THEN** they carry the thing that was on it, their Ánimo falls by 6, they say "Nadie me vio." and the run is marked `vecino:balsa_nota:no`

#### Scenario: One gives, everybody laughs
- **GIVEN** four riders and the courier alongside, one of them with a rope
- **WHEN** that one holds at his point
- **THEN** the rope leaves that bag and the four gain 8 Ánimo

### Requirement: The manatee's lane
The manatee SHALL come head first down a lane within 1 tile of the vessel's line without stopping, with no point on the rail, named by a rider 6 s before it arrives. It is 3 tiles long and touches the hull as a rock 2 tiles wide would (data), asked once, at the moment it arrives. If it does not touch the hull the run is marked `vecino:manati:si`, and every rider gains 8 Ánimo; if it does, `vecino:manati:no`, and every rider loses 5. It SHALL open no leak, take no integrity and not be hurt. With no vessel left at that moment nothing is marked and nobody gains or loses. A solo rider who paddles for 3 s from the line clears it, on whichever side its lane is.

#### Scenario: Solo makes way
- **GIVEN** one offline player whose raft is on the line, and the manatee coming down a lane 1 tile to the right
- **WHEN** they paddle for 3 s to either side before it arrives
- **THEN** it goes by without touching, their Ánimo rises by 8 and a line says so

#### Scenario: Solo does not
- **GIVEN** the same crossing and a player who does not paddle
- **WHEN** it arrives
- **THEN** the raft keeps its integrity, no leak opens and the player's Ánimo falls by 5

## MODIFIED Requirements

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swell to hold on for or what has just fallen from a rider's hand (these three stand level: the nearest of them), a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo), then a paddle, the lashing, a climb point or a neighbour's answer ("Answering a neighbour"), and on a tie to the nearest. The stove SHALL yield to an open leak within reach. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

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
