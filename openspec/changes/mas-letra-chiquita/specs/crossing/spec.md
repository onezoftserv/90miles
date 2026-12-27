## ADDED Requirements

### Requirement: The sea that slides
On a crossing by a heading with `corriente` the sea SHALL push the vessel to one side from the first second to the last: 0.5 tiles/s (data), to the left or to the right by the dice of that crossing, the same side all the way. The push adds to what the paddles do, so that alone one goes at 1 tile/s against it and at 2 with it; it takes the place of the way back to the line when nobody paddles; and it stops for nothing, not for a blow, a mat, a rider tied down or one in the water. It is not the Stream: it carries nobody past the island, and no navigator, chart or instrument holds it off.

On that side the sea SHALL be seen breaking, 7 tiles from the line, the whole way. While the vessel's middle is within 1 tile of its limit there, an intact vessel SHALL lose 2 of strength a second (data), times what its route takes from a rock. It is taken as a leak's is: no rope takes part of it and no level of Experiencia eases it. From 3 tiles off the line on that side the row SHALL say that the breakers are there and the way out. It is a danger's call ("A danger's call comes first") that never counts as the newest: it has the row only while no other called danger lands sooner than the push alone would take the vessel to them, and it goes once the vessel is nearer the line than that. While a cutter is called, sweeps or chases from the other side, the breakers SHALL be called only from within 1 tile of the limit: its dark is 4 tiles off the line, and the row never calls anybody out of the dark it sent them to. From the first second of the crossing its riders' row SHALL say to which side the sea takes them and what to do, for 6 s, while the heading is on the notice row; the cutter's opening warning comes after it and has its own 6 s.

Whatever asks where the vessel will be SHALL count the push as it counts the current elsewhere, in real seconds also under a set sail: what lies on the course, the rock that is heard, the calls of the man who knows ("The man who knows calls the rocks"). The way named round a rock SHALL not be the one that ends within 1 tile of the limit on that side while the other is free. A neighbour, the other balseros' raft and what passes far off ("Things that float by") SHALL pass on the other side; the pieces to pick up keep their lanes, and the cutter the side its plan gave it. A vessel that breaks is pushed no more and scrapes no more, and goes back toward the line as on any other sea, until it floats again. With exactly 1 player, offline, the same: a few strokes in every ten seconds hold the line, and whoever wants both hands free goes over to the other side first.

#### Scenario: Solo, let go
- **GIVEN** a 1-player raft crossing by `corriente` that slides to the right, with the raft on the line
- **WHEN** the player does nothing for 12 s
- **THEN** the row calls the breakers and to paddle left from second 6, the raft is 6 tiles to the right of the line at second 12, and it has lost 4 of strength

#### Scenario: Solo, against it and with it
- **GIVEN** the same crossing with the raft on the line
- **WHEN** the player holds the left paddle for 3 s, and in another the right one for 2 s
- **THEN** the raft is 3 tiles to the left, and in the other 4 to the right

#### Scenario: Solo, hands free
- **GIVEN** the same crossing with the raft 5 tiles to the left of the line
- **WHEN** the cutter is called and the player ties down for 14 s
- **THEN** the raft is 2 tiles to the right when they get up, and has not touched the breakers

#### Scenario: Solo, a rock on the way
- **GIVEN** the same crossing with the raft on the line, and a rock 4 s away in the lane 3 tiles to the right
- **WHEN** nobody paddles
- **THEN** the row calls it, because in 4 s the raft will be under it, and names the left

#### Scenario: Solo, the dark on the breakers' side
- **GIVEN** a 1-player crossing by `corriente` that slides to the right, and the cutter on the left
- **WHEN** the player paddles to 4 tiles right of the line as the light sweeps
- **THEN** the row does not call the breakers, the light goes by without seeing the raft, and as it has gone they are called

#### Scenario: Four aboard
- **GIVEN** a party of four on a crossing by `corriente`
- **WHEN** one of them paddles against it for a third of the time
- **THEN** the raft stays about the line, and the other three have their hands free

#### Scenario: Solo, it is no Stream
- **GIVEN** one offline player with a compass and charts on a crossing by `corriente`
- **WHEN** they do not paddle
- **THEN** the raft goes to the side all the same, the drift gauge does not move, and they land on the island they were bound for

