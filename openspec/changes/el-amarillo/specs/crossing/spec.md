## ADDED Requirements

### Requirement: The price of a heading
A crossing that leaves for a heading with a small print, on a vessel the print holds for ("The small print of a heading" of `journey`), SHALL be rolled by the host with the dice of that run, island, route and try, and have what that print says:

| Print | What the crossing has |
| --- | --- |
| `veril` | It lasts 0.75 of what it would have; and two shark passes more than its plan has left once the cutter has had its turn |
| `bajo` | It lasts 1.25 times what it would have, never past 130 s; no shark passes, not even for a landed fish's blood; and two sargassum mats more, each in the place of a debris, or else of a plain piece, 12 s from any other where they can be |
| `lancha` | The cutter, as after a report; and from the start to the reef line no rock, no debris, no mat and nothing afloat to pick up or to meet: no piece, bottle, bale or encounter |
| `crucero` | Every plain piece twice, the twin at the same moment on the other side of the raft; and every plain debris twice, the twin three lanes from it, toward the raft's line and past it (to either side for one on the line), so the two are a wall with one way round |
| `vecina` | The other balseros' raft, for certain, in the place of a plain piece |
| `novedad` | Nothing else |

*Plain* means what the paced beats bring: not a bottle, a bale, an encounter, a mat, a waterspout or the reef line.

The length SHALL be changed last of all that gives it, after the ramp's seconds and today's cap, and before the plan is rolled: by `veril` and `bajo` the same dice make another sea, whole and paced for its own length. The other four leave the length and the roll as they were, and what they do not name stays as it was rolled. Everything but the length SHALL be done in one pass after the tow, the outboard, the bottle, the bale and the cutter have had their turn, and before the Strait, the tiger and a neighbour. What is added SHALL keep out of the cutter's window and a squall's blow. An added shark SHALL take a free time of the plan; where there is none, the place of a plain piece, or else of a debris, or else of a rock, 8 s from any other pass; and only where nothing gives that, closer. So the print holds with four aboard as with one. The pairs of `crucero`, the empty water of `lancha` and the lengths of `veril` and `bajo` are what the pacing and the ramp make way for ("Crossing pacing", "The ramp at sea"). The numbers in the table are data. With exactly 1 player, offline, the same.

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

#### Scenario: Four aboard
- **GIVEN** a party of four whose plan has no free time left
- **WHEN** they leave by a heading with `veril`
- **THEN** two plain pieces of the plan are sharks instead, and nothing comes closer to another than the pacing allows

#### Scenario: Solo, nothing to report
- **GIVEN** the same run played twice up to island 3, once with `novedad` on the heading taken and once with the prints held off
- **WHEN** the two crossings are compared
- **THEN** they are the same beat by beat

### Requirement: What was read is what comes
No print SHALL ever be untrue of the crossing it was read for. If a squall was warned and keeps the cutter in port, a crossing by `lancha` still has its empty water, and the riders are told as always that the cutter stayed in; a second cutter SHALL not come when a report had already brought one, nor a second raft of the other balseros when one was dealt. If the crossing begins in fog, `veril` still brings its sharks. A tow cuts the crossing it is given, and the print then holds for what is left. A neighbour clears its own stretch after the print has had its turn, and that is the one thing that may take something back. What the sea or a report brings besides SHALL not be hidden or taken away by any print. With exactly 1 player, offline, the same.

#### Scenario: Solo, every print kept
- **GIVEN** each of the six prints, on 400 crossings leaving each island it is dealt on, with 1 rider and with 4, in calm, with a squall warned, in fog and after the norte's three levels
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

## MODIFIED Requirements

### Requirement: The run's seed deals its seas
Every crossing a run launches SHALL be rolled from dice the host seeds with the run's seed, the journey index of the island it leaves, its route and how many crossings the run launched by that route from that island before. The creatures that ride along and the perching bird's choice SHALL be dealt from the same seed. The count SHALL be kept with a run that is put down, and the crossings SHALL go on being numbered from it. A crossing's dice SHALL be read by the host only; clients receive the plan. Nothing a player does ashore changes them, but the sky, the number of riders, the ramp stage and the small print of the heading taken ("The price of a heading") still weigh on what they give. The same holds with exactly 1 player, offline.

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

#### Scenario: Solo, two roads out of one island
- **GIVEN** one offline player who leaves island 3 by raft in two runs of the same seed, once by a heading with `crucero` and once by one with `novedad`
- **WHEN** the two crossings are compared
- **THEN** they have the same length and the same beats, but for the twins of the first

### Requirement: Crossing length
A crossing SHALL last a length rolled on the host from the route's crossing duration (`duration_s`, within 60-120 s), lengthened by the ramp ("The ramp at sea") and never past 120 s, and then made shorter or longer by the small print of its heading ("The price of a heading"; never past 130 s), and SHALL end when that time has passed whatever happened on the way. Sandbar and coast cay routes are stage 0 crossings: the raft lasts 60-90 s and binoculars-and-swim 60 s. The same holds with exactly 1 player.

#### Scenario: Crossing lasts its length
- GIVEN a raft route whose crossing duration is 75-75 s
- WHEN the crossing has run 74.9 s
- THEN it has not ended, and at 75 s it ends

#### Scenario: Solo finishes a coast crossing alone
- GIVEN a 1-player run on a 60 s raft crossing with no threat events
- WHEN the crossing runs to its end
- THEN it ends at 60 s with the player aboard and the raft at integrity 100

