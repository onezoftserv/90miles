## ADDED Requirements

### Requirement: Three lights on the coast
On the run's last crossing, when its plan holds the Strait's last cutter pass (so not with the Miami fisherman, and not on any other crossing), the coast SHALL come up on every rider's screen 22 s before the reef line, or as soon after that as the cutter's searchlight has gone. In place of the true shore's lights ("False lights") three SHALL stand on it, over the lanes 4 tiles left of the line, on the line and 4 tiles right of it: the three places the run's number deals (`endings-progression`, "A place behind the beach"). They SHALL burn steady, the same for every player whatever their Ánimo, each place's a group of its own, told apart by the number and the spacing of its lights and never by colour or blinking. The coast and the lights SHALL be drawn where no panel of the HUD covers them, by night as well as by day, and look as `docs/v2/art/tres-luces.md` shows: a low dark coast, and on it each place's lamps as its own picture has them ashore. Nothing floats by while they show ("Things that float by"), and a set sail gives nothing until the choice is settled ("Tarp sail").

A mark SHALL sit under the light the vessel is making for, with that light's words under it; the HUD's strip and row stand lower to leave them room while the coast is up. It begins under the one ahead, wherever the vessel is, and only the paddles move it: under a side's light when they push the vessel outward with 2 tiles or more off the line on that side, and back under the one ahead when it is less than 2 tiles off. A paddle held since before the coast came up, by whoever was hiding from the light, moves the vessel as always and the mark only once it has been let go and taken again. With nobody paddling the vessel drifts to the lane of the light with the mark, so whoever has steered for one may let go, and whoever touches nothing goes straight on. Who is aboard, tied down or in the water, and whether the vessel is whole, changes nothing of this.

Eight seconds before the reef line the host SHALL settle it, once: the light with the mark is the one, the other two go out, and the reef line's two rocks stand on their own lanes plus that light's, so its gap is in front of the light as it would have been in front of the line. The first vessel of the party to settle with somebody of hers alive sets the run's place; from that moment any other that has not settled SHALL show that place's light alone, ahead, with nothing to choose.

The row SHALL leave the cutter's last words their first 3 s (none after a chase, when there is less time), then say the three hints, left, ahead and right, for 8 s, then that you may paddle for the one you like and that ahead gets you there too, until it is settled, and then that the other two went out. The settling cuts whatever is being said, and a danger's call comes before any of it. A vessel with one light says once that this is where its people went, and nothing else of this. A light whose place this peer's player has landed at (their own profile) SHALL be called by its short name instead of its hint: it is drawing only and changes nothing. Swimmers see the lights and get no word about paddling; for the first 10 s after the coast comes up the sea SHALL take no energy and no health from whoever is in it, so the time the lights add drowns nobody.

No light costs more than another: no time, no wear, no other beat. The seconds, the lanes and the 2 tiles are data. With exactly 1 player, offline, all of it is the same: they paddle alone, and reach either side in time.

#### Scenario: Solo, the smell of coffee
- **GIVEN** one offline player on the last crossing's raft whose number deals the marina to the left, the dog beach ahead and the coffee window to the right, and who has never landed
- **WHEN** the coast comes up, they hold the east paddle for 3 s and let go to bail
- **THEN** the row named masts, barking and coffee, the mark went under the right-hand light when the raft was 2 tiles east, the raft waits at that light's lane, and they land at the coffee window

#### Scenario: Solo, hands off
- **GIVEN** the same player, who hid from the searchlight 4 tiles to the west and still holds the west paddle when the coast comes up
- **WHEN** they let go of it and touch no other until the choice is settled
- **THEN** the mark was under the middle light all along, the raft drifted back toward the line and they land at the dog beach

#### Scenario: Solo, out of the shadow
- **GIVEN** the same player at the same place, with their hands free
- **WHEN** they take the east paddle for one second and let go
- **THEN** the mark stays under the middle light and they land at the dog beach; and if they take the west one instead, the mark goes at once under the left-hand light and they land at the marina

#### Scenario: Solo, the other two go out
- **GIVEN** a raft 5 tiles east with the mark under the right-hand light
- **WHEN** eight seconds are left before the reef line
- **THEN** the left-hand and the middle light go out, the row says so, and paddling from then on moves the raft but not the place

