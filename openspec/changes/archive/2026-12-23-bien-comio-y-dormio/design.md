# Design: bien-comio-y-dormio

## What there is today

Main 2428cdd8, the careful bot alone, 67 runs: 41 stays ashore (outside the storm key, whose bed restores everything) had the player at 60 health or less. Six of them put to sea at 80 or more. The usual gain is none: a player who landed on a reef at 34 stood there a thousand seconds and left at 34.

## Decisions

- **D1. Food is what heals.** Healing costs hunger, so health is one more thing to fish, trap and cook for, and it needs no new item, station or button. A stomach is worked for on every island; medicine lies on two.
- **D2. A slow mend on their feet.** The first try healed only at rest. It changed nothing: the reefs have no shade for a siesta and seldom tinder for a fire, and the bot in 40 runs lay down 15 times and never slept a night. So a body that is fed and watered mends by itself, at half the pace of lying down. Being at 50 or more in both meters is the condition because it is what "eating well" means on the bars a player already reads.
- **D3. Not while something still hurts.** Bleeding, a poison or a burn stops the mend, so aloe and noni keep their point: they are what lets the healing start.
- **D4. Not at sea.** A crossing is where the hurt comes from; what a player brings aboard is what they have.
- **D5. Resting needs only a stomach.** Lying down heals the thirsty too: a hurt player who cannot find water by night can still sleep the wound off, and pays the thirst of the hours. Under 20 hunger it stops, before it costs them anything.
- **D6. Waiting for the dark adds nothing of its own.** `la-espera` D2 stands: the wait is never a better use of time than work. The slow mend goes on through it, as it does through everything ashore.
- **D7. Hot food, not all food.** A small heal at once makes the fire worth its wood and its smoke. Raw and canned food feed a player who then mends anyway.
- **D8. No new words.** The Salud row already shows its green arrow at 6 a minute, the item card and the floats already read health out of the item's data. A line that teaches it can come when `hud_text.tres` is free again (#497).

## Reference games

- **Don't Starve Together** (wiki: *Health*, *Tent*, *Siesta Lean-to*; our note "Health, healing and sleep" in `docs/REFERENCE_DST.md`): sleep heals fast and eats hunger, cooked dishes heal more than raw food. Borrowed: both, and the price in hunger. Rejected: a tent to build and wear out; our fire is the bed.
- **Shattered Pixel Dungeon** (`Regeneration.act`): a point every few turns whatever the hero does, none while starving. Borrowed: the mend that goes on by itself and stops with an empty stomach. Ours stops earlier, at half a bar, because here water and food are the game.
- **Brogue CE** (`Time.c`, the regeneration in the player's turn, and `autoRest`): resting is only passing the turns in which one heals. Rejected: ours is faster lying down, or nobody would lie down.
- **DCSS** (`player_regen` in `player.cc`): sickness takes regeneration to nothing until it passes. Borrowed as D3.

## Measured

Main 2428cdd8 with and without this change, the run bot, the same seeds from 1. Three wins either way in 40 is noise.

| Party | Target | Before | After |
| --- | --- | --- | --- |
| Careful, alone (`attentive --sight=11`) | 35 to 55% | 50 of 72 (69%) | 49 of 72 (68%) |
| Careful, four players | 35 to 55% | 9 of 24 (38%) | 10 of 24 (42%) |
| Veteran, alone (`--meta=0`) | at most 65% | 17 of 40 (42%) | 16 of 40 (40%) |
| Novice, alone, nothing carried | at most 15% | 0 of 20 | 0 of 20 |
| Novice, alone, everything carried (`--meta`) | 35 to 55% | 14 of 40 (35%) | 14 of 40 (35%) |

- **Healing moves nobody's odds.** Runs end by thirst, the sea and the patrol, and none of them is a matter of how much health is left.
- **The careful player alone was over the band before this change** and still is. It is not retuned here: the veteran and the four players sit low in theirs, and thirst, the lever that is known to work, would take all three down together. It wants a change of its own.
- **What it does change.** Stays ashore outside the storm key where the careful player was at 60 health or less: 51 of 424 before, 19 of 422 after. From its lowest point in such a stay it left with 17 more before, 49 more after. In stays of five minutes or more, 6 of 25 put to sea at 80 or better before, 8 of 15 after.
- **A novice hardly gains.** They drink when the bar is red, so they are seldom fed and watered at once. Eating well is the skill, and this pays it.
