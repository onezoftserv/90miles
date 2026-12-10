# Proposal: salpreso

## Why

Food never changes once it is in a slot, so the answer before every launch is "carry everything". The study's "Salpreso" (engagement review) asks for the loop that makes provisioning a decision: fresh food turns, and the catch you salt or dry in the sun is what survives the crossing.

## What Changes

- **Food spoils per stack.** `ItemData.spoil_s` (0: never) is the play time a carried stack keeps. A stack is fresh, then *pasado* under 40 % of its time, then *podrido* at 0. One freshness per stack, not per unit: a unit added to a stack averages in. The host counts it for every carried stack, on the island and at sea (`PlayerBody._tick_meters` → `Inventory.spoil`).
- **Turned food is worse.** Pasado: every meter gain at once is halved. Podrido: a quarter, and 12 health lost over 20 s. All in `food_tuning.tres`. The item's own data is never changed: `Spoilage.action_for` gives the use as it goes now, to the host's `ItemUser` and to the HUD's effect line alike.
- **Shown on the item line.** "Pescado crudo (pasao)", then "Pescado crudo (podrío)"; the strip's icon is tinted too, and the effect line shows what the food gives now.
- **It syncs.** A stack that spoils carries a fourth number in `Inventory.to_net`, its freshness in whole percent; items that never spoil are sent exactly as before. The stack lives in the body's inventory, which travel between islands keeps.
- **Salt.** Each island (not the secret cay) gets up to 2 salt crusts (2 units each, a 3 s hold) on rock or shingle, or on the tide line where there is none (`FoodSpots`, host-laid pick-ups). Salt's use turns one carried raw fish, lobster or crab into *pesca'o sala'o* (the item `pescado_salao`, which never spoils) in 4 s, anywhere, no bench.
- **The drying rack.** *Tendedero*: a ground recipe (2 driftwood, 6 s) offered while raw fish, lobster or crab is the item in hand. Up to 4 units hang on it; under the day's sun with no squall they dry in the item's `dry_time_s` (fish 180 s, lobster and crab 240 s) into what `dries_into` names. Night and rain stop the drying, and what hangs keeps spoiling until it is dry.
- **Ground recipes can ask for an item in hand.** `RecipeData.ground_in_hand_ids`: such a recipe is offered only while one of those items is in the player's hand (the selected slot, `tool-verbs`), and before the others. The fogatica is offered as before.

## Solo

Every rule is a one-player action: one offline player scrapes salt, salts, builds the rack, hangs and collects alone. Tests with exactly 1 player, offline: `test_salpreso.gd`; host and client: `test_food_net.gd`.

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Raw fish, crab, lobster, conch | 900 s (1.25 days) | item files |
| Oysters | 720 s | item file |
| Cooked meat and fish, eggs | 1800 s | item files |
| Mango, sea grapes | 2400 s | item files |
| Pasado below | 40 % left; gains ×0.5 | `food_tuning.tres` |
| Podrido | gains ×0.25, health −12 over 20 s | `food_tuning.tres` |
| Salt | 2 crusts × 2 units, 3 s hold; 4 s to salt | `food_tuning.tres`, `salt.tres` |
| Rack | 2 driftwood, 6 s, 4 units | `tendedero.tres`, `food_tuning.tres` |

## Calls made without the owner (review after playing)

1. Spoil times are generous on purpose (the run bot's seed 1 still wins untouched): the point is the choice before a launch, not starvation.
2. The plants of the identify game do not spoil: a different time on each would give its identity away.
3. Food lying on the ground, in a trap or a chest does not spoil; its clock starts when a player picks it up.
4. The sun does not speed spoiling up yet, and rotten fish is not chum (the study asks for both); rotten bait is better bait in `la-nasa`.
5. Salting a podrido fish still gives good salt fish: the salt's use is plain data (take one, give one) and cannot read freshness. A known gap.
6. Rotten food harms by a health loss, not by the POISON status: that status is not built yet.
7. One word per state whatever the noun's gender ("Langosta (podrío)"): agreeing it needs a gender on every item.
8. The salted and the dried catch are one item, `pescado_salao`, which the Pescador's recipe (`recetas-de-oficio`) already made.
