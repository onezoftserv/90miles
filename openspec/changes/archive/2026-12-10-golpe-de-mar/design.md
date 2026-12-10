# Design: golpe-de-mar

## Shape

- `CrossingBeat.Kind.SWELL` is added last (the older kinds keep their numbers on the wire). `extra` is the side (0 west, 1 east), checked in `from_array` like a shark pass's; a swell rides no lane.
- `CrossingPlan._roll_extras` (called at the end of `roll`): a `RandomNumberGenerator` seeded from the crossing generator's state, the plan's length and its beat count, so no draw is taken from the crossing's generator and stage 0 plans keep exactly the beats they had. `_open_slots` lists the middles of gaps at least twice `min_gap_s` wide, after `calm_start_s + lead_s`, before the reef line, outside a squall's blow.
- `SwellTuning` (`scripts/crossing/swell_tuning.gd`, `resources/swell_tuning.tres`): every number and the four lines.
- `CrossingSwell` (`scripts/crossing/crossing_swell.gd`, held by the `Crossing` as `swell`): `coming` (the called swell), `approach`, `hold` / `let_go` / `step` (host: who holds on, kept only while aboard, button held, in reach, connected), `land` (host, from `Crossing._fire`), `to_array` / `read` (the play state's `"swell"`: holders and each landed swell's swept riders), `line_for`.
- `BracePoint` (`scripts/crossing/brace_point.gd`): a zero-time press with a `release`, the paddles' shape. One at the shared deck's centre, or one per board for its own rider. Enabled only while a swell is coming.
- `CrossingSwellLook` (`scenes/crossing/crossing_swell_look.gd`): drawing only, added by `Crossing.setup` at z −25.
- The run bot (`tests/helpers/run_bot.gd`, dated 2026-12-10): 1.5 s before a swell lands a rider who answers walks to the lashings and holds on.

## Decisions

1. **Hold through the landing.** A hold that completes early and then frees the rider would make the swell a formality. Holding at the moment it lands costs paddling time exactly when the shove matters.
2. **At the lashings.** A point that followed the rider would take every press for 6 s and block the paddle. A fixed place makes "brace or steer" a walk.
3. **Raft integrity is a crew matter, footing a personal one.** That is the whole solo/party difference and needs no special case: the rule counts braced riders aboard.
4. **Added beats respect the pacing.** A swell only takes a gap that keeps `min_gap_s` on both sides, so the pacing tests' limits hold with no change.

## Reference games

`reference/` is not cloned in this checkout, so nothing was read from the three roguelikes' sources. No code, data table, number or text is copied from any game.

- **Don't Starve Together** (wiki pages, in our own words; the study's row names the wave prefab): *Waves* on the ocean around storms and large sea creatures: a visible moving wave that pushes a boat and soaks or knocks whoever is on it. Borrowed: a wave you can see coming that moves the boat. Rejected: wetness, waves as a product of a boss's attack, and steering the bow into it; ours is answered by holding on at the lashings, because our raft has no facing.
- **Shattered Pixel Dungeon, Brogue CE, DCSS**: from memory only, unverified: knockback effects that shove a character a few cells and punish standing in the wrong place. Borrowed in spirit: a shove is a positional cost, not only damage. Nothing else.

## Risks

- A swell landing just before a rock's lane can turn a clean dodge into a hit; that is intended but may read as unfair without a sound. The lookout's early call helps.
- Riders on a board lose their paddle while holding on; boards have 60 integrity, so 8 is a real cost.
- The chance is per crossing, not per minute: a long final crossing has the same one swell.
