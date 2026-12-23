## What was wrong

`MeterVoices.first_of` was the set's start plus the player's look slot, and each player counts their own turns. So slot 0 the second time and slot 1 the first time land on the same line. Seen in a drawn run for four, seed 3903, on the second day.

## Reference games

- **Brogue CE** (`monsterText`, read in `Combat.c`): each kind has its own words, so two at once do not echo each other. Borrowed: who speaks decides where in the words.
- **DCSS** (`mon-speak.cc`): what a monster says is drawn by chance from its list, so two can agree. Rejected: every screen must show the same words without being told.
- **Shattered Pixel Dungeon**: its people each have lines of their own and never two of a kind at once. Nothing to take.
- **Don't Starve Together** (wiki, "Characters"): each character has words of their own for everything, so friends never echo. The same end, with one set of lines.

## Decisions

1. **Quarters, the first two halves apart** (0, 2, 1, 3 quarters): two friends, the most common party, get the widest gap.
2. **Counted by player still.** One count for the party would never repeat, but two screens that see things in another order would then show other words.
3. **Sets of fewer than four lines** keep one line on from each other: two hints and two lines said where there is no shade.

## Solo

The first slot begins where the set does. A test with one offline player holds it.
