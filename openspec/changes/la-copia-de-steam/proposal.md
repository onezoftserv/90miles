> v2. Change 3 of `docs/v2/steam.md`. Needs nothing of the others; `logros-en-steam`, `la-cola-en-steam`, `dos-casas-una-libreta` and `por-steam` need it. Only sending the copy to Steam needs the account and its number: the rest is built and tried without one. Written on 2026-12-23 against main at `6b8b3e081`; check the file names again before starting.

## Why

Everything the Steam plan promises (invitations, logros, the line with friends, one's libreta on two computers) has to reach Steam through an add-on (GodotSteam, a free library that lets a Godot game talk to Steam), and today no copy of the game has one, on purpose: the game opens, plays and is tested with nothing of anybody's store. That stays. What is missing is one more copy, made from the same commit, that carries the add-on; and one place in the game that starts Steam and says whether it is there.

Three things are easy to get wrong here, and each would be found by a player and not by us. A copy whose add-on did not load looks perfect until somebody presses "Invitar amigos". A copy for a friend that carries Steam's library by accident has one more file for an antivirus to stop, and gets nothing for it. And five pieces of the game that each start Steam in their own way would start it five times.

## What Changes

- **`tools/build/build.py --for steam`** writes `90-millas-<version>-steam.zip` from the same commit and with the same version as the Windows copy. Beside the program lie the add-on's library and Steam's own, and nothing else that is not in the other zip.
- **The add-on is fetched, never committed.** A small file says which one: version, size and sum. A script brings it, or takes a file already downloaded, and checks the sum every time it is used.
- **The other copies are looked at for having nothing of Steam in them**, and the Steam one for having all of it and no more: each build reads what came out and stops with the name of the fault.
- **One class starts Steam, `SteamLink`.** It asks once, when the game opens; keeps what Steam says going while the game runs; and tells the rest whether Steam is there and, if not, why. In every other copy, and in what runs from the source (tests, the bot, recordings), it answers no and touches nothing. The game never waits for it.
- **The names we call are checked against the add-on itself** when the copy is built, so a name that changed in a new version stops the build and not a player.
- **The copy is played without Steam**, on a clean Windows machine, as the other one is, and once together with the plain copy of the same commit, each hosting once.
- **Sending it to Steam** is a folder and a script of Valve's format that the tool writes. The owner runs it, and making it public is always the owner's press.
- **Solo:** with exactly 1 player the Steam copy plays, saves and goes on as the other one does, with Steam open, closed, offline or missing.

## Capabilities

### New Capabilities

- `store`: "Steam is asked once and never waited for", "What a copy knows of Steam".

### Modified Capabilities

- `build-verification`: ADDED "The copy for Steam", "The add-on is pinned and never committed", "Nothing of a store in the other copies", "The Steam copy is played with no Steam", "Sending the copy to Steam". MODIFIED "A copy to hand to a friend" (a pull request that touches how the Steam copy is made builds one to try it, in a workflow of its own). "No platform SDK needed" and "What the copy says of itself" stay word for word.
- `ui-shell`: ADDED "Another copy of the same version"; MODIFIED "Telling us of a fault" (what it says of itself).

## Impact

- New: `tools/build/steam_addon.json` and `steam_addon.py` (the pin, the fetching), `tools/build/steam_folder.py` (what may lie beside the program), `tools/build/steam_names.json` and `steam_names.gd` (the names we call), `tools/build/steam_upload.py`, `tools/build/LEAME-STEAM.txt`, `.github/workflows/steam.yml`, `docs/release/steam.md`, `game/scripts/store/steam_link.gd`, `game/tests/helpers/fake_steam.gd`.
- Changed: `tools/build/build.py` (a target, a copy of its own, several files in a zip), `check.py` and `player.gd` (what the copy says of itself, `--beside`), `test_build.py`, `LICENCIA.txt` (one point the Steam copy leaves out), `game/export_presets.cfg` (one more folder left out, in the three presets), `.gitignore`, `game/scripts/run/run_trail.gd` (one line of the log), `game/scenes/shell/game_shell.gd` (asks for the link), `game/scenes/shell/lobby_screen.gd` and `game/scripts/phone/phone_words.gd` (one line that spoke of a zip), `game/scenes/shell/report_screen.tscn` (one sentence), `tools/text/en_menus.json` and `game/locale/en.po`, `docs/release/guide.es.md` and `guide.en.md` (where to send a fault).
- No network message and no new autoload. The stamp of a Steam copy is that of any copy of its commit, so the two play together by address from the first day.
- Until `por-steam` this copy plays exactly like the Windows one.
- Documents: `docs/v2/steam.md`, `docs/release/README.md`.
- About 1,350 lines: 480 of tools, 130 of game code, 480 of tests, 110 of workflow, 150 of documents. Three pull requests (the ends are in `tasks.md`).
