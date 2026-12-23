## Context

What is there today (read at `584c9b20`; the reading is in the project files, `v2-specs/facts/i1` and `i3`; times are a plain raft's, in the crossing's own seconds):

- The last crossing lasts 150 s: 120 rolled and 30 put in before the reef. The cutter's light sweeps from 124 to 134 and its words end at 140; the reef's rocks show at 141, reach the raft at 146, and it lands at 150. Nothing is ever placed between the sweep and the reef.
- Lights already stand on the horizon, from 82 s: the true shore's, on the line, and until 127 s false ones 5 tiles to a side, which cost time to whoever follows them. All of them are drawn at the top edge of the screen, under the day panel (checked with a capture, `v2-specs/last-crossing-lights`).
- One paddler moves the raft 1.5 tiles a second, up to 6 tiles off the line; with nobody paddling it comes back at half a tile a second. One on each side holds it where it is.
- Hiding from the cutter leaves the raft up to 4 tiles off the line, on a side the dice pick.
- The reef line is two rocks 10 tiles apart round a gap up to 3 tiles off the line. The plan travels once and beats are known by their place in it.
- The Stream carries a lone raft a quarter of a tile a second: 37.5 of the 40 tiles that mean being swept past.
- The run bot steers for the clear water and back to the line. It knows no lights.

## Goals / Non-Goals

**Goals:** a choice with no wrong answer, made with the hands already on the paddles; nobody is ever punished for not choosing; it can be read in the 9 to 14 seconds there are with a leak open, letting go of the paddle to bail; the same for one and for four.

**Non-Goals:** a place that is worth more than another; a price for a side; a new way to steer; lights on any other crossing; walking the coast.

## Decisions

- **D1. Ten seconds more, for everybody.** There were seven between the sweep's end and the rocks, not enough to read three hints and paddle 4 tiles. The plan wanted 15 more only for whoever took a side light; that made curiosity a tax, and it does not work: past 160 s a lone raft is swept past the coast. So all pay ten and nobody pays more. They go in last, once the squall, the fins and the cutter have their place: put in first, one plan in sixteen (a squall late in the roll) lets the cutter slide into them.
- **D2. The Stream lets go when the coast shows, and so does the sea.** It is shallow water by then, and it leaves the drift where it is today at that moment (33.5 tiles). Without this the ten seconds would cost a lone player 30 of energy, and would drown somebody who swims the last stretch today and lands with ten of health left: they take nothing from a swimmer. Whoever cannot choose does not pay for the choice.
- **D3. The line moves, not the rocks.** Beats are named by index and sent once, and a late joiner gets the plan as rolled. So nothing in the plan changes: whoever asks for a reef rock's lane gets it plus the chosen light's. The gap is as far from each light as it was from the line, so the three hit and miss alike: five gaps in seven pass clean with nobody paddling, and the other two are one tile away. One number in what the host already sends each second carries it all.
- **D4. The raft makes for a light, and the mark says which.** It drifts to the light with the mark, so whoever has steered may let go and bail: with today's pull back to the line, three seconds of paddling were lost before the choice closed, and the row was telling people to do just that. The mark begins in the middle and only paddling outward takes it to a side, so whoever comes out of the cutter's shadow with their hands off goes straight on. Reading it from the raft's place alone was simpler and gave a side light to everybody who had just hidden, and to whoever was rowing back to the middle. The paddle already in hand does not count, because whoever hides is holding one when the beam goes. Whether the raft is whole and who can paddle make no exception: they need none. Two friends who pull each way go straight on, wherever they are.
- **D5. It is settled 8 seconds before, and the other two go out.** The rocks show 5 seconds before the reef, 7 with a lookout at the bow, so nobody ever sees them move. And nobody has to be told there was a time limit: what cannot be chosen any more is not there.
- **D6. The names are your own.** Somebody who has been to the marina knows it by its lights. That comes in the daily too, because it is what a player knows and gives nothing (`que-viaje-es`, "What a run takes in"). The plan promised that one of the three would always be known; the number cannot know that, and with four places and three lights it happens by itself from the second place on.
- **D7. In every run, the first one too.** The plan kept the lights for the second run on. But they explain themselves in one line, doing nothing is a right answer, and a rule that reads the host's profile would give two friends with one number two different crossings.
- **D8. All three look alike to everybody.** The false lights before them were about who sees what. These say they do not flicker, which is the same line that gave the false ones away ("Las de verdad no parpadean"), and nobody's Ánimo touches them.
- **D9. A coast, not dots.** The lights stand on a low dark strip that comes down from the top of the sea and reaches below the panels (y 43 to 67 of 360 is free on every size of text). It is also the first time anybody sees Florida before the summary. What floats is drawn over it.
- **D10. In words, and in time to read them.** Smell cannot be heard and half the players have the sound off. The hints are the row's, and no sound is new. The cutter's last words keep the row for three seconds first (whoever is lying tied down is waiting for exactly those; after a chase there is no time for them, and everybody has seen the beam go); then the hints hold it for eight, which is what the game's own reading time gives their hundred letters; the rest is for the paddle. A set sail, which runs the clock a quarter faster, gives nothing meanwhile.
- **D11. The first raft to settle chooses for the run.** The place is one (`donde-caimos`, D5). Deciding it at the landing left a hole of 26 seconds in which a second raft chose a light, saw the rocks open in front of it and then read about another place. At the settling, whoever has not settled yet sees one light.
- **D12. The false lights keep their seconds.** Their window is a share of the length, and ten seconds more would have moved them into the searchlight. It is counted as if the lights were not there.
- **D13. What was left out:** a sound for each light, a hint that lies, a light that moves, the reward for the hardest one, steering for swimmers, and the fisherman's own port (it was the only place that came with a rule of its own).

