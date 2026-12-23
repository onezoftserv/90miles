# Design: con-quien-hablas

## Decisions

**D1. What a palm hides is a table, measured on the pictures.** Which of its three pictures a palm is drawn in is the art's business and the host knows nothing of it, so `NpcPlacement.PALM_HIDES` says for every palm what the widest picture hides: the cell right behind the foot (trunk) and the crown over the four rows behind, three to five cells wide. A cell counts when a quarter or more of a standing figure is covered. The table is not a guess: `test_con_quien_hablas.gd` lays the figures behind each picture pixel by pixel, so palms drawn anew that hide more fail a test and not a player. A palm does turn see-through round whoever stands behind it (`las-matas-de-verdad` D5), but what a newcomer saw through it was a scrap of colour.

**D2. The rule is soft, and it is the last one asked.** The ground a rule names, its tiles apart, the ground of the raft and the carriers are as before. Among what they leave, the nearest clear cell wins when it is at most 4 tiles farther than the nearest of all; else the nearest that is only beside something; else the nearest. Hidden is worse than crowded: D4 helps with the bench, nothing helps with the trunk. Four tiles is what a camp by a palm needs to come out from under it and still reads as "by the palm", "by the traps". Rejected: a hard rule, which would leave somebody out of an island that is all palms.

**D3. The seed stays where it was.** Five things ask where the people are before they cast their dice: the locked box, the slogans, a favour's things, the boatman's parts and the found pages. A person two tiles aside would have moved them all over the island. So `NpcKeeper` keeps two cells for each person, where they stand and where the old rule put them (`cells_drawn`), and the dice read the second. Only what somebody's feet landed on moves, to the cell beside. The pages lie by the same points of interest as the people, so whoever steps aside counts them among the things to keep off (`FoundPages.cells_by`), and a camp's mates and pile never stand on one: a songbook under the heap is a songbook nobody finds. One exception: the nails the motor's crew asks for, laid only once they ask and only those that are short, keep off the crew's pile, and the pile moved.

**D4. A person has a lead of 10 px, over what stands still.** In `InteractionPicker.pick` the winner is chosen as before; if it is a fixed thing of the same priority and a person is within reach and at most 10 px farther, the person takes it. Asked last, so the order things are listed in never decides. Two that stand a tile apart are 16 px apart: with 10 the thing answers from its own foot and all its far side, with 16 it would answer from nowhere between them, and with 6 half a step decided. It gives way to nobody: a creature (a gull shooed, a dog fended off), a find on the ground (nearest wins, as always; a heavy one too, or whoever sets a drum down beside somebody could not lift it again), a teammate to drag, and a way off the island, which may float by for a minute (`cada-cosa-a-mano` D4). A companion who walks with the party keeps answering last. Rejected: a higher priority for people, which would have made the palm beside them impossible to climb.

**D5. Hours, then "ya casi".** The site's wait is told by the conversion of the HUD's own row (`DayStrip.hours_left`: 30 s an hour, rounded up), so "12 horas" on the choice, "(faltan 12 h)" on the prompt and the clock agree. "Te toca" is a queue's word; "faltan" and "¡ya es hora!" serve the queue, the wedding and the drowned man's last stone. In the last hour it says "(ya casi)": minutes would change twice a second, and "faltan 1 h" is no Spanish.

**D6. What was left out.** The set pieces' own figures (the queue, the couple) stand where their piece stands, and those do not move. Trees of the growth are drawn and the host knows nothing of them, so nobody is moved out from under one: they open round whoever stands behind them. They did so for a talker but never for a camp's mates and its pile, and stepping out from behind a palm put three mates and one pile under a crown, so now they open round those too (`GrowthView`): round a mate as round a person, round the pile as round whatever is in plain sight (`la-hoja-se-ve`), drawing only. The raft answers from its own spot and not from its edge (`cada-cosa-a-mano` D1), so from the north the arrow post still beats it; that is for a change of its own.

**D7. One walk for everybody.** Standing people on an island is one frame of the landing. Each question "which cell?" walked the whole island again, a reef's 4,700 cells with its water, and this change asks it for each person a second time and for each page. Now the host walks it once and hands the dry ground to every question (`NpcPlacement.standing_ground`), and a cell too far to be chosen is not looked at further. The best of three placings on four reefs and mangroves (seeds 9 and 29): 64 to 68 ms on a reef before this change, 200 or more with the second question alone, 55 to 57 now; 37 to 44 ms on a mangrove before, 20 now. A test compares the short cuts with a plain look at every cell.

## Measure

32 runs (seeds 0 to 31), 192 islands of the nine chains, 611 people, mates and piles, by `PeopleSpots` on the drawn game:

| | before | after |
|---|---|---|
| hidden by a palm (25% of the figure or more) | 82 | 0 |
| right beside a fixed thing that answers the button, or a found page | 143 | 10 |

Of the ten left, three are beside the domino clue or a slogan the dice laid by a person, six beside a palm, in groves with no other room, and one mate is beside a page. Nobody and no pile is on a page. Items, set pieces, boxes, slogans and pages compared run by run: all on the same cells but the nails of D3 (three runs) and one domino clue that Ramón stepped onto.

95 people stepped aside, 94 of them 5 tiles or less from where they stood. The other is a crew on a reef (seed 3) that keeps 12 tiles from everybody: whoever stepped aside did so towards its islet, and the next place far enough was 23 tiles off. `apart_tiles` is asked of where people do stand, so its promise holds; the camp is found by its shout there as well.

To measure again: `CON_QUIEN_RUNS=0,32 CON_QUIEN_OUT=<file>` and `test_con_quien_hablas_solo.gd` alone.

## Reference games

The clones in `reference/` are not on this machine and the wiki is closed to it, so this is from our notes (`docs/REFERENCE_DST.md`) and earlier changes' readings; ideas only.

- **Don't Starve Together** (wiki *Controls*, *Pig/DST*, *Structures*; our notes "Building placement"): its action button takes the nearest thing that offers something, and a talker walks up to you, so nobody waits behind a tree. Borrowed: whoever has something to say must be reachable without a hunt. Rejected: people who walk to the player; ours stand by their place, which is part of who they are.
- **Brogue CE** (`Architect.c`, the "personal space" a machine's features claim, read for `cada-cosa-a-mano`): borrowed, that each fixed thing claims the cells round it, here for the people too, and gives them up when there is no room.
- **Shattered Pixel Dungeon** (`RegularLevel.java`, `randomDropCell`): borrowed, that what is placed later keeps off what is there. Its shopkeeper and its quest people have a room of their own; a beach has none.
- **DCSS** (`items.cc`, `pickup_menu`): a list when several things answer. Rejected again: one button, while something chases you.

## Solo

The same with exactly one player, offline: the host is that player's own game. Nobody has a friend on the other side of the palm to say "he's right here". Every test of this change is one player's.
