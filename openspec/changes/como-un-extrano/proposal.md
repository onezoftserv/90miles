# como-un-extrano

## Why

Until now the Windows copy was opened by us: from a folder with a short name, on a wide screen, by a script that knows the game from the inside. On release day a stranger does it: out of a browser, on whatever laptop they have, with nobody to ask. What they meet before the first island was never looked at from the first click to the bin.

Two things were known to be wrong before looking:

- On a 1366×768 laptop, still one of the most common, the taskbar and the title bar leave no room for a window at 2×. The game opened with the picture over the whole free height and its title bar off the top of the screen: no X, and nothing to drag it by.
- Windows 11 computers that keep Smart App Control on open no program without a signature, and give no button to let one through. The page and LEAME.txt promised "Run anyway" to everybody.

## What Changes

- **The release is rehearsed by a program.** The Build workflow opens the zip on a clean Windows machine as a stranger would, with Explorer, the keyboard and the window's X, and nothing that reaches inside the game: marked as downloaded, in a folder whose name has a space and accents, on four sizes of screen, alone, hosting, the day after, and thrown away. It keeps a picture of each step for a person to look at.
- **On a small screen the game opens on the whole screen the first time,** and a window is placed with its title bar in sight wherever the picture and the bar both fit. At 1366×768 with a taskbar they do not: whoever leaves the whole screen there has the picture whole and no bar, and F11 brings the whole screen back.
- **LEAME.txt and the page say the rest of the truth**: what Smart App Control does, that F11 leaves the whole screen, and how to remove the game and what it saved.

## Impact

- Specs: `ui-shell` (First launch on a small screen), `build-verification` (A release is opened as a stranger would).
- No rule of the game changes and nothing is synced. Works with exactly 1 player, offline.
