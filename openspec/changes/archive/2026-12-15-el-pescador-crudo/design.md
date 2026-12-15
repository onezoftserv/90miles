# Design: el-pescador-crudo

## Decisions

- **Data only.** `EffectApplier._apply_status` already refuses an effect whose conditions fail, so the exemption is a negated `BACKGROUND_PRESENT` condition on the poison effect, scoped to the actor (a Pescador in the party does not protect anyone else's stomach).
- **Which foods.** Raw fish and raw crab, as content-batch-9 names. Raw hutía stays risky for him too: he is a man of the sea.

## Reference games

- DCSS: species traits that change what food does (`you_foodless`, the Ghoul's and Troll's diets in `food.cc`). Borrowed: a background changes the risk of a food. Rejected: whole diets.
- Shattered Pixel Dungeon and Brogue CE: no background-specific food risks (SPD's `MysteryMeat` harms everyone alike). Nothing to borrow.
- Don't Starve Together (wiki page "Wigfrid", "Food"): characters with diet traits. Borrowed only as the idea that who you are changes what you can eat; nothing else.