### Requirement: Through the fog
A crossing by a heading with `neblina` SHALL begin in fog: as the party launches the sky takes that weather with no warning, for its 120 s, in the place of whatever it had, a squall that was warned or blowing included; and neither the hour nor the pressure brings another before those seconds are over. A crossing already under way without that print keeps its own plan; a squall of its own hits it as planned and does not touch the sky while those seconds last. It is everybody's sky, so it falls as well on whoever stays ashore, and what is left of it on the next beach. The crossing SHALL have no swell, no squall and no waterspout. All that is true of fog at sea holds: no shark comes by chance, the blood of a fish still brings one, and a cutter that a report sent sees nobody ("Sharks in the fog", "The cutter in the fog").

On that crossing whatever comes down the sea SHALL come into view and be called late. In the place of fog's 8 tiles, the clear round is 5 for one who launched alone and 4 when two or more did (data), for a rider in the water too; and a rock or debris on the course is called as it comes into that round, 2.3 s and 1.8 s before it lands. Nothing comes down any faster than on another sea. There is no wind in that fog: a set sail gives nothing there ("Tarp sail"), and says so once. Nothing passes far off ("Things that float by"); the pieces to pick up come as they were rolled, and are seen as late as a rock. The other balseros' raft goes by unseen: its line comes, and it is hailed by ear.

Instead, every rock SHALL be heard ("What to dodge is heard coming" of `audio`), and the row of every rider SHALL say it from 5 s before it lands, whether it would hit or not: to the left or to the right of the vessel's middle, ahead when it is within a tile of it, and then to start for one side, and on both sides when two that land within 1.5 s of each other are one on each. The words follow the vessel as it moves, and for a rider in the water the side is from where they swim. Of several rocks, the one that lands first has the sound and the row; of two that land within 1.5 s of each other, if either is ahead that is what the row says. They come after every danger's call and before everything else, and go when the rock is called or has gone by. Sticks make no noise. From the first second its riders' row SHALL say, for 6 s, that the rocks are heard first and seen after, or, when two or more launched, that they are heard first and that somebody should stand at the bow; the Stream's page comes after it, and both wait while a rock that is heard has the row, as they do for a danger. The riders do not say the weather's own line about the fog as that crossing opens. The man who knows calls as he always does. With exactly 1 player, offline, the same, with the wider round; nobody has to stand at the bow.

#### Scenario: Solo, heard and then seen
- **GIVEN** a 1-player raft crossing by `neblina` with the raft on the line and a rock in the lane 1 tile to the right, due at second 40
- **WHEN** seconds 35, 36 and 38 come
- **THEN** at 35 the row says "Suena a piedra, por alante. Ve cogiendo pa' un lao.", at 36 nothing of the rock is seen yet, and by 38 it is in view and the row says "¡Piedra al frente! ¡Vete pa' la izquierda y rema!"

#### Scenario: Solo, one that goes by
- **GIVEN** the same crossing and a rock 4 tiles to the left of the line
- **WHEN** it comes down
- **THEN** the row says "Suena a piedra, por la izquierda." until it has gone by, and calls nothing

#### Scenario: Solo, the reef line
- **GIVEN** the same crossing at its end, with the raft in the lane of the gap between two rocks
- **WHEN** they are 5 s away
- **THEN** the row says "Suena a piedra por los dos lados." until they have gone by, calls neither, and nothing hits the raft

#### Scenario: Two aboard, one at the bow
- **GIVEN** a host and a client on a raft crossing by `neblina`, one of them the lookout
- **WHEN** debris comes down on the course
- **THEN** both rows call it 2.8 s before it lands, and without a lookout 1.8 s before

#### Scenario: Solo, a squall that was on its way
- **GIVEN** one offline player who leaves by `neblina` with a squall warned for 30 s later
- **WHEN** the crossing runs
- **THEN** no squall comes, and nothing says that one stayed away or that a cutter stayed in port

#### Scenario: Solo, a sail in the fog
- **GIVEN** one offline player who leaves by `neblina` on a raft with its tarp sail set
- **WHEN** 10 s go by
- **THEN** the crossing is 10 s old and not 12.5, and the row has said once that there is no wind

