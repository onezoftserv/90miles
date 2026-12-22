## Why

Two people ask for something their island does not have (`docs/reviews/2026-12-22-companions-quests-endings-review.md`, findings 4 and 5). Ramón, met or thanked on the last cay, sends the player after his four red-buoyed traps "right over here" and promises a ride to the next cay. The traps lie on the first reef only, and there is no next cay. Dayana, with her ankle broken on a reef, asks for an aloe, which grows on the coast cay and the lighthouse key and on none of 42 reefs.

## What Changes

- A favour some rule of an NPC lays for is asked in turn, and reminded of, only on an island where the rule standing the NPC lays for it. Whoever carries what it asks still pays it.
- A spawn rule may lay for the talk its NPC joins the party with. One aloe goes down near Dayana, and her deal says it grows there.

## Impact

- Specs: `npcs-dialogue`.
- Code: `npc_talk.gd`, `favour_lays.gd`, `companion_keeper.gd`; data: `dayana.tres`, `dayana_talk.tres`.