#### Scenario: Solo, the gap comes too
- **GIVEN** a reef line rolled with its gap at lane 1, and a raft that chose the right-hand light
- **WHEN** the reef comes with the raft left to itself since the choice
- **THEN** the two rocks pass on lanes 0 and 10, the raft waits at lane 4 between them, and nothing hits it

#### Scenario: Solo, an old friend
- **GIVEN** one offline player who has landed at the marina once
- **WHEN** the coast comes up with the marina to the left
- **THEN** that light is called "la marina" and the other two by their hints

#### Scenario: One each way
- **GIVEN** a party of two, one paddling west and the other east from the moment the coast comes up until the choice is settled
- **WHEN** it is settled with the raft on the line, and in another run with the raft still 4 tiles west where it hid
- **THEN** in both they go straight on, because nothing pushed the raft outward

#### Scenario: Solo, swimming in
- **GIVEN** one offline player whose raft broke before the lights, holding on to a tube with 15 energy
- **WHEN** the coast comes up
- **THEN** they see the three lights, nothing tells them to paddle, they lose no energy for 10 s, and they land at the one ahead

#### Scenario: The second raft
- **GIVEN** a party of three on two rafts, the first of which settles on the golf course while the second has its three lights up and is making for the coffee window
- **WHEN** that happens
- **THEN** the second sees the golf course's light alone, ahead, the row says that is where its people went, and the ending is at the golf course for all three

#### Scenario: Solo, towed
- **GIVEN** one offline player with the fisherman in their plan
- **WHEN** he lets go of the line
- **THEN** no lights are chosen between, the crossing lasts what it lasted before, and they land at the place dealt ahead

## MODIFIED Requirements

### Requirement: The Strait
The host SHALL build the final crossing's plan as the Strait: a last stretch put in before the reef line, which stays last; a squall when the sky brought none and its warning fits; at least two shark passes; the cutter's last pass in the last stretch; and, put in when all of that has its place, 10 s before the reef line for the three lights ("Three lights on the coast"), which move the reef line and the end and nothing else, so every other beat stands where it would without them. The HUD SHALL open the final crossing with a line naming what comes. A squall the crossing rolled SHALL keep its own time and its warning's, wherever a tow or the motor left the reef line: the sky brings it, and the last stretch moves the reef line and not the sky. Every other crossing SHALL be left as rolled.

#### Scenario: A lone balsero answers every beat
- **GIVEN** one offline player on the final crossing's raft
- **WHEN** they tie down for the squall and the cutter's sweep and shoo each fin
- **THEN** the crossing ends with the raft whole, nobody caught, and the party lands

#### Scenario: The Strait's plan
- **GIVEN** a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 160 s, holds a squall, two shark passes and the cutter's last pass, and its reef line comes last, at 156 s, with no beat in the 10 s added before it

#### Scenario: Solo, towed into the Strait under a squall
- **GIVEN** exactly one offline player on the final crossing with a squall rolled for 62 s, and a tow that cut the crossing to 48 s
- **WHEN** the host builds the Strait
- **THEN** the crossing lasts 88 s and the squall still comes at 62 s, 60 s after its warning, not at 92 s

### Requirement: False lights
On the run's last crossing, and on no other, lights SHALL show on the horizon from 55 % of the crossing's length (data). That length, here and below, SHALL be counted without the time of the three lights, so these begin and go out when they always did. The true shore's lights stand on the line the vessel sails, burn steady, are shown to every rider and stay until the coast comes up with its three lights ("Three lights on the coast"), or until the crossing ends where there are none. From 55 % to 85 % of the length, false lights stand 5 tiles off the line on one side, dealt from the run's seed and the crossing's number (about as many runs east as west) and the same on every peer, and flicker; each peer SHALL draw them only while its own player is alive and has Ánimo of 80 or more or is seeing things. A course mark sits under the lights that peer's player trusts: under the false ones while they are drawn, else under the true ones. With "Reducir destellos" on the false lights do not flicker: one of them is out and another one each second, so they are still told from the true ones. All of it SHALL stand where no window of the HUD is, wherever the vessel sits on its way, with a low line of land behind the true lights and none behind the false ones. The lights are drawing only and nothing about them is sent.

