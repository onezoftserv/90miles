# Design

## Decisions
- **Say it, do not take the launch away.** A raft under 30 already gives its button to the mending from anywhere (`primero-el-remiendo`). Between 30 and 50 she may sail, and on the last bar with the tide coming in that is the right call. So the prompt says where the other thing is and leaves both.
- **Only while the goal is to mend.** On the last bar, with nothing in reach to mend her with, the goal is to set off and the line is not there; anywhere else the goal stays to mend her, and her work says what is missing.
- **Not while a fitting lies half done on her.** There her work asks for the fitting's things and no mend can be chosen, so the line would lead to another job.
- **The way is from the player's cell to the work's own**, as the line for setting off reads it the other way round, with the same eight headings.
- **First of the lines.** It answers the goal, so it stands above the state and the warning.
- **Names after a label keep their capital** ("Rumbo: El cayo del faro."), as `que-se-lea` decided. In a prompt the name is the verb's object, so it reads as part of the sentence.
- **Only what lies on the ground.** "Hablar con El Chino" and "Espantar Rémora" name somebody.

## Solo
Found by a lone player. The line is each peer's own, from their own cell, their own goal and the raft's synced state.

## Reference games
- Shattered Pixel Dungeon shows what its action button would do as the hero stands (`ActionIndicator.java`). Borrowed: the prompt tells the truth of the press. Added: where to stand for the other one.
- DCSS and Brogue CE keep an item's name bare and let the sentence give it its article (`item_def::name` with `DESC_A` and `DESC_THE` in `item-name.cc`; `itemName` in `Items.c`). Borrowed in part: our papers have titles, article included, for the bag and the libreta, so the prompt lowers the article and the title stays whole elsewhere.
- Don't Starve Together names the action and the thing under the pointer (wiki: "Controls"). Nothing to add.
