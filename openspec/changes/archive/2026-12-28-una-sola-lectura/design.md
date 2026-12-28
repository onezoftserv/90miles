## Context

A set of numbers is a `Resource` in a `.tres` file, handed out by its class's `standard()`. Of 107 such classes 70 kept what they read in a static `_standard`. The rest called `load` each time, which is free while something else holds the file and a read of the disk when nothing does. Which of the two it is depends on what stands on the screen, so it was never seen in a test: at sea the crossing holds its numbers, ashore nobody.

How it was found: a whole run of three on the newest main, with slow frames noted; the host's script stack, sampled in the slow stretch, was in `CrossingTuning.standard()` each time. Every `load` of the game was then counted through one whole solo run.

## Goals / Non-Goals

**Goals:** a finished raft on the beach costs nothing to look at. The next set that is asked for each frame is kept from the start.

**Non-Goals:** keeping all the sets. Terrain, shelters and other pictures are large, and a cheap phone wants that memory back between islands.

## Decisions

1. **Kept by the class, as its neighbours do.** The other way was a reference held by the raft, the chip and the prompt, three places that the next reader would not know of.
2. **Four sets.** The count of a whole run says which are read again and again: the sea's numbers (11,205 reads), the voices (62), the gestures (19) and the sea's words (5, and each frame beside a raft that will not sail). All others were read a handful of times, when something was made.
3. **A list of those not kept, checked by name.** It says which way a set goes when it is written, before anybody asks for it in a frame.

Reference games:
- Shattered Pixel Dungeon: `TextureCache.get` (`SPD-classes`, `com/watabou/gltextures/TextureCache.java`) looks in its table `all` first and reads the file only when it is not there; `clear` empties it all at once. Borrowed: the one who hands a thing out keeps it. Rejected: emptying it, these four are small.
- Brogue CE: the monsters are one table in the program itself (`monsterCatalog`, `src/brogue/Globals.c`), never read during play. Borrowed: that asking for a number costs nothing.
- DCSS: `init_monsters` (`crawl-ref/source/mon-util.cc`) builds the index of its monsters once, at the start. Rejected: reading all of ours at the start, which would make the title wait.
- Don't Starve Together: its wiki has nothing on this; no idea taken.

## Risks / Trade-offs

- A test that changed the shared numbers without taking a copy would now change them for the tests after it. Every test that writes to them takes a copy already (looked through one by one).
