# entre-todos: the raft is everyone's

## Why

The goal row counts the raft site and the player's own bag. With friends it misleads: Papo carries both tubes, and Yuni's row still says "Arma la balsa: 0/2 cámaras", so Yuni crosses the island for tubes nobody needs. The more players, the more trips are wasted, and without voice chat nobody finds out.

## What Changes

- The row also counts what teammates carry: standing, connected and on the same island.
- When teammates have all that is missing and this player has none of it, the row says "Otros traen lo que falta".

## Impact

- Specs: ui-shell. Code: `Objective`, `hud_text.tres`. Drawing only.
- Solo: the row reads as before.
