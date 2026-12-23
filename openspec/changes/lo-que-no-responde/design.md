# Design

## Decisions
- **No prompt, or a prompt with its reason.** What cannot be done at all where the player is (a gull in the air) is not offered. What they could do if they were rested keeps its prompt and says what is missing, as a build site does.
- **One way to ask.** The prompt already asks what it stands on for a line about waiting (`wait_key`: the still, the rack, the trap). A creature answers the same call through its brain.

## Solo
Both were found alone, and the swimmer's case is worst alone: nobody pulls them out.

## Reference games
- Shattered Pixel Dungeon says why an act is refused as it is tried: a locked door or chest writes a line (`GLog.w` in `Hero.java`). Borrowed: every refusal has words. Ours come before the three seconds are spent, because here the refusal costs time.
- DCSS and Brogue CE refuse with a message too (`mpr` in `message.cc`, `message` in `IO.c`). Same rule.
- Don't Starve Together: our notes (`docs/REFERENCE_DST.md`) have nothing on refused actions, so nothing is borrowed.
