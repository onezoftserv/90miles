## Why

Playing with friends, the ear says little of what the friends do. Somebody with an older copy of the game stands at the lobby's door and only a line of text says so, while the host looks at the chat. The whole party feeds one raft, and each hears only their own logs go in. A motor that two people dragged across the island goes in with a thud and a pat at once, or with the pat alone. A player who lies with one eye open, waiting for a friend, hears themselves snore. And the volume's bar, which the mouse can drag since a-la-primera, says nothing, not even over the effects, the one volume that needs an effect to be judged by.

## What Changes

- **Whoever cannot come in is heard to knock**, in the host's lobby, whatever keeps them out, and no more than once every three seconds while they try again. On their own screen another version is a no, and not an engaged tone: somebody did answer.
- **What a friend puts in the raft is heard**, or in any other build: a pat in the sand, softer than one's own.
- **A heavy find goes in with its weight**: one thud for everybody near, whoever brought it and however it went in, and no pat beside it. So is one that a boatman takes for his motor.
- **Nobody hears their own snore with one eye open.** The first comes as the eyes close, which says that the last friend has lain down. When that friend dies instead, nobody snores over the bells.
- **The volume's bar ticks**, once for each cell it is dragged over. The ambience and the voices are heard by their own sample, as before.

Every sound is one the bank has.

## Impact

- Specs: `audio`; four older requirements there are brought up to date, and one of `inventory-hud`.
- Code: `MenuSounds`, `HandSounds`, `CompanySounds` and their tunings; one line each in `LobbyScreen` and `JoinScreen`; `LevelBar.small` lets the mouse go past. Nothing in the simulation, the saves or the network changes.
