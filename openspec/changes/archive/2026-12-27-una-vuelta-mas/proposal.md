## Why

Films of single moments do not find what only happens now and then in a whole run. A tool that plays whole runs and says where words lie over other words found seven things, most of them with friends in the run:

- What a friend says while they stand behind the meters, under the bag or half off the view was drawn anyway, cut in pieces. So was their name, by the windows.
- The "z z" over a sleeper showed under the plate of what the same sleeper was saying, as a scrap of a letter.
- When the meters' window took a new row, the raft's window covered it for a frame.
- The words of a friend's mark ("Papo: ¡Mira! Soga") chose their side anew every frame, and jumped from one side of the thing to another when somebody's name moved a pixel.
- Four friends on a raft all talk: a player's own words, the newest, were pushed up under the crossing's bar and its line.
- Between two places the day and its line showed, half way to the dark, over what people were still saying on the raft.

And two postcards of the last cay in "Lo visto" still had Ramón's face from before he was drawn again.

## What Changes

- A friend's words that have no place to be read whole are not drawn until they have one, nor is a name with a window over part of it. Their time runs meanwhile. A quick-chat phrase said from there, ashore and with no window open over the run, is written at the view's edge with an arrow, as one from out of view is (`lo-que-no-cupo` does it at sea and beside an open list too).
- One sign over a head at a time: a sleeper's mark goes while they say something.
- The meters' window tells when it changes its size, and what stands under it moves in the same picture.
- A mark's words keep the side they have while nothing covers it.
- A player's own words come first: where the friends' leave them no room, they take their usual place, and the friends' move off them or go until there is room.
- The words on the dark screen begin once it is seven tenths dark, and are gone before the next place is seen.
- `tests/manual/words_watch.tscn`: plays a run-bot run and writes down the labels that meet and the labels a window cuts, and how many looks in a row each lasted (one look each `--every` seconds of the run), with a picture of those that last.
- The two postcards are taken again.

## Impact

- Specs: `ui-shell`.
- Code: `speech_bubble.gd`, `party_marks.gd`, `rest_keeper.gd`, `meters_hud.gd`, `name_tag.gd`, `run_hud.gd`, `screen_fade.gd` (`words_from` in `fade_tuning.tres`).
- Drawing only: nothing is sent or saved. With exactly 1 player, offline, only the raft's window, the tile over them at the dominoes table and the words on the dark screen change: a player's own words are always drawn.
