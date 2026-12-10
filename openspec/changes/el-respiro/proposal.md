# Proposal: el-respiro

## Why

The run bot was measured again after the three waves of the DST engagement review (seeds 1 to 20, 2026-12-10). A careful solo player went from 20 wins of 20 to 14, a careful party of four from 17 to 9, a lone rusher from 5 to 1, and almost every loss was thirst. The traces show the same thing under each of them: **energy sits at 0 for most of a run**. A raft costs 100 energy and a meal gives back 10, so a player leaves the first island empty and stays there. With no energy a body crawls on land and only drifts in the water, and since the waves there is more that needs legs: a squall to wait out, a night raid on landing, a patrol, a capture that sends the party back an island. A player who is empty and has nothing to eat has no move at all: the siesta is three hours a day in shade and sleep needs a fire and a night.

That is a dead end for a person as much as for the bot, and it is not a choice anyone makes. The fix is the oldest rule of the roguelikes we read: standing still gives a little back.

## What Changes

- **Catching your breath.** A player who keeps their hands off the controls for 5 s starts a breather: +0.5 energy a second, up to 25 and never past the starving cap. Standing on land or floating in the water both count. Swimming, crafting, riding a crossing, lying downed, being held captive and lying in a siesta or asleep (they have their own rates) do not. Any energy spent, a step or a held interact ends it and the 5 s start again.
- **It is a floor, not a meal.** 25 is enough to walk, run a little and wade; a raft stage still wants food, a siesta or a night's sleep. A full breather from 0 takes 55 s and the thirst of those 55 s.
- **The hint.** The build site's line "Sin fuerzas: come algo." becomes "Sin fuerzas: come o descansa."
- **Data.** `survival_tuning.tres`: `breather_delay_s` 5, `breather_energy_per_s` 0.5, `breather_energy_cap` 25. A 0 turns the rule off.
- **The bot** (`tests/helpers/run_bot.gd`) stands still when it is empty with no food in hand, and three mistakes the traces showed are fixed (design.md "The bot").

## Solo

The rule is the same with exactly 1 player, offline; nothing in it needs a teammate. `test_el_respiro.gd` has two cases on the real body of one offline player.

## Capabilities

- Modified: `survival-meters` (MODIFIED "Energy", ADDED "Catching your breath"), `inventory-hud` (ADDED "The no-strength line names the breather").

## Impact

- Changed: `survival_tuning.gd`, `survival_tuning.tres`, `meter_context.gd`, `survival_meters.gd`, `player.gd` (one line of the meter context), `hud_text.tres`, `interact_prompt.gd` (comments), `run_bot.gd`.
- New: `tests/unit/test_el_respiro.gd` (12 cases).
- No new autoload, no new synced value: energy already reaches clients.
- Measured after: careful solo 16 of 20, careful four 12 of 20, lone rusher 2 of 20. Not back to the numbers from before the waves; design.md "What is left" names the two causes that remain and are not touched here.
