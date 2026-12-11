# Proposal: la-vigilancia

## Why

The adversarial review found that a careful player wins by doing the safe thing every time: top up, mend until the raft is whole, leave at night. The run tests patience, not judgment. The run bot agrees: the careful solo bot wins about 15 of 20 runs and the careful party of four about 14, while beginners win 0 or 1. The interesting middle, leaving early on a worn raft because the pressure is rising, hardly exists, because staying costs nothing but water.

Decided by the lead (not reopened here): the longer a party stays on one island, the tighter the coast guard gets, so waiting has a price. It is the island-sized version of a rising clock: a world that grows more hostile the longer you linger, so lingering is a choice with a cost.

## What Changes

- **A vigilance level per island.** The host counts the party's stay on the island while a raft is on its beach (`CreatureWorld.stay_s`, every island, the first included; building the first raft is not waiting). When it passes each of the patrol data's `vigil_after_s` thresholds (300 s and 540 s) the island's vigilance rises one level. No level rises inside the landing grace.
- **What a level does** (data in `patrol_boat.tres`, per level): the boat's away stretch is cut, so it laps more often (never less than 10 s out of sight); its searchlight reaches farther; a squad that lands searches longer; and the spot meter fills faster. A boat already past its shorter period starts its horizon warning at once, so it never appears unannounced.
- **The sweep** (level 2): once per boat, on its next lap, it lands its squad with no alert to comb the island: the 6 hiding places nearest the landing first, then a walk. It is the landing the game already has, with its warning chip, pips and sound, so a player who hides away from where it lands is safe and one who waits in the open by the raft is not.
- **Telling the player.** The first time a boat is in sight at a new level its loudhailer calls that level's line (formal Spanish, an official notice, and English). The horizon chip that warns of a coming boat carries one lit pip per level, the same pips the landing warning already uses. No new panel, no text on the HUD.
- **Every peer.** The level is synced on the boat (`Creature.vigilance`); clients derive the period and reach from it.
- Islands with no patrol, and the secret cay, are unaffected. Solo: the same rules, scaled by nothing.

## Solo

Every rule works with exactly 1 player, offline; nothing reads the party size. `test_la_vigilancia_solo.gd` runs the clock, each level's effect, the sweep, the line and the pips with one player on the real sandbar.

## Capabilities

- Modified: `guardacostas-stealth` (ADDED "Vigilance rises with the stay", "What each vigilance level changes", "The sweep", "Telling the player the watch has tightened", "Vigilance on every peer").

## Impact

- Data: `PatrolData` gains a "Vigilancia" group (`vigil_after_s`, `vigil_away_cut_s`, `vigil_range_add_tiles`, `vigil_search_add_s`, `vigil_spot_fill_mult`, `vigil_lines_es`, `vigil_lines_en`) and `patrol_boat.tres` fills it. `ContentValidator` checks it.
- Code: `creature_world.gd` (`stay_s`), `creature_spawner.gd` (counts it), `patrol_route.gd` (the level, its effects, the sweep), `squad_plan.gd` (the hiding places a sweep combs), `patrol_watch.gd` (the fill), `searchlight.gd` (`at_level`), `launch_sight.gd`, `patrol_view.gd`, `creature.gd` (synced `vigilance`), `patrol_look.gd` (line, cone scale), `patrol_horizon.gd` (pips).
- Run bot (`tests/helpers/run_bot.gd`): its cover reach reads the level's reach (the reach a player sees drawn). Nothing else in it changes.
- No new autoload, scene or signal.
- The main spec's "Patrol route" says the next horizon warning comes 180 s after the first; with this change that holds at vigilance 0 only. Bring it in line when archiving.
