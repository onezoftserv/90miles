# contar-un-fallo

## Why

v1 goes to strangers, and the first thing they will meet that we never did is a fault. We made the exported game fail on purpose, four ways, and looked at what it leaves:

- One file, Godot's own log, in a hidden folder (`%APPDATA%\Godot\app_userdata\90 Millas\logs`). Nothing in the game names it.
- The log says the engine's version and nothing of ours: not the game's version, the run's seed, the island or the language.
- The last lines before a crash are missing: a release build keeps them in memory until an error writes them out.
- A mistake in our own scripts leaves nothing at all: a release build skips it and goes on. The engine's errors are there, without the line of ours that caused them.
- After a crash the next launch says nothing, and the player has no way to know that anything can be sent.

So the only report we could get today is "it broke".

## What Changes

- **"Contar un fallo"** in Ajustes, from the title and from inside a run: a window with a text ready to send. It shows the whole text, copies it, and saves it as a file beside a copy of the run left halfway. The game sends nothing.
- **The log keeps a trail.** At the start, the version, the language and the computer; then each screen, each island with its seed, the hour and how the player stands, once a minute and whenever it changes; and a last line on a clean close. Each line is on the disk at once.
- **The engine's errors name our line** in a release build too.
- **After a crash the title says so once**, and where to tell it.
- **No name and no address leave with it**: the player's and the party's names, internet addresses, the player's id and the Windows user in a path are taken out.
- LEAME.txt and the release page say how to report, and where the log is when the game does not open at all.

## Impact

- Specs: `ui-shell` (Telling us of a fault, The title after a crash), `build-verification` (What a failed run leaves behind).
- No rule of the game changes and nothing is synced. Works with exactly 1 player, offline.
