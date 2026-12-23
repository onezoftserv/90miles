## Why

A friend whose Wi-Fi drops and who comes back within the 90 s gets their body and their bag, but not what only their own game knew. Played with two friends who did the same things, one of whom dropped for a moment on the way: at the end the other's summary said what she had learned and that she had two raft crossings of three; his said nothing, his practice did not carry over, and his libreta began on the island where he came back. The same happens to every guest of a run the host leaves for another day: the host's file brings back the bodies, and each friend's crossings, islands, people, notes and pages of the first evening are gone.

## What Changes

- A guest's own part of a run (the libreta, the apuntes, and what was counted toward their profile) is kept in their own profile as each island is reached and as they leave the run or lose it. When they come back into the same run it goes back on.
- A player who comes back to their body has what they learned counted at the end, like anybody else.
- A run that ends clears what was kept of it. A lobby, another run, and a solo run or one's own leave it alone.

## Impact

- Specs: `endings-progression`.
- Code: `guest_book.gd` (new), `libreta_keeper.gd`, `recuerdos_keeper.gd`, `perfil.gd` (one field and one section), `game_shell.gd`, `run_snapshot.gd` (the list of what is left out).
- Nothing changes for death, the 90 s, the host's file or any message between players.
