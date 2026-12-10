# Proposal: el-lanchero

## Why

Every crossing is the same bargain: the raft you built against the plan the sea rolled. Nothing a person does changes it. El lanchero is a man with a boat and a dead motor who can: fix it for him before he gives up at dusk and he tows the party over the first stretch of the next crossing. It is a scavenging job on a clock, and it gives the island before a hard crossing something to do besides mend.

## What changes

- **Yoyo**, a handwritten NPC (es + en) on island 5, with a boatman file (`npc_boatman_yoyo.tres`).
- **The favour is a data list.** `accepted_parts` names the item ids he takes and `parts_needed` (3) how many fix the motor. Two light parts ship with this change so the job never depends on another: a spark plug (`spark_plug`) and a fuel hose (`fuel_hose`). When he is stood, four of them are scattered over his island as pick-ups, each at least 5 tiles from him, on cells picked from the run seed.
- **Heavy finds count for more.** The list also names lo-pesao's `wreck_battery` and `wreck_motor`. One dragged to within 3 tiles of him is taken when a player talks to him and counts as 2 parts. If that change is absent the light parts alone do the job.
- **Time pressure.** He leaves when dusk starts, never sooner than 150 s after the party lands. With 60 s left he calls once to hurry. When he goes his body goes on every peer and a notice says so. If he got some parts but not enough he leaves a rope at his feet for the trouble.
- **The tow.** A fixed motor sets the run flag `lanchero_tow`. The host spends it on the next crossing's plan: the first 35 % of its length is cut, the beats in that stretch never come and the rest come that much sooner. A crossing that would be left shorter than 60 s loses its worst beat instead (the shark pass, else the first debris, else a rock that is not the reef line). The squall keeps its own time.

## Solo

One offline player finds and carries every part; three light parts fit in a hand each and the fourth is spare. The heavy route is optional. No rule needs a teammate. In co-op the favour is the party's: anyone hands over parts, once, and the tow carries the whole vessel.

## Calls made without the owner

1. He takes no more parts than the motor needs; spares stay with the player and can be traded.
2. One tow per run, for the next crossing only.
3. The tow is not drawn on the crossing: the crossing is simply shorter. A line on the HUD at the start of a towed crossing is left open.
4. Yoyo is an invented person. His motor has no brand.
