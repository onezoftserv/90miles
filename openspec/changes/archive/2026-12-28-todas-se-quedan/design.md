## Context

A shared set is a `Resource` handed out by a static function of its class. Godot forgets a file that nobody holds, so a plain `load` costs nothing while something holds the set and a read of the disk when nothing does. `una-sola-lectura` wrote down which 33 were not kept and said that whoever asks for them holds them. That was so for most and not for all.

## Goals / Non-Goals

**Goals:** nobody has to know who else holds a set before asking for it.

**Non-Goals:** what is asked for with a name (an NPC's look, an ending's picture): those are many, they are read when the thing is made, and they go with it.

## Decisions

1. **All of them.** Keeping only the ones asked for in play leaves the next reader a list to judge by, and the list was wrong the day it was written. `una-sola-lectura` left the pictures out because "a cheap phone wants that memory back between islands". Measured, they are 4 MB for all the sets together (the largest: what stands on an island 1.4 MB, its scenery 1.0 MB, its houses 1.0 MB), and all of it was in memory on every island anyway.
2. **Kept by the class,** as the other 74 do.
3. **The test asks by what a function does, not by its name.** It finds a function with no arguments whose first step gives back a `load`. On the main of the day it finds 36.
4. **The co-op check says when its host is over.** The host leaves a mark as it ends, for any reason that is not a crash, and a guest that waits to be asked for something reads it.

Reference games, as in `una-sola-lectura`:
- Shattered Pixel Dungeon: `TextureCache.get` (`SPD-classes`, `com/watabou/gltextures/TextureCache.java`) keeps every picture it was ever asked for. Borrowed: no exceptions by who asks.
- Brogue CE: `monsterCatalog` (`src/brogue/Globals.c`) is part of the program. Borrowed: that asking costs nothing, for all tables alike.
- DCSS: `init_monsters` (`crawl-ref/source/mon-util.cc`) builds its index once, at the start. Rejected again: reading everything at the start would make the title wait; ours are read at the first asking.
- Don't Starve Together: its wiki has nothing on this; no idea taken.

## Risks / Trade-offs

- Something that writes into a shared set now changes it until the program ends. Whole runs, alone and with others, were played with every set compared at the end with what its file says: none had changed. The one test that writes into one (`RunSaveTuning`) puts it back. One picture was painted on where it lay (`MapPage._filled`): harmless with a screen, where the pixels come back as a copy, and wrong without one; it paints on a copy now.
