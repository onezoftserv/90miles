# la-vidriera: design

## D1. Staged scenes in the real game, not the run bot's film

The run bot can already be filmed (`tests/manual/run_bot_movie.tscn`), but where lightning strikes or a wedding stands depends on its run, and a change of numbers moves it. Each take here starts the real shell, travels to the island it wants, pins the set piece or the crossing's beats, and moves the players with the same intents the keyboard gives. A take lasts seconds, says which frames to keep, and is found again in the same place after the art changes.

## D2. Frames and sound come from Godot's movie writer

`--write-movie` gives lossless frames of the 640x360 view and the game's own mixed sound, at a steady 60 a second however slow the machine is. Everything after that is whole-number scaling (3 times, or a middle half shown at 6 times), so a game pixel is never smeared. ffmpeg cuts and joins.

## D3. Words and cover are painted by the game

The captions use the theme's title letters, and the cover uses the title screen's logo, sea and raft as they are that day. The logo stands over the cover in pixels of its own, as large as whole numbers let it, because a logo wide enough for the title is wider than a small cover's picture; a new one needs no change here. The sea is laid by where the title's painting has its horizon and its sun, so the shore of Havana comes into the wide covers by itself. The cover shows what the title already shows, the raft against the sun, plus a fin: the game laughs at its problems, and that is the picture of one.

## D4. The trailer is a joke with a shape

A person alone at sea says what they told their mother, and what could go wrong. Plan A is the raft, and everything happens to it. Plans B, C and D are a car, a turtle and some dolphins. When the plans run out there is dominoes. It never laughs at anybody drowning, never shows Yunior hurt or a dog fight, and keeps the freighter's painted slogan, which is also a registered name, out of the picture (the text and brand review's advice).

## D5. Reference games

This is not a mechanic. The stores' own pages for small roguelites were not copied from; no picture, text or layout of another game's page is used.

## D6. Checked without filming

The pull request checks run `tools/page/test_page.py`: that `cut.json` names takes that exist, that both languages say the same number of things, that a shot fits the length a trailer should have, and how a log and a crop are read. The filming itself takes minutes and a renderer, so it is run by hand, like the other captures.
