# Design: cae-mal

## Shape

- `EffectApplier.DRAINING` = POISON, SUNBURN, BLEEDING. `_apply_status`: a status outside it and HALLUCINATING warns once as before; then the effect's `conditions` must hold for the subject (`ConditionCheck.all_hold`), then its `chance` is rolled (`EffectApplier.roll`, the test hook animo-tiers already has). HALLUCINATING takes a vision dose as before; a draining status calls `SurvivalMeters.start_draining_status(status, duration_s, amount if meter is HEALTH else 0)`.
- `SurvivalMeters.start_draining_status`: `set_status(status, true)`, its time left set to `duration_s` or its tuned time (`status_duration_s`: bleeding 120 s), and `_status_drain_per_s[status] = |amount| / time`. `_drain_statuses` runs right after `_bleed` in `tick`: each active draining status takes its rate, never below `bleeding_floor`, setting health directly (a drain, not a hit, so no cause is recorded). `set_status(status, false)` drops the drain with the time, so CURE_STATUS ends both. Bleeding keeps its own tuned drain; an item that cuts adds none on top (the oysters' effect has no amount).
- The HUD: two `StatusRow`s, `poisoned` ("Envenenao") and `burnt` ("Quemao"), shown from the synced status flags and kept full while on (their time is the host's, as the sting's is).
- `EffectLine` words APPLY_STATUS for the draining statuses: the status word, or `effect_maybe` ("A veces %s") under a chance. `ItemCardText.pickup_parts` already adds a status word it does not find, so the guao reads "Ojo al cogerlo: quemadura" once.

## Reference games

`reference/` cloned. Ideas only.

- **Shattered Pixel Dungeon** (`items/food/MysteryMeat.java`, `effect()`: raw meat can burn, root, poison or slow the hero, so cooking it is worth a fire; `actors/buffs/Poison.java`: poison is a timed buff that takes health each turn and ends on its own or with a cure). Borrowed: raw meat's risk is what makes cooking matter; poison is a timed drain with a cure. Rejected: poison that kills; ours stops at the floor as bleeding does.
- **Brogue CE** (`src/brogue/Time.c`, `decrementPlayerStatus` and the poison handling in `playerTurnEnded`: poison deals damage per turn for its duration, and eating or a healing potion ends it). Borrowed: a status's harm spread over its time, shown while it lasts. Rejected: stacking poison that grows with each dose; a second dose here restarts the time.
- **DCSS** (`crawl-ref/source/player.cc`, `poison_player`, and `output.cc`, `_print_status_lights`: poison is shown among the status lights while it drains). Borrowed: every harm over time has its own light on the HUD.
- **Don't Starve Together** (wiki *Food*: raw and spoiled meat cost health and sanity, and cooking it on a fire removes the cost; wiki *Monster Meat*). Borrowed: cooking turns a risky meal into a safe one. Rejected: a fixed penalty on every bite; ours is a chance, as the item data says.

## Decisions

- **The guao's touch is SUNBURN, not BURNING.** BURNING reads "fuego" ("No 'tás ardiendo"): being on fire. The guao leaves a burn on the skin, the word SUNBURN already has ("quemadura", "No 'tás quemao"), and sábila already cures SUNBURN, so its description becomes true without a data change. The enum keeps its name; its English word becomes "burn".
- **Never below the floor.** A poisoning at low health leaves the player at 1, where the next hit downs them. That keeps raw fish a risk without an invisible death from a meal, and it matches bleeding.
- **Conditions are checked for APPLY_STATUS only.** Other effect kinds have never read their own conditions; turning that on everywhere could change uses this change does not mean to touch.
- **Rows stay full.** The drain's time is the host's (as the sting's); a client would only guess it.

## Risks

- Poison makes raw food a worse meal for the run bot's careful policy, which eats raw. Measured after merge with the bot; tuning belongs to the thirst and difficulty thread.
