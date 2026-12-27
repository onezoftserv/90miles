## Why

One more look at the first ten minutes, opening the newest game the way a new player does, in Spanish and in English (2026-12-27, with every other thread's work in). Four things still looked off, and two whole runs with friends, read by `words_watch`, showed four more:

- Whoever walks up to the raft from its side sees the words of its prompt where the raft was. It is the thing they came for, and what they have already put in lies under the window.
- The rope a player carries is brown. Tied into the raft's site it turned grey, the colour of the tubes, so a rope looked like the first tube while the row above still said "0/2 cámaras".
- In Ajustes and Comodidad the yellow frame ran over the edge of the tick box it goes round.
- Ajustes opened from the pause menu began at its fourth row. The language, the scale and the filter had come to stand above the row that took the focus.
- A hurt friend who stood at the edge of the picture had half a name over their head for as long as they stood there; at the top edge the lower half of its letters, and at the bottom the first row of them, for half a minute.
- Two hurt friends on one spot had the strip of the one behind over the name of the one in front.
- A note at the top, with large letters, lay over the word beside a bar and left its first letters sticking out ("compa").
- The tool counted a friend's cry as read nowhere when their feet were out of the picture and their bubble was in plain sight.

## What Changes

- The prompt of a raft and of its site stands over the picture of the raft, and only where there is no room for all of it there does it go where any prompt goes.
- The coil in the raft's site is drawn in the tones of the rope that is carried.
- The frame round a tick box stands two pixels off it.
- Ajustes opened in a run begins at its first row, as it does from the title.
- A name over a head steps aside at the edge of the picture and is read whole; whoever goes out of the picture takes it along. At the top and the bottom, where there is no side to step to, a name that is cut is not drawn.
- A name goes up the few pixels that clear somebody else's strip.
- The word beside a bar is not drawn while a note or a paper would cut it, and comes back once that has gone.
- `words_watch` asks the bubble itself whether it is drawn.

## Impact

- Specs: `inventory-hud` (Prompt placement), `ui-shell`, `art-pass`.
- Code: `interact_prompt.gd`, `structure_look.gd` (`frame_top`), `name_tag.gd`, `why_tags.gd`, `run_hud.gd`, `settings_screen.gd`, `game_theme.tres`; the painter `tools/art/rafts.py` and `raft_site_pieces.png`; the tool `words_watch.gd`. `test_un_fallo_en_el_telefono` left the world paused behind it, and a network test that came next waited for good; it lets go now.
- Drawing only. Nothing in the simulation changes, and a phone gets the same.
