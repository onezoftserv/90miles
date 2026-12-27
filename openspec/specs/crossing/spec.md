# crossing

## Purpose
The 60–120 s scrolling-sea scene between islands, where the run's tension peaks.

## Requirements

### Requirement: Crossing scene
A crossing SHALL be its own scene with a vertically scrolling sea, the vessel (raft, boat, car, one board per rider, turtle, swimmers), and threat spawns rolled from the route's risk profile, distance band and current weather.

#### Scenario: Crossing loads from the route
- GIVEN a route that starts a crossing
- WHEN the crossing scene loads
- THEN the sea scrolls vertically with the party's vessel, and threat spawns are rolled from that route's risk profile, its distance band and the current weather

#### Scenario: Solo board crossing
- GIVEN a 1-player run whose player starts the board route
- WHEN the crossing scene loads
- THEN it shows one board with its rider, and no second vessel

### Requirement: Vessel integrity
Rafts and boats SHALL have integrity (raft 100, repaired boat 200, almendrón 160, board 60 per rider). Squalls −30 (−45 for the almendrón), shark hit −20, rock −40. At 0, the vessel breaks: players fall in and must swim the remainder (energy permitting) or drown, unless a raft is floated again once (crossing "A broken raft floats once more"). A board that breaks drops only its own rider. (Changes docs/GAME_DESIGN.md §8.)

#### Scenario: Raft breaks
- GIVEN a raft at integrity 100
- WHEN it takes a squall (−30), a rock (−40) and a second squall (−30)
- THEN integrity is 0, the raft breaks and the players fall in

#### Scenario: Almendrón in a squall
- GIVEN an almendrón at integrity 160
- WHEN it takes a squall and then a shark hit
- THEN integrity is 160 − 45 − 20 = 95

#### Scenario: Solo board breaks
- GIVEN a 1-player run, a board at integrity 60 whose rider takes a rock (−40) and a shark hit (−20)
- WHEN integrity reaches 0
- THEN the board breaks and the rider swims the rest of the crossing

#### Scenario: A broken raft floats again once
- GIVEN a 1-player run whose raft at integrity 30 takes a rock (−40) and breaks
- WHEN the rider in the water, carrying 2 driftwood, holds interact for 4 s at the sunk deck
- THEN the raft floats at integrity 20, and a second break leaves it broken

### Requirement: Steering and current
The Gulf Stream SHALL push the vessel east at 1 tile/s on mid and far crossings (the crossings that leave an island of the mid or far distance band: islands 3, 4 and 5 of the shipped journey; "The Gulf Stream on mid and far crossings"). Any player aboard steers against it with no held station, cutting drift to 0.25 tile/s; a Maestro, a player with Navigation ≥ 2 or anyone with compass+charts aboard cancels drift. With nobody aboard, drift stays 1 tile/s. Drift is a lateral offset capped at 40 tiles and never lengthens the crossing; a crossing whose offset reached the cap is carried past the island as "Riding a current" says: every living rider loses 30 energy, the riders land on the next island the party chose, and the vessel is never beached (changes docs/GAME_DESIGN.md §8, which said it skips to a harder chain). The broken compass and the map without north (secret-cay) never count as the compass or the charts. Paddling (crossing "Paddling") moves the vessel within the sea to dodge and reach things; it never adds to, cuts or cancels the drift offset. (Changes docs/GAME_DESIGN.md §8.) Every case holds with exactly 1 player: a lone rider aboard steers, and alone in the water is carried at the whole push.

#### Scenario: No one steers
- GIVEN a mid crossing with no Maestro and no compass+charts aboard
- WHEN the Gulf Stream pushes the vessel 20 tiles east
- THEN the drift offset is 20 tiles and the crossing's length is unchanged

#### Scenario: Solo player steers weakly
- GIVEN a 1-player run whose only player is a Pescador with Navigation 0 and no compass or charts, aboard a raft on a 120 s far crossing
- WHEN the crossing runs to its end, including a squall during which the player ties down
- THEN drift was 0.25 tile/s throughout, the offset ends at 30 tiles, the crossing lasted 120 s and the party arrives at the chosen island

#### Scenario: Solo Maestro cancels drift
- GIVEN a 1-player run whose only player is a Maestro aboard a raft on a 90 s mid crossing
- WHEN the crossing ends
- THEN the drift offset is 0 tiles

#### Scenario: Offset reaches the cap
- GIVEN a 1-player run on a 120 s far crossing whose player, at energy 100, falls in at 20 s and climbs back aboard at 40 s, with nobody aboard in between
- WHEN the crossing runs to its end
- THEN the offset is 25 tiles at 40 s, reaches 40 tiles at 100 s and grows no further, the crossing still ends at 120 s, the player lands on the chosen island with 30 less energy, and the raft is not beached there

#### Scenario: The broken compass and the map do not cancel drift
- GIVEN a 1-player run whose only player is a Pescador with Navigation 0 carrying the broken compass and the map without north, aboard a raft on a 120 s far crossing
- WHEN the crossing runs to its end with the player aboard
- THEN drift was 0.25 tile/s throughout, as with no compass or charts

#### Scenario: Paddling is not drift
- **GIVEN** a 1-player run whose only player paddles a raft 6 tiles east of the line and holds it there for 20 s on a 120 s far crossing
- **WHEN** the crossing runs to its end
- **THEN** the drift offset is the same as if they had never paddled

### Requirement: Threat scripts
The scene SHALL support scripted events in order: shark pass, squall line (1 min warning), searchlight (leaving the coast, after a report by radio, and on the final crossing), tiger shark (reef only), lighthouse beam (final, if lit), Miami fisherman (final, if met).

#### Scenario: Searchlight on the first crossing
- GIVEN a coast-chain crossing at night
- WHEN the cutter's searchlight sweeps and the vessel is lit for its spot time (0.6 s, data) with an untied rider aboard
- THEN the cutter chases; players can paddle past the beam's reach or be hidden by fog to escape

### Requirement: Fall in and rescue
A player who falls in SHALL swim alongside; a teammate can pull them aboard with a 2 s interact. A player in the water within 1 tile of the vessel's edge, while the vessel is intact (integrity above 0), SHALL also be able to climb aboard alone by holding interact for 3 s, so the teammate's pull stays faster but is never required. Sharks target swimmers who are bleeding or below 20 energy.

#### Scenario: Pulled aboard
- GIVEN a player who fell in, swimming alongside the vessel
- WHEN a teammate holds interact on them for 2 s
- THEN the player is back aboard

#### Scenario: Solo player climbs back aboard
- GIVEN a 1-player run whose player fell in and is swimming within 1 tile of a raft at integrity 60
- WHEN the player holds interact on the raft's edge for 3 s
- THEN the player is back aboard and no teammate was needed

#### Scenario: Releasing early does not climb
- GIVEN a 1-player run whose player is in the water within 1 tile of a raft at integrity 60
- WHEN the player holds interact for 2 s and releases
- THEN the player is still in the water and holding again starts from 0 s

### Requirement: Arrival
On arrival, players SHALL spawn on the next island's beach scattered within the route's arrival scatter (default 0–5 tiles; board riders 10–20), the vessel beached with its remaining integrity (reusable if intact) unless the route says it is lost (the board). The next island is the journey's next one, or for an island off the journey the one its layout names (journey "Travel follows the journey"). Each rider keeps the health and energy the crossing result gives them. A raft that ends the crossing intact (not broken, integrity above 0) SHALL be beached at the next island's raft build site with that integrity less the landing's wear ("Lashing wear on arrival") and can be launched again from there (with more than one intact raft, the sturdiest is beached); a broken raft is lost and the site is empty. The host decides the arrival and every peer shows it. An island that leads to no next island ends its riders' part of the run as the run summary counts them. With exactly 1 player, the player arrives alone on the next island's first landing cell. (Changes docs/GAME_DESIGN.md §8.)

#### Scenario: Raft arrives damaged
- GIVEN a raft that ends the crossing with integrity 40
- WHEN the party arrives
- THEN the players spawn on the next island's beach within 5 tiles of each other and the raft is beached there with integrity 40 less the landing's wear

