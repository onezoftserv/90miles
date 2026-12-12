# Design: la-jefa-avisa

## Shape

- `TigerHunt.rammer(session, at)` (`scripts/ai/tiger_hunt.gd`) returns the tiger that would follow a raft launched at `at`: a `TIGER_HUNT` creature with `vessel_damage > 0` that still hunts (not slain, not driven off) and stands within its `hearing_radius_tiles` of `at`. `ram_for(session, at)` keeps its name and returns that tiger's `vessel_damage`, or 0. Without `at` there is no distance check (old callers and tests keep working).
- `IslandRoutes.start_for` no longer touches `departure_integrity`. It stores the tiger's damage in `departure_ram[route_id]` and still emits `launch_rammed`, now meaning "she follows it out".
- `GameShell._on_route_started` passes `departure_ram` to `Crossing.launch(..., tiger_hit)`.
- `TigerPass.applied(plan, hit, tuning)` (`scripts/crossing/tiger_pass.gd`, new) returns a copy of the rolled plan with one `SHARK_PASS` beat added at `time_s` and every rock, debris and flotsam lane beat within `boss_pass_clear_s` of it removed. The side comes from the plan's own hash, so host and client agree. `time_s` is `boss_pass_at_s`, moved past a squall's blow (`squall_blow_s + min_gap_s`) when the pass would land in the squall's warning or blow, and clamped into the crossing. The new beat is kept on `CrossingPlan.boss_beat`.
- `Crossing` keeps `boss_pass` (the beat's index, -1 for none) and `boss_hit`. `shark_hit_for(beat)` returns `boss_hit` for her pass and `tuning.shark_hit` for any other; `CreatureThreats` and `ScriptedThreats` hit the vessel with it. `play_state()["boss"]` carries the index to a late joiner, read only when it names a `SHARK_PASS` of the plan.
- The crossing's started integrity is the integrity the raft launched with, before her pass, so `Lashings.held_whole` and the wear floor read the launch, as `amarras-que-aguantan` promised.
- `CrossingHud.current_line` shows `boss_west` or `boss_east` for her pass. `InteractPrompt.tiger_lines` adds `tiger_near` to the raft's launch prompt while `rammer` finds her. `BossBar.TOP_PX` 30 → 94, under the objective row (y 4-42) and the libreta card (y 44-82).

## Reference games

`reference/` cloned. Ideas only.

- **Brogue CE** (`src/brogue/RogueMain.c`, `startLevel`: a monster tracking the player's scent follows them down the stairs and arrives later, `STATUS_ENTERS_LEVEL_IN`, after a delay set by its distance to the stairs). Borrowed: the hunter that is on your trail when you leave follows you into the next space and turns up a little later, instead of hurting you at the door. Our delay is a fixed 9 s so the warning always has room.
- **DCSS** (`crawl-ref/source/mon-transit.cc`, `_tag_follower_at` and `handle_followers`: only monsters next to the player and able to follow come along). Borrowed: following has a distance rule you can play around. Rejected: adjacency, which on a cay where the tiger circles 3-6 tiles away would make her never follow. Her own hearing radius (14 tiles) is the rule, the same number her hunting already uses.
- **Shattered Pixel Dungeon** (`actors/mobs/Goo.java`, `pumpedUp`: Goo announces its doubled hit a turn ahead). Borrowed: her harder hit (25 against a reef shark's 20) comes after the same 5 s fin warning as any fin and its own named line, so the extra damage is earned by ignoring a call, never by surprise.
- **Don't Starve Together** (wiki *Cookie Cutter*: sea creatures that latch onto a boat and bore holes unless driven off; wiki *Malbatross*: a sea boss that follows and harasses boats with telegraphed dives). Borrowed: a boat threat answered with the same action as the small ones (shoo, like a cookie cutter), and a boss whose threat continues at sea. Rejected: holes that keep leaking, and a boss fight at sea; one pass keeps a 60 s crossing readable.

## Decisions

- **A pass, not a cut.** The old rule took 25 integrity at launch with nothing on screen and then made the crossing think the raft had launched damaged. A pass is warned, shown, answered by a 1 s hold, and costs nothing when answered. Kept: the damage when unanswered (25).
- **Earshot is the hearing radius.** She already hunts what she hears inside 14 tiles; "out of earshot" is the same circle. The hint now says to launch when she is far off, and the prompt says when she is not.
- **Her window is clear.** Lane beats within 2 s of her pass are dropped so a lone rider can stand at the rail and hold. Squalls are not dropped; her pass moves past the blow instead, because a squall changes the whole raft.
- **The floor reads the launch.** `held_whole` uses the integrity before any sea hit, hers included, which is what the launch prompt already promised.
- **The boss bar moves down, not the rows up.** The rows and the libreta card are tested layouts (`test_top_band`, `test_hud_windows`); the bar is the newcomer.

## Risks

- The run bot shoos a warned fin when it can, so the bot's wins on island 5 launches go up. That matches the intent: the old cost came from a silent bug, not from a design.
- A late joiner of a crossing with her pass reads `boss` from the play state; an old host without it sends nothing and the joiner sees a plain fin, which is harmless.
