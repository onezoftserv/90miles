# Proposal: no-ha-pasado

## Why
One whole run was played on 2026-12-23 in four real windows, on main as the night's merges left it, from the lobby to the ending, a second trip and another day. The four screens agreed, but for five things, most of them seen only with friends:

- As the hurricane arrived, the host's player said "¡Ahí 'tá el ciclón! Pa' dentro" and the three friends' said "Pasó. La brisa 'tá buena pa' salir". Each friend's clock counts on its own and was a moment ahead: the storm came in there, the host's next message still had it ahead, and the way back was taken for its end. The real end was then never told.
- With less than a minute left, the goal said "Busca techo al sureste" and the yellow arrow, which is the raft's, pointed north.
- The arrows and the dots over a friend who is seeing things were drawn across the words of whatever a friend was saying.
- Another day, two friends who came in in another order had each other's body, hair and voice.
- An island taken down with its hurricane blowing told everybody of a way out that was on it: a hint for nothing, and an error in the friends' games.

## What Changes
- A client that gets to a change of weather or of phase up to 3 s before the host keeps it. Further off, the host's word is taken as ever, and a storm that is still to come has not passed.
- While the goal is a roof, the arrow leads to that roof; under it there is no arrow.
- The arrows wait for what anybody says, and the dots are not drawn across it.
- Whoever comes back to a run, that evening or another day, is drawn as the person they were.
- Nothing is found on an island that is being taken down.

## Impact
- Code: `weather_cycle.gd`, `world_sky.gd`, `hurricane_keeper.gd`, `site_arrow.gd`, `run_hud.gd`, `aparecidos_view.gd`, `objective.gd`, `coop_session.gd`, `party_save_keeper.gd`, `game_shell.gd`, `island_routes.gd`, `island_travel.gd`. No new network message. The group's file has one more value for each player; one kept by an older copy opens as before.
- Alone: the arrow to the roof, and nothing found on an island that is gone.
- No difficulty number moves.
- `two_windows.gd`: stage commands `ashore`, `fire`, `soon`, `cost` and `press`, which the four windows were driven with.
