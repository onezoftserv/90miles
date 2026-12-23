# Proposal: quien-toca

## Why
Played on 2026-12-23 in six real windows, as five friends who had never got into one game together:

- A fifth friend read "Se cortó la conexión antes de entrar. Prueba otra vez." and would try for ever. The host does refuse them with "La partida está llena.", but closes the connection right behind it; both are read at once and the engine throws away what came before a close.
- When a friend with an older version tries, they read what to do and the host sees nothing at all.
- A host nobody can reach reads "Si Windows pregunta por la red, dale permiso": Windows asks once, and whoever pressed "Cancelar" is not told where that permission is now.
- The number pad of a Spanish keyboard types a comma. "192,168,1,20" was refused.
- "Volver a entrar" pressed before the host has opened the game again blamed the firewall, a minute after playing together.

## What Changes
- The fifth reads that the game is full and what to do. The host waits two seconds for them to hang up before closing.
- The host's lobby says who could not come in and why: another version (both numbers), another copy of the same one, or a full raft.
- After 45 seconds alone, the lobby's note says where Windows keeps the permission. It goes when somebody boards.
- Numbers typed with commas for dots and a semicolon for the colon are read as an address.
- Silence from a host this copy was just playing with says that they have not opened the game yet.

## Impact
- Code: `coop_session.gd`, `net_manager.gd` (signal `turned_away`), `net_peers.gd`, `lobby_screen`, `join_screen.gd`, `game_shell.gd`, `net_backends.tres`, `en.po`. No network message changes.
- Solo: a player alone in the lobby can still sail at once; an offline run shows none of this.