## References

- **DCSS** (`dat/des/portals/bazaar.des`): a portal nobody has found yet says what it is by a noise ("coins being counted"), clearer as you get near, with a clock running; the place is optional and gone if you do nothing. Borrowed: a place announced by one sense and never by name, and a clock that needs no answer. Rejected: missing it as the price of not looking.
- **Shattered Pixel Dungeon** (`GameScene.java`, the switch over `Dungeon.level.feeling`): one line as you arrive says what kind of floor this is. Borrowed: one line, said once, before you see it.
- **Brogue CE** (`RogueMain.c`, `levelFeelings`): the same for its two special depths. Nothing more to take.
- **Don't Starve Together** has no arrival to choose: its boats go where they are steered, over a map (our `docs/REFERENCE_DST.md`, boats). Rejected: free steering. Six tiles are all this sea has.

## Risks / Trade-offs

- **Ten seconds more with a leak open** cost 5 of the raft for each leak, on a crossing where 4 of 13 careful rafts already broke (`docs/reviews/2026-12-22-crossing-review.md`). The run bot has played it already the crude way (a careful player alone, 60 numbers, the ten seconds simply added, with no light to choose and nothing eased for swimmers): of the 47 who set out on the last crossing, 37 landed instead of 39. One of the two died of thirst in those very seconds; the other was rammed by a cutter whose dice had changed with the length, which cannot happen when the ten go in last. So it costs about one landing in fifty, and it is thirst and not the raft that pays it. Task 3.5 measures the finished thing against a line written beforehand; if it does not hold, the lights take the 7 seconds that were already empty and three more, not ten.
- **The fisherman now saves 30 seconds instead of 20.** He is worth it, and he is the one trip on which you do not choose.
- **The row is shared with dangers.** A leak that opens at that moment covers the hints, so the words under the mark say them again, one at a time, as you steer.
- **Three hints in one row.** The crossing's row is measured in pixels, 312 by two rows, and the longest three take 515 of the 624. Test 3.1 puts every deal through the row's own wrap, so a fifth place that does not fit is caught there.
