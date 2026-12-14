# Proposal: la-pesca-del-bot

## Why

The run bot measures difficulty, but it never fishes and never cooks. Since `la-pesquera` a line held where deep water is in reach and a spear in the wading water bring up fish, and since `a-la-brasa` every burning fire roasts raw fish and crab into food that keeps twice as long and poisons no one. The bot ate what it found raw (a raw fish's 30 % poison roll included) and walked past both. A player who fishes and roasts plays a different food game from the one the bot measures, and `a-la-brasa`'s follow-up 4.3 asked for the bot to roast its catch.

## What Changes

- **The bot fishes when it wants food** (careful policy and rusher by default). Hungry with nothing to eat in reach and a line or a spear in its bags, it walks to the nearest cell the tool works from and holds the hand's real work (`HandWork.verb_for`, `hold_time_for`, `work`) until a fish comes up, then eats it. The careful bot also fishes for its spare food, but only while its raft is ready and the launch has to wait anyway (a lookout sees it, a squall is about) and never once the norte has been heard. An island gives at most 150 s of fishing, none after 60 s without a fish; thirst, raids, patrols and soldiers come first as before.
- **The careful bot gets a tool**: it picks up a line or a spear lying where it knows, or makes a spear at the island's bench with its knife and one driftwood beyond the raft's needs.
- **The bot roasts before it eats raw.** Raw fish and crab go on the sticks of a fire burning within 20 tiles, the roast is waited out and the roasted pieces are eaten; roasted food is preferred to raw. The careful bot lights a fogatica just to roast only with fuel to spare (two driftwood beyond the raft's needs, tinder) and no patrol's light near, and roasts spares only on a fire already burning (smoke draws the patrol boats).
- **Counters and a flag.** A `RUNBOT food` line per run (spears made, fish on the line and with the spear, seconds fished, pieces roasted, fires lit to roast, pieces eaten raw and roasted); `--fish=0|1` on `run_bot_table` turns it off or on for every policy.
- Measured, careful solo (`--policies=attentive --party=1 --sight=11`, seeds 1-20): 9/20 with fishing and 9/20 without, the same seeds winning; 31 fish on a line over 16 runs, 504 s fished in all, 4 pieces roasted on 2 fires lit to roast, none eaten raw (tasks.md 3.1). Fishing and roasting are now in the measured player without moving the careful row.

## Capabilities

### Modified Capabilities

- `build-verification`: ADDED "The run bot fishes and roasts".

## Impact

- Test tooling only: `tests/helpers/run_bot.gd` (`fish`, `knows_fish`, `_fish`, `_fish_spot`, `_fish_here`, `_fishing_tool`, `_craft_here`, `_roast`, `_roast_fire`, `_roast_here`, `_fuel_to_spare`, the sticks stepped in `_step`, the `food` report), `tests/manual/run_bot_table.gd` (`--fish`, the `RUNBOT food` line).
- Tests: `test_la_pesca_del_bot.gd` (1 player, offline). `test_run_bot.gd` passes on its pinned seed 39.
- No game rule, data or balance number changes. No new autoload, item or art.