#### Scenario: Somebody stayed ashore
- **GIVEN** a party of two, one of whom launches by `neblina` while the other stays on the beach
- **WHEN** the raft is at sea
- **THEN** the one ashore is in the ordinary fog, with 8 tiles of clear ground, and the one at sea has 5

### Requirement: With a squall
A crossing by a heading with `turbonada` SHALL have a squall: it is warned as the party launches and hits 40 s later (data), or as much sooner as it takes for the blow to be over 6 s before the reef line of the shortest crossing that route can give there, never before second 10. A tow or an outboard that shortens the crossing counts, because the squall keeps its own time. It is the sky's squall and everybody's, with all that a squall is at sea and ashore: its calls, the lashing, the hit, the blow, the waterspout it may bring, the patrol in port. When one is warned already and would hit later than that, it is brought forward to that second; when one would hit sooner, or is blowing, it is left as it is and is the print's.

As the blow ends, every living rider aboard SHALL catch rain: 3 cups when they launched alone, 2 each when two or more did (data, `rain_cup`). What fits goes into what they carry and the rest they drink there and then, 25 of thirst a cup. The row SHALL say so, and how many they have, for 6 s, and waits while a danger has it. It happens once a crossing. Whoever is in the water at that moment, or has no vessel afloat, gets none, and their row says why. With exactly 1 player, offline, the same.

#### Scenario: Solo, three cups
- **GIVEN** one offline player who leaves island 3 by `turbonada` with room in what they carry
- **WHEN** they tie down before second 40 and the squall blows over
- **THEN** the raft has taken the squall's hit, they carry three cups of rain more, and the row says "¡A llenar, que la quitan! Tres vasos de agua."

#### Scenario: Solo, no room
- **GIVEN** the same crossing and a player with no room for anything
- **WHEN** the squall blows over
- **THEN** they drink it all, their thirst rises by 75 or to its top, and the row says "¡A llenar, que la quitan! No cupo na': te la tomaste."

#### Scenario: Solo, a short crossing
- **GIVEN** a crossing by `turbonada` that lasts 50 s
- **WHEN** it is planned
- **THEN** the squall hits soon enough to have blown over before the reef line, and at second 10 or later

#### Scenario: Solo, one that was already coming
- **GIVEN** one offline player who leaves by `turbonada` with a squall warned for 15 s later
- **WHEN** the crossing runs
- **THEN** it hits at second 15, there is no other, and they catch the rain of that one

#### Scenario: Solo, in the other water
- **GIVEN** one offline player who was not tied down when the squall hit, and is still in the water as the blow ends
- **WHEN** nothing is called
- **THEN** the row says "La lluvia cayó en la balsa, y tú andabas en la otra agua.", and they have no cup more

#### Scenario: Four aboard, one in the water
- **GIVEN** a party of four, one of whom fell in and has not climbed back when the blow ends
- **WHEN** the rain is caught
- **THEN** the other three have two cups each, and the one in the water none

## MODIFIED Requirements

### Requirement: The price of a heading
A crossing that leaves for a heading with a small print, on a vessel the print holds for ("The small print of a heading" of `journey`), SHALL be rolled by the host with the dice of that run, island, route and try, and have what that print says:

| Print | What the crossing has |
| --- | --- |
| `veril` | It lasts 0.75 of what it would have; and two shark passes more than its plan has left once the cutter has had its turn |
| `bajo` | It lasts 1.25 times what it would have, never past 130 s; no shark passes, not even for a landed fish's blood; and two sargassum mats more, each in the place of a debris, or else of a plain piece, 12 s from any other where they can be |
| `lancha` | The cutter, as after a report; and from the start to the reef line no rock, no debris, no mat and nothing afloat to pick up or to meet: no piece, bottle, bale or encounter |
| `crucero` | Every plain piece twice, the twin at the same moment on the other side of the raft; and every plain debris twice, the twin three lanes from it, toward the raft's line and past it (to either side for one on the line), so the two are a wall with one way round |
| `vecina` | The other balseros' raft, for certain, in the place of a plain piece |
| `corriente` | It lasts 0.75 of what it would have, never under 30 s; and the sea takes the vessel to one side all the way ("The sea that slides") |
| `neblina` | Fog from the first second; no swell, no squall and no waterspout; and what comes down the sea is seen late ("Through the fog") |
| `turbonada` | A squall 40 s out, and rain to take along once it has blown over ("With a squall") |
| `avioneta`, `visita` | Nothing: what they say is of the island ahead ("What a heading says of the island" of `journey`) |
| `novedad` | Nothing else |

