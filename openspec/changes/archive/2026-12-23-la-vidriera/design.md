# la-vidriera: design

## D1. Staged scenes in the real game, not the run bot's film

The run bot can already be filmed (`tests/manual/run_bot_movie.tscn`), but where lightning strikes or a wedding stands depends on its run, and a change of numbers moves it. Each take here starts the real shell, travels to the island it wants, pins the set piece or the crossing's beats, and moves the players with the same intents the keyboard gives. A take lasts seconds, says which frames to keep, and is found again in the same place after the art changes.

## D2. Frames and sound come from Godot's movie writer

`--write-movie` gives lossless frames of the 640x360 view and the game's own mixed sound, at a steady 60 a second however slow the machine is. Everything after that is whole-number scaling (3 times, or a middle half shown at 6 times), so a game pixel is never smeared. ffmpeg cuts and joins.

## D3. Words and cover are painted by the game

The captions use the theme's title letters, and the cover uses the title screen's logo, sea and raft as they are that day. The logo stands over the cover in pixels of its own, as large as whole numbers let it, because a logo wide enough for the title is wider than a small cover's picture; a new one needs no change here. The sea is laid by where the title's painting has its horizon and its sun, so the shore of Havana comes into the wide covers by itself. The cover shows what the title already shows, the raft against the sun, plus a fin: the game laughs at its problems, and that is the picture of one.

## D4. The trailer is a joke with a shape

Two people build a raft while the words say what somebody told their mother; then one rows alone, "only ninety miles", and the answer falls on the mast in the same take, under "Plan A: a raft." Plan B is a car that finds the only rock for miles, and Plan C a turtle. When the plans run out there is dominoes. Then come the coast guard, who has a form to fill out too, the crabs in their line, and the hurricane that lost the vote and sends a waterspout and a wave. Four friends play baseball with a coconut, one sits alone with nobody to blame, and the last joke is the mother's. It never laughs at anybody drowning, never shows Yunior hurt or a dog fight, and keeps the freighter's painted slogan, which is also a registered name, out of the picture (the text and brand review's advice).

## D5. Reference games

This is not a mechanic. The stores' own pages for small roguelites were not copied from; no picture, text or layout of another game's page is used.

## D6. Checked without filming

The pull request checks run `tools/page/test_page.py`: that `cut.json` names takes that exist, that both languages say the same number of things, that a shot fits the length a trailer should have, and how a log and a crop are read. The filming itself takes minutes and a renderer, so it is run by hand, like the other captures.

## D7. The second cut

Nobody outside the project has watched any of these cuts: the viewers here and in D8 are Claude, each time with no memory of the work and told whose eyes to look with, and what they say is a guess at what a person would. Four of them looked at the first cut without knowing each other's notes, as somebody who browses itch.io in a hurry, an editor of trailers, a Cuban from Miami and a reviewer of store pages. What three of them or more said, and the pictures bore out, is in the second cut:

- **Something happens in the first second.** The first cut held one raft and three captions for nine seconds. The second one opens on the raft going up.
- **People do things.** They build, row, drive off a fin, hold on, run. In the first cut they stood. The waterspout's shot had even thrown its player into the sea, which D4 rules out, and nobody had seen it.
- **The HUD is seen, three times and never for longer than four seconds,** and once from the fourth day, with meters that have gone down and a bag with things in it.
- **One swimmer among dolphins is out,** from the trailer, the page and the clips. In Miami that is the boy found at sea in 1999, not Plan D. The page may still say that dolphins are a way off a cay.
- **What cannot be read on a phone is said again in the trailer's letters** (the captain's carbon paper), and a shot that says "up to 4 players" shows four.
- **The screenshots without a HUD are close-ups,** because a car a tenth of the picture wide is a red dot on the store's list. The first three say who, what and what goes wrong: four in a car, the raft half built, the sail on fire.
- **A line the page counts on is checked.** Since the game's lines take turns from run to run, a take names the words its picture needs and fails when nobody says them. The guards on the beach count the coconuts: the plain line has a real institution's name in it.

Turned down: a more Cuban line in place of "What could go wrong?" (the bolt answers this one), a fifth plan, the logo at the start (the page has it above the video) and crabs in daylight, when they do not come.

## D8. The third cut

Five others (Claude again, see D7) looked at the second cut, as somebody who browses itch.io at midnight, an editor of trailers, a Cuban in Hialeah who crossed on a raft, a young one in Havana and a reviewer of roguelites. All five said they would download it, and none that they would have left in the first five seconds. They agreed on what was still weak, from the tenth second to the thirtieth, and an editor checked each complaint against the filmed frames:

- **Every plan fails in front of us.** After the raft on fire came a whole raft in daylight, which read as a mistake. The fins, too small to read, are out, the waterspout goes after the hurricane, and a rock lands on the car's hood while the four look straight ahead.
- **"What could go wrong?" is out**, against D7. All five called it the most worn line there is. The bolt answers "only ninety miles" just as well. English says Florida and "hotel job", because Varadero means nothing to who has not been.
- **Up to four players is four people doing something.** Under those words there was a wedding with everybody standing. Now one pitches a coconut, one bats it with driftwood and two run for it (`al-bate`). The wedding stays among the screenshots. Four on a raft at four jobs was filmed too: at that size it is four people on a raft.
- **What is written in a shot is written once and large.** The game's own lines at the patrol boat and on the beach are shown twice as large, and the captain's joke is told in two captions, in order, over his ship. The whole HUD is seen once, from the fourth day, under the wave.
- **The crabs' picture runs to its end**, with the two in the water and the crabs in their line on the sand, which is the page's own joke.
- **What looked broken is out of the pictures:** the marks over who rests, a log lying in the fire, a tin under the cake, guests standing on the sea.
- **The last card answers what decides a download:** online or not, and whether it can cost nothing.

Turned down: sinking the car with four aboard or showing somebody fall in (D4), "made by Cubans" (the author's to say), a more modern joke than carbon paper, the wave in the first ten seconds, and a wedding with a caption about the bride and groom, once the coconut came out well.

## D9. Five repairs after a blind comparison

Five more (Claude again, see D7) saw the second and the third cut side by side, called A and B in an order that changed from one to the next, and were not told which was newer. All five chose the third, by a clear margin. An editor then went over what they still held against it, frame by frame, and these are repairs to it, not a fourth cut:

- **The captain has a face again.** The third cut told his joke over a ship that hardly moves, with nobody to tell it, and all five named it as the place where the trailer stops. His portrait, the one the game draws, is beside the ship at twice its size, and the joke is one caption instead of two.
- **The wave is seen twice as large when it lands.** The shot starts with the whole HUD and cuts in for the blow. The sound of a take that goes on in the next shot is not faded between the two.
- **Both balloons on the beach stay whole.** The camera went with the player and took the guard's joke out of the picture, so he takes to his heels later in the shot.
- **The last card stands on the sea**, off the skyline and the sun.
- **The screenshots:** the lightning is the bolt that hits the mast (once the sail has burnt the others fall in the water, and they looked like a miss); whoever asks who is last in the queue no longer has the face of the first one in it; and the order alternates pictures with and without the HUD, with the car, the patrol boat, the coconut, the raft and the squad as the five for the store.

Turned down: "la Yuma" in other words for the English (the project keeps key slang as it is, and the coconut carries the shot), a darker sea for the waterspout, and crabs in a single row, which would run into the table.
