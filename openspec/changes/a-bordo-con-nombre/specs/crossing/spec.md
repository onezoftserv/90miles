## MODIFIED Requirements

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

### Requirement: Stern line
A crossing on a shared deck SHALL have a hand line at its stern, aboard at the start. A rider aboard and untied who carries an item with the line-fishing capability pays it out with a held action (1 s); it then trails until the crossing ends or it parts. The host rolls 1 or 2 bites a crossing (the tuning's range), apart from each other and from the crossing's ends, without taking a draw from the crossing's own generator. A bite while the line trails is called on every rider's HUD, and only a rider who carries such an item, or who is alone aboard, SHALL be sent to the stern by it, and nobody who lies there with no strength: anybody else reads that something is biting there. It waits the bite window (6 s) for a rider to take the line; otherwise the fish is gone and the line still trails. A bite while the line is aboard passes unseen. With a fish on, a rider holding interact at the line reels and one who lets go eases; the fish rests and runs in turn, starting with a rest. Reeling during a rest brings the fish in; reeling during a run brings nothing in and loads the line; easing unloads it, and during a run the fish takes a little back. A line loaded to the top parts: the fish is lost, the line item loses the tuning's uses and the line is aboard again. A fish brought all the way in is landed: the tuning's catch (2 raw fish) goes to the rider who landed it and the line item loses 1 use. A fight longer than the tuning's limit is lost. The line that tells a lost fish or a parted line SHALL name whoever reeled last since the bite to everybody but them ("Se le soltó a Yadira."); with nobody known it names nobody. A fish that does not fit in the bag floats beside the deck ("What the sea takes"). Each level of Pesca SHALL shorten the pay-out hold and bring the fish in by as much as it speeds fishing ashore. Boards and swimmers have no line. The host owns the line's state and sends it with the play state; every number is data (`troll_tuning.tres`). Solo: one rider pays out, reels and eases alone; the trailing line needs no hand.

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

### Requirement: Overshoot warning line
While the vessel is still pushed and has drifted at least the warn share, the crossing HUD's line SHALL say "¡Nos vamos pa'l este!". When a navigator aboard starts holding the course it SHALL say "¡Rumbo aguantao, asere!" for the usual line time (one of several ways). When the course is lost because that navigator went overboard, and they hold it again once back aboard, it SHALL say so in other words («De vuelta arriba, y la corriente haciéndose la boba.», several ways): nobody is cheered for the steering who just fell in. Those words are for a navigator, or for whoever is alone aboard; the others, who never left the deck, read the first ones. No warning SHALL show while the course is held. The drift line SHALL come after every other line, the warning and the first way of holding the course SHALL fit one row (at most 29 characters), and every other way two. The same holds with exactly 1 player.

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
