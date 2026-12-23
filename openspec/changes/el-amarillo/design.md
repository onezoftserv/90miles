## Context

What is there today (read at `6d50a9e5` and `b8f71c7a`; reading and measures in the project files, `v2-specs/facts/h1` to `h4` and `v2-specs/rig-prices`):

- Islands 2, 3 and 4 always have a fork with two islands, dealt by the run's number. Untouched, the arrow points at the first. Any player turns it by holding 0.6 s, as often as they like, until the first crossing leaves.
- The heading changes nothing at sea: the dice of a crossing are the run's number, the island left, the route and the try.
- A crossing's plan is rolled whole on the host at the launch and sent: length, squall, shark (one or none), beats 3 to 9 s apart, and then passes that change it (the tow, the outboard, the bale, the cutter, the Strait, the tiger).
- Its length is the route's roll, plus 8 s a stage, capped at 120 s, in that order (`CrossingTuning.length_at`). A long stay ashore adds up to six stages.
- With four aboard there is no gap left in a plan: one more thing fits in 4 to 8 of 100.
- The cutter comes on nearly every crossing out of island 2 (not when a squall keeps it in port, nor on one as short as the almendrón's), and on others only when somebody reported you.
- From island 3 on the Stream pushes a raft; past 40 tiles it is carried by the next island. With somebody aboard that takes 160 s.
- People who stand somewhere are placed by rules (a place of the island, a palm, a hut); none by the arrow, whose cell they keep off. There is room beside it on 144 of 144 islands counted.
- A talk is a list of line ids; words that depend on the run cannot be said in the talk panel.

## Goals / Non-Goals

**Goals:** the arrow asks something three times a run; the choice can be read in ten seconds; every price is true, and none is a gift or a trap; one man who is worth talking to on every island; whole for one player.

**Non-Goals:** the show of hands (`a-mano-alzada`); the passengers; the six other prints of the plan; a price for whoever swims; a panel to choose in; prints read from the lighthouse; teaching the bot to choose.

## Decisions

- **D1. Half of the runs.** The plan had him at every fork of every run. In the second run in a row he would be furniture, and nothing could hold him back from a new player's first trips but a rule of the profile, which would have to travel to every machine and be off in the daily. Dealt by the number to one run of two, he is one more thing a number brings: the chooser passes over him in the first three trips, what has not come for longest comes first, and a daily or a shared number is the same for everybody.
- **D2. The paper is on all three forks, and he is not where somebody has your raft.** Two people asking about the same raft is one too many. But the choice is the arrow's and not his: the paper, the prompt and the row have it without him. So one pure question to the other deck moves the man and nothing else, and nobody has to explain why one fork of three has no price.
- **D3. By the number, the stop and the offer.** Each print rolls once for each heading and the highest comes; the second heading takes the highest of the rest. The lighthouse, a joiner, a run gone on with and a second try after a capture read the same with nothing sent or kept.
- **D4. Three on island 2, six after.** The cutter already keeps watch on that crossing, so selling it would be selling nothing ("the cutter's included"). The other raft is left out as well, because a neighbour may be due there, and two rafts, a neighbour and a cutter in 75 seconds is a parade. And there is no room for `veril`'s two sharks between a cutter and a squall in what is left of a shortened crossing.
- **D5. No rule about what the crossing already had.** A radio report can bring the cutter to a crossing that was not sold it, a squall can keep a sold one in port, fog has no sharks to lose. The first draft had an exception for each. But the prices are read ashore and all that is decided later, so the man would have to change his mind. What the print says is always true of the crossing; what else the sea brings is the sea.
- **D6. One factor at the end of the length, one pass after the cutter.** `veril` and `bajo` give the roll a copy of the tuning with a factor and a cap of its own, and `length_at` applies them last. A copy of the route does not work: the stage's seconds and today's cap come after the route's roll, and after a long stay ashore a "much shorter" crossing would last the same 120 s. All the rest is one pass after the cutter's: what the tow or the cutter would have eaten is no longer there to be eaten. It keeps out of the cutter's window and the squall's blow, and where there is no room it changes a beat into another instead of adding one. That works for four, where nothing can be added.
- **D7. The six, measured.** The bot's own hands crossed the same seas out of island 3, alone, by raft at 80 of 100, in the calm and at night, once with each price: 480 of them, 300 for `crucero` and 240 for `veril` (the script and the tables are in `v2-specs/rig-prices`). Against the same crossing with none:

  | | Careful: strength lost (17) | Raft broken (5%) | Caught (0) | Pieces taken (2.4) | Seconds (83) | Novice: strength lost (38) | Raft broken (19%) | Caught (0) |
  | --- | --- | --- | --- | --- | --- | --- | --- | --- |
  | `veril` | -1 | -3% | | -0.7 | -21 | +5 | -4% | |
  | `bajo` | -2 | -2% | | +0.8 | +21 | -3 | -2% | |
  | `lancha` | -6 | -4% | +2% | -2.4, all | -1 | -23 | -17% | +15% |
  | `crucero` | +2 | +2% | | +2.4 | 0 | +9 | +7% | |

  Leaving island 2 (160 seas) `bajo` costs a careful hand 2 more of strength and a novice 1 to 2, because there was hardly a shark to lose and there is more sea; `crucero` costs 1 and 4 for 1.3 pieces more. Leaving island 4 (about 100) `veril` costs 3 and 6, and `crucero` 2 and 9. With four aboard, leaving island 3 (80 to 120 seas), it is the same picture: `veril` costs a careful crew 5 less and a novice one 1 less; `crucero` 1 and 8 more, one novice raft in eight more broken, for 3.6 pieces more; `lancha` 10 and 30 less. But `lancha` catches 36 novice rafts of 100 with four aboard, and 15 alone: that is the number for the Duet chat to look at first.

  None is the best at everything, and the two about length mirror each other: one asks for quick hands and saves water (1 of thirst, 2 of Ánimo), the other asks for patience and water (1 more of thirst, 1 less Ánimo). What was tried and left: one shark with 0.85 of the length (nobody could tell it from no price at all); 0.75 with one shark (better than no price for everybody); 0.85 with two (dearer than anything here); the cutter with the pieces still in the water (all of `lancha`'s calm and nothing lost: the best road every time, so now the water is empty of everything); a longer `bajo` (1.4: only longer); `crucero`'s twins straight across (the trash passes by on both sides and costs nothing). `vecina` costs one piece and gives the hail the game already has: 8 Ánimo to everybody, 15 and a gift if this run helped them, 5 less if it robbed them; the print says "if they'll have you".
- **D8. `bajo` stops at 130 s.** The Stream carries a raft past the next island after 160 s with somebody aboard. At 150 a lone player who spent three seconds in the water lost it, for a reason no print had named.
- **D9. Blood calls off one shark, not all.** A landed fish calls off every pass still to come today, which was never more than one. With `veril` a fish at 10 s would pay for both sharks and be eaten besides. It is one line in `draw_shark`; the last crossing keeps its second shark by it too, and the Duet chat should know.
- **D10. Told three times, by nobody in particular, and once more at sea.** The page after the fork's line and the arrow's prompt are there for whoever never talks to anybody. The man is for the jokes and for asking again. As the raft leaves, its row says the road once more, so a friend who was asleep or gathering knows what they are in for. It is never in the libreta's map: there are 6 pixels free under the names of a fork, and a price takes 20.
- **D11. He says the words of the arrow.** The talk's lines are fixed, so a line may now be filled in by the role on the peer that hears it: two lines hold a `%s`, and each peer puts the island and its print there, from the number, in its own language. Nothing new is sent. It is the same print as on the row and the post, so there is one text to keep true.
- **D12. He is not one more inspector.** The reef has Garrido with forms and fines, the clerk has stamps and Fefa has a quorum. This one asks for nothing, signs nothing and punishes nobody: he is the only official in the game who gives something, and it is a warning. He speaks to you as a neighbour would. Of everything true about his trade (`docs/LORE.md`) the change uses that he stops what goes by empty, that State cars have to stop, that people call them by the uniform though it is blue now, and that a pickup point is *un punto de embarque*, where one is always *embarcado*.
- **D13. The small print first, the chat last.** From the second talk on an island one comes back only to hear the prints with the arrow turned, so nothing stands before them. "Tell me about the other road" would be a choice that decides nothing: he reads both every time.
- **D14. When somebody is missing** he says so first, once, in a low voice, and does not joke about the crossing. It is the one opening that is not about transport.
- **D15. What is remembered.** The print goes with the crossing's result (`CrossingResult.precio`, optional, as the neighbour and Felo's thing do), because two things need to know who rode and by which road: the libreta and the man on the next island. It is no flag: a friend who was not aboard has the same flags. That somebody talked with him is a flag of the run, for the last page and Ramón.
- **D16. Whoever swims pays nothing and gets nothing.** The pod has no sharks to add, a swimmer cannot shoo one, a board has no lashings for the cutter, and the turtle throws her riders in the water at the first shark. The question is the vessel's: a raft, a boat or the car. Both the page and the man say "by raft or boat" before the print, so nobody jumps in the water trusting that there are no sharks.
- **D17. Numbers** for the Duet chat (rule 9 of `docs/v2/new-content.md`; the merge does not wait): the share, the table of D7 and D9.
- **D18. The bot.** It reads nothing and turns nothing, and in every other test the prints are held off. `--rumbo=<print>` puts one on every fork of its run, whatever the number says. The script that measured D7 stays in the project files and out of the repository: it crosses one sea again and again with each price, at a quarter of a second a crossing, and the next six prints will be tuned with it.
- **D19. Two pull requests**, each a whole game. The first has the small print, the paper on the post and the sea, and speaks of nobody. The second has the man, his talk, the last page and Ramón.

## References

- **Shattered Pixel Dungeon** (`Level.java`, `Feeling`; `RegularLevel.java`, `mobLimit` and `createItems`): a floor may have a feeling, told in a line as you arrive, and a *large* one has a third more monsters and two more finds. Borrowed: one named thing that moves both sides of the scale, which is `crucero` exactly. Rejected: that it is told once you are in and cannot be chosen.
- **DCSS** (`terrain.cc`, `feat_is_runed`; the runed doors of `features.txt`): a mark on a door says that what is behind is worse than the floor it is on, and it is always true. Borrowed: a warning that never lies and leaves the choice to you. Rejected: that it does not say what.
- **Brogue CE** (`GlobalsBrogue.c`, the blueprint catalog's key rooms: "Collapsing floor area", "Pit traps", "Levitation challenge"): every key lies behind one danger of a different kind, and you can see which before you reach for it. Borrowed whole: six dangers of six kinds and never "a bit harder". Rejected: that there is only one key to want.
- **Don't Starve Together** (wiki: [Worm Hole](https://dontstarve.wiki.gg/wiki/Worm_Hole/DST)): a shortcut that always costs the same 15 of sanity, so after the first time everybody knows the price and still uses it. Borrowed: that a shorter way has one fixed price. Rejected: that the first one is paid blind.

## Risks / Trade-offs

- **The island behind may matter more than the sea in front**, and then nobody reads the print. It is why each print is one short sentence with both sides in it, and why the arrow itself says it.
- **Three pages of notices on landing.** The fork's line, the print, and in large letters one more. They are the only thing on that row for the first quarter of a minute, and the arrow keeps them.
- **`lancha` is the best road for a novice's raft** and the worst for their pockets and for being caught. That is meant: whoever comes with a raft at 40 has somewhere to go.
- **`veril` is a little cheap for quick hands** (D7). They pay in pieces, and are the ones who will choose it.
- **He may be missed in the first look at an island**, because half of the runs have him: his absence says nothing, the paper on the post does.
