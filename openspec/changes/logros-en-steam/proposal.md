> v2. The Steam half of change 6 of `docs/v2/steam.md`. Needs `los-logros` and `la-copia-de-steam` (who starts Steam). It can be built and tested without an account; what only an account can show is in the by-hand list. Written on 2026-12-23 against main at `6b8b3e081`; check the file names again before starting.

## Why

Whoever plays on Steam expects their logros there: in the profile their friends look at, in the pop-up at the corner. The game has its own list already, in every copy. Steam gets a copy of it, and nothing more: it decides nothing, it is asked for nothing that matters, and with Steam closed the game is the same.

Two things go wrong in other games that do this, and both have the same cause, a save folder that belongs to the computer and an account that belongs to a person. In some, what was won in the copy without Steam never reaches Steam, because the save says "already have it". In others, the brother who signs in with his own account gets everybody's.

## What Changes

- **A copy of the list on Steam.** At each start, and after each run, the game compares what the profile has with what Steam has and gives what is missing. So a player who comes from v1, or who played with Steam closed, gets everything the first time both are there.
- **Another account on the same computer is asked once**, on the title: «¿Son tuyos también? En esta computadora hay logros de otra cuenta de Steam. Si son tuyos, van también para la cuenta abierta ahora.» Whoever says no gets on Steam only what they win from then on.
- **Steam's store page is filled from the game's own files.** A small tool writes the two lists that Steamworks takes, in English and in Spanish twice, and the 27 pictures. Nobody copies a name by hand.
- **Nothing is ever taken from Steam**, neither read back into the profile nor cleared there.
- **Solo:** the same, with exactly 1 player. Offline, Steam keeps what it is given until there is a connection; with Steam closed the next start gives it.

## Capabilities

### Modified Capabilities

- `logros` (of `los-logros`): ADDED "The logros in a store", "Another account of the store", "The store's list is written from the files".

## Impact

- New: `game/scripts/store/logro_mirror.gd` (the copy with no store: does nothing), `game/scripts/store/steam_logros.gd`, `tools/build/steam_logros.py` with its test.
- Changed: `scenes/shell/game_shell.gd` (asks at the title, after a run is saved, and when Steam becomes ready), `scripts/run/logros.gd`, `scripts/run/perfil.gd` and `perfil_merge.gd` (two lists), `scenes/shell/title_screen.gd` (one question), `scenes/ui/confirm_box.gd` (deaf for a moment when it opens by itself), `tests/helpers/fake_steam.gd` and `tools/build/steam_names.json` (of `la-copia-de-steam`).
- No network message, no change to a run.
- Documents: `docs/v2/steam.md`.
- About 520 lines: 190 of code, 110 of tool, 200 of tests, 20 of documents. One pull request.
