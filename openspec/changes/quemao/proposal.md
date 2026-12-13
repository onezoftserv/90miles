# Proposal: quemao

## Why

The sun is half of this game's pressure, and today it only ever costs a player for as long as they stand in it: heat rises at midday, sunstroke slows you, you step into shade and it is gone, as if it never happened. A balsero who spent a noon on open sand would carry that sun on their skin into the next day. `bleeding-and-sabila` left sunburn as dormant data, deferred by the owner on 2026-11-15 (TASKS.md "Sunburn"): a source from heat, an effect that shapes heat rather than health (heat never costs health, GAME_DESIGN §4), a time on the meters like bleeding's, and a "Quemao" tag on the HUD. Since then `cae-mal` gave the status a row and a first source (the guao's touch, a burn on the skin that drains a little health), and sábila already cures it. What is missing is the sun.

## What Changes

- **The sun burns.** Reaching the sunstroke mark (Calor 100) in direct sun, on land or on a deck at sea, burns the player: the `SUNBURN` status ("Quemao") starts for a day of the game's clock (720 s). While they stay at 100 in direct sun its time is held at full. Shade, water and the night never burn.
- **Burnt skin takes the sun worse.** While burnt, a rise in Calor is 1.5 times what it would be; a fall is the same. So the day after a bad noon, sunstroke comes a third sooner, and a careful player keeps to the shade or rubs sábila on it. Nothing takes health: heat still never costs health.
- **One burn, two sources.** The guao's burn is the same status. It keeps its own small drain of health for its own 20 s; from now on a drain runs only for the seconds its source gave it, and a status started again keeps the longer of the time it has left and the new time. So a touch of guao never shortens a sun burn, and a sun burn never stretches the guao's drain.
- **Its time on every peer.** The burn's time left is synced like the bleeding's, and the "Quemao" row's bar empties with it, on the host, on clients and alone.
- **The player says so.** When a burn starts, the burnt player says one short line over their head on every peer ("Me 'toy achicharrando. Esto arde mañana también."), once per burn.
- Sábila cures it at once, as it already does; its line already says "Cura quemadura y sangrado".

## Capabilities

### Modified Capabilities
- `survival-meters`: ADDED "Sunburn from the sun", "Burnt heat", "A status started again keeps the longer time", "A burn's time on every peer", "A burn is said".

## Impact

- Data: `survival_tuning.tres` gains `sunburn_s` 720 and `sunburn_heat_rise_factor` 1.5; `dialogue/meter_voices.tres` gains the `burnt` line set (Spanish and English).
- Code: `SurvivalMeters` (the sun's burn, the burnt heat factor, drains that run for their own time, the longer time on a restart, the synced `burn_left_s`); `player.tscn` syncs `SurvivalMeters:burn_left_s`; `MetersHud` fills the "Quemao" bar from it; `MeterVoices` says the burn's line.
- Tests: `test_quemao.gd` (the rules with the meters ticked by hand, the HUD bar, the sync, the line), `test_quemao_solo.gd` (exactly 1 player, offline, through the real shell: a noon on the sandbar burns, the bar and the line show, the next noon's sunstroke comes sooner, sábila cures), `test_quemao_net.gd` (a client's HUD shows the host's burn and its time).

## Solo

Everything works the same for one offline player: the sun, the burn, the HUD row and sábila need nobody else.

## Out of scope

- Companions: their meters have no heat (`papo` decision 6), so they never burn.
- A drawn red skin on the figure (a look per status), and the straw hat or a shirt blocking the burn outright: the hat already slows the heat that leads to it.
