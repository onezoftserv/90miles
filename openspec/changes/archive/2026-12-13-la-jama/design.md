# Design: la-jama

## Reference study

- **Shattered Pixel Dungeon**, `Hunger.act` and `Hunger.satisfy` (actors/buffs/Hunger.java): hunger is a buff on the hero alone; it falls each turn, eating raises it by the food's energy, and starving takes health a little at a time instead of killing at once. Borrowed: starving costs health over time (a companion at 0 hunger has minutes, not seconds) and eating raises the meter by what the food gives. Rejected: SPD's allies (the ghost, mirror images, the ally from the wand) never eat; ours do, because the raft's food is the game's pressure.
- **Brogue CE**, `printNutritionMessages` (Time.c): the player is told once at each threshold (hungry, weak, faint, starving), not every turn. Borrowed: a companion calls out once when it crosses the hungry line, and the badge carries the rest. Rejected: Brogue's allies (freed captives, `becomeAllyWith` in Movement.c) have no nutrition at all.
- **DCSS**, `_monster_eat_item` (mon-act.cc): some monsters eat items lying on the floor by themselves. Rejected: a companion never eats from the ground or the party's stash on its own, which would spend the party's food unseen; food is handed over by a player's hold. (Modern DCSS has no hunger for allies either.)
- **Don't Starve Together** (wiki "Pig", "Follower", "Hunger"): pigs become followers when handed meat, and each piece adds to how long they stay; the player's own hunger drains to starving, which costs health. Borrowed: handing food to an NPC as the way to care for it, and starving that costs health. Rejected: loyalty timers (our companions never leave for lack of food; they starve) and followers that eat anything handed over (ours refuse spoiled, unknown and harmful food).

## Decisions

### D1. Hunger, like the players' own
A companion with meters gets `hunger`, 0 (starving) to 100, in `CompanionState` and in the contract's dictionary (key `hunger`; an answer without it reads full). The host's `CompanionVitals.step` drains it at the players' base rate (`survival_tuning.tres` `hunger_per_s`, 0.05) times the block's `consumption_mult`, the share of a ration that has waited for a reader: Marisol ×1.25 (she eats for two), Tomás ×0.75 (an old man eats little), Yunior ×0.5 when he is built, the rest ×1. A full companion lasts 2,000 s (33 game minutes, about a crossing and a half of a run). It starts at the block's `start_hunger` (100; data for a companion found starving). Aboard, it waits as thirst does (a-bordo: meters wait at sea).

### D2. Starving costs health, slowly
At 0 hunger the companion loses its block's `starved_health_per_s` (0.1: 100 health in about 17 minutes) and does not heal; parched (thirst 0) stacks on it. With food and drink it heals as before. At 0 health it dies as before (it lies where it fell; the ending reads its fate).

### D3. Feeding by a hold, as the flask
A player holding food at a companion's talk point gets "Darle de comer a %s" (HudText `companion_feed`, one line for all eight); the hold hands one over from the held slot on the host and the companion's hunger rises by the food's gain, capped at 100. The gain is what the item gives a player: the positive `METER_ADD` on `HUNGER` of its first use that has one (cooked fish 35, a coconut drunk 5). The hold goes through the same `used` path as the flask and the pills, after the cure, the pills and the flask, so nothing that worked before changes. The rest of the food's effects do not apply to a companion (its thirst comes from its flask). What the companion's flask takes (`flask_fills`, as the coconut) is drink, never food: it pours as before and the feed prompt does not show for it.

### D4. What it will not eat
- Nearly full: at or over the block's `fed_full_at` (90) it says `food_full` and keeps nothing.
- Spoiled: food in the held slot that is podrido (`Spoilage.state_at`): `food_refused`.
- An unknown plant the party has not named (`PlantLooks.hides`, fruta-roja): `food_refused` ("¿Y eso qué es?").
- Harmful food: a use that can poison or hurt (an `APPLY_STATUS` effect, or a `METER_ADD` that lowers health), as raw fish and raw crab: `food_refused`.
The prompt shows for any held food; the refusal is the line, so a player learns what each one will take.

### D5. It says so
The badge's need is FOOD, "Tiene hambre", at hunger at or under `hunger_need_at` (30, `companion_badge_tuning.tres`), ranked after water and before hurt (thirst kills faster). A 3 px hunger bar on the Hambre ramp's base colour (#d9a066) shares the thirst bar's row: thirst on the left half, hunger on the right, so the badge keeps its 21 px. The host calls out the `hungry` lines over the companion's head once each time its hunger falls through the line (`CompanionKeeper.call_out`, the yusnavy path); a talk while hungry plays them.

### D6. Lines in each voice
Four states in each of the eight talk files: `hungry` (2 lines), `fed` (2), `food_full` (1), `food_refused` (1). Spanish first with the Cuban contractions, English after, a softened variant (`text_es_soft`, `text_en_soft`) where a line swears.

### D7. The bot and solo
The run bot never talks to NPCs, so no companion joins its runs: its bands do not move and need no re-measure. Solo: a lone player feeds from their own bag with the same hold.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Hunger drain | 0.05/s × `consumption_mult` | `survival_tuning.tres`, `npcs/*.tres` |
| Shares | Marisol 1.25, Tomás 0.75, others 1 | `npcs/*.tres` |
| Start | 100 | `CompanionData.start_hunger` |
| Starving | −0.1 health/s, no healing | `CompanionData.starved_health_per_s` |
| Turns food down at | 90 or more | `CompanionData.fed_full_at` |
| "Tiene hambre" at | 30 or less | `companion_badge_tuning.tres` `hunger_need_at` |
