# el-paquete

## Why

The game could only be played by someone with Godot and the repository. There was no export setup, and since `la-direccion-buena` two copies only play together when their versions match, which somebody had to raise by hand.

## What Changes

- `tools/build/build.py` makes one zip from a commit: a Windows program that needs nothing installed, how to play and host in Spanish and English, and the licences that must go along.
- The version is the project's number and the commit count (`0.1.863`), shown on the title and compared when joining. A copy run from the source has no count and meets any build of its number whose messages and content are the same.
- `tools/build/check.py` plays the zip: it opens, starts a solo run with the keyboard, changes settings and finds them again, plays a whole run with the bot, and hosts and joins between two programs.
- `.github/workflows/build.yml`, started by hand, makes the zip and plays it on a real Windows machine. It is apart from the pull request checks.
- The export keeps the data files as text. Godot's binary form drops the types of lists inside a dictionary, so an exported blue hole lost its places of interest without saying so.
- The game has an icon.

## Impact

- Specs: `build-verification`, `net-platform`.
- Nothing changes for a game run from the editor but the icon.
- Not done: no release, no store page, no signature (Windows warns the first time), no Mac copy.
