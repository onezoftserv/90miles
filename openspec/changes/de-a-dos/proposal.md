# Proposal: de-a-dos

## Why
Most evenings will be two friends. On 2026-12-23 the game was played as a pair in two real windows, one who had won before and one who had never opened it: the first island, the crossings, the landing on each island, a fall, a death and the return, either of the two leaving, and the ending. The two screens agreed. What read or worked badly:

- On the first island each was sent for what lay beside the other: tubes for whoever landed by the rope, and the other way round.
- With one friend, "the others have the rest" and "somebody wants to stay" spoke of people who were not there.
- With Yuni on the ground, Mari, who had never played, read a goal about tubes. Nothing said that water is what stands a friend up.
- The dead player read keys to switch to another friend, with nobody else to watch, and the living one that their friend comes back "si llegan", in the plural.

## What Changes
- As the party lands the host deals who looks for what by what lies near each one, and tells everybody.
- The goal of whoever is to go to a fallen friend is that friend: "Búscale agua a Yuni · 87 s", then "Dale agua a Yuni".
- With one friend, the lines name that friend. The switch keys show only when there is somebody to switch to.

## Impact
- Code: `errand_deal.gd` (new), `build_site.gd`, `sandbar_island.gd`, `objective.gd`, `use_plan.gd`, `run_hud.gd`, `spectate_view.gd`, `stay_chair.gd`, `hud_text.tres`. `BuildSite.receive_party` carries the order of the places too, so a copy without this change cannot build together with one that has it.
- Alone: nothing changes. No difficulty number moves.
- `two_windows.gd`: stage command `things`.
