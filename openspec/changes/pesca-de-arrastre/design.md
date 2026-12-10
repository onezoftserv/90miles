# Design: pesca-de-arrastre

## Shape

- `TrollTuning` (`scripts/crossing/troll_tuning.gd`, `resources/troll_tuning.tres`): every number and the four lines.
- `CrossingTroll` (`scripts/crossing/crossing_troll.gd`, a `RefCounted` the `Crossing` holds as `troll`): states NONE, IN, OUT, BITE, FIGHT; `progress`, `tension`, `running`, `reeler`; the last `outcome` and its time. Host only: `bites` (times), `roll_bites`, `cast`, `take_line`, `ease`, `step`, `draw_shark`. Every peer: `to_array` / `read` (the play state's `"troll"`), `line_for`.
- `TrollPoint` (`scripts/crossing/troll_point.gd`, an `Interactable` at the stern): a 1 s hold while the line is aboard; with a fish on, a zero-time press that takes the line and a `release` that eases it, the same press-and-hold shape as the paddles. The host counts a rider as reeling only while they are aboard, untied, still holding interact, within reach of the point and connected. It draws the line, the float and two small bars (way in, load).
- **Bites take no draw from the crossing's generator**: `roll_bites` seeds its own from the plan's hash, so plans and every seeded test stay as they were.
- **The blood shark** uses the crossing's shark state and nothing else. `draw_shark` marks a later, not yet warned pass of the plan as shooed (the existing "this pass will not strike" flag) and appends a new `SHARK_PASS` beat with `CrossingPlan.append_late`. `_warn_sharks`, the fin, the shoo point, `CreatureThreats` and the HUD's fin line then treat it as any pass.
- **Late beats and the wire.** Fins, shooed passes and taken flotsam are named by a beat's index in the plan, so the plan's order must be the same on every peer. `CrossingPlan.appended` counts beats added after the sort; `_sort` leaves them at the end, `to_array` sends the count as a third value (a snapshot for a joiner keeps the host's order), and the play state's `"late"` carries them to clients already in the crossing (`read_late`, shark passes only, at most the tuning's count). `apply_play` reads `"late"` first so the fin of the new pass is in range.

## Decisions

1. **Reel and ease is one button.** Held is reel, up is ease; the fish's run is shown three ways (the float darts, the line turns red, the load bar climbs).
2. **The fight starts on a rest.** The first press is always safe, so the rule is learned from the first run, not from a parted line.
3. **Trailing needs no hand.** A lone rider could never both paddle and hold a line. The cost of fishing is the walk to the stern at the call and the seconds of the fight.
4. **Sooner, not more.** Replacing the plan's later pass keeps a crossing's shark count where the director put it for a party that fishes once; a crossing with no shark gets one, which is the risk the study names.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words; the study's row names the ocean fishing rod): *Ocean Fishing* / *Sea Fishing Rod*: a hooked fish is fought by reeling when the line is slack and letting it run when it pulls; reeling against the pull snaps the line. Borrowed: that two-beat fight on one input and the snapped line as the price of greed. Rejected: casting distance and aim, lures and weights by fish, fish weights and trophies, fish fleeing in schools; ours is one trailing line, one kind of catch and a fixed rhythm in data. The blood drawing the shark is ours (the crossing's shark already prefers a bleeding swimmer).
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: none has fishing; nothing borrowed or rejected.

## Risks

- 2 raw fish every crossing for 1 use of a 25-use line may be too generous once crossings are long; `bites`, `landed_count` and the wear are data.
- A fixed rest/run rhythm can be learned by ear; if it gets rote, add jitter in data (`rest_s`, `run_s` as ranges).
- The fight's state goes out 5 times a second on the reliable channel while it lasts (at most 25 s).
