## Context

The prompt's rule is old: its bottom edge 12 px over the thing it names, and over the head of a player it would cover (`letra-clara`). It was made for things a tile high. A raft lies three tiles deep (`RaftBed`), and `lo-que-se-ve` lets it answer from anywhere on it, so the nearest spot of it is its near side and the window hung over the rest.

## Reference games

- Brogue CE names what the pointer is on in its sidebar (`refreshSideBar` in `src/brogue/IO.c`), a fixed place where no word ever covers the map. Rejected: here the words stand by the thing they name, and they were moved there on purpose (`letra-clara`).
- Shattered Pixel Dungeon opens a window over the middle of the screen when a cell is examined (`GameScene.examineCell`). Rejected: ours is read while walking and working.
- Nothing was looked up in DCSS or Don't Starve Together: this change moves windows by a few pixels and settles no rule of the game.

## Decisions

- **Only a raft and its site.** Everything else a prompt names is a tile or so high, or a palm, whose top is far from whoever climbs it. `StructureLook.frame_top()` gives the top of the frame drawn now, so a site, a half-built raft and a whole one are each measured by their own picture, and a mend or a fitting by the raft it is laid on.
- **Over what it carries, if there is room.** An awning stands 26 px higher than the deck's picture and a flag 11 (`RaftFittingsLook.top()`, from the rows really drawn). The places are tried from the highest: over the awning, over the deck, and then the old one.
- **With no room, the old place.** The clock, the objective and a page of the libreta stand at the top. Where they leave no room over the raft for the whole window it goes 12 px over the thing, as before: pushing it down from up there would leave it lower than that.
- **Measured at rest.** A thing being worked shakes a pixel at each blow (`WorkFx`), and a window of words that shook with it twice a second would be worse than one on the raft.
- **The coil keeps its shape** and takes other tones (`SOGA` in `rafts.py`): the hawsers of the boats and of the empty raft stay grey, they are old ship's rope.
- **The name moves, not the strip.** The strip of health is 16 px wide and stands over the head; the name is what an edge cuts. It moves at most half its own width, so a friend who walks out of the picture takes the name out with them instead of leaving it stuck to the edge.
- **A word beside a bar goes whole.** The note could have been made narrower instead, but it is 360 px wide for a reason (large letters, two lines less), and it stands a dozen seconds; the word is still said after.
- **The focus of Ajustes** is asked of the same row in both places, so the next row somebody adds on top cannot come apart from it.
- **A cry has a place.** `PartyMarks._place_of` gives one number for where somebody is: the island, the scene, or the crossing they ride (its instance id, not the node, which is freed when it ends). Together means the same number, and a cry whose number is no longer its readers' goes. "Together" alone was not enough, because everybody can change place in one call.
- **In the scene, no arrow and no name of a place.** Nobody is drawn there, so an arrow would point at bare sand. The plates stand over the scene's window, where the eyes are, and one's own cry has one too: with no figure there is no bubble to see it in.
- **The scene's sea goes under, the plates do not go over.** Raising the plates would have put them over the wheel; the sea is a backdrop and lies under everything else of the HUD (`z_index` -1), as the figure of `Aparecidos` does.
