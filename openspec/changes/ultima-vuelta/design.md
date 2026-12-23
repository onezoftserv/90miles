## Context

Found by playing the build of the day in a real window with real keys (1920x1080, full screen), once with a save from before the pass and once with a new one, in both languages.

## Reference games

- **Shattered Pixel Dungeon**
  - `effects/FloatingText.java` (`push`) moves an older text out of the way of a newer one. Borrowed before (`primera-vez`), and here for windows too.
  - `sprites/CharSprite.java` (`link`) turns a character that is put on the map to a random side. Borrowed: ours by the tile, so that every peer sees the same.
  - `items/quest/CeremonialCandle.java` (`checkCandles`) asks for four candles, each on its own cell round the middle, and they are seen lying there. Borrowed: what is missing is read off the ground.
  - `windows/WndSettings.java` builds the scene again (`seamlessResetScene`) after the language is changed. Rejected: a run with friends cannot be built again, so each piece says its words again.
- **Brogue CE**: `RogueMain.c` (`startLevel`) runs the level's surroundings for some turns before the first picture, so nobody sees them settle. Borrowed: the first picture is already as dark as the hour. What is said goes in a message line, never over the map: nothing to borrow.
- **DCSS** writes what is said in its message area too: nothing to borrow.
- **Don't Starve Together** (our notes, `docs/REFERENCE_DST.md`): a boat is made in one go from a kit. Rejected: ours goes up from things brought one by one, so its site says how far it is.

## Decisions

1. **A list of its own for words.** The bubble asks `words_avoid`, which is the prompt's list and the open windows. Adding them to `panel_rects()` would move the prompt, the floating numbers and the arrows too, which are hidden or held while a window is open. With no room beside the window either, the line keeps its usual place.
2. **A notice of two rows goes down, not up.** Over the open window there is no room that is always free. It takes the selected item's line for as long as it lasts, and that line waits.
3. **The bench is sorted a row and a pixel behind its foot.** Holes that open round a person (`SeeThrough`) made a bench of 26 px look broken. The picture does not move. The island gives the depth, and gives none where something tall stands on its row or the one behind: the bench would sink into it. The rental shack goes back with its bench.
4. **A side for each animal by its tile.** By its place and not by dice: nothing to send, and a client who joins late sees the same.
5. **The site's things are drawn by a node of their own** (`RaftPieces`) from the site's own deposits, which every peer has. A frame for each of the 84 ways it can stand was the other way. Places and frames are data (`structure_art.tres`), and the painter's test compares them with the plan it scratches in the sand. A party's raft asks for up to six boards and three ropes more: they lie two to a place, the first places first, so that the plan is only full when nothing is missing. More places would have made the site, and the raft, look bigger than one player's.
6. **The half raft of "Se vende balsa" takes the half-built frame.** It borrowed the heap's, which is gone, and its name says half built.
7. **A find in the raft's site is moved when the map is read**, not in the map: moving two letters on the sandbar's changed what every seed lays on it. Only on the drawn islands: a generated one holds its finds to their own ground and distances, and moving them broke those rules on one island in four. The salt and the old net fall by dice that keep off the finds, so they are asked where the map drew them: every seed lays its salt where it always did, but for the crusts that lay at the raft (two on twelve lighthouse keys, four on twelve last bars), which took the prompt from it.
8. **The picture's fit is asked, not waited for.** The engine hears of a new size once, and on Linux with a busy computer that word can be lost while the whole screen opens: the window has 1080 rows and the engine still believes 1056, so the picture goes from three times to twice. Asking the window its size costs nothing, so the shell does it twice a second and writes a line for a fault report when it mends one. Put in that state on purpose, the picture was right again within the half second. The look is a timer that runs in a pause too, and it gives the window its least size again, which the engine forgets as it takes a new one.

9. **A window asks for the language, it does not keep it.** The windows of people and things are made once a run and each kept the language it was made in. Now they ask their session each time they write a line, as the rest of the HUD does. What is written once and stays (the libreta's card, the wheel) has a `say_again` that `RunHud` calls. `capture_hud_pieces` can change the language once the run is going (`--then=en`), which is how the last of them were found.

## Risks

- A bubble at the list's side jumps back to the middle when the list closes. It already did so for the HUD's windows.
- On a generated island a loose board can still lie in the site. By then the player has built a raft or two.