### Requirement: Blood in the water
A landed fish SHALL draw a shark through the crossing's shark passes: the host adds a shark pass the tuning's delay (8 s, never less than the shark's warning lead) after the landing, and calls off the next pass of the plan that was still to come and not yet warned; any after that one comes as planned. No pass is added while a fin already circles, when the tuning's count for the crossing (1) is spent, when the crossing would end first, or when the heading taken has no sharks (`bajo`, "The price of a heading"). The added pass is warned, shooed and resolved exactly as a pass of the plan. It is appended after the plan's sorted beats on every peer, so the indexes that name fins, shooed passes and taken flotsam do not move; a joiner's snapshot keeps the same order.

#### Scenario: Solo draws a shark where none was coming
- **GIVEN** a plan with no shark pass and a fish landed at time T
- **WHEN** the crossing runs on
- **THEN** a fin is warned before T + 8 s and the pass strikes the raft at T + 8 s unless it is shooed

#### Scenario: The plan's shark comes sooner
- **GIVEN** a plan with a shark pass at 70 s and a fish landed near 15 s
- **WHEN** the crossing runs to 80 s with the new fin shooed
- **THEN** the pass at 70 s never showed a fin or struck, and the raft took no shark hit

#### Scenario: Solo, two still to come
- **GIVEN** one offline player on a crossing by a heading with `veril`, with passes planned at 25 s and 45 s and a fish landed at 10 s
- **WHEN** the crossing runs on
- **THEN** a fin comes for the fish at 18 s, none at 25 s, and the one at 45 s comes

#### Scenario: Host and client agree on the new pass
- **GIVEN** a host and a client on one raft
- **WHEN** the host draws a shark
- **THEN** the client's plan holds the same pass at the same index and shows its fin

#### Scenario: Solo, a fish landed over the shoals
- **GIVEN** one offline player on a crossing by a heading with `bajo`
- **WHEN** they land a fish at 20 s
- **THEN** no shark is drawn

### Requirement: The cutter closes the coast
The host SHALL add one cutter beat to the plan of a crossing that closes an act its tuning lists (the coast), in a window no other beat shares, clear of a squall's blow. A crossing by a heading with `lancha` ("The price of a heading") SHALL have one too, by the same rules. When no window fits, no cutter SHALL come, and if a squall was the reason the riders SHALL be told the cutter stayed in port. A squall is the reason only on a crossing long enough for the cutter without it: where a tow or the motor left no room, no cutter comes and nothing is said.

#### Scenario: The crossing out of the coast meets the cutter
- **GIVEN** a party on the coast cay, the last island of act 1
- **WHEN** it launches for the first reef
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window

#### Scenario: Other crossings do not
- **GIVEN** a party on the sandbar, or on a reef inside act 2 whose heading has no `lancha`
- **WHEN** it launches
- **THEN** the plan holds no cutter beat

#### Scenario: Solo, a tow too short for the cutter
- **GIVEN** exactly one offline player on the coast cay whose crossing a tow cut to 32 s, with a squall rolled for 70 s
- **WHEN** it launches
- **THEN** no cutter comes, and no line says that one stayed in port

### Requirement: The other balseros' raft
On a raft crossing left from the second island or later, the other balseros' raft SHALL pass 15% of the time, on dice of its own that move no other beat, 6 or 7 tiles from the deck's middle. By a heading with `vecina` ("The price of a heading") it SHALL pass for certain, whatever the vessel, in the place of a plain piece. A line SHALL announce it. While it is in sight a rider aboard SHALL be able to hail it once from the rail on its side: every rider gains 8 Ánimo and the raft rows on. Not hailing it SHALL cost nothing. Clients SHALL mirror the host's outcome, and one offline rider plays it exactly as a party does.

#### Scenario: A lone rider hails strangers
- **GIVEN** one offline player on a crossing whose plan holds the other raft
- **WHEN** they hail it from the rail
- **THEN** they gain 8 Ánimo and the raft is still on the sea

#### Scenario: Nobody hails it
- **GIVEN** one offline player on that crossing
- **WHEN** the raft goes past
- **THEN** a line says so and no Ánimo is lost

#### Scenario: Solo, by the road they took
- **GIVEN** one offline player who leaves island 3 by a heading with `vecina`
- **WHEN** the crossing runs
- **THEN** the other raft comes into sight once, and can be hailed once

### Requirement: The radio brings the cutter
A crossing launched while a run flag the cutter's tuning lists in `radio_flags` is set (a passing boat's report) SHALL meet the cutter as a crossing that closes the coast does ("The cutter closes the coast"), whatever act it closes: one cutter beat in a window no other beat shares, or the in-port line when only a squall left no window. That launch SHALL spend every listed flag, on the host, whether or not a window fitted. The final crossing keeps the Strait's own cutter and gets no second one. With exactly 1 player nothing differs.

#### Scenario: Solo, reported at dawn, met at sea
- **GIVEN** exactly one offline player on the lighthouse key whose report flag `lancha_seis_aviso` is set
- **WHEN** they launch the raft for island 5
- **THEN** the crossing's plan holds one cutter beat with no other beat in its window, and the flag is no longer set

#### Scenario: Unseen, no cutter
- **GIVEN** a party on the lighthouse key with no report flag set, whose heading has no `lancha` ("The price of a heading")
- **WHEN** it launches for island 5
- **THEN** the plan holds no cutter beat

#### Scenario: Every peer meets it
- **GIVEN** a host and a client launching from a lighthouse key whose report flag is set
- **WHEN** the crossing starts
- **THEN** the client's plan holds the same cutter beat as the host's, and the flag is cleared on the client too
