## Context

Read in the code at `96d5105f` and in public pages on 2026-12-23. What was found, with links, dates and what nobody could check, is in the project files: `v2-specs/steam/facts/copy.md` (this change), `steam-plan/facts-2026-12-23/steam-api.md` (the add-on's names).

- `build.py` builds from `git archive <commit> game`, never from the checkout. So an add-on that is not committed is in no copy, unless a target puts it there on purpose.
- With the add-on's folder in the project, Godot 4.7.2 loads its library in the editor at the first import, and copies the libraries for the preset's system beside every program it exports (`editor/export/gdextension_export_plugin.h`; `editor_export_platform_pc.cpp`). A library that is missing for a system is a WARNING and the export goes on (`gdextension_export_plugin.h`), so nobody would hear of it.
- `[libraries]` of a `.gdextension` file can carry feature tags, but the editor has none of ours, so the import would fail; `include_tags` is not in 4.7.2. `exclude_filter` does take an add-on out whole, its line in `extension_list.cfg` included (`editor_export_platform.cpp`).
- `check.py` fails on any line of the log that begins with ERROR. A Steam copy without its library writes such lines when it opens, so today's check already finds that.
- Two texts would be false in this copy: `LEAME.txt` explains the zip and Windows' warning, and `LICENCIA.txt` lets the reader pass "este zip" on.
- `NetBackendTable.pick` takes the first row whose feature tag the copy has. No row has one today, so this copy plays by address like the others until `por-steam` adds its own.
- `SceneTree.process_frame` comes in every frame, paused too, right after the network's poll (`scene/main/scene_tree.cpp:715`).

## Goals / Non-Goals

**Goals:** one command for the copy; the same version, texts and game as the plain one; the plain ones provably without Steam; one start of Steam, that nothing waits for; a pretend Steam that all the later changes share.

**Non-Goals:** connecting, inviting, logros, scores, the cloud (each has its change); copy protection; a Linux copy for Steam (`docs/v2/steam.md`, "Left out"); sending from GitHub, which needs a login kept there and can come when sending by hand is a nuisance; a row for GodotSteam in the credits screen, which is the same in every copy and would name in the plain ones something they do not carry (its licence travels in this copy's LICENCIAS).

## Decisions

### The copy

- **D1. A target of its own, from a copy of the commit of its own.** `--for steam` beside other targets makes two passes: the others from one temporary folder, Steam from another where the add-on is unpacked before the first import. So the add-on is never near another export. The preset is the Windows one, changed in the temporary copy as Android's is: `custom_features="steam"`, and the add-on's folder taken out of `exclude_filter`. A second Windows preset was the plan's idea and is not needed: two presets that must stay equal drift, and `presets_with_version` and its test count on one.
- **D2. The zip is named `90-millas-<version>-steam.zip`.** `check.py` reads the version from the name and a dash more would break it. Inside, one folder, as in the others; sending it (D12) takes the inside.
- **D3. The pin is a small file, `tools/build/steam_addon.json`:** version (4.24 of the 4.x line; GodotSteam 5 changes every name and is not out), the file's name, its bytes, its SHA-512 and one or more addresses. It is read **from the commit that is built**, so `--ref` of an old release makes it with the add-on it had. A commit with no such file has no Steam copy, and the tool says so.
- **D4. `steam_addon.py` brings it and checks it.** Kept in `build/steam/` (ignored by git), the sum checked every time and not only after a download, written aside and renamed, unpacked only into the temporary copy. An entry that would land outside its folder stops everything. `--from <file>` takes one downloaded by hand. `STEAM_ADDON_URL`, when it is set, is asked first: a copy of ours in a private place, because Codeberg turns automatic readers away on some pages and nobody has tried it from GitHub's machines. When no address answers, it says so in one line with the file's name and the option.
- **D5. The first sum is made by a person.** No page shows one. Whoever starts this change downloads the file from both places that offer it, compares the two, writes bytes and sum in the pin, and reads the add-on's own file for the names of its libraries. The rest waits for that; nothing here guesses a file's name.
- **D6. What lies beside the program is a list, not "whatever came out".** `steam_folder.py` reads a zip and names its faults, as `bundle.py` does for Google. For Steam: the program, the two libraries that the add-on's own file names for a release of 64 bits, each byte for byte the pinned one, our texts, LICENCIAS with GodotSteam's licence; no `steam_appid.txt`, nothing of debug, of 32 bits, of another system. For Windows and Linux: no library at all beside the program and no name with "steam" in it. `build.py` stops on a fault, and `check.py` asks again of the zip it is given.
- **D7. The belt.** `addons/godotsteam/*` goes in `exclude_filter` of the three presets and `game/addons/godotsteam/` in `.gitignore`, for whoever tries the add-on in their own checkout and exports by hand.
- **D8. Two texts.** `LEAME-STEAM.txt` becomes this copy's LEAME.txt: how to play, how to play together, "Contar un fallo", where the saves are; no zip, no Windows' warning, no "take out the new folder". In LICENCIA.txt the point about passing the zip on is between two marks, and this copy leaves it out. Everything else is the same text from the same file.

### Steam in the game

- **D9. `SteamLink`** (`game/scripts/store/steam_link.gd`, a `RefCounted`). `SteamLink.shared()` makes the only one the first time somebody asks: `NetManager` for `por-steam`, otherwise the shell. No autoload. What it answers:

  | Asked | With Steam | Without |
  | --- | --- | --- |
  | `state` | `READY` | `NONE` (this copy has no Steam), `CLOSED`, `OLD` (Steam itself is out of date), `REFUSED` (an account without the game, a program opened from its folder, or anything else) |
  | `steam() -> Object` | the add-on's singleton, for the one class of each change that calls it | null |
  | `connected() -> bool` | there is a line to Steam's servers now | false |
  | `account() -> int` | the account's number | 0 |
  | `now() -> int` | Steam's clock (D11) | -1 |
  | `player_name() -> String` | the Steam name as it is | "" |
  | signal `window_changed(open)` | Steam's own window opens or closes over the game | never |

  The number of the account is never written to the log, to a file or on the screen.
- **D10. It asks once.** Only in a copy with the tag `steam`, and with the add-on's singleton there: `steamInitEx()` with no number, once, when the link is made. 0 is `READY`, 2 `CLOSED`, 3 `OLD`, anything else `REFUSED`. No second try during that launch: a program that Steam opened has Steam running, and one opened from its folder cannot start it later either. `restartAppIfNecessary` is not used. It closes the game and opens it again through Steam, and starts Steam when it is closed, which is the opposite of a game that plays without it; and it would need our number inside the copy. While `READY`, `run_callbacks()` is called by hand once a frame, on `process_frame`, so it goes on in the pause; the add-on's own setting for that stays off and `project.godot` gets no line of the add-on's. When Steam says it is closing (`steam_shutdown`), the state goes to `CLOSED` and `steam()` to null, and nobody is told anything alone.
- **D11. The clock.** Steam's hour is believed only while `connected()`. Nobody says what it answers before that or offline. Once it has been heard in this launch, the link goes on from it with the computer's ticks, so a line that drops in the middle does not throw the date back to a wrong clock.
- **D12. Everything is called by name** (`steam().call(&"...")`, `connect(&"...")`), as `build-verification` asks. The names, and how many arguments each takes, are in one list, `tools/build/steam_names.json`. Three readers keep it honest: a Python test finds every name that `game/scripts/store/` and the Steam backend call and fails when one is not in the list; the GUT test of the pretend Steam checks that it has each with that many arguments; and `steam_names.gd`, which `build.py` runs in the editor with the add-on loaded, checks each against the add-on. A signal's argument count is checked too: `overlay_toggled` has had one, and three.
- **D13. The pretend Steam is one file,** `game/tests/helpers/fake_steam.gd`: an object with the add-on's names that a test hands to the link (`SteamLink.over(fake)`). It is not registered in the engine, so nothing has to be taken out again. Each later change adds the calls it needs.
- **D14. The log says it.** One line when the game opens, only in this copy: `steam: ready`, `closed`, `old` or `refused` with the status' number. Without the account, the name or Steam's own sentence.

### Playing it and sending it

- **D15. `check.py`** reads from the zip's name which copy it has. `player.gd` prints what the program says of itself: the tag, whether the add-on's classes are there, its version, the link's state. All yes for Steam, all no for the others. A copy whose tag was lost would otherwise pass everything. It says out loud whether it met a Steam or not: on GitHub's machine there is none, on the owner's there is.
- **D16. `--beside <zip>`** plays two islands between this copy and another of the same commit, each hosting once. Today two different copies only meet through `--with`, which plays an older release for half an hour.
- **D17. `steam.yml`** is a workflow of its own, by hand and in a pull request that touches how this copy is made, like `android-store.yml`. Linux builds, Windows plays. Kept 14 days when it was asked by hand, not kept in a pull request. It holds no secret but the address of D4, and the test that forbids secrets in `build.yml` stays as it is.
- **D18. Sending.** `steam_upload.py <zip>` unpacks the inside of the zip's folder and writes beside it the script Valve's tool reads: our version as the description, one depot with everything, `steam_appid.txt` left out once more, and a test branch (`prueba`) to go live on. The two numbers come from the command or the environment and are written nowhere in the repository. It sends nothing: it prints the line to run. `docs/release/steam.md` tells the owner the steps, the last one being theirs in the browser and on the phone.

## References

- **Shattered Pixel Dungeon** (`services/updates/`, `UpdateService`; the modules `services:updates:debugUpdates`, `githubUpdates`): each store's half is a module of its own that only that store's build includes, and the game asks a class that answers "supported or not". Borrowed: both ideas.
- **Brogue CE** (`platform.h`, `struct brogueConsole`; `platformdependent.c`): a platform fills in what it has and leaves the rest empty. Borrowed: a link that answers no to everything is a whole answer.
- **DCSS** (its makefile's builds for tiles, console and server): several programs from one source, each with its own files beside it. Borrowed: a build says by its name what it is. The rest is of its own servers.
- **Don't Starve Together** (`docs/REFERENCE_DST.md`, "Crossplay and platform accounts"): on a computer it is played through its store and with an account. Rejected: ours is whole without either.

## Risks / Trade-offs

- **[The add-on's file cannot be fetched by a machine]** The file is downloaded by hand once, kept in a private place of the owner's, and the sum decides.
- **[The library writes an ERROR line on a machine with no Steam]** Nobody has tried 4.24 there. Task 1.3 does, before anything is built on it. If it does, the line is added to the two that `check.py` already knows, by its exact words.
- **[Steam is there but the game was opened from its folder]** It plays without Steam and hosting says so. The remedy is to open it from Steam, and `docs/release/steam.md` says it.
- **[Four more files to keep]** The pin, the names, the list of files, the second LEAME. Each is read by a test, so forgetting one is a red test and not a bad release.
- **[Whoever downloads the workflow's zip]** gets the game with a library that does nothing without Steam. With the plan's default (free outside Steam) that is the same game anybody may have. If the owner chooses "paid on both", the step that keeps the zip goes.
