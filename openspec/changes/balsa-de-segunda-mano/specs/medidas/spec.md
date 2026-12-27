## ADDED Requirements

### Requirement: Balsa de segunda mano
With Balsa de segunda mano every raft of the run, built or found whole, SHALL have a hole, always in the same place of its deck, drawn on the beach and at sea: open, plugged or with a rag, ashore open with its plug beside it on its cord unless a rag is in it, and so too on a raft in tow and on one that goes down. A crossing on a raft SHALL begin with it open, unless a rag is in it. Open, it is a leak like any other ("Leaks", of `crossing`: a hold by a rider aboard and untied plugs it, whoever has just plugged another ("Achicador"), a companion who can and the hand pump count for it as for any) but for three things: it drains 1.0 a second (data), it stands besides the three a vessel may hold and does not count among them, and once plugged it comes open again whenever something takes integrity from the raft in one blow: a rock, debris, a shark, a sperm whale that dives, a swell, a squall, a waterspout. A sail that tears in a squall is part of that blow and not another, and a blow that breaks the raft opens nothing. While the hole is open a blow changes nothing in it. A swell that takes nothing because somebody held on or was tied SHALL be no blow; a hit of which the ropes took a part is one, and what a leak drains is none. Debris opens its own leak as today, besides, and never on the spot beside the hole, where the two could not be told apart.

It is the exception to "Which job a press takes" (`crossing`): the hole ranks with the paddle, the lashing and a climb point, below an ordinary leak, and among those the press goes to the nearest, so the hole never takes the press of whoever stands at the paddle. The stove yields to it as to any leak. On a raft with the hole the words of a prompt SHALL cover neither the hole nor its plug: at sea they have their place under the hull, as every prompt aboard (`inventory-hud`, "The prompt never covers a player"), and ashore so do those of the rag's job. A cutter's beam puts eyes over the riders ("A cutter for each photo"). The hole's own prompt stays 32 px under the deck's middle and every other one in its place under the hull, under the beam too, for there they cover no eye. The raft's locker SHALL never stand on it.

A rider alone SHALL never need more than 2 s for it. With two or more aboard, whoever plugged it last in that crossing needs 4 s for it the next time (data) and anybody else 2 s, and the prompt says so.

A raft that breaks and floats again SHALL float with the hole plugged. A boat, a car, a board or an animal SHALL have none, and a raft in tow lets in no water. The first time a rider's hold plugs it in a crossing there MAY be a fish in it (one in four, data; drawn from dice of its own, by the run's number and the crossing, and from no others'): one raw fish for that rider, in the bag or, with no room, afloat beside the deck ("What the sea takes", of `crossing`). A plug by a companion brings none and does not count as the first. Each time it comes open the riders SHALL read it on the line row, in one of ten ways that take turns, after what the blow itself had to say. Wherever the game says that a raft is whole it SHALL say that it is, except for the hole.

It does not go with Temporada ciclónica: a lone player pays for both with the same raft. With exactly 1 player, offline, the same hands do it.

#### Scenario: Solo, leaving
- **GIVEN** one offline player with Balsa de segunda mano who launches a raft at 100 with no rag
- **WHEN** they hold interact on the hole from second 2 to second 4
- **THEN** it is plugged and the raft is at 96

#### Scenario: Solo, a rock
- **GIVEN** the same player with the hole plugged
- **WHEN** a rock hits the raft and nobody goes to the hole for 10 s
- **THEN** the raft has lost what the rock takes and 10 more

#### Scenario: Solo, round the rock
- **GIVEN** the same player, who paddles clear of it
- **WHEN** it goes by
- **THEN** the plug is where it was

#### Scenario: Solo, driftwood
- **GIVEN** one offline player with the hole plugged and no leak
- **WHEN** debris hits the raft
- **THEN** two are open, the hole and an ordinary leak, and each is plugged by its own hold

#### Scenario: Solo, at the paddle
- **GIVEN** the same player at the paddle, the hole open and an ordinary leak in reach
- **WHEN** they hold interact, and hold it again
- **THEN** the first hold plugs the leak and the second paddles: for the hole they have to step nearer to it

#### Scenario: Solo, a squall over a set sail
- **GIVEN** one offline player with a rag in the hole and the sail up
- **WHEN** a squall hits the raft and tears the sail
- **THEN** it was one blow: the rag has gone and the hole is shut

#### Scenario: Solo, seeing whether it held
- **GIVEN** one offline player in the middle of the deck, the hole open
- **WHEN** they go to it, hold interact and let go
- **THEN** the words of each prompt they read on the way are under the raft, and the hole, its water and its plug are in sight all the time

#### Scenario: Solo, on somebody's boat
- **GIVEN** one offline player who leaves with the fishing boat, their raft in tow
- **WHEN** the crossing goes on
- **THEN** there is no hole to plug, and the raft lands with what it had but for the landing's own toll

#### Scenario: Solo, broken and floated
- **GIVEN** one offline player whose raft broke and who floats it again at 20
- **WHEN** it floats
- **THEN** the hole is plugged, and the next blow opens it

#### Scenario: Four players
- **GIVEN** four on the raft, one paddling
- **WHEN** a swell lands and the plug pops out
- **THEN** the four read the same line, whoever is nearest plugs it, and it is open for one hold only on all four screens; the next time that rider would need 4 s and any other 2

### Requirement: A rag in the hole
With this medida a built raft on a beach SHALL offer a job of its own, "Meterle un trapo al hueco": 1 rag and 3 s, fed and worked by anybody as a mend is, whatever their oficio, while there is none in it. The mechanic's caulking puts one in besides what it mends. A raft that launches with a rag SHALL leave with the hole shut and the rag drawn in it, and the first blow of a crossing SHALL take the rag and leave the hole shut; from the next one on it opens as above. A rag that no blow took is still there on the next beach. The launch prompt SHALL say below whether there is one. As the first raft of the run is finished the row SHALL say that it came with a hole and what a rag does. The rag is host state, drawn on every screen and kept with the run. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rag and two rocks
- **GIVEN** one offline player who launched with a rag in the hole
- **WHEN** a rock hits the raft, and later another
- **THEN** after the first the hole is shut and the line says the rag has gone, and after the second it is open

#### Scenario: Solo, a quiet sea
- **GIVEN** the same player on a crossing on which nothing hits the raft
- **WHEN** they land
- **THEN** the rag is still in the hole, and the job is not offered

#### Scenario: Solo, a mechanic
- **GIVEN** one offline Mecánico with one rag and a raft at 60
- **WHEN** they caulk it
- **THEN** it has 90 and a rag in the hole

#### Scenario: Solo, a run without the medida
- **GIVEN** one offline player with a rag beside their raft in a run with no medida
- **WHEN** they open its jobs
- **THEN** there is no rag among them, and the raft leaves with no hole

#### Scenario: Whoever comes in halfway
- **GIVEN** a host at sea with the hole open
- **WHEN** a friend joins the crossing
- **THEN** they see it open where it is and can plug it
