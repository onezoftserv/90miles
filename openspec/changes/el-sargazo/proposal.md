# Proposal: el-sargazo

## Why

`docs/BESTIARY.md` lists the sargassum raft among the weather events: "Crossings: a floating mat; slows the raft to half; hides remoras and a small fish bounty. Pole through; fish it." Nothing on the sea today is both a nuisance and a gift.

## What changes

- A sargassum mat is a debris beat marked `CrossingBeat.SARGASSUM` in its `extra` (debris carried 0): 5 tiles wide (`sargassum_width_tiles`), coming down its lane like debris. Where it meets the vessel it opens no leak and takes no integrity; instead paddling is halved for `sargassum_hold_s` 12 s (the squall's `blow_paddle_factor`), and the first rider aboard with room pulls `sargassum_fish` 2 raw fish from it. It cuts no swimmer.
- The riders name it while it floats ahead and until it lets go: "Sargazo. Si nos agarra hay que remar el doble... pero debajo hay pescao."
- `CrossingPlan._roll_extras` rolls one last (after the waterspout), `sargassum_chance` 0.3 a crossing.
- Drawn from master-palette shapes (olive and gold clumps, yellow bladders).
- The remoras it hides are left to the remora's own change (another chat owns the crossing creatures).

## Capabilities

### Modified
- `crossing`: "The sargassum mat".

## Impact

`CrossingBeat`, `CrossingTuning` (4 numbers), `Crossing` (width, `tangle_in`, `is_tangled`, line; the steer reads it), both threat resolvers, `CrossingPlan`, `CrossingHud`, `CrossingHazards`. No new sync: the beat travels in the plan; the fish is an inventory change; paddling is the host's.
