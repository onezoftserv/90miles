## ADDED Requirements

### Requirement: What lies on the course is called
A rock or debris (not a waterspout nor a sargassum mat, which have their own lines) that would hit the vessel if nobody paddled from now on SHALL be called on the row of every rider with a vessel afloat, from when it shows on the sea (2 s sooner when a lookout has seen it) until it lands or it would no longer hit: "¡Piedra al frente! ¡Rema pa' la derecha!" ("Rock ahead! Paddle right!"), and "¡Palos al frente!" for debris, naming the shorter way that clears it and whatever comes within 1.5 s of it inside the vessel's limits. It is a danger's call like the rest ("A danger's call comes first"). One that passes wide is not called. When a rock hits, the row SHALL say "¡Nos dio una piedra! La próxima se esquiva remando." for a line's time. Each peer reads its own row from what it has; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo, a rock a tile west
- **GIVEN** one offline rider on a raft with a rock one tile west of its course at 20 s
- **WHEN** the crossing reaches 15 s
- **THEN** the row reads "¡Piedra al frente! ¡Rema pa' la derecha!", and it leaves once the raft is far enough east that the current will not bring it back in time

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

## MODIFIED Requirements

### Requirement: The lookout's earlier warnings
While there is a lookout, the whole party SHALL be warned of each rolled beat 2 s sooner (`vigia_lead_s`):
- a shark pass's fin, its shark and its shoo point show 7 s before the strike instead of 5, and the fin's line shows from then;
- a rock or debris is called 2 s before it shows at the sea's north edge: a mark at that edge in its lane until the hazard itself is on the sea, and, when it is on the vessel's course, its call that much sooner ("What lies on the course is called");
- the squall's two lines show 2 s sooner (32 s and 12 s before its hit).
When a lookout takes the watch the warning line reads "Vigía en la proa: se ve más lejos." for its usual time, unless a warning is on it. Flotsam is never called early. A beat that was called early stays called if the watch then ends. The host decides which beats were called early and sends them with the crossing's state, so every peer shows the same marks and lines. Hits, lanes, timings of the beats themselves and every other crossing rule are unchanged, and with no lookout every warning comes at its usual time. The lines are data in `crossing_text.tres`.

With exactly 1 player the one rider's watch gives the same 2 s.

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

### Requirement: Free hands are told a job
A rider who has stood aboard, untied, on their feet, holding nothing down and not on watch, with nothing on their line row for `job_quiet_s` (8 s), SHALL read on that row one job nobody is at, for `job_show_s` (5 s): the paddle, if they have a vessel afloat to paddle, the watch at the bow, or the hand line at the stern if they carry something that line-fishes and the line is aboard. Each job is named at most once a crossing, and no more in that sitting of the game once the reader has done it. Riders in even places of the crew are told of the paddle first, then the bow, then the line; those in odd places the other way round. Every other line comes before it, and it leaves when the job is taken. While it names the bow, a ring opens round the bow's mark on that rider's screen. Each peer does this for itself; nothing is sent. With exactly 1 player, offline, the same.

#### Scenario: Solo on a quiet sea
- **GIVEN** one offline rider with a fishing line on a raft crossing with no beats
- **WHEN** 80 s pass and they do nothing
- **THEN** the row has named the paddle, the watch and the line, once each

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
