# la-guia-del-muelle

## Why

The zip's LEAME.txt says how to open the game and send an invitation, and has no room for more. A beginner who played the first two islands by hand, once in each language, still did not know what a run is, why the raft would not leave again, what is kept when they stop, or what to do when no friend gets in. The game answers most of it, one line at a time and once.

## What Changes

- A short player's guide in Spanish and in English: how a run goes, the first cay without its surprises, playing with friends (the same Wi-Fi, the router by button and by hand, what to look at when nobody gets in), what is kept, which settings help whom, and how to report a problem.
- It is written once, in `docs/release/guide.es.md` and `guide.en.md`, and travels in the zip as plain text, `GUIA.txt` and `GUIDE.txt`.
- Every button it quotes is checked against the menus in both languages, so a renamed button fails a test and not a player.

## Impact

- Specs: `build-verification` (The player's guide travels with the copy).
- `tools/build/build.py` writes the two files; nothing in `game/` changes. LEAME.txt stays as it is and gets a line that points here in a later change.
