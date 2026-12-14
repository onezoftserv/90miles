# Tasks: la-pesca-del-bot

Built 2026-12-14 on `claude/bot-fishes-cooks`, after `a-la-brasa` (follow-up 4.3: the run bot roasts its catch) and `la-pesquera` (the line and the spear on land), which left the bot out of both.

## 1. Fishing

- [x] 1.1 `RunBot.fish` (-1 the policy's own: careful and rusher; 0 off; 1 on) and `knows_fish` (D9).
- [x] 1.2 `_fish` and `_fish_spot`: the line on dry ground with deep water in reach, the spear in its terrains with energy for a strike, clear of stingers and other bodies' spots (D4); `_fish_here`: the hand's hold and work, the need ending at the first fish, spares ending when they are in or the launch can go, thirst first, the island's budget (D1-D3).
- [x] 1.3 Hunger branch of `_choose` fishes after `_feed` finds nothing; `_stock` fishes for spares while the launch must wait; the launch's needs check leaves for the water (D1, D2).
- [x] 1.4 `_fishing_tool` and `_craft_here`: a line or a spear lying where it knows, else a spear at the bench with the knife and a driftwood the raft does not want (D5).

## 2. Roasting

- [x] 2.1 `_roast_fire`, `_roast` and `_roast_here`: a burning fire within 20 tiles, an empty pot off it, the raw stack on the sticks, the roast waited out, the roasted pieces off (D6).
- [x] 2.2 `_feed` roasts raw food before eating it; `_carried_source` ranks raw food at half its gain for a player who roasts (D6).
- [x] 2.3 A fogatica lit just to roast only for a need, with fuel to spare (`_fuel_to_spare`) and no patrol light near; spares roasted only on a fire already burning (D7).
- [x] 2.4 The sticks of every burning fire stepped in `_step` (D8).

## 3. Measure and report

- [x] 3.1 Careful solo (`--policies=attentive --party=1 --sight=11`, seeds 1-20): with fishing (`--fish=1`) 9/20, without (`--fish=0`) 9/20, the same seeds winning (1, 4, 6, 7, 8, 15, 16, 17, 20). With fishing, 16 runs fish: 31 fish, all on a line found on the first islands (none with a spear, no spear made: a line always turned up first), 504 s fished over the 20 runs (0 to 60 s a run); 2 fogaticas lit to roast and 4 pieces roasted and eaten roasted (seeds 1 and 13); nothing eaten raw. Most of the catch is spares carried off the island. `--fish=0` plays main's bot exactly (seeds 1-4 match the main run lines).
- [x] 3.1a A first measure lit a fogatica to roast for a hunger top-up (65, under the careful 70): on seed 8 it cost 40 s on island 5, a raid caught the launch and the run died of thirst on island 6. Fixed: a fire is lit to roast only for a need (hunger under 40 or energy under 25), and a top-up never eats raw what a fire could roast later; seed 8 then wins as without fishing.
- [x] 3.3 On main 2c8a937, seeds 1-40, `--sight=11`, with `--fish=1` against `--fish=0`: careful solo 22/40 against 20/40; veteran (`--meta=0`) 22/40 against 25/40. Both differences are within chance (one standard deviation is about 3 wins in 40). With fishing, the careful bot fished in 8 runs (16 fish on a line, 295 s, 4 pieces roasted on 3 fires, 1 eaten raw) and the veteran in 10 (21 fish, 341 s, 3 roasted, 4 eaten raw). No spear was made or used.
- [x] 3.3a The first build fished for spares whenever the launch could not go, a lookout's wait included, from any fishing cell on the island. The veteran starts with a line from its kit, so it fished from the sandbar on, and fell to 12/40 (25/40 without fishing): the walk back from a far cell met the night's raid or the norte. Fishing only within 4 tiles of the raft gave 20/40: a lookout's wait ends in seconds and the bot put to sea a few seconds late, in sight of the next patrol boat (seed 20, captured on the sandbar). Fixed: spares are fished only beside the raft and only while a squall holds the launch (D2a).
- [x] 3.2 `report["food"]` and the `RUNBOT food` line; `run_bot_table --fish=0|1`, documented in its header.

## 4. Tests

- [x] 4.1 `test_la_pesca_del_bot.gd` (1 player, offline): a hungry careful bot catches a fish with a line where deep water is in reach and eats it; roasts its raw fish on a burning fire and eats it roasted; with `fish` 0 eats it raw; a fed bot short of spares does not go fishing for them away from its raft.
- [x] 4.2 `test_run_bot.gd` passes on its pinned seed (39 when built; 7 on main since la-piedra, the same run with fishing on), still a win inside every band.
- [x] 4.3 Smoke and `test_suite_integrity.gd`.

## 5. Follow-ups

- [ ] 5.1 The net's cast in the shallows (`HandWork` CAST) for the bot: the reef's net lies on several reefs and the bot carries it unused.
- [ ] 5.2 Traps set at night (the snare, the net on the sand) for the bot.