#### Scenario: A solo player lands on the coast cay
- GIVEN a 1-player run whose raft crossing from the sandbar ends with integrity 70 and the rider at health 80
- WHEN the crossing ends
- THEN the island is the coast cay, the player stands on its first landing cell with the health and energy the crossing left, the run has not ended, and a raft with integrity 40 (70 less the landing's 30) stands at the raft build site and can be launched

#### Scenario: A broken raft is lost
- GIVEN a 1-player raft crossing that ends with the raft broken and the player swimming
- WHEN the crossing ends
- THEN the player stands on the coast cay's first landing cell and the raft build site is empty

#### Scenario: A beached raft launches again
- GIVEN a solo player on the coast cay beside the beached raft at integrity 70
- WHEN they launch it
- THEN a crossing starts at integrity 70, and when it ends the journey's next island loads

#### Scenario: Solo board rider lands
- GIVEN a 1-player run whose rider ends a board crossing with the board at integrity 30
- WHEN the player arrives
- THEN the player spawns on the beach, the board is gone, and nothing is left to find

#### Scenario: Co-op board riders land apart
- GIVEN 3 riders who start the board route together
- WHEN they arrive
- THEN each lands 10–20 tiles from the others

### Requirement: Entering the crossing
When a route starts, its riders SHALL leave the island into a crossing scene on every peer, with the vessel the route names: the launched raft at its current integrity, or, for a swimmers' route, the swimmers themselves with no integrity. Players who stay keep playing the island. The host owns the crossing and every client shows the same sea, vessel, events and riders. With exactly 1 player, launching a route takes that player into the crossing.

#### Scenario: Solo launches the raft
- GIVEN a 1-player run with a built raft at integrity 100
- WHEN the player launches it
- THEN the crossing scene holds that player aboard a raft at integrity 100, and the run has not ended

#### Scenario: One crosses, one stays
- GIVEN a 2-player run where only the first player uses the binoculars
- WHEN the route starts
- THEN on both peers the first player is in the crossing as a swimmer and the second is still on the island

### Requirement: Crossing length
A crossing SHALL last a length rolled on the host from the route's crossing duration (`duration_s`), lengthened by the ramp ("The ramp at sea") and never past 120 s, and SHALL end when that time has passed whatever happened on the way. Sandbar and coast cay routes are stage 0 crossings: the raft lasts 60-90 s and binoculars-and-swim 60 s. The same holds with exactly 1 player.

#### Scenario: Crossing lasts its length
- GIVEN a raft route whose crossing duration is 75-75 s
- WHEN the crossing has run 74.9 s
- THEN it has not ended, and at 75 s it ends

#### Scenario: Solo finishes a coast crossing alone
- GIVEN a 1-player run on a 60 s raft crossing with no threat events
- WHEN the crossing runs to its end
- THEN it ends at 60 s with the player aboard and the raft at integrity 100

### Requirement: Threat plan
On entering, the host SHALL roll the crossing's plan in time order from the route's risk profile, the distance band, the weather and the number of riders: a squall line that follows a squall the sky has warned or is running, or else is rolled by the squall's chance when the crossing is long enough for its warning; a shark pass by the band's chance times the route's factors; and the paced beats of "Crossing pacing". The length, the squall, the sharks, the paced beats and what is added to them SHALL each be drawn from dice of their own, all taken from the crossing's one draw, so what one part spends moves no other. Clients receive the plan and never roll it. With exactly 1 player the plan is rolled for one rider.

#### Scenario: A squall warned on the island follows the riders
- GIVEN a squall warned 40 s before a 90 s raft crossing starts
- WHEN the crossing starts
- THEN its plan holds a squall line hitting at 40 s

#### Scenario: Same seed, same plan
- GIVEN the same route, band, weather, number of riders and seed
- WHEN the plan is rolled twice
- THEN both plans hold the same beats at the same times, in the same lanes and on the same sides

#### Scenario: A solo plan is rolled for one rider
- **GIVEN** a 1-player run launching the raft
- **WHEN** the host rolls the plan
- **THEN** the plan is the one the same seed rolls for one rider, and it reaches nobody else

#### Scenario: A squall on its way changes only the squall's part
- **GIVEN** one offline player's crossing, dealt once under a calm sky and once with a squall already warned
- **WHEN** the two plans are compared
- **THEN** both last the same and both have a shark pass or neither has

### Requirement: Raft integrity on the crossing
A raft on the crossing SHALL start at its integrity when launched (100 for a new raft) and lose 30 per squall times the route's squall factor, 20 per shark hit, 40 per rock that hits it, 5 per debris that hits it and 0.5 per second for each open leak, and gain 10 per plank lashed on, never below 0 or above the route's vessel integrity (100 for a raft, even one launched damaged). At 0 it breaks: every rider aboard or tied falls in, nobody can climb or be pulled back, and they swim the rest of the crossing. Swimmers' routes have no integrity and take no vessel hits. The same holds with exactly 1 player, who swims the rest alone. (Adds debris, leaks and planks to docs/GAME_DESIGN.md §8.)

#### Scenario: Raft hits add up
- GIVEN a raft at integrity 100
- WHEN it takes a squall and a shark hit
- THEN its integrity is 50

#### Scenario: Squall, rock, squall break the raft
- GIVEN a 2-player crossing on a raft at integrity 100, one player tied down
- WHEN it takes a squall, a rock and a squall
- THEN integrity is 0, the raft is broken and both players are in the water, the tied one included

#### Scenario: Solo raft breaks
- GIVEN a 1-player crossing on a raft at integrity 40
- WHEN it hits a rock
- THEN the raft breaks, the player is in the water and holding interact at its edge for 3 s does not bring them aboard

#### Scenario: A leak finishes a raft
- **GIVEN** a 1-player crossing on a raft at integrity 3 with one open leak
- **WHEN** 6 s pass and nobody plugs it
- **THEN** the raft broke at 6 s and the player is in the water

### Requirement: Squall line on the crossing
A squall reaching the crossing SHALL be warned 60 s ahead by weather-daynight's warning and horizon line, shown in the crossing too. When it starts (or 10 s into a crossing launched during a running squall) it hits the raft once, and on a route that a squall dumps from, it throws every rider aboard who is not tied down into the water, with no chance roll. A tied-down rider stays aboard. For 15 s after the hit the squall blows hardest on the crossing (its blow) and paddling runs at half speed. With exactly 1 player, the player ties down alone.

#### Scenario: Squall warned 60 s ahead
- GIVEN a 90 s raft crossing whose plan rolls a squall warning at 10 s and its hit at 70 s
- WHEN the crossing reaches 10 s
- THEN the squall is warned with 60 s to go and the horizon line shows

#### Scenario: Tied down stays aboard
- GIVEN a 2-player raft crossing at integrity 100 where one player is tied down and the other is not
- WHEN the squall hits
- THEN the raft is at 70, the tied player is aboard and the other is in the water

#### Scenario: Solo paddles slowly in the blow
- **GIVEN** a 1-player raft crossing on the line whose player was tied down when the squall hit at 40 s
- **WHEN** the player unties at 42 s and holds the east paddle from 43 s to 45 s
- **THEN** the raft is 1.5 tiles east of the line at 45 s, half what the same hold moves it in calm water

### Requirement: Tying down
A rider aboard an intact raft SHALL tie down by holding interact for 1 s on the raft's lashing, and untie by using it again. A tied rider cannot move, stays aboard through a squall and falls in only when the raft breaks. A client's request goes to the host as its interact intent and the host decides. With exactly 1 player, the player ties down and unties alone.

#### Scenario: Solo ties down through a squall
- GIVEN a 1-player raft crossing at integrity 100
- WHEN the player holds interact on the lashing for 1 s and the squall hits
- THEN the player is aboard and tied, and the raft is at 70

### Requirement: Falling in
A rider who falls in (thrown by a squall, by the raft breaking or by going on walking off the edge of the deck, "The deck's edge") SHALL lose 10 energy and swim alongside the vessel, and while the vessel is afloat SHALL read that they are in the water and that swimming takes their strength ("¡Al agua! Súbete, que nadando se te va la fuerza."), also when they had nothing in their hands to lose; when the sea took something, once the line that names it has gone; a break has a line of its own ("A broken raft floats once more"). While they are in the water and the vessel they fell from is afloat, every other rider aboard it SHALL read who fell in and what to do for them ("¡Yadira 'tá en el agua! Arrímate y dale la mano.") for a line's time, after the dangers and before how a swell left the reader: while a danger has the row it waits, and is told once the row is free if the friend is still in the water. Whoever held on while a swell swept a friend off the same deck reads nothing of how they held on. Of two who fall in one moment, one is named. It says the fall and never their strength. Whoever has no strength left reads the fall, their own or a friend's, and no order ("A danger called to whoever is down"). Nobody reads it in the water, on a board of their own, which cannot get close to another, of a fall they were not there for, or once the friend is out. Every second in the water costs 3 energy times the route's swim drain factor, moving or not. A swimmer at 0 energy floats and loses 10 health a second until pulled or climbed aboard, or dead. Solo rules (last stand) apply to a lone swimmer.

#### Scenario: Thrown in costs energy
- GIVEN a raft rider at energy 80 who is not tied down
- WHEN a squall throws them in and they stay in the water 5 s
- THEN their energy is 80 - 10 - 15 = 55

#### Scenario: Solo, falling with empty hands
- GIVEN a lone rider aboard with nothing in the hand
- WHEN they are thrown in
- THEN the crossing's line says "¡Al agua! Súbete, que nadando se te va la fuerza." for a line's time

#### Scenario: Solo, falling with something in the hand
- GIVEN a lone rider aboard with pliers in the hand
- WHEN they are thrown in
- THEN the line says that what they held floats, by its name, and after it "¡Al agua! Súbete, que nadando se te va la fuerza."

#### Scenario: One holds on and the other is swept
- GIVEN two riders of one raft, one tied down, and a swell about to land
- WHEN it lands and sweeps Yadira off
- THEN the one aboard reads "¡Yadira 'tá en el agua! Arrímate y dale la mano." and no joke about how they held on, and Yadira reads that she was swept

#### Scenario: A rock called as the swell lands
- GIVEN two riders of one raft, one tied down, a swell that sweeps Yadira off at 20 s and a rock on the course at 24 s
- WHEN the rock has gone by and she is still in the water
- THEN the one aboard, who read the rock's call until then, reads "¡Yadira 'tá en el agua! Arrímate y dale la mano." for a line's time

#### Scenario: Pulled out
- GIVEN a rider aboard who reads that Yadira is in the water
- WHEN she is back aboard
- THEN the line leaves the row, and no joke about how the reader held on comes after it

#### Scenario: Solo names nobody
- GIVEN one offline rider alone on a raft, tied down
- WHEN a swell lands, and later they fall in
- THEN they read how they held on, and then "¡Al agua! Súbete, que nadando se te va la fuerza."

#### Scenario: A swimmers' route pays no fall-in cost
- GIVEN a swimmers' route
- WHEN its riders start the crossing in the water
- THEN nobody pays the 10 energy, only the per-second drain

#### Scenario: Solo swimmer finishes a swim crossing
- GIVEN a 1-player run whose player starts binoculars-and-swim at energy 100 on its 60 s crossing with swim drain factor 0.4
- WHEN the crossing runs to its end
- THEN the player is alive with energy 28 and the crossing ends at 60 s

### Requirement: Rescue timing on the crossing
Pulling and climbing aboard SHALL use the interaction hold rule: a rider aboard pulls a swimmer within 1 tile by holding interact on them for 2 s, and a swimmer within 1 tile of an intact vessel's edge climbs aboard alone by holding interact on it for 3 s. Releasing early resets the hold to 0 s. Both requests are a client's interact intent, applied by the host. With exactly 1 player, climbing alone is the way back aboard.

#### Scenario: Teammate pulls in 2 s
- GIVEN a 2-player raft crossing at integrity 60 with one player in the water beside the raft
- WHEN the player aboard holds interact on them for 2 s
- THEN the swimmer is aboard

#### Scenario: Solo climbs in 3 s, not 2
- GIVEN a 1-player raft crossing at integrity 60 whose player is in the water within 1 tile of the edge
- WHEN the player holds interact on the edge for 2 s and releases, then holds it for 3 s
- THEN the player is still in the water after the first hold, and aboard after the second

#### Scenario: Client requests are applied by the host
- GIVEN a 2-player raft crossing where the client's player is aboard
- WHEN the client holds interact on the lashing for 1 s, later falls in and holds interact on the edge for 3 s
- THEN the host ties the client's player down and then brings them aboard, and the client shows both states

### Requirement: Shark pass event
A shark pass SHALL be warned 5 s before its strike by a fin circling beside the side of the vessel the pass names (crossing "Shooing the shark"). At the strike, unless the shark was shooed, it hits, in this order of choice, a swimmer who is bleeding or below 20 energy (25 health and bleeding), otherwise an intact raft (-20), otherwise nobody. The shark pass is resolved through a replaceable threat hook (`CrossingThreats`) so the creatures-ai change can put a reef shark behind it without changing the crossing. With exactly 1 player, the lone player or their raft is the only target.

#### Scenario: Shark hits the raft
- GIVEN a raft crossing at integrity 100 with nobody in the water
- WHEN a shark pass comes
- THEN the raft is at 80

#### Scenario: Shark prefers a weak swimmer
- GIVEN a 1-player raft crossing whose player is in the water at energy 15 and health 100
- WHEN a shark pass comes
- THEN the player has health 75 and is bleeding, and the raft is untouched

#### Scenario: The fin shows before the strike
- **GIVEN** a 1-player raft crossing whose plan holds a shark pass striking at 30 s on the east side
- **WHEN** the crossing reaches 25 s
- **THEN** the shark's fin circles 1 tile off the raft's east edge, and the raft is still at 100

### Requirement: Coast drift
On coast crossings (the crossings that leave an island of the coast band: a drawn island, which the sandbar and the coast cay, islands 1 and 2, and the secret cay are), the crossing SHALL record a drift offset of 0 tiles for every route with no current of its own (`current_tiles_per_s` 0: the raft, the swim, the carriers): the Gulf Stream rule of Steering and current applies only to mid and far crossings, and paddling never adds to the drift. A route that rides a current drifts by "Riding a current" on any band. The same holds with exactly 1 player.

#### Scenario: Solo coast raft has no drift
- GIVEN a 1-player raft crossing from the sandbar
- WHEN it ends
- THEN its result records a drift offset of 0 tiles

#### Scenario: Solo paddles and still records no drift
- **GIVEN** a 1-player raft crossing from the sandbar whose player paddled to 6 tiles east of the line and stayed there to the end
- **WHEN** it ends
- **THEN** its result records a drift offset of 0 tiles

### Requirement: End of the crossing
When the crossing ends, the host SHALL record a crossing result (route, vessel integrity and whether it broke, drift offset, and each rider's health, energy, whether they were aboard and whether they died) and send it to every client; the riders then leave play until arrival on the next island exists. A rider who died on the way counts as dead. With exactly 1 player, the result holds that player alone.

#### Scenario: Result carries the damaged raft
- GIVEN a 1-player raft crossing that took one squall while the player was tied down
- WHEN it ends
- THEN the result holds integrity 70, not broken, drift 0, and the player aboard and alive

### Requirement: Joining during a crossing
A peer that joins the run, or rejoins and takes back its body, while a crossing is under way SHALL show that crossing as the host has it: the same route, riders, elapsed time, rider states and vessel integrity, the vessel's lateral position, its open leaks, the flotsam already taken and the shark passes already shooed, and the crossing's later events and its end. Each rider's body is in the sea where the host has it, on sea ground, with the camera kept to the sea. The joiner rolls and replays nothing. With exactly 1 player, offline, nobody can join, and the crossing runs as before.

#### Scenario: A new player joins mid-crossing
- **GIVEN** a 2-player run whose host and client ride a raft 20 s into a 90 s crossing, the raft at integrity 70 of 100 and the client in the water
- **WHEN** a third player joins
- **THEN** the third player's screen shows that crossing at about 20 s, with the raft at 70 of 100, the host aboard and the client in the water where the host has them, and it ends there when it ends on the host

#### Scenario: A rider rejoins mid-crossing
- **GIVEN** a 2-player run whose host and client ride a raft, the client tied down
- **WHEN** the client drops and joins again 10 s later from the same install
- **THEN** the client's screen shows the crossing with their own body tied on the raft, on sea ground and with the camera kept to the sea, and the host still has them in the same slot

#### Scenario: Joining before the route's start reached the joiner
- **GIVEN** a client that connected and saw a route start before the host answered its join request
- **WHEN** the host's answer arrives
- **THEN** the client shows one crossing for that route, not two

#### Scenario: Solo crossing unchanged
- **GIVEN** a 1-player run, offline, whose player launches the raft
- **WHEN** the crossing runs to its end
- **THEN** it plays and ends as before, and nothing is sent to anyone

#### Scenario: A joiner sees the raft off the line with a leak
- **GIVEN** a 2-player raft crossing 40 s in, the raft 3 tiles east of the line with one open leak, a coconut already taken and the shark pass already shooed
- **WHEN** a third player joins
- **THEN** the joiner's screen shows the raft 3 tiles east of the line with that leak open, does not show the coconut or the shark, and the raft keeps losing 0.5 a second there as on the host

### Requirement: Crossing messages reach only peers that have the crossing
The host SHALL send a crossing's plan, rider states and result only to peers that have that crossing: those in the run when it started, and each joiner once that joiner has been told of it. No peer receives a message for a crossing it does not have. With exactly 1 player, offline, there is no peer and nothing is sent.

#### Scenario: A peer still joining gets no crossing messages
- **GIVEN** a crossing under way and a client that has connected but whose join request the host has not answered yet
- **WHEN** the host sends the crossing's rider states
- **THEN** that client receives none, and it logs no error about a missing crossing

### Requirement: Per-rider boards
On a board route each rider SHALL ride their own board, which starts at the route's vessel integrity (60). Nobody shares a board or stands on another rider's. A board has no lashing, so its rider cannot tie down. A squall hits every intact board (−30 times the route's squall factor) and throws every board rider who is aboard into the water. At 0 a board breaks: only its own rider falls in and swims the rest. With exactly 1 player there is one board. (Adds to docs/GAME_DESIGN.md §8.)

#### Scenario: Solo rider on one board
- **GIVEN** a 1-player run whose player starts a board route
- **WHEN** the crossing starts
- **THEN** the player is aboard one board at integrity 60, and there is no other vessel and no lashing to use

#### Scenario: A squall on three boards
- **GIVEN** 3 riders aboard their boards, each at integrity 60
- **WHEN** a squall hits
- **THEN** each board is at 30 and all three riders are in the water

#### Scenario: Solo board breaks
- **GIVEN** a 1-player board crossing with the board at 60
- **WHEN** a rock hits it and then a shark hits it
- **THEN** the board is at 0 and broken, the rider is in the water, and holding interact at its edge for 3 s does not bring them aboard

#### Scenario: One board breaks, the others ride on
- **GIVEN** 2 riders aboard their boards, the first at 40 and the second at 60
- **WHEN** a rock hits the first rider's board
- **THEN** the first board breaks and its rider is in the water, while the second rider is still aboard a board at 60

### Requirement: Board hits
A shark pass on a board crossing SHALL first take a swimmer who meets its strike conditions, as on any crossing; otherwise it hits one intact board. A rock or debris SHALL hit one intact board when its lane overlaps the row of boards (crossing "Scrolling hazards"), and none when it misses the row. The first such board hit takes the first rider's board, and each later one takes the next intact board in rider order, wrapping round. A shark pass takes its turn as its fin comes, shooed or not, and strikes the board it circles; when that one broke meanwhile it strikes none. With exactly 1 player, the lone board takes every hit.

#### Scenario: Hits go round the boards
- **GIVEN** 3 riders aboard their boards at 60, nobody in the water
- **WHEN** a rock comes, and then the fin of a shark pass and its strike
- **THEN** the first rider's board is at 20, the second rider's at 40, and the third rider's at 60

#### Scenario: A broken board is skipped
- **GIVEN** 2 riders whose first board broke and whose second board is at 60, with the first rider swimming at energy 50 and not bleeding
- **WHEN** a rock comes
- **THEN** the second board is at 20 and the swimmer is untouched

#### Scenario: A rock beside the row misses every board
- **GIVEN** 3 riders aboard their boards at 60, the row on the line
- **WHEN** a rock passes in lane 6
- **THEN** every board is still at 60

#### Scenario: A rock between the fin and the strike
- **GIVEN** 2 riders aboard their boards at 60 and a fin that circles the first one's
- **WHEN** a rock hits before the shark strikes
- **THEN** the rock takes the second board, and the shark the first

### Requirement: Shark dumps
On a route whose dump triggers include a shark attack, a shark hit on a vessel SHALL throw that vessel's riders who are aboard and not tied down into the water, at the usual fall-in cost. On a board route that is the one rider of the hit board. Routes without the trigger are unchanged. With exactly 1 player, the lone rider is the one thrown in.

#### Scenario: Solo rider dumped and climbing back
- **GIVEN** a 1-player run, a board rider at energy 80 on a board at integrity 60, on a route that a shark attack dumps from
- **WHEN** a shark hits the board, and the rider then holds interact for 3 s within 1 tile of the board's edge
- **THEN** the board is at 40, the rider fell in at energy 70, and is aboard again with no teammate needed

#### Scenario: A raft route without the trigger
- **GIVEN** a raft crossing whose route lists only the squall as a dump trigger, with one rider aboard
- **WHEN** a shark hits the raft
- **THEN** the raft is at 80 and the rider is still aboard

### Requirement: Board rescue
A board rider in the water SHALL climb back onto their own intact board by holding interact for 3 s within 1 tile of its edge. A teammate aboard their own board SHALL pull a swimmer within 1 tile back onto the swimmer's own intact board by holding interact on them for 2 s. Nobody climbs or is pulled onto a broken board or onto another rider's board. With exactly 1 player, climbing alone is the way back.

#### Scenario: Releasing early does not climb a board
- **GIVEN** a 1-player board crossing whose rider is in the water within 1 tile of their board at 40
- **WHEN** the rider holds interact for 2 s and releases, then holds it for 3 s
- **THEN** the rider is still in the water after the first hold, and aboard their board after the second

#### Scenario: A teammate pulls a rider back onto their own board
- **GIVEN** 2 board riders, the second in the water within 1 tile of the first, both boards intact
- **WHEN** the first holds interact on the second for 2 s
- **THEN** the second rider is aboard their own board, and the first is still aboard theirs

### Requirement: Board crossing state
When a board crossing ends, the result SHALL record each rider's board integrity and whether it broke. Every client, and a peer that joins or rejoins during the crossing, SHALL show every board at the integrity the host has and a broken board as gone. The joiner rolls and replays nothing. With exactly 1 player, offline, the result holds one board and nothing is sent.

#### Scenario: Solo result holds the board
- **GIVEN** a 1-player board crossing whose board took a shark hit
- **WHEN** it ends
- **THEN** the result holds that rider's board at 40, not broken, and the rider aboard and alive

#### Scenario: A client sees every board
- **GIVEN** a host and a client riding boards, where the host's board took a rock
- **WHEN** the client shows the crossing
- **THEN** it shows the host's board at 20 and its own at 60

#### Scenario: A joiner sees a broken board as gone
- **GIVEN** a 2-player board crossing in which the client's board broke
- **WHEN** a third player joins during the crossing
- **THEN** the joiner shows the host's board at the host's integrity and no board for the client, who is in the water where the host has them

### Requirement: Vessel look on the crossing
The crossing SHALL draw the vessel the route names: the raft for a raft, a car for the almendrón, one board under each board rider, and nothing for swimmers. Each vessel shows whole, worn or breaking by the share it has left of its maximum (its route's vessel integrity, plus a raft's fittings' bonuses), with the raft's thresholds (whole above 66 %, worn above 33 %), and nothing once it has sunk. Drawing never changes the crossing. A client and a late joiner draw from the state they receive. A solo crossing looks the same.

#### Scenario: Solo car in a squall
- **GIVEN** a 1-player car crossing at integrity 160
- **WHEN** a squall and then a shark hit it
- **THEN** the car is at 95 and is drawn worn (95 of 160)

#### Scenario: A new board reads whole
- **GIVEN** a 1-player board crossing whose board is at 60 of 60
- **WHEN** the crossing is drawn
- **THEN** the board is drawn whole, under its rider

#### Scenario: Boards on two peers
- **GIVEN** a host and a client riding boards, the client's board broken
- **WHEN** both draw the crossing
- **THEN** on both peers the host's board is drawn under the host and no board is drawn for the client

#### Scenario: The look follows a fitted raft's maximum
- **GIVEN** two 1-player raft crossings, each raft at integrity 70, one at 70 of 100 with no fittings and one at 70 of 120 with the clavazón
- **WHEN** both are drawn
- **THEN** the first is drawn whole and the second worn

### Requirement: Arrival scatter
Each route SHALL name an arrival scatter in tiles, a minimum and a maximum (default 0–5). The host SHALL pick each arriving rider's landing cell; every peer lands them there. Default-scatter riders land on the landing cells as before. Each rider of a wider route lands, in peer order, on a reachable, unfurnished beach cell within its range from every rider already placed, rolled from the run seed. With exactly 1 player, the player lands on the first landing cell.

#### Scenario: Three board riders land apart
- **GIVEN** 3 riders who end a board crossing whose route scatters 10–20 tiles
- **WHEN** they arrive
- **THEN** each stands on a beach cell 10–20 tiles from each of the others, the same cell on every peer

#### Scenario: Solo board rider lands on the first landing cell
- **GIVEN** a 1-player run whose rider ends a board crossing
- **WHEN** the player arrives
- **THEN** the player stands on the next island's first landing cell

#### Scenario: Same seed, same landing
- **GIVEN** the same run seed, island and riders
- **WHEN** the host picks the landing twice
- **THEN** both picks hold the same cells

#### Scenario: A raft party and a board rider
- **GIVEN** 2 riders who crossed by raft and 1 who crossed by board, in one landing
- **WHEN** they arrive
- **THEN** the raft riders stand on the landing cells, and the board rider on a beach cell 10–20 tiles from both

### Requirement: Arrival scatter fallback
When no beach cell meets a rider's scatter, the host SHALL pick the beach cell that keeps the minimum from every rider already placed and is nearest to the farthest of them. When no cell keeps the minimum, it SHALL pick the beach cell farthest from its nearest placed rider. A rider never lands on another rider's cell while a free beach cell remains. A solo rider never needs the fallback.

#### Scenario: A beach too small for four boards
- **GIVEN** 4 board riders arriving on an island whose reachable beach cannot fit 4 cells 10–20 tiles apart from each other
- **WHEN** they arrive
- **THEN** every rider stands on a different beach cell, as far apart as the rule above allows

### Requirement: Beaching by vessel
A crossing result SHALL beach a vessel at the next island's raft site only when its route's vessel is a raft kept on arrival, intact, or when a boat brought the party's raft in tow (escape-routes "A boat tows the raft"): then the raft SHALL be beached with the integrity, maximum, fittings, stove, cajón's load and one heavy find beside it that it had when the party landed, less the landing's own wear ("Lashing wear on arrival"). A raft that sailed goes first. A board, a car, swimmers or any other vessel never puts a raft there. A route whose vessel is lost on arrival, such as the board, leaves nothing on the beach. With exactly 1 player the same holds.

#### Scenario: Solo board rider leaves nothing behind
- **GIVEN** a 1-player run whose rider ends a board crossing with the board at 30
- **WHEN** the player arrives
- **THEN** the board is gone, the raft site is empty, and nothing is left to find

#### Scenario: A raft and a board arrive together
- **GIVEN** 2 riders who crossed by raft, ending at 70, and 1 by board, ending at 50
- **WHEN** they arrive
- **THEN** the raft stands at the raft site, at 70 less the landing's wear, and no other vessel is beached

#### Scenario: Solo, a raft in tow
- **GIVEN** a 1-player run that left island 1 by a boat that tows, a finished raft at 90 of 100 standing there
- **WHEN** the player lands
- **THEN** the raft lies on the site at 60 of 100

### Requirement: Car and board profiles
The almendrón crossing SHALL last 32–40 s with sharks ×0.6 and threats ×1.2. The board crossing SHALL last 30–40 s with drift ×1.5 and sharks ×1.3, and never alerts a patrol. A squall or shark attack dumps a board rider, who climbs back by the Fall in and rescue rule. Both lengths are those of stage 0 ("The ramp at sea").

#### Scenario: Solo rider dumped
- GIVEN a 1-player run, a board rider at integrity 60 hit by a shark
- WHEN the rider falls in and holds interact for 3 s at the board's edge
- THEN the board is at 40 and the rider is aboard again, with no teammate needed

#### Scenario: Almendrón stays inside the range
- GIVEN an almendrón crossing rolled at its longest at stage 0
- WHEN the crossing runs to its end
- THEN it lasted 40 s

### Requirement: Beat lanes and sides
Each rock, debris and flotsam beat in a crossing's plan SHALL name a lane: whole tiles east (positive) or west (negative) of the line the vessel sails, from -10 to 10. Each shark pass SHALL name a side, west or east. A beat that names no lane rides the line (lane 0), and a shark pass that names no side comes from the west. The same holds with exactly 1 player.

#### Scenario: An old-form rock rides the line
- **GIVEN** a 1-player raft crossing whose hand-written plan holds a rock at 30 s with no lane
- **WHEN** the player does nothing and the crossing reaches 30 s
- **THEN** the rock was in lane 0 and the raft is at 60, as before this change

### Requirement: Paddling
A shared vessel SHALL have a paddle point on its west edge and one on its east edge; a board has one on each side. A rider aboard who holds interact on one moves the vessel toward that side at 1.5 tiles/s, or 2.25 with two or more riders on that side; the two sides' speeds subtract. With nobody paddling, the vessel drifts back toward the line at 0.5 tiles/s. It stays within 6 tiles of the line. The host applies it. A solo rider paddles alone.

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

### Requirement: Scrolling hazards
A rock or debris beat SHALL show at the sea's north edge in its lane 5 s before its time and reach the vessel's deck rows at its time. Then it hits the vessel when its lane is closer to the vessel's lateral position than half the vessel's width plus half its own (rock 2 tiles wide, debris 1; raft and car 4; the row of boards from its first edge to its last). A miss changes nothing. A solo rider dodges alone. (Adds debris to docs/GAME_DESIGN.md §8.)

#### Scenario: Solo leaves a rock in line alone and takes it
- **GIVEN** a 1-player raft crossing at integrity 100 with the raft on the line and a rock in lane 0 at 30 s
- **WHEN** the player does nothing
- **THEN** the raft is at 60 at 30 s

#### Scenario: Solo dodges a rock
- **GIVEN** a 1-player raft crossing at integrity 100 with the raft on the line and a rock in lane 0 at 30 s
- **WHEN** the player holds the east paddle from 27 s until 30 s
- **THEN** the raft is 4.5 tiles east of the line at 30 s, the rock passes it and the raft is at 100

#### Scenario: The rock is seen coming
- **GIVEN** a 1-player raft crossing with a rock in lane 2 at 30 s
- **WHEN** the crossing reaches 25 s
- **THEN** the rock shows at the sea's north edge, 2 tiles east of the line

#### Scenario: A rock out of line passes by
- **GIVEN** a 1-player raft crossing at integrity 100 with the raft on the line and a rock in lane 4 at 30 s
- **WHEN** the player does nothing
- **THEN** the rock passes and the raft is at 100

#### Scenario: Debris holes the raft
- **GIVEN** a 1-player raft crossing at integrity 100 with the raft on the line and debris in lane 1 at 20 s
- **WHEN** the player does nothing
- **THEN** the raft is at 95 at 20 s and has one open leak on its east half

### Requirement: Hazards and swimmers
A rock or debris SHALL cut each swimmer it passes over once: a rock takes 15 health and starts bleeding, debris takes 5 health. Swimmers on a vessel route keep pace with the vessel, so a hazard's place beside them follows the vessel's lateral position; on a swimmers' route the line never moves. A swimmer who swims out of its lane in time is not cut. The same holds for a lone swimmer. (Adds to docs/GAME_DESIGN.md §8 and docs/BESTIARY.md "Reef shark": coral cuts.)

#### Scenario: Solo swimmer cut by a rock
- **GIVEN** a 1-player binoculars-and-swim crossing whose player, at health 100, floats in lane 0 when a rock in lane 0 reaches them
- **WHEN** the rock passes over them
- **THEN** the player has health 85 and is bleeding

#### Scenario: Solo swimmer swims clear
- **GIVEN** a 1-player binoculars-and-swim crossing with a rock in lane 0 at 30 s
- **WHEN** the player swims 3 tiles east of it before it reaches them
- **THEN** the rock passes and the player's health is unchanged

### Requirement: Leaks
Debris that hits a vessel SHALL open a leak on the half of its deck nearer the debris (on a board, on that board). Each open leak drains 0.5 integrity a second until a rider aboard that vessel holds interact on it for 2 s, which plugs it; letting go early resets the hold. A vessel holds at most 3 open leaks; a hit beyond that opens none. A solo rider plugs alone.

#### Scenario: An unplugged leak drains the raft
- **GIVEN** a 1-player raft crossing at integrity 100 whose raft takes debris at 20 s
- **WHEN** nobody plugs the leak
- **THEN** the raft is at 90 at 30 s

#### Scenario: Solo plugs a leak
- **GIVEN** a 1-player raft crossing at integrity 100 whose raft takes debris at 20 s
- **WHEN** the player holds interact on the leak from 22 s to 24 s
- **THEN** the leak is plugged and the raft is at 93 at 30 s

#### Scenario: Letting go early does not plug
- **GIVEN** a 1-player raft crossing with one open leak
- **WHEN** the player holds interact on it for 1.5 s, lets go, then holds it for 2 s
- **THEN** the leak is still open after the first hold and plugged after the second

#### Scenario: A fourth hole opens nothing
- **GIVEN** a 1-player raft crossing at integrity 80 with 3 open leaks
- **WHEN** debris hits the raft
- **THEN** the hit takes 5, to 75, and the raft still has 3 open leaks

#### Scenario: A board rider plugs their own board
- **GIVEN** a 1-player board crossing whose board, at 60, takes debris
- **WHEN** the rider holds interact on the leak for 2 s from their board, starting at once
- **THEN** the board's leak is plugged and the board is at 54

### Requirement: Flotsam
A flotsam beat SHALL carry one piece from the crossing tuning's flotsam table (an item, or a plank) down its lane like a hazard, harmless. A rider aboard within 1 tile of it as it passes takes it by holding interact on it for 0.3 s, and a swimmer takes it by touching it. An item goes into the taker's inventory, or the piece passes on if it is full; a plank is lashed at once: +10 to the taker's vessel. The first to take it gets it. A solo rider takes flotsam alone.

#### Scenario: Solo grabs a coconut
- **GIVEN** a 1-player raft crossing with the raft on the line and a coconut in lane 3 at 40 s
- **WHEN** the player stands at the raft's east edge and holds interact on the coconut for 0.3 s as it passes
- **THEN** the player carries one more coconut

#### Scenario: Out of reach
- **GIVEN** a 1-player raft crossing with the raft on the line and a rope piece in lane 6 at 40 s
- **WHEN** the player does nothing
- **THEN** the rope passes by and the player's inventory is unchanged

#### Scenario: Solo lashes a plank
- **GIVEN** a 1-player raft crossing at integrity 70 with a plank passing within reach
- **WHEN** the player takes it
- **THEN** the raft is at 80, and a plank taken at 95 brings it to 100, no higher

#### Scenario: A full inventory leaves the piece
- **GIVEN** a 1-player raft crossing whose player's inventory has no room for driftwood, with driftwood passing within reach
- **WHEN** the player holds interact on it for 0.3 s
- **THEN** the driftwood stays in the sea and passes by

#### Scenario: A swimmer touches a piece
- **GIVEN** a 1-player raft crossing whose player swims beside the raft with a rope piece passing them
- **WHEN** the player swims into it
- **THEN** the player carries one more rope and the piece is gone

#### Scenario: Two riders reach for one coconut
- **GIVEN** a 2-player raft crossing with both riders within reach of a passing coconut
- **WHEN** both hold interact on it and the client's hold completes first on the host
- **THEN** the client carries the coconut and the host carries nothing new, on both peers

### Requirement: Shooing the shark
A shark pass's fin SHALL circle 1 tile off the side its pass names for the 5 s before the strike: beside the shared vessel's edge, beside the board next in turn, or beside the swimmers with no vessel. A rider aboard within 1 tile of the fin who holds interact on it for 1 s before the strike shoos it: it leaves and bites and hits nothing. On a route whose riders each ride a board, the rider of the board it circles SHALL reach it from anywhere on that board, on either side and wherever the board stands in the row, and nobody SHALL reach it from another board. A hold still running at the strike shoos nothing. A solo rider shoos alone, or a lone swimmer climbs aboard before the strike.

#### Scenario: Solo shoos the shark
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 30 s on the west side
- **WHEN** the player stands at the west edge and holds interact on the fin from 27 s to 28 s
- **THEN** the shark leaves and the raft is at 100 at 30 s

#### Scenario: Too late to shoo
- **GIVEN** a 1-player raft crossing at integrity 100 whose shark pass strikes at 30 s on the west side
- **WHEN** the player starts holding interact on the fin at 29.5 s
- **THEN** the shark strikes at 30 s and the raft is at 80

#### Scenario: A tired solo swimmer climbs out in time
- **GIVEN** a 1-player raft crossing whose player swims at energy 15 within 1 tile of the raft at 100, and whose shark pass strikes at 30 s
- **WHEN** the player holds interact on the raft's edge from 25 s to 28 s
- **THEN** the player is aboard at 28 s, nobody is bitten, and the raft is at 80 after the strike

#### Scenario: A teammate saves a tired swimmer
- **GIVEN** a 2-player raft crossing whose client swims at energy 15 and whose shark pass strikes at 30 s on the east side
- **WHEN** the host stands at the east edge and holds interact on the fin from 26 s to 27 s
- **THEN** the shark leaves, the client's health is unchanged and the raft is at 100

#### Scenario: Three boards, the inner side of the last one
- **GIVEN** three riders on a board each, and a fin that circles the first one's board on the side of the other two
- **WHEN** its rider holds interact from anywhere on the board
- **THEN** the shark leaves, and neither of the others could have reached it

### Requirement: Jobs aboard
Paddling, plugging a leak, taking flotsam from the deck and shooing the shark SHALL each need a rider aboard and not tied down. A tied rider keeps only untying, the sail at the mast ("Furling the sail") and pulling in a swimmer within reach; a swimmer keeps only climbing back, being pulled and touching flotsam. So tying down early for a squall costs the jobs that come before it. A solo rider faces the same trade.

#### Scenario: Solo ties down too early
- **GIVEN** a 1-player raft crossing at integrity 100 with the raft on the line, a rock in lane 0 at 35 s and a squall hitting at 40 s
- **WHEN** the player ties down at 30 s and holds the east paddle from 31 s to 35 s
- **THEN** the raft does not move, the rock hits at 35 s and the squall at 40 s, and the raft is at 30

#### Scenario: Solo dodges, then ties down
- **GIVEN** the same 1-player crossing
- **WHEN** the player holds the east paddle from 32 s to 35 s and ties down from 37 s to 38 s
- **THEN** the rock misses and the player is tied when the squall hits at 40 s, and the raft is at 70

### Requirement: Which job a press takes
When a rider's press could reach more than one crossing point, it SHALL go, in this order, to a fin to shoo, a swell to hold on for or what has just fallen from a rider's hand (these three stand level: the nearest of them), a swimmer to pull, flotsam to take, a leak to plug, the fogón's stove (fogon-a-bordo), then a paddle, the lashing or a climb point, and on a tie to the nearest. The stove SHALL yield to an open leak within reach. A perched creature's shoo stays below all of them. The same holds with exactly 1 player.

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

### Requirement: Crossing pacing
The host's rolled plan SHALL roll no beat in the first 6 s, put its first rolled beat between 6 and 9 s, and end with the reef line: two rocks 10 tiles apart (lanes g−5 and g+5, g from −3 to 3) at the length minus 4 s. Consecutive beats are 3 to 9 s apart, the 9 s times 0.9 per rider past the first. Solo is the base. (Changes docs/GAME_DESIGN.md §8.)

#### Scenario: A solo plan never goes quiet
- **GIVEN** any plan rolled for a 1-player raft crossing of 60 to 90 s from the sandbar
- **WHEN** its beat times are read in order
- **THEN** the first rolled beat is between 6 and 9 s unless a squall's blow covers that time, the last is the reef line at the length minus 4 s, and no two consecutive times (the squall's hit counted, its warning not) are more than 9 s or less than 3 s apart, except across a squall's blow

#### Scenario: Four riders get a denser plan
- **GIVEN** any plan rolled for a 4-player raft crossing of 60 to 90 s
- **WHEN** its beat times are read in order
- **THEN** no two consecutive times between the first beat and the reef line are more than 9 × 0.9³ s (about 6.56 s) apart, except across a squall's blow

#### Scenario: Solo steers through the reef line
- **GIVEN** a 1-player raft crossing at integrity 100 whose reef line has its gap at lane 3, the raft on the line
- **WHEN** the player paddles the raft to 3 tiles east of the line before the reef line arrives
- **THEN** both rocks pass the raft and it is still at 100, while a raft left on the line takes the west rock and is at 60

### Requirement: The squall's blow in the plan
A squall's blow (the 15 s after its hit) SHALL hold no rolled beat, and it overrides Crossing pacing's calm start, first-beat window and spacing, but it never moves the reef line. A rock or debris falls in the 10 s before a squall hit at 16 s or later. A squall that hits behind the reef line SHALL move no beat and add none: the reef's own rocks are the hazard before it, and no beat comes less than the pacing's minimum gap before them. The same holds with exactly 1 player.

#### Scenario: The squall's blow is left clear
- **GIVEN** a rolled plan whose squall hits at 50 s
- **WHEN** its beats are read
- **THEN** no rolled beat falls after 50 s and before 65 s, and a rock or debris falls between 40 and 50 s

#### Scenario: A squall carried from the island hits early
- **GIVEN** a 1-player raft crossing launched with a squall warned on the island to hit 4 s in
- **WHEN** its plan is rolled
- **THEN** the squall hits at 4 s, no rolled beat falls before 19 s, and the first rolled beat falls between 19 and 28 s

#### Scenario: Solo meets the reef line in the blow
- **GIVEN** a 1-player 75 s raft crossing whose squall hits at 62 s, the player tied down, and whose reef line has its gap at lane 3 at 71 s
- **WHEN** the player unties at once after the hit and holds the east paddle from 66 s to 70 s
- **THEN** the raft is 3 tiles east of the line at 70 s, both reef rocks pass it at 71 s, and the raft is at 70

#### Scenario: Solo meets no rock on top of the reef line
- **GIVEN** a 1-player 60 s raft crossing launched with a squall warned on the island to hit 58 s in, two seconds behind the reef line at 56 s
- **WHEN** its plan is rolled
- **THEN** no rolled beat falls after 53 s, the reef line is at 56 s, and the squall hits at 58 s

### Requirement: Crossing HUD and telegraphs
Each peer in a crossing SHALL draw, top-centre below the day phase and clear of the sign note's place, a progress strip from the departure island to the next (the vessel at the elapsed share) and the vessel's integrity out of its maximum. Short lines show: 30 s and 10 s before a squall hit, when a fin appears (naming its side, and to go there and hold the key to shoo it), and when a leak opens (to a reader in the water, once they are back aboard: "A hole is told aboard"); which of them has the row is "A danger's call comes first". Hazards, flotsam, leaks and fins are drawn where the host's state puts them. While a note is up on the rider's HUD (secret-cay "Note on the HUD until the reading panel") the strip and its line SHALL stand under it, however many rows it takes, and go back when it leaves. Drawing never changes the crossing. A solo player sees the same.

#### Scenario: Solo reads the strip
- **GIVEN** a 1-player 60 s raft crossing whose raft took a squall while the player was tied
- **WHEN** the crossing reaches 30 s
- **THEN** the strip shows the raft halfway and the integrity reads 70 of 100

#### Scenario: The squall counts down
- **GIVEN** a 1-player raft crossing whose squall hits at 70 s
- **WHEN** the crossing reaches 40 s and then 60 s
- **THEN** "Raya negra en el horizonte: turbonada, y viene pa'cá." shows at 40 s and "¡Amárrate, que ahí viene!" at 60 s

#### Scenario: A fin and a leak are called out
- **GIVEN** a 1-player raft crossing whose shark pass strikes on the west side at 30 s and whose raft takes debris at 40 s
- **WHEN** the crossing reaches 25 s and then 40 s
- **THEN** "¡Aleta por la izquierda! ¡Ve pa'llá y mantén pa' espantarla!" shows at 25 s and "¡Un hueco! Tápalo." at 40 s

#### Scenario: Solo, a note from ashore
- **GIVEN** a solo rider, offline, whose HUD shows a note of two rows about the island they left
- **WHEN** the crossing's line calls a squall
- **THEN** the note, the strip and the line are all read whole, one under the other

### Requirement: Crossing play state on every peer
The host SHALL send each peer that has the crossing the vessel's lateral position and speed, who paddles and on which side, its open leaks, the flotsam taken and by whom, and the shark passes shooed, on change and with each resync; a joiner gets them in the snapshot. What was already settled (the bottle fished out, an encounter taken or lost) SHALL travel with the crossing time it happened at, so a joiner or a rider who comes back knows it and is told none of it as new: no line shows again after its time, and the bottle's note does not open again. Nor SHALL whoever joins or comes back to a crossing under way be told of a rock that went by, a raft floated again or a friend's fall from before they had it; what still holds (an open leak, a lookout at the bow, a broken raft) they are told. Clients show what they receive and decide none of it; hazards and flotsam move by the plan and the received position. With exactly 1 player, offline, nothing is sent.

#### Scenario: A client sees the host paddle
- **GIVEN** a host and a client riding a raft on the line
- **WHEN** the host holds the west paddle for 2 s
- **THEN** the client's screen shows the raft 3 tiles west of the line and the hazards and flotsam beside it where the host has them

#### Scenario: A client sees a leak plugged
- **GIVEN** a host and a client riding a raft with one open leak
- **WHEN** the client holds interact on the leak for 2 s
- **THEN** the host plugs it and both peers show it plugged

#### Scenario: Solo sends nothing
- **GIVEN** a 1-player run, offline, whose player paddles, plugs a leak, takes a coconut and shoos the shark
- **WHEN** the crossing runs to its end
- **THEN** every change applied and nothing was sent to anyone

#### Scenario: A rider comes back to old news
- **GIVEN** a client who fished the bottle out and pulled the castaway aboard, read the note and both lines, and dropped
- **WHEN** they come back to the same crossing after the lines' time
- **THEN** their crossing knows both were taken, the note stays shut and neither line shows

#### Scenario: A rider comes back after a rock
- **GIVEN** a crossing whose raft now has the lane of a rock that went by a minute ago, and which was floated again since
- **WHEN** a rider comes back to it
- **THEN** their row says neither that a rock hit nor that she floats again, and the next rock that does hit is told

#### Scenario: Solo reads each line once
- **GIVEN** a 1-player crossing, offline, whose player pulls the castaway aboard
- **WHEN** the line's time is over
- **THEN** it never shows again

#### Scenario: The oar is seen
- **GIVEN** a host and a client riding a raft, the client's rider at the west paddle
- **WHEN** the client holds it
- **THEN** both peers draw that rider rowing with an oar over the west side, and with their hands free when they let go

#### Scenario: A solo rider rows
- **GIVEN** a 1-player raft crossing, offline
- **WHEN** the player holds the east paddle and then the west one
- **THEN** they are drawn rowing over the east side and then over the west side, four frames a stroke

### Requirement: Raft maximum and fittings at sea
A raft SHALL enter the crossing with the integrity, maximum and fittings it had on the beach. Its maximum is its recipe's integrity (raft 100) plus its fittings' bonuses, and nothing on the crossing raises integrity above it. Only a raft takes fittings: boards, the car and swimmers never do. With exactly 1 player the same holds.

#### Scenario: Solo launches a nailed raft
- **GIVEN** a 1-player run whose beached raft is at 90 of 120 with the clavazón
- **WHEN** the player launches it and a squall hits while they are tied down
- **THEN** the crossing started at 90 of 120 and the raft is at 60 of 120

#### Scenario: A plank stops at the maximum
- **GIVEN** a 1-player raft crossing at 115 of 120 with the clavazón
- **WHEN** the player lashes on a plank
- **THEN** the raft is at 120 of 120

### Requirement: Defensas at sea
A raft with defensas SHALL lose three quarters of the usual integrity to every rock and debris that hits it, the reef line's rocks included. A debris that hits still opens its leak, and squalls and shark hits are unchanged. A rock or debris that cuts a swimmer is unchanged. With exactly 1 player the same holds.

#### Scenario: Solo rock on the defensas
- **GIVEN** a 1-player raft crossing at 100 of 100 with defensas
- **WHEN** a rock hits it
- **THEN** the raft is at 70

#### Scenario: A squall is unchanged
- **GIVEN** a 1-player raft crossing at 100 of 100 with defensas and the player tied down
- **WHEN** a squall hits
- **THEN** the raft is at 70

#### Scenario: Debris on the defensas
- **GIVEN** a 1-player raft crossing at 100 of 100 with defensas
- **WHEN** a debris hits it
- **THEN** the raft is at 96.25 and a leak is open

### Requirement: Toldo at sea
A raft with a toldo SHALL count its deck as shade for every rider aboard: their thirst takes no sun factor and their heat falls as it does in shade (survival-meters "Thirst" and "Heat"). A rider in the water follows the swimming rules. With exactly 1 player the same holds.

#### Scenario: Solo midday crossing under the toldo
- **GIVEN** a 1-player run whose raft has a toldo, launched at 11:00 in calm weather with the player at thirst 80 and heat 0, aboard the whole 75 s crossing
- **WHEN** the crossing ends
- **THEN** the player's heat is 0 and their thirst is 71

#### Scenario: The same crossing without the toldo
- **GIVEN** the same run and crossing with a raft that has no toldo
- **WHEN** the crossing ends
- **THEN** the player's thirst is 62 and their heat reached 100, bringing sunstroke, before the end

### Requirement: Fittings ride with the raft
The crossing result SHALL record a raft's maximum and fittings with its integrity, and a raft beached on the next island (crossing "Arrival") SHALL keep them. A raft that ends the crossing broken loses its fittings, and a raft built later starts at 100 of 100 with none. Every client, and a peer that joins during the crossing or after the arrival, shows the same maximum and fittings. With exactly 1 player, offline, the result holds them and nothing is sent.

#### Scenario: Solo carries a toldo to the coast cay
- **GIVEN** a 1-player run whose raft with a toldo leaves the sandbar at 100 of 100
- **WHEN** the crossing ends with the raft intact at 70
- **THEN** a raft at 40 of 100 (70 less the landing's 30) with the toldo stands at the coast cay's raft build site

#### Scenario: A broken raft loses its fittings
- **GIVEN** a 1-player run whose raft with the clavazón breaks on the crossing
- **WHEN** the player arrives on the coast cay
- **THEN** the raft build site is empty, and a raft built there is at 100 of 100 with no fittings

#### Scenario: The sturdiest raft keeps its own fittings
- **GIVEN** 2 rafts that end their crossings intact for the same landing, one at 80 of 100 with a toldo and one at 60 of 120 with the clavazón
- **WHEN** the riders arrive
- **THEN** the beached raft is the one that ended at 80 of 100, less the landing's wear, with the toldo and no clavazón

#### Scenario: A joiner sees the fittings mid-crossing
- **GIVEN** a host and a client riding a raft at 90 of 120 with the clavazón and a toldo
- **WHEN** a third player joins during the crossing
- **THEN** the third player's screen shows the raft at 90 of 120 with the toldo drawn

### Requirement: Lashing wear on arrival
Every arrival SHALL loosen the beached raft: the raft that "Beaching by vessel" puts on the next island's site has the integrity its crossing left, less 30, less 5 more for each ramp stage of the island it left (`Journey.stage`: 30 from the sandbar and the coast cay, then 35, 40, 45), each less a tenth for every Experiencia level of the run (endings-progression "Experiencia levels"), never below 0. A raft worn to 0 is lost: no raft is beached, and the site holds what was left of it ("Salvage from a raft lost to the landing", los-restos). Its maximum and its fittings are unchanged. The numbers are in `crossing_tuning.tres`. A capture's restart or release beaches nothing and salvages nothing, as before. With exactly 1 player the same holds.

#### Scenario: Solo arrives on the coast cay
- **GIVEN** a 1-player run whose raft crossing from the sandbar ends with the raft at 70 of 100, with a toldo
- **WHEN** the player arrives on the coast cay
- **THEN** the beached raft is at 40 of 100 and still has its toldo

#### Scenario: Wear by stage
- **GIVEN** a raft that ends its crossing from island 4 (stage 2) at 48
- **WHEN** the party arrives
- **THEN** the beached raft is at 8

#### Scenario: Worn through
- **GIVEN** a 1-player run whose raft set out at 80 of 100 and ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** no raft is beached and the raft site holds 2 inner tubes, 3 driftwood and 1 rope

#### Scenario: Solo at the top Experiencia level
- **GIVEN** a 1-player run at Experiencia level 8 whose raft set out at 80 of 100 and ends its crossing from island 5 (stage 3) at 45
- **WHEN** the player arrives on island 6
- **THEN** the beached raft is at 36, where at level 0 it would be lost

### Requirement: Launch warning and refusal
A raft's launch SHALL be refused while the raft stands under 30 integrity: the route does not start, nothing is spent, nobody leaves. The raft then answers with its work instead of its launch, from any side (escape-routes "Raft work comes before the launch"), and that prompt shows the raft's state and "La balsa no aguanta otro viaje: primero el remiendo." in place of the warning. From 30 up to but not including 50 the launch goes and the prompt shows the warning line. Both lines read the raft's integrity, not a share of its maximum (this replaces "below half its maximum": a fitted raft at 55 of 120 no longer warns). Only a raft launched from its build site is refused; boards, cars and swimmers never are. A refused raft is mended from its list (1 driftwood and 1 rope for +35, escape-routes "Mending a built raft"; +20 until tuning-pass-1, 2026-12-10) until it reaches 30. With exactly 1 player the same holds, and a lone player is never stranded: every generated reef holds, within walking reach of the landing, the driftwood and rope for at least two mends, and a raft lost at 0 leaves a site (holding its salvage when the landing took it, "Salvage from a raft lost to the landing") with the materials for a new raft on the island.

#### Scenario: Solo is refused at 29
- **GIVEN** a 1-player run with a beached raft at 29
- **WHEN** the player holds interact on the raft
- **THEN** no crossing starts, the raft stays at 29 on the beach, its list is open and the prompt had read "[E] Arreglar la balsa" and "La balsa no aguanta otro viaje: primero el remiendo."

#### Scenario: Solo launches at 30
- **GIVEN** a 1-player run with a beached raft at 30
- **WHEN** the player launches it
- **THEN** the crossing starts at 30, and the prompt had shown the warning line

#### Scenario: A lone player mends and leaves
- **GIVEN** a 1-player run, offline, on a generated reef whose raft arrived at 5
- **WHEN** the player walks to 1 driftwood and 1 rope, mends once at the work point (+35) and launches
- **THEN** the raft was at 40 and the crossing starts

#### Scenario: The prompt at 49 and at 50
- **GIVEN** a beached raft
- **WHEN** it stands at 49, and then at 50
- **THEN** the prompt shows the warning at 49 and neither line at 50

### Requirement: The ramp at sea
The host SHALL roll a crossing by the ramp stage of the island it leaves (`Journey.stage`). Per stage: the length is 8 s longer, never past 120 s; the flotsam weight is 0.06 lower, the rock weight 0.03 higher and the debris weight 0.03 higher (none below 0); the shark pass chance is 0.1 higher, never past 1. The final crossing (the one that leaves the journey's last island) runs the route's longest roll with its stage's seconds, under the same 120 s: 120 s for the raft. Stage 0 rolls exactly as before. The steps are in `crossing_tuning.tres`. A client never rolls. With exactly 1 player the same holds.

#### Scenario: Solo crossings by stage
- **GIVEN** a 1-player raft crossing (60-90 s at stage 0)
- **WHEN** it is rolled leaving islands 1, 2, 3, 4 and 5
- **THEN** its length is within 60-90, 60-90, 68-98, 76-106 and 84-114 s

#### Scenario: Weights at stage 4
- **GIVEN** the shipped tuning
- **WHEN** a beat is rolled at stage 4
- **THEN** the weights are flotsam 0.44, rock 0.24 and debris 0.32, and the shark chance is 0.9

#### Scenario: The final crossing
- **GIVEN** a 1-player run leaving island 6 by raft
- **WHEN** the crossing is rolled
- **THEN** it lasts 120 s

### Requirement: The sea stops paying
The crossing tuning's flotsam table SHALL weigh a coconut 1 (it was 3) and a plank 0.5 (it was 2), beside driftwood 3, rope 2, a jug 1, cloth 1, an inner tube 0.5, hardwood 0.5 and the gear of "Gear in the flotsam": the sea is not a larder, and the raft is mended ashore. How a piece is taken is unchanged (crossing-gameplay "Flotsam"). With exactly 1 player the table is the same.

#### Scenario: The table's weights
- **GIVEN** the shipped crossing tuning
- **WHEN** the flotsam table is read
- **THEN** a coconut is 1 part in 10.25 and a plank 0.5 parts in 10.25

#### Scenario: Solo still grabs a coconut
- **GIVEN** a 1-player raft crossing with a coconut passing 1 tile from the rider
- **WHEN** the rider holds interact on it for 0.3 s
- **THEN** the rider has one more coconut

### Requirement: Vigía
A rider SHALL be able to stand watch at the bow. Each deck has a bow spot: the middle of its north edge, a quarter tile in; on a board route each rider's is the nose of their own board. A rider counts as on watch while they are aboard and untied, alive, not downed, connected, not paddling, and within 0.5 tile of their bow spot (`vigia_reach_tiles`). A rider who has counted for 2 s without a break (`vigia_stand_s`) is the lookout, and stays the lookout until they stop counting; with the watch free it goes to the first such rider in rider order. There is at most one lookout, and it serves the whole party. No button is held, and no rider starts a crossing within reach of a bow spot. The host decides who the lookout is; every peer holds the host's answer. The bow spot is marked on the deck; the mark is hollow while nobody keeps the watch, and whole and lit while there is a lookout. Every number is in `crossing_tuning.tres`.

With exactly 1 player the one rider can be the lookout. They can still plug a leak or shoo a fin within reach of the bow; they cannot paddle or tie down and keep the watch.

#### Scenario: Taking the watch
- **GIVEN** a raft crossing and a rider who walks to the bow spot
- **WHEN** they have stood there 2 s
- **THEN** they are the lookout on the host and on every client

#### Scenario: Nobody at the bow
- **GIVEN** a raft crossing whose riders stay at their starting spots or at the paddles
- **WHEN** the crossing runs
- **THEN** there is no lookout and every beat is warned at its usual time

#### Scenario: A tied rider keeps no watch
- **GIVEN** a lookout
- **WHEN** they tie down
- **THEN** there is no lookout

#### Scenario: A crew splits the jobs
- **GIVEN** two riders on a raft, one at the bow spot for 2 s
- **WHEN** the other holds a paddle
- **THEN** the first is still the lookout and the raft slides

#### Scenario: Solo cannot watch and paddle
- **GIVEN** a 1-player raft crossing with the rider the lookout
- **WHEN** they go to a paddle and hold it for 1 s
- **THEN** the raft slides and there is no lookout

### Requirement: The lookout's earlier warnings
While there is a lookout, the whole party SHALL be warned of each rolled beat 2 s sooner (`vigia_lead_s`):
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

#### Scenario: Who is at the bow
- **GIVEN** a host and a client on a raft, and the host's rider, Yuni, at the bow
- **WHEN** Yuni has the watch
- **THEN** the client reads "Yuni de vigía en la proa: se ve más lejos." and Yuni "Vigía en la proa: se ve más lejos."

#### Scenario: No lookout
- **GIVEN** a 1-player raft crossing with the rider at their starting spot and a shark pass at 20 s
- **WHEN** the crossing reaches 14.8 s, and then 15.1 s
- **THEN** no fin shows, and then it shows

#### Scenario: Solo on watch
- **GIVEN** a 1-player raft crossing with the rider the lookout and a shark pass at 20 s
- **WHEN** the crossing reaches 12.9 s, and then 13.1 s
- **THEN** no fin shows, and then it shows

### Requirement: Achicador
A rider whose hold plugs a leak SHALL plug the next leak they hold within 10 s (`achique_window_s`) in half the plug time (`achique_hold_factor` 0.5: 1 s instead of 2 s). Each plug starts the 10 s again. The window belongs to the rider, not the leak: another rider still takes the whole time, and on a board route a rider's leaks are their own as before. The host keeps each rider's window and sends it with the crossing's state, and the prompt's ring fills in the time the host will take.

With exactly 1 player the one rider gets the same: their second leak within 10 s takes 1 s.

#### Scenario: A rider who is already bailing
- **GIVEN** a raft with three open leaks and a rider who has just plugged one
- **WHEN** they hold the next for 0.8 s, and then to 1 s
- **THEN** it is still open, and then plugged

#### Scenario: The window ends
- **GIVEN** a rider who plugged a leak more than 10 s ago
- **WHEN** they hold another leak for 1.5 s
- **THEN** it is still open, and after 2 s it is plugged

#### Scenario: Someone else's hands
- **GIVEN** two riders on a raft, one of whom has just plugged a leak
- **WHEN** the other holds the next leak
- **THEN** it takes the whole 2 s

#### Scenario: Solo
- **GIVEN** a 1-player raft crossing with two open leaks
- **WHEN** the rider plugs one and then holds the other
- **THEN** the first takes 2 s and the second 1 s

### Requirement: Leak drops on the deck
Each open leak SHALL be drawn with a water drop over its jet, centred over the leak and dripping in steps of the plan clock, so every peer that draws the crossing reads each open leak at a glance. The drop is the same glyph and colour as the drops by the raft chip. Drawing only: it reads the leaks the crossing already holds and changes nothing. Solo, the lone rider's leaks are marked the same way.

#### Scenario: A solo raft with two leaks
- **GIVEN** a solo raft crossing, offline, with exactly 1 player
- **WHEN** two leaks open
- **THEN** a drop is drawn above each leak's place, and none when the raft is dry

#### Scenario: Plugging removes the drop
- **GIVEN** two leaks marked
- **WHEN** the rider plugs one
- **THEN** one drop is left, over the leak still open

### Requirement: The tow
When a crossing starts and the run holds a boatman's tow flag, the host SHALL spend the flag and change that crossing's plan before any peer receives it: the plan's length loses the boatman file's `tow_cut` share from its start, every beat that fell in that stretch never comes, and every later beat comes that much sooner. A squall and its warning keep their own times, and a moved beat that would fall inside the squall's blow is dropped. The cut SHALL NOT leave the crossing shorter than the file's `tow_min_left_s` (20 s): a crossing too short for the whole share loses as much of it as leaves that floor. One already at the floor or under it keeps its length and instead loses its worst beat: the shark pass, else the first debris, else the first rock that is not the reef line. A moved beat that would come sooner than a danger's own lead (`hazard_lead_s`, 5 s; a swell's own `lead_s`, 6 s) is dropped, so everything left is called whole; the reef line always stays, at its place before the end. Whoever sells a tow or a push SHALL sell one that shortens the crossing it is sold for. Without the flag the plan is unchanged. Clients never roll or change a plan. A lone player's crossing is towed by the same rule.

#### Scenario: Solo is towed over the first stretch
- **GIVEN** one offline player who fixed the motor, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts with `tow_cut` 0.35
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the tow flag is spent

#### Scenario: A short crossing loses its worst beat
- **GIVEN** a plan 20 s long with a shark pass and two rocks
- **WHEN** it is towed with `tow_min_left_s` 20
- **THEN** it is still 20 s long and has no shark pass

#### Scenario: One tow
- **GIVEN** the tow was spent on a crossing
- **WHEN** the next crossing starts
- **THEN** its plan is as rolled

#### Scenario: No tow
- **GIVEN** a run that never fixed the motor
- **WHEN** a crossing starts
- **THEN** its plan is as rolled

#### Scenario: Solo, cut to the floor
- **GIVEN** one offline player whose crossing was rolled 40 s long
- **WHEN** it is towed with `tow_cut` 0.6 and `tow_min_left_s` 20
- **THEN** it is 20 s long, not 16

#### Scenario: Solo, a middling crossing is cut too
- **GIVEN** one offline player whose crossing was rolled 80 s long with a shark pass and two rocks
- **WHEN** it is towed with `tow_cut` 0.6 and `tow_min_left_s` 20
- **THEN** it is 32 s long

#### Scenario: Every crossing the smugglers sell is shorter
- **GIVEN** any route's crossing as the game rolls it from an island the smugglers, the bale's owners or Yoyo sell a tow on
- **WHEN** it is towed
- **THEN** it is shorter by the file's share, or is 20 s long, no beat comes in its first 5 s, no swell in its first 6 s, and the reef line still lies before its end

### Requirement: Tarp sail
A raft fitted with a sail (a fitting whose data multiplies `VESSEL_CROSSING_PACE`; the *Vela de lona*, made of 1 tarp, 2 driftwood and 1 rope) SHALL leave with the sail set. While the sail is set and no squall is warned or blowing, the crossing's clock runs at the fitting's factor (1.25), on the host and on every client, so the plan's beats come sooner and the crossing ends sooner. From the squall's warning beat (or from the start, for a squall that came with the riders) to the end of its blow the sail gives nothing. A sail still set when the squall's blow lands rips: it cannot be worked again, the fitting is removed from the raft on every peer (the crossing's result and the next island's raft have no sail) and the vessel takes the rip's hit (10) on top of the squall's. A furled sail is untouched by the blow. A raft without a sail keeps its pace and has no mast. The host decides the sail's state and sends it with the crossing's play state; a client applies only a valid state and never brings a ripped sail back.

#### Scenario: Solo crosses faster under sail
- **GIVEN** one offline rider on a raft with the sail, a 60 s plan and no squall
- **WHEN** 10 s pass
- **THEN** the crossing's clock reads 12.5 s, and the crossing ends after 48 s with the sail still among the raft's fittings

#### Scenario: A set sail rips
- **GIVEN** one offline rider tied down on a raft at 100 with the toldo and the sail, a squall warned at 10 s and hitting at 20 s
- **WHEN** the rider does nothing
- **THEN** the clock runs at 1.25 until the warning and at 1 after it; at the hit the sail is ripped, the raft's fittings are the toldo alone, and its integrity is 60

### Requirement: Furling the sail
The sail SHALL be furled or set by a held action at the mast, a point on the deck: any rider aboard, tied down or not, holds it for the furl time (2 s); the prompt reads "Recoger la vela" for a set sail and "Soltar la vela" for a furled one. A swimmer cannot work it. Solo alternative: a crossing's only rider SHALL also be offered the furl where they stand, above every other job aboard, while the sail is set, a squall is warned and its blow has not landed, and the mast is out of their reach; that hold takes twice as long (4 s). With two or more riders nobody is offered it. Only the host changes the sail.

#### Scenario: Solo furls from the seat
- **GIVEN** one offline rider at the east edge of the deck on a raft with the sail set, a squall warned at 10 s and hitting at 20 s
- **WHEN** the warning has fired and they hold interact for 4 s
- **THEN** the sail is still set at 3.9 s and furled at 4 s; after the blow the sail is furled, still fitted, and the raft took only the squall's 30

#### Scenario: With a mate the mast is the station
- **GIVEN** two riders on that raft after the warning
- **WHEN** one stands at the deck's edge
- **THEN** neither is offered the furl from where they stand; the one who walks to the mast furls it with a 2 s hold

#### Scenario: Set again after the blow
- **GIVEN** one offline rider, tied down, with the sail furled, after the blow has ended
- **WHEN** they hold the mast for 2 s
- **THEN** the sail is set and the clock runs at 1.25 again

### Requirement: Bottle with a note
A vessel's crossing plan MAY hold one bottle: a flotsam beat whose piece is the bottle, added by the host by the bottle tuning's chance (more with each ramp stage) in a gap that keeps the pacing's minimum, without a draw from the crossing's own generator; the paced roll never draws it (its flotsam weight is 0). A run finds at most the tuning's count (1): the host removes the bottle from a plan rolled after that. It SHALL remove it from the final crossing's plan too, whose riders have no next island for the note to speak of. The bottle drifts, is drawn and is taken as any flotsam piece (a rider aboard within reach holding the grab hold, or a swimmer's touch) and its prompt names it, but it is not an item: nothing is added to an inventory. When it is taken the host records the rider, tells every recipient with the play state, and the run owes the party a wreck on the next island. On the taker's own peer the note inside opens in the sign-note card, in the game's language, and stays open until they close it; when it closes, that peer's libreta writes one line for the find. Every rider's crossing line says a bottle was fished out. Solo: one offline rider takes it, reads it and nothing is sent.

#### Scenario: Solo fishes it out and reads it
- **GIVEN** a solo run offline and a crossing whose plan holds a bottle
- **WHEN** the rider takes it
- **THEN** their inventory is unchanged, the sign-note card shows the note, and after they close it the libreta holds the line of the find

#### Scenario: Rare and reachable
- **GIVEN** 200 raft plans rolled from seeds 0 to 199
- **WHEN** their beats are read
- **THEN** between 5 and 60 hold a bottle, none holds two, and each bottle lies in a flotsam lane

#### Scenario: One a run
- **GIVEN** a run that has found its bottle
- **WHEN** the host rolls a plan that would hold one
- **THEN** the plan it sends holds none

#### Scenario: Solo, none on the last crossing
- **GIVEN** a solo player leaving the journey's last island on a seed whose dice put a bottle in the plan
- **WHEN** the crossing starts
- **THEN** its plan holds no bottle, and every other beat is where the dice put it

### Requirement: False lights
On the run's last crossing, and on no other, lights SHALL show on the horizon from 55 % of the crossing's length (data). The true shore's lights stand on the line the vessel sails, burn steady, are shown to every rider and stay until the crossing ends. From 55 % to 85 % of the length, false lights stand 5 tiles off the line on one side, dealt from the run's seed and the crossing's number (about as many runs east as west) and the same on every peer, and flicker; each peer SHALL draw them only while its own player is alive and has Ánimo of 80 or more or is seeing things. A course mark sits under the lights that peer's player trusts: under the false ones while they are drawn, else under the true ones. With "Reducir destellos" on the false lights do not flicker: one of them is out and another one each second, so they are still told from the true ones. All of it SHALL stand where no window of the HUD is, wherever the vessel sits on its way, with a low line of land behind the true lights and none behind the false ones. The lights are drawing only and nothing about them is sent.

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

### Requirement: Swell beats in the plan
The crossing plan SHALL know a beat kind SWELL that names the side it comes from (west or east) and rides no lane. The host's roll adds swells to a vessel's plan by the swell tuning's chance (more with each ramp stage, at most the tuning's count a crossing), each in the middle of a gap between two beats that leaves the pacing's minimum gap on both sides, not before the calm start plus the swell's warning, not from a squall's hit to the end of its blow, and not after the reef line. A route whose riders swim gets none. The roll takes no draw from the crossing's own generator: the beats a seed rolled before are unchanged. A swell travels in the plan like any beat; a client refuses one with a lane or a side that is not 0 or 1.

#### Scenario: Plans keep their pacing
- **GIVEN** 60 raft plans rolled from seeds 0 to 59
- **WHEN** their beats are read
- **THEN** no plan has more than one swell, between a fifth and four fifths have one, no two beats are closer than the minimum gap, and no swell falls in the calm start or a squall's blow

#### Scenario: Swimmers meet none
- **GIVEN** plans rolled for a swimmers' route
- **WHEN** their beats are read
- **THEN** none is a swell

### Requirement: Golpe de mar
A swell SHALL be called the tuning's lead (6 s; a lookout adds the vigía's lead) before it lands: the riders' HUD line names its side and a crest is drawn moving in from that side to the deck. While it is coming, a rider aboard and untied is offered a hold at the lashings (the shared deck's centre; a board's own middle, for its rider) above the other jobs in reach but a fin to shoo and what has just fallen from a hand, which stand level with it ("Which job a press takes"); they hold on while interact stays held within reach and let go when it comes up. While they hold on, their line says not to let go until it passes; letting go brings the call back. A rider tied down reads that they will hold as they are, and is not offered to untie from the call until the swell lands. When the swell lands, the host shoves the vessel the tuning's distance (2.5 tiles) away from the swell's side within the paddling limit; throws into the water, over the side the swell runs to, every rider aboard who is neither tied down nor holding on (for at least the tuning's minimum); and takes the tuning's hit (12, less the run's Experiencia level's share as every hit on the shared raft) from a shared vessel only if no rider aboard held on or was tied. On a board route each board whose rider did not hold on takes the board hit (8), and that rider goes in on the lee side of their own board. Whoever swims there already does not change the side. A vessel that the swell broke has no side to go over: its riders drop where they stand. The host sends who holds on and each landed swell's swept riders with the play state. Every number is data (`swell_tuning.tres`). Solo: one rider's own hold saves themselves and the raft. Party: each rider saves themselves, and one rider holding on or tied saves the raft; no rider needs another.

#### Scenario: Solo holds on
- **GIVEN** one offline rider at the lashings on a raft at 100 and a swell from the west landing at 20 s
- **WHEN** they hold interact from 18 s until it has landed
- **THEN** they are aboard, the raft is at 100 and it has been shoved east

#### Scenario: Solo does not
- **GIVEN** the same raft and a swell from the east
- **WHEN** the rider does nothing
- **THEN** they are in the water, the raft is at 88 and it has been shoved west

#### Scenario: Letting go early does not count
- **GIVEN** a rider who held on from 16 s and let go at 18 s
- **WHEN** the swell lands at 20 s
- **THEN** they are in the water and the raft took the hit

#### Scenario: A tied rider is safe
- **GIVEN** one rider tied down
- **WHEN** the swell lands
- **THEN** they are still tied, the raft took no hit and it has been shoved

#### Scenario: One hand saves the raft
- **GIVEN** two riders, one holding on at the lashings and one at the paddle
- **WHEN** the swell lands
- **THEN** the first is aboard, the second is in the water and the raft took no hit

#### Scenario: Boards
- **GIVEN** two riders on boards, one holding on
- **WHEN** the swell lands
- **THEN** the other rider is in the water and only their board took the board hit

#### Scenario: Solo, told to keep holding
- **GIVEN** one offline rider at the lashings and a called swell
- **WHEN** they hold interact
- **THEN** the row reads "¡No te sueltes hasta que pase!" until the swell lands, or the call again if they let go

#### Scenario: Solo, tied, holds the key all the same
- **GIVEN** one offline rider tied down and a called swell
- **WHEN** they hold interact at the lashings
- **THEN** they stay tied, the swell passes over them and the raft takes no hit

#### Scenario: Solo, eased by Experiencia
- **GIVEN** one offline rider on a raft at 100, at Experiencia level 8 (40 % less to every hit), who does nothing
- **WHEN** the swell lands
- **THEN** the raft is at 92.8

#### Scenario: Solo, thrown the way it runs
- **GIVEN** one offline rider on the west half of a raft, not holding on, and a swell from the west
- **WHEN** it lands
- **THEN** they are in the water past the raft's east side, at the height they stood; from the east it is the west side

#### Scenario: Two at once
- **GIVEN** two riders, one of them swimming at the raft's east side, the other on deck not holding on
- **WHEN** a swell from the west lands
- **THEN** the second goes in on the east side too, a head's width beside the first

### Requirement: A bundle floats
A sealed bundle (`jaba_amarrada`) SHALL never be lost to a fall into the sea: its item is flagged `kept_overboard`, so a rider who falls in with it in hand still holds it, with everything inside, where a loose item would float away. Solo is the same rule.

#### Scenario: Solo falls in with the bundle in hand
- **GIVEN** one offline rider on a crossing with a bundle in hand
- **WHEN** they are thrown into the sea
- **THEN** the bundle is still in their inventory with what was tied up in it

### Requirement: What the sea takes
When a rider goes from a deck into the water on a crossing, the host SHALL take the item in that rider's hand (the whole stack of their held slot) out of their inventory and set it afloat, unless the hand is empty or the item never drops (a keepsake, an item whose data sets `kept_overboard`, or gear the rider is wearing, whose slot may still be the selected one). The floating thing lies astern of the rider's deck in the lane they fell in, falls slowly further astern, and after the tuning's float time (6 s) sinks and is lost. A swimmer who comes within the touch distance takes it back with the uses and freshness it had; a rider aboard takes it with a short hold while it floats within reach of the deck. Riders who start a crossing in the water drop nothing. What a rider is given on a crossing and has no room for (an encounter's gift, a landed fish, fish pulled from a mat, what an item leaves when it is spent: crafting-inventory "A remainder with no room") SHALL float the same way beside their deck, theirs to take back by the same rules, and nothing given SHALL be lost unseen. What a rider throws over to make room (crafting-inventory "Setting a stack down") SHALL float the same way, with the splash of anything that falls in; its fish-out hold SHALL come before the lashing and the paddles, which are always in reach, SHALL give way to what the sea brings (flotsam, a leak, a fish on the line, a swimmer to pull, a fin), and is offered only while the bag has room for it. The host owns the floating things and the inventories and sends what floats with the crossing's play state; a client draws only valid rows. Every number is data (`overboard_tuning.tres`). Solo: the lone rider chases it by swimming or climbs back and lets it go; no rule needs a second rider.

#### Scenario: Solo falls in and the item floats astern
- **GIVEN** one offline rider on a raft holding a rope
- **WHEN** they are thrown into the water
- **THEN** the rope is gone from their inventory, one thing floats astern of the deck in the lane they fell in, and their line says it slipped their hand

#### Scenario: Solo climbs back and it sinks
- **GIVEN** that rope afloat
- **WHEN** 6 s pass without the swimmer touching it
- **THEN** nothing floats, the rope is not in the inventory, and the line says the sea took it

#### Scenario: Solo chases it
- **GIVEN** a machete with 7 uses left afloat
- **WHEN** the swimmer reaches it
- **THEN** the machete is back in their inventory with 7 uses left and nothing floats

#### Scenario: The knife and keepsakes stay
- **GIVEN** one offline rider holding the knife
- **WHEN** they fall in
- **THEN** the knife is still in their inventory and nothing floats

#### Scenario: A mate fishes it out
- **GIVEN** two riders on a raft, one at the stern, the other falling in beside them with a rope in hand
- **WHEN** the one aboard holds interact on the floating rope for the fish-out hold
- **THEN** the rope is in that rider's inventory

#### Scenario: A worn life vest stays on
- **GIVEN** one offline rider wearing the life vest, with its slot still selected
- **WHEN** they are thrown into the water
- **THEN** the vest is still worn and nothing floats; carried in hand and not worn, it floats astern like anything else

#### Scenario: Solo, a gift and a full bag
- **GIVEN** one offline rider on a raft with every slot full
- **WHEN** they free the turtle
- **THEN** her net floats astern of the deck, and once they make room a hold on it puts it in the bag

#### Scenario: Solo throws a rope over beside a coconut
- **GIVEN** one offline rider at the rail with a full bag and a coconut and the rope they threw over both within reach
- **WHEN** they hold interact
- **THEN** the coconut goes in the bag and the rope floats on till it sinks

#### Scenario: Solo changes their mind
- **GIVEN** one offline rider at the stern rail who threw their pliers over 2 s ago
- **WHEN** they hold interact
- **THEN** the pliers are back in the bag with the uses they had, and nobody is tied down

#### Scenario: A mate wants it
- **GIVEN** two riders on a raft
- **WHEN** one throws a rope over and the other holds interact on it before it sinks
- **THEN** the rope is in the other's bag

### Requirement: Stern line
A crossing on a shared deck SHALL have a hand line at its stern, aboard at the start. A rider aboard and untied who carries an item with the line-fishing capability pays it out with a held action (1 s); it then trails until the crossing ends or it parts. The host rolls 1 or 2 bites a crossing (the tuning's range), apart from each other and from the crossing's ends, without taking a draw from the crossing's own generator. A bite while the line trails is called on every rider's HUD, and only a rider who carries such an item, or who crosses alone, SHALL be sent to the stern by it, and nobody who lies there with no strength: anybody else reads that something is biting there. It waits the bite window (6 s) for a rider to take the line; otherwise the fish is gone and the line still trails. A bite while the line is aboard passes unseen. With a fish on, a rider holding interact at the line reels and one who lets go eases; the fish rests and runs in turn, starting with a rest. Reeling during a rest brings the fish in; reeling during a run brings nothing in and loads the line; easing unloads it, and during a run the fish takes a little back. A line loaded to the top parts: the fish is lost, the line item loses the tuning's uses and the line is aboard again. A fish brought all the way in is landed: the tuning's catch (2 raw fish) goes to the rider who landed it and the line item loses 1 use. A fight longer than the tuning's limit is lost. The line that tells a lost fish or a parted line SHALL name whoever reeled last since the bite to everybody but them ("Se le soltó a Yadira."); with nobody known it names nobody. A fish that does not fit in the bag floats beside the deck ("What the sea takes"). Each level of Pesca SHALL shorten the pay-out hold and bring the fish in by as much as it speeds fishing ashore. Boards and swimmers have no line. The host owns the line's state and sends it with the play state; every number is data (`troll_tuning.tres`). Solo: one rider pays out, reels and eases alone; the trailing line needs no hand.

#### Scenario: Solo lands a fish
- **GIVEN** one offline rider on a raft with a fishing line, the line paid out, and a bite at 10 s
- **WHEN** they take the line, hold interact while the fish rests and let go while it runs
- **THEN** the fish is landed, 2 raw fish are in their inventory, the fishing line has 1 use less and the line still trails

#### Scenario: Solo reels through the runs
- **GIVEN** the same bite
- **WHEN** they hold interact without letting go
- **THEN** the line parts, no fish arrives, the fishing line has 3 uses less and the line is aboard

#### Scenario: Two riders, one line
- **GIVEN** two riders of one raft, Yadira with a fishing line in her bag and the other with none, and the line trailing
- **WHEN** a fish bites and she reels until the line parts
- **THEN** she reads "¡Picó! ¡Al cordel, a popa!" and "¡Se partió el nylon! Afloja si tira.", and the other "¡Picó algo en el cordel de popa!" and "¡A Yadira se le partió el nylon!"

#### Scenario: Solo reads as before
- **GIVEN** one offline rider whose line trails
- **WHEN** a fish bites and gets away
- **THEN** they read "¡Picó! ¡Al cordel, a popa!" and "Se soltó. Ese no era pa' ti."

#### Scenario: Nobody answers
- **GIVEN** the line trailing and a bite
- **WHEN** 6 s pass with no rider at the line
- **THEN** the fish is gone and the line still trails

#### Scenario: No line, no fishing
- **GIVEN** a rider who carries nothing that line-fishes
- **WHEN** they stand at the stern
- **THEN** the line is not offered to them

#### Scenario: Solo, a practised fisher
- **GIVEN** one offline rider with Pesca 3, told that he fishes that much faster, and one with none
- **WHEN** each pays out the line and lands a fish
- **THEN** the first does both in less time

### Requirement: Blood in the water
A landed fish SHALL draw a shark through the crossing's shark passes: the host adds a shark pass the tuning's delay (8 s, never less than the shark's warning lead) after the landing, and calls off any pass of the plan that was still to come and not yet warned. No pass is added while a fin already circles, when the tuning's count for the crossing (1) is spent, or when the crossing would end first. The added pass is warned, shooed and resolved exactly as a pass of the plan. It is appended after the plan's sorted beats on every peer, so the indexes that name fins, shooed passes and taken flotsam do not move; a joiner's snapshot keeps the same order.

#### Scenario: Solo draws a shark where none was coming
- **GIVEN** a plan with no shark pass and a fish landed at time T
- **WHEN** the crossing runs on
- **THEN** a fin is warned before T + 8 s and the pass strikes the raft at T + 8 s unless it is shooed

#### Scenario: The plan's shark comes sooner
- **GIVEN** a plan with a shark pass at 70 s and a fish landed near 15 s
- **WHEN** the crossing runs to 80 s with the new fin shooed
- **THEN** the pass at 70 s never showed a fin or struck, and the raft took no shark hit

#### Scenario: Host and client agree on the new pass
- **GIVEN** a host and a client on one raft
- **WHEN** the host draws a shark
- **THEN** the client's plan holds the same pass at the same index and shows its fin

### Requirement: A tube on the body
An item listed in `game/resources/floats.tres` (the inner tube) SHALL float a player while it is the item in their hand, and only then. A rider who falls in with it in hand keeps it. While they are in the sea the energy they pay to keep up with the vessel and the health they lose with no energy are multiplied by the row's factors (0.5 each), and the hold that brings them aboard, their own climb or a teammate's pull, by its hold factor (0.5: 1.5 s alone, 1 s pulled). In any water the wearer's own speed is multiplied by the row's swim factor (0.75). Carried but not in hand, or lashed to the raft, it does none of this. The host applies the factors; the HUD's hold ring reads the same hold. Solo: a lone swimmer has nobody to pull them, and the tube halves the climb they must do alone.

#### Scenario: Solo climbs back with the tube
- **GIVEN** one offline rider with an inner tube in hand who was thrown into the sea beside the raft
- **WHEN** they hold interact at the deck's edge
- **THEN** they are still in the water at 1.3 s and aboard at 1.5 s, and the tube is still theirs

#### Scenario: The water takes half
- **GIVEN** a solo swimmer who lost E energy in 5 s with no tube
- **WHEN** they swim 5 s more with the tube in hand
- **THEN** they lose E / 2

#### Scenario: A tube in the pack floats nobody
- **GIVEN** a swimmer carrying an inner tube that is not the item in hand
- **THEN** the drain and the climb are the ordinary ones

### Requirement: Lashings that hold
A raft that set out whole SHALL NOT be lost to the lashing wear alone (la-travesia "Lashing wear on arrival"). A raft is whole when the integrity it set out with is at least `lashing_hold_fraction` (0.9) of its maximum, fittings included. For such a raft the wear stops at `lashing_wear_floor` (10), or at what the crossing left when that is less; above the floor the wear is unchanged. A raft that set out with less, or whose starting integrity is not known, wears to 0 and is lost as before, and a raft the sea itself brought to 0 is lost whatever it set out with. The crossing's result carries what the raft set out with. Both numbers are in `crossing_tuning.tres`; a 0 in either turns the rule off. With exactly 1 player the same holds.

#### Scenario: Solo, a whole raft takes a rock and a squall
- **GIVEN** a 1-player run whose raft sets out from island 5 (stage 3) at 100 of 100 and ends the crossing at 30
- **WHEN** the player arrives on island 6
- **THEN** the beached raft is at 10

#### Scenario: A raft that set out mended to 80
- **GIVEN** a raft that sets out from island 5 at 80 of 100 and ends the crossing at 30
- **WHEN** the party arrives
- **THEN** no raft is beached

#### Scenario: Less than the floor
- **GIVEN** a raft that set out whole and ends its crossing at 4
- **WHEN** the party arrives
- **THEN** the beached raft is at 4

#### Scenario: A fitted raft
- **GIVEN** a raft whose maximum is 115
- **WHEN** it sets out at 104, and another time at 103
- **THEN** the first counts as whole and the second does not

### Requirement: The cajón crosses with the raft
A launch SHALL take the locker's stacks off the raft. The host SHALL hold them at sea, where food keeps turning. On landing they SHALL be in the beached raft's locker. If the raft came ashore but the landing wore it to nothing, they SHALL lie on the land round the site ("Salvage from a raft lost to the landing"). If no raft comes ashore (wrecked at sea), they SHALL be lost.

#### Scenario: A lone player's cocos reach the coast cay
- **GIVEN** exactly one player, offline, launching the sandbar's raft with the cajón holding 3 cocos and a raw fish
- **WHEN** the crossing ends intact at the coast cay
- **THEN** the beached raft's locker holds the 3 cocos and the fish

#### Scenario: A wrecked raft takes the cajón down
- **GIVEN** a raft launched with a stocked cajón
- **WHEN** its crossing ends broken
- **THEN** nothing is beached and nothing of the locker remains

### Requirement: Fishing boat profile
The fishing boat's crossing SHALL be a shared vessel of integrity 200 that is not beached on arrival, lasting 60 to 75 s, with the shark chance ×0.5, squall damage ×0.5 and no event that dumps its riders. The strip SHALL name it "Barco" ("Boat") and the tie-down and climb prompts "al barco" ("to the boat", "aboard the boat").

#### Scenario: The boat's own words
- **GIVEN** a crossing on the fishing boat
- **WHEN** a rider stands at its lashing
- **THEN** the prompt reads "[E] Amarrarse al barco"

### Requirement: Riding a current
A route whose `current_tiles_per_s` is above 0 (the tarp sail's trade wind, the Gulf Stream) SHALL be pushed east by it times its drift factor, on any distance band: fully while no living rider is aboard, at 0.25 of it while any rider is aboard (steering), and not at all while a navigator is aboard (a Maestro, a rider with Navegación 2, or a rider carrying both the compass and the charts, read as something that steers (STEER) and something that reads the stream (NAVIGATE_STREAM), so any item with those capabilities counts; the broken compass and the map without north carry neither and never count). From a squall's warning to the end of its blow, a set sail SHALL be pushed at three times the push whatever is aboard. The host keeps the offset, sends it in the play state and records it in the result; it never passes the route's `overshoot_tiles`. A crossing whose offset reaches that line is carried past the island: every living rider loses 30 energy, the riders land on the next island, and the vessel is never beached. Drift never makes a crossing longer. The same holds with exactly 1 player.

#### Scenario: Solo steers the tarp sail
- **GIVEN** one rider aboard the tarp sail with no navigator
- **WHEN** 10 s pass
- **THEN** the drift is 2.5 tiles

#### Scenario: A squall catches the sail
- **GIVEN** one rider with compass and charts aboard the tarp sail, the sail set, a squall warned
- **WHEN** 5 s pass in the squall's window
- **THEN** the drift grows 15 tiles, and stops growing once the sail is furled

#### Scenario: Carried past the island
- **GIVEN** a crossing whose drift reaches its line
- **WHEN** it ends
- **THEN** the result records the line, the rider has 30 less energy, and the next island's raft site is empty

### Requirement: The fogón goes to sea
A raft fitted with the fogón SHALL carry its stove onto the crossing's deck as it was on the beach when the route started: lit or cold, with its burn time left, and with the pot and its raw stew. A launch SHALL NOT spill the pot. A lit stove SHALL keep burning at sea until its burn time runs out. A broken raft SHALL take the stove and the pot down. The same holds with exactly 1 player.

#### Scenario: The burn keeps counting
- **GIVEN** a 1-player raft crossing whose stove came aboard with 3 s of burn left
- **WHEN** 3.5 s pass
- **THEN** the stove is out and the stew is still in the pot

#### Scenario: Only the fogón fitting brings a stove
- **GIVEN** a 1-player raft crossing with no fogón fitting
- **WHEN** it starts
- **THEN** its deck has no stove point

### Requirement: Eating from the pot at sea
A rider aboard and untied SHALL be able to hold interact at the stove's point to eat one portion from the pot. The first portion SHALL cook the stew into the dish the pot's table gives, and SHALL need the stove lit. The other portions SHALL stay in the pot for any rider aboard. A portion SHALL give the dish's food plus the tuning's morale (none for the bad dish). No inventory SHALL change, except that whoever eats the first portion gets what the food put in leaves (the empty can, the conch's shell): this is the one exception to "Items still cannot be used at sea" (docs/GAME_DESIGN.md §8).

#### Scenario: A lone player eats at sea
- **GIVEN** exactly one player, offline, on a raft crossing fitted with the fogón, its stove lit with 2 raw fish in the pot
- **WHEN** the player, aboard and untied, holds interact at the stove for 1 s
- **THEN** the stew is cooked into 2 portions, the player eats one (hunger and morale rise), one waits in the pot, and the player's inventory is unchanged

#### Scenario: A tied rider does not eat
- **GIVEN** a 1-player raft crossing with the stove lit and a stew, the rider tied down
- **WHEN** the rider's options are read
- **THEN** the stove offers them nothing

### Requirement: The squall douses the fogón
The squall's hit SHALL put the stove out. The pot SHALL keep its contents, and the stove SHALL NOT be relit at sea. The same holds with exactly 1 player.

#### Scenario: The squall douses the stove
- **GIVEN** a 1-player raft crossing with the stove lit and a raw stew in the pot
- **WHEN** the squall hits
- **THEN** the stove is out, the stew is still in the pot, and no portion can be eaten

### Requirement: The fogón at sea on every peer
Every peer SHALL see the stove lit or out, the pot's stew and the portions left. The host SHALL resolve a client's hold at the stove.

#### Scenario: A client eats from the host's pot
- **GIVEN** a host and a client on a raft crossing fitted with the fogón, its stove lit with a raw stew
- **WHEN** the client's rider holds interact at the stove
- **THEN** the host feeds that rider, and the client shows the stove, the portion left and the douse that follows

### Requirement: The fogón lands with the raft
On landing, the beached raft's stove SHALL take back what its crossing left: lit with its burn time left or cold, the pot with its raw stew, and the portions of a stew cooked at sea laid as the dish beside the stove. If no raft comes ashore, it SHALL be lost.

#### Scenario: A lone player lands with the stove burning
- **GIVEN** exactly one player, offline, who lights the sandbar raft's fogón, sets the pot with 2 raw fish, launches and eats one portion at sea
- **WHEN** the crossing ends intact at the coast cay
- **THEN** the beached raft's stove is still lit with less burn time left, the pot is on it, and the remaining portion lies by it

#### Scenario: A stew nobody ate lands raw
- **GIVEN** exactly one player, offline, launching with a lit fogón and 2 raw fish in its pot
- **WHEN** the crossing ends intact without anyone eating
- **THEN** the pot on the beached raft's stove holds the 2 raw fish and can be cooked there

### Requirement: Drift seen at sea
On a route that drifts, every peer SHALL draw the crossing's sea and its crests slid west under the vessel by the drift's offset, wrapped so the water never shows a seam, so a vessel pushed east is seen carried over the water. The look SHALL never move the deck, the riders, the hazards or any point. A route with no current SHALL never slide. The same holds with exactly 1 player.

#### Scenario: A lone rider's raft slides east
- **GIVEN** exactly one player, offline, aboard a tarp-sail raft in the trade wind
- **WHEN** 2 s pass
- **THEN** the drift's offset is above 0, and the sea and the crests are drawn slid west by it

#### Scenario: The coast raft's sea stands
- **GIVEN** a 1-player raft crossing on the coast route
- **WHEN** 5 s pass with the rider in the water
- **THEN** the drift's reason is none and the sea is not slid

### Requirement: Drift reason on every peer
The drift's reason (no current, the whole push, the steered share, held by a navigator, the wrong wind) SHALL be the host's and SHALL reach every peer in the crossing's play state as soon as it changes. A client SHALL run the offset forward at that reason's rate between messages, never past the overshoot line, and SHALL take the host's offset on every message. A malformed reason SHALL be ignored.

#### Scenario: A client hears the reason change
- **GIVEN** a host and a client on a Gulf Stream crossing with a navigator aboard
- **WHEN** the navigator loses what made them one
- **THEN** the client's drift reason turns to steered and its offset grows between messages, staying with the host's

### Requirement: Drift gauge on the crossing HUD
On a route that drifts, the crossing HUD's strip SHALL grow a drift gauge under its track that fills east with the share of the way to the overshoot line, orange and then alert red at the tuning's warn share, and the line row SHALL move down under the grown strip. On a route with no current the strip SHALL be as before.

#### Scenario: The coast strip is unchanged
- **GIVEN** a 1-player raft crossing on the coast route
- **WHEN** the HUD lays out
- **THEN** the strip has its usual rect and no drift gauge

### Requirement: Overshoot warning line
While the vessel is still pushed and has drifted at least the warn share, the crossing HUD's line SHALL say "¡Nos vamos pa'l este!". When a navigator aboard starts holding the course it SHALL say "¡Rumbo aguantao, asere!" for the usual line time (one of several ways). When the course is lost because that navigator went overboard, and they hold it again once back aboard, it SHALL say so in other words («De vuelta arriba, y la corriente haciéndose la boba.», several ways): nobody is cheered for the steering who just fell in. Those words are for a navigator, for whoever crosses alone, and for anybody else who was in the water while nobody held the course; the others, who never left the deck, read the first ones, and whoever is still in the water reads neither. No warning SHALL show while the course is held. The drift line SHALL come after every other line, the warning and the first way of holding the course SHALL fit one row (at most 29 characters), and every other way two. The same holds with exactly 1 player.

#### Scenario: A lone rider is warned and a navigator cancels it
- **GIVEN** exactly one player, offline, steering a tarp-sail raft just short of the warn share
- **WHEN** the raft drifts past it, and then the rider takes the compass and the charts
- **THEN** the line says "¡Nos vamos pa'l este!" and the gauge is alert red, then "¡Rumbo aguantao, asere!", then nothing once the tell's time is up, and the raft drifts no more

#### Scenario: Solo, back aboard
- **GIVEN** one offline navigator holding the course on a raft in the Gulf Stream
- **WHEN** they fall in and climb back aboard
- **THEN** the line says they are back aboard and that the current gained nothing by it, and not "¡Rumbo aguantao, asere!"

#### Scenario: The one who stayed dry
- **GIVEN** two riders of one raft in the Gulf Stream, one of them the navigator
- **WHEN** the navigator falls in and climbs back aboard
- **THEN** the navigator reads that they are back aboard, and the other "¡Rumbo aguantao, asere!" or another way of it

### Requirement: The cutter closes the coast
The host SHALL add one cutter beat to the plan of a crossing that closes an act its tuning lists (the coast), in a window no other beat shares, clear of a squall's blow. When no window fits, no cutter SHALL come, and if a squall was the reason the riders SHALL be told the cutter stayed in port. A squall is the reason only on a crossing long enough for the cutter without it: where a tow or the motor left no room, no cutter comes and nothing is said.

#### Scenario: The crossing out of the coast meets the cutter
- **GIVEN** a party on the coast cay, the last island of act 1
- **WHEN** it launches for the first reef
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window

#### Scenario: Other crossings do not
- **GIVEN** a party on the sandbar or on a reef inside act 2
- **WHEN** it launches
- **THEN** the plan holds no cutter beat

#### Scenario: Solo, a tow too short for the cutter
- **GIVEN** exactly one offline player on the coast cay whose crossing a tow cut to 32 s, with a squall rolled for 70 s
- **WHEN** it launches
- **THEN** no cutter comes, and no line says that one stayed in port

### Requirement: The cutter's sweep
The riders SHALL be warned when the crossing starts and again before the sweep, by the cutter's light and its loudhailer. During the sweep, a beam SHALL swing from the cutter's side to just past the vessel's line. The vessel SHALL be spotted after its lit time only while a rider aboard is untied and out of the water.

#### Scenario: A lone rider ties down
- **GIVEN** one offline player on the raft, tied down before the sweep
- **WHEN** the beam passes over the raft
- **THEN** the raft is not spotted and the crossing goes on

#### Scenario: A lone rider paddles to the dark side
- **GIVEN** one offline player paddling to the side away from the cutter, past the beam's reach
- **WHEN** the sweep runs
- **THEN** the raft is never lit and is not spotted

### Requirement: The cutter's chase and ram
A spotted vessel SHALL be chased for the chase time, and then rammed unless it is on the dark side, past the beam's reach. A ram SHALL capture every living rider and end the crossing as caught, and the existing capture rules SHALL decide the rest: La captura, then a release or a restart of the previous island with nothing beached.

#### Scenario: A lone rider who ignores it is sent back
- **GIVEN** one offline player standing aboard while the beam sweeps
- **WHEN** they do nothing
- **THEN** they are captured, the crossing ends caught, and La captura plays

#### Scenario: Spotted, but gone into the dark
- **GIVEN** a spotted raft
- **WHEN** a rider paddles it to the dark side before the chase ends
- **THEN** the cutter loses it and the crossing goes on

#### Scenario: A capture after a ram is staged where it happens
- **GIVEN** a host and a client, one rammed while the other was ashore
- **WHEN** a squad on the island captures the other, leaving nobody free
- **THEN** La captura plays before the island and its boat, not the sea and the cutter

### Requirement: The cutter on every peer
The cutter's phase, lit time, spot time and outcome SHALL travel in the crossing's play state. Every peer SHALL draw the beam from the beat and the crossing clock. A malformed state SHALL change nothing.

#### Scenario: A client sees the chase
- **GIVEN** a host whose cutter spotted the raft
- **WHEN** a client applies the host's play state
- **THEN** the client's cutter is chasing, with the same spot time

### Requirement: The Strait
The host SHALL build the final crossing's plan as the Strait: a last stretch put in before the reef line, which stays last; a squall when the sky brought none and its warning fits; at least two shark passes; and the cutter's last pass in the last stretch. The HUD SHALL open the final crossing with a line naming what comes. A squall the crossing rolled SHALL keep its own time and its warning's, wherever a tow or the motor left the reef line: the sky brings it, and the last stretch moves the reef line and not the sky. Every other crossing SHALL be left as rolled.

#### Scenario: A lone balsero answers every beat
- **GIVEN** one offline player on the final crossing's raft
- **WHEN** they tie down for the squall and the cutter's sweep and shoo each fin
- **THEN** the crossing ends with the raft whole, nobody caught, and the party lands

#### Scenario: The Strait's plan
- **GIVEN** a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 150 s, holds a squall, two shark passes and the cutter's last pass, and its reef line comes last

#### Scenario: Solo, towed into the Strait under a squall
- **GIVEN** exactly one offline player on the final crossing with a squall rolled for 62 s, and a tow that cut the crossing to 48 s
- **WHEN** the host builds the Strait
- **THEN** the crossing lasts 78 s and the squall still comes at 62 s, 60 s after its warning, not at 92 s

### Requirement: The Gulf Stream on the final crossing
On the final crossing, every peer SHALL give a vessel with less current of its own the Strait's current, from what it already knows (the session's island keeper). The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, and the overshoot costs energy on landing. Swimmers' routes SHALL keep their own.

#### Scenario: A raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by the steered share of the Strait's current

### Requirement: The cutter's sprite
The cutter SHALL be drawn from a sprite sheet made by the art pipeline (`tools/art`). Its frames are side-on, with the bow toward the vessel, so the hull is mirrored on the east side:
- while called, its lamp blinks lit and dark;
- in the sweep, its lamp is lit;
- in the chase, its siren flashes;
- as it leaves, it trails its wake, its bow turned the way it goes.

It SHALL come in from beyond the picture's edge on its side from the frame it is called, and SHALL leave from where it lies, the sweep's place or beside the vessel after a lost chase, gathering way until no part of it is in the picture: never there, and never gone, in one frame.

Each frame is picked from the cutter's phase and the crossing clock, so every peer shows the same frame. The rows under its water line are cut like the deck's. The searchlight SHALL still be drawn in code under the hull: a cone from the sheet's lens pixel to the beam's lane, then the band down the sea. Solo the same.

#### Scenario: Solo, the cutter sweeps
- **GIVEN** one offline player on a crossing whose cutter comes from the east
- **WHEN** its sweep begins
- **THEN** the cutter's sprite shows mirrored at the east edge with its lamp lit, and the beam starts at its lens

#### Scenario: Solo, it comes and goes
- **GIVEN** one offline player on a crossing whose cutter comes from the east
- **WHEN** it is called, sweeps and passes without seeing them
- **THEN** its bow comes in over the picture's east edge, it lies at the side for the sweep, and it turns and leaves over the same edge

#### Scenario: Solo, a lost chase
- **GIVEN** one offline player whom the cutter chases and loses in the dark
- **WHEN** the chase ends
- **THEN** it leaves from beside the vessel, where the chase had brought it

### Requirement: Caridad's beam on the final crossing
While the run flag `caridad_lamp` is set, the final crossing SHALL carry the lighthouse's beam. Every peer SHALL work it out from the run flags it holds (the host's, mirrored to every client and to a joiner), with nothing more sent:
- the current the vessel rides, the Strait's or its own when that is as strong or stronger ("The Gulf Stream on the final crossing"), is pushed by the beam factor (data, 0.5): riders aboard still cut it and a navigator still cancels it; swimmers' routes keep their own;
- the opening of the final crossing gets one more page, after the others and lasting as long as each of them, saying the light behind the vessel holds the course, on every crossing whose current it eases and on no other: with the course held from the start nothing pulls the vessel, and the page is not shown ("The Strait with the course held");
- a beam sweeps the sea from beyond its south edge, on the line the vessel sails, back and forth about the north (data: period, sweep and width), pale at every hour, and through a night crossing it glints like the cutter's searchlight. The beam is drawing only.
Without the flag the final crossing is as before, and no other crossing changes. Solo: the same with one player; the flag is the one peer's.

#### Scenario: A lit raft in the Stream
- **GIVEN** one offline player aboard a raft on the final crossing, with `caridad_lamp` set
- **WHEN** 10 s pass
- **THEN** the raft has drifted east by half the drift the same raft makes in 10 s without the flag

#### Scenario: No lamp, no change
- **GIVEN** the final crossing without `caridad_lamp`
- **WHEN** it starts
- **THEN** the vessel rides the Strait's full current, the opening has its usual pages and no beam shows

#### Scenario: A client sees the same sea
- **GIVEN** a host and a client on the final crossing, the lamp lit on the host earlier in the run
- **WHEN** both work out the vessel's current
- **THEN** both give it half the Strait's push, and both draw the beam

#### Scenario: The opening says so
- **GIVEN** the final crossing with `caridad_lamp` set and an opening of two pages
- **WHEN** the crossing has run for the time of two and a half pages
- **THEN** the opening shows its beam page

#### Scenario: Only the last crossing
- **GIVEN** `caridad_lamp` set and a crossing that is not the run's last
- **WHEN** it runs
- **THEN** its current is its route's own and no beam shows

#### Scenario: Solo, a route with a current of its own
- **GIVEN** one offline player on the final crossing by the Gulf Stream route (2 tiles/s of its own), with `caridad_lamp` set
- **WHEN** the crossing runs
- **THEN** the current pushes the vessel by 1 tile/s, and the opening shows its beam page

#### Scenario: Solo, a navigator needs no easing
- **GIVEN** one offline navigator who holds the course on the final crossing, with `caridad_lamp` set
- **WHEN** the opening runs
- **THEN** it has its two pages, none of them about the light behind, and the beam still sweeps the sea

### Requirement: The outboard
A raft fitting that sets `VESSEL_MOTOR_SHARE` (the *Fuera de borda*: 1 outboard and 2 rope, 20 s at the raft) SHALL push the raft over the first stretch of its crossing: when a crossing starts with it, the host cuts that crossing's plan by the fitting's share (0.35) by the rule of "The tow" (its stretch never comes, every later beat comes that much sooner, a squall keeps its time, and the cut leaves no less than the crossing tuning's `motor_min_left_s`, 20 s), before any peer receives it. Then the motor is spent: the fitting is not on the crossing's raft, its result or the next island's raft. A tow and a motor on the same crossing both cut it, the tow first. An outboard brought within reach of the raft's fitting job goes into it as a heavy find does (player-movement "Delivering a heavy find"). Clients never roll or change a plan. One offline player's crossing is pushed by the same rule.

#### Scenario: Solo, the motor pushes the first stretch
- **GIVEN** one offline player whose raft has the *Fuera de borda*, and a rolled plan 200 s long with beats at 40 s, 100 s and 160 s and no squall
- **WHEN** the crossing starts
- **THEN** the plan is 130 s long with beats at 30 s and 90 s, and the crossing's raft has no motor

#### Scenario: The motor is spent
- **GIVEN** a raft that crossed with the *Fuera de borda*
- **WHEN** it is beached on the next island and launched again
- **THEN** it has no motor and that crossing's plan is as rolled

#### Scenario: The tow and the motor
- **GIVEN** a run holding the boatman's tow flag and a raft with the *Fuera de borda*, and a rolled plan 200 s long
- **WHEN** the crossing starts
- **THEN** the plan is 200 × 0.65 × 0.65 = 84.5 s long and the tow flag is spent

### Requirement: The Miami fisherman on the Strait
When the run has met the Miami fisherman (any of the Strait's fisherman flags is set: `pescador_radio`, his answer on the VHF, `pescador_farol`, the buoy's lamp seen at night, `pescador_dron`, a wave the drone saw, or `pescador_concurso`, the radio contest won at El Loco's cave), the host SHALL build the final crossing's Strait with him in the last patrol's place (`docs/ISLANDS.md`, the final approach's threats: "one last patrol (or the Miami fisherman, if you met him)"):
- the cutter's last pass is not in the plan;
- a fisherman beat stands at the start of the last stretch, where the last pass would have been called;
- he tows the vessel over the first 20 s (data) of the 30 s last stretch: the reef line and the end come 20 s sooner, so the plan is 20 s shorter than the same Strait without him;
- the squall, the shark passes, the current and every other beat are those of the same Strait without him.

From the fisherman beat every peer's HUD SHALL show his pages in turn (his boat with no lights alongside, the line he throws; then that he lets go short of the reef, where closer in they would catch him, and that he asks nothing because his father came in '94), and the final crossing's opening SHALL name him instead of the last patrol. Every peer SHALL know him from the plan it holds; nothing more is sent. Without any of the flags the final crossing is as before, and no other crossing changes. Solo: the same with one player, whose flags are the one peer's.

#### Scenario: Solo, the fisherman takes the patrol's place
- **GIVEN** one offline player whose run set `pescador_radio`, and a rolled final crossing of 120 s
- **WHEN** the host builds the Strait
- **THEN** it lasts 130 s, holds a fisherman beat where the last stretch begins and no cutter beat, and its reef line comes last

#### Scenario: Without him, the Strait as before
- **GIVEN** the same rolled final crossing with none of the flags set
- **WHEN** the host builds the Strait
- **THEN** it lasts 150 s and holds the cutter's last pass, and no fisherman beat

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

### Requirement: A broken raft's tubes
When a raft breaks during a crossing, the first `wreck_floats` (2) riders in the water who wear no float SHALL cling to its inner tubes until the crossing ends or the raft floats again ("A broken raft floats once more"), a rider who drops and rejoins included. A clinging rider SHALL swim with the `raft_wreck` float row: keeping up costs half the energy and, with no energy left, drowning takes half the health per second. A rider wearing a float SHALL keep their own and take no tube. Other vessels SHALL leave no tubes.

#### Scenario: Solo, the lone rider clings
- GIVEN a 1-player run on a raft, offline
- WHEN a rock breaks the raft and the player is thrown in
- THEN the player clings to a tube and keeping up costs half the energy it would without one

#### Scenario: Solo, out of energy on the tube
- GIVEN a 1-player run whose player clings to a broken raft's tube with 0 energy
- WHEN 2 s pass
- THEN the player loses half the health a swimmer without a tube loses

#### Scenario: Four riders, two tubes
- GIVEN a 4-player run on a raft
- WHEN the raft breaks
- THEN the first two riders in rider order cling and the other two swim plain

#### Scenario: A rider rejoins
- GIVEN a host and a client, both clinging to a broken raft's tubes
- WHEN the client drops and rejoins before the crossing ends
- THEN they still cling to their tube

### Requirement: The line row shows a long line whole
The crossing HUD's line row SHALL show a line wider than the row whole, broken at its spaces into at most two rows, the row growing to two rows' height (under the drift gauge when one shows) and back to one row for a short line. Every line the row can show (the crossing text, the cutter's lines, the Strait's opening pages, the swell's, the stern line's, the overboard item's, the bottle's and the stove's sea lines, in both languages) SHALL fit two rows. The Strait's opening SHALL show page by page, the pages sharing its time in turn.

#### Scenario: Solo, the cutter warns as the crossing starts
- **GIVEN** a 1-player crossing that closes act 1, offline
- **WHEN** the cutter's warning shows
- **THEN** the whole line shows and nothing is cut from its ends

#### Scenario: Solo, the Strait's opening
- **GIVEN** a 1-player final crossing, offline
- **WHEN** it starts
- **THEN** the opening's first page shows in two rows, its second page halfway through the opening's time, and then the row is free

#### Scenario: A short line
- **GIVEN** a squall's first call on any crossing
- **WHEN** it shows
- **THEN** the row stays one row tall

### Requirement: The lure brings more bites
When the host rolls the stern line's bites at a crossing's setup, it SHALL multiply their count by the best line-fishing rate among the living riders (a lure carried: ×2), rounded, and place them apart from each other and the crossing's ends as before, as many as fit. With no lure aboard the roll is unchanged. Solo alternative: none needed; the lone rider's lure counts.

#### Scenario: Solo with a lure
- **GIVEN** 1 player, offline, on a raft crossing of 150 s, carrying a lure, with a stern line whose tuning rolls 1 bite
- **WHEN** the host rolls the bites
- **THEN** there are 2 bites, apart from each other and from the crossing's ends

### Requirement: A worn life vest keeps a rider afloat
A rider in the water at sea with no energy left SHALL take no drowning harm while wearing an item with FLOAT_AT_ZERO_ENERGY (the life vest). The vest is put on before the launch: item uses are refused at sea. Solo alternative: none needed.

#### Scenario: Solo in the water with no energy
- **GIVEN** 1 player, offline, in the water on a crossing with 0 energy, wearing the life vest
- **WHEN** 10 s pass
- **THEN** their health is unchanged, and without the vest it would fall

### Requirement: A broken raft floats once more
While a raft's shared deck lies broken (not a boat, a board or a swimmers' route), a rider in the water who is alive and carries `refloat_item` (driftwood) SHALL be offered "Reflotar la balsa" at the sunk deck when they and the friends in the water whose line is up carry `refloat_count` (2) of it between them; the host tells every peer how many there are. Holding interact for `refloat_hold_s` (4 s) makes the host take the 2 pieces, theirs first and then their friends', and float the raft again at `refloat_integrity` (20, never above its maximum): its deck is back under the riders with its toldo's shade and no leaks, nobody clings to its tubes any more, and riders climb aboard as usual. A raft floats again once a crossing; a second break is final. Driftwood a swimmer takes from the flotsam counts. When the raft breaks and can float again, the crossing's line says how ("¡Se desbarató la balsa! Vuelve con 2 maderas y flota, una vez na' más.") for twice a warning line's time, or for one to whoever is about to drown and has not the wood ("Drowning is named in time"); a rider alone who has not the wood reads instead how much they lack and to swim ("¡Se desbarató la balsa! Te falta madera pa' reflotarla (2). ¡A nadar!"); when it floats, the line says so ("¡Flota otra vez! Súbete, que no aguanta mucho."). Clients float the raft when the host's vessel value comes back above 0, and a joiner's snapshot carries whether the raft was floated already. Values live in `crossing_tuning.tres`. Solo: the lone rider floats the raft with their own wood and climbs back alone.

#### Scenario: Solo rider floats the raft
- GIVEN a 1-player run whose raft broke at sea, its rider in the water carrying 3 driftwood
- WHEN the rider holds interact for 4 s at the sunk deck
- THEN the raft floats at integrity 20, the rider carries 1 driftwood, the deck stands again, and a 3 s hold at its edge brings the rider aboard

#### Scenario: Not enough wood
- GIVEN a broken raft whose only rider in the water carries 1 driftwood
- WHEN the rider holds interact at the sunk deck
- THEN no re-float is offered, the raft stays broken and the rider keeps the piece, and the line at the break said "Te falta madera pa' reflotarla (1)"

#### Scenario: Wood from the sea
- GIVEN a broken raft whose rider in the water carries 1 driftwood
- WHEN a driftwood piece drifts by and the swimmer touches it, and then holds interact for 4 s at the deck
- THEN the swimmer took the piece and the raft floats again

#### Scenario: Only a raft
- GIVEN a broken fishing boat, a swimmers' route and a sunk board, each with a rider carrying 2 driftwood
- WHEN the crossing runs on
- THEN none of them is offered a re-float

#### Scenario: Both peers see it
- GIVEN a host and a client whose raft broke at sea, the client in the water with 2 driftwood
- WHEN the client holds interact for 4 s at the sunk deck
- THEN the host floats the raft at 20 and takes the client's wood, and the client shows the deck back and the raft floated once

#### Scenario: A joiner after a second break
- GIVEN a raft floated once that broke again
- WHEN a player joins mid-crossing
- THEN the joiner's raft is broken, floated once already, and offers no re-float

#### Scenario: A piece each
- **GIVEN** two friends in the water beside their broken raft, with 1 driftwood each
- **WHEN** either holds interact for 4 s at the sunk deck
- **THEN** the raft floats and neither has any driftwood left

### Requirement: Salvage from a raft lost to the landing
When the host lands the party by a crossing and the sturdiest intact raft ("Beaching by vessel": a raft route kept on arrival, not broken, not carried past the island) is worn to 0 by "Lashing wear on arrival", the raft SHALL leave its salvage (los-restos):
- The next island's fresh raft site SHALL hold the tuning's salvage as inputs already in (`CrossingTuning.salvage`: 2 inner tubes, 3 driftwood, 1 rope), never more of an input than the site asks and never an input it does not ask for. The work of the build is still all to do.
- What its cajón carried SHALL lie on the land round the site, one pick-up per stack on its own land cell a player walks to from the site, nearest first, each with the uses and freshness it had; a sealed bundle comes out opened, its stacks loose and its cloth beside them. Its fittings and stove are lost with it.
- Every peer's notice row SHALL read "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez." ("The raft came apart as it landed. What's left is there to build it again.") for 6 s, once.

Only the host decides and lays it; clients see the site's deposits through its sync (a joiner too) and the pick-ups through the spawner, and hear the notice from the host. A raft broken at sea, a raft that beaches with integrity left, a landing with no raft, and a capture's restart or release leave no salvage. With exactly 1 player the same holds.

#### Scenario: A lone player's raft comes apart on the coast cay
- **GIVEN** exactly one player, offline, whose raft set out at 50 of 100 and ends its crossing from the sandbar at 20
- **WHEN** the player lands on the coast cay
- **THEN** no raft is beached, the raft site holds 2 inner tubes, 3 driftwood and 1 rope with no work done, and the notice row reads "La balsa se desarmó al llegar. Lo que quedó 'tá ahí pa' armarla otra vez."

#### Scenario: The cajón's load comes ashore
- **GIVEN** that raft's cajón held a raw fish with 300 s of freshness, a knife with 25 uses and a sealed bundle of 2 cocos
- **WHEN** the player lands
- **THEN** the fish, the knife, the 2 cocos and the bundle's cloth each lie on their own land cell next to the site, and taken, the fish has 300 s of freshness and the knife 25 uses

#### Scenario: A broken raft leaves nothing
- **GIVEN** a raft whose crossing ends broken
- **WHEN** the party lands
- **THEN** the raft site is empty and nothing of its cajón lies on the island

#### Scenario: A client sees the same
- **GIVEN** a host and one client who both rode a raft that the landing wears to 0
- **WHEN** they land
- **THEN** the client's raft site holds the same salvage as the host's, the cajón's stacks lie on both peers, and each peer's notice shows once

### Requirement: The norte at sea
The host SHALL roll a crossing at the ramp stage of the island it leaves plus the stages of that island's norte level at the launch (`norte_tuning.tres` `crossing_stages`, one entry per level, never falling; 0 at level 0), so every per-stage step of "The ramp at sea" applies to the sum: the length (still never past the cap), the beat weights, the shark chance and the swell chance. The final crossing keeps its length rule and takes the rest. The level is read from the sky when the crossing is launched; a session without a sky rolls the island's own stage. A client never rolls. With exactly 1 player the same holds.

#### Scenario: Leaving the first reef at level 1
- **GIVEN** a solo raft crossing (60-90 s at stage 0) launched from island 3 (stage 1) at norte level 1, whose stages are 2
- **WHEN** the host rolls the crossing
- **THEN** it is rolled at stage 3: its length is within 84-114 s, the weights are flotsam 0.50, rock 0.21 and debris 0.29, and the shark chance is 0.8

#### Scenario: A calm launch
- **GIVEN** a raft launched at norte level 0
- **WHEN** the host rolls the crossing
- **THEN** it is rolled at the island's own stage, as before this change

### Requirement: Encounters at sea
On a raft crossing left from the coast cay (the journey's island 2) or later, each encounter in the crossing tuning (a castaway on a wrecked raft, a turtle tangled in a net, a dolphin pod, another raft) SHALL rarely drift down a lane by its own chance. Each SHALL name in its data the first island of the journey it may be met leaving; the ramp's stage, which is 0 on both opening islands, SHALL only add to its chance. A rider who takes it SHALL help it: every rider's Ánimo SHALL rise and that rider SHALL receive its gift (a thing from the castaway's wreck, the turtle's tangled net), which floats beside the deck when it does not fit in the bag ("What the sea takes"). A castaway or a turtle that drifts past the vessel untaken SHALL lower every rider's Ánimo; the pod costs nothing, and the other raft only a run that robbed it ("What was done ashore answers at sea"). The crossing SHALL show a line as each comes into sight, which says what it is and what can be done for it from the deck, and a line for either outcome, and clients SHALL mirror the host's outcome.

#### Scenario: A lone rider pulls the castaway aboard
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway
- **WHEN** they take the castaway from the deck
- **THEN** their Ánimo rises, they carry one more item, and the line says the castaway is aboard

#### Scenario: A lone rider leaves the castaway behind
- **GIVEN** the same crossing
- **WHEN** the castaway drifts past the vessel untaken
- **THEN** the rider's Ánimo falls and the line says the castaway fell behind

#### Scenario: A lone rider frees a tangled turtle
- **GIVEN** one offline player on a raft crossing whose plan holds a turtle in a net
- **WHEN** they take her from the deck
- **THEN** their Ánimo rises and they carry the tangled net

#### Scenario: A lone rider reaches out to a passing pod
- **GIVEN** one offline player on a raft crossing whose plan holds a dolphin pod
- **WHEN** they take it from the deck
- **THEN** their Ánimo rises and they carry nothing more

#### Scenario: Never off the sandbar
- **GIVEN** a crossing left from the sandbar
- **WHEN** its plan is rolled
- **THEN** it holds no castaway

#### Scenario: Solo, the second crossing can meet somebody
- **GIVEN** one offline player leaving the coast cay by raft, in a run whose seed deals that crossing a castaway
- **WHEN** they launch
- **THEN** the castaway drifts by, as on any later crossing, and nobody drifted by on the crossing before it

#### Scenario: Solo, somebody in the water
- **GIVEN** one offline player on a raft crossing whose plan holds a castaway, a turtle in a net or a dolphin pod
- **WHEN** it comes into sight
- **THEN** the line names it and says to get close to it, before it can be lost

### Requirement: The sargassum mat
A crossing MAY carry a sargassum mat down a lane, five tiles wide. Where it meets the vessel it SHALL open no leak and take no integrity; paddling SHALL be halved for 12 s, and the first rider aboard with room SHALL pull two raw fish from it; what does not fit in their bag, or all of it when nobody aboard has room, SHALL float beside the deck ("What the sea takes"). It SHALL cut no swimmer. The riders SHALL name it while it floats ahead.

#### Scenario: A lone rider is caught and fed
- **GIVEN** one offline player on a raft in a mat's lane
- **WHEN** the mat arrives
- **THEN** the raft is intact, paddling is half as fast for 12 s, and the player holds two more raw fish

### Requirement: The waterspout
On a crossing that has a squall, a waterspout MAY come down a lane: three tiles wide, called 20 s before it arrives with the side it bears down on. Where it meets the vessel it SHALL take 60 integrity (times the route's hazard factor); a vessel out of its lane SHALL take nothing.

#### Scenario: A lone rider paddles clear
- **GIVEN** one offline player on a raft, a waterspout called on the right
- **WHEN** they paddle left out of its lane before it arrives
- **THEN** the raft takes nothing

#### Scenario: Caught in the column
- **GIVEN** the same raft left in the waterspout's lane
- **WHEN** it arrives
- **THEN** the raft loses 60 integrity times the route's hazard factor

### Requirement: The radio brings the cutter
A crossing launched while a run flag the cutter's tuning lists in `radio_flags` is set (a passing boat's report) SHALL meet the cutter as a crossing that closes the coast does ("The cutter closes the coast"), whatever act it closes: one cutter beat in a window no other beat shares, or the in-port line when only a squall left no window. That launch SHALL spend every listed flag, on the host, whether or not a window fitted. The final crossing keeps the Strait's own cutter and gets no second one. With exactly 1 player nothing differs.

#### Scenario: Solo, reported at dawn, met at sea
- **GIVEN** exactly one offline player on the lighthouse key whose report flag `lancha_seis_aviso` is set
- **WHEN** they launch the raft for island 5
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window, and the flag is no longer set

#### Scenario: Unseen, no cutter
- **GIVEN** a party on the lighthouse key with no report flag set
- **WHEN** it launches for island 5
- **THEN** the plan holds no cutter beat

#### Scenario: Every peer meets it
- **GIVEN** a host and a client launching from a lighthouse key whose report flag is set
- **WHEN** the crossing starts
- **THEN** the client's plan holds the same cutter beat as the host's, and the flag is cleared on the client too

### Requirement: The Gulf Stream on mid and far crossings
On a crossing that leaves an island of the mid or far distance band (its chain's band, data: on the shipped journey islands 3 and 4 are mid and island 5 mid or far; a drawn island is the coast), every peer SHALL give a vessel with less current of its own the Gulf Stream's current (data, 1 tile/s), from what it already knows (the session's island keeper), once the crossing's plan is known, with nothing more sent. The built drift's rules SHALL apply: riders aboard cut it, a navigator cancels it, the vessel's own drift factor scales it, and the overshoot costs energy on landing and the vessel. Swimmers' routes and routes with as much current of their own or more SHALL keep their own. The final crossing keeps the Strait's current ("The Gulf Stream on the final crossing"). A crossing given the Stream SHALL open with a line naming it, for a time of its own (data): one of its ways while the course has nobody to hold it; with the course held from the start (a navigator aboard, or the party's position known), one of others, which tell the navigator that with them aboard it can go by itself, and anybody else that the course is set. Where that crossing opens with the cutter's warning too, the warning SHALL come after the Stream's line, whole. No opening line SHALL show before a peer knows which sea the crossing rides. Solo: the same with one rider, who steers it alone; with nobody aboard there is nobody to cut it.

#### Scenario: Solo, a raft in the Stream
- **GIVEN** one offline player aboard a raft leaving island 3
- **WHEN** 10 s pass
- **THEN** the raft has drifted 2.5 tiles east, the HUD opens with the Stream's line and shows the drift gauge

#### Scenario: Nobody aboard
- **GIVEN** a raft leaving island 5 whose only rider is in the water
- **WHEN** 10 s pass
- **THEN** the raft has drifted 10 tiles east

#### Scenario: Solo, carried past the island
- **GIVEN** one offline player at energy 100 aboard a raft leaving island 3, who swims beside it for the first 40 s and then climbs back aboard
- **WHEN** the crossing ends and the party lands
- **THEN** the offset reached 40 tiles, the player lands on the island they chose with 30 less energy, and no raft is beached there

#### Scenario: The coast and the cay off the journey
- **GIVEN** a raft leaving island 2, and another leaving the secret cay found from island 4
- **WHEN** either crossing ends
- **THEN** each records a drift offset of 0 tiles and neither opens with the Stream's line

#### Scenario: A route with its own current
- **GIVEN** the Gulf Stream route (2 tiles/s of its own) leaving island 4
- **WHEN** the crossing begins
- **THEN** it keeps its own current and the HUD does not open with the Stream's line

#### Scenario: Both peers drift alike
- **GIVEN** a host and a client aboard a raft leaving island 3
- **WHEN** the crossing runs
- **THEN** both peers' vessels ride the Stream, the client's offset follows the host's, and both open with the Stream's line

#### Scenario: Solo, a navigator from the start
- **GIVEN** one offline player with Navegación 2 aboard a raft leaving island 3
- **WHEN** the crossing opens
- **THEN** the line says «La corriente del Golfo va pa'l este. Contigo arriba, que vaya sola.» or another way of it, and none asks for a compass

#### Scenario: Solo, the Stream and the cutter
- **GIVEN** one offline player leaving island 3 on a crossing whose plan holds the cutter's early warning
- **WHEN** it opens
- **THEN** the Stream's line has its whole time, and the cutter's warning shows after it for its own

### Requirement: The bale adrift
A vessel's crossing SHALL meet the bale (set piece 10 of `docs/ISLANDS.md`, `the_bale`) when the set piece's own dice say so for the run seed and the island the crossing leaves (one crossing in twenty; never at run seed 0), from the first crossing on, at most once a run, never on the final crossing and never on a route whose riders swim. The host adds it to the plan, before the cutter's, the Strait's and the tiger's passes, as one flotsam beat whose piece is the bale, in the middle of an open gap (the pacing's minimum gap on both sides, outside the calm start, a squall's blow and the reef line), on a flotsam lane, both from its own dice; the passes after it may clear it as they clear any lane beat. A crossing whose sent plan carries the bale marks the run (`set_piece:the_bale:adrift`), and no later crossing of the run meets it. As it comes on the sea every rider reads «Viene un fardo flotando, envuelto en nailon negro... Eso tiene dueño.» for 3.5 s. A solo crossing meets it the same way.

#### Scenario: Solo meets the bale
- **GIVEN** one offline player launching a raft from island 2 on a run whose dice give the bale to that crossing
- **WHEN** the crossing's plan is made
- **THEN** it holds one flotsam beat of the bale in an open gap, the run is marked as having met it, and when the beat comes on the sea the player reads the bale's line

#### Scenario: Never on the final crossing
- **GIVEN** a run whose dice would give the bale to every crossing
- **WHEN** the final crossing's plan is made
- **THEN** it holds no bale

#### Scenario: Once a run
- **GIVEN** a run that met the bale on the crossing from island 2
- **WHEN** the crossing from island 3 is made with dice that would give it again
- **THEN** that plan holds no bale

#### Scenario: Not at run seed 0
- **GIVEN** a run at seed 0
- **WHEN** any crossing's plan is made
- **THEN** it holds no bale

### Requirement: Taking the bale
A rider aboard within reach SHALL take the bale with the grab hold every flotsam piece has; a swimmer's touch, which takes every other piece, does not take it. Taken, the bale goes into the taker's bag (with no free slot or over the weight limit it stays in the sea and can still be taken), the host sets the run flag `set_piece:the_bale:agarrado`, and every rider reads «¡Subieron el fardo! El dueño lo va a venir a buscar.» for 3.5 s. Left to drift past, nothing happens and nothing is said. A solo rider takes or leaves it alone.

#### Scenario: Solo takes the bale
- **GIVEN** one offline player aboard a raft with the bale passing within reach
- **WHEN** they hold interact on it for the grab hold
- **THEN** they carry the bale, the run flag `set_piece:the_bale:agarrado` is set and they read the taken line

#### Scenario: A swimmer brushes past it
- **GIVEN** one offline player swimming beside the raft as the bale passes through them
- **WHEN** they touch it
- **THEN** it stays in the sea and the run flag is not set

#### Scenario: Left behind
- **GIVEN** one offline player aboard who does nothing as the bale passes
- **WHEN** it drifts past the raft
- **THEN** their bag is unchanged, the run flag is not set and no line is shown

#### Scenario: No room for it
- **GIVEN** one offline player aboard whose bag is 26 of 30 heavy, with the bale passing within reach
- **WHEN** they hold interact on it
- **THEN** it stays in the sea and the run flag is not set

### Requirement: The other balseros' raft
On a raft crossing left from the second island or later, the other balseros' raft SHALL pass 15% of the time, on dice of its own that move no other beat, 6 or 7 tiles from the deck's middle. A line SHALL announce it. While it is in sight a rider aboard SHALL be able to hail it once from the rail on its side: every rider gains 8 Ánimo and the raft rows on. Not hailing it SHALL cost nothing. Clients SHALL mirror the host's outcome, and one offline rider plays it exactly as a party does.

#### Scenario: A lone rider hails strangers
- **GIVEN** one offline player on a crossing whose plan holds the other raft
- **WHEN** they hail it from the rail
- **THEN** they gain 8 Ánimo and the raft is still on the sea

#### Scenario: Nobody hails it
- **GIVEN** one offline player on that crossing
- **WHEN** the raft goes past
- **THEN** a line says so and no Ánimo is lost

### Requirement: What was done ashore answers at sea
In a run that did the other balseros' favour, the hail SHALL give every rider 15 Ánimo and the rider who hailed one gift (an inner tube, a can or a coconut). In a run that robbed them, whether or not it helped them before, nobody SHALL be able to hail them, and as they row away every rider SHALL lose 5 Ánimo.

#### Scenario: A lone rider meets the ones they helped
- **GIVEN** one offline player whose run gave them the rope
- **WHEN** they hail the raft
- **THEN** they gain 15 Ánimo and one gift

#### Scenario: A lone rider meets the ones they robbed
- **GIVEN** one offline player whose run robbed them
- **WHEN** the raft comes into sight
- **THEN** no hail is offered, and they lose 5 Ánimo as it rows away

### Requirement: The unkept lamp's beam
The run flag `faro_prendido` (the lamp the party lit on the dark lighthouse) SHALL give the final crossing the same beam as `caridad_lamp`, with every rule of "Caridad's beam on the final crossing". Both flags together change nothing more. Solo: the same with one player.

#### Scenario: Solo under the unkept lamp
- **GIVEN** one offline player who lit the lamp on the dark lighthouse
- **WHEN** the final crossing starts
- **THEN** the Strait's push is halved and the beam shows

### Requirement: The American cutter
A crossing that is not the final one, launched while a run flag the American cutter's tuning lists is set, SHALL meet the American cutter in place of any other: one cutter beat, in the same window and with the same sweep, chase and ram, that names whose it is, so every peer shows its own hull and lines from the plan alone. The launch SHALL spend the flag. A party it takes SHALL play its own capture scene. Solo: the same with one rider.

#### Scenario: Solo, called in by the plane
- **GIVEN** one offline player whose run holds `avioneta_aviso` and `lancha_seis_aviso`
- **WHEN** they launch the raft
- **THEN** the plan holds one cutter beat, the American one's, the crossing opens with its line, and neither flag is set any more

#### Scenario: Tied down under its beam
- **GIVEN** one offline player tied down on the raft as its beam sweeps
- **WHEN** the sweep ends
- **THEN** it passes without seeing them, as Rodríguez's does

#### Scenario: A malformed beat
- **WHEN** a client reads a cutter beat whose side is none of the three of either cutter
- **THEN** the beat is refused

### Requirement: The cutter in the fog
While the weather takes the creatures' sight (fog), the cutter's beam SHALL NOT shine and a vessel it is chasing SHALL be lost at the chase's end. The same holds with exactly 1 player.

#### Scenario: One offline rider stands up under the cutter
- **GIVEN** one offline player standing untied on a raft in fog
- **WHEN** the cutter's sweep passes
- **THEN** no beam shines, the raft is not spotted and the crossing goes on

#### Scenario: Fog comes in during the chase
- **GIVEN** one offline player on a raft the cutter has spotted
- **WHEN** fog comes in before the chase ends
- **THEN** the cutter loses it and nobody is captured

### Requirement: Sharks in the fog
The plan of a crossing that starts in fog SHALL hold no shark pass by chance, and its other dice SHALL be the ones it would have had. The blood of landed fish SHALL draw at most `fog_blood_sharks` (1) more shark passes there than in other weather, never two at once. The final crossing's scripted sharks stay. The same holds with exactly 1 player.

#### Scenario: One offline rider lands two fish in the fog
- **GIVEN** one offline player whose first landed fish drew a shark
- **WHEN** a second fish is landed after that shark has passed
- **THEN** its blood draws another in fog, and none in the calm

### Requirement: A bloom called early
With a navigator aboard, a jellyfish bloom SHALL be called on every rider's crossing HUD from about 10 tiles before it comes in at the north edge until it does: ahead, to the left or to the right of the vessel as it steers. Without one it is seen when it comes in. Solo: the lone player may be the navigator.

#### Scenario: Solo, a Maestro
- **GIVEN** one offline Maestro on a calm crossing with a bloom due
- **WHEN** it is less than 10 tiles from coming in on the raft's course
- **THEN** the HUD says there are jellyfish ahead

#### Scenario: Nobody can read the water
- **WHEN** no navigator is aboard
- **THEN** nothing is called

### Requirement: The fisherman's boat
On a crossing whose plan holds a fisherman beat, every peer SHALL see his boat: from 8 s (data) before the beat it comes from beyond the picture's west edge, unlit; from the beat it holds ahead of the vessel with his line on it; when his last page comes up it lets go and leaves over the picture's east edge within 6 s (data). Its place SHALL be worked out from the plan and the crossing clock, so nothing is sent. It is drawing only. Solo: one offline player sees the same.

#### Scenario: Solo, he comes, tows and leaves
- **GIVEN** one offline player on a Strait with the fisherman's beat
- **WHEN** the crossing reaches the beat
- **THEN** his boat lies ahead of the deck with a line from its stern to the vessel
- **AND** by the reef line it is gone

#### Scenario: Without him
- **GIVEN** a crossing with no fisherman beat
- **WHEN** it runs
- **THEN** no boat is drawn

### Requirement: Who clings, on every peer
The riders who cling to a broken raft's inner tubes SHALL be part of the crossing's play state, so every client and every late joiner holds the same list as the host; a list that is malformed changes nothing and an id that is no rider is left out. Solo: the lone peer is the host.

#### Scenario: A client hears it
- **WHEN** the host's play state names rider 1 as clinging
- **THEN** the client's crossing says rider 1 clings and nobody else does

#### Scenario: The raft floats again
- **WHEN** a rider refloats the raft
- **THEN** nobody clings on any peer

### Requirement: The GPS holds one crossing
A run with the flag `gps_rumbo` SHALL have it spent by the first crossing whose route has a current, and on that crossing the vessel SHALL be held on course while anyone is aboard, as with a navigator. A crossing with no current SHALL leave the flag. A set sail in a squall still catches the wrong wind.

#### Scenario: Solo, one reading, one crossing
- **GIVEN** one offline player whose run has the reading, on a tarp-sail raft
- **WHEN** they cross, and later cross again under sail
- **THEN** the first crossing does not drift and the second does

### Requirement: The hand pump
While a living rider aboard carries an item with vessel-scoped `VESSEL_LEAK_RATE` or `VESSEL_SQUALL_DAMAGE` factors, open leaks SHALL drain by the first and a squall's hit SHALL be taken by the second. With several, the best one SHALL count, once.

#### Scenario: Solo with the pump
- **GIVEN** one offline player carrying the hand pump on a raft with an open leak
- **WHEN** 10 s pass and then a squall hits
- **THEN** the leak has taken half its usual, and the squall seven tenths

### Requirement: Lightning at sea
A squall of a crossing SHALL bring lightning on every peer: the first bolt falls as the blow lands, the next about every 5 s, none after the blow. Each spot is marked 1.5 s ahead. While the sail is set a bolt falls on the mast: it burns the sail as the blow rips it, and takes 20 health from each rider aboard within a tile of the mast who is neither crouched nor tied down. Otherwise it falls in the water, 4 to 7 tiles off, and harms nobody. The host decides. Solo: the same, with nothing sent.

#### Scenario: Solo, a sail left set
- **GIVEN** one offline rider standing at the mast of a raft at 100 with its sail set, in a warned squall
- **WHEN** the blow lands
- **THEN** the mast is marked 1.5 s before, the bolt takes 20 health, the sail is lost and the raft is at 60: the squall's 30 and one rip

#### Scenario: Solo, a sail lowered
- **GIVEN** the same raft with its sail lowered before the blow
- **WHEN** the squall passes
- **THEN** every bolt falls in the water, the sail is kept and nobody is struck

#### Scenario: A sail raised inside the blow
- **GIVEN** a lowered sail set again while the squall still blows
- **WHEN** the next bolt is marked
- **THEN** it falls on the mast and burns the sail

#### Scenario: A client aboard
- **GIVEN** a host and a client on one raft with the sail set
- **WHEN** the bolt falls
- **THEN** the client draws the same mark and the same bolt on its own mast, and harms nobody itself

### Requirement: Gear in the flotsam
The crossing's flotsam table SHALL include the fuel drum (`bidon`), the dry blackout lamp (`chismosa_seca`) and the flare (`flare`), appended after the twelve pieces it held before so that no earlier piece changes its index, each at weight 0.25. A rider or swimmer takes one as any flotsam item (crossing "Flotsam"). A solo rider takes them alone.

#### Scenario: Solo takes a drifting flare
- **GIVEN** a 1-player raft crossing with the raft on the line and a flare in lane 3 at 40 s
- **WHEN** the player stands at the raft's east edge and holds interact on it as it passes
- **THEN** the take prompt names the flare and the player carries one more flare

#### Scenario: The old pieces keep their indexes
- **GIVEN** the standard crossing tuning
- **WHEN** its flotsam table is read
- **THEN** pieces 0 to 11 are the coconut, driftwood, rope, plastic jug, cloth, inner tube, plank, bottle, hardwood, castaway, tangled turtle and dolphin pod, and pieces 12 to 14 are the drum, the dry lamp and the flare

### Requirement: A danger's call comes first
On the crossing HUD's line row a danger that was called and has not landed SHALL come before every other line but the break of the raft and its floating again, and but the reader's own strength when it is the more pressing ("Drowning is named in time"): that they are drowning, and, with a deck to climb, that they are about to, come before all of them, but for whoever carries the wood that floats the raft again. The dangers come before the crossing's opening pages, the cutter's loudhailer and how its pass ended, the held or swept word of a swell, a sargassum mat, a lookout's early call and the news. They are a squall's near call, a fin or the boss's, a swell, a waterspout, a leak as it opens, the strength that runs out of a swimmer with no deck left, and the cutter's light and its sighting. The newest call has the row for the line's time (3 s, data), but for what a wave put off and hits sooner ("What waited for the wave"); past it, the called danger that lands soonest has it. The squall's near call SHALL stay until the reader is tied down or it hits, a swell's until it lands (a reader who holds on or is tied reads the wording for that, "Golpe de mar"), a fin's until it is shooed or strikes; a reader in the water, or on a vessel no squall throws riders from, reads the squall's once, and one in the water is called no swell ("A call its reader can obey"). Right after the dangers, and before one already told that is still far, comes the call that somebody out there needs help ("Who needs help is told until it is read"). A squall's far call (30 s ahead) asks nothing yet: it comes after the opening pages and the cutter's words, and waits for them ("A squall that is far waits its turn"). A squall that hits sooner than its near call's lead is called as the crossing starts. The opening pages SHALL wait while a danger, or that call for help, has the row and then show for their whole time, a page cut short from its beginning; a page that had been up for 2.5 s (data) counts as read and does not come back. Each peer reads its own row from what it already has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, still loose
- **GIVEN** a 1-player raft crossing whose squall hits at 20 s
- **WHEN** 17 s have passed and the player is not tied
- **THEN** "¡Amárrate, que ahí viene!" still shows, and it leaves as soon as they tie down

#### Scenario: Solo, launched under a squall in the Gulf Stream
- **GIVEN** a 1-player raft crossing in the Gulf Stream whose squall hits at 10 s
- **WHEN** the crossing starts, and they tie down before it hits
- **THEN** "¡Amárrate, que ahí viene!" shows from the start, and the Stream's opening shows after the squall for its 6 s

#### Scenario: Solo, a fin while a mat floats by
- **GIVEN** a 1-player raft crossing with a sargassum mat at 20 s and a shark pass at 22 s
- **WHEN** the crossing reaches 17 s
- **THEN** the fin's line has the row and keeps it until the fin is shooed or strikes

#### Scenario: Solo, a fin and no strength
- **GIVEN** a lone rider in the water beside their raft with a shark's pass called and 7 s of strength left
- **WHEN** the row is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", which answers the fin too

#### Scenario: Four riders, one tied
- **GIVEN** four riders on a raft, 5 s before a squall, one of them tied down
- **WHEN** each reads their own row
- **THEN** the loose ones read "¡Amárrate, que ahí viene!" and the tied one does not

### Requirement: Free hands are told a job
A rider who has stood aboard, untied, on their feet, holding nothing down and not on watch, with nothing on their line row for `job_quiet_s` (8 s), SHALL read on that row one job nobody is at, for `job_show_s` (5 s): the paddle, if they have a vessel afloat to paddle, the watch at the bow, the hand line at the stern if they carry something that line-fishes and the line is aboard, or the ropes while one is slack. The watch SHALL be named only while something is still to come that a lookout calls sooner (a rock or debris, a fin, a squall or a swell) and whose usual call is further off than the time this line shows and the watch takes to stand; what floats by, a mat, a waterspout and the cutter are told at the same moment with a lookout or without one, and do not count. The hand line SHALL be named only while a fish may still bite once this line has been read and the hook is out. Each job is named at most once a crossing, and no more in that sitting of the game once the reader has done it. Riders in even places of the crew are told of the paddle first, then the bow, then the line; those in odd places the other way round. The first two hear of the ropes last, the third and the fourth first. Every other line comes before it, and it leaves when the job is taken. While it names the bow, a ring opens round the bow's mark on that rider's screen. Each peer does this for itself; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a quiet sea
- **GIVEN** one offline rider with a fishing line on a raft crossing whose only beat is a rock in its last seconds, wide of the raft
- **WHEN** 80 s pass and they do nothing
- **THEN** the row has named the paddle, the watch, the line and the ropes, once each

#### Scenario: Solo, a fin interrupts
- **GIVEN** one offline rider reading of the paddle
- **WHEN** a fin is called
- **THEN** the fin's line has the row

#### Scenario: Solo, already a lookout
- **GIVEN** one offline rider who has stood watch on an earlier crossing of this sitting
- **WHEN** the next crossing is quiet
- **THEN** the watch is not named again

#### Scenario: Two idle friends
- **GIVEN** four riders with fishing lines and a quiet sea
- **WHEN** the first two have been idle for 8 s
- **THEN** the first reads of the paddle and the second of the line

#### Scenario: The third and the fourth
- **GIVEN** the same four riders
- **WHEN** the last two have been idle for 8 s
- **THEN** both read of the ropes

#### Scenario: Solo, nothing left to see
- **GIVEN** one offline rider with free hands whose crossing's last rock is on the sea already
- **WHEN** they stand idle until land
- **THEN** the row never sends them to the bow

#### Scenario: Solo, the last minute of a crossing
- **GIVEN** one offline rider with a fishing line and free hands, who has read of every other job, so close to land that no fish would bite any more
- **WHEN** they stand idle until land
- **THEN** the row never sends them to the line

### Requirement: Things that float by
A crossing SHALL show one thing floating by, two when it lasts at least 90 s, drawn from a table in data (`sea_sights.tres`: a picture, and a line in both languages). Each passes 8 to 9.5 tiles to one side of the vessel's straight course at the speed of the sea's other pieces, cannot be taken and hits nothing. None comes abreast in the crossing's first or last 15 s, within 25 s of another, or from 12 s before to 6 s after any beat but a rock, debris or flotsam; with no such time left, fewer pass. They come from the run's seed and the island left on dice of their own, so every peer sees the same ones, no plan changes and nothing is sent; none comes twice in the first five crossings of a run. One rider, the same on every peer, says its line 3 s before it comes abreast, unless a danger has the line row, they are already speaking, or they are not aboard and on their feet. With exactly 1 player, offline, the same.

#### Scenario: Solo, an empty raft goes by
- **GIVEN** one offline rider on a 70 s raft crossing with no beats
- **WHEN** it runs to its end
- **THEN** one thing has passed far off the raft's side, the rider has said its line once and the raft is untouched

#### Scenario: Solo, under a fin
- **GIVEN** one offline rider and a fin called as a sight comes near
- **WHEN** the sight passes
- **THEN** nobody remarks on it

#### Scenario: Host and client
- **GIVEN** the same plan, run seed and island on two peers
- **WHEN** each works out what floats by
- **THEN** both have the same things at the same times on the same sides, with the same speaker

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it, 1.5 s when the raft's lamp has) until it lands or it would no longer hit: "¡Piedra al frente! ¡Vete pa' la derecha y rema!" ("Rock ahead! Go to the right side and paddle!"), and "¡Palos al frente!" for debris, naming the side to go to for the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. The side named SHALL stay the one named, unless it no longer fits inside those limits or the other way has become shorter by 2 tiles. It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time; its other ways are a joke with no lesson. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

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

### Requirement: A tied rider's squall call
The squall's near call SHALL tell a rider who is tied down already to stay tied, once, for the line's time, where a loose rider is told to tie down. With exactly 1 player, offline, the same.

#### Scenario: Solo, already tied
- **GIVEN** one offline rider tied to a raft whose squall hits at 20 s
- **WHEN** the near call comes
- **THEN** the row reads "¡Ahí viene! No te sueltes."

### Requirement: The deck's edge
A rider aboard who walks to the edge of their deck (or board) SHALL stop there, on the planks. Only one who goes on walking outward for the tuning's `edge_push_s` (0.8 s, data) without a break steps off into the water. What throws a rider in (a squall, a swell, a shark, the raft breaking, a body put past the edge) does so at once. The host counts the push; a client keeps its own rider on the planks until the host says they fell. With exactly 1 player, offline, the same.

#### Scenario: Solo reaches for the paddle
- **GIVEN** one offline rider at the centre of a raft
- **WHEN** they walk west until they reach the edge and half a second more
- **THEN** they stand on the planks by the paddle, aboard, and no energy was spent

#### Scenario: Solo goes on pushing
- **GIVEN** the same rider at the edge
- **WHEN** they hold west for a second and a half
- **THEN** they are in the water

#### Scenario: Four short pushes are not one
- **GIVEN** the same rider at the edge
- **WHEN** they push west for half a second four times, letting go in between
- **THEN** they are aboard

### Requirement: The run's seed deals its seas
Every crossing a run launches SHALL be rolled from dice the host seeds with the run's seed, the journey index of the island it leaves, its route and how many crossings the run launched by that route from that island before. The creatures that ride along and the perching bird's choice SHALL be dealt from the same seed. The count SHALL be kept with a run that is put down, and the crossings SHALL go on being numbered from it. A crossing's dice SHALL be read by the host only; clients receive the plan. Nothing a player does ashore changes them, but the sky, the number of riders and the ramp stage still weigh on what they give. The same holds with exactly 1 player, offline.

#### Scenario: Solo, the same run meets the same sea
- **GIVEN** one offline player who leaves the sandbar by raft in two runs of the same seed, under the same sky
- **WHEN** the two crossings are compared
- **THEN** they have the same length, the same beats at the same times and in the same lanes, and the same creatures aboard, and a run of another seed has others

#### Scenario: Solo, sent back to try again
- **GIVEN** one offline player who leaves the same island by the same route a second time in one run
- **WHEN** the second crossing is rolled
- **THEN** it differs from the first, and it is the one every run of that seed gets on its second try

#### Scenario: Solo, a run put down
- **GIVEN** one offline player who crossed once, left the run on the second island and goes on with it later
- **WHEN** they launch from there
- **THEN** the sea is the one the run would have met without the pause

### Requirement: The cutter in other words
Both cutters SHALL have several ways to say each thing: at least eight hails for the sweep and three each to close in, to take the riders aboard, and for the riders to tell how a pass ended (gone by, lost in the dark, kept in port by a squall). The first is the plain one. On each pass each rider's own game SHALL show, as each line first comes up, the first way they have not read, in this run or an earlier one of their profile, then the one read longest ago, and keep it while it shows. The first hail of a pass SHALL always be the plain one, which says who is calling; the others take turns after it. The riders' orders (who comes, from which side, that they were seen) keep one wording. The loudhailer speaks formally and the riders in Cuban, in Spanish and English, each line within the two rows of the crossing's line. Words only: the pass, its times and its sounds do not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, two runs
- **GIVEN** a lone player whose first run met the cutter off the coast and lay flat under its light
- **WHEN** they meet it on their next run
- **THEN** it says who it is in the same words, goes on in words they have not read, and so do they when the light has gone by

#### Scenario: Solo, one hail at a time
- **GIVEN** a lone player under the sweep
- **WHEN** a hail is on the line
- **THEN** its words stay the same until the next one comes

### Requirement: What the sea brings, in other words
Each line said of what is met on a crossing SHALL have at least three ways: each encounter's as it comes into sight, is taken or is left behind, and the same for each mood of the other balseros' raft; the bale's two; each thing that floats by; and the fisherman's pages, all of them together. The first is the plain one. On each crossing each rider's own game SHALL show, as a line first comes up, the first way its player has not read, in this run or an earlier one of their profile, then the one read longest ago, and keep it while it shows. The bottle SHALL hold one of at least six papers, dealt by the run's seed, the same for every rider.

Every way SHALL tell the same thing: who it is, whether they came aboard or stayed behind, and in every paper, that something waits on the next island at the foot of a pole with a rag. A line of the crossing's row fits its two rows, a remark 120 characters. All are in Spanish and English and spoken in Cuban. The orders (fins, rocks, squalls, swells) keep one wording. Words only: no chance, gift, Ánimo or time changes, and nothing is sent. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, a castaway in each run
- **GIVEN** a lone player who pulls a castaway aboard in each of four runs of one profile
- **WHEN** they read the line each time
- **THEN** the first run shows the plain one, the second and the third two others, and the fourth the plain one again

#### Scenario: Solo, the same thing floats by again
- **GIVEN** a lone player who saw the made bed go by in an earlier run
- **WHEN** it goes by again
- **THEN** they remark on it in other words

#### Scenario: The raft that was robbed
- **GIVEN** a player who has met the other raft in peace, and robbed its people in this run
- **WHEN** it comes into sight
- **THEN** they read the plain line of those who were robbed

#### Scenario: Solo, the fisherman's two pages
- **GIVEN** a lone player on their second last crossing with the fisherman
- **WHEN** he comes alongside and then lets go
- **THEN** both pages are of one speech, and not the one of the first time

### Requirement: What a crossing says every time, in other words
The cutter that closes the coast SHALL have at least 27 hails for its sweep. These lines of a crossing SHALL have at least three ways each, in Spanish and in English: the cutter's warning in clear air, the Gulf Stream's line, a squall still far, the paddle, the watch at the bow, the hand line and the ropes named to free hands, a rock that hit, the course taken up again, and a swell being held through, held and lost; those a run shows several times (a rock that hit, the Gulf Stream's line, the watch at the bow, a swell held through and held) SHALL have at least six. The Straits' opening SHALL have at least three ways of its pages, and as many as they read when the fisherman is coming; both pages shown are of one way. The texts other requirements quote for these are the first ways.

Each player's own game SHALL show the first way they have not read, in this run or an earlier one of their profile, the first way before the others, and once all were read the one read longest ago. A way stays the same while it shows. When the same thing happens again on one crossing (another rock, another swell, the course lost and taken up again), it SHALL be told in the next way and not in the words of the time before.

Every way SHALL give the same instruction as the first where the first gives one, and fit the row's two lines; only a rock that hit teaches in its first way alone. What is ahead and from which side it comes keeps one wording. Words only: nothing is sent and the crossing does not change. Solo: the same with exactly 1 player, offline.

#### Scenario: Solo, three crossings
- **GIVEN** exactly one player, offline, on a new profile
- **WHEN** three crossings open in clear air with the cutter's warning
- **THEN** the first is warned as always, and the second and the third in two other ways, each of which says to tie down or paddle out of the light

#### Scenario: Solo, the second rock
- **GIVEN** exactly one player, offline, on whose raft a rock has just hit
- **WHEN** a second rock hits on the same crossing
- **THEN** the row says it in other words than the first time

#### Scenario: Solo, the last stretch
- **GIVEN** exactly one player, offline, on their second run to the Straits
- **WHEN** the crossing opens
- **THEN** its two pages are the two pages of one way they have not read

### Requirement: What is called to a swimmer
A rock, a waterspout or debris that will pass over a rider in the water SHALL be called on that rider's row with the nearer way out of its lane that has sea left ("¡Piedra al frente! ¡Nada pa' la derecha!", "Rock ahead! Swim right!"), from when the same would be called aboard until it has passed them or they are out of its lane. A rider in the water SHALL NOT be told to paddle or to tie down for a rock, a waterspout, debris or a cutter that has not seen their vessel; the cutter's call tells them to keep their head low (in fog, that it cannot see), and once it has seen the vessel, to climb aboard and paddle ("A call its reader can obey"). With no vessel left, a squall SHALL be told without the order to tie down, and a swell, which sweeps nobody then, SHALL NOT be called. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock over a swimmer
- **GIVEN** one offline player swimming after their raft broke, with a rock coming down their lane
- **WHEN** it shows on the sea
- **THEN** the row says a rock is ahead and which way to swim, and it leaves once they are out of its lane

#### Scenario: Solo, the call is worth following
- **GIVEN** the same player
- **WHEN** they swim the way the row says
- **THEN** the rock does not cut them

#### Scenario: Solo, the cutter's light
- **GIVEN** one offline player swimming when the cutter is called
- **WHEN** the row says it
- **THEN** it names the side of the light and neither a rope nor a paddle

### Requirement: The raft's ropes
A shared vessel SHALL have four ropes, one near each corner of its deck, slack when it leaves. A rider aboard and not tied down pulls one by standing at it and holding interact: it comes tight in 8 s of one rider's pulling, or 3 s while two or more pull it, and what was pulled stays pulled. Each tight rope takes a tenth off the next hit on the vessel by a rock, debris, a shark or a squall, and that hit leaves every tight rope slack. Leaks and swells pass them by. A broken vessel's ropes are slack; a board has none. The host decides; every peer, and one who joins at sea, sees each rope as it is, and reads a line when the ropes took part of a hit. With exactly 1 player, offline, the same.

#### Scenario: Solo pulls one before the squall
- **GIVEN** a 1-player raft crossing at integrity 100 with a squall hitting at 12 s
- **WHEN** the player pulls a rope for 8 s and ties down
- **THEN** the raft is at 73 after the hit, the row says the rope held, and the rope is slack

#### Scenario: Two on one rope
- **GIVEN** two riders on a raft
- **WHEN** both pull the same slack rope for 3 s
- **THEN** it is tight

#### Scenario: Four tight ropes
- **GIVEN** four riders on a raft at 100 with its four ropes tight
- **WHEN** a hit of 20 lands
- **THEN** the raft is at 88 and the four ropes are slack

#### Scenario: Solo leaves them alone
- **GIVEN** a 1-player raft crossing at 100 whose player never pulls a rope
- **WHEN** the squall hits
- **THEN** the raft is at 70, as ever

### Requirement: The raft astern
While a boat that tows is whole, a finished raft stands on the island left and no living player is still ashore, every peer SHALL draw that raft on a rope behind the boat, in the frame its integrity has. It is drawing only: it has no body, takes no hit and carries nobody.

#### Scenario: Solo, drawn astern
- **GIVEN** exactly one player, offline, who left in the mended launch with a finished raft on the beach
- **WHEN** the crossing is under way
- **THEN** the raft is drawn behind the launch, and once the launch has broken it goes down with it (art-pass "A raft in tow goes down with its boat")

### Requirement: Every rider reads the rescue prompts
On a crossing every peer SHALL turn on, on its own screen, the climb point and the pull handle of each swimmer by the rule the host applies ("Rescue timing on the crossing"), from the state the host sent and the bodies it draws: so the local player's prompt says how to climb aboard while they swim within reach of an intact vessel, and to pull a swimmer in, by name and in the order of "Which job a press takes", while they are aboard within reach of one. Nothing is sent for it and the host still decides. With exactly 1 player, offline, the prompt of the way back aboard is the same.

#### Scenario: A joiner in the water
- **GIVEN** a host and a client on one raft, and the client's player in the water beside it
- **WHEN** the client's prompt is read
- **THEN** it is "[E] Subir a la balsa"

#### Scenario: A joiner aboard
- **GIVEN** the client's player aboard, the host's in the water within reach, and a leak open at each end of the deck
- **WHEN** the client's prompt is read
- **THEN** it is "[E] Jalar a " and the host player's name

#### Scenario: No deck to climb
- **GIVEN** the client's player in the water and the raft broken
- **THEN** no climb point and no pull handle is on for the client

#### Scenario: Alone
- **GIVEN** a solo crossing, offline, with exactly 1 player, in the water beside the raft
- **THEN** the prompt is "[E] Subir a la balsa"

### Requirement: The raft in tow is drawn whole
The raft a boat tows SHALL be drawn at the size it has on the beach, the sea coming up to its foot, its front a rope's length behind the stern the boat is drawn with, whichever boat it is, and tied to that stern by the kind of line the fisherman tows with. Drawing only.

#### Scenario: Solo, behind each boat
- **GIVEN** exactly one player, offline, at sea in a boat that tows, with a finished raft
- **WHEN** the crossing is drawn
- **THEN** the raft's hull is as big as on the beach, about 14 px of open water lie between it and the boat, and its deck is above the water

### Requirement: A call its reader can obey
A call on the crossing HUD's line row, and what the cutter's pass says, SHALL ask only what its reader can do where they are and what helps them there. Where the reader is comes from the crossing itself, never from the route's name: on a shared deck, on a board of their own, in the water with their vessel still afloat, or in the water with nothing to climb on.
- A squall's near call SHALL tell a loose rider to tie down only on a shared vessel whose route a squall throws riders from; on a board, which has no rope, it says that it will knock them off and to climb right back on; on a vessel no squall throws riders from, that nobody goes in; in the water, what it says today. One that asks nothing of its reader SHALL be said once, for the line's time.
- The cutter's warning and its call SHALL name the rope only on a shared deck, where a rider tied down is not seen; on a board they say to paddle; in the water, to keep the head low, and once it has seen the vessel, to climb aboard and paddle; in fog they say to everybody only that it cannot see ("Nobody hides from a cutter that sees nothing"); a rider whose own board is gone is told that it saw the others. Where to paddle SHALL hold at any hour: the other way while only its side is known, out of the light once there is one, and never to a dark that is only there at night. No line of either cutter SHALL tell anybody to get down on the deck, which hides nobody.
- A fin, the boss's included, SHALL be called to a rider in the water without the order to shoo it: to climb aboard with a vessel beside them, with none that it leaves alone who does not bleed and is not worn out, or, to one who bleeds or is worn out, that it smells them (it takes one such swimmer a pass, so it promises nobody that it is them).
- A swell SHALL NOT be called to a rider in the water, whom it does not sweep.
- A rider who goes in as their vessel breaks for good SHALL be told to swim, not to climb back up, with what they dropped if they dropped anything. A living carrier (the turtle) dives, and is not said to break.
Each peer reads its own row from what it already has; nothing more is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a board under a squall
- **GIVEN** exactly one offline player on a board whose squall hits at 20 s
- **WHEN** the near call comes
- **THEN** the row says it will knock them off and to climb right back on, names no rope, and following it puts them back on the board

#### Scenario: Solo on the fishing boat
- **GIVEN** one offline player aboard the fishing boat, whose route no squall throws riders from
- **WHEN** the near call comes
- **THEN** the row says it throws nobody in, for the line's time, and no longer

#### Scenario: Solo, a fin with the raft beside them
- **GIVEN** one offline player in the water beside an intact raft and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! ¡Súbete, rápido!"

#### Scenario: Solo, the raft breaks under them
- **GIVEN** one offline player with empty hands aboard a raft with no tubes
- **WHEN** a hit breaks it
- **THEN** the row reads "¡Se partió! A nadar.", and with something in their hand it adds that it floats

#### Scenario: Solo, the turtle dives under them
- **GIVEN** one offline player with empty hands on La Vieja's back
- **WHEN** a hit ends her strength
- **THEN** the row reads "¡La Vieja se zambulló! A nadar.", and nothing says that she broke

#### Scenario: Two boards, one gone
- **GIVEN** two riders on a board each, one of whose boards has snapped
- **WHEN** the cutter sees the other
- **THEN** the one on a board is told to paddle out of the light, and the one in the water that it saw the others, with no order to paddle or climb

#### Scenario: A deck and a swimmer read the same light
- **GIVEN** two riders of one raft, one aboard and one in the water, as the cutter shows from the west
- **WHEN** each reads their own row
- **THEN** the one aboard is told to tie down or paddle the other way, and the other to keep their head low

#### Scenario: Solo, bleeding in the water
- **GIVEN** one offline player swimming with nothing to climb on, bleeding, and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! Huele sangre o cansancio, y tú hueles a eso."

#### Scenario: Solo, a cutter at noon
- **GIVEN** one offline player on a board, by day, whose crossing meets the cutter
- **WHEN** it is warned, called from the west and has seen them
- **THEN** the row says to paddle out of its light, to paddle the other way, and to paddle out of the light, fast, and never names the dark

### Requirement: The raft's lamp at sea
In a phase every light is lit in (the night), a raft fitted with the *Farol* SHALL carry its light onto the crossing: every peer stands the raft lamp's own light on the deck while the raft floats, and the dark leaves its pool clear as any lit light's. While it burns the host SHALL call each rock and debris the tuning's `lamp_lead_s` (1.5 s) before its usual warning, with the same mark at the sea's north edge, and send it with the calls of a lookout. The lamp and a lookout SHALL NOT add up: the longer lead holds. A fin, a swell and a squall are called no sooner for it, by day it changes nothing, and a raft that broke has no lamp. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock by night
- **GIVEN** exactly one offline player on a raft with the *Farol*, at night, and a rock in the raft's lane at 30 s
- **WHEN** the crossing reaches 23.5 s
- **THEN** the row names the rock, 1.5 s sooner than on a raft without the lamp

#### Scenario: Solo, by day
- **GIVEN** the same raft and rock by day
- **WHEN** the crossing reaches 23.5 s
- **THEN** nothing is called until 25 s and the deck has no light

#### Scenario: Somebody is on watch too
- **GIVEN** the same raft at night with its rider the lookout
- **WHEN** the rock is called
- **THEN** it is called 2 s sooner, the lookout's lead, not 3.5 s

#### Scenario: Solo, the lookout goes to the paddle
- **GIVEN** exactly one offline player on watch at the bow of a raft with the *Farol*, at night, who has just heard a rock called
- **WHEN** they leave the bow to paddle
- **THEN** the call stays on the row, though the lamp alone would have called it half a second later

#### Scenario: Both peers
- **GIVEN** a host and a client on a raft with the *Farol* at night
- **WHEN** a rock is called early by the lamp
- **THEN** both hold it as called early, and both have the lamp's light on the deck

### Requirement: Who is at sea is asked of the crossings
Asking which crossing a player rides, or which are under way, SHALL go through the crossings alone and never through the other nodes of the session. The answer SHALL be the same: the session's own crossings, with a plan, not ended, oldest first.

#### Scenario: Alone at sea (1 player)
- **WHEN** the only player rides a crossing under way
- **THEN** that crossing is the answer for them, and for no other peer or session

#### Scenario: The crossing is over (1 player)
- **WHEN** the crossing ends or is freed
- **THEN** nobody rides it any more

### Requirement: The paddles go by left and right
A paddle's prompt SHALL say which way it takes the vessel in the words the calls use: "Remar a la izquierda" ("Paddle left") at the west edge and "Remar a la derecha" ("Paddle right") at the east one, never west and east. Solo the same.

#### Scenario: Solo at the left edge
- **GIVEN** exactly one rider at the raft's west edge
- **WHEN** the prompt offers the paddle
- **THEN** it reads "[E] Remar a la izquierda"

### Requirement: A companion who knows rafts
With a living companion aboard whose block says so (Papo), the host SHALL plug the shared deck's oldest open leak once it has been open for that companion's time (one at a time: the next takes as long again, also when somebody else plugged the last), and "Lashing wear on arrival" SHALL be multiplied by that companion's landing factor, on top of the Experiencia level's. The best companion aboard counts, never two together. A raft that comes in tow has them too, from the boat that brings it (escape-routes "A boat tows the raft"). Boards carry no companion and gain nothing. With exactly 1 player the same holds.

#### Scenario: Solo lands with Papo
- **GIVEN** a 1-player run whose raft crossing from the sandbar ends with the raft at 80 of 100, with Papo aboard
- **WHEN** the player arrives
- **THEN** the beached raft is at 62, where without him it would be at 50

#### Scenario: Solo, Papo in the launch and the raft behind
- **GIVEN** a 1-player run that leaves in a mended launch with Papo aboard and a finished raft in tow
- **WHEN** they land
- **THEN** the raft has worn as it does with Papo aboard it

### Requirement: How an encounter ended waits its turn
While the crossing's line row says something else, the words for how an encounter ended (taken, or left behind) SHALL keep, up to 45 s (la-ultima-lectura: news of somebody is as true half a minute later), and then be shown for the encounter's own line time, from its beginning if it was cut short; words that had been up for 2.5 s (data) count as read and do not come back. A danger called, how a swell went, the ropes' part of a hit, the opening pages, the cutter's words, a squall still far, the lights that get no closer and the fisherman's lines go first; a sargassum mat and the rest of the news wait for these words. Shown once, they are done. A rider who joins later SHALL not read them. With exactly 1 player, offline, the same holds.

#### Scenario: Solo loses the castaway as a rock hits
- **GIVEN** one offline player on a raft crossing whose castaway has just drifted past untaken
- **WHEN** the row says for 6 s that the raft was struck
- **THEN** the row then says that the castaway fell behind, for its usual time, and once only

### Requirement: The bottle in other words
The line this peer's libreta keeps for a bottle found (`BottleTuning.libreta_found`) SHALL have at least three ways in Spanish and English, each of at most 125 characters and each saying to look for a pole on the next island. The way written SHALL be one this install's player has not read, the first of them first, and once all were read the one read longest ago.

#### Scenario: Solo, three runs with a bottle
- **GIVEN** exactly one offline player who finds a bottle in three runs in a row
- **WHEN** each note is closed
- **THEN** the three libretas tell it in three different ways

### Requirement: A rider stays in sight
On a crossing no rider, aboard or in the water, SHALL go where the HUD covers the sea: the strip under the goal, the crossing's bar and its notice at the top, and the strip under the bag at the bottom. What a rider lost SHALL float in the part in sight as well. The host holds every rider to it, and a client's own prediction stops at the same line.

#### Scenario: Solo, swimming north
- **GIVEN** one offline player in the water on a crossing
- **WHEN** they swim up for twelve seconds
- **THEN** their head is still seen under the notice

#### Scenario: Solo, swimming south
- **GIVEN** that player
- **WHEN** they swim down for twelve seconds
- **THEN** they are still seen over the bag

### Requirement: What the sea takes has a name
The line that says a rider's thing floats, or that the sea took it, SHALL end with the name of that very thing in the reader's language, as its reader knows it: an unidentified plant goes by its look's name. The prompt that fishes it out SHALL add whose it is when it is another rider's, fallen from their hands or with no room in their bag ("Alicate de Yadira"); what a rider threw over on purpose goes by its own name alone.

#### Scenario: Solo, the pliers go in
- **GIVEN** one offline player who falls in with the pliers in their hand
- **WHEN** the line shows
- **THEN** it reads "¡Al agua! Súbete. Lo tuyo flota (Alicate)."

#### Scenario: A mate's pliers
- **GIVEN** two riders of one raft, and Yadira's pliers afloat after her fall
- **WHEN** the one aboard reads the prompt over them
- **THEN** it names "Alicate de Yadira"; and over a rope she threw over, only the rope

#### Scenario: Solo, their own pliers
- **GIVEN** one offline player whose pliers float beside the raft
- **WHEN** they read the prompt over them
- **THEN** it says "Alicate"

### Requirement: A fin is called to whom it concerns
On a route whose riders each ride a board, a fin's call SHALL be read in full only by the rider of the board it circles: its side, to stay on the board, and to hold to shoo it, until it strikes or is shooed. Every other rider on a board SHALL read, for the line's time and no longer, that it is at another board and out of reach from theirs. The boss's pass SHALL be named as hers in both. A client on a board SHALL read neither before the host has said where the fin is. A rider in the water, and a rider of a shared vessel, SHALL read what they did. With exactly 1 player, offline, the rider's board is the one it circles.

#### Scenario: Solo on a board
- **GIVEN** exactly one offline player on a board and a fin to the west
- **WHEN** it is called
- **THEN** the row reads "¡Aleta por la izquierda! No te bajes: mantén pa' espantarla.", and holding interact from anywhere on the board shoos it with the player still aboard

#### Scenario: Two boards
- **GIVEN** two riders on a board each and a fin that circles the first one's
- **WHEN** it is called
- **THEN** the first reads its side, and the second "¡Aleta en otra tabla! Desde la tuya no la alcanzas.", for 3 s

### Requirement: The waterspout's call says where to go
A waterspout's call SHALL send the riders to the side to paddle at in the words of the rock's call: "¡Vete pa' la derecha y rema!" ("Go to the right side and paddle!"). Solo the same.

#### Scenario: Solo, a waterspout on the right
- **GIVEN** one offline rider and a waterspout that comes from the right
- **WHEN** it is called
- **THEN** the row says it comes from the right and to go to the left side and paddle

### Requirement: A called danger is marked
While a danger that asks something has the crossing's row, the row's window SHALL have the alert red for its edge. When the danger is a rock, debris or a waterspout, a red flag at the end of the window on the side to row SHALL hold three chevrons that point that way, one of them lit at a time and the light walking outward, faster in the last 1.5 s before it lands. The chevrons and the words of the line SHALL always name the same side. A danger called since the last one told SHALL slide into the row within about a tenth of a second; other lines only pop in, and a line that ends thins out. News, a rock that has already hit included, has no red edge. The flag SHALL cover no word of the line. With "Reducir destellos" on, the edge and the three lit chevrons hold still. What the row says, when and for how long SHALL not change. Drawing only; each peer draws it from what it holds, and a solo player offline sees the same.

#### Scenario: Solo, a rock ahead
- **GIVEN** a solo player, offline, on a raft with a rock on its course that is rounded by the east
- **WHEN** the rock is called
- **THEN** "¡Piedra al frente! ¡Vete pa' la derecha y rema!" slides into the row under a red edge, with the chevrons walking east at its right end

#### Scenario: Solo, the way round is west
- **GIVEN** the same player with a rock that is rounded by the west
- **WHEN** it is called
- **THEN** the flag stands at the left end of the window and its chevrons point west

#### Scenario: Solo, a fin
- **GIVEN** a solo player, offline, on a raft
- **WHEN** a fin is called on the west side
- **THEN** its line has the red edge and no chevrons, because it asks to shoo the shark and not to row

#### Scenario: Solo, it hit
- **GIVEN** a solo player, offline, whose raft was just hit by a rock
- **WHEN** the row says so
- **THEN** the line has no red edge

#### Scenario: Reduced flashes
- **GIVEN** a solo player, offline, with "Reducir destellos" on and a rock called
- **WHEN** the row is drawn for 2 s
- **THEN** the three chevrons are lit all the time and the edge does not change

### Requirement: A party starts a crossing apart
Two or more riders of one raft SHALL start a crossing in a row round the middle of its deck, 14 px from one to the next and 11 px when they are four, so that nobody hides another's face and everybody stands on boards also on a breaking raft; swimmers with no raft start as far apart, one over another. Whoever turns up on a raft already at sea, or climbs back onto it with somebody else aboard, SHALL stand at the spot of that row that is furthest from everybody on it. A rider alone SHALL start where a crossing has always begun, 12 px from the middle. The companions' seats SHALL be clear of a full row's outer riders.

#### Scenario: Four aboard
- **GIVEN** four riders on one raft
- **WHEN** the crossing starts
- **THEN** each stands on its boards 11 px from the next, two on each side of its middle, whether the raft is whole, worn or breaking

#### Scenario: A fourth at sea
- **GIVEN** three riders of one raft who stand where they began
- **WHEN** a fourth turns up aboard
- **THEN** the fourth stands between two of them, 7 px from each, and on no one's place

#### Scenario: Exactly 1 rider
- **GIVEN** exactly 1 player, offline
- **WHEN** their crossing starts
- **THEN** they stand where they always stood

### Requirement: Drowning is named in time
A rider in the water whose strength lasts 8 s or less (`drown_lead_s`, at the rate the water takes it from them there, with what they float on) SHALL read so on the crossing's danger line: "¡Súbete ya, que sin fuerza te ahogas!", before any other line, while there is a deck or a board to climb; and "Casi sin fuerza. En cero, te ahogas." when there is none, as one call among the others, the newest first. At 0 strength, while the water takes their health, the line SHALL say before anything else that they are drowning ("¡Te ahogas! ¡Súbete!", or "¡Te ahogas! ¡Agárrate de lo que sea!" with nothing to climb); only a rider who can float the broken raft again, with their own wood or with a piece of it and the rest in the bags of friends in the water, reads how to do that first. A worn life vest drowns nobody and says nothing, and nobody who is down reads any of it. Each rider reads their own, on their own peer. With exactly 1 player, offline, the same.

#### Scenario: Solo, running out
- **GIVEN** a lone rider in the water beside their raft whose strength lasts 7 s
- **WHEN** the crossing's line is drawn
- **THEN** it says "¡Súbete ya, que sin fuerza te ahogas!", with time to climb twice over

#### Scenario: Solo, no deck left
- **GIVEN** the same rider with no wood, thrown in with 10 energy as the raft breaks
- **WHEN** the line is drawn
- **THEN** it says "¡Te ahogas! ¡Agárrate de lo que sea!" and not that the raft broke

#### Scenario: A client's own strength
- **GIVEN** a host aboard and a client in the water with 0 energy
- **WHEN** both read their line
- **THEN** the client reads that they are drowning, and the host does not

### Requirement: Who needs help is told until it is read
The line that somebody or something met on a crossing is out there (a castaway, a turtle in a net, a dolphin pod, another raft) SHALL be due from when it comes into sight (5 s before it is alongside) until it has been on the reader's row for its own line time, for as long as it is still on the sea and nobody has taken it. While the row says something else it waits; cut short it comes back whole, and after 2.5 s (data) on the row it counts as read and does not come back. It SHALL come right after the dangers of "A danger's call comes first", and, when it is of who needs help (the castaway, the turtle; "Who needs help goes before a danger already told"), before one of them that was told for its line's time already and lands later than a rock's lead (5 s, data), as a waterspout is called half a minute ahead; and before how a swell went, the crossing's opening pages, which wait for it, the cutter's hails and how its pass ended, a sargassum mat and the rest; while the cutter is after the vessel it SHALL wait. Each peer reads its own row from what it already has; nothing is sent, and the crossing does not change. With exactly 1 player, offline, the same.

#### Scenario: Solo, a fin over the castaway's call
- **GIVEN** one offline rider on a raft with a castaway due alongside at 30 s and a fin that strikes at 28 s
- **WHEN** the crossing runs
- **THEN** the fin has the row until it strikes, and then the castaway's call is up for at least 2.5 s, once, while he is still out there

#### Scenario: Solo, a waterspout still far
- **GIVEN** one offline rider on a raft with a castaway due alongside at 30 s and a waterspout that lands at 40 s, called since 20 s
- **WHEN** the castaway comes into sight
- **THEN** his call is read while the waterspout is still far, and the waterspout has the row again for its last 5 s

#### Scenario: Solo, he is aboard already
- **GIVEN** one offline rider who pulled the castaway up while the row called a danger
- **WHEN** the danger has passed
- **THEN** the row says how he came aboard, and never that he is out there

#### Scenario: Solo, under the sweep
- **GIVEN** one offline rider lying flat under the cutter's sweep, with a castaway coming into sight
- **WHEN** the loudhailer goes on
- **THEN** the row says that he is out there and then goes back to the loudhailer, and with the cutter in chase it says nothing of him

#### Scenario: Solo, as the last crossing opens
- **GIVEN** one offline rider whose final crossing opens as a castaway comes into sight
- **WHEN** both have something to say
- **THEN** the castaway's call is up for its time and the opening's page comes back whole after it

### Requirement: A squall that is far waits its turn
A squall's far call SHALL name the squall in every one of its ways. It SHALL wait while a danger, the crossing's opening pages or the cutter's words have the row (its call, its hails, its chase and how its pass ended), and then show for its line's time, from its beginning if it was cut short, once: its moment is the first in which it was due, though a watch taken at the bow or left brings the calls forward or back. Once the squall's near call may speak, the far one SHALL NOT. The near call waits for nobody. Each peer reads its own row; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a squall behind the cutter
- **GIVEN** one offline rider whose cutter sweeps from 30 s to 40 s and whose squall hits at 64 s
- **WHEN** the far call falls due at 34 s
- **THEN** the row keeps to the loudhailer and to how the light went by, and then says "Raya negra en el horizonte: turbonada, y viene pa'cá." for its whole time

#### Scenario: Solo, no time left for the far call
- **GIVEN** the same rider with a squall that hits 8 s after the cutter has gone
- **WHEN** the cutter leaves the row
- **THEN** the near call is what they read, and the far one never shows

### Requirement: Whose words are on the row
What comes out of a cutter's loudhailer (its hails, what it calls in its chase and at the arrest, the American one's too) SHALL be on the crossing's line row in quotation marks, «...» in Spanish and "..." in English, each line still within the row's lines in both sizes of the letters. What the riders themselves say of a cutter (the warning, its side, that it saw them, how it went by, that they lost it, that it stayed in port) SHALL NOT be. The marks are put in one place, as the line is shown, and are not in the data. With exactly 1 player, offline, the same.

#### Scenario: Solo, the light goes by
- **GIVEN** one offline rider tied down under the sweep of either cutter
- **WHEN** the loudhailer speaks and then the light passes
- **THEN** the hail is in quotation marks, and "Siguieron de largo. Nadie nos vio: esos regañan al mar entero, por si acaso." or its like has none

### Requirement: A side called stays called
The way out named for a waterspout, to a rider aboard, and for a rock, debris or a waterspout, to one in the water, SHALL stay the one named, until the other way has become shorter by 2 tiles (data in code, the rocks' own), so letting go of the paddle or one stroke back never turns it round. It is forgotten when that thing has gone or the swimmer is out of its lane, and asked anew if they come back into it. For the swimmer a side with no sea left is never named. With exactly 1 player, offline, the same.

#### Scenario: Solo, paddling from a waterspout
- **GIVEN** one offline rider on a raft told to paddle right, away from a waterspout
- **WHEN** the current takes the raft a little left of its middle
- **THEN** the row still says right, and says left only once the raft is more than a tile past the middle

#### Scenario: Solo, swimming from a rock
- **GIVEN** one offline player in the water told to swim right of a rock dead ahead
- **WHEN** they drift a little to the left of its middle
- **THEN** the row still says right until they are out of its lane or it has passed

### Requirement: The Strait with the course held
When somebody aboard holds the vessel's course as the final crossing opens (a navigator, or the party's position known), the first page of its opening SHALL say that the course holds and that sharks, and a squall where one is to come, are what is left, and SHALL NOT say that the current drags them east. Each way of the opening has such a first page, in its own voice and in both languages, the fisherman's opening too; its second page is the same as ever. The page of Caridad's lamp is not shown then. A client waits for the host's word on the course before it opens. With exactly 1 player, offline, the same: the lone player is their own navigator.

#### Scenario: Solo, a navigator on the last stretch
- **GIVEN** one offline player with a compass and charts aboard a raft on the final crossing, with a squall still to come
- **WHEN** it opens
- **THEN** the row reads "El Estrecho. La corriente hala, y el rumbo 'tá agarrao. Quedan tiburones, y casi siempre turbonada.", and then the usual page about the last patrol and Florida

#### Scenario: Solo, with nobody to hold it
- **GIVEN** the same player with no compass
- **WHEN** the final crossing opens
- **THEN** the first page says that the current drags them east

### Requirement: The Stream has five ways for whoever holds the course
The Gulf Stream's line for the navigator whose course is held as a crossing opens SHALL have at least five ways, so that a run's crossings and the first one of the next run each begin with another. Each says that the Stream goes east and that staying aboard is what holds the course. With exactly 1 player, offline, the same.

#### Scenario: Solo, two runs with a navigator
- **GIVEN** one offline player who crosses the Stream three times a run with a compass and charts
- **WHEN** the first Stream crossing of their second run opens
- **THEN** its line is none of the three they read in the run before

### Requirement: With somebody out there nobody jokes
While somebody or something met on the crossing is on the sea, and while how it ended is still to be read, nobody aboard SHALL say a line over their head about what floats by. The empty raft that passes meanwhile stays seen, not told. A rider in the water SHALL NOT read that the ropes took part of the hit that threw them in: their row says to climb aboard. Each peer reads its own row; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, an empty raft beside a castaway
- **GIVEN** one offline rider on a raft with a castaway alongside and an empty raft drifting past
- **WHEN** the empty raft comes into sight
- **THEN** they say nothing of it, and with nobody in the water they would

#### Scenario: Solo, thrown in with the ropes tight
- **GIVEN** one offline rider, not tied down, on a raft with its ropes tight
- **WHEN** a squall throws them into the water
- **THEN** their row says to climb aboard, and not that the rope held

### Requirement: The danger's flag beside large letters
With "Letra: Grande" a called danger's flag SHALL stand beside the words and never over them, whatever the line and the side to row, and clear of the raft's window. The line SHALL be broken into rows that leave the flag its place, still within the most rows a large line takes. With the letters as they come, and for a line with no flag, the rows SHALL be as before. Drawing only; a solo player offline sees the same.

#### Scenario: Solo, a waterspout in large letters
- **GIVEN** a solo player, offline, with "Letra: Grande", on a raft with a waterspout on its course
- **WHEN** it is called, rounded by the east or by the west
- **THEN** the chevrons stand beside "¡Una tromba...!" on the side to row, over none of its words and clear of the raft's window

#### Scenario: Solo, a line with nothing to row away from
- **GIVEN** the same player and a fin called on the west side
- **WHEN** its line is written
- **THEN** it has no flag, and its rows are as wide as any other line's

### Requirement: Who needs help goes before a danger already told
Of what is met on a crossing, only who needs help (data: the castaway, the turtle in a net) SHALL come before a danger that was told for its line's time and lands later than a rock's lead. The call of a dolphin pod, of another raft or of any other SHALL wait until no danger has the row, and be said if it is still out there. Solo, offline, the same.

#### Scenario: Solo, a dolphin pod as a squall comes
- **GIVEN** one offline rider told to tie down, with a dolphin pod coming into sight
- **WHEN** the line's own time has passed and the squall has not
- **THEN** the row still says to tie down

#### Scenario: Solo, a castaway as a squall comes
- **GIVEN** one offline rider told to tie down, with a castaway coming into sight while the squall is more than 5 s away
- **WHEN** the line's own time has passed
- **THEN** the row says that he is out there

### Requirement: Nobody hides from a cutter that sees nothing
While fog blinds the cutter, its warning and the call of its side SHALL say that it cannot see, and SHALL NOT say to tie down, to lie flat or to put a light out. Both cutters, the guard's and the American one, SHALL have such lines in both languages, each within two rows. Its call then asks nothing, so it SHALL be drawn as news, with no red edge and no signal of danger, unless it chases them already. With the air clear the lines are the usual ones, and when it clears while the cutter is there its side SHALL be called again, as a danger. Solo, offline, the same.

#### Scenario: Solo, the cutter in the fog
- **GIVEN** one offline rider on a raft in fog with a cutter due from the east
- **WHEN** it is called
- **THEN** the row says that it is on the right and cannot see them, with no red edge

#### Scenario: Solo, the fog lifts over it
- **GIVEN** the same rider, told so
- **WHEN** the fog lifts before the cutter has gone by
- **THEN** the row calls it again and says to tie down or paddle the other way

### Requirement: The opening waits for whoever is overboard
A crossing's opening SHALL NOT be shown to a rider in the water, with their vessel afloat or broken, unless the crossing is one that is swum, nor to a dead one. Its time SHALL stand still meanwhile, so that it comes back whole once they are aboard, except a page that was up for its reading time, which counts as read. Solo, offline, the same.

#### Scenario: Solo, thrown in as the Stream opens
- **GIVEN** one offline rider who falls in as the Gulf Stream's opening tells them to stay aboard
- **WHEN** they are in the water, and then back on deck
- **THEN** the row says how to get back aboard, and then the opening again for its whole time

### Requirement: No bottle before the buoy
The host SHALL remove the bottle of "Bottle with a note" from the plan of a crossing whose next island has no sand to land on, as the final approach's buoy, and of one that lands on the secret cay, because its note speaks of a pole planted there. Every other beat SHALL stay where the dice put it. Solo, offline, the same.

#### Scenario: Solo, the buoy ahead
- **GIVEN** exactly one player, offline, whose next island is the buoy, on a seed whose dice put a bottle in the plan
- **WHEN** the crossing starts
- **THEN** its plan holds no bottle

#### Scenario: Solo, the bar ahead
- **GIVEN** the same with the bar as the next island
- **WHEN** the crossing starts
- **THEN** its plan holds the bottle

#### Scenario: Solo, the secret cay ahead
- **GIVEN** exactly one player, offline, with the map and the compass aboard, on a seed whose dice put a bottle in the plan
- **WHEN** the crossing starts
- **THEN** its plan holds no bottle, and with either piece left behind it holds it

### Requirement: The castaway rides to land
A castaway pulled aboard SHALL stay with the riders until the crossing ends, and get off where they land. He takes no place of the vessel's capacity and asks for nothing. An encounter SHALL name in its data who rides on, if anybody: the turtle, the dolphins and the other raft name nobody. The same with exactly 1 player, offline.

#### Scenario: Solo, he gets off with the player
- **GIVEN** one offline player who pulled the castaway aboard
- **WHEN** the crossing ends
- **THEN** he rides no more, and until then he did

#### Scenario: Solo, a turtle set free
- **GIVEN** one offline player who freed the tangled turtle
- **WHEN** the crossing goes on
- **THEN** nobody rides with them

### Requirement: A danger called to whoever is down
To a rider who lies on the deck, or floats, with no strength left, or who died, the crossing HUD's row SHALL call each danger and leave out what it asks for: "¡Aleta por la derecha!", "¡Palos al frente!", "¡Ahí viene!", "¡Al agua!". They read of no turtle to let go, and no side is marked for them to go to. What asks nothing of its reader is said whole: the call of a cutter that the fog blinds, and, to whoever is shown it ("The opening waits for whoever is overboard"), the page a crossing opens with when it says only what is so (that the plane called the American cutter in, or that the cutter sees nothing in this fog); a page that says how to hide or that the course has to be held is kept from them. The jellyfish are called to them without the order to turn, and no way of the far squall's line, nor of the page in fog, orders anything to anybody. The riders on their feet read every call as before. With exactly 1 player, offline, whoever lies on the deck in the seconds their bonuses give reads the same.

#### Scenario: Two on a raft, one down
- **GIVEN** Papo down on the deck, Yuni on her feet and a fin on the left
- **WHEN** it is called
- **THEN** his row reads "¡Aleta por la izquierda!" and hers goes on with where to go and what to hold

#### Scenario: A squall
- **THEN** Papo reads "¡Ahí viene!" and no order to tie down

#### Scenario: In the water
- **GIVEN** Papo thrown in with no strength left
- **THEN** he reads "¡Al agua!" and is not told to climb aboard

#### Scenario: Alone
- **GIVEN** exactly 1 player, offline, aboard and on their feet
- **THEN** every call reads as it did

#### Scenario: Solo, the cutter in fog
- **GIVEN** one offline player who lies on the deck in a last stand as a crossing with a cutter begins, in fog
- **WHEN** the crossing's opening page shows
- **THEN** it says that the cutter is out there and sees nothing, and orders nothing
- **WHEN** the air is clear instead
- **THEN** no page tells them how to keep out of its light

#### Scenario: Solo, jellyfish ahead
- **GIVEN** the same player, who knows how to read the water, and jellyfish ahead of the raft
- **WHEN** they are called
- **THEN** the row reads "¡Medusas al frente!" and does not say to turn

### Requirement: A guest's sea never steps back
On a guest the crossing's clock SHALL NOT go back for a small difference: while it is ahead of what the host last told by less than 0.25 s (data of the drawing, not of the rules), it SHALL stand still for as long as it is ahead, and go on with the host's. A larger difference SHALL be taken at once, as before, and so SHALL the clock of whoever joins. What struck the vessel in a frame SHALL be looked for after that frame's clock has moved, so what lies against the hull is drawn there until it breaks or goes round, on a guest as on the host. The host's own clock, and a solo player's, do not change.

#### Scenario: A word that comes a little late
- **GIVEN** a guest whose crossing clock reads 20.10 s
- **WHEN** the host's state arrives with 20.02 s
- **THEN** the guest's clock reads 20.10 s, stands there for 0.08 s and goes on

#### Scenario: Far off
- **GIVEN** a guest whose clock reads 20 s
- **WHEN** the host's state arrives with 19 s, or with 21 s
- **THEN** the guest's clock reads what the host's says

#### Scenario: Driftwood on a guest's screen
- **GIVEN** a host and a guest on a raft, and driftwood in the raft's lane
- **WHEN** it strikes
- **THEN** in every frame on the guest's screen it lies at the hull, whole or in two, and in none it is gone or under the planks

#### Scenario: Solo
- **GIVEN** a 1-player crossing, offline
- **WHEN** it runs
- **THEN** its clock is its own and nothing waits

### Requirement: A swell about to land keeps the row
For a rider aboard, on their feet and not tied, a called swell SHALL have the line row for its last 1.5 s (data), and no call made within the line's time (3 s) of its landing takes the row before: the exception to "A danger's call comes first". What is said once (a leak, a rock that hit, a squall that asks nothing) SHALL then be read from the swell's landing, but for the last 1.5 s of what lands next. The others are read as "What waited for the wave" says. Nothing is sent. Solo, offline, the same.

#### Scenario: Solo, a fin called as the wave comes
- **GIVEN** one offline rider, loose, with a swell landing at 20 s and a fin that strikes at 23 s
- **WHEN** the fin is called at 18 s
- **THEN** the row says to hold on until the swell has landed, and then says which side the fin is on

#### Scenario: Solo, a hole as the wave comes
- **GIVEN** the same rider, with a hole opened 1.5 s before the swell lands
- **WHEN** the swell has landed and they held on
- **THEN** the row says that there is a hole for its whole 3 s

#### Scenario: Solo, a hole and then a fin
- **GIVEN** the same rider, with that hole and a fin that strikes 3 s after the swell
- **WHEN** the swell has landed and they held on
- **THEN** the row says that there is a hole, and in the last 1.5 s which side the fin is on

#### Scenario: Solo, a squall that asks nothing
- **GIVEN** one offline rider on the fishing boat, which no squall throws them from, with a squall called 2.5 s before a swell lands
- **WHEN** the swell has landed
- **THEN** the row says that the squall comes for its whole 3 s

#### Scenario: Solo, tied down
- **GIVEN** one offline rider tied down
- **WHEN** a fin is called 2 s before a swell lands
- **THEN** the row says which side the fin is on at once

### Requirement: A bolt in the water is a sight
The first bolt of a crossing that falls in the water near a rider aboard SHALL be spoken of once, in one of at least three ways that give no order. The line that says to get down SHALL be said at sea only of a bolt on the mast, also after one in the water, and nothing more is said after it. Ashore the line is the usual one. Each peer says it for its own player. Solo, offline, the same.

#### Scenario: Solo, one in the water and then the mast
- **GIVEN** one offline rider on a raft with its sail set in a squall
- **WHEN** a bolt falls in the water beside them and a later one on the mast
- **THEN** the first is spoken of with no order in it, and at the second they say to get down

### Requirement: The Strait's opening makes no bargain
The opening of a final crossing that has a squall still to come ("The Strait's opening knows its sky") SHALL name it as what nearly always comes, in every way and in both languages, and no opening SHALL say that whoever hurries is spared it.

#### Scenario: Solo, on the Strait
- **GIVEN** one offline rider on the final crossing, with a squall still to come
- **WHEN** it opens
- **THEN** the row names the current, the sharks and a squall, within two rows

### Requirement: What waited for the wave
A call that "A swell about to land keeps the row" puts off SHALL count as made when the swell lands, whatever it asks for. Of several, what is said once SHALL be read first and then the one that hits soonest. What waited and asks for something SHALL NOT take the row from a danger called before that lands within its time and the 1.5 s after it; what is said once leaves that danger its last 1.5 s, as "A swell about to land keeps the row" says. One that hits soonest SHALL keep its own 3 s before a danger called after the swell takes the row. When each danger hits SHALL NOT change. Solo, offline, the same.

#### Scenario: Solo, a rock and a squall
- **GIVEN** one offline rider, loose, with a swell landing at 30 s, a rock 3 s after it and a squall 9.5 s after it, both called while the wave has the row
- **WHEN** the swell has landed and they held on
- **THEN** the row says which way to paddle until the rock is passed, and then to tie down

#### Scenario: Solo, a squall called just after
- **GIVEN** that rider with the rock 3 s after the swell and a squall called a moment after it landed
- **WHEN** the swell has landed and they held on
- **THEN** the row says which way to paddle until the rock is passed

#### Scenario: Solo, no wave about
- **GIVEN** the same rider with that rock and that squall and no swell
- **WHEN** each is called
- **THEN** each has the row from its own call on

### Requirement: A hole is told aboard
While the viewer swims, the row SHALL NOT tell of a hole that opens in their vessel. As they are back aboard it SHALL tell of it as of a new one, for its whole time, if there are more holes than they had been told of. One whose line had not had its time as they fell in SHALL count as untold. Solo, offline, the same.

#### Scenario: Solo, thrown in as it opens
- **GIVEN** one offline player in the water beside their raft
- **WHEN** a hole opens in it, and then they climb aboard
- **THEN** the row says to climb while they swim, and tells of the hole once they are aboard

#### Scenario: Solo, swept off by the wave it waited for
- **GIVEN** one offline player, loose, with a hole that opened a second before a swell lands
- **WHEN** the swell sweeps them off and they climb back
- **THEN** the row tells of the hole

### Requirement: Who was never seen is not missed
When an encounter drifts past untaken and this peer's row never told that it was there, the row SHALL say nothing of its going, unless it needed help or its going lowers the rider's Ánimo (the exception to "Encounters at sea" and "How an encounter ended waits its turn"). Solo, offline, the same.

#### Scenario: Solo, dolphins behind the squall
- **GIVEN** one offline rider whose row belongs to a squall and a rock all the while a pod swims by
- **WHEN** the pod is gone
- **THEN** no line says goodbye to it

#### Scenario: Solo, a castaway behind the squall
- **GIVEN** the same rider with a castaway in the place of the pod
- **WHEN** the castaway has fallen behind
- **THEN** the row says so, as the rider's Ánimo falls

### Requirement: The Strait's opening knows its sky
The first page of the final crossing's opening SHALL name a squall only when the crossing's plan has one still to come, before its end, as the page goes up. Each way, with the course held and without, SHALL have a page for either case, within two rows and in both languages. Where it names the last patrol, it SHALL say that it comes in any weather. When the squall keeps that patrol in port, the row SHALL say that it stays there in the time of the page that names it. Solo, offline, the same.

#### Scenario: Solo, with a motor
- **GIVEN** one offline rider on a raft with a motor, whose crossing ends before its squall would fall
- **WHEN** the Strait opens
- **THEN** the row names the current and the sharks and no squall

#### Scenario: Solo, put to sea in a squall
- **GIVEN** the same rider with a raft, who puts to sea as a squall falls
- **WHEN** it has hit and the opening can be read
- **THEN** the row names no squall

#### Scenario: Solo, under sail
- **GIVEN** the same rider with no motor
- **WHEN** the Strait opens
- **THEN** the row names the squall too, and its second page the last patrol, rain or shine

#### Scenario: Solo, the patrol in port
- **GIVEN** the same rider with a squall that leaves no room for the last patrol
- **WHEN** the Strait opens
- **THEN** no page names the patrol, and the row says that it does not come out in this weather

### Requirement: Whoever did not read the letter
A player of the run who did not open the bottle's letter themselves SHALL read in their libreta, on the wreck's island, a line that says that a friend read a letter, what waits there and which way, and not the line of whoever read it. At the sight of another rag inland on that island both SHALL say that it is another one, and only whoever read the letter SHALL speak of the bottle. A run taken up again keeps it for the host's player (or the lone one); a friend who comes back to it counts as not having read it. Nothing is sent. With exactly 1 player, offline, whoever finds the bottle has read it.

#### Scenario: A friend's bottle
- **GIVEN** two players, one of whom took the bottle and read its letter
- **WHEN** both land on the wreck's island
- **THEN** each libreta names the way to the wreck, and only the reader's speaks of the letter as their own

#### Scenario: Solo, their own bottle
- **GIVEN** exactly one player, offline, who read the letter
- **WHEN** they land on the wreck's island
- **THEN** their libreta has the line it always had
