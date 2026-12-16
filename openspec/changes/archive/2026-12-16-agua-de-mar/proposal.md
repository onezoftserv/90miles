# Proposal: agua-de-mar

## Why

`content-batch-3` made `seawater_cup` (+10 thirst, then −30 over 120 s: "the desperate option"), but nothing in the game hands one out. It is the last item in `test_item_sources.gd`'s `WAITS_ON`, and GAME_DESIGN says "Desperate players will do it anyway. That is the point.": they cannot, today.

## What Changes

- **Fill a cup at the sea.** With a plastic jug in hand, standing in the shallows or on a reef flat, interact offers "Llenar un vaso de agua de mar" ("Fill a cup of seawater"): a 2 s hold adds one `seawater_cup` to the bag. The jug stays in hand. A new `HandWork` verb, SCOOP, after the hand's other verbs and behind everything in reach, like the cast and the spear.
- **All data.** `food_tuning.tres` gets `scoop_terrain` (SHALLOWS, REEF_FLAT), `scoop_container_ids` (`plastic_jug`), `scoop_hold_s` (2.0) and `scoop_item_id` (`seawater_cup`). The prompt's words are in `hud_text.tres`.
- `WAITS_ON` is empty: every item has a source.

## Solo and party

The hold completes on the host like every hand verb, and the cup reaches a client with the inventory's sync. Solo: one offline player fills a cup alone.

## Not changed

Drinking the cup (its numbers are `content-batch-3`'s), the pot's distilling (`agua-dulce`), the bot.
