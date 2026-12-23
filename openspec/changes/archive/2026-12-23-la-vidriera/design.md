# la-vidriera: design

## D1. Staged scenes in the real game, not the run bot's film

The run bot can already be filmed (`tests/manual/run_bot_movie.tscn`), but where lightning strikes or a wedding stands depends on its run, and a change of numbers moves it. Each take here starts the real shell, travels to the island it wants, pins the set piece or the crossing's beats, and moves the players with the same intents the keyboard gives. A take lasts seconds, says which frames to keep, and is found again in the same place after the art changes.

## D2. Frames and sound come from Godot's movie writer

`--write-movie` gives lossless frames of the 640x360 view and the game's own mixed sound, at a steady 60 a second however slow the machine is. Everything after that is whole-number scaling (3 times, or a middle half shown at 6 times), so a game pixel is never smeared. ffmpeg cuts and joins.

## D3. Words and cover are painted by the game

The captions use the theme's title letters, and the cover uses the title screen's logo, sea and raft as they are that day. The logo stands over the cover in pixels of its own, as large as whole numbers let it, because a logo wide enough for the title is wider than a small cover's picture; a new one needs no change here. The sea is laid by where the title's painting has its horizon and its sun, so the shore of Havana comes into the wide covers by itself. The cover shows what the title already shows, the raft against the sun, plus a fin: the game laughs at its problems, and that is the picture of one.

## D4. The trailer is a joke with a shape

Two people build a raft while the words say what somebody told their mother; then one rows alone, asks what could go wrong, and the answer falls on the mast in the same take, under "Plan A: a raft." Plans B and C are a car and a turtle. When the plans run out there is dominoes, the hurricane loses the vote, and the wave comes anyway. The last joke is the mother's. It never laughs at anybody drowning, never shows Yunior hurt or a dog fight, and keeps the freighter's painted slogan, which is also a registered name, out of the picture (the text and brand review's advice).

## D5. Reference games

This is not a mechanic. The stores' own pages for small roguelites were not copied from; no picture, text or layout of another game's page is used.

## D6. Checked without filming

The pull request checks run `tools/page/test_page.py`: that `cut.json` names takes that exist, that both languages say the same number of things, that a shot fits the length a trailer should have, and how a log and a crop are read. The filming itself takes minutes and a renderer, so it is run by hand, like the other captures.

## D7. The second cut

Four fresh viewers watched the first cut without knowing each other's notes: somebody who browses itch.io in a hurry, an editor of trailers, a Cuban from Miami and a reviewer of store pages. What three of them or more said, and the pictures bore out, is in the second cut:

- **Something happens in the first second.** The first cut held one raft and three captions for nine seconds. The second one opens on the raft going up.
- **People do things.** They build, row, drive off a fin, hold on, run. In the first cut they stood. The waterspout's shot had even thrown its player into the sea, which D4 rules out, and nobody had seen it.
- **The HUD is seen, three times and never for longer than four seconds,** and once from the fourth day, with meters that have gone down and a bag with things in it.
- **One swimmer among dolphins is out,** from the trailer, the page and the clips. To a Cuban in Miami that is the boy found at sea in 1999, not Plan D. The page may still say that dolphins are a way off a cay.
- **What cannot be read on a phone is said again in the trailer's letters** (the captain's carbon paper), and a shot that says "up to 4 players" shows four.
- **The screenshots without a HUD are close-ups,** because a car a tenth of the picture wide is a red dot on the store's list. The first three say who, what and what goes wrong: four in a car, the raft half built, the sail on fire.
- **A line the page counts on is checked.** Since the game's lines take turns from run to run, a take names the words its picture needs and fails when nobody says them. The guards on the beach count the coconuts: the plain line has a real institution's name in it.

Turned down: a more Cuban line in place of "What could go wrong?" (the bolt answers this one), a fifth plan, the logo at the start (the page has it above the video) and crabs in daylight, when they do not come.
