# Proposal: float-breather

## Why

el-respiro promised that a player who floats with their hands off the controls gets their breath back ("The player may stand on land or float in the water", scenario "Floating"). On the real body it did not happen. A body in the water with any energy at all is in its swim state, hands off or not, and the breather stopped for a swim state. So a floater got one frame of breath (0.008 energy), turned into a "swimmer" that was not moving, lost the 5 s wait, and started again: about 0.05 energy in 15 s instead of 5.

The run bot found it (seed 10, solo): a player who ran out of strength in a channel was carried to the map's edge by the current and floated there until thirst killed them, with nothing they could press to get back. The meter test of el-respiro passed because it built the float by hand.

## What Changes

- **A float is hands off in the water, whatever state the body is in.** The breather no longer looks at the swim state. A stroke is a move direction, which already ends a breather, and costs energy, which already starts the wait again.
- **A dive is not a float.** A body under water is not still, even with no direction.
- Nothing else that reads the swim state changes (thirst while swimming, getting wet).

## Solo

The same with exactly 1 player, offline; one 1-player case on the real body in deep water is added to `test_el_respiro.gd`.

## Capabilities

- Modified: `survival-meters` (ADDED "A float keeps its breather").

## Impact

- Changed: `survival_meters.gd` (`_breathe`), `player.gd` (`_meter_context`), `test_el_respiro.gd`, `run_bot.gd`.
- A player can now tread water with hands off and get up to 25 energy back, 8 tiles of swimming. The current still carries them meanwhile.
- Measured (run bot, seeds 1 to 20): careful solo 18 to 17 wins, careful four 18 to 18, lone rusher 1 to 3 (design.md). The bot also had a fault of its own that made every capture look fatal; it is fixed here.