*Plain* means what the paced beats bring: not a bottle, a bale, an encounter, a mat, a waterspout or the reef line.

The length SHALL be changed last of all that gives it, after the ramp's seconds and today's cap, and before the plan is rolled: by `veril`, `bajo` and `corriente` the same dice make another sea, whole and paced for its own length. The others leave the length as it was. `neblina` and `turbonada` change the sky before the roll reads it, and the roll does with that sky what it does with any fog and any squall that was on its way. All others leave the roll as it was, and what they do not name stays as it was rolled. What `neblina` takes away SHALL go as soon as the plan is rolled, so that nobody is told of a squall that is not coming. Everything else but the length and the sky SHALL be done in one pass after the tow, the outboard, the bottle, the bale and the cutter have had their turn, and before the Strait, the tiger and a neighbour. What is added SHALL keep out of the cutter's window and a squall's blow. An added shark SHALL take a free time of the plan; where there is none, the place of a plain piece, or else of a debris, or else of a rock, 8 s from any other pass; and only where nothing gives that, closer. So the print holds with four aboard as with one. The pairs of `crucero`, the empty water of `lancha` and the lengths of `veril` and `bajo` are what the pacing and the ramp make way for ("Crossing pacing", "The ramp at sea"). The numbers in the table are data. With exactly 1 player, offline, the same.

#### Scenario: Solo, along the drop-off
- **GIVEN** one offline player whose raft crossing out of island 3 would last 80 s with no shark
- **WHEN** they leave by a heading with `veril`
- **THEN** it lasts 60 s, two fins are warned and pass on the way, one at a time, and each can be shooed as any other

#### Scenario: Solo, along the drop-off under the norte
- **GIVEN** one offline player who leaves island 4 after so long ashore that its raft crossing would last the 120 s of the cap
- **WHEN** they leave by a heading with `veril`
- **THEN** it lasts 90 s

#### Scenario: Solo, over the shoals
- **GIVEN** one offline player whose raft crossing out of island 4 would last 100 s with a shark
- **WHEN** they leave by a heading with `bajo` and land a fish on the way
- **THEN** it lasts 125 s, no fin ever shows, and at least two mats drift down on them

#### Scenario: Solo, where the cutter patrols
- **GIVEN** one offline player who leaves island 3 by a heading with `lancha`, with no squall warned
- **WHEN** the crossing runs
- **THEN** the cutter comes, nothing else floats and no rock breaks the water before the reef line, a shark or a swell may still come, and tying down before the light keeps the raft from being seen as always

#### Scenario: Solo, behind the cruise ship
- **GIVEN** one offline player whose crossing would bring five plain pieces, two debris (in lanes 3 and 0) and a bale
- **WHEN** they leave by a heading with `crucero`
- **THEN** it brings ten pieces, each two with one on either side, one bale, and four debris: one pair in lanes 3 and 0, the other in lane 0 and lane 3 or -3

#### Scenario: Solo, with the current
- **GIVEN** one offline player whose raft crossing out of island 2 would last 80 s
- **WHEN** they leave by a heading with `corriente`
- **THEN** it lasts 60 s, the cutter keeps its watch as on every crossing out of that island, and the raft goes to one side unless they paddle

#### Scenario: Solo, through the fog and out of it
- **GIVEN** the same run played twice up to island 3, with no tow, no outboard, no report and no bale, once with `neblina` on the heading taken and once with the prints held off, both leaving in fog
- **WHEN** the two crossings are compared
- **THEN** they have the same length, and the same rocks, debris and pieces at the same times and in the same lanes, and the first has no swell, no squall and no waterspout

#### Scenario: Four aboard
- **GIVEN** a party of four whose plan has no free time left
- **WHEN** they leave by a heading with `veril`
- **THEN** two plain pieces of the plan are sharks instead, and nothing comes closer to another than the pacing allows

#### Scenario: Solo, nothing to report
- **GIVEN** the same run played twice up to island 3, once with `novedad` on the heading taken and once with the prints held off
- **WHEN** the two crossings are compared
- **THEN** they are the same beat by beat