The false lights SHALL NOT move the vessel. While they are out there and a shared vessel sits 2 tiles or more off the line on their side, the host SHALL run the crossing's clock at 60 % of its pace, and at its usual pace again as soon as the vessel is nearer the line than that. The other side, the time outside the window, swimmers and boards cost nothing. After 6 s off course in a row every rider reads one line, on the crossing's own line row, saying the lights are not getting closer; it goes when the vessel steers back.

Solo: with exactly 1 player the rule is the same. A lone rider who holds the line loses nothing, and the line after 6 s stands in for the teammate who would have said it.

#### Scenario: Only the last crossing
- **GIVEN** a crossing that is not the run's last
- **WHEN** it runs to 70 % with the vessel 3 tiles east of the line
- **THEN** no lights show and its clock ran at its usual pace

#### Scenario: Two riders, two horizons
- **GIVEN** the last crossing at 60 %, one rider with Ánimo 100 and one with Ánimo 60
- **WHEN** each looks at the horizon on their own peer
- **THEN** the first sees the steady lights ahead and flickering ones to one side, with the course mark under the flickering ones; the second sees only the steady lights, with the mark under them

#### Scenario: Following them costs time until someone steers back
- **GIVEN** the last crossing inside the window, the false lights to the east
- **WHEN** the vessel sits 2 tiles east of the line for 10 s, then 1.5 tiles east for 5 s
- **THEN** the clock advanced 6 s in the first 10 and every rider read the line; in the next 5 it advanced 5 s and the line was gone

#### Scenario: One offline player holds the course
- **GIVEN** one offline player with Ánimo 100 on the last crossing, who never leaves the line
- **WHEN** the crossing runs
- **THEN** they saw both sets of lights, and the crossing ended at its plan's length

#### Scenario: The false lights go out before the landing
- **GIVEN** a last crossing of 160 s, at 140 s
- **WHEN** any rider looks at the horizon
- **THEN** only the steady lights show, and being off the line costs nothing

#### Scenario: Solo with reduced flashes
- **GIVEN** one offline player with Ánimo 100 and "Reducir destellos" on, on the last crossing at 60 %
- **WHEN** they watch the horizon for six seconds
- **THEN** exactly one of the false lights is out at any moment, a different one each second, and the true ones are all lit

#### Scenario: Solo, nothing covers them
- **GIVEN** one offline player with Ánimo 100 on the last crossing at 57 %, with the run's HUD up
- **WHEN** the vessel sits anywhere from its furthest west to its furthest east
- **THEN** both shores, with their marks, are inside the screen and clear of every window of the HUD

#### Scenario: Either side
- **GIVEN** the last crossing of a hundred runs with 1 player, one run seed each
- **WHEN** the false lights show
- **THEN** they stand to the east in 35 to 65 of them and to the west in the others

### Requirement: The Miami fisherman on the Strait
When the run has met the Miami fisherman (any of the Strait's fisherman flags is set: `pescador_radio`, his answer on the VHF, `pescador_farol`, the buoy's lamp seen at night, `pescador_dron`, a wave the drone saw, or `pescador_concurso`, the radio contest won at El Loco's cave), the host SHALL build the final crossing's Strait with him in the last patrol's place (`docs/ISLANDS.md`, the final approach's threats: "one last patrol (or the Miami fisherman, if you met him)"):
- the cutter's last pass is not in the plan, nor the time of the three lights: whoever is towed goes where the rope goes, which is straight ahead;
- a fisherman beat stands at the start of the last stretch, where the last pass would have been called;
- he tows the vessel over the first 20 s (data) of the 30 s last stretch: the reef line and the end come 20 s sooner, and with the lights' 10 s the plan is 30 s shorter than the same Strait without him;
- the squall, the shark passes, the current and every other beat are those of the same Strait without him.

From the fisherman beat every peer's HUD SHALL show his pages in turn (his boat with no lights alongside, the line he throws; then that he lets go short of the reef, where closer in they would catch him, and that he asks nothing because his father came in '94), and the final crossing's opening SHALL name him instead of the last patrol. Every peer SHALL know him from the plan it holds; nothing more is sent. Without any of the flags the final crossing is as before, and no other crossing changes. Solo: the same with one player, whose flags are the one peer's.

#### Scenario: Solo, the fisherman takes the patrol's place
- **GIVEN** one offline player whose run set `pescador_radio`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s, holds a fisherman beat where the last stretch begins and no cutter beat, and its reef line comes last

