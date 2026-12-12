# Design: el-salvavidas

## The rule

`Crossing._on_broke` throws every rider in, then `_grab_wreck` marks the first `wreck_floats` riders who are in the water, alive and wear no float as clinging (host). `_swim` takes the rider's float row (their own, else `raft_wreck` while clinging) for both the keeping-up drain and the drowning rate. Clinging lasts until the crossing ends; it is not an item and nothing is carried ashore.

## Decisions

- **D1. Two tubes.** The raft recipe lashes planks on tubes; two is the smallest raft that floats. In a four-player run half the riders still swim plain, so the teammate who pulls a friend to a tube still matters.
- **D2. Half drowning, not none.** Measured below: tubes that stop drowning outright made a novice at the top Experiencia level win 18 of 20 solo runs, so a broken raft stopped being a threat. A tube that keeps you up half the time is the same as a worn inner tube (relleno-de-goma), which players already know.
- **D3. Raft only.** A car, board or fishing boat breaking has no tubes; their own rescue rules stand.
- **D4. Host state only.** Meters are simulated on the host and synced as before, so no message is needed. A clinging sprite is left for the art pass.

## Reference games

- **Don't Starve Together** (wiki pages "Drowning", "Boat"): a sunk boat drops the player in the ocean, who is washed up on shore with a penalty rather than killed outright, and wreck pieces float as flotsam. Borrowed as an idea: losing the boat is a heavy setback, not instant death. Rejected: the free wash-up, which would make the sea's swim pointless.
- **Brogue CE** `src/brogue/Time.c`, `applyGradualTileEffectsToCreature` (deep water makes a creature drop what it holds, and it keeps swimming) and `playerFalls` (falling into deep water is "unharmed"). Borrowed: water costs you, it does not end you at once.
- **DCSS** `crawl-ref/source/terrain.cc`, `fall_into_a_pool`: a non-swimmer who falls into deep water gets an emergency flight to get out. Borrowed: one emergency help the moment you fall in. Rejected: escaping the water entirely; here the swim still has to be made.
- **Shattered Pixel Dungeon** `levels/features/Chasm.java`: a fall drops you a floor with damage, a known price rather than death. Kept that idea of a setback with a known price.

## Measured (run bot, seeds 1-20, wins of 20, novice at the top Experiencia level with max meta)

Bot with la-huida (slip and self revive) in every row.

| | solo | four |
| --- | --- | --- |
| no tubes | 8 | 10 |
| tubes, half drowning (shipped) | 10 | 11 |
| tubes, no drowning | 18 | (stopped) |

Without meta the novice stays at 1 of 20 solo and 1 of 20 four (target: at most 15%), and the careful explorer at 12 and 8 (target 35-55%, la-medida). Experiencia is the struggling player's help by design (a lost run raises it), and 40-55% at its top level is above the ~33% it settles at.

## Tracking measured (el-rastro)

Careful explorer (`--sight=11`), with the slip bot, `track_tiles` 10 vs 0: solo 12 vs 12 wins, 3 vs 3 captures; four 8 vs 10 wins, 104 vs 109 captures. No measurable effect: the careful bot runs past the track reach, as the change tells a player to. Tracking only punishes hiding a few tiles from where a soldier lost you, which `test_capture_solo.gd` pins. Kept as is.

Logs: project files `rebalance/followup-logs/`.