### Requirement: What was read is what comes
No print SHALL ever be untrue of the crossing it was read for. If a squall was warned and keeps the cutter in port, a crossing by `lancha` still has its empty water, and the riders are told as always that the cutter stayed in; a second cutter SHALL not come when a report had already brought one, nor a second raft of the other balseros when one was dealt. If the crossing begins in fog, `veril` still brings its sharks. A tow cuts the crossing it is given, and the print then holds for what is left. A neighbour clears its own stretch after the print has had its turn, and that is the one thing that may take something back. What the sea or a report brings besides SHALL not be hidden or taken away by any print but two. `neblina` says that the sea is calm, and so takes away the swell, the waterspout and the squall, also one that was already warned; a cutter that a report sends comes in that fog too, and finds nobody. `turbonada` brings its squall even when the party leaves in fog, which goes as it hits, and that squall may keep in port a cutter that a report was going to bring. With exactly 1 player, offline, the same.

#### Scenario: Solo, every print kept
- **GIVEN** each of the nine prints about the sea, on 400 crossings leaving each island it is dealt on, with 1 rider and with 4, in calm, with a squall warned, in fog and after the norte's three levels
- **WHEN** the plan is read as the print's pass leaves it
- **THEN** it holds what the table says, every time

#### Scenario: Solo, the cutter in port
- **GIVEN** one offline player who leaves island 4 by a heading with `lancha`, with a squall warned that takes the cutter's time
- **WHEN** the crossing runs
- **THEN** a line says that the cutter stayed in port, and neither rock nor debris nor anything to pick up comes before the reef line

#### Scenario: Solo, reported and sold
- **GIVEN** one offline player whose fire on the cliff was seen, and who leaves by a heading with `lancha`
- **WHEN** the crossing runs
- **THEN** one cutter comes

### Requirement: Paddling
A shared vessel SHALL have a paddle point on its west edge and one on its east edge; a board has one on each side. A rider aboard who holds interact on one moves the vessel toward that side at 1.5 tiles/s, or 2.25 with two or more riders on that side; the two sides' speeds subtract. With nobody paddling, the vessel drifts back toward the line at 0.5 tiles/s, or, once the coast of the last crossing has come up, toward the lane of the light it is making for ("Three lights on the coast"). By a heading with `corriente` it goes instead where the sea takes it, paddled or not ("The sea that slides"). It stays within 6 tiles of the line. The host applies it. A solo rider paddles alone.

#### Scenario: Solo paddles off the line and drifts back
- **GIVEN** a 1-player raft crossing with the raft on the line
- **WHEN** the player holds interact on the east paddle for 2 s, then lets go for 2 s
- **THEN** the raft is 3 tiles east of the line when they let go, and 2 tiles east 2 s later

#### Scenario: Two paddlers on one side
- **GIVEN** a 2-player raft crossing with the raft on the line
- **WHEN** both riders hold interact on the west paddle for 2 s
- **THEN** the raft is 4.5 tiles west of the line

#### Scenario: Paddles on both sides cancel
- **GIVEN** a 2-player raft crossing with the raft on the line
- **WHEN** one rider holds the west paddle and the other the east paddle for 2 s
- **THEN** the raft is still on the line

#### Scenario: Solo paddles to the limit
- **GIVEN** a 1-player raft crossing with the raft on the line
- **WHEN** the player holds the east paddle for 5 s
- **THEN** the raft is 6 tiles east of the line

#### Scenario: A client paddles
- **GIVEN** a 2-player raft crossing whose client rides aboard
- **WHEN** the client holds the east paddle for 2 s
- **THEN** the host moves the raft 3 tiles east of the line and the client's screen shows it there

#### Scenario: The row of boards paddles as one
- **GIVEN** 2 riders on a board route, their boards on the line
- **WHEN** the first rider holds their board's east paddle for 2 s
- **THEN** both boards are 3 tiles east of the line, still 3 tiles apart

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it, 1.5 s when the raft's lamp has) until it lands or it would no longer hit: "¡Piedra al frente! ¡Vete pa' la derecha y rema!" ("Rock ahead! Go to the right side and paddle!"), and "¡Palos al frente!" for debris, naming the side to go to for the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. The side named SHALL stay the one named, unless it no longer fits inside those limits or the other way has become shorter by 2 tiles. By a heading with `neblina` it is called as it comes into view there ("Through the fog"); by one with `corriente` what is on the course, and the way round it, are reckoned with the push and the breakers ("The sea that slides"). It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time; its other ways are a joke with no lesson. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock a tile west
- **GIVEN** one offline rider on a raft with a rock one tile west of its course at 20 s
- **WHEN** the crossing reaches 15 s
- **THEN** the row reads "¡Piedra al frente! ¡Vete pa' la derecha y rema!", and it leaves once the raft is far enough east that the current will not bring it back in time

