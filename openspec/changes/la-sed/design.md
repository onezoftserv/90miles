# Design: la-sed

## Status

Measured and held back (2026-12-14). Not proposed for merge: on today's main the step leaves the careful player where they are and pushes two other rows under la-medida's band. Kept on its branch as the record of the measure.

## Context

The owner asked for 90 Millas to be harder for a careful player. la-medida's targets (`endings-progression`): careful (`--policies=attentive --sight=11`) 35–55% solo and four, veteran (`--meta=0`) at most 65%, novice at most 15%. One standard deviation is about 3 wins in 40 and 2 in 20.

Thirst was picked on main 0018651 (the #233 backlog's tree) and 2c8a937, where careful solo sat at 20–22/40, the top of the band, and every other lever moved it by noise only (Levers tried). Main then gained `la-piedra` (#246, the rocky key) and the rest of the hazards, and careful solo fell to 15/40 on its own.

## Levers tried (main 0018651, careful solo, seeds 1–40)

| Lever | Careful | Without the still | Veteran |
|---|---|---|---|
| none | 22 | 20 | 24 |
| norte levels at 100, 200, 300 s (it is 120, 240, 360) | 22 | | |
| thinning 0.4 a stage (it is 0.3) | 23 | | |
| thirst 0.11/s | 22 | | |
| thirst 0.1125/s | 19 | 11 | |
| thirst 0.115/s | 15 | 11 | 19 |
| thirst 0.118/s | 16 | | |
| thirst 0.125/s | 11 | | |

## Result (main ca888c6, main's own run bot)

Before is the same tree with `--set=res://resources/survival_tuning.tres:thirst_per_s=0.1`.

| Row | Seeds | Before (0.1/s) | After (0.115/s) | Target |
|---|---|---|---|---|
| careful solo, knows the still (`--water=1`) | 1–40 | 15 (37.5%) | 15 (37.5%) | 14–22 |
| careful solo, does not (`--water=0`) | 1–40 | 16 (40%) | 9 (22.5%) | 14–22 |
| veteran solo (`--meta=0`) | 1–40 | 26 (65%) | 14 (35%) | at most 26 |
| careful four | 1–20 | 8 (40%) | 5 (25%) | 7–11 |
| novice solo | 1–20 | | 0 | at most 3 |

On 2c8a937 the same step took careful from 20 to 14 and the player without the still from 17 to 11. On ca888c6 careful does not move (6 seeds changed outcome, 3 each way), while the veteran falls from the cap to the band's floor and the player without the still and the four-player party fall under it.

`test_run_bot.gd`'s seed 7 at 0.115/s (attentive, default sight): won in 1,712 game s with 2 stays over 180 s, under the test's 1,800 s and 4-stay bands, so shipping the step would also mean re-picking the pinned seed.

### On the shipwreck reef's branch (PR #258, el-carguero 3afc827)

Main's own bot, careful solo heading for the wreck at the island 5 fork (`--heading=wreck_freighter`), seeds 1–40: 24/40 (60%) at 0.1/s and 22/40 at 0.115/s. Both over the band. That branch predates #246, so the row is not directly comparable with ca888c6, but it agrees with #258's own measure: the wreck is the easier side of the fork, and once it merges the wreck's loot (or a growth row there) is the lever, not thirst.

## Decision

Hold. The careful row the owner asked about already went from 20–22/40 to 15/40 this week through the new islands and hazards, the lower part of its band. A further step that leaves it in band would have to hit careful harder than the others, and thirst does the opposite on today's main.

What the owner can choose instead (in the report):

- Leave difficulty as it is and play it; careful is at 37.5%.
- Lower la-medida's careful band if a careful run should win less than a third of the time, then retune against the new band.
- Bring the veteran off its cap (26/40) with a smaller step aimed at the between-runs layer, which does not touch careful.

## Seen along the way

Four careful solo runs on both trees die of thirst on islands 1–3 with a built raft (seeds 10, 14, 21, 37): the bot stands at the launch while a lookout watches (`seen true`, phase 1) until thirst runs out. That is a run-bot stall, not difficulty. It lowers every careful row by up to 4 wins in 40 and is a follow-up for the bot.

## Reference games

Ideas only, nothing copied (names checked in fresh clones in the session):

- **Shattered Pixel Dungeon** `actors/buffs/Hunger.java`: HUNGRY at 300 and STARVING at 450 turns of a steady drain, starvation taking a thousandth of max health a turn. A slow, readable drain whose pressure comes from the distance between food, which is what the thinning (`el-recorte`) already does for 90 Millas.
- **Brogue CE** `Rogue.h` STOMACH_SIZE 2150, HUNGER_THRESHOLD 350, WEAK 150, FAINT 50, and `Items.c` metering food against `POW_FOOD` by depth: the drain is fixed and the supply is tuned. Our measure agrees: changing the drain hits the players who never make water hardest.
- **DCSS** has no food; the Zot clock is its pressure against lingering (`el-norte` borrowed it).
