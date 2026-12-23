## Why

A group that plays together remembers its trips: how many it takes, and how far the best one got. The lobby that follows "Otra vez" said "Otro viaje con el mismo grupo.", the same words for the second trip and for the ninth, so nothing in it said that the group was getting anywhere.

## What Changes

- The lobby after "Otra vez" says which trip of this group it is and the furthest mile they got to, or that they already know how to arrive.
- The last mile is told only of a landing: a raft lost in the breakers got to the one before it.
- Nothing of it shows to a lone player.

## Impact

- Specs: `ui-shell`.
- Code: `game_shell.gd`, `coop_session.gd` (the count, told to whoever joins the lobby), `lobby_screen.gd`, `perfil.gd` (the last mile). No number of the game changes and nothing new is saved in the profile.