#### Scenario: Solo, drifting back over the middle
- **GIVEN** one offline rider told to go right round a rock dead ahead
- **WHEN** they let go of the paddle and the current takes the raft a little left of the rock's middle
- **THEN** the row still says right

#### Scenario: Solo, it goes by
- **GIVEN** one offline rider and a rock that passes a tile clear of the raft
- **WHEN** it crosses the sea
- **THEN** the row says nothing of it

#### Scenario: The reef line
- **GIVEN** two rocks at the same time, one just east of the course and one farther west
- **WHEN** they are called
- **THEN** the way named clears both

#### Scenario: Solo, it hit
- **GIVEN** one offline rider who did not paddle
- **WHEN** the rock lands
- **THEN** the row says a rock hit and that the next one is dodged by paddling

### Requirement: The lookout's earlier warnings
While there is a lookout, the whole party SHALL be warned of each rolled beat 2 s sooner (`vigia_lead_s`), and 1 s sooner on a crossing by a heading with `neblina` (data), where the mark of a rock or debris shows in its lane at the edge of the clear round, over the fog, and not at the sea's:
- a shark pass's fin, its shark and its shoo point show 7 s before the strike instead of 5, and the fin's line shows from then;
- a rock or debris is called 2 s before it shows at the sea's north edge: a mark at that edge in its lane until the hazard itself is on the sea, and, when it is on the vessel's course, its call that much sooner ("What lies on the course is called");
- the squall's two lines show 2 s sooner (32 s and 12 s before its hit).
When a lookout takes the watch their warning line reads "Vigía en la proa: se ve más lejos." for its usual time, unless a warning is on it, and everybody else's says who it is ("Yadira de vigía en la proa: se ve más lejos."). Flotsam is never called early. A beat that was called early stays called if the watch then ends. The host decides which beats were called early and sends them with the crossing's state, so every peer shows the same marks and lines. Hits, lanes, timings of the beats themselves and every other crossing rule are unchanged, and with no lookout every warning comes at its usual time, but for what the raft's lamp shows by night ("The raft's lamp at sea"). The lines are data in `crossing_text.tres`.

With exactly 1 player the one rider's watch gives the same.

#### Scenario: A rock called early
- **GIVEN** a raft crossing with a lookout and a rock due on the line at 20 s
- **WHEN** the crossing reaches 13 s
- **THEN** a mark shows at the north edge in the rock's lane and the warning line reads "¡Piedra al frente!" and the way to paddle, and at 15 s the rock itself shows and the mark goes

#### Scenario: The squall's lines
- **GIVEN** a raft crossing with a lookout and a squall's hit at 40 s
- **WHEN** the crossing reaches 8 s, and then 28 s
- **THEN** the far line shows, and then the near line

#### Scenario: Both peers
- **GIVEN** a host and a client on a raft, the client's rider the lookout, and a shark pass 9 s away
- **WHEN** the fin shows
- **THEN** it shows on both peers more than 5.5 s before the strike, and both hold that it was seen early

#### Scenario: No lookout
- **GIVEN** a 1-player raft crossing with the rider at their starting spot and a shark pass at 20 s
- **WHEN** the crossing reaches 14.8 s, and then 15.1 s
- **THEN** no fin shows, and then it shows

#### Scenario: Solo on watch
- **GIVEN** a 1-player raft crossing with the rider the lookout and a shark pass at 20 s
- **WHEN** the crossing reaches 12.9 s, and then 13.1 s
- **THEN** no fin shows, and then it shows

#### Scenario: Who is at the bow
- **GIVEN** a host and a client on a raft, and the host's rider, Yuni, at the bow
- **WHEN** Yuni has the watch
- **THEN** the client reads "Yuni de vigía en la proa: se ve más lejos." and Yuni "Vigía en la proa: se ve más lejos."
