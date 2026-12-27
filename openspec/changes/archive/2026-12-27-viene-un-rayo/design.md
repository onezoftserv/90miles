## Context

`IslandSounds` listens to the lightning of the island, or to the one of the crossing its player rides (`SeaLightning`), and plays `ground_crackle` where the bolt will fall. `WrittenSounds` writes the bank's caption, fifteen letters at most, with an arrow to its side.

## Goals / Non-Goals

**Goals:** words that are true in both places and say what to do something about.

**Non-Goals:** no second sound for the sea, no longer window, no new warning.

## Decisions

1. **What comes, not what crackles.** The wave's and the hurricane's warnings are written that way ("Viene una ola", "Viene el ciclón"). One text for both places needs no rule about where the player is.
2. **The id stays.** `ground_crackle` names the recording; the island's sounds and the tests know it by that name.

Reference games:
- Shattered Pixel Dungeon: `GLog` (`utils/GLog.java`) writes what happens, with a sign for a warning. Borrowed: a warning names the danger.
- Brogue CE: `message` with `REQUIRE_ACKNOWLEDGMENT` (`src/brogue/IO.c`) for what must be read. Rejected: nothing here stops the game.
- DCSS: noises out of sight are told as "You hear ..." (`crawl-ref/source/shout.cc`). Rejected for this one: what it sounds like helps nobody who has a second to move.
- Don't Starve Together (wiki page "Lightning"): a strike comes with no warning at all but the storm. Ours warns, so the warning must be plain.

## Risks / Trade-offs

- None known: thirteen and eleven letters, within the fifteen a row holds.
