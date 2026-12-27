# quien-fue

## Why

An audit read every text two friends see side by side, asking of each who is told what (2026-12-27). With two there is
only ever one other person, and the game knows who. In ten places it counted that person, called them "somebody" or "your
people", or said nothing at all:

- One lies down and the other reads "1 de 2 descansan".
- One leaves by any way but the raft and the other reads nothing; the crew list keeps a bare name through the crossing.
- "Ya hay quien salió" and "Hay gente en la mar" speak of a stranger.
- One sits on the chair and gets up again: the other's last word is still that only theirs is missing.
- A friend who dropped stands up again, or their body goes for good, and no line says either.
- A newcomer reads "los tuyos" of one friend, never hears that the way splits, nor that a hurricane is coming.

## What Changes

- Lines that count or say "somebody" say the friend's name when it is one: resting, at sea, off with the heading held, and
  what a newcomer reads.
- Two crew words in grey: "En la mar" and "Ya cruzó".
- "Yuni se fue sin ti." for whoever stays, where neither the raft's note nor the heading's line has said it.
- The others read that somebody is not staying after all, that a dropped friend is back, and that the wait for one is over.
- A newcomer hears the fork while the arrow can be turned, and the hurricane while it is on its way.

No rule changes, and no difficulty number. With exactly 1 player nothing changes: each of these lines needs another player.

## Impact

- Specs: ui-shell, journey, coop-networking
- Code: `rest_keeper.gd`, `run_hud.gd`, `teammate_block.gd`, `rumbo_words.gd`, `friend_watch.gd`, `hurricane_watch.gd`,
  `game_shell.gd`, `stay_chair.gd`, `llegadas_tuning.gd`, `hud_text.tres`, `llegadas_tuning.tres`, `en_menus.json`
