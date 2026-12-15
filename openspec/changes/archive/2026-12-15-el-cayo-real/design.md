# Design: el-cayo-real

## Decisions

- **Map first.** `SecretPlan` draws the map's index, then the compass's. In a real run the lower index holds the map and the higher the compass, so the map is always found first and its hint (the kind of spot) points forward. `SecretPlan` itself is unchanged, so its tests and its stream stay the same.
- **A hint that holds.** The compass's island may not be built when the map is read, so the hint cannot come from where the compass landed. The compass instead hides by a spot of a fixed kind (`compass_spot_kind`, palm: nearly every island has palms) and the map names that kind. An island with no palm-side hiding spot takes any spot; the hint is then loose, which only that rare island pays.
- **Both pieces, between the party.** The departure check reads every player's inventory, like the design's twin altars ("two keys useless alone, checked not spent"); a solo player carries both. Neither is spent.
- **The detour is the next island.** `next_id()` returns the cay while the detour holds, so the crossing, the arrival scatter, the prepare-ahead and the act count all see the same destination. It ends once the cay is in the island history, and never from the last island (the final crossing stays the final crossing).
- **Not built.** The needle's bearing to the cay at sea and the miles of a cay crossing (the journey's miles stay as they are: the cay keeps its index, so no mile is gained or lost). The cross-run unlock and wearing the hat stay as `secret-cay` left them.

## Reference games

- DCSS: runes and keys placed by the level generator on their levels (`dgn_place_item`, vault "rune" tags), and portals to side areas that open on a condition (`lm_trove.lua`). Borrowed: a side area reached once two placed keys are held, neither spent.
- Brogue CE: keys bound to a machine on a later level (`keyOnTileAt`, `MF_KEY_DISPOSABLE`). Rejected: a key bound to its level; ours cross islands with the party.
- Shattered Pixel Dungeon: secret rooms and the `SecretLevel` side branches (entered once, then back to the main line). Borrowed: a side island visited once that returns to the main line at the same depth.
- Don't Starve Together (wiki page "Teleportato"): parts spread over the world that together open a passage. Borrowed only as the idea of collecting parts to open a way; nothing else.