#### Scenario: Without him, the Strait as before
- **GIVEN** the same rolled final crossing with none of the flags set
- **WHEN** the host builds the Strait
- **THEN** it lasts 160 s and holds the cutter's last pass, and no fisherman beat

#### Scenario: The drone's wave brings him
- **GIVEN** one offline player whose run set only `pescador_dron`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s and holds the fisherman's beat and no cutter beat

#### Scenario: The contest brings him
- **GIVEN** one offline player whose run set only `pescador_concurso`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s and holds the fisherman's beat and no cutter beat

#### Scenario: The rest of the Strait is the same
- **GIVEN** a rolled final crossing built as the Strait once with `pescador_farol` and once without
- **WHEN** the two plans are compared
- **THEN** they hold the same squall and shark passes at the same times before the last stretch

#### Scenario: His lines
- **GIVEN** a Strait with the fisherman's beat at 100 s
- **WHEN** the crossing has run 101 s, and then 105 s
- **THEN** the HUD shows his first page, and then his second

#### Scenario: The opening names him
- **GIVEN** the final crossing with the fisherman in its plan
- **WHEN** the crossing has run for the time of one and a half of its opening's pages
- **THEN** the opening's last page names the fisherman, not the last patrol

#### Scenario: Only the last crossing
- **GIVEN** `pescador_radio` set and a crossing that is not the run's last
- **WHEN** it is rolled
- **THEN** its plan holds no fisherman beat

### Requirement: The Gulf Stream on the final crossing
On the final crossing, every peer SHALL give a vessel with less current of its own the Strait's current, from what it already knows (the session's island keeper). The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, and the overshoot costs energy on landing. From the moment the coast comes up ("Three lights on the coast") the Stream SHALL push no more, so the time the lights take carries nobody past it. Swimmers' routes SHALL keep their own.

#### Scenario: A raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by the steered share of the Strait's current

#### Scenario: Solo, the lights' time is not the Stream's
- **GIVEN** one offline player with no compass and no Navegación, aboard a raft for the whole of a 160 s final crossing
- **WHEN** it ends
- **THEN** the raft drifted 33.5 tiles, none of them after the coast came up, and nobody lost energy to an overshoot

### Requirement: Paddling
A shared vessel SHALL have a paddle point on its west edge and one on its east edge; a board has one on each side. A rider aboard who holds interact on one moves the vessel toward that side at 1.5 tiles/s, or 2.25 with two or more riders on that side; the two sides' speeds subtract. With nobody paddling, the vessel drifts back toward the line at 0.5 tiles/s, or, once the coast of the last crossing has come up, toward the lane of the light it is making for ("Three lights on the coast"). It stays within 6 tiles of the line. The host applies it. A solo rider paddles alone.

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

### Requirement: Tarp sail
A raft fitted with a sail (a fitting whose data multiplies `VESSEL_CROSSING_PACE`; the *Vela de lona*, made of 1 tarp, 2 driftwood and 1 rope) SHALL leave with the sail set. While the sail is set, no squall is warned or blowing and no light is waiting to be chosen ("Three lights on the coast"), the crossing's clock runs at the fitting's factor (1.25), on the host and on every client, so the plan's beats come sooner and the crossing ends sooner. From the squall's warning beat (or from the start, for a squall that came with the riders) to the end of its blow the sail gives nothing. A sail still set when the squall's blow lands rips: it cannot be worked again, the fitting is removed from the raft on every peer (the crossing's result and the next island's raft have no sail) and the vessel takes the rip's hit (10) on top of the squall's. A furled sail is untouched by the blow. A raft without a sail keeps its pace and has no mast. The host decides the sail's state and sends it with the crossing's play state; a client applies only a valid state and never brings a ripped sail back.

#### Scenario: Solo crosses faster under sail
- **GIVEN** one offline rider on a raft with the sail, a 60 s plan and no squall
- **WHEN** 10 s pass
- **THEN** the crossing's clock reads 12.5 s, and the crossing ends after 48 s with the sail still among the raft's fittings

#### Scenario: A set sail rips
- **GIVEN** one offline rider tied down on a raft at 100 with the toldo and the sail, a squall warned at 10 s and hitting at 20 s
- **WHEN** the rider does nothing
- **THEN** the clock runs at 1.25 until the warning and at 1 after it; at the hit the sail is ripped, the raft's fittings are the toldo alone, and its integrity is 60
