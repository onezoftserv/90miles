# Proposal: caldero

## Why

Food today is eaten as found: a raw fish is a 30 % coin flip, and a fire only keeps the crabs off and the night company. The DST study (`docs/REFERENCE_DST.md`, "Crock Pot"; engagement review row "Caldero") asks for cooking to be a choice of ingredients that rewards variety, and folds two smaller rows into it: seasonings, and "hot fire at noon". This change builds the three as one capability, on the ground, so it works on a reef with no bench.

## What Changes

- **The pot is the can.** Eating a *lata de carne rusa* leaves a **caldero de lata** (`caldero`), the rafter's pot. Cans already come from buried caches, domino boxes and the wreck galley.
- **Set it on any lit fire.** With the pot in hand, a press on a lit fire or fogatica sets it there ("Montar en la candela"). Then each press with something to eat in hand puts one unit in ("Echar al caldero"), up to 3. With 2 or more in and an empty hand (or a full pot) a 4 s hold cooks ("Cocinar: Sancocho salao": the prompt names what will come out). The dish goes to the cook; the pot stays for the next one and comes back with a press and an empty hand.
- **Dishes come from tags, by a table.** Each ingredient has cook tags in `game/resources/caldero.tres` (*pescao*, *carne*, *fruta*, *sal*, *sazon*; any other food is *comida*). The table's rows are tried in order: a seasoning (sea grapes for the sour, a swig of rum) on anything of substance gives **sancocho sazonao** (Ánimo +12); salt on a catch or meat gives **sancocho salao** (keeps three times as long, costs a little thirst); fruit alone gives **compota** (cools 15 Calor); plain catch or meat gives **sancocho**. One serving per piece of substance, each better than the raw piece and with no poison roll. Anything else (fish with fruit, salt with nothing to salt) and any pot with a *podrío* piece in it gives one **mazacote**: it still feeds, a third as much, and costs a little Ánimo.
- **A fire is hot at midday.** Between 10:00 and 16:00 a lit fire adds 1 Calor per second to each player within 2 tiles (data). Cooking at noon costs heat; cook at dawn or dusk, or eat the compota.
- **The pot never blocks the fire.** The pot's point asks only when the hand says so (the pot, an ingredient, or nothing). With a tool in hand the fire's own prompts (put out, feed) answer as before.

## Solo

Everything is a one-player action: one offline player eats a can, lights a fogatica on a reef, sets the pot, puts in a crab, a fish and the island's salt, and cooks two servings that keep. Nothing here needs a teammate. Tests run with exactly 1 player, offline (`test_caldero.gd`), plus one host-and-client test (`test_caldero_jaba_net.gd`).

## Numbers (provisional, all data)

| What | Value | Where |
| --- | --- | --- |
| Ingredients | 2 to 3 | `caldero.tres` `min_ingredients`, `max_ingredients` |
| Cook hold | 4 s | `cook_hold_s` |
| Sancocho | Hambre +38, keeps 1800 s | `items/sancocho.tres` |
| Sancocho salao | Hambre +34, Sed −4, keeps 5400 s | `items/sancocho_salao.tres` |
| Sancocho sazonao | Hambre +38, Ánimo +12, keeps 1800 s | `items/sancocho_sazonao.tres` |
| Compota | Hambre +22, Sed +10, Calor −15, keeps 2400 s | `items/compota.tres` |
| Mazacote | Hambre +12, Ánimo −3, keeps 900 s | `items/mazacote.tres` |
| Fire at midday | +1 Calor/s within 2 tiles | `caldero.tres` `noon_heat_per_s`, `noon_heat_tiles` |

## Calls made without the owner

- The pot comes from the can (its remainder), not from a recipe: a bench recipe would not work on a reef. A can at full hunger can now be eaten for the pot alone.
- Plants of the identify game never go in the pot, named or not: the pot must not tell a safe fruit from the manzanillo.
- No new seasoning item: sea grapes (the sour) and rum (a swig) season. A dedicated *ají* is a later data row.
- The winning row is the first that matches, so fish + salt + seasoning is a sancocho sazonao (Ánimo) and does not also keep.
