# Proposal: cooling-food

## Why

Calor only goes down by leaving the sun: shade, water, night. Food and drink do nothing to it, so at midday a hot player with a full belly has no reason to open a coconut. The study's "Agua de coco fría" (engagement review, wave 1) makes fruit a sunstroke tool: a small decision at midday, from data the game already has (`EffectData` takes the heat meter).

## What Changes

- **Data only.** Four items get one more effect on their uses, a loss of Calor at once, stated in the item file:

| Item | Calor |
| --- | --- |
| Coco, opened with a blade (to yourself or a teammate) | -20 |
| Coco, cracked on a rock (half the water) | -10 |
| Guanábana | -12 |
| Mango | -10 |
| Uvas caleta | -4 |

- **It goes through the ordinary use path** (`ItemUser`, `EffectApplier`): no new kind of effect, no new field.
- **A cooling is something to gain.** The dry run that refuses a use that would change nothing (`UseOutcome`) now tries a loss of Calor at once like a gain: a fruit is worth eating for its cooling alone while the player has heat to lose, and is still refused when thirst, hunger and energy are full and Calor is 0.
- **The effect line says it**: "Sed +15 · Hambre +5 · Energía +10 · Calor -20".

## Solo

Eating is a one-player action; the coconut given to a teammate cools the teammate, and a solo player drinks their own. Tested with exactly 1 player, offline (`test_cooling_food.gd`).

## Calls made without the owner (review after playing)

1. The cooling lands at once, not over 60 s as the study sketches: "Calor -20" fits the 50-glyph effect line where "Calor -20 en 60 s" does not, and one number is easier to plan with. At the sun's 0.75 per second, a coconut buys about 27 s of midday.
2. Rum and hot cooked food do not raise Calor yet: rum's line is already longer than the row.
3. When part of a coconut's drink would be wasted, the line is longer than the row and ends "· Cal…" (the existing cut). The plain line fits.
