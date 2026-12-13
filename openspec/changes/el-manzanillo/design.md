# Design: el-manzanillo

## Decisions

- **Which burn.** The bestiary says "burning". The `BURNING` status has no drain or reader; Quemao (`SUNBURN`) is already the skin burn the guao's touch starts, drains health, shows a bar, and aloe cures it. The sap is the same kind of hurt, so it starts Quemao. One status the player already reads beats a second one that looks the same.
- **Numbers.** 10 s from the bestiary, counted from the last second under the tree (the status is started again each tick, and a restart keeps the longer time). 5 health over those 10 s: a sting that teaches, not a death; a squall spent under it costs about 0.5 health a second for as long as the player stays.
- **A cloud brain.** The tree is an area that works on whoever stands in it, which is what `GasCloud` already is; it grows one more effect kind instead of a new behavior. The applier checks the effect's conditions, so the rain test is data (`WEATHER_IS squall`), read from the player's climate on the host.
- **Id.** `manzanillo_arbol`, because the fruit item already is `manzanillo`.
- **Where.** SCRUB on coast and reef families, chance 0.5, count 1, party size never adds trees (`party_rate_mult_per_extra_player` 1.0).
- **Not built.** The fruit is not dropped by the tree (Matas already grows the fruit on half the islands); its shade is not a structure shade (a creature casts none), so it does not hide or cool. Both would need the tree to be terrain, which the islands thread owns.

## Reference games

- Brogue CE: gas and terrain that act on whoever stands in them (`applyInstantTileEffectsToCreature`), some only under a condition. Borrowed: a place that hurts under a condition. Rejected: spreading.
- DCSS: clouds with durations (`cloud_struct`), statuses that outlast the cloud (`actor_apply_cloud`). Borrowed: the burn outlasts the step out.
- Shattered Pixel Dungeon: plants that act when stepped on (`Plant.activate`). Rejected: a trigger once per step; the tree is a place to avoid while it rains, not a trap.
- Don't Starve Together (wiki pages "Rain", "Wetness"): rain as a cost that shelter answers. Borrowed only as the idea that where you stand in the rain matters; nothing of its trees.
