## Context

`WrittenSounds` gives every sound heard once the same `SHOW_S`. `LightningKeeper` marks a strike and lets it fall the weather's `warning_lead_s` later (1.5 s, `rayos.tres`), on an island and on a crossing.

## Goals / Non-Goals

**Goals:** no warning is still written once its danger has come.

**Non-Goals:** no other row changes; the bolt, its mark and its sound stay as they are.

## Decisions

1. **The sound says how long, in the bank** (`SoundData.caption_s`, 0 for the usual). The words already live there, so the length does too, and a new warning needs no line of code. Rejected: the thunder taking the row away. It would tie two sounds together by name, and a far bolt's thunder comes for others too.
2. **A test holds the two numbers together:** `caption_s` of the mark is the weather's `warning_lead_s`. Whoever changes how long a bolt takes is told.
3. **1.5 s is enough to read it:** three words, and the mark on the ground says the same meanwhile.
4. **The closed line** (`MeterWhy`): the HUD asks whether the line is up before it asks who hosts, as the keepers do. A guest who has lost the host knows no more than before, so the words are the same.

Reference games:
- Shattered Pixel Dungeon: `WandOfLightning` and its `Lightning` effect (`effects/Lightning.java`) are gone from the screen as they strike. Borrowed: the sign lives as long as the thing.
- Brogue CE: `flashMessage` (`src/brogue/IO.c`) is given its own length by each caller. Borrowed: the length belongs to the message.
- DCSS: `mpr` lines stay in the log (`crawl-ref/source/message.cc`). Rejected: ours is a corner of three rows, not a log.
- Don't Starve Together (wiki page "Lightning"): the strike and its flash are one. Ours warns first, so the warning has to end.

## Risks / Trade-offs

- A second bolt marked before the first has fallen writes the row anew for 1.5 s, which is right: one is still coming.
