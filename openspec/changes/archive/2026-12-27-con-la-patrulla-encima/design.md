## What was wrong

`RunSaveKeeper.why_not` asked for the open sea first, and a player counts as away from the island (`left_island`) from the moment the dinghy takes them. So for a capture that rows its prisoner out, which is every one ashore, the first question always answered.

## Reference games

- **Brogue CE** (`Movement.c`, `travel`): it asks whether the hero is confused, then trapped, and says the first that holds ("Not while you're trapped."): what holds you comes before where you are. Borrowed.
- **DCSS** (`item-use.cc`, `i_feel_safe` with its `reason`): a slow act that danger forbids names the danger. Borrowed: the patrol is the danger here, and it is named.
- **Shattered Pixel Dungeon**: the run is saved anywhere, so it never has to say no. Nothing to borrow.
- **Don't Starve Together** (wiki, "World"; our notes in `docs/REFERENCE_DST.md`): a server saves whoever leaves as they are. Rejected long ago for ours, where leaving is no way out of trouble (`la-pausa-larga`).

## Decisions

1. **Caught, then at sea, then fallen.** Whoever is caught may be at sea too; whoever is at sea is seldom caught.
2. **The same order for a party**, where the reason also says whether it is the reader or somebody else.

## Solo

One offline player is the case that showed it, and the one the test plays.
