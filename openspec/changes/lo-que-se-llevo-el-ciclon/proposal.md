# lo-que-se-llevo-el-ciclon

## Why
The storm key was played by hand with a raft on the beach and no rope for it. The hurricane came in, the raft was gone, and no word was said about it: the goal went from "Amarra la balsa ya" to "Busca techo", the raft's bar vanished, and the player was left to work out why, in the rain, with a building site where the raft had been. The same silence covered a tied raft that lost a quarter of itself, and a solar still torn up. When they had opened the raft's list because the goal said to tie it, the list opened on the mend, with the tie dimmed on the second row.

## What Changes
- When the hurricane comes in the notice row says what it took: the raft that was not tied down where its remains are and that the sea is coming for them, the points a tied one lost, and what was out making water.
- While the raft can still be tied, its list opens on the tie, which shows the rope it needs.

## Capabilities
### Modified Capabilities
- `ui-shell`: the hurricane says what it took, and the raft's list opens on the tie.
- `inventory-hud`: the raft's work list puts the tie before the mend while the raft can still be tied.

## Impact
`storm_toll.gd` (new), `run_hud.gd`, `craft_list.gd`, `hud_text.gd`, `hud_text.tres`. Words on each player's own screen; what the storm breaks does not change.
