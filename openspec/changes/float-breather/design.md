# Design: float-breather

## Decisions

- **D1. Fix the rule in the meters, not the body's state.** `MeterContext.swimming` keeps its meaning (the body's swim or dive state), because thirst and wetness read it. The breather reads `still` only: no move direction and no held interact. In the water that is a float.
- **D2. Treading water counts.** With energy above 0 a body in the water that is not pressed anywhere is in its swim state and spends nothing. There is no way to tell it from a float, and no reason to: the current moves both. The cost is that a swimmer can stop mid-channel and get to 25 energy, about 8 tiles. A channel wider than that still needs food.
- **D3. A dive ends it.** `still` is false while the body's state is a dive.
- **D4. The test is on the real body.** The el-respiro float case stepped the meters with a context made by hand, which is why the bug passed. The new case moves the real body with `advance` in deep water for 15 s and reads 5 energy, then takes a stroke.

## The bot

Things the bot did that a careful player would not, found on the same traces. They change the bot, not the game.

- **It kept the old island's map after a capture.** The capture scene's lines hold on real frames, so the travel back landed after the bot had stopped looking for it, and the bot then looked for the raft site with the paths of the island it had left: it stood on the beach until thirst killed it. This is why a capture looked like the end of a run in every table so far. The bot now compares the island itself, and presses through the scene's lines (one every 2 s of game time) as a player does.
- It set out on a swim longer than its energy and ended as a float. For a thing to fetch it now counts the water on the way (a stroke's energy per tile, times 1.3) and waits for a breather, or leaves the target when the swim is past a breather's 25.
- It ate coconuts for energy alone with thirst and hunger near full, on an island with seven of them. It now keeps food while both meters are over 70 and takes a breather.
- With food in hand and no energy it crawled for four minutes to a place out of the gulls' sight, and it held a raft site with no energy and nothing to eat. Both now stop for a breather.
- A body past the map's edge had no path back; the way now starts at the nearest cell on the map.
- `--trace` status lines carry the body's cell and terrain.

## Measured (run bot, seeds 1 to 20, 2026-12-10)

| | careful solo | careful four | lone rusher |
| --- | --- | --- | --- |
| main after tuning-pass-2 (0.8 in the file) | 18 | 18 | 1 |
| With the float breather and the bot changes | 17 | 18 | 3 |

The four-player row did not move: the same two seeds lose to thirst (4 and 8). The solo row is one lower, which is inside what one seed's luck moves, and its losses are no longer one thing: seed 4 is captured on the coast cay, builds a second raft, and dies to a crab with thirst at 1 two islands on; seed 11 is captured on island 3, builds a second raft, reaches island 6 and drowns on the last crossing; seed 10 drowns on the last crossing with no capture. Before the bot fix both solo losses were a captured bot standing still.

## What is left

- Four players, seeds 4 and 8: thirst on a late reef. Traced on seed 8: the party lands on island 5 at dawn, mends in 50 s, and then stands by the raft for 500 s because a patrol boat sees the beach all day and the launch is refused until night. A day's wait costs each player about 84 thirst; the reef gives ten coconuts of about 10 thirst each and three rain cups for four people. Solo has the same sums per head (three coconuts) and lives because it lands with more in hand. This is the game's pressure working as designed more than a fault; whether a day's wait on a late reef should be survivable by four without rain is an owner call, not tuned here.
- Two solo runs drown on the last crossing; not looked at yet.
- A patrol boat finds a solo player on a reef within 141 s of landing (seed 11); the bot's cover is brush, and a reef has little. Whether a reef needs a place to hide, or the bot should dive, is open.

## Reference games

`reference/` was not cloned in this cloud checkout, so no file is named. Nothing is borrowed here: this makes our own rule do what its spec already said. Don't Starve Together has no stamina meter to compare.

## Risks

- Resting afloat makes a long swim possible in hops of 8 tiles. Currents and the thirst that goes on meanwhile are the price; if it proves too generous, a lower cap in the water is one number.
